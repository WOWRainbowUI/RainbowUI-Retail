--=====================================================================================
-- RGX-Framework | RGXDelves
-- Delve companion and lives-remaining callbacks for addon authors.
--=====================================================================================

local addonName, RGX = ...

-- Flavor-gated (compat.lua): this module's Blizzard namespace only exists on
-- specific clients; without the required API the module must not register.
if not (RGX and type(RGX.ModuleSupported) == 'function' and RGX:ModuleSupported("delves")) then return end

local Delves = {
    _eventsInit = false,
    _onCompanionLevelUp = {},
    _onLifeLost = {},
    _onLifeGained = {},
    cachedCompanionFactionID = nil,
    lastCompanionLevel = nil,
    cachedLivesRemaining = nil,
    pendingLivesRefresh = false,
}

local DELVE_LIVES_SPELL_ID = 458103
local DELVE_LIVES_RECHECK_DELAY_SECONDS = 0.10

local StartCompanion, StopCompanion
local StartLives, StopLives

Delves._groupRefs = Delves._groupRefs or {}

local function AcquireGroup(name, start)
    local refs = Delves._groupRefs
    local count = (refs[name] or 0) + 1
    refs[name] = count
    if count == 1 and type(start) == "function" then start() end
end

local function ReleaseGroup(name, stop)
    local refs = Delves._groupRefs
    local count = (refs[name] or 0) - 1
    if count > 0 then
        refs[name] = count
        return
    end
    refs[name] = nil
    if type(stop) == "function" then stop() end
end

