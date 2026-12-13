--=====================================================================================
-- RGX-Framework | RGXEnvironment
-- Time-of-day and water condition detection for addon authors.
--
-- Forever items carry bonuses that depend on when and where you are, e.g.
-- "this effect is doubled at Night", "doubled during the Day", "doubled while
-- in or on Water". The client has no single environment API, so this module
-- normalises the two reliable signals:
--
--   night/day  C_DateAndTime.IsDayTime() (GetGameTime() hour fallback)
--   water      IsSwimming() or IsSubmerged()
--
-- Biome conditions (forest, desert, underground, ...) are owned by the
-- worldmap module; this module only covers time and water. Consumers poll
-- GetState()/GetActive() or subscribe with OnChange().
--=====================================================================================

local addonName, RGX = ...

local Environment = {
    CONDITIONS = { "night", "day", "water" },
    _state = { night = false, day = false, water = false },
    _callbacks = {},
    _tick = nil,
    _polling = false,
}

local POLL_INTERVAL = 1.0

local function ReadDayNight()
    if type(C_DateAndTime) == "table" and type(C_DateAndTime.IsDayTime) == "function" then
        local ok, isDay = pcall(C_DateAndTime.IsDayTime)
        if ok and type(isDay) == "boolean" then
            return isDay, not isDay
        end
    end
    if type(GetGameTime) == "function" then
        local ok, hour = pcall(GetGameTime)
        if ok and type(hour) == "number" then
            local isDay = hour >= 6 and hour < 18
            return isDay, not isDay
        end
    end
    return false, false
end

local function ReadWater()
    if type(IsSwimming) == "function" then
        local ok, swimming = pcall(IsSwimming)
        if ok and swimming then return true end
    end
    if type(IsSubmerged) == "function" then
        local ok, submerged = pcall(IsSubmerged)
        if ok and submerged then return true end
    end
    return false
end

local function ReadState()
    local isDay, isNight = ReadDayNight()
    return {
        day = isDay,
        night = isNight,
        water = ReadWater(),
    }
end

local function SameState(a, b)
    return a.day == b.day and a.night == b.night and a.water == b.water
end

local function FireCallbacks(state)
    for index = #Environment._callbacks, 1, -1 do
        local callback = Environment._callbacks[index]
        if type(callback) == "function" then
            local ok, err = pcall(callback, state)
            if not ok then
                RGX:Debug("[RGXEnvironment] Callback error: " .. tostring(err))
            end
        end
    end
end

local function Tick()
    local state = ReadState()
    if not SameState(state, Environment._state) then
        Environment._state = state
        FireCallbacks(state)
    end
end

function Environment:Stop()
    if self._tick then
        RGX:CancelTimer(self._tick)
        self._tick = nil
    end
    self._polling = false
end

function Environment:Start()
    if self._polling then return true end
    self._state = ReadState()
    self._tick = RGX:Every(POLL_INTERVAL, Tick, "RGXEnvironment")
    self._polling = self._tick ~= nil
    return self._polling
end

-- Latest observed state. Calling this performs a fresh read so a consumer
-- polling on its own cadence never sees a stale value.
function Environment:GetState()
    self._state = ReadState()
    return self._state
end

function Environment:IsActive(key)
    if type(key) ~= "string" then return false end
    local state = self:GetState()
    return state[key] == true
end

-- Active condition keys, in CONDITIONS order.
function Environment:GetActive()
    local state = self:GetState()
    local active = {}
    for _, key in ipairs(self.CONDITIONS) do
        if state[key] then active[#active + 1] = key end
    end
    return active
end

-- Subscribe to condition changes. Returns an unsubscribe function. The shared
-- framework timer starts on the first subscriber and stops with the last one.
function Environment:OnChange(callback)
    if type(callback) ~= "function" then return nil end
    self._callbacks[#self._callbacks + 1] = callback
    self:Start()
    return function()
        for index = #self._callbacks, 1, -1 do
            if self._callbacks[index] == callback then
                table.remove(self._callbacks, index)
                break
            end
        end
        if #self._callbacks == 0 then self:Stop() end
    end
end

_G.RGXEnvironment = Environment
RGX:RegisterModule("environment", Environment, {
    category = "game",
    global = "RGXEnvironment",
})
