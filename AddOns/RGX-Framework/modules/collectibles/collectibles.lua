--=====================================================================================
-- RGX-Framework | RGXCollectibles
-- Collectible unlock event library for any RGX-Framework addon.
--
-- Usage:
--   local Collectibles = RGX:GetCollectibles()
--
--   Collectibles:OnMount(function() print("New mount!") end)
--   Collectibles:OnToy(function() print("New toy!") end)
--   Collectibles:OnTransmog(function() print("New appearance!") end)
--   Collectibles:OnHeirloom(function() print("New heirloom!") end)
--
-- All callbacks fire-and-forget; multiple addons can register independently.
-- Errors in callbacks are caught and do not break other callbacks.
--=====================================================================================

local addonName, RGX = ...

-- Flavor-gated (compat.lua): this module's Blizzard namespace only exists on
-- specific clients; without the required API the module must not register.
if not (RGX and type(RGX.ModuleSupported) == 'function' and RGX:ModuleSupported("collectibles")) then return end

local Collectibles = {}

-- ── State ─────────────────────────────────────────────────────────────────────

Collectibles._eventsInit  = false
Collectibles._onMount     = {}
Collectibles._onToy       = {}
Collectibles._onTransmog  = {}
Collectibles._onHeirloom  = {}

-- ── Callback helpers ──────────────────────────────────────────────────────────

local StartMount, StopMount, StartToy, StopToy
local StartTransmog, StopTransmog, StartHeirloom, StopHeirloom

local function AddCb(list, fn, start, stop)
    if type(fn) ~= "function" then return nil end
    table.insert(list, fn)
    start()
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
        if #list == 0 then stop() end
    end
end

local function Fire(list, ...)
    for _, fn in ipairs(list) do
        local ok, err = pcall(fn, ...)
        if not ok then RGX:Debug("[RGXCollectibles] Callback error: " .. tostring(err)) end
    end
end

-- ── Public callback registration ─────────────────────────────────────────────

-- Fired when a new mount is added to the mount journal.
function Collectibles:OnMount(fn)    return AddCb(self._onMount,    fn, StartMount, StopMount) end

-- Fired when a new toy is added to the toy box.
function Collectibles:OnToy(fn)      return AddCb(self._onToy,      fn, StartToy, StopToy) end

-- Fired when a new transmog appearance is unlocked.
function Collectibles:OnTransmog(fn) return AddCb(self._onTransmog, fn, StartTransmog, StopTransmog) end

-- Fired when the heirloom collection is updated (heirloom added).
function Collectibles:OnHeirloom(fn) return AddCb(self._onHeirloom, fn, StartHeirloom, StopHeirloom) end

-- ── Framework event wiring ────────────────────────────────────────────────────

StartMount = function()
    if Collectibles._mountWatching then return end
    Collectibles._mountWatching = true
    if RGX:HasEvent("NEW_MOUNT_ADDED") then
        RGX:RegisterEvent("NEW_MOUNT_ADDED", function()
            Fire(Collectibles._onMount)
        end, "RGXCollectibles_Mount")
    end
end

StopMount = function()
    RGX:UnregisterEvent("NEW_MOUNT_ADDED", "RGXCollectibles_Mount")
    Collectibles._mountWatching = false
end

StartToy = function()
    if Collectibles._toyWatching then return end
    Collectibles._toyWatching = true
    if RGX:HasEvent("NEW_TOY_ADDED") then
        RGX:RegisterEvent("NEW_TOY_ADDED", function()
            Fire(Collectibles._onToy)
        end, "RGXCollectibles_Toy")
    end
end

StopToy = function()
    RGX:UnregisterEvent("NEW_TOY_ADDED", "RGXCollectibles_Toy")
    Collectibles._toyWatching = false
end

StartTransmog = function()
    if Collectibles._transmogWatching then return end
    Collectibles._transmogWatching = true
    local event = RGX:HasEvent("TRANSMOG_COLLECTION_UPDATED")
        and "TRANSMOG_COLLECTION_UPDATED" or "TRANSMOG_COLLECTION_SOURCE_ADDED"
    Collectibles._transmogEvent = event
    if RGX:HasEvent(event) then
        RGX:RegisterEvent(event, function()
            Fire(Collectibles._onTransmog)
        end, "RGXCollectibles_Transmog")
    end
end

StopTransmog = function()
    if Collectibles._transmogEvent then
        RGX:UnregisterEvent(Collectibles._transmogEvent, "RGXCollectibles_Transmog")
    end
    Collectibles._transmogEvent = nil
    Collectibles._transmogWatching = false
end

StartHeirloom = function()
    if Collectibles._heirloomWatching then return end
    Collectibles._heirloomWatching = true
    if RGX:HasEvent("HEIRLOOMS_UPDATED") then
        RGX:RegisterEvent("HEIRLOOMS_UPDATED", function()
            Fire(Collectibles._onHeirloom)
        end, "RGXCollectibles_Heirloom")
    end
end

StopHeirloom = function()
    RGX:UnregisterEvent("HEIRLOOMS_UPDATED", "RGXCollectibles_Heirloom")
    Collectibles._heirloomWatching = false
end

-- Explicit legacy callers still acquire the groups they subscribed to.
function Collectibles:Init()
    if #self._onMount > 0 then StartMount() end
    if #self._onToy > 0 then StartToy() end
    if #self._onTransmog > 0 then StartTransmog() end
    if #self._onHeirloom > 0 then StartHeirloom() end
end
-- ── Wire into framework ───────────────────────────────────────────────────────

_G.RGXCollectibles = Collectibles
RGX:RegisterModule("collectibles", Collectibles, { category = "game", flavors = { "retail" } })
