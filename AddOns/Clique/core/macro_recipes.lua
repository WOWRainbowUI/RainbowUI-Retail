--[[-------------------------------------------------------------------
--  Clique - Copyright 2006-2026 - James N. Whitehead II
-------------------------------------------------------------------]]--

---@class CliqueAddon: AddonCore
local addon = select(2, ...)
local L = addon.L

-- Macro recipes are one-way generators: they write plain macro text and
-- nothing about the recipe is saved. Tested in tests/macro_recipes_spec.lua.

---@alias MacroRecipeTarget "unit"|"button"
---@alias MacroRecipeSlotKind "spell"|"item"

---@class MacroRecipeSlot
---@field key string
---@field kind MacroRecipeSlotKind
---@field label string
---@field accepts? fun(value: { name: string }): boolean
---@field refusal? string shown when accepts returns false

---@class MacroRecipe
---@field id string
---@field name string
---@field tooltip string
---@field slots MacroRecipeSlot[]
---@field targeted boolean true when the recipe offers both target choices
---@field lines fun(values: table<string, string>, target: string): string[]

local SPELL_SLOT = { key = "spell", kind = "spell", label = L["Spell to cast"] }
local CHANNEL_SLOT = {
    key = "channel",
    kind = "spell",
    label = L["Channeled spell"],
    accepts = function(value)
        return addon:IsChannelSpellNameSafe(value.name)
    end,
    refusal = L["A spell name can only use letters, numbers, spaces, apostrophes (') and hyphens (-)."],
}
local ITEM_SLOT = { key = "item", kind = "item", label = L["Item to use"] }

