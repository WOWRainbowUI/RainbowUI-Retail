--=====================================================================================
-- RGX-Framework | RGXAuras
-- Aura scanning and watching through an accessible-only boundary.
-- Generalizes the PlayerHasAuraSpellID pattern proven in production consumers and is
-- the core aura-trigger primitive for rgx-mod.
--
-- Built against the six pinned client-source baselines documented in AURAS.md.
-- Potentially secret event values and AuraData remain opaque until Blizzard's
-- access and aura-specific predicates approve them. Denied or unverifiable data
-- is never indexed, compared, cached, formatted, or forwarded to consumers.
--
-- Usage (zero boilerplate):
--   local Auras = RGX:GetAuras()
--
--   -- Player fast path (always taint-safe)
--   if Auras:HasPlayerAura(33264) then ... end
--   local data = Auras:GetPlayerAura(160599)
--
--   -- Any-unit results are delivered only while their aura data is accessible.
--   if Auras:HasAura(spellId, "target") then ... end
--   Auras:IterateAuras("target", "HARMFUL", function(aura) ... end)
--
--   -- Watch a unit and react to changes (incremental UNIT_AURA cache)
--   Auras:WatchUnit("target")
--   Auras:OnApplied(function(unit, aura) ... end)
--   Auras:OnRemoved(function(unit, auraInstanceID) ... end)
--   Auras:OnUpdated(function(unit, aura) ... end)
--=====================================================================================

local addonName, RGX = ...

local Auras = {}

-- Watched-unit caches contain only predicate-approved snapshots. A denied event
-- invalidates and empties the cache without synthesizing removal callbacks.
Auras._cache      = {}
Auras._watched    = {}
Auras._onApplied  = {}
Auras._onRemoved  = {}
Auras._onUpdated  = {}
Auras._generations = {}
Auras._callbackQueue = {}
Auras._dispatchingCallbacks = false
Auras._explicit = {}          -- [unit] = true when WatchUnit owns the watch
Auras._implicit = {}          -- [unit] = true when a callback group owns the watch

-- ── Callback helpers (house pattern: AddCb returns an unsubscribe closure) ────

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

local function CanAccessValue(value)
    local api = RGX.API
    return type(api) == "table"
        and type(api.CanAccessValue) == "function"
        and api.CanAccessValue(value) == true
end

local function CanAccessTable(value)
    local api = RGX.API
    return type(api) == "table"
        and type(api.CanAccessTable) == "function"
        and api.CanAccessTable(value) == true
end

local function DebugError(prefix, err)
    if CanAccessValue(err) then
        RGX:Debug(prefix .. tostring(err))
    else
        RGX:Debug(prefix .. "<inaccessible error>")
    end
end

local function NextGeneration(unit)
    local generation = (Auras._generations[unit] or 0) + 1
    Auras._generations[unit] = generation
    return generation
end

local function IsCurrentBatch(batch)
    local cache = Auras._cache[batch.unit]
    return type(cache) == "table"
        and cache.valid == true
        and cache.generation == batch.generation
end

local function QueueCallbacks(unit, generation, actions)
    if #actions == 0 then return end
    Auras._callbackQueue[#Auras._callbackQueue + 1] = {
        unit = unit,
        generation = generation,
        actions = actions,
    }
    if Auras._dispatchingCallbacks then return end

    Auras._dispatchingCallbacks = true
    local index = 1
    while index <= #Auras._callbackQueue do
        local batch = Auras._callbackQueue[index]
        index = index + 1
        for _, action in ipairs(batch.actions) do
            if not IsCurrentBatch(batch) then break end
            for _, fn in ipairs(action.callbacks) do
                if not IsCurrentBatch(batch) then break end
                local ok, err = pcall(fn, batch.unit, action.value)
                if not ok then DebugError("[RGXAuras] Callback error: ", err) end
            end
        end
    end
    Auras._callbackQueue = {}
    Auras._dispatchingCallbacks = false
end

local function NormalizeUnit(unit)
    if type(unit) == "nil" then
        return "player"
    end
    if not CanAccessValue(unit) or type(unit) ~= "string" or unit == "" then
        return nil
    end
    return unit
end

local function IsValidSpellID(spellID)
    return CanAccessValue(spellID) and type(spellID) == "number"
end

