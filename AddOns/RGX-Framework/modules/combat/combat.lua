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
Combat._prevPowerState  = { capped = false, low = false, powerType = nil }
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

-- Demand-group starts/stops are assigned below, after the event wiring
-- helpers they reference. Forward locals keep callback registration able to
-- acquire a group before the tail of this file runs.
local StartEnter, StopEnter
local StartLeave, StopLeave
local StartEncounterStart, StopEncounterStart
local StartEncounterEnd, StopEncounterEnd
local StartPvPVictory, StopPvPVictory
local StartLowHealth, StopLowHealth
local StartExecuteWindow, StopExecuteWindow
local StartTargetLost, StopTargetLost
local StartPower, StopPower
local StartPlayerDied, StopPlayerDied
local StartGroupMemberDied, StopGroupMemberDied
local StartCombatLog, StopCombatLog
local StartInterrupt, StopInterrupt
local StartAuraWatch, StopAuraWatch

Combat._groupRefs = Combat._groupRefs or {}

local function AcquireGroup(name, start)
    local refs = Combat._groupRefs
    local count = (refs[name] or 0) + 1
    refs[name] = count
    if count == 1 and type(start) == "function" then start() end
end

local function ReleaseGroup(name, stop)
    local refs = Combat._groupRefs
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
    table.insert(list, fn)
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
        if not ok then RGX:Debug("[RGXCombat] Callback error: " .. tostring(err)) end
    end
end

local function CanAccessValue(value)
    if type(value) == "nil" then return false end
    local api = RGX and RGX.API
    if api and type(api.CanAccessValue) == "function" then
        return api.CanAccessValue(value) == true
    end
    return true
end

local function IsUnitBelowThreshold(unit, valueFunc, maxFunc, threshold)
    local ok, isBelow = pcall(function()
        if type(valueFunc) ~= "function" or type(maxFunc) ~= "function" then return nil end
        local value = valueFunc(unit)
        local max = maxFunc(unit)
        -- A pcall can contain a Lua error, but it cannot undo secret-value
        -- taint. Check access before either comparison or arithmetic.
        if not CanAccessValue(value) or not CanAccessValue(max) then return nil end
        if max <= 0 then return nil end
        return (value / max) < threshold
    end)
    if ok and type(isBelow) == "boolean" then
        return isBelow
    end
    return nil
end

local function GetUnitPowerState(unit)
    local ok, capped, low, powerType, pct = pcall(function()
        if type(UnitPower) ~= "function" or type(UnitPowerMax) ~= "function" then return nil, nil end
        local power = UnitPower(unit)
        local max = UnitPowerMax(unit)
        if not CanAccessValue(power) or not CanAccessValue(max) then return nil, nil end
        if max <= 0 then return nil, nil end
        local currentPowerType, powerToken
        if type(UnitPowerType) == "function" then
            currentPowerType, powerToken = UnitPowerType(unit)
        end
        pct = power / max
        return pct >= 1.0, pct < RESOURCE_LOW_PCT, powerToken or currentPowerType, pct
    end)
    if ok then
        return capped, low, powerType, pct
    end
    return nil, nil, nil, nil
end

local function SeedUnitPowerState(unit)
    local capped, low, powerType = GetUnitPowerState(unit)
    if capped == nil or low == nil then return end
    Combat._prevPowerState = { capped = capped, low = low, powerType = powerType }
end

local function CheckUnitPowerState(unit)
    local capped, low, powerType, pct = GetUnitPowerState(unit)
    if capped == nil or low == nil then return end

    local previous = Combat._prevPowerState
    if previous.powerType ~= powerType then
        -- A form/spec change introduces a new primary resource. Seed it without
        -- reporting a synthetic cap/low crossing from the previous resource.
        SeedUnitPowerState(unit)
        return
    end

    if capped and not previous.capped then
        Fire(Combat._onResourceCapped)
    elseif low and not previous.low then
        Fire(Combat._onResourceLow, pct)
    end
    previous.capped = capped
    previous.low = low
end

-- ── Public callback registration ─────────────────────────────────────────────

-- Fired when the player enters combat (PLAYER_REGEN_DISABLED)
function Combat:OnEnter(fn)   return AddCb(self._onEnter, fn, "enter", StartEnter, StopEnter) end

