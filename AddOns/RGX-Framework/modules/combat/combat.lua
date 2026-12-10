--=====================================================================================
-- RGX-Framework | RGXCombat
-- Combat event library for any RGX-Framework addon.
-- Designed to make combat-related addon development trivially easy.
--
-- Usage (zero boilerplate):
--   local Combat = RGX:GetCombat()
--
--   -- Core combat state
--   Combat:OnEnter(function() print("entered combat") end)
--   Combat:OnLeave(function() print("left combat") end)
--   Combat:OnKill(function(victimName, victimGUID) ... end)
--   Combat:OnPlayerDied(function() ... end)
--   Combat:OnGroupMemberDied(function(name, guid, groupType) ... end) -- "party" | "raid"
--   Combat:OnBloodlust(function(spellID) ... end)
--   Combat:OnPowerInfusion(function() ... end)
--   Combat:OnInterrupt(function(spellID, unit) ... end)
--   Combat:OnPlayerDamaged(function(amount, spellName) ... end)
--   Combat:OnPlayerHealed(function(amount, spellName) ... end)
--   Combat:OnCrit(function(amount, spellName) ... end)
--   Combat:OnCritHeal(function(amount, spellName) ... end)
--   Combat:OnCritHealReceived(function(amount, spellName, sourceName) ... end)
--   Combat:OnKillingBlow(function(victimName) ... end)   -- alias: OnKill
--
--   -- Health / resource thresholds (fires on first crossing only)
--   Combat:OnLowHealth(function(pct) ... end)         -- player < 35%
--   Combat:OnExecuteWindow(function(pct) ... end)     -- target < 20%
--   Combat:OnResourceCapped(function() ... end)       -- player power at 100%
--   Combat:OnResourceLow(function(pct) ... end)       -- player power < 20%
--
--   -- Target / proc events
--   Combat:OnTargetLost(function() ... end)           -- PLAYER_TARGET_CHANGED, no target
--   Combat:OnProc(function() ... end)                 -- UNIT_AURA gained on player
--
--   -- Encounter / PvP
--   Combat:OnEncounterStart(function(encounterID, name, diffID, groupSize) ... end)
--   Combat:OnEncounterEnd(function(encounterID, name, diffID, groupSize, success) ... end)
--   Combat:OnEncounterVictory(function(encounterID, name, diffID, groupSize) ... end)
--   Combat:OnPvPVictory(function() ... end)
--
--   Combat:IsInCombat()    -- bool
--   Combat:GetDuration()   -- seconds in current combat (0 if not in combat)
--
-- All callbacks are fire-and-forget; multiple addons can register independently.
-- Errors in callbacks are caught and do not break other callbacks.
--=====================================================================================

local addonName, RGX = ...

local Combat = {}

-- ── State ─────────────────────────────────────────────────────────────────────

Combat._inCombat        = false
Combat._combatStartTime = 0
Combat._eventsInit      = false

Combat._onEnter            = {}
Combat._onLeave            = {}
Combat._onKill             = {}
Combat._onPlayerDied       = {}
Combat._onGroupMemberDied  = {}
Combat._onBloodlust        = {}
Combat._onPowerInfusion    = {}
Combat._onInterrupt        = {}
Combat._onPlayerDamaged    = {}
Combat._onPlayerHealed     = {}
Combat._onCrit             = {}
Combat._onCritHeal         = {}
Combat._onCritHealReceived = {}
Combat._onLowHealth        = {}
Combat._onExecuteWindow    = {}
Combat._onResourceCapped   = {}
Combat._onResourceLow      = {}
Combat._onTargetLost       = {}
Combat._onProc             = {}
Combat._onEncounterStart   = {}
Combat._onEncounterEnd     = {}
Combat._onEncounterVictory = {}
Combat._onPvPVictory       = {}

Combat._prevHealthPct   = {}  -- ["player"|"target"] pct at last fire
Combat._groupMembers    = {}  -- accessible GUID -> { name, groupType }
Combat._hadLust         = nil
Combat._hadPowerInfusion = nil
Combat._auraStateInitialized = false
Combat._interruptSourceGUID = nil
Combat._interruptSpellID = nil
Combat._interruptExpiresAt = 0
local LOW_HEALTH_PCT    = 0.35
local EXECUTE_PCT       = 0.20
local RESOURCE_LOW_PCT  = 0.20

