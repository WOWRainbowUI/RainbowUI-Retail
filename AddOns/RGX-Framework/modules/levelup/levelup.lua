--=====================================================================================
-- RGX-Framework | RGXLevelUp
-- Character level-up callbacks for addon authors.
--=====================================================================================

local addonName, RGX = ...

local LevelUp = {
    _eventsInit = false,
    _onLevelUp = {},
}

local function AddCb(list, fn)
    if type(fn) ~= "function" then return nil end
    -- A distinct entry and disposer belong to each subscription, even when
    -- two consumers pass the same function.
    local entry = function(...) return fn(...) end
    list[#list + 1] = entry
    LevelUp:Init()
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
        if #list == 0 then
            RGX:UnregisterEvent("PLAYER_LEVEL_UP", "RGXLevelUp_Player")
            LevelUp._eventsInit = false
        end
    end
end

local function Fire(list, ...)
    for _, fn in ipairs(list) do
        local ok, err = pcall(fn, ...)
        if not ok then RGX:Debug("[RGXLevelUp] Callback error: " .. tostring(err)) end
    end
end

function LevelUp:OnLevelUp(fn) return AddCb(self._onLevelUp, fn) end

function LevelUp:Init()
    if self._eventsInit then return end
    self._eventsInit = true

    RGX:RegisterEvent("PLAYER_LEVEL_UP", function(_, level, ...)
        Fire(LevelUp._onLevelUp, level, ...)
    end, "RGXLevelUp_Player")
end

_G.RGXLevelUp = LevelUp
RGX:RegisterModule("levelup", LevelUp, { category = "game" })
