--[[-------------------------------------------------------------------
--  Clique - Copyright 2006-2026 - James N. Whitehead II
-------------------------------------------------------------------]]--

-- Conditions saved on a spell binding as `conditions`, such as
-- { skipWhileChanneling = true }. Each one has its own handler below. See
-- "Binding conditions" in docs/bindings.md.

---@class CliqueAddon: AddonCore
local addon = select(2, ...)
local L = addon.L

---@class BindingConditionHandler
---@field name string the key in `conditions`
---@field isValid fun(value: any): boolean
---@field macroConditional fun(value: any): string
---@field label fun(value: any): string

-- Letters, digits, space, ' and -, plus any UTF-8 byte for other locales. Any
-- other character might change how the macro conditional is parsed.
---@return boolean
function addon:IsChannelSpellNameSafe(name)
    if type(name) ~= "string" then
        return false
    end
    local trimmed = name:match("^%S.-%S$") or name:match("^%S$")
    return trimmed ~= nil and not name:find("[^%w '%-\128-\255]")
end

-- [nochanneling:<spell ID>] does not work in game, so only names are saved
local function isSpellIDText(text)
    return type(text) == "string" and text:match("^%d+$") ~= nil
end

-- true: any channel. { spell = "Penance" }: only that spell.
local function isValidSkipWhileChanneling(value)
    if value == true then
        return true
    end
    local spell = type(value) == "table" and value.spell
    return addon:IsChannelSpellNameSafe(spell) and not isSpellIDText(spell)
end

local function channelSpellName(value)
    return type(value) == "table" and value.spell or nil
end

-- In macro text order
---@type BindingConditionHandler[]
local handlers = {
    {
        name = "skipWhileChanneling",
        isValid = isValidSkipWhileChanneling,
        macroConditional = function(value)
            local name = channelSpellName(value)
            if name then
                return "nochanneling:" .. name
            end
            return "nochanneling"
        end,
        label = function(value)
            local name = channelSpellName(value)
            if name then
                return L["not while channeling %s"]:format(name)
            end
            return L["not while channeling"]
        end,
    },
}

local handlerByName = {}
for _, handler in ipairs(handlers) do
    handlerByName[handler.name] = handler
end

-- Only spell bindings are rewritten into a macro, so only they use conditions
---@return BindingConditionHandler[]
local function activeHandlers(entry)
    local result = {}
    local conditions = entry.conditions
    if entry.type ~= "spell" or type(conditions) ~= "table" then
        return result
    end

    for _, handler in ipairs(handlers) do
        local value = conditions[handler.name]
        if value ~= nil and handler.isValid(value) then
            result[#result + 1] = handler
        end
    end
    return result
end

---@return string[] # macro conditionals, such as "nochanneling"
function addon:GetBindingMacroConditions(entry)
    local result = {}
    for _, handler in ipairs(activeHandlers(entry)) do
        result[#result + 1] = handler.macroConditional(entry.conditions[handler.name])
    end
    return result
end

---@return boolean
function addon:BindingHasConditions(entry)
    return #activeHandlers(entry) > 0
end

---@return boolean
function addon:BindingConditionsEqual(a, b)
    local condA = table.concat(self:GetBindingMacroConditions(a), ",")
    local condB = table.concat(self:GetBindingMacroConditions(b), ",")
    return condA == condB
end

-- A profile from a newer Clique can carry a condition this version would
-- silently ignore, so the import must refuse it instead.
---@return boolean
function addon:BindingConditionsSupported(bindings)
    if type(bindings) ~= "table" then
        return true
    end

    for _, entry in ipairs(bindings) do
        local conditions = type(entry) == "table" and entry.conditions or nil
        if conditions ~= nil and type(conditions) ~= "table" then
            return false
        end
        for name, value in pairs(conditions or {}) do
            local handler = handlerByName[name]
            if not handler or not handler.isValid(value) then
                return false
            end
        end
    end
    return true
end

---@return boolean
function addon:BindingSkipsWhileChanneling(entry)
    local conditions = entry.conditions
    local value = type(conditions) == "table" and conditions.skipWhileChanneling
    return entry.type == "spell" and isValidSkipWhileChanneling(value)
end

-- The spell name or ID the binding waits for, or nil for any channel
---@return string|nil
function addon:GetBindingChannelSpell(entry)
    local conditions = entry.conditions
    local value = type(conditions) == "table" and conditions.skipWhileChanneling
    if type(value) == "table" then
        return value.spell
    end
end

---@param skip boolean
---@param spell string|nil nil for any channel
function addon:SetBindingSkipsWhileChanneling(entry, skip, spell)
    local conditions = entry.conditions or {}
    local value = nil
    if skip then
        value = spell and { spell = spell } or true
    end
    conditions.skipWhileChanneling = value
    entry.conditions = next(conditions) and conditions or nil
end

-- Reads the edit page's spell box: "" is any channel, digits are a spell ID
---@return string|nil spell
---@return string|nil errorText
function addon:ParseChannelSpellText(text)
    local trimmed = (text or ""):match("^%s*(.-)%s*$")
    if trimmed == "" then
        return nil, nil
    end

    if isSpellIDText(trimmed) then
        return trimmed, L["Spell IDs do not work in macro conditions. Enter the spell's name."]
    end

    if not self:IsChannelSpellNameSafe(trimmed) then
        return trimmed, L["A spell name can only use letters, numbers, spaces, apostrophes (') and hyphens (-)."]
    end
    return trimmed, nil
end

---@return table<string, any>|nil
function addon:CopyBindingConditions(conditions)
    if type(conditions) ~= "table" or not next(conditions) then
        return nil
    end

    local copy = {}
    for name, value in pairs(conditions) do
        if type(value) == "table" then
            local inner = {}
            for key, field in pairs(value) do
                inner[key] = field
            end
            value = inner
        end
        copy[name] = value
    end
    return copy
end

-- Appended to the bind-set summary in the binding list and on the edit page
---@return string
function addon:AppendBindingConditionText(text, entry)
    local parts = {}
    if text ~= nil and text ~= "" then
        parts[1] = text
    end
    for _, handler in ipairs(activeHandlers(entry)) do
        parts[#parts + 1] = handler.label(entry.conditions[handler.name])
    end
    return table.concat(parts, ", ")
end