-- ── Callback helpers ──────────────────────────────────────────────────────────

local function AddCb(list, fn)
    if type(fn) ~= "function" then return nil end
    table.insert(list, fn)
    return function()
        for i = #list, 1, -1 do
            if list[i] == fn then
                table.remove(list, i)
                return
            end
        end
    end
end

local function Fire(list, ...)
    for _, fn in ipairs(list) do
        local ok, err = pcall(fn, ...)
        if not ok then RGX:Debug("[RGXCombat] Callback error: " .. tostring(err)) end
    end
end

local function IsUnitBelowThreshold(unit, valueFunc, maxFunc, threshold)
    local ok, isBelow = pcall(function()
        if type(valueFunc) ~= "function" or type(maxFunc) ~= "function" then return nil end
        local max = maxFunc(unit)
        if not max or max <= 0 then return nil end
        return ((valueFunc(unit) or 0) / max) < threshold
    end)
    if ok and type(isBelow) == "boolean" then
        return isBelow
    end
    return nil
end

local function GetUnitPowerState(unit)
    local ok, capped, low = pcall(function()
        if type(UnitPower) ~= "function" or type(UnitPowerMax) ~= "function" then return nil, nil end
        local max = UnitPowerMax(unit)
        if not max or max <= 0 then return nil, nil end
        local pct = (UnitPower(unit) or 0) / max
        return pct >= 1.0, pct < RESOURCE_LOW_PCT
    end)
    if ok then
        return capped, low
    end
    return nil, nil
end

-- ── Public callback registration ─────────────────────────────────────────────

-- Fired when the player enters combat (PLAYER_REGEN_DISABLED)
function Combat:OnEnter(fn)   return AddCb(self._onEnter, fn)         end

-- Fired when the player leaves combat (PLAYER_REGEN_ENABLED)
function Combat:OnLeave(fn)   return AddCb(self._onLeave, fn)         end

-- Fired when the player delivers a killing blow.
-- fn(victimName, victimGUID, victimIsPlayer)
function Combat:OnKill(fn)    return AddCb(self._onKill, fn)          end
Combat.OnKillingBlow = Combat.OnKill

-- Fired when the player dies.
function Combat:OnPlayerDied(fn) return AddCb(self._onPlayerDied, fn) end

-- Fired when another party or raid member dies. groupType is "party" or "raid".
-- fn(name, guid, groupType); name may be nil when the client restricts it.
function Combat:OnGroupMemberDied(fn) return AddCb(self._onGroupMemberDied, fn) end

-- Fired when a Bloodlust-class aura or its exhaustion debuff appears on the player.
-- fn(spellID) identifies the matching aura/debuff.
function Combat:OnBloodlust(fn) return AddCb(self._onBloodlust, fn) end

-- Fired when Power Infusion appears on the player.
function Combat:OnPowerInfusion(fn) return AddCb(self._onPowerInfusion, fn) end

-- Fired when the player or their pet successfully interrupts a target.
-- fn(spellID, unit) identifies the interrupt spell and interrupted unit.
function Combat:OnInterrupt(fn) return AddCb(self._onInterrupt, fn) end

-- Fired when the player takes damage.
-- fn(amount, spellName, school)
function Combat:OnPlayerDamaged(fn) return AddCb(self._onPlayerDamaged, fn) end

-- Fired when the player receives a heal.
-- fn(amount, spellName, overheal)
function Combat:OnPlayerHealed(fn) return AddCb(self._onPlayerHealed, fn) end

-- Fired when the player scores a critical hit.
-- fn(amount, spellName, isMelee)
function Combat:OnCrit(fn)    return AddCb(self._onCrit, fn)          end

-- Fired when the player scores a critical heal.
-- fn(amount, spellName)
function Combat:OnCritHeal(fn) return AddCb(self._onCritHeal, fn)     end