-- Fired when the player leaves combat (PLAYER_REGEN_ENABLED)
function Combat:OnLeave(fn)   return AddCb(self._onLeave, fn, "leave", StartLeave, StopLeave) end

-- Fired when the player delivers a killing blow.
-- fn(victimName, victimGUID, victimIsPlayer)
function Combat:OnKill(fn)    return AddCb(self._onKill, fn, "combatlog", StartCombatLog, StopCombatLog) end
Combat.OnKillingBlow = Combat.OnKill

-- Fired when the player dies.
function Combat:OnPlayerDied(fn) return AddCb(self._onPlayerDied, fn, "playerDied", StartPlayerDied, StopPlayerDied) end

-- Fired when another party or raid member dies. groupType is "party" or "raid".
-- fn(name, guid, groupType); name may be nil when the client restricts it.
function Combat:OnGroupMemberDied(fn) return AddCb(self._onGroupMemberDied, fn, "groupDied", StartGroupMemberDied, StopGroupMemberDied) end

-- Fired when a Bloodlust-class aura or its exhaustion debuff appears on the player.
-- fn(spellID) identifies the matching aura/debuff.
function Combat:OnBloodlust(fn) return AddCb(self._onBloodlust, fn, "aura", StartAuraWatch, StopAuraWatch) end

-- Fired when Power Infusion appears on the player.
function Combat:OnPowerInfusion(fn) return AddCb(self._onPowerInfusion, fn, "aura", StartAuraWatch, StopAuraWatch) end

-- Fired when the player or their pet successfully interrupts a target.
-- fn(spellID, unit) identifies the interrupt spell and interrupted unit.
function Combat:OnInterrupt(fn) return AddCb(self._onInterrupt, fn, "interrupt", StartInterrupt, StopInterrupt) end

-- Fired when the player takes damage.
-- fn(amount, spellName, school)
function Combat:OnPlayerDamaged(fn) return AddCb(self._onPlayerDamaged, fn, "combatlog", StartCombatLog, StopCombatLog) end

-- Fired when the player receives a heal.
-- fn(amount, spellName, overheal)
function Combat:OnPlayerHealed(fn) return AddCb(self._onPlayerHealed, fn, "combatlog", StartCombatLog, StopCombatLog) end

-- Fired when the player scores a critical hit.
-- fn(amount, spellName, isMelee)
function Combat:OnCrit(fn)    return AddCb(self._onCrit, fn, "combatlog", StartCombatLog, StopCombatLog) end

-- Fired when the player scores a critical heal.
-- fn(amount, spellName)
function Combat:OnCritHeal(fn) return AddCb(self._onCritHeal, fn, "combatlog", StartCombatLog, StopCombatLog) end

-- Fired when a heal from any source crits ON the player.
-- fn(amount, spellName, sourceName)
function Combat:OnCritHealReceived(fn) return AddCb(self._onCritHealReceived, fn, "combatlog", StartCombatLog, StopCombatLog) end

-- Fired when the player's health drops below 35% (threshold crossing only).
-- fn(pct)  where pct is 0..1
function Combat:OnLowHealth(fn)       return AddCb(self._onLowHealth,      fn, "lowHealth", StartLowHealth, StopLowHealth) end

-- Fired when the target's health drops below 20% (threshold crossing only).
-- fn(pct)
function Combat:OnExecuteWindow(fn)   return AddCb(self._onExecuteWindow,  fn, "executeWindow", StartExecuteWindow, StopExecuteWindow) end

-- Fired when the player's primary resource reaches 100%.
-- fn()
function Combat:OnResourceCapped(fn)  return AddCb(self._onResourceCapped, fn, "power", StartPower, StopPower) end

-- Fired when the player's primary resource drops below 20% (threshold crossing only).
-- fn(pct)
function Combat:OnResourceLow(fn)     return AddCb(self._onResourceLow,    fn, "power", StartPower, StopPower) end

-- Fired when the player's target is cleared (PLAYER_TARGET_CHANGED, no unit).
-- fn()
function Combat:OnTargetLost(fn)      return AddCb(self._onTargetLost,     fn, "targetLost", StartTargetLost, StopTargetLost) end

-- Fired when a buff/proc aura is gained on the player (UNIT_AURA).
-- fn()
function Combat:OnProc(fn)            return AddCb(self._onProc,           fn, "aura", StartAuraWatch, StopAuraWatch) end

