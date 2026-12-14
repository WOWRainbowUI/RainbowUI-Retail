--=====================================================================================
-- RGX-Framework | RGXHonor
-- Honor level-up callbacks for addon authors.
--=====================================================================================

local addonName, RGX = ...

local Honor = {
    _eventsInit = false,
    _onLevelUp = {},
    _onHonorGain = {},
    currentHonorLevel = nil,
    pendingCheck = false,
}

local CHECK_DELAY_SECONDS = 0.20
local StartLevels, StopLevels, StartGains, StopGains

local function AddCb(list, fn, start, stop)
    if type(fn) ~= "function" then return nil end
    local entry = function(...) return fn(...) end
    list[#list + 1] = entry
    start()
    local disposed = false
    return function()
        if disposed then return end
        disposed = true
        for i = #list, 1, -1 do
            if list[i] == entry then
                table.remove(list, i)
                break
            end
        end
        if #list == 0 then stop() end
    end
end

local function Fire(list, ...)
    for _, fn in ipairs(list) do
        local ok, err = pcall(fn, ...)
        if not ok then RGX:Debug("[RGXHonor] Callback error: " .. tostring(err)) end
    end
end

local function GetCurrentHonorLevel()
    -- A pre-login placeholder is not a baseline. Zero after login is valid.
    if type(IsLoggedIn) == "function" and not IsLoggedIn() then return nil end
    if type(UnitHonorLevel) ~= "function" then return nil end
    local ok, value = pcall(UnitHonorLevel, "player")
    if not ok or type(value) ~= "number" or not RGX.API.CanAccessValue(value) then return nil end
    if value >= 0 and value < math.huge then return math.floor(value) end
end

function Honor:OnLevelUp(fn) return AddCb(self._onLevelUp, fn, StartLevels, StopLevels) end

-- Fired for every honor award (honorable kills, objectives, bonuses).
-- fn(amount, message)   amount is best-effort and nil when the message cannot be read
function Honor:OnHonorGain(fn) return AddCb(self._onHonorGain, fn, StartGains, StopGains) end

local function ParseHonorAmount(message)
    if type(message) ~= "string" then return nil end
    local ok, amount = pcall(function()
        return tonumber(message:match("(%d+)%s+[Hh]onor") or message:match("%((%d+)"))
    end)
    return ok and amount or nil
end

function Honor:Evaluate(triggerName)
    local newLevel = GetCurrentHonorLevel()
    if newLevel == nil then return end
    local oldLevel = self.currentHonorLevel
    self.currentHonorLevel = newLevel
    if oldLevel ~= nil and newLevel > oldLevel then
        Fire(self._onLevelUp, newLevel, oldLevel, triggerName)
    end
end

function Honor:QueueCheck(triggerName, delay)
    if not self._levelWatching or self.pendingCheck then return end
    self.pendingCheck = true
    local generation = self._levelGeneration
    self._checkTimer = RGX:After(delay or CHECK_DELAY_SECONDS, function()
        if not self._levelWatching or self._levelGeneration ~= generation then return end
        self._checkTimer = nil
        self.pendingCheck = false
        Honor:Evaluate(triggerName)
    end, "RGXHonor:Check")
end

StartLevels = function()
    if Honor._levelWatching then return end
    Honor._levelWatching, Honor._eventsInit = true, true
    Honor._levelGeneration = (Honor._levelGeneration or 0) + 1
    Honor.currentHonorLevel = GetCurrentHonorLevel()

    local function queue(event) Honor:QueueCheck(event) end
    RGX:RegisterEvent("HONOR_LEVEL_UPDATE", queue, "RGXHonor_Level")
    RGX:RegisterEvent("PLAYER_PVP_RANK_CHANGED", queue, "RGXHonor_Rank")
    RGX:RegisterEvent("HONOR_XP_UPDATE", queue, "RGXHonor_XP")
    RGX:RegisterEvent("PLAYER_ENTERING_WORLD", function(event) Honor:QueueCheck(event, 1.0) end, "RGXHonor_Login")
end

StopLevels = function()
    Honor._levelWatching = false
    Honor._levelGeneration = (Honor._levelGeneration or 0) + 1
    for event, id in pairs({
        HONOR_LEVEL_UPDATE = "RGXHonor_Level",
        PLAYER_PVP_RANK_CHANGED = "RGXHonor_Rank",
        HONOR_XP_UPDATE = "RGXHonor_XP",
        PLAYER_ENTERING_WORLD = "RGXHonor_Login",
    }) do
        RGX:UnregisterEvent(event, id)
    end
    if Honor._checkTimer then RGX:CancelTimer(Honor._checkTimer) end
    Honor._checkTimer, Honor.currentHonorLevel = nil, nil
    Honor.pendingCheck = false
    Honor._eventsInit = Honor._gainWatching == true
end

StartGains = function()
    if Honor._gainWatching then return end
    Honor._gainWatching, Honor._eventsInit = true, true
    RGX:RegisterEvent("CHAT_MSG_COMBAT_HONOR_GAIN", function(_, message)
        Fire(Honor._onHonorGain, ParseHonorAmount(message), message)
    end, "RGXHonor_Gain")
end

StopGains = function()
    RGX:UnregisterEvent("CHAT_MSG_COMBAT_HONOR_GAIN", "RGXHonor_Gain")
    Honor._gainWatching = false
    Honor._eventsInit = Honor._levelWatching == true
end

-- Preserve explicit Init callers. Normal framework startup no longer invokes
-- this eager form; subscriptions acquire only their own independent group.
function Honor:Init()
    StartLevels()
    StartGains()
end

_G.RGXHonor = Honor
RGX:RegisterModule("honor", Honor, { category = "game" })