-- Fired when a heal crits ON the player (destination is the player).
-- fn(amount, spellName, sourceName)
function Combat:OnCritHealReceived(fn) return AddCb(self._onCritHealReceived, fn) end

-- Fired when the player's health drops below 35% (threshold crossing only).
-- fn(pct)  where pct is 0..1
function Combat:OnLowHealth(fn)       return AddCb(self._onLowHealth,      fn) end

-- Fired when the target's health drops below 20% (threshold crossing only).
-- fn(pct)
function Combat:OnExecuteWindow(fn)   return AddCb(self._onExecuteWindow,  fn) end

-- Fired when the player's primary resource reaches 100%.
-- fn()
function Combat:OnResourceCapped(fn)  return AddCb(self._onResourceCapped, fn) end

-- Fired when the player's primary resource drops below 20% (threshold crossing only).
-- fn(pct)
function Combat:OnResourceLow(fn)     return AddCb(self._onResourceLow,    fn) end

-- Fired when the player's target is cleared (PLAYER_TARGET_CHANGED, no unit).
-- fn()
function Combat:OnTargetLost(fn)      return AddCb(self._onTargetLost,     fn) end

-- Fired when a buff/proc aura is gained on the player (UNIT_AURA).
-- fn()
function Combat:OnProc(fn)            return AddCb(self._onProc,           fn) end

-- Fired at the end of a raid/dungeon encounter (any outcome).
-- fn(encounterID, encounterName, difficultyID, groupSize, success)
-- Fired at the start of a raid/dungeon encounter.
-- fn(encounterID, encounterName, difficultyID, groupSize)
function Combat:OnEncounterStart(fn)  return AddCb(self._onEncounterStart,   fn) end

function Combat:OnEncounterEnd(fn)    return AddCb(self._onEncounterEnd,     fn) end

-- Fired at the end of a raid/dungeon encounter when the group wins.
-- fn(encounterID, encounterName, difficultyID, groupSize)
function Combat:OnEncounterVictory(fn) return AddCb(self._onEncounterVictory, fn) end

-- Fired when a PvP match completes and the player is on the winning side.
-- fn()
function Combat:OnPvPVictory(fn)      return AddCb(self._onPvPVictory,      fn) end

-- ── State queries ─────────────────────────────────────────────────────────────

function Combat:IsInCombat()
    return self._inCombat
end

-- True when combat-log payload callbacks (OnKill, OnCrit, OnCritHeal,
-- OnPlayerDamaged, OnPlayerHealed) can fire on this client. False on Retail
-- 12.x, where addon registration of COMBAT_LOG_EVENT_UNFILTERED is rejected.
function Combat:HasCombatLogEvents()
    return RGX:HasCapability("combatLogEvent")
end

function Combat:GetDuration()
    if not self._inCombat then return 0 end
    return (GetTime and GetTime() or 0) - self._combatStartTime
end

-- ── Combat log parsing ────────────────────────────────────────────────────────
--
-- COMBAT_LOG_EVENT_UNFILTERED is registered ONLY on flavors where the client
-- accepts addon-side CLEU registration (Classic Era, TBC, Wrath/Titan,
-- Cataclysm, Mists). Retail 12.x rejects it via the protection layer, so the
-- event is never requested there. Callbacks that depend on combat-log payload
-- data (OnKill/OnKillingBlow, OnCrit, OnCritHeal, OnPlayerDamaged,
-- OnPlayerHealed) degrade to never firing on clients without the capability;
-- query Combat:HasCombatLogEvents() to detect that. All other Combat features
-- (combat state, health/resource thresholds, target/proc, encounter, PvP)
-- work independently of CLEU.

local PLAYER_GUID

local function GetPlayerGUID()
    if not PLAYER_GUID then
        PLAYER_GUID = UnitGUID and UnitGUID("player") or ""
    end
    return PLAYER_GUID
end

-- ── Accessible aura and group-death triggers ─────────────────────────────────