-- Fired at the start of a raid/dungeon encounter (boss pull).
-- fn(encounterID, encounterName, difficultyID, groupSize)
function Combat:OnEncounterStart(fn) return AddCb(self._onEncounterStart, fn, "encounterStart", StartEncounterStart, StopEncounterStart) end

-- Fired at the end of a raid/dungeon encounter (any outcome).
-- fn(encounterID, encounterName, difficultyID, groupSize, success)
function Combat:OnEncounterEnd(fn)    return AddCb(self._onEncounterEnd,     fn, "encounterEnd", StartEncounterEnd, StopEncounterEnd) end

-- Fired at the end of a raid/dungeon encounter when the group wins.
-- fn(encounterID, encounterName, difficultyID, groupSize)
function Combat:OnEncounterVictory(fn) return AddCb(self._onEncounterVictory, fn, "encounterEnd", StartEncounterEnd, StopEncounterEnd) end

-- Fired when a PvP match completes and the player is on the winning side.
-- fn()
function Combat:OnPvPVictory(fn)      return AddCb(self._onPvPVictory,      fn, "pvpVictory", StartPvPVictory, StopPvPVictory) end

-- ── State queries ─────────────────────────────────────────────────────────────

function Combat:IsInCombat()
    if type(InCombatLockdown) == "function" then
        local ok, value = pcall(InCombatLockdown)
        if ok and type(value) == "boolean" then return value end
    end
    return self._inCombat == true
end

-- True when combat-log payload callbacks (OnKill, OnCrit, OnCritHeal,
-- OnCritHealReceived, OnPlayerDamaged, OnPlayerHealed) can fire on this client.
-- False on Retail 12.x and clients that expose CLEU only as a restricted
-- callback event rather than the legacy frame-event contract.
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
-- Cataclysm, Mists and legacy Forever surfaces). Retail 12.x and callback-only
-- Forever surfaces cannot use this legacy frame-event parser,
-- so the event is never requested there. Callbacks that depend on combat-log payload
-- data (OnKill/OnKillingBlow, OnCrit, OnCritHeal, OnCritHealReceived,
-- OnPlayerDamaged, OnPlayerHealed) degrade to never firing on clients without the capability;
-- query Combat:HasCombatLogEvents() to detect that. Payloads are filtered by the
-- player's GUID rather than combat state, so self-heals and periodic effects still
-- count outside combat. All other Combat features work independently of CLEU.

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

    if sourceGUID == GetPlayerGUID() and critical then
        Fire(Combat._onCritHeal, amount, spellName)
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
            -- Heal payload: 15 amount, 16 overheal, 17 absorbed, 18 critical.
            -- The old code selected 16 into a throwaway and passed the absorbed
            -- amount (17) to consumers as overheal.
            Fire(Combat._onPlayerHealed, info[15], info[13], info[16])
            if info[18] then
                Fire(Combat._onCritHealReceived, info[15], info[13], info[5])
            end
        end
    end
end

-- ── Framework event wiring ────────────────────────────────────────────────────

StartEnter = function()
    RGX:RegisterEvent("PLAYER_REGEN_DISABLED", function()
        Combat._inCombat = true
        Combat._combatStartTime = GetTime and GetTime() or 0
        Combat._prevHealthPct = {}
        Fire(Combat._onEnter)
    end, "RGXCombat_Enter")
end

StopEnter = function()
    RGX:UnregisterEvent("PLAYER_REGEN_DISABLED", "RGXCombat_Enter")
    Combat._inCombat = false
    Combat._prevHealthPct = {}
end

StartLeave = function()
    RGX:RegisterEvent("PLAYER_REGEN_ENABLED", function()
        Combat._inCombat = false
        Combat._prevHealthPct = {}
        Fire(Combat._onLeave)
    end, "RGXCombat_Leave")
end

StopLeave = function()
    RGX:UnregisterEvent("PLAYER_REGEN_ENABLED", "RGXCombat_Leave")
end

StartEncounterStart = function()
    RGX:RegisterEvent("ENCOUNTER_START", function(_, encounterID, encounterName, difficultyID, groupSize)
        Fire(Combat._onEncounterStart, encounterID, encounterName, difficultyID, groupSize)
    end, "RGXCombat_EncounterStart")
end

StopEncounterStart = function()
    RGX:UnregisterEvent("ENCOUNTER_START", "RGXCombat_EncounterStart")