local function IsValidInstanceID(auraInstanceID)
    return CanAccessValue(auraInstanceID)
        and type(auraInstanceID) == "number"
        and auraInstanceID == auraInstanceID
        and auraInstanceID > 0
        and auraInstanceID < math.huge
end

local function IsIndexQueryAccessible(unit, index, filter)
    local predicate = RGX.API and RGX.API.ShouldUnitAuraIndexBeSecret
    if type(predicate) ~= "function" then return false end
    local ok, secret = pcall(predicate, unit, index, filter)
    return ok and CanAccessValue(secret) and secret == false
end

local function IsInstanceQueryAccessible(unit, auraInstanceID)
    local predicate = RGX.API and RGX.API.ShouldUnitAuraInstanceBeSecret
    return type(predicate) == "function" and predicate(unit, auraInstanceID) == false
end

-- ── Guarded C_UnitAuras access ────────────────────────────────────────────────

local function SafeGetPlayerAuraBySpellID(spellId)
    if not IsValidSpellID(spellId) then return nil end
    local getter = RGX.API and RGX.API.GetPlayerAuraBySpellID
    if type(getter) ~= "function" then return nil end
    local ok, auraData = pcall(getter, spellId)
    if not ok or type(auraData) == "nil" or not CanAccessTable(auraData) then
        return nil
    end
    return auraData
end

local function SafeGetAuraDataByIndex(unit, index, filter)
    if not IsIndexQueryAccessible(unit, index, filter) then
        return nil, "restricted"
    end
    local getter = RGX.API and RGX.API.UnitAura
    if type(getter) ~= "function" then return nil, "restricted" end
    local ok, auraData, accessStatus = pcall(getter, unit, index, filter)
    if not ok then return nil, "restricted" end
    if accessStatus == "restricted" then return nil, "restricted" end
    if type(auraData) == "nil" then
        return nil, accessStatus == "missing" and "missing" or "restricted"
    end
    if not CanAccessTable(auraData) then return nil, "restricted" end
    return auraData, "accessible"
end

local function SafeGetAuraDataByInstanceID(unit, auraInstanceID)
    if not IsValidInstanceID(auraInstanceID)
        or not IsInstanceQueryAccessible(unit, auraInstanceID) then
        return nil, "restricted"
    end
    local getter = RGX.API and RGX.API.GetAuraDataByInstanceID
    if type(getter) ~= "function" then return nil, "restricted" end
    local ok, auraData, accessStatus = pcall(getter, unit, auraInstanceID)
    if not ok then return nil, "restricted" end
    if accessStatus == "restricted" then return nil, "restricted" end
    if type(auraData) == "nil" then
        return nil, accessStatus == "missing" and "missing" or "restricted"
    end
    if not CanAccessTable(auraData) then return nil, "restricted" end
    return auraData, "accessible"
end

local function AuraMatchesSpellID(auraData, spellId)
    if not CanAccessTable(auraData) then return false end
    local auraSpellID = auraData.spellId
    return CanAccessValue(auraSpellID)
        and type(auraSpellID) == "number"
        and auraSpellID == spellId
end

-- ── Query API ─────────────────────────────────────────────────────────────────

-- The native player lookup is AllowedWhenTainted and RequiresNonSecretAura, so
-- a restricted match is represented as no result rather than exposed data.
function Auras:GetPlayerAura(spellId)
    return SafeGetPlayerAuraBySpellID(spellId)
end

function Auras:HasPlayerAura(spellId)
    return type(SafeGetPlayerAuraBySpellID(spellId)) ~= "nil"
end

-- ── Tri-state readiness (fail-closed) ────────────────────────────────────────
-- For rules like "PW:S ready" that require a cooldown to be provably idle and a
-- locked aura to be provably absent. On clients with restricted combat data,
-- comparison of secret values throws; predicates exist to decide before
-- comparing, so restricted data reads answer "unknown" and callers fail closed.
--
--   Auras:CooldownState(spellID)                  -> "idle" | "active" | "unknown"
--   Auras:AuraState(unit, spellID[, filter])      -> "present" | "absent" | "unknown"
--   Auras:CastReadiness(spellID, blockedAuraID)   -> "ready" | "blocked" | "unknown"
--     ready    cooldown idle AND blocked aura absent (both proven)
--     blocked  cooldown active OR blocked aura present
--     unknown  either half was restricted/unavailable (treat as blocked: no alert)