local LUST_AURA_IDS = {
    [2825] = true,   -- Bloodlust
    [32182] = true,  -- Heroism
    [80353] = true,  -- Time Warp
    [90355] = true,  -- Ancient Hysteria
    [264667] = true, -- Primal Rage
}
local LUST_DEBUFF_IDS = {
    [57723] = true,  -- Exhaustion (Heroism)
    [57724] = true,  -- Sated (Bloodlust)
    [80354] = true,  -- Temporal Displacement
    [95809] = true,  -- Insanity
    [264689] = true, -- Fatigued
    [390435] = true, -- Exhaustion (Fury of the Aspects)
}
local POWER_INFUSION_SPELL_ID = 10060

local function CanAccessValue(value)
    if value == nil then return false end
    local api = RGX and RGX.API
    if api and type(api.CanAccessValue) == "function" then
        return api.CanAccessValue(value) == true
    end
    return true
end

local function FindPlayerAura(spellIDs)
    if type(RGX.GetAuras) ~= "function" then return nil end
    local Auras = RGX:GetAuras()
    if not Auras or type(Auras.HasPlayerAura) ~= "function" then return nil end
    for spellID in pairs(spellIDs) do
        if Auras:HasPlayerAura(spellID) then return spellID end
    end
    return nil
end

local function RefreshSpecialAuras()
    local lust = FindPlayerAura(LUST_AURA_IDS) or FindPlayerAura(LUST_DEBUFF_IDS)
    local powerInfusion = FindPlayerAura({ [POWER_INFUSION_SPELL_ID] = true })
    if not Combat._auraStateInitialized then
        Combat._hadLust = lust
        Combat._hadPowerInfusion = powerInfusion
        Combat._auraStateInitialized = true
        return
    end
    if lust and not Combat._hadLust then
        Fire(Combat._onBloodlust, lust)
    end
    if powerInfusion and not Combat._hadPowerInfusion then
        Fire(Combat._onPowerInfusion)
    end
    Combat._hadLust = lust
    Combat._hadPowerInfusion = powerInfusion
end

local function CacheGroupMember(unit, groupType)
    if type(UnitGUID) ~= "function" then return end
    local guid = UnitGUID(unit)
    if not CanAccessValue(guid) then return end
    local name
    if type(UnitName) == "function" then
        local value = UnitName(unit)
        if CanAccessValue(value) then name = value end
    end
    Combat._groupMembers[guid] = { name = name, groupType = groupType }
end

local function UpdateGroupRoster()
    Combat._groupMembers = {}
    -- Raid entries intentionally run last: if a client exposes the same unit
    -- through both token families, the more specific raid classification wins.
    for index = 1, 4 do CacheGroupMember("party" .. index, "party") end
    for index = 1, 40 do CacheGroupMember("raid" .. index, "raid") end
end

local function OnUnitDied(unitGUID)
    if not CanAccessValue(unitGUID) then return end
    local member = Combat._groupMembers[unitGUID]
    if not member then return end
    local playerGUID = GetPlayerGUID()
    if type(playerGUID) ~= "string" or playerGUID == "" or unitGUID == playerGUID then return end
    Fire(Combat._onGroupMemberDied, member.name, unitGUID, member.groupType)
end

-- ── Interrupt correlation ─────────────────────────────────────────────────────

local INTERRUPT_SPELL_IDS = {
    [2139] = true, [1766] = true, [6552] = true, [15487] = true,
    [47528] = true, [96231] = true, [106839] = true, [116705] = true,
    [147362] = true, [183752] = true, [351338] = true, [31935] = true,
    [57994] = true, [78675] = true, [19647] = true, [132409] = true,
    [119914] = true, [89766] = true,
}
local INTERRUPT_WINDOW = 0.25

local function IsInterruptTargetUnit(unit)
    if not CanAccessValue(unit) or type(unit) ~= "string" then return false end
    return unit == "target" or unit == "mouseover" or unit == "focus"
        or unit:find("^nameplate") ~= nil or unit:find("^boss") ~= nil or unit:find("^arena") ~= nil
end

local function OnSpellcastSucceeded(unit, spellID)
    if (unit ~= "player" and unit ~= "pet") or not CanAccessValue(spellID) then return end
    if not INTERRUPT_SPELL_IDS[spellID] then return end
    local guid = UnitGUID and UnitGUID(unit) or nil
    if not CanAccessValue(guid) then return end
    Combat._interruptSourceGUID = guid
    Combat._interruptSpellID = spellID
    Combat._interruptExpiresAt = (GetTime and GetTime() or 0) + INTERRUPT_WINDOW