end

StartEncounterEnd = function()
    RGX:RegisterEvent("ENCOUNTER_END", function(_, encounterID, encounterName, difficultyID, groupSize, success)
        Fire(Combat._onEncounterEnd, encounterID, encounterName, difficultyID, groupSize, success)
        if success == 1 then
            Fire(Combat._onEncounterVictory, encounterID, encounterName, difficultyID, groupSize)
        end
    end, "RGXCombat_EncounterEnd")
end

StopEncounterEnd = function()
    RGX:UnregisterEvent("ENCOUNTER_END", "RGXCombat_EncounterEnd")
end

StartPvPVictory = function()
    RGX:RegisterEvent("PVP_MATCH_COMPLETE", function(_, winner)
        if winner ~= nil and GetBattlefieldArenaFaction then
            if winner == GetBattlefieldArenaFaction() then
                Fire(Combat._onPvPVictory)
            end
        end
    end, "RGXCombat_PvPVictory")
end

StopPvPVictory = function()
    RGX:UnregisterEvent("PVP_MATCH_COMPLETE", "RGXCombat_PvPVictory")
end

StartLowHealth = function()
    RGX:RegisterUnitEvent("UNIT_HEALTH", "player", function()
        local isBelow = IsUnitBelowThreshold("player", UnitHealth, UnitHealthMax, LOW_HEALTH_PCT)
        if isBelow == nil then return end
        local prev = Combat._prevHealthPct["player"]
        if isBelow and prev ~= true then
            Fire(Combat._onLowHealth)
        end
        Combat._prevHealthPct["player"] = isBelow
    end, "RGXCombat_LowHealth")
end

StopLowHealth = function()
    RGX:UnregisterUnitEvent("UNIT_HEALTH", "RGXCombat_LowHealth")
    Combat._prevHealthPct["player"] = nil
end

StartExecuteWindow = function()
    RGX:RegisterUnitEvent("UNIT_HEALTH", "target", function()
        local isBelow = IsUnitBelowThreshold("target", UnitHealth, UnitHealthMax, EXECUTE_PCT)
        if isBelow == nil then return end
        local prev = Combat._prevHealthPct["target"]
        if isBelow and prev ~= true then
            Fire(Combat._onExecuteWindow)
        end
        Combat._prevHealthPct["target"] = isBelow
    end, "RGXCombat_ExecuteWindow")
end

StopExecuteWindow = function()
    RGX:UnregisterUnitEvent("UNIT_HEALTH", "RGXCombat_ExecuteWindow")
    Combat._prevHealthPct["target"] = nil
end

StartTargetLost = function()
    RGX:RegisterEvent("PLAYER_TARGET_CHANGED", function()
        if not UnitExists("target") then
            Combat._prevHealthPct["target"] = nil
            Fire(Combat._onTargetLost)
        else
            Combat._prevHealthPct["target"] = nil
        end
    end, "RGXCombat_TargetLost")
end

StopTargetLost = function()
    RGX:UnregisterEvent("PLAYER_TARGET_CHANGED", "RGXCombat_TargetLost")
    Combat._prevHealthPct["target"] = nil
end

StartPower = function()
    SeedUnitPowerState("player")
    local function OnPowerChanged(_, unit)
        if unit ~= "player" then return end
        CheckUnitPowerState("player")
    end
    RGX:RegisterUnitEvent("UNIT_POWER_UPDATE", "player", OnPowerChanged, "RGXCombat_PowerUpdate")
    RGX:RegisterUnitEvent("UNIT_POWER_FREQUENT", "player", OnPowerChanged, "RGXCombat_PowerFrequent")
end

StopPower = function()
    RGX:UnregisterUnitEvent("UNIT_POWER_UPDATE", "RGXCombat_PowerUpdate")
    RGX:UnregisterUnitEvent("UNIT_POWER_FREQUENT", "RGXCombat_PowerFrequent")
    Combat._prevPowerState = { capped = false, low = false, powerType = nil }
end

StartPlayerDied = function()
    RGX:RegisterEvent("PLAYER_DEAD", function()
        Fire(Combat._onPlayerDied)
    end, "RGXCombat_PlayerDied")
end

StopPlayerDied = function()
    RGX:UnregisterEvent("PLAYER_DEAD", "RGXCombat_PlayerDied")
end

