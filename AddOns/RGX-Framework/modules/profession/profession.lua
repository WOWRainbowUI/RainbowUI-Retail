--=====================================================================================
-- RGX-Framework | Profession events
-- Profession skill and recipe acquisition callbacks for any RGX-Framework addon.
--
-- Usage:
--   local Profession = RGX:GetProfession()
--   Profession:OnSkillUp(function(name, newSkill, oldSkill, maxSkill, delta) ... end)
--   Profession:OnRecipeLearned(function(spellID, skillLineIndex, professionName) ... end)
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

local function AddCb(list, fn)
    if type(fn) ~= "function" then return nil end
    table.insert(list, fn)
    return function()
        for index = #list, 1, -1 do
            if list[index] == fn then
                table.remove(list, index)
                return
            end
        end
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
function Profession:OnSkillUp(fn) return AddCb(self._onSkillUp, fn) end

-- Fired when the player learns a non-guild-perk spell in a skill line.
function Profession:OnRecipeLearned(fn) return AddCb(self._onRecipeLearned, fn) end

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

function Profession:Init()
    if self._eventsInit then return end
    self._eventsInit = true

    ScanProfessionSkills(false)

    if type(GetProfessions) == "function" and type(GetProfessionInfo) == "function" then
        RGX:RegisterEvent("PLAYER_ENTERING_WORLD", function()
            ScanProfessionSkills(false)
        end, "RGXProfession_World")
        RGX:RegisterEvent("SKILL_LINES_CHANGED", function()
            ScanProfessionSkills(true)
        end, "RGXProfession_SkillLines")
    end

    if type(GetProfessionInfo) == "function" then
        RGX:RegisterEvent("LEARNED_SPELL_IN_SKILL_LINE", function(_, spellID, skillLineIndex, isGuildPerkSpell)
            if isGuildPerkSpell == true then return end
            if type(spellID) ~= "number" or type(skillLineIndex) ~= "number" then return end
            local professionName = GetProfessionInfo(skillLineIndex)
            if type(professionName) ~= "string" or professionName == "" then return end
            if Profession._recipeCache[spellID] then return end
            Profession._recipeCache[spellID] = true
            Fire(Profession._onRecipeLearned, spellID, skillLineIndex, professionName)
        end, "RGXProfession_Recipe")
    end
end

function Profession:Cleanup()
    RGX:UnregisterEvent("PLAYER_ENTERING_WORLD", "RGXProfession_World")
    RGX:UnregisterEvent("SKILL_LINES_CHANGED", "RGXProfession_SkillLines")
    RGX:UnregisterEvent("LEARNED_SPELL_IN_SKILL_LINE", "RGXProfession_Recipe")
    self._eventsInit = false
    self._skillCache = {}
    self._recipeCache = {}
end

-- Registry-only: consumers use RGX:GetProfession(). There is deliberately no
-- new public global and no interaction with the RGXProf addon namespace.
RGX:RegisterModule("profession", Profession, { category = "game" })