end

local function OnSpellcastStopped(unit, spellID, interruptedBy)
    if not IsInterruptTargetUnit(unit) or not Combat._interruptSourceGUID then return end
    if (GetTime and GetTime() or 0) > Combat._interruptExpiresAt then
        Combat._interruptSourceGUID = nil
        Combat._interruptSpellID = nil
        return
    end
    if CanAccessValue(interruptedBy) and interruptedBy ~= Combat._interruptSourceGUID then return end
    local sourceSpellID = Combat._interruptSpellID
    Combat._interruptSourceGUID = nil
    Combat._interruptSpellID = nil
    Fire(Combat._onInterrupt, sourceSpellID, unit)
end

-- COMBAT_LOG_EVENT_UNFILTERED subevent dispatch
local handlers = {}

-- Killing blow: sourceGUID == player, UNIT_DIED or PARTY_KILL
handlers["UNIT_DIED"] = function(...)
    local timestamp, subEvent, hideCaster,
          sourceGUID, sourceName, sourceFlags, sourceRaidFlags,
          destGUID, destName, destFlags, destRaidFlags = ...

    if sourceGUID == GetPlayerGUID() then
        local isPlayer = bit.band(destFlags or 0, COMBATLOG_OBJECT_TYPE_PLAYER) ~= 0
        Fire(Combat._onKill, destName, destGUID, isPlayer)
    end
end

handlers["PARTY_KILL"] = handlers["UNIT_DIED"]

-- Player died
handlers["UNIT_DIED_PLAYER"] = function(...)
    -- handled via PLAYER_DEAD event instead (more reliable)
end

-- Swing crits
handlers["SWING_DAMAGE"] = function(...)
    local timestamp, subEvent, hideCaster,
          sourceGUID, sourceName, sourceFlags, sourceRaidFlags,
          destGUID, destName, destFlags, destRaidFlags,
          amount, overkill, school, resisted, blocked, absorbed, critical = ...

    if sourceGUID == GetPlayerGUID() and critical then
        Fire(Combat._onCrit, amount, "Melee", true)
    end
end

-- Spell crits
handlers["SPELL_DAMAGE"]           = function(...)
    local timestamp, subEvent, hideCaster,
          sourceGUID, sourceName, sourceFlags, sourceRaidFlags,
          destGUID, destName, destFlags, destRaidFlags,
          spellId, spellName, spellSchool,
          amount, overkill, school, resisted, blocked, absorbed, critical = ...

    if sourceGUID == GetPlayerGUID() and critical then
        Fire(Combat._onCrit, amount, spellName, false)
    end
end
handlers["SPELL_PERIODIC_DAMAGE"] = handlers["SPELL_DAMAGE"]
handlers["RANGE_DAMAGE"]          = handlers["SPELL_DAMAGE"]

-- Critical heals
handlers["SPELL_HEAL"] = function(...)
    local timestamp, subEvent, hideCaster,
          sourceGUID, sourceName, sourceFlags, sourceRaidFlags,
          destGUID, destName, destFlags, destRaidFlags,
          spellId, spellName, spellSchool,
          amount, overheal, absorbed, critical = ...

    if critical then
        if sourceGUID == GetPlayerGUID() then
            Fire(Combat._onCritHeal, amount, spellName)
        end
        if destGUID == GetPlayerGUID() then
            Fire(Combat._onCritHealReceived, amount, spellName, sourceName)
        end
    end
end
handlers["SPELL_PERIODIC_HEAL"] = handlers["SPELL_HEAL"]

-- Player takes damage
handlers["SWING_DAMAGE_LANDED_PLAYER"] = function() end  -- placeholder