-- "[@mouseover]" on the mouseover unit, nothing when cast like an action button
local function conditions(target, ...)
    local parts = {}
    if target == "unit" then
        parts[#parts + 1] = "@mouseover"
    end
    for i = 1, select("#", ...) do
        parts[#parts + 1] = (select(i, ...))
    end

    if #parts == 0 then
        return ""
    end
    return "[" .. table.concat(parts, ",") .. "] "
end

---@type MacroRecipe[]
addon.macroRecipes = {
    {
        id = "cast",
        name = L["Cast a spell"],
        tooltip = L["Cast a spell, the same as a spell binding."],
        slots = { SPELL_SLOT },
        targeted = true,
        lines = function(v, target)
            return { "/cast " .. conditions(target) .. v.spell }
        end,
    },
    {
        id = "nochanneling",
        name = L["Cast a spell, unless channeling"],
        tooltip = L["Cast a spell, but do nothing while you channel a specific spell, so the channel is not interrupted."],
        slots = { CHANNEL_SLOT, SPELL_SLOT },
        targeted = true,
        lines = function(v, target)
            return { "/cast " .. conditions(target, "nochanneling:" .. v.channel) .. v.spell }
        end,
    },
    {
        id = "stopchannel",
        name = L["Stop a channel, then cast a spell"],
        tooltip = L["If you are channeling a specific spell, stop it. Then cast a spell."],
        slots = { CHANNEL_SLOT, SPELL_SLOT },
        targeted = true,
        lines = function(v, target)
            return {
                "/stopcasting [channeling:" .. v.channel .. "]",
                "/cast " .. conditions(target) .. v.spell,
            }
        end,
    },
    {
        id = "cursor",
        name = L["Cast a spell at the cursor"],
        tooltip = L["Cast a ground-targeted spell at the position of the cursor, with no targeting circle."],
        slots = { SPELL_SLOT },
        targeted = false,
        lines = function(v)
            return { "/cast [@cursor] " .. v.spell }
        end,
    },
    {
        id = "useitem",
        name = L["Use an item, then cast a spell"],
        tooltip = L["Use an item, then cast a spell. An equipped item is used by its slot, so the macro keeps working when you change gear."],
        slots = { ITEM_SLOT, SPELL_SLOT },
        targeted = true,
        lines = function(v, target)
            return { "/use " .. v.item, "/cast " .. conditions(target) .. v.spell }
        end,
    },
    {
        id = "trinket",
        name = L["Use a trinket, then cast a spell"],
        tooltip = L["Use the item in your top trinket slot, then cast a spell. Change 13 to 14 for the bottom trinket slot."],
        slots = { SPELL_SLOT },
        targeted = true,
        lines = function(v, target)
            return { "/use 13", "/cast " .. conditions(target) .. v.spell }
        end,
    },
}

---@param id string
---@return MacroRecipe|nil
function addon:GetMacroRecipe(id)
    for _, recipe in ipairs(self.macroRecipes) do
        if recipe.id == id then
            return recipe
        end
    end
end

---@param recipe MacroRecipe
---@param values table<string, string> slot key -> spell name
---@param target MacroRecipeTarget
---@return string
function addon:BuildMacroRecipeText(recipe, values, target)
    return table.concat(recipe.lines(values, target), "\n")
end

-- What a recipe slot can take from GetCursorInfo(); see wow-api-reference
-- runtime/results/2026-12-13-p0005-cursor-pickup-info-live.md
---@return MacroRecipeSlotKind|nil kind
---@return number|nil id spell ID or item ID
function addon:ParseCursorInfo(cursorType, ...)
    if cursorType == "spell" then
        return "spell", (select(3, ...))
    elseif cursorType == "item" then
        return "item", (...)
    end
end

-- Equipped items by slot number so gear swaps keep working; others by item ID
---@param itemID number
---@param equippedSlot number|nil
---@return string
function addon:GetMacroItemText(itemID, equippedSlot)
    if equippedSlot then
        return tostring(equippedSlot)
    end
    return "item:" .. itemID
end

-- Every word of the query must appear in the text, in any order, ignoring case
---@param query string
---@param text string|nil
---@return boolean
function addon:MacroSearchMatches(query, text)
    if not text then
        return false
    end

    local haystack = text:lower()
    for word in query:lower():gmatch("%S+") do
        if not haystack:find(word, 1, true) then
            return false
        end
    end
    return true
end

-- Commands whose argument is a comma-separated list of actions
local ACTION_COMMANDS = {
    cast = false,
    use = false,
    equip = false,
    castsequence = true,
    castrandom = true,
    userandom = true,
}

-- The spell and item names that the macro's /cast-like and #showtooltip lines
-- name, in order, without duplicates. Inventory slot numbers come back as numbers.
---@param macrotext string|nil
---@return (string|number)[]
function addon:GetMacroActionNames(macrotext)
    local names, seen = {}, {}

    local function add(name)
        name = name:gsub("^%s+", ""):gsub("%s+$", ""):gsub("^!", "")
        local slot = name:match("^%d+$") and tonumber(name)
        local value = slot or name
        if name ~= "" and not seen[value] then
            seen[value] = true
            names[#names + 1] = value
        end
    end

    for line in (macrotext or ""):gmatch("[^\r\n]+") do
        local command, args = line:match("^%s*/(%a+)%s*(.*)$")
        local isList = command and ACTION_COMMANDS[command:lower()]
        local tooltipArgs = line:match("^%s*#show%a*%s+(.+)$")
        if tooltipArgs then
            args, isList = tooltipArgs, false
        end
        if isList ~= nil then
            for clause in args:gmatch("[^;]+") do
                local action = clause:gsub("%b[]", ""):gsub("reset=%S+", "")
                if isList then
                    for name in action:gmatch("[^,]+") do
                        add(name)
                    end
                else
                    add(action)
                end
            end
        end
    end

    return names
end

addon.MACRO_MAX_LETTERS = 255

-- The macro text after adding lines at the end, on a line of their own
---@param current string
---@param lines string
---@return string
function addon:AppendMacroLines(current, lines)
    if current ~= "" and not current:match("\n$") then
        return current .. "\n" .. lines
    end
    return current .. lines
end