local function AddCb(list, fn, group, start, stop)
    if type(fn) ~= "function" then return nil end
    local wasEmpty = #list == 0
    list[#list + 1] = fn
    if group and wasEmpty then AcquireGroup(group, start) end

    local disposed = false
    return function()
        if disposed then return end
        disposed = true
        for i = #list, 1, -1 do
            if list[i] == fn then
                table.remove(list, i)
                break
            end
        end
        if #list == 0 and group then ReleaseGroup(group, stop) end
    end
end

local function Fire(list, ...)
    for _, fn in ipairs(list) do
        local ok, err = pcall(fn, ...)
        if not ok then RGX:Debug("[RGXDelves] Callback error: " .. tostring(err)) end
    end
end

local function GetAuraStackCount(aura)
    if type(aura) ~= "table" then return nil end
    if type(aura.applications) == "number" then return aura.applications end
    if type(aura.stackCount) == "number" then return aura.stackCount end
    if type(aura.charges) == "number" then return aura.charges end
    if type(aura.points) == "table" then
        for _, value in ipairs(aura.points) do
            if type(value) == "number" then return value end
        end
    end
    return 0
end

function Delves:OnCompanionLevelUp(fn) return AddCb(self._onCompanionLevelUp, fn, "companion", StartCompanion, StopCompanion) end
function Delves:OnLifeLost(fn) return AddCb(self._onLifeLost, fn, "lives", StartLives, StopLives) end
function Delves:OnLifeGained(fn) return AddCb(self._onLifeGained, fn, "lives", StartLives, StopLives) end

function Delves:GetCompanionFactionID()
    if not C_DelvesUI then return nil end
    if C_DelvesUI.GetFactionForCompanion then
        local id = C_DelvesUI.GetFactionForCompanion()
        if id and id > 0 then return id end
    end
    if C_DelvesUI.GetDelvesFactionForSeason then
        local id = C_DelvesUI.GetDelvesFactionForSeason()
        if id and id > 0 then return id end
    end
end

function Delves:GetCompanionLevel()
    local factionID = self.cachedCompanionFactionID or self:GetCompanionFactionID()
    if not factionID then return nil, nil end
    self.cachedCompanionFactionID = factionID

    if C_GossipInfo and C_GossipInfo.GetFriendshipReputationRanks then
        local info = C_GossipInfo.GetFriendshipReputationRanks(factionID)
        if info and info.currentLevel then return info.currentLevel, factionID end
    end

    if C_MajorFactions and C_MajorFactions.GetMajorFactionData then
        local info = C_MajorFactions.GetMajorFactionData(factionID)
        if info and info.renownLevel then return info.renownLevel, factionID end
    end
end

function Delves:UpdateCompanionCache()
    local level, factionID = self:GetCompanionLevel()
    if factionID then self.cachedCompanionFactionID = factionID end
    if level then self.lastCompanionLevel = level end
end

function Delves:CheckCompanionLevel(expectedFactionID)
    local currentLevel, factionID = self:GetCompanionLevel()
    if not factionID or not currentLevel then return end
    if expectedFactionID and expectedFactionID ~= factionID then return end

    local oldLevel = self.lastCompanionLevel
    self.lastCompanionLevel = currentLevel
    if oldLevel and currentLevel > oldLevel then
        Fire(self._onCompanionLevelUp, currentLevel, oldLevel, factionID)
    end
end

function Delves:GetLivesRemaining()
    if not (C_UnitAuras and C_UnitAuras.GetPlayerAuraBySpellID) then return nil end
    return GetAuraStackCount(C_UnitAuras.GetPlayerAuraBySpellID(DELVE_LIVES_SPELL_ID))
end

function Delves:RefreshLives()
    local current = self:GetLivesRemaining()
    local previous = self.cachedLivesRemaining

    if current == nil then
        self.cachedLivesRemaining = nil
        return
    end

    if previous ~= nil then
        if current < previous then
            Fire(self._onLifeLost, current, previous)
        elseif current > previous then
            Fire(self._onLifeGained, current, previous)
        end
    end

    self.cachedLivesRemaining = current
end

function Delves:QueueLivesRefresh(delay)
    if self.pendingLivesRefresh then return end
    self.pendingLivesRefresh = true
    local timer = RGX:After(delay or DELVE_LIVES_RECHECK_DELAY_SECONDS, function()
        self.pendingLivesRefresh = false
        self.livesRefreshTimer = nil
        Delves:RefreshLives()
    end, "RGXDelves:LivesRefresh")
    self.livesRefreshTimer = timer
end

StartCompanion = function()
    if not RGX:HasCapability("delves") then return end
    Delves:UpdateCompanionCache()
    RGX:RegisterEvent("FACTION_STANDING_CHANGED", function(_, factionID)
        Delves:CheckCompanionLevel(factionID)
    end, "RGXDelves_Faction")

    RGX:RegisterEvent("MAJOR_FACTION_RENOWN_LEVEL_CHANGED", function(_, factionID, newLevel, oldLevel)
        local companionFactionID = Delves.cachedCompanionFactionID or Delves:GetCompanionFactionID()
        if companionFactionID and factionID == companionFactionID and newLevel and oldLevel and newLevel > oldLevel then
            Delves.lastCompanionLevel = newLevel
            Fire(Delves._onCompanionLevelUp, newLevel, oldLevel, factionID)
        else
            Delves:CheckCompanionLevel(factionID)
        end
    end, "RGXDelves_Renown")
end

StopCompanion = function()
    RGX:UnregisterEvent("FACTION_STANDING_CHANGED", "RGXDelves_Faction")
    RGX:UnregisterEvent("MAJOR_FACTION_RENOWN_LEVEL_CHANGED", "RGXDelves_Renown")
    Delves.cachedCompanionFactionID = nil
    Delves.lastCompanionLevel = nil
end

StartLives = function()
    if not RGX:HasCapability("delves") then return end
    Delves.cachedLivesRemaining = Delves:GetLivesRemaining()
    RGX:RegisterUnitEvent("UNIT_AURA", "player", function()
        Delves:RefreshLives()
        Delves:QueueLivesRefresh()
    end, "RGXDelves_Lives")
end

StopLives = function()
    RGX:UnregisterUnitEvent("UNIT_AURA", "RGXDelves_Lives")
    if Delves.livesRefreshTimer and RGX.CancelTimer then
        RGX:CancelTimer(Delves.livesRefreshTimer)
    end
    Delves.livesRefreshTimer = nil
    Delves.pendingLivesRefresh = false
    Delves.cachedLivesRemaining = nil
end

-- Explicit legacy startup is demand-driven: callback registration starts the
-- group, so Init has no eager events or cache seeds to perform.
function Delves:Init()
    self._eventsInit = true
end

_G.RGXDelves = Delves
RGX:RegisterModule("delves", Delves, { category = "game", flavors = { "retail", "forever" } })
