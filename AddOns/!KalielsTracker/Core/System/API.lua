--- Kaliel's Tracker
--- Copyright (c) 2012-2026, Marouan Sabbagh <mar.sabbagh@gmail.com>
--- All Rights Reserved.
---
--- This file is part of addon Kaliel's Tracker.

---@type KT
local _, KT = ...

---@class KalielsTracker
local api = {
    API_VERSION = 1
}

local function WarnDeprecated(functionName)
    local addon = debugstack(3, 1, 0):match("Interface[/\\]AddOns[/\\]([^/\\]+)[/\\]")
    print("|cff00ffff"..(addon or "Unknown").."|r|cffff3232 used the deprecated function "..functionName..". Please update to the new API.|r")
end

-- APIv1

---Toggle tracker visibility (public APIv1).
---@deprecated Will be removed in APIv2
---@param show boolean|nil Tracker visibility (true = show, false = hide, nil = toggle)
function api:Toggle(show)
    WarnDeprecated("KalielsTracker:Toggle(show)")

    if not KT.initialized then return end
    KT.Assert(show, "KalielsTracker:Toggle", "show", "boolean or nil", show == nil or type(show) == "boolean")

    if show == nil then
        KT:Tracker_SetHidden()
    else
        KT:Tracker_SetHidden(not show)
    end
end

---Toggle tracker visibility (public APIv1).
function api.ToggleShown()
    if not KT.initialized then return end

    KT:Tracker_SetHidden()
end

---Set tracker visibility (public APIv1).
---@param show boolean Visibility state (true = show, false = hide)
function api.SetShown(show)
    if not KT.initialized then return end
    KT.Assert(show, "KalielsTracker.SetShown", "show", "boolean")

    KT:Tracker_SetHidden(not show)
end

---@type KalielsTracker
KalielsTracker = setmetatable({}, { __index = api, __newindex = function() end, __metatable = false })