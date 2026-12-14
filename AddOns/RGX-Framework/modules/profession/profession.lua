--=====================================================================================
-- RGX-Framework | Profession events
-- Profession skill and recipe acquisition callbacks for any RGX-Framework addon.
--
-- Usage:
--   local Profession = RGX:GetProfession()
--   Profession:OnSkillUp(function(name, newSkill, oldSkill, maxSkill, delta) ... end)
--   Profession:OnRecipeLearned(function(spellID, skillLineIndex, professionName, recipeLevel, baseRecipeID) ... end)
--
-- Initial snapshots are silent. Callback errors are isolated per subscriber.
--=====================================================================================

local addonName, RGX = ...

local Profession = {}

Profession._eventsInit = false
Profession._onSkillUp = {}
Profession._onRecipeLearned = {}
Profession._skillCache = {}
Profession._recipeCache = {}
local StartSkills, StopSkills, StartRecipes, StopRecipes

local function AddCb(list, fn, start, stop)
    if type(fn) ~= "function" then return nil end
    local entry = function(...) return fn(...) end
    table.insert(list, entry)
    start()
    local disposed = false
    return function()
        if disposed then return end
        disposed = true
        for index = #list, 1, -1 do
            if list[index] == entry then
                table.remove(list, index)
                break
            end
        end
        if #list == 0 then stop() end
    end
end

local function Fire(list, ...)
    for _, fn in ipairs(list) do
        local ok, err = pcall(fn, ...)
        if not ok then RGX:Debug("[RGXProfession] Callback error: " .. tostring(err)) end
    end
end

-- Fired once when a known profession's skill increases. Multi-point gains are
-- one callback with the total delta, not one callback per point.
function Profession:OnSkillUp(fn) return AddCb(self._onSkillUp, fn, StartSkills, StopSkills) end

-- Fired when the player learns a recipe. NEW_RECIPE_LEARNED is the primary
-- source; LEARNED_SPELL_IN_SKILL_LINE remains a compatibility source. Both
-- paths share one cache so clients that emit both do not notify twice.
function Profession:OnRecipeLearned(fn) return AddCb(self._onRecipeLearned, fn, StartRecipes, StopRecipes) end

local function FireRecipe(recipeID, skillLineIndex, professionName, recipeLevel, baseRecipeID)
    if type(recipeID) ~= "number" or type(skillLineIndex) ~= "number" then return end
    if type(professionName) ~= "string" or professionName == "" then return end
    if Profession._recipeCache[recipeID] then return end
    Profession._recipeCache[recipeID] = true
    Fire(Profession._onRecipeLearned, recipeID, skillLineIndex, professionName, recipeLevel, baseRecipeID)
end

local function ReadProfession(index)
    if type(GetProfessionInfo) ~= "function" then return nil end
    local name, _, skillLevel, maxSkill = GetProfessionInfo(index)
    if type(name) ~= "string" or name == "" or type(skillLevel) ~= "number" then return nil end
    return { name = name, skillLevel = skillLevel, maxSkill = maxSkill }
end

local function ScanProfessionSkills(emit)
    if type(GetProfessions) ~= "function" or type(GetProfessionInfo) ~= "function" then return end

    local indices = { GetProfessions() }
    local current, gains = {}, {}
    -- GetProfessions returns six optional slots, so numeric indexing is used
    -- rather than the length operator (which is undefined across nil holes).
    for slot = 1, 6 do
        local index = indices[slot]
        if type(index) == "number" then
            local info = ReadProfession(index)
            if info then
                current[index] = info
                local previous = Profession._skillCache[index]
                if emit and previous and previous.name == info.name
                    and info.skillLevel > previous.skillLevel then
                    gains[#gains + 1] = {
                        name = info.name,
                        newSkill = info.skillLevel,
                        oldSkill = previous.skillLevel,
                        maxSkill = info.maxSkill,
                    }
                end
            end
        end
    end

    -- Publish before callbacks so a nested scan cannot repeat the same gain.
    Profession._skillCache = current
    for _, gain in ipairs(gains) do
        Fire(Profession._onSkillUp, gain.name, gain.newSkill, gain.oldSkill, gain.maxSkill,
            gain.newSkill - gain.oldSkill)
    end
end

StartSkills = function()
    if Profession._skillWatching then return end
    Profession._skillWatching, Profession._eventsInit = true, true

    ScanProfessionSkills(false)

    if type(GetProfessions) == "function" and type(GetProfessionInfo) == "function" then
        RGX:RegisterEvent("PLAYER_ENTERING_WORLD", function()
            ScanProfessionSkills(false)
        end, "RGXProfession_World")
        RGX:RegisterEvent("SKILL_LINES_CHANGED", function()
            ScanProfessionSkills(true)
        end, "RGXProfession_SkillLines")
    end
end

StartRecipes = function()
    if Profession._recipeWatching then return end
    Profession._recipeWatching, Profession._eventsInit = true, true
    if type(GetProfessionInfo) == "function" then
        RGX:RegisterEvent("LEARNED_SPELL_IN_SKILL_LINE", function(_, spellID, skillLineIndex, isGuildPerkSpell)
            if isGuildPerkSpell == true then return end
            local professionName = GetProfessionInfo(skillLineIndex)
            FireRecipe(spellID, skillLineIndex, professionName)
        end, "RGXProfession_Recipe")
    end

    -- Forever 1.60.1.71139 (forever@d9c22e32cb24), TradeSkillUIDocumentation.lua:1254-1264:
    -- NEW_RECIPE_LEARNED(recipeID, recipeLevel, baseRecipeID). Blizzard resolves
    -- the owning profession with GetTradeSkillLineForRecipe in AlertFrameSystems.lua:986.
    if C_TradeSkillUI and type(C_TradeSkillUI.GetTradeSkillLineForRecipe) == "function" then
        RGX:RegisterEvent("NEW_RECIPE_LEARNED", function(_, recipeID, recipeLevel, baseRecipeID)
            local tradeSkillID, skillLineName = C_TradeSkillUI.GetTradeSkillLineForRecipe(recipeID)
            FireRecipe(recipeID, tradeSkillID, skillLineName, recipeLevel, baseRecipeID)
        end, "RGXProfession_NewRecipe")
    end
end

StopSkills = function()
    RGX:UnregisterEvent("PLAYER_ENTERING_WORLD", "RGXProfession_World")
    RGX:UnregisterEvent("SKILL_LINES_CHANGED", "RGXProfession_SkillLines")
    Profession._skillWatching = false
    Profession._skillCache = {}
    Profession._eventsInit = Profession._recipeWatching == true
end

StopRecipes = function()
    RGX:UnregisterEvent("LEARNED_SPELL_IN_SKILL_LINE", "RGXProfession_Recipe")
    RGX:UnregisterEvent("NEW_RECIPE_LEARNED", "RGXProfession_NewRecipe")
    Profession._recipeWatching = false
    Profession._recipeCache = {}
    Profession._eventsInit = Profession._skillWatching == true
end

function Profession:Init()
    StartSkills()
    StartRecipes()
end

function Profession:Cleanup()
    StopSkills()
    StopRecipes()
end

-- Registry-only: consumers use RGX:GetProfession(). There is deliberately no
-- new public global and no interaction with the RGXProf addon namespace.
RGX:RegisterModule("profession", Profession, { category = "game" })
