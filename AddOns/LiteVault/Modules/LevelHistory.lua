local addonName, lv = ...

-- How long each level took, for each character: LiteVaultDB[charKey].levelTimes holds
-- the seconds by the level reached ([14] = the time from 13 to 14), as the level-up
-- banner and emote say it. Modules/LevelUpVoice.lua measures and saves the times, with
-- its switches off too. Levels gained before this was added are not known.
-- The tooltip shows on the card's level on WoW Forever and on its portrait on Retail,
-- whose cards have no level.

local L = lv.L
local SHOWN = 10 -- the newest levels listed; the average covers all of them

function lv.SaveLevelTime(data, level, seconds)
    if type(data) ~= "table" or type(level) ~= "number" or type(seconds) ~= "number" then return end
    data.levelTimes = data.levelTimes or {}
    data.levelTimes[level] = math.floor(seconds)
end

-- Levels with a saved time, newest first, and their average in seconds.
function lv.GetLevelTimes(data)
    local levels, total = {}, 0
    for level, seconds in pairs(data.levelTimes or {}) do
        levels[#levels + 1] = level
        total = total + seconds
    end
    table.sort(levels, function(a, b) return a > b end)
    return levels, #levels > 0 and total / #levels or nil
end

local function Duration(seconds)
    return SecondsToTime(math.max(60, seconds), true)
end

local function ShowTooltip(self)
    local levels, average = lv.GetLevelTimes(self.data)
    GameTooltip:SetOwner(self, "ANCHOR_TOP")
    GameTooltip:SetText(L["TITLE_LEVEL_HISTORY"], 1, 0.82, 0)
    for i = 1, math.min(SHOWN, #levels) do
        GameTooltip:AddDoubleLine(L["TITLE_LEVEL_UP_FMT"]:format(levels[i]), Duration(self.data.levelTimes[levels[i]]), 1, 1, 1, 1, 1, 1)
    end
    if #levels > 1 then
        GameTooltip:AddDoubleLine(L["LABEL_LEVEL_HISTORY_AVERAGE"], Duration(average), 1, 0.82, 0, 1, 0.82, 0)
    elseif #levels == 0 then
        GameTooltip:AddLine(L["TEXT_LEVEL_HISTORY_EMPTY"], 0.7, 0.7, 0.7, true)
    end
    GameTooltip:Show()
end

-- Called by List.lua at the end of a card's styling.
function lv.StyleLevelHistory(r, data)
    local known = data.levelTimes and next(data.levelTimes) ~= nil
    -- Without times, only a Forever character still leveling gets the explanation.
    local leveling = lv.IsForever and (data.level or 0) < (GetMaxPlayerLevel and GetMaxPlayerLevel() or 60)
    if data.class == "Bank" or not (known or leveling) then
        if r.levelHover then r.levelHover:Hide() end
        return
    end
    if not r.levelHover then
        local hover = CreateFrame("Frame", nil, lv.IsForever and r.dataBox or r.pFrame)
        if lv.IsForever then
            hover:SetPoint("TOPLEFT", r.modernMplusLabel, "TOPLEFT", 0, 0)
            hover:SetSize(60, 38)
        else
            hover:SetAllPoints(r.pFrame)
        end
        -- Shows a tooltip, but clicks still reach the card.
        hover:SetMouseMotionEnabled(true)
        hover:SetMouseClickEnabled(false)
        hover:SetScript("OnEnter", ShowTooltip)
        hover:SetScript("OnLeave", function() GameTooltip:Hide() end)
        r.levelHover = hover
    end
    r.levelHover.data = data
    r.levelHover:Show()
end