local function OnCombatLogEvent()
    -- Capture the payload exactly once per event. Calling
    -- CombatLogGetCurrentEventInfo repeatedly ran the API up to nine times
    -- per combat-log line on Classic flavors, which are the highest
    -- event-rate clients.
    local info = { CombatLogGetCurrentEventInfo() }

    local subEvent   = info[2]
    local sourceGUID = info[4]
    local destGUID   = info[8]

    local handler = handlers[subEvent]
    if handler then
        handler(unpack(info))
    end

    -- Player receives damage
    if destGUID == GetPlayerGUID() then
        if subEvent == "SWING_DAMAGE" or subEvent == "SPELL_DAMAGE"
            or subEvent == "SPELL_PERIODIC_DAMAGE" or subEvent == "RANGE_DAMAGE" then
            -- For SWING_DAMAGE the amount is at index 12; for spell/range
            -- events it is at 15, with the spell name at 13.
            local dmg = subEvent == "SWING_DAMAGE" and info[12] or info[15]
            local sn  = subEvent == "SWING_DAMAGE" and "Melee" or info[13]
            if dmg and dmg > 0 then
                Fire(Combat._onPlayerDamaged, dmg, sn)
            end
        end

        if subEvent == "SPELL_HEAL" or subEvent == "SPELL_PERIODIC_HEAL" then
            -- Heal payload: 15 amount, 16 overheal, 17 absorbed. The old
            -- code selected 16 into a throwaway and passed the absorbed
            -- amount (17) to consumers as overheal.
            Fire(Combat._onPlayerHealed, info[15], info[13], info[16])
        end
    end
end

-- ── Framework event wiring ────────────────────────────────────────────────────