function Auras:CooldownState(spellID)
    if not IsValidInstanceID(spellID) then return "unknown" end
    local predicate = RGX.API and RGX.API.ShouldSpellCooldownBeSecret
    if type(predicate) ~= "function" then return "unknown" end
    local ok, secret = pcall(predicate, spellID)
    if not ok or not CanAccessValue(secret) or secret ~= false then return "unknown" end

    -- Prefer the modern table result; normalize the legacy tuple only after
    -- the query has passed the same capability/secrecy boundary.
    local getter = C_Spell and C_Spell.GetSpellCooldown
    local modern = type(getter) == "function"
    if not modern then getter = GetSpellCooldown end
    if type(getter) ~= "function" then return "unknown" end
    local info, duration, enabled, modRate
    ok, info, duration, enabled, modRate = pcall(getter, spellID)
    if not ok then return "unknown" end
    local startTime = info
    if modern then
        if not CanAccessTable(info) then return "unknown" end
        startTime, duration, enabled, modRate = info.startTime, info.duration, info.isEnabled, info.modRate
    end
    if not CanAccessValue(startTime) or not CanAccessValue(duration)
        or not CanAccessValue(enabled) then return "unknown" end
    if type(startTime) ~= "number" or type(duration) ~= "number"
        or startTime ~= startTime or duration ~= duration
        or startTime < 0 or duration < 0
        or startTime >= math.huge or duration >= math.huge then return "unknown" end
    if modern then
        if type(enabled) ~= "boolean" then return "unknown" end
        if enabled == false then return "active" end
    else
        if type(enabled) ~= "number" or (enabled ~= 0 and enabled ~= 1) then return "unknown" end
        if enabled == 0 then return "active" end
    end
    if type(modRate) ~= "nil" then
        if not CanAccessValue(modRate) or type(modRate) ~= "number"
            or modRate ~= modRate or modRate <= 0 or modRate >= math.huge then return "unknown" end
    end
    if duration == 0 then return "idle" end
    -- A modified clock is left active until Blizzard reports zero duration;
    -- do not manufacture an expiry using an assumed rate conversion.
    if type(modRate) ~= "nil" and modRate ~= 1 then return "active" end
    if type(GetTime) ~= "function" then return "unknown" end
    local timeOK, now = pcall(GetTime)
    if not timeOK or not CanAccessValue(now) or type(now) ~= "number"
        or now ~= now or now < 0 or now >= math.huge then return "unknown" end
    if startTime > 0 and (startTime + duration) <= now then return "idle" end
    return "active"
end

function Auras:AuraState(unit, spellID, filter)
    if not IsValidInstanceID(spellID) then return "unknown" end
    unit = NormalizeUnit(unit)
    if type(unit) == "nil" then return "unknown" end
    local filters
    if type(filter) == "nil" then
        filters = { "HELPFUL", "HARMFUL" }
    elseif CanAccessValue(filter) and type(filter) == "string" and filter ~= "" then
        filters = { filter }
    else
        return "unknown"
    end
    -- RequiresNonSecretAura spell lookups can hide restricted matches. Only a
    -- complete guarded index scan proves absence in the requested filters.
    for _, auraFilter in ipairs(filters) do
        local index = 1
        while true do
            local aura, status = SafeGetAuraDataByIndex(unit, index, auraFilter)
            if status == "missing" then break end
            if status ~= "accessible" then return "unknown" end
            local auraSpellID = aura.spellId
            if not CanAccessValue(auraSpellID) or type(auraSpellID) ~= "number" then
                return "unknown"
            end
            if auraSpellID == spellID then return "present" end
            index = index + 1
        end
    end
    return "absent"
end

function Auras:CastReadiness(spellID, blockedAuraSpellID)
    local cooldown = self:CooldownState(spellID)
    local aura = "absent"
    if type(blockedAuraSpellID) ~= "nil" then
        aura = self:AuraState("player", blockedAuraSpellID)
    end
    if cooldown == "unknown" or aura == "unknown" then return "unknown" end
    if cooldown == "active" or aura == "present" then return "blocked" end
    return "ready"
end