StartGroupMemberDied = function()
    UpdateGroupRoster()
    RGX:RegisterEvent("GROUP_ROSTER_UPDATE", function()
        UpdateGroupRoster()
    end, "RGXCombat_Roster")
    RGX:RegisterEvent("UNIT_DIED", function(_, unitGUID)
        OnUnitDied(unitGUID)
    end, "RGXCombat_UnitDied")
end

StopGroupMemberDied = function()
    RGX:UnregisterEvent("GROUP_ROSTER_UPDATE", "RGXCombat_Roster")
    RGX:UnregisterEvent("UNIT_DIED", "RGXCombat_UnitDied")
    Combat._groupMembers = {}
end

StartCombatLog = function()
    if not RGX:HasCapability("combatLogEvent") then return end
    RGX:RegisterEvent("COMBAT_LOG_EVENT_UNFILTERED", function(...)
        OnCombatLogEvent(...)
    end, "RGXCombat_Log")
end

StopCombatLog = function()
    RGX:UnregisterEvent("COMBAT_LOG_EVENT_UNFILTERED", "RGXCombat_Log")
end

StartInterrupt = function()
    RGX:RegisterUnitEvent("UNIT_SPELLCAST_SUCCEEDED", { "player", "pet" }, function(_, unit, _, spellID)
        OnSpellcastSucceeded(unit, spellID)
    end, "RGXCombat_CastSucceeded")

    RGX:RegisterEvent("UNIT_SPELLCAST_INTERRUPTED", function(_, unit, _, spellID, interruptedBy)
        OnSpellcastStopped(unit, spellID, interruptedBy)
    end, "RGXCombat_CastInterrupted")

    RGX:RegisterEvent("UNIT_SPELLCAST_CHANNEL_STOP", function(_, unit, _, spellID, interruptedBy)
        OnSpellcastStopped(unit, spellID, interruptedBy)
    end, "RGXCombat_ChannelStop")
end

StopInterrupt = function()
    RGX:UnregisterUnitEvent("UNIT_SPELLCAST_SUCCEEDED", "RGXCombat_CastSucceeded")
    RGX:UnregisterEvent("UNIT_SPELLCAST_INTERRUPTED", "RGXCombat_CastInterrupted")
    RGX:UnregisterEvent("UNIT_SPELLCAST_CHANNEL_STOP", "RGXCombat_ChannelStop")
    Combat._interruptSourceGUID = nil
    Combat._interruptSpellID = nil
end

local auraStopCallbacks

StartAuraWatch = function()
    if type(RGX.GetAuras) ~= "function" then return end
    local Auras = RGX:GetAuras()
    if not Auras then return end

    Combat._auraStateInitialized = false
    RefreshSpecialAuras() -- seed without emitting historical gains

    if type(Auras.WatchUnit) == "function" then
        Auras:WatchUnit("player")
    end

    if type(Auras.OnApplied) ~= "function" then return end
    local function OnAuraChanged(unit)
        if unit ~= "player" then return end
        RefreshSpecialAuras()
        Fire(Combat._onProc)
    end

    local disposers = {}
    disposers[#disposers + 1] = Auras:OnApplied(OnAuraChanged)
    disposers[#disposers + 1] = Auras:OnUpdated(OnAuraChanged)
    disposers[#disposers + 1] = Auras:OnRemoved(OnAuraChanged)
    auraStopCallbacks = disposers
end

StopAuraWatch = function()
    if type(auraStopCallbacks) == "table" then
        for _, dispose in ipairs(auraStopCallbacks) do
            if type(dispose) == "function" then dispose() end
        end
    end
    auraStopCallbacks = nil

    if type(RGX.GetAuras) == "function" then
        local Auras = RGX:GetAuras()
        if Auras and type(Auras.UnwatchUnit) == "function" then
            Auras:UnwatchUnit("player")
        end
    end

    Combat._auraStateInitialized = false
    Combat._hadLust = nil
    Combat._hadPowerInfusion = nil
end

-- Explicit legacy startup is satisfied by demand acquisition: registering a
-- callback already starts its group, so Init has no eager work to do. It
-- remains a safe no-op for consumers that call it before registering.
function Combat:Init()
    self._eventsInit = true
end

-- ── Wire into framework ───────────────────────────────────────────────────────

_G.RGXCombat = Combat
RGX:RegisterModule("combat", Combat, { category = "game" })