function Combat:Init()
    if self._eventsInit then return end
    self._eventsInit = true

    -- If we're in combat, defer to PLAYER_REGEN_ENABLED.
    if InCombatLockdown and InCombatLockdown() then
        self._eventsInit = false
        RGX:RegisterEvent("PLAYER_REGEN_ENABLED", function()
            self:Init()
        end, "RGXCombat_Retry")
        return
    end

    PLAYER_GUID = nil  -- reset so it's fetched after login
    UpdateGroupRoster()
    RefreshSpecialAuras() -- seed aura state without emitting historical gains

    RGX:RegisterEvent("PLAYER_REGEN_DISABLED", function()
        Combat._inCombat = true
        Combat._combatStartTime = GetTime and GetTime() or 0
        Fire(Combat._onEnter)
    end)

    RGX:RegisterEvent("PLAYER_REGEN_ENABLED", function()
        Combat._inCombat = false
        Fire(Combat._onLeave)
    end)

    RGX:RegisterEvent("PLAYER_DEAD", function()
        Fire(Combat._onPlayerDied)
    end)

    RGX:RegisterEvent("UNIT_DIED", function(_, unitGUID)
        OnUnitDied(unitGUID)
    end)

    RGX:RegisterEvent("UNIT_SPELLCAST_SUCCEEDED", function(_, unit, _, spellID)
        OnSpellcastSucceeded(unit, spellID)
    end)

    RGX:RegisterEvent("UNIT_SPELLCAST_INTERRUPTED", function(_, unit, _, spellID, interruptedBy)
        OnSpellcastStopped(unit, spellID, interruptedBy)
    end)

    RGX:RegisterEvent("UNIT_SPELLCAST_CHANNEL_STOP", function(_, unit, _, spellID, interruptedBy)
        OnSpellcastStopped(unit, spellID, interruptedBy)
    end)

    RGX:RegisterEvent("GROUP_ROSTER_UPDATE", function()
        UpdateGroupRoster()
    end)

    RGX:RegisterEvent("PLAYER_ENTERING_WORLD", function()
        UpdateGroupRoster()
        RefreshSpecialAuras()
    end)

    if RGX:HasCapability("combatLogEvent") then
        RGX:RegisterEvent("COMBAT_LOG_EVENT_UNFILTERED", function(...)
            if not Combat._inCombat then return end
            OnCombatLogEvent(...)
        end)
    end

    RGX:RegisterEvent("PLAYER_LOGIN", function()
        PLAYER_GUID = UnitGUID and UnitGUID("player") or ""
        UpdateGroupRoster()
        RefreshSpecialAuras()
    end)

    -- Health threshold crossings
    RGX:RegisterEvent("UNIT_HEALTH", function(_, unit)
        if unit ~= "player" and unit ~= "target" then return end

        if unit == "player" then
            local isBelow = IsUnitBelowThreshold("player", UnitHealth, UnitHealthMax, LOW_HEALTH_PCT)
            if isBelow == nil then return end
            local prev = Combat._prevHealthPct["player"]
            if isBelow and prev ~= true then
                Fire(Combat._onLowHealth)
            end
            Combat._prevHealthPct["player"] = isBelow
        elseif unit == "target" then
            local isBelow = IsUnitBelowThreshold("target", UnitHealth, UnitHealthMax, EXECUTE_PCT)
            if isBelow == nil then return end
            local prev = Combat._prevHealthPct["target"]
            if isBelow and prev ~= true then
                Fire(Combat._onExecuteWindow)
            end
            Combat._prevHealthPct["target"] = isBelow
        end
    end)

    -- Target lost
    RGX:RegisterEvent("PLAYER_TARGET_CHANGED", function()
        if not UnitExists("target") then
            Combat._prevHealthPct["target"] = nil
            Fire(Combat._onTargetLost)
        else
            Combat._prevHealthPct["target"] = nil
        end
    end)

    -- Resource capped / low
    RGX:RegisterEvent("UNIT_POWER_UPDATE", function(_, unit)
        if unit ~= "player" then return end
        local capped, low = GetUnitPowerState("player")
        if capped then
            Fire(Combat._onResourceCapped)
        elseif low then
            Fire(Combat._onResourceLow)
        end
    end)

    -- Procs / auras. RGXAuras owns registration, payload validation and the
    -- accessible-only cache. Full snapshots deliberately emit no historical
    -- callbacks; delta notifications preserve the existing proc semantics.
    if type(RGX.GetAuras) == "function" then
        local Auras = RGX:GetAuras()
        if Auras and type(Auras.WatchUnit) == "function" then
            Auras:WatchUnit("player")
            local function OnAuraChanged(unit)
                if unit ~= "player" then return end
                RefreshSpecialAuras()
                Fire(Combat._onProc)
            end
            Auras:OnApplied(OnAuraChanged)
            Auras:OnUpdated(OnAuraChanged)
            Auras:OnRemoved(OnAuraChanged)
        end
    end

    -- Encounter start
    RGX:RegisterEvent("ENCOUNTER_START", function(_, encounterID, encounterName, difficultyID, groupSize)
        Fire(Combat._onEncounterStart, encounterID, encounterName, difficultyID, groupSize)
    end)

    -- Encounter end
    RGX:RegisterEvent("ENCOUNTER_END", function(_, encounterID, encounterName, difficultyID, groupSize, success)
        Fire(Combat._onEncounterEnd, encounterID, encounterName, difficultyID, groupSize, success)
        if success == 1 then
            Fire(Combat._onEncounterVictory, encounterID, encounterName, difficultyID, groupSize)
        end
    end)

    -- PvP victory. PVP_MATCH_COMPLETE passes the winning team index
    -- (Retail/Forever; the event is absent on Classic flavors). The
    -- outcome pattern is the one Blizzard ships in Blizzard_PVPMatch: the
    -- player's team index is GetBattlefieldArenaFaction(); the enemy is
    -- the opposite index; anything else is a draw and fires nothing.
    RGX:RegisterEvent("PVP_MATCH_COMPLETE", function(_, winner)
        if winner ~= nil and GetBattlefieldArenaFaction then
            if winner == GetBattlefieldArenaFaction() then
                Fire(Combat._onPvPVictory)
            end
        end
    end)

    -- Reset health tracking on combat transitions
    RGX:RegisterEvent("PLAYER_REGEN_DISABLED", function()
        Combat._prevHealthPct = {}
    end)
    RGX:RegisterEvent("PLAYER_REGEN_ENABLED", function()
        Combat._prevHealthPct = {}
    end)
end

-- ── Wire into framework ───────────────────────────────────────────────────────

_G.RGXCombat = Combat
RGX:RegisterModule("combat", Combat, { category = "game" })