local function IterateAccessibleAuras(unit, filters, callback)
    local visited = 0
    for _, f in ipairs(filters) do
        local index = 1
        while true do
            local auraData, status = SafeGetAuraDataByIndex(unit, index, f)
            if status == "missing" then break end
            if status ~= "accessible" then return visited, false end

            visited = visited + 1
            local ok, keepGoing = pcall(callback, auraData)
            if not ok then
                DebugError("[RGXAuras] IterateAuras callback error: ", keepGoing)
            elseif type(keepGoing) ~= "nil" then
                if not CanAccessValue(keepGoing) then return visited, false end
                if keepGoing == false then return visited, true end
            end
            index = index + 1
        end
    end
    return visited, true
end

-- Enumerate accessible aura snapshots. A restricted or unverifiable entry ends
-- the scan before it can reach the callback.
function Auras:IterateAuras(unit, filter, callback)
    if type(callback) ~= "function" then return 0 end
    unit = NormalizeUnit(unit)
    if type(unit) == "nil" then return 0 end

    local filters
    if type(filter) == "nil" then
        filters = { "HELPFUL", "HARMFUL" }
    elseif CanAccessValue(filter) and type(filter) == "string" and filter ~= "" then
        filters = { filter }
    else
        return 0
    end

    local visited = IterateAccessibleAuras(unit, filters, callback)
    return visited
end

-- Find an accessible aura by spellId. Current Retail/Classic clients provide a
-- RequiresNonSecretAura lookup; verified legacy clients use the guarded scan.
function Auras:GetAura(spellId, unit)
    if not IsValidSpellID(spellId) then return nil end
    unit = NormalizeUnit(unit)
    if type(unit) == "nil" then return nil end

    if unit == "player" then
        return SafeGetPlayerAuraBySpellID(spellId)
    end

    if RGX:HasCapability("unitAuraBySpell") then
        local getter = RGX.API and RGX.API.GetUnitAuraBySpellID
        if type(getter) ~= "function" then return nil end
        local ok, auraData = pcall(getter, unit, spellId)
        if not ok or type(auraData) == "nil" or not CanAccessTable(auraData) then
            return nil
        end
        return auraData
    end

    local found = nil
    self:IterateAuras(unit, nil, function(auraData)
        if AuraMatchesSpellID(auraData, spellId) then
            found = auraData
            return false
        end
    end)
    return found
end

function Auras:HasAura(spellId, unit)
    return type(self:GetAura(spellId, unit)) ~= "nil"
end

-- ── Watching (incremental UNIT_AURA cache) ────────────────────────────────────

local function RebuildUnitCache(unit)
    local byInstance = {}
    local cacheSafe = true
    local _, complete = IterateAccessibleAuras(unit, { "HELPFUL", "HARMFUL" }, function(auraData)
        local id = auraData.auraInstanceID
        if type(id) == "nil" then return end
        if not IsValidInstanceID(id) or not IsInstanceQueryAccessible(unit, id) then
            cacheSafe = false
            return false
        end
        byInstance[id] = auraData
    end)

    if not complete or not cacheSafe then
        Auras._cache[unit] = {
            byInstance = {},
            valid = false,
            generation = NextGeneration(unit),
        }
        return false
    end

    Auras._cache[unit] = {
        byInstance = byInstance,
        valid = true,
        generation = NextGeneration(unit),
    }
    return true
end

local function InvalidateUnitCache(unit)
    Auras._cache[unit] = {
        byInstance = {},
        valid = false,
        generation = NextGeneration(unit),
    }
end

local function InvalidateWatchedCaches()
    for unit in pairs(Auras._watched) do
        InvalidateUnitCache(unit)
    end
end

local function EnsureRestrictedEventGuard()
    if Auras._restrictedEventGuard then return true end
    local handlerID = RGX:RegisterEvent("UNIT_AURA", function(_, eventUnit)
        if not CanAccessValue(eventUnit) then
            InvalidateWatchedCaches()
        end
    end, "RGXAuras_RestrictedGuard")
    if type(handlerID) ~= "string" then return false end
    Auras._restrictedEventGuard = handlerID
    return true
end

local function ReleaseRestrictedEventGuard()
    if not Auras._restrictedEventGuard then return end
    RGX:UnregisterEvent("UNIT_AURA", "RGXAuras_RestrictedGuard")
    Auras._restrictedEventGuard = nil
end

local function IsAuraEventAccessible()
    local predicate = RGX.API and RGX.API.ShouldAurasBeSecret
    return type(predicate) == "function" and predicate() == false
end

local function ReadIDList(values)
    if type(values) == "nil" then return {}, true end
    if not CanAccessTable(values) then return nil, false end

    local result = {}
    for _, id in ipairs(values) do
        if not IsValidInstanceID(id) then return nil, false end
        result[#result + 1] = id
    end
    return result, true
end

local function ReadAddedAuras(unit, values)
    if type(values) == "nil" then return {}, true end
    if not CanAccessTable(values) then return nil, false end

    local result = {}
    for _, auraData in ipairs(values) do
        if not CanAccessTable(auraData) then return nil, false end
        local id = auraData.auraInstanceID
        if not IsValidInstanceID(id) or not IsInstanceQueryAccessible(unit, id) then
            return nil, false
        end
        result[#result + 1] = { id = id, auraData = auraData }
    end
    return result, true
end

local function ReadUpdatedAuras(unit, values)
    local ids, idsSafe = ReadIDList(values)
    if not idsSafe then return nil, false end

    local result = {}
    for _, id in ipairs(ids) do
        local auraData, status = SafeGetAuraDataByInstanceID(unit, id)
        if status == "restricted" then return nil, false end
        result[#result + 1] = {
            id = id,
            auraData = auraData,
            status = status,
        }
    end
    return result, true
end

local function HandleUnitAura(unit, updateInfo)
    local cache = Auras._cache[unit]
    if type(cache) ~= "table" then return end

    -- UNIT_AURA itself is secret-qualified on restricted Retail clients. Do not
    -- inspect its payload until the event-wide predicate says it is accessible.
    if not IsAuraEventAccessible() then
        InvalidateUnitCache(unit)
        return
    end

    if type(updateInfo) == "nil" then
        RebuildUnitCache(unit)
        return
    end
    if not CanAccessTable(updateInfo) then
        InvalidateUnitCache(unit)
        return
    end

    local isFullUpdate = updateInfo.isFullUpdate
    if not CanAccessValue(isFullUpdate) or type(isFullUpdate) ~= "boolean" then
        InvalidateUnitCache(unit)
        return
    end
    if isFullUpdate then
        RebuildUnitCache(unit)
        return
    end

    if cache.valid ~= true then
        RebuildUnitCache(unit)
        return
    end

    -- Validate the complete delta before mutating the cache or firing callbacks.
    local removed, removedSafe = ReadIDList(updateInfo.removedAuraInstanceIDs)
    local added, addedSafe = ReadAddedAuras(unit, updateInfo.addedAuras)
    local updated, updatedSafe = ReadUpdatedAuras(unit, updateInfo.updatedAuraInstanceIDs)
    if not removedSafe or not addedSafe or not updatedSafe then
        InvalidateUnitCache(unit)
        return
    end

    -- Publish the complete cache mutation before any consumer can reenter. A
    -- newer nested event advances the generation and stops this callback batch.
    local generation = NextGeneration(unit)
    cache.generation = generation
    local actions = {}
    for _, id in ipairs(removed) do
        cache.byInstance[id] = nil
        actions[#actions + 1] = { callbacks = Auras._onRemoved, value = id }
    end
    for _, item in ipairs(added) do
        cache.byInstance[item.id] = item.auraData
        actions[#actions + 1] = { callbacks = Auras._onApplied, value = item.auraData }
    end
    for _, item in ipairs(updated) do
        if item.status == "accessible" then
            cache.byInstance[item.id] = item.auraData
            actions[#actions + 1] = { callbacks = Auras._onUpdated, value = item.auraData }
        else
            cache.byInstance[item.id] = nil
        end
    end
    QueueCallbacks(unit, generation, actions)
end

-- Internal watch acquisition shared by explicit and callback ownership.
local function AcquireWatch(unit)
    if Auras._watched[unit] then return true end
    if not EnsureRestrictedEventGuard() then return false end
    Auras._watched[unit] = true

    RebuildUnitCache(unit)
    local handlerID = RGX:RegisterUnitEvent("UNIT_AURA", unit, function(_, _, updateInfo)
        HandleUnitAura(unit, updateInfo)
    end, "RGXAuras_" .. unit)
    if type(handlerID) ~= "string" then
        Auras._watched[unit] = nil
        Auras._cache[unit] = nil
        if not next(Auras._watched) then ReleaseRestrictedEventGuard() end
        return false
    end
    return true
end

local function ReleaseWatch(unit)
    if not Auras._watched[unit] then return false end
    Auras._watched[unit] = nil
    NextGeneration(unit)
    Auras._cache[unit] = nil
    RGX:UnregisterUnitEvent("UNIT_AURA", "RGXAuras_" .. unit)
    if not next(Auras._watched) then ReleaseRestrictedEventGuard() end
    return true
end

local function AcquireImplicitWatch(unit)
    if Auras._implicit[unit] then return true end
    if not Auras._explicit[unit] then
        if not AcquireWatch(unit) then return false end
    end
    Auras._implicit[unit] = true
    return true
end

local function ReleaseImplicitWatch(unit)
    if not Auras._implicit[unit] then return end
    Auras._implicit[unit] = nil
    if not Auras._explicit[unit] then ReleaseWatch(unit) end
end

-- Watch a unit explicitly: keeps an incremental aura cache and fires
-- OnApplied/OnRemoved/OnUpdated for it. Idempotent per unit. Callback
-- disposal never releases an explicit watch.
function Auras:WatchUnit(unit)
    if type(unit) == "nil" then return false end
    unit = NormalizeUnit(unit)
    if type(unit) == "nil" then return false end
    if self._explicit[unit] then return true end
    if not self._watched[unit] and not AcquireWatch(unit) then return false end
    self._explicit[unit] = true
    return true
end

function Auras:UnwatchUnit(unit)
    if type(unit) == "nil" then return false end
    unit = NormalizeUnit(unit)
    if type(unit) == "nil" then return false end
    if not self._explicit[unit] then return false end
    self._explicit[unit] = nil
    if self._implicit[unit] then return true end
    return ReleaseWatch(unit)
end

-- Cached lookup for a watched unit (falls back to a live scan when unwatched).
function Auras:GetAuraByInstanceID(unit, auraInstanceID)
    unit = NormalizeUnit(unit)
    if type(unit) == "nil" or not IsValidInstanceID(auraInstanceID) then
        return nil
    end
    if not IsInstanceQueryAccessible(unit, auraInstanceID) then
        if self._watched[unit] then InvalidateUnitCache(unit) end
        return nil
    end

    local cache = self._cache[unit]
    if RGX:HasCapability("auraByInstance") then
        local auraData, status = SafeGetAuraDataByInstanceID(unit, auraInstanceID)
        if status == "accessible" then
            if type(cache) == "table" and cache.valid == true then
                cache.byInstance[auraInstanceID] = auraData
            end
            return auraData
        end
        if type(cache) == "table" and cache.valid == true then
            cache.byInstance[auraInstanceID] = nil
        end
        if status == "restricted" and self._watched[unit] then
            InvalidateUnitCache(unit)
        end
        return nil
    end

    if type(cache) == "table" and cache.valid == true then
        local cached = cache.byInstance[auraInstanceID]
        if type(cached) ~= "nil" and CanAccessTable(cached) then
            return cached
        end
    end
    return nil
end

-- ── Change callbacks (fire only for watched units) ────────────────────────────

-- Change callbacks own an implicit player watch only while at least one
-- callback exists. The watch is released when the last callback disposes.
local function Subscribe(list, fn)
    local wasEmpty = (#Auras._onApplied + #Auras._onRemoved + #Auras._onUpdated) == 0
    local stop = AddCb(list, fn)
    if not stop then return nil end
    if wasEmpty then AcquireImplicitWatch("player") end

    local disposed = false
    return function()
        if disposed then return end
        disposed = true
        stop()
        if (#Auras._onApplied + #Auras._onRemoved + #Auras._onUpdated) == 0 then
            ReleaseImplicitWatch("player")
        end
    end
end

function Auras:OnApplied(fn) return Subscribe(self._onApplied, fn) end
function Auras:OnRemoved(fn) return Subscribe(self._onRemoved, fn) end
function Auras:OnUpdated(fn) return Subscribe(self._onUpdated, fn) end

-- ── Init ──────────────────────────────────────────────────────────────────────

function Auras:Init()
    if self._eventsInit then return end
    self._eventsInit = true

    -- No eager player watch: callback groups acquire the implicit watch on
    -- first subscription and release it on the last dispose. Explicit
    -- WatchUnit owners keep their watch independently.
    if #self._onApplied + #self._onRemoved + #self._onUpdated > 0 then
        AcquireImplicitWatch("player")
    end
end

-- ── Wire into framework ───────────────────────────────────────────────────────

_G.RGXAuras = Auras
RGX:RegisterModule("auras", Auras, { category = "game" })
