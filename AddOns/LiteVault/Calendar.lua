-- Calendar.lua
local addonName, lv = ...
local CreateFrame = lv.CreateFrame or CreateFrame -- flat Modern backdrops (Theme.lua)
local L = lv.L

local function UIText(key, fallback)
    local v = L and L[key]
    if v and v ~= "" and v ~= key then
        return v
    end
    local enUS = lv.LocaleData and lv.LocaleData["enUS"]
    local baseValue = enUS and enUS[key]
    if baseValue and baseValue ~= "" then
        return baseValue
    end
    return fallback or key
end

-- Day names will be set after L is loaded
local DAY_NAMES = nil
local DAYS_IN_MONTH = {31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31}
local dayButtons = {}
local currentPlannerChar = nil

-- Modern right column: from level with the Sort row (63px from the window top)
-- down to level with the Omnium Folio strip (26px from the window bottom).
local CALENDAR_MODERN_TOP_GAP = 63
local CALENDAR_MODERN_BOTTOM_GAP = 26

-- Calendar day: a flat cell without bevel shading. Its events are drawn as
-- named bars across the days they run (see lv.LayoutCalendarBody), so the
-- per-day stripes are hidden.
local function StyleCalendarDay(btn)
    btn.surfaceUpper:Hide()
    btn.surfaceUpperTransition:Hide()
    btn.surfaceLower:Hide()
    if btn.isToday then
        btn.todayTint:Hide()
        btn.todayTintTransition:Hide()
    end
    -- Cells have no edge of their own; today and profit/loss days keep their
    -- colored outline.
    if not btn.isToday and not btn.profitDirection then
        btn:SetBackdropBorderColor(0, 0, 0, 0)
    end
    -- Day numbers in soft gray, today in gold. The day picked for the details
    -- line gets a light outline.
    if not btn.isToday then
        local t = lv.GetTheme()
        btn.text:SetTextColor(unpack(t.textSecondary))
        if btn.dayNum and btn.dayNum == lv.calSelectedDay and not btn.profitDirection then
            btn:SetBackdropBorderColor(unpack(t.textSecondary))
        end
    end
    for _, bar in ipairs(btn.bars) do
        bar:Hide()
    end
    if btn.moreText then btn.moreText:Hide() end
end

local function FormatTooltipMoney(copper)
    if C_CurrencyInfo and C_CurrencyInfo.GetCoinTextureString then
        return C_CurrencyInfo.GetCoinTextureString(math.abs(copper))
    end

    local gold = math.floor(math.abs(copper) / 10000)
    local silver = math.floor((math.abs(copper) % 10000) / 100)
    local copperAmt = math.abs(copper) % 100
    return string.format("%dg %ds %dc", gold, silver, copperAmt)
end

local function GetCalendarMoneyStats(year, month)
    local dailyStats = lv.GetProfitDailyStats and lv.GetProfitDailyStats(year, month, {
        includeIgnored = false,
        region = lv.REGION,
    }) or nil
    if not dailyStats then
        return {}, nil, nil
    end

    return dailyStats.byDay or {}, dailyStats.bestDay, dailyStats.worstDay
end

local function CalendarProfitHighlightsEnabled()
    if LiteVaultDB and LiteVaultDB.disableCalendarProfitHighlights ~= nil then
        return not LiteVaultDB.disableCalendarProfitHighlights
    end
    return true
end

-- UTILITY: Safely extract a string from potentially tainted WoW calendar data
-- WoW's Calendar API can return "secret" strings that crash on string operations
-- This function returns nil if the value cannot be safely used
local function SafeString(value)
    if value == nil then return nil end
    if issecretvalue and issecretvalue(value) then return nil end
    local result = nil
    local ok = pcall(function()
        -- Only copy already-safe values; never coerce Blizzard secret strings.
        local copied = "" .. value
        result = string.gsub(copied, "^(.*)$", "%1")
    end)
    if not ok then return nil end
    -- Verify the string is actually usable
    local canUse = pcall(function() local _ = string.len(result) end)
    return canUse and result or nil
end

-- Retail keys are "Name-Realm". WoW Forever keys are GUIDs, so the name comes
-- from the character's record there.
local function CharacterDisplayName(charKey)
    if lv.GetCharacterName then return lv.GetCharacterName(charKey) end
    return charKey:match("^([^-]+)") or charKey
end

local function GetPlannerEntries(charKey)
    charKey = charKey or lv.PLAYER_KEY
    if not LiteVaultDB or not charKey or not LiteVaultDB[charKey] then
        return nil
    end

    local db = LiteVaultDB[charKey]
    db.weeklyPlanner = db.weeklyPlanner or {
        { text = "", checked = false },
        { text = "", checked = false },
        { text = "", checked = false },
        { text = "", checked = false },
        { text = "", checked = false },
        { text = "", checked = false },
    }
    return db.weeklyPlanner
end

local function GetTrackedPlannerCharacters()
    local chars = {}
    local seen = {}
    if not LiteVaultDB then
        return chars
    end

    local function CanUseChar(charKey, data)
        return type(data) == "table"
            and data.class
            and charKey ~= "Warband Bank"
            and not data.isIgnored
            and (not data.region or data.region == lv.REGION)
    end

    if LiteVaultOrder then
        for _, charKey in ipairs(LiteVaultOrder) do
            local data = LiteVaultDB[charKey]
            if CanUseChar(charKey, data) then
                chars[#chars + 1] = charKey
                seen[charKey] = true
            end
        end
    end

    for charKey, data in pairs(LiteVaultDB) do
        if not seen[charKey] and CanUseChar(charKey, data) then
            chars[#chars + 1] = charKey
        end
    end

    return chars
end

-- 1. INITIALIZATION
function lv.InitCalendar(parent)
    local WorldEventsFrame
    local PlannerFrame
    local CalFrame = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    CalFrame:SetSize(360, 400)
    -- The dashboard no longer has the old profit panel on the right,
    -- so the calendar column sits better a bit lower against the character stack.
    CalFrame:SetPoint("TOPRIGHT", -28, -100)
    CalFrame:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8" })
    lv.EnsureBorderStyle(CalFrame, "panelStructural")
    lv.CalFrame = CalFrame

    -- Register for theming
    C_Timer.After(0, function()
        if lv.RegisterThemedElement then
            lv.RegisterThemedElement(CalFrame, function(f, theme)
                f:SetBackdropColor(unpack(theme.backgroundTransparent))
                lv.ApplyBorderStyle(f, "panelStructural", theme)
            end)
            local t = lv.GetTheme()
            CalFrame:SetBackdropColor(unpack(t.backgroundTransparent))
            lv.ApplyBorderStyle(CalFrame, "panelStructural", t)
        end
    end)

    -- Header Box
    local headerBg = CreateFrame("Frame", nil, CalFrame, "BackdropTemplate")
    headerBg:SetSize(340, 36)
    headerBg:SetPoint("TOP", 0, -10)
    headerBg:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Buttons\\UI-SliderBar-Border", edgeSize = 8, insets = { left = 3, right = 3, top = 3, bottom = 3 } })

    -- Register header for theming
    C_Timer.After(0, function()
        if lv.RegisterThemedElement then
            lv.RegisterThemedElement(headerBg, function(f, theme)
                f:SetBackdropColor(unpack(theme.buttonBgAlt))
                f:SetBackdropBorderColor(unpack(theme.borderPrimary))
            end)
            local t = lv.GetTheme()
            headerBg:SetBackdropColor(unpack(t.buttonBgAlt))
            headerBg:SetBackdropBorderColor(unpack(t.borderPrimary))
        end
    end)

    lv.calTitle = headerBg:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    lv.calTitle:SetPoint("CENTER", 0, 0)

    -- Store reference for title color updates
    lv.calHeaderBg = headerBg

    -- Register title for theming
    C_Timer.After(0, function()
        if lv.RegisterThemedElement then
            lv.RegisterThemedElement(lv.calTitle, function(f, theme)
                f:SetTextColor(unpack(theme.textGold))
            end)
            local t = lv.GetTheme()
            lv.calTitle:SetTextColor(unpack(t.textGold))
        end
    end)

    -- PREVIOUS MONTH BUTTON (White)
    local prevMonth = CreateFrame("Button", nil, headerBg)
    prevMonth:SetSize(32, 32)
    prevMonth:SetPoint("LEFT", 5, 0)
    prevMonth:SetNormalTexture("Interface\\Buttons\\UI-SpellbookIcon-PrevPage-Up")
    prevMonth:SetPushedTexture("Interface\\Buttons\\UI-SpellbookIcon-PrevPage-Down")
    prevMonth:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight", "ADD")
    prevMonth:GetNormalTexture():SetVertexColor(1, 1, 1)
    prevMonth:GetPushedTexture():SetVertexColor(1, 1, 1)
    
    prevMonth:SetScript("OnClick", function()
        lv.VIEW_MONTH = lv.VIEW_MONTH - 1
        if lv.VIEW_MONTH < 1 then lv.VIEW_MONTH = 12; lv.VIEW_YEAR = lv.VIEW_YEAR - 1 end
        C_Calendar.SetAbsMonth(lv.VIEW_MONTH, lv.VIEW_YEAR)
        lv.UpdateCalendar()
        if lv.WorldEventsFrame and lv.WorldEventsFrame:IsShown() then
            lv.UpdateWorldEventsFrame()
        end
    end)

    -- NEXT MONTH BUTTON (White)
    local nextMonth = CreateFrame("Button", nil, headerBg)
    nextMonth:SetSize(32, 32)
    nextMonth:SetPoint("RIGHT", -5, 0)
    nextMonth:SetNormalTexture("Interface\\Buttons\\UI-SpellbookIcon-NextPage-Up")
    nextMonth:SetPushedTexture("Interface\\Buttons\\UI-SpellbookIcon-NextPage-Down")
    nextMonth:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight", "ADD")
    nextMonth:GetNormalTexture():SetVertexColor(1, 1, 1)
    nextMonth:GetPushedTexture():SetVertexColor(1, 1, 1)
    
    nextMonth:SetScript("OnClick", function()
        lv.VIEW_MONTH = lv.VIEW_MONTH + 1
        if lv.VIEW_MONTH > 12 then lv.VIEW_MONTH = 1; lv.VIEW_YEAR = lv.VIEW_YEAR + 1 end
        C_Calendar.SetAbsMonth(lv.VIEW_MONTH, lv.VIEW_YEAR)
        lv.UpdateCalendar()
        if lv.WorldEventsFrame and lv.WorldEventsFrame:IsShown() then
            lv.UpdateWorldEventsFrame()
        end
    end)

    -- Filter Button
    local filterBtn = CreateFrame("Button", nil, CalFrame, "BackdropTemplate")
    filterBtn:SetSize(80, 22)
    filterBtn:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 12, insets = { left = 3, right = 3, top = 3, bottom = 3 } })
    filterBtn.Text = filterBtn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    filterBtn.Text:SetPoint("CENTER")
    filterBtn.Text:SetText(L["BUTTON_FILTER"])
    lv.calFilterBtn = filterBtn

    -- Register for theming
    C_Timer.After(0, function()
        if lv.RegisterThemedElement then
            lv.RegisterThemedElement(filterBtn, function(btn, theme)
                btn:SetBackdropColor(unpack(theme.buttonBg))
                btn:SetBackdropBorderColor(unpack(theme.borderPrimary))
                btn.Text:SetTextColor(unpack(theme.textPrimary))
            end)
            local t = lv.GetTheme()
            filterBtn:SetBackdropColor(unpack(t.buttonBg))
            filterBtn:SetBackdropBorderColor(unpack(t.borderPrimary))
            filterBtn.Text:SetTextColor(unpack(t.textPrimary))
        end
    end)

    filterBtn:SetScript("OnClick", function()
        if lv.FilterFrame:IsShown() then
            lv.FilterFrame:Hide()
        else
            if lv.WorldEventsFrame and lv.WorldEventsFrame:IsShown() then
                lv.WorldEventsFrame:Hide()
            end
            if _G["LiteVaultWeeklyPlannerFrame"] and _G["LiteVaultWeeklyPlannerFrame"]:IsShown() then
                _G["LiteVaultWeeklyPlannerFrame"]:Hide()
            end
            for k, cb in pairs(lv.filterChecks) do cb:SetChecked(LiteVaultDB.filters[k]) end
            lv.FilterFrame:ClearAllPoints()
            lv.FilterFrame:SetPoint("TOPLEFT", parent, "TOPRIGHT", 5, 0)
            lv.FilterFrame:Show()
        end
    end)

    filterBtn:SetScript("OnEnter", function(self)
        local t = lv.GetTheme()
        self:SetBackdropBorderColor(unpack(t.borderHover))
        self:SetBackdropColor(unpack(t.buttonBgHover))
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(L["TOOLTIP_FILTER_TITLE"], 1, 0.82, 0)
        GameTooltip:AddLine(L["TOOLTIP_FILTER_DESC"], 1, 1, 1)
        GameTooltip:Show()
    end)
    filterBtn:SetScript("OnLeave", function(self)
        local t = lv.GetTheme()
        self:SetBackdropBorderColor(unpack(t.borderPrimary))
        self:SetBackdropColor(unpack(t.buttonBg))
        GameTooltip:Hide()
    end)

    -- Planner Button (next to filter)
    local plannerBtn = CreateFrame("Button", nil, CalFrame, "BackdropTemplate")
    plannerBtn:SetSize(80, 22)
    plannerBtn:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 12, insets = { left = 3, right = 3, top = 3, bottom = 3 } })
    plannerBtn.Text = plannerBtn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    plannerBtn.Text:SetPoint("CENTER")
    plannerBtn.Text:SetText(UIText("BUTTON_WEEKLY_PLANNER"))
    lv.calPlannerBtn = plannerBtn

    C_Timer.After(0, function()
        if lv.RegisterThemedElement then
            lv.RegisterThemedElement(plannerBtn, function(btn, theme)
                btn:SetBackdropColor(unpack(theme.buttonBg))
                btn:SetBackdropBorderColor(unpack(theme.borderPrimary))
                btn.Text:SetTextColor(unpack(theme.textPrimary))
            end)
            local t = lv.GetTheme()
            plannerBtn:SetBackdropColor(unpack(t.buttonBg))
            plannerBtn:SetBackdropBorderColor(unpack(t.borderPrimary))
            plannerBtn.Text:SetTextColor(unpack(t.textPrimary))
        end
    end)

    -- World Events Button
    local worldEventsBtn = CreateFrame("Button", nil, CalFrame, "BackdropTemplate")
    worldEventsBtn:SetSize(100, 22)
    worldEventsBtn:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 12, insets = { left = 3, right = 3, top = 3, bottom = 3 } })
    worldEventsBtn.Text = worldEventsBtn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    worldEventsBtn.Text:SetPoint("CENTER")
    worldEventsBtn.Text:SetText(L["BUTTON_WORLD_EVENTS"])
    lv.calWorldEventsBtn = worldEventsBtn

    -- Register for theming
    C_Timer.After(0, function()
        if lv.RegisterThemedElement then
            lv.RegisterThemedElement(worldEventsBtn, function(btn, theme)
                btn:SetBackdropColor(unpack(theme.buttonBg))
                btn:SetBackdropBorderColor(unpack(theme.borderPrimary))
                btn.Text:SetTextColor(unpack(theme.textPrimary))
            end)
            local t = lv.GetTheme()
            worldEventsBtn:SetBackdropColor(unpack(t.buttonBg))
            worldEventsBtn:SetBackdropBorderColor(unpack(t.borderPrimary))
            worldEventsBtn.Text:SetTextColor(unpack(t.textPrimary))
        end
    end)

    worldEventsBtn:SetPoint("BOTTOM", CalFrame, "BOTTOM", 0, 10)
    plannerBtn:SetPoint("RIGHT", worldEventsBtn, "LEFT", -8, 0)
    filterBtn:SetPoint("LEFT", worldEventsBtn, "RIGHT", 8, 0)

    -- World Events Frame (popup tab)
    WorldEventsFrame = CreateFrame("Frame", "LiteVaultWorldEventsFrame", parent, "BackdropTemplate")
    WorldEventsFrame:SetSize(240, 320)
    WorldEventsFrame:SetPoint("TOPLEFT", parent, "TOPRIGHT", 5, 0)
    WorldEventsFrame:SetFrameStrata("DIALOG")
    WorldEventsFrame:SetToplevel(true)
    WorldEventsFrame:Hide()
    WorldEventsFrame:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 14, insets = { left = 4, right = 4, top = 4, bottom = 4 } })
    lv.EnsureBorderStyle(WorldEventsFrame, "panelCompact")

    -- Register for theming
    C_Timer.After(0, function()
        if lv.RegisterThemedElement then
            lv.RegisterThemedElement(WorldEventsFrame, function(f, theme)
                f:SetBackdropColor(unpack(theme.background))
                lv.ApplyBorderStyle(f, "panel", theme)
            end)
            local t = lv.GetTheme()
            WorldEventsFrame:SetBackdropColor(unpack(t.background))
            lv.ApplyBorderStyle(WorldEventsFrame, "panel", t)
        end
    end)

    local weTitle = WorldEventsFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    weTitle:SetPoint("TOPLEFT", 15, -12)
    weTitle:SetText(L["BUTTON_WORLD_EVENTS"])
    weTitle:SetTextColor(1, 0.82, 0)
    lv.calWorldEventsTitle = weTitle

    -- Close button
    local weClose = CreateFrame("Button", nil, WorldEventsFrame, "BackdropTemplate")
    weClose:SetSize(60, 22)
    weClose:SetPoint("TOPRIGHT", -5, -5)
    weClose:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 12, insets = { left = 3, right = 3, top = 3, bottom = 3 } })
    weClose.Text = weClose:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    weClose.Text:SetPoint("CENTER")
    weClose.Text:SetText(L["BUTTON_CLOSE"])
    lv.calWorldEventsCloseBtn = weClose

    -- Register for theming
    C_Timer.After(0, function()
        if lv.RegisterThemedElement then
            lv.RegisterThemedElement(weClose, function(btn, theme)
                btn:SetBackdropColor(unpack(theme.buttonBgAlt))
                btn:SetBackdropBorderColor(unpack(theme.borderPrimary))
                btn.Text:SetTextColor(unpack(theme.textPrimary))
            end)
            local t = lv.GetTheme()
            weClose:SetBackdropColor(unpack(t.buttonBgAlt))
            weClose:SetBackdropBorderColor(unpack(t.borderPrimary))
            weClose.Text:SetTextColor(unpack(t.textPrimary))
        end
    end)

    weClose:SetScript("OnClick", function() WorldEventsFrame:Hide() end)
    weClose:SetScript("OnEnter", function(self)
        local t = lv.GetTheme()
        self:SetBackdropBorderColor(unpack(t.borderHover))
        self:SetBackdropColor(unpack(t.buttonBgHover))
        self.Text:SetTextColor(unpack(t.textPrimary))
    end)
    weClose:SetScript("OnLeave", function(self)
        local t = lv.GetTheme()
        self:SetBackdropBorderColor(unpack(t.borderPrimary))
        self:SetBackdropColor(unpack(t.buttonBgAlt))
        self.Text:SetTextColor(unpack(t.textPrimary))
    end)

    -- Content area for events
    WorldEventsFrame.content = WorldEventsFrame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    WorldEventsFrame.content:SetPoint("TOPLEFT", 15, -40)
    WorldEventsFrame.content:SetPoint("BOTTOMRIGHT", -15, 10)
    WorldEventsFrame.content:SetJustifyH("LEFT")
    WorldEventsFrame.content:SetJustifyV("TOP")
    WorldEventsFrame.content:SetSpacing(4)

    lv.WorldEventsFrame = WorldEventsFrame

    PlannerFrame = CreateFrame("Frame", "LiteVaultWeeklyPlannerFrame", parent, "BackdropTemplate")
    PlannerFrame:SetSize(282, 358)
    PlannerFrame:SetPoint("TOPLEFT", parent, "TOPRIGHT", 5, 0)
    PlannerFrame:SetFrameStrata("DIALOG")
    PlannerFrame:SetToplevel(true)
    PlannerFrame:Hide()
    PlannerFrame:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 14, insets = { left = 4, right = 4, top = 4, bottom = 4 } })
    lv.EnsureBorderStyle(PlannerFrame, "panelMedium")

    C_Timer.After(0, function()
        if lv.RegisterThemedElement then
            lv.RegisterThemedElement(PlannerFrame, function(f, theme)
                f:SetBackdropColor(unpack(theme.background))
                lv.ApplyBorderStyle(f, "panel", theme)
            end)
            local t = lv.GetTheme()
            PlannerFrame:SetBackdropColor(unpack(t.background))
            lv.ApplyBorderStyle(PlannerFrame, "panel", t)
        end
    end)

    local plannerHeader = CreateFrame("Frame", nil, PlannerFrame, "BackdropTemplate")
    plannerHeader:SetSize(260, 34)
    plannerHeader:SetPoint("TOP", 0, -10)
    plannerHeader:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 10, insets = { left = 2, right = 2, top = 2, bottom = 2 } })

    C_Timer.After(0, function()
        if lv.RegisterThemedElement then
            lv.RegisterThemedElement(plannerHeader, function(f, theme)
                f:SetBackdropColor(unpack(theme.dataBoxBgAlt or theme.dataBoxBg))
                f:SetBackdropBorderColor(unpack(theme.borderPrimary))
            end)
            local t = lv.GetTheme()
            plannerHeader:SetBackdropColor(unpack(t.dataBoxBgAlt or t.dataBoxBg))
            plannerHeader:SetBackdropBorderColor(unpack(t.borderPrimary))
        end
    end)

    local plannerClose = CreateFrame("Button", nil, plannerHeader, "BackdropTemplate")
    plannerClose:SetSize(54, 22)
    plannerClose:SetPoint("RIGHT", -6, 0)
    plannerClose:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 12, insets = { left = 3, right = 3, top = 3, bottom = 3 } })
    plannerClose.Text = plannerClose:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    plannerClose.Text:SetPoint("CENTER")
    plannerClose.Text:SetText(L["BUTTON_CLOSE"])
    lv.calPlannerCloseBtn = plannerClose

    local plannerTitle = plannerHeader:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    plannerTitle:SetPoint("LEFT", 12, 0)
    plannerTitle:SetPoint("RIGHT", plannerClose, "LEFT", -8, 0)
    plannerTitle:SetJustifyH("LEFT")
    plannerTitle:SetTextColor(1, 0.82, 0)
    lv.calPlannerTitle = plannerTitle

    C_Timer.After(0, function()
        if lv.RegisterThemedElement then
            lv.RegisterThemedElement(plannerClose, function(btn, theme)
                btn:SetBackdropColor(unpack(theme.buttonBgAlt))
                btn:SetBackdropBorderColor(unpack(theme.borderPrimary))
                btn.Text:SetTextColor(unpack(theme.textPrimary))
            end)
            local t = lv.GetTheme()
            plannerClose:SetBackdropColor(unpack(t.buttonBgAlt))
            plannerClose:SetBackdropBorderColor(unpack(t.borderPrimary))
            plannerClose.Text:SetTextColor(unpack(t.textPrimary))
        end
    end)

    plannerClose:SetScript("OnClick", function() PlannerFrame:Hide() end)
    plannerClose:SetScript("OnEnter", function(self)
        local t = lv.GetTheme()
        self:SetBackdropBorderColor(unpack(t.borderHover))
        self:SetBackdropColor(unpack(t.buttonBgHover))
        self.Text:SetTextColor(unpack(t.textPrimary))
    end)
    plannerClose:SetScript("OnLeave", function(self)
        local t = lv.GetTheme()
        self:SetBackdropBorderColor(unpack(t.borderPrimary))
        self:SetBackdropColor(unpack(t.buttonBgAlt))
        self.Text:SetTextColor(unpack(t.textPrimary))
    end)

    local plannerNote = PlannerFrame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    plannerNote:SetPoint("TOPLEFT", 16, -52)
    plannerNote:SetPoint("TOPRIGHT", -16, -52)
    plannerNote:SetJustifyH("LEFT")
    plannerNote:SetText("|cff999999" .. UIText("TOOLTIP_WEEKLY_PLANNER_DESC") .. "|r")

    local plannerCharBtn = CreateFrame("Button", nil, PlannerFrame, "BackdropTemplate")
    plannerCharBtn:SetSize(248, 24)
    plannerCharBtn:SetPoint("TOPLEFT", 16, -86)
    plannerCharBtn:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 12, insets = { left = 3, right = 3, top = 3, bottom = 3 } })
    plannerCharBtn.Text = plannerCharBtn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    plannerCharBtn.Text:SetPoint("CENTER")
    lv.calPlannerCharBtn = plannerCharBtn

    C_Timer.After(0, function()
        if lv.RegisterThemedElement then
            lv.RegisterThemedElement(plannerCharBtn, function(btn, theme)
                btn:SetBackdropColor(unpack(theme.buttonBg))
                btn:SetBackdropBorderColor(unpack(theme.borderPrimary))
                btn.Text:SetTextColor(unpack(theme.textPrimary))
            end)
            local t = lv.GetTheme()
            plannerCharBtn:SetBackdropColor(unpack(t.buttonBg))
            plannerCharBtn:SetBackdropBorderColor(unpack(t.borderPrimary))
            plannerCharBtn.Text:SetTextColor(unpack(t.textPrimary))
        end
    end)

    local plannerCharMenu = CreateFrame("Frame", nil, PlannerFrame, "BackdropTemplate")
    plannerCharMenu:SetSize(248, 4)
    plannerCharMenu:SetPoint("TOPLEFT", plannerCharBtn, "BOTTOMLEFT", 0, -4)
    plannerCharMenu:SetFrameStrata("FULLSCREEN_DIALOG")
    plannerCharMenu:SetToplevel(true)
    plannerCharMenu:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 12, insets = { left = 3, right = 3, top = 3, bottom = 3 } })
    plannerCharMenu:Hide()
    PlannerFrame.charMenu = plannerCharMenu

    C_Timer.After(0, function()
        if lv.RegisterThemedElement then
            lv.RegisterThemedElement(plannerCharMenu, function(f, theme)
                f:SetBackdropColor(unpack(theme.background))
                f:SetBackdropBorderColor(unpack(theme.borderPrimary))
            end)
            local t = lv.GetTheme()
            plannerCharMenu:SetBackdropColor(unpack(t.background))
            plannerCharMenu:SetBackdropBorderColor(unpack(t.borderPrimary))
        end
    end)

    PlannerFrame.charButtons = {}
    for i = 1, 20 do
        local btn = CreateFrame("Button", nil, plannerCharMenu, "BackdropTemplate")
        btn:SetSize(236, 20)
        btn:SetPoint("TOPLEFT", 6, -6 - ((i - 1) * 22))
        btn:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 10, insets = { left = 2, right = 2, top = 2, bottom = 2 } })
        btn.Text = btn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        btn.Text:SetPoint("CENTER")
        btn:Hide()
        PlannerFrame.charButtons[i] = btn

        C_Timer.After(0, function()
            if lv.RegisterThemedElement then
                lv.RegisterThemedElement(btn, function(b, theme)
                    b:SetBackdropColor(unpack(theme.buttonBgAlt or theme.buttonBg))
                    b:SetBackdropBorderColor(unpack(theme.borderPrimary))
                    b.Text:SetTextColor(unpack(theme.textPrimary))
                end)
                local t = lv.GetTheme()
                btn:SetBackdropColor(unpack(t.buttonBgAlt or t.buttonBg))
                btn:SetBackdropBorderColor(unpack(t.borderPrimary))
                btn.Text:SetTextColor(unpack(t.textPrimary))
            end
        end)
    end

    PlannerFrame.rows = {}
    for i = 1, 6 do
        local row = CreateFrame("Frame", nil, PlannerFrame)
        row:SetSize(248, 34)
        row:SetPoint("TOPLEFT", 16, -122 - ((i - 1) * 38))

        row.check = CreateFrame("CheckButton", nil, row,
            lv.IsForever and "UICheckButtonTemplate" or "InterfaceOptionsCheckButtonTemplate")
        if lv.IsForever then row.check:SetSize(24, 24) end
        row.check:SetPoint("LEFT", 2, 0)

        row.bg = CreateFrame("Frame", nil, row, "BackdropTemplate")
        row.bg:SetPoint("LEFT", row.check, "RIGHT", 4, 0)
        row.bg:SetSize(216, 28)
        row.bg:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 10, insets = { left = 2, right = 2, top = 2, bottom = 2 } })

        row.edit = CreateFrame("EditBox", nil, row.bg)
        row.edit:SetPoint("TOPLEFT", 6, -3)
        row.edit:SetPoint("BOTTOMRIGHT", -6, 3)
        row.edit:SetFontObject(ChatFontNormal)
        row.edit:SetAutoFocus(false)
        row.edit:SetTextInsets(0, 0, 0, 0)
        row.edit:SetJustifyH("LEFT")
        row.edit:SetMaxLetters(80)

        PlannerFrame.rows[i] = row

        C_Timer.After(0, function()
            if lv.RegisterThemedElement then
                lv.RegisterThemedElement(row.bg, function(f, theme)
                    f:SetBackdropColor(unpack(theme.dataBoxBgAlt or theme.dataBoxBg))
                    f:SetBackdropBorderColor(unpack(theme.borderPrimary))
                end)
                local t = lv.GetTheme()
                row.bg:SetBackdropColor(unpack(t.dataBoxBgAlt or t.dataBoxBg))
                row.bg:SetBackdropBorderColor(unpack(t.borderPrimary))
            end
        end)
    end

    function lv.UpdateWeeklyPlannerFrame()
        if not PlannerFrame then return end
        local trackedChars = GetTrackedPlannerCharacters()
        if not currentPlannerChar or not LiteVaultDB or not LiteVaultDB[currentPlannerChar] then
            currentPlannerChar = lv.PLAYER_KEY
        end
        if not LiteVaultDB[currentPlannerChar] and trackedChars[1] then
            currentPlannerChar = trackedChars[1]
        end

        local entries = GetPlannerEntries(currentPlannerChar)
        local nameOnly = lv.GetCharacterName and lv.GetCharacterName(currentPlannerChar) or (currentPlannerChar or lv.PLAYER_KEY or ""):match("^([^-]+)") or (UnitName("player") or _G.UNKNOWN or L["LABEL_UNKNOWN"])
        plannerTitle:SetText(string.format(UIText("TITLE_CHARACTER_WEEKLY_PLANNER_FMT"), nameOnly, UIText("TITLE_WEEKLY_PLANNER")))
        plannerCharBtn.Text:SetText(nameOnly)

        local visibleCount = 0
        for i, charKey in ipairs(trackedChars) do
            local btn = PlannerFrame.charButtons[i]
            if btn then
                visibleCount = visibleCount + 1
                local shortName = CharacterDisplayName(charKey)
                btn.Text:SetText(shortName)
                btn.charKey = charKey
                btn:Show()
                btn:SetScript("OnClick", function(self)
                    currentPlannerChar = self.charKey
                    plannerCharMenu:Hide()
                    if lv.UpdateWeeklyPlannerFrame then
                        lv.UpdateWeeklyPlannerFrame()
                    end
                end)
            end
        end
        for i = visibleCount + 1, #PlannerFrame.charButtons do
            PlannerFrame.charButtons[i]:Hide()
            PlannerFrame.charButtons[i].charKey = nil
        end
        local shownRows = math.min(visibleCount, #PlannerFrame.charButtons)
        plannerCharMenu:SetHeight(math.max(30, 12 + (shownRows * 22)))

        if not entries then return end

        for i, row in ipairs(PlannerFrame.rows) do
            local entry = entries[i]
            if entry then
                row.check:SetChecked(entry.checked and true or false)
                row.edit:SetText(entry.text or "")
                row.check:SetScript("OnClick", function(self)
                    entry.checked = self:GetChecked() and true or false
                end)
                row.edit:SetScript("OnEnterPressed", function(self)
                    self:ClearFocus()
                end)
                row.edit:SetScript("OnEscapePressed", function(self)
                    self:ClearFocus()
                    self:SetText(entry.text or "")
                end)
                row.edit:SetScript("OnTextChanged", function(self, userInput)
                    if userInput then
                        entry.text = self:GetText() or ""
                    end
                end)
            end
        end
    end

    plannerCharBtn:SetScript("OnClick", function()
        if plannerCharMenu:IsShown() then
            plannerCharMenu:Hide()
        else
            if lv.UpdateWeeklyPlannerFrame then
                lv.UpdateWeeklyPlannerFrame()
            end
            plannerCharMenu:ClearAllPoints()
            plannerCharMenu:SetPoint("TOPLEFT", plannerCharBtn, "BOTTOMLEFT", 0, -4)
            plannerCharMenu:Show()
        end
    end)
    plannerCharBtn:SetScript("OnEnter", function(self)
        local t = lv.GetTheme()
        self:SetBackdropBorderColor(unpack(t.borderHover))
        self:SetBackdropColor(unpack(t.buttonBgHover))
    end)
    plannerCharBtn:SetScript("OnLeave", function(self)
        local t = lv.GetTheme()
        self:SetBackdropBorderColor(unpack(t.borderPrimary))
        self:SetBackdropColor(unpack(t.buttonBg))
    end)

    worldEventsBtn:SetScript("OnClick", function()
        if WorldEventsFrame:IsShown() then
            WorldEventsFrame:Hide()
        else
            if lv.FilterFrame and lv.FilterFrame:IsShown() then
                lv.FilterFrame:Hide()
            end
            if PlannerFrame:IsShown() then
                PlannerFrame:Hide()
            end
            plannerCharMenu:Hide()
            lv.UpdateWorldEventsFrame()
            WorldEventsFrame:Show()
        end
    end)

    worldEventsBtn:SetScript("OnEnter", function(self)
        local t = lv.GetTheme()
        self:SetBackdropBorderColor(unpack(t.borderHover))
        self:SetBackdropColor(unpack(t.buttonBgHover))
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(L["TOOLTIP_WORLD_EVENTS_TITLE"], 1, 0.82, 0)
        GameTooltip:AddLine(L["TOOLTIP_WORLD_EVENTS_DESC"], 1, 1, 1)
        GameTooltip:Show()
    end)
    worldEventsBtn:SetScript("OnLeave", function(self)
        local t = lv.GetTheme()
        self:SetBackdropBorderColor(unpack(t.borderPrimary))
        self:SetBackdropColor(unpack(t.buttonBg))
        GameTooltip:Hide()
    end)

    plannerBtn:SetScript("OnClick", function()
        if PlannerFrame:IsShown() then
            PlannerFrame:Hide()
            plannerCharMenu:Hide()
        else
            if lv.FilterFrame and lv.FilterFrame:IsShown() then
                lv.FilterFrame:Hide()
            end
            if WorldEventsFrame:IsShown() then
                WorldEventsFrame:Hide()
            end
            if lv.UpdateWeeklyPlannerFrame then
                lv.UpdateWeeklyPlannerFrame()
            end
            PlannerFrame:Show()
        end
    end)

    plannerBtn:SetScript("OnEnter", function(self)
        local t = lv.GetTheme()
        self:SetBackdropBorderColor(unpack(t.borderHover))
        self:SetBackdropColor(unpack(t.buttonBgHover))
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(UIText("TOOLTIP_WEEKLY_PLANNER_TITLE"), 1, 0.82, 0)
        GameTooltip:AddLine(UIText("TOOLTIP_WEEKLY_PLANNER_DESC"), 1, 1, 1)
        GameTooltip:Show()
    end)
    plannerBtn:SetScript("OnLeave", function(self)
        local t = lv.GetTheme()
        self:SetBackdropBorderColor(unpack(t.borderPrimary))
        self:SetBackdropColor(unpack(t.buttonBg))
        GameTooltip:Hide()
    end)

    -- Initialize localized day names
    DAY_NAMES = {L["DAY_SUN"], L["DAY_MON"], L["DAY_TUE"], L["DAY_WED"], L["DAY_THU"], L["DAY_FRI"], L["DAY_SAT"]}

    -- Store day headers for theming
    lv.dayHeaders = {}
    for i, name in ipairs(DAY_NAMES) do
        local h = CreateFrame("Frame", nil, CalFrame, "BackdropTemplate")
        h:SetSize(44, 20)
        h:SetPoint("TOPLEFT", 14 + ((i-1)*48), -55)
        h:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Buttons\\UI-SliderBar-Border", edgeSize = 8, insets = { left = 3, right = 3, top = 3, bottom = 3 } })
        local t = h:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        t:SetPoint("CENTER"); t:SetText(name); t:SetTextColor(1, 1, 1)
        h.dayText = t  -- Store reference for refresh
        lv.dayHeaders[i] = h
    end

    -- Function to refresh day header text when locale changes
    function lv.RefreshCalendarLocale()
        DAY_NAMES = {L["DAY_SUN"], L["DAY_MON"], L["DAY_TUE"], L["DAY_WED"], L["DAY_THU"], L["DAY_FRI"], L["DAY_SAT"]}
        for i, h in ipairs(lv.dayHeaders) do
            if h.dayText then
                h.dayText:SetText(DAY_NAMES[i])
            end
        end
        -- Also refresh the calendar to update month name
        if lv.UpdateCalendar then lv.UpdateCalendar() end
    end

    -- Register day headers for theming
    C_Timer.After(0, function()
        if lv.RegisterThemedElement and lv.dayHeaders then
            for _, h in ipairs(lv.dayHeaders) do
                lv.RegisterThemedElement(h, function(f, theme)
                    f:SetBackdropColor(unpack(theme.calendarHeaderBg))
                    f.dayText:SetTextColor(unpack(theme.textMuted))
                end)
            end
            local t = lv.GetTheme()
            for _, h in ipairs(lv.dayHeaders) do
                h:SetBackdropColor(unpack(t.calendarHeaderBg))
                h.dayText:SetTextColor(unpack(t.textMuted))
            end
        end
    end)

    -- Calendar header: the month name on the panel with thin chevrons either
    -- side, and plain gray weekday labels.
    -- A chevron from two short strokes. SetRotation turns counter-clockwise, so
    -- +45 degrees draws "/" and -45 degrees draws "\".
    --   "<": upper stroke "/" up-right of the tip, lower stroke "\" down-right.
    --   ">": upper stroke "\" up-left of the tip, lower stroke "/" down-left.
    local CHEVRON_STROKES = {
        left  = { { math.pi / 4, 2, 2.5 }, { -math.pi / 4, 2, -2.5 } },
        right = { { -math.pi / 4, -2, 2.5 }, { math.pi / 4, -2, -2.5 } },
    }
    local function EnsureChevron(button, pointsLeft)
        if button.modernChevron then return end
        button.modernChevron = {}
        for i, stroke in ipairs(CHEVRON_STROKES[pointsLeft and "left" or "right"]) do
            local line = button:CreateTexture(nil, "OVERLAY")
            line:SetSize(8, 2)
            line:SetColorTexture(1, 1, 1, 1)
            line:SetPoint("CENTER", button, "CENTER", stroke[2], stroke[3])
            line:SetRotation(stroke[1])
            button.modernChevron[i] = line
        end
    end

    function lv.LayoutCalendarChrome()
        local t = lv.GetTheme()
        for _, button in ipairs({ plannerBtn, worldEventsBtn, filterBtn }) do
            lv.ApplyLinkButton(button)
        end
        for _, button in ipairs({ prevMonth, nextMonth }) do
            local normal, pushed = button:GetNormalTexture(), button:GetPushedTexture()
            if normal then normal:SetAlpha(0) end
            if pushed then pushed:SetAlpha(0) end
        end
        EnsureChevron(prevMonth, true)
        EnsureChevron(nextMonth, false)
        headerBg:SetBackdropColor(0, 0, 0, 0)
        headerBg:SetBackdropBorderColor(0, 0, 0, 0)
        lv.calTitle:SetTextColor(unpack(t.textPrimary))
        for i, h in ipairs(lv.dayHeaders) do
            h:SetBackdropColor(0, 0, 0, 0)
            h:SetBackdropBorderColor(0, 0, 0, 0)
            h.dayText:SetText(lv.ModernLabel(DAY_NAMES and DAY_NAMES[i] or h.dayText:GetText()))
            h.dayText:SetTextColor(unpack(t.textMuted))
        end
        for _, button in ipairs({ prevMonth, nextMonth }) do
            for _, line in ipairs(button.modernChevron) do
                line:Show()
                line:SetVertexColor(unpack(t.textSecondary))
            end
        end
    end

    C_Timer.After(0, function()
        if lv.RegisterThemedElement then
            lv.RegisterThemedElement(headerBg, function() lv.LayoutCalendarChrome() end)
        end
        lv.LayoutCalendarChrome()
    end)

    -- Calendar body, run after each month is drawn.
    -- Modern (the event-bars mockup): month-long events as capsules above the
    -- weekdays; every other event as one named bar across the days it runs,
    -- stacked in up to two lanes per week (a "+N" in the corner of a day when
    -- more overlap); a details line for the selected day under the grid; the
    -- links under that; and the panel sized to fit.
    local LINK_GAP = 14
    local CELL_W, CELL_STEP_X = 44, 48
    local BAR_HEIGHT, BAR_TOP, LANE_STEP, MAX_LANES = 12, 17, 13, 2
    local STRIP_HEIGHT, STRIP_STEP, MAX_STRIPS = 20, 24, 2
    local DETAILS_HEIGHT = 56
    local CIRCLE = "Interface\\CharacterFrame\\TempPortraitAlphaMask"
    -- Softer event colors (the mockup's), light enough for dark label text.
    local EVENT_COLORS = {
        timewalking = { 0.239, 0.647, 0.957 },
        darkmoon = { 0.690, 0.486, 0.949 },
        dungeon = { 0.310, 0.753, 0.553 },
        pvp = { 0.898, 0.325, 0.294 },
        bonus = { 0.961, 0.620, 0.231 },
    }
    local LABEL_COLOR = { 0.063, 0.082, 0.102 }
    lv.CALENDAR_EVENT_COLORS = EVENT_COLORS

    local barPool, stripPool = {}, {}
    local detailsFrame

    -- A bar: optional half-circle ends (only where the event really starts or
    -- ends), a fill between them, and the event name in dark text.
    local function AcquireBar(pool, index)
        local bar = pool[index]
        if bar then return bar end
        bar = CreateFrame("Frame", nil, CalFrame)
        bar:EnableMouse(false)
        bar.left = bar:CreateTexture(nil, "ARTWORK")
        bar.left:SetTexture(CIRCLE)
        bar.left:SetTexCoord(0, 0.5, 0, 1)
        bar.right = bar:CreateTexture(nil, "ARTWORK")
        bar.right:SetTexture(CIRCLE)
        bar.right:SetTexCoord(0.5, 1, 0, 1)
        bar.middle = bar:CreateTexture(nil, "ARTWORK")
        bar.middle:SetTexture("Interface\\Buttons\\WHITE8X8")
        bar.text = bar:CreateFontString(nil, "OVERLAY")
        bar.text:SetFont(lv.LocaleFont(STANDARD_TEXT_FONT), 9, "")
        bar.text:SetShadowOffset(0, 0)
        bar.text:SetJustifyH("LEFT")
        bar.text:SetWordWrap(false)
        bar.note = bar:CreateFontString(nil, "OVERLAY")
        bar.note:SetFont(lv.LocaleFont(STANDARD_TEXT_FONT), 9, "")
        bar.note:SetShadowOffset(0, 0)
        bar.note:SetJustifyH("RIGHT")
        pool[index] = bar
        return bar
    end

    local function PaintBar(bar, width, height, color, roundStart, roundEnd, label, note)
        bar:SetSize(width, height)
        bar:SetFrameLevel(CalFrame:GetFrameLevel() + 20)
        local radius = height / 2
        bar.left:ClearAllPoints()
        bar.left:SetSize(radius, height)
        bar.left:SetPoint("LEFT", bar, "LEFT", 0, 0)
        bar.left:SetShown(roundStart)
        bar.right:ClearAllPoints()
        bar.right:SetSize(radius, height)
        bar.right:SetPoint("RIGHT", bar, "RIGHT", 0, 0)
        bar.right:SetShown(roundEnd)
        bar.middle:ClearAllPoints()
        bar.middle:SetPoint("TOPLEFT", bar, "TOPLEFT", roundStart and radius or 0, 0)
        bar.middle:SetPoint("BOTTOMRIGHT", bar, "BOTTOMRIGHT", roundEnd and -radius or 0, 0)
        for _, part in ipairs({ bar.left, bar.right, bar.middle }) do
            part:SetVertexColor(color[1], color[2], color[3], 1)
        end
        local pad = math.max(4, radius)
        -- Font set on every paint, so it follows a language switch.
        bar.text:SetFont(lv.LocaleFont(STANDARD_TEXT_FONT), 9, "")
        bar.note:SetFont(lv.LocaleFont(STANDARD_TEXT_FONT), 9, "")
        bar.note:ClearAllPoints()
        bar.note:SetPoint("RIGHT", bar, "RIGHT", -pad, 0)
        bar.note:SetText(note or "")
        bar.note:SetTextColor(LABEL_COLOR[1], LABEL_COLOR[2], LABEL_COLOR[3], 0.75)
        local noteWidth = note and math.ceil(bar.note:GetStringWidth() or 0) + 8 or 0
        bar.text:ClearAllPoints()
        bar.text:SetPoint("LEFT", bar, "LEFT", pad, 0)
        bar.text:SetWidth(math.max(1, width - pad * 2 - noteWidth))
        bar.text:SetText(label or "")
        bar.text:SetTextColor(LABEL_COLOR[1], LABEL_COLOR[2], LABEL_COLOR[3], 1)
        bar:Show()
    end

    local function HidePool(pool, from)
        for i = from or 1, #pool do pool[i]:Hide() end
    end

    local function CalendarDate(info)
        if type(info) ~= "table" then return nil end
        local ok, year, month, day = pcall(function() return info.year, info.month, info.monthDay end)
        if ok and year and month and day then return year, month, day end
        return nil
    end

    -- "Dec 1": month names in Latin script are cut to three letters; other
    -- scripts keep the full localized name.
    local function ShortDate(year, month, day)
        local name = L["MONTH_" .. month] or tostring(month)
        if not name:find("[\128-\255]") and #name > 3 then
            name = name:sub(1, 3)
        end
        return string.format("%s %d", name, day)
    end

    local function EnsureDetails()
        if detailsFrame then return detailsFrame end
        detailsFrame = CreateFrame("Frame", nil, CalFrame)
        detailsFrame:SetSize(332, DETAILS_HEIGHT)
        detailsFrame.bg = detailsFrame:CreateTexture(nil, "BACKGROUND")
        detailsFrame.bg:SetAllPoints()
        detailsFrame.bg:SetTexture("Interface\\Buttons\\WHITE8X8")
        detailsFrame.title = detailsFrame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        detailsFrame.title:SetPoint("TOPLEFT", 10, -8)
        detailsFrame.title:SetJustifyH("LEFT")
        detailsFrame.items = {}
        return detailsFrame
    end

    -- One details item: an optional color square and a one-line label.
    local function AcquireDetailsItem(index)
        local item = detailsFrame.items[index]
        if item then return item end
        item = {}
        item.swatch = detailsFrame:CreateTexture(nil, "ARTWORK")
        item.swatch:SetTexture("Interface\\Buttons\\WHITE8X8")
        item.swatch:SetSize(8, 8)
        item.label = detailsFrame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        item.label:SetJustifyH("LEFT")
        item.label:SetWordWrap(false)
        detailsFrame.items[index] = item
        return item
    end

    -- Lays out { color, text, textColor } items left to right, moving a whole
    -- item to the next line when it does not fit. Past the last line, a
    -- "+N more" item stands in for the rest. Returns the number of lines used.
    local DETAILS_INNER_WIDTH, DETAILS_LINE, DETAILS_MAX_LINES, ITEM_GAP = 312, 15, 3, 14
    local function LayoutDetailsItems(entries, textColor, maxLines)
        maxLines = maxLines or DETAILS_MAX_LINES
        local x, line, used = 0, 1, 0

        -- Sets an item's text and returns its full width (square + label).
        local function Prepare(index, entry)
            local item = AcquireDetailsItem(index)
            item.label:SetText(entry.text)
            item.label:SetTextColor(unpack(entry.textColor or textColor))
            local swatchWidth = entry.color and 12 or 0
            local labelWidth = math.min(math.ceil(item.label:GetStringWidth() or 0), DETAILS_INNER_WIDTH - swatchWidth)
            return item, swatchWidth, labelWidth
        end

        local function Put(item, entry, swatchWidth, labelWidth)
            local top = -26 - (line - 1) * DETAILS_LINE
            item.swatch:ClearAllPoints()
            if entry.color then
                item.swatch:SetPoint("TOPLEFT", detailsFrame, "TOPLEFT", 10 + x, top - 2)
                item.swatch:SetVertexColor(entry.color[1], entry.color[2], entry.color[3], 1)
                item.swatch:Show()
            else
                item.swatch:Hide()
            end
            item.label:ClearAllPoints()
            item.label:SetPoint("TOPLEFT", detailsFrame, "TOPLEFT", 10 + x + swatchWidth, top)
            item.label:SetWidth(labelWidth + 2)
            item.label:Show()
            x = x + swatchWidth + labelWidth + ITEM_GAP
        end

        for i, entry in ipairs(entries) do
            used = used + 1
            local item, swatchWidth, labelWidth = Prepare(used, entry)
            local width = swatchWidth + labelWidth
            local wraps = x > 0 and x + width > DETAILS_INNER_WIDTH
            if wraps and line >= maxLines then
                -- Out of lines: this slot says how many items did not fit.
                local more = { text = string.format("+%d", #entries - i + 1), textColor = textColor }
                item, swatchWidth, labelWidth = Prepare(used, more)
                Put(item, more, swatchWidth, labelWidth)
                break
            end
            if wraps then line, x = line + 1, 0 end
            Put(item, entry, swatchWidth, labelWidth)
        end
        for i = used + 1, #detailsFrame.items do
            detailsFrame.items[i].swatch:Hide()
            detailsFrame.items[i].label:Hide()
        end
        return line
    end

    function lv.LayoutCalendarBody(rows)
        local links = { plannerBtn, worldEventsBtn, filterBtn }
        for _, button in ipairs(links) do button:ClearAllPoints() end

        local t = lv.GetTheme()
        -- The right column starts level with the Sort row, as in the mockup.
        CalFrame:ClearAllPoints()
        CalFrame:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -(lv.CALENDAR_RIGHT_GAP or 28), -CALENDAR_MODERN_TOP_GAP)
        local month = lv.calMonth or {}
        local events = month.events or {}
        local offset = month.startOffset or 0
        local daysInMonth = month.daysInMonth or 30

        -- Sort events into month-long ones and runs of consecutive days.
        local allMonth, runs = {}, {}
        for _, record in pairs(events) do
            local covered = 0
            for day = 1, daysInMonth do
                if record.days[day] then covered = covered + 1 end
            end
            if covered == daysInMonth then
                allMonth[#allMonth + 1] = record
            else
                local day = 1
                while day <= daysInMonth do
                    if record.days[day] then
                        local first = day
                        while day < daysInMonth and record.days[day + 1] do day = day + 1 end
                        runs[#runs + 1] = { record = record, from = first, to = day }
                    end
                    day = day + 1
                end
            end
        end
        local function ByOrder(a, b)
            if a.order ~= b.order then return (a.order or 99) < (b.order or 99) end
            return a.title < b.title
        end
        table.sort(allMonth, ByOrder)

        -- Events of the same type as a month-long strip (for example the weekly
        -- Timewalking dungeon events under Turbulent Timeways) fold into that
        -- strip: they are listed in the day details, not drawn as bars.
        local stripTypes = {}
        for _, record in ipairs(allMonth) do stripTypes[record.key] = true end
        local kept = {}
        for _, run in ipairs(runs) do
            if not stripTypes[run.record.key] then kept[#kept + 1] = run end
        end
        runs = kept

        -- Fixed panel height: the calendar, the weekly quests and the totals fill
        -- the right column exactly (bottom level with the Folio strip), so the
        -- panels never move from month to month. The space left under the grid
        -- decides how many details lines fit; a 6-week month with two month-long
        -- events keeps only the first strip (the other is in the day details).
        rows = math.max(4, math.min(6, rows or 5))
        local windowHeight = (lv.Layout and lv.Layout.mainFrameHeight) or 820
        local weeklyHeight = (lv.WeeklyBox and lv.WeeklyBox:GetHeight()) or 175
        if weeklyHeight < 100 then weeklyHeight = 175 end
        local calHeight = math.floor(windowHeight - CALENDAR_MODERN_TOP_GAP - CALENDAR_MODERN_BOTTOM_GAP
            - (weeklyHeight + 8) - ((lv.TOTALS_MODERN_HEIGHT or 58) + 6))
        calHeight = lv.CALENDAR_PANEL_HEIGHT or calHeight -- fixed on Forever, which has no weekly box
        local linkTop = -(calHeight - 12 - 18)
        local function DetailsRoom(stripCount)
            local stripSpace = stripCount > 0 and (stripCount * STRIP_STEP + 4) or 0
            local gridBottomAt = -44 - stripSpace - 18 - (rows - 1) * lv.CALENDAR_MODERN_ROW_STEP - lv.CALENDAR_MODERN_DAY_HEIGHT
            return (gridBottomAt - 10) - (linkTop + 8)
        end
        local strips = math.min(#allMonth, MAX_STRIPS)
        while strips > 1 and DetailsRoom(strips) < 26 + DETAILS_LINE + 6 do
            strips = strips - 1
        end
        local maxDetailsLines = math.max(1, math.min(DETAILS_MAX_LINES, math.floor((DetailsRoom(strips) - 32) / DETAILS_LINE)))

        -- Month-long capsules under the month name.
        local y = -44
        for i = 1, strips do
            local record = allMonth[i]
            local strip = AcquireBar(stripPool, i)
            strip:ClearAllPoints()
            strip:SetPoint("TOPLEFT", CalFrame, "TOPLEFT", 14, y)
            local note
            local sy, sm, sd = CalendarDate(record.startTime)
            local ey, em, ed = CalendarDate(record.endTime)
            if sy and ey then
                note = ShortDate(sy, sm, sd) .. " – " .. ShortDate(ey, em, ed)
            end
            PaintBar(strip, 332, STRIP_HEIGHT, EVENT_COLORS[record.key] or EVENT_COLORS.bonus, true, true, record.title, note)
            y = y - STRIP_STEP
        end
        HidePool(stripPool, strips + 1)
        if strips > 0 then y = y - 4 end

        -- Weekday labels, then the grid.
        for i, h in ipairs(lv.dayHeaders) do
            h:ClearAllPoints()
            h:SetSize(44, 14)
            h:SetPoint("TOPLEFT", CalFrame, "TOPLEFT", 14 + (i - 1) * CELL_STEP_X, y)
            h.dayText:SetFont(lv.LocaleFont(STANDARD_TEXT_FONT), 10, "")
            h.dayText:SetText(lv.ModernLabel(DAY_NAMES and DAY_NAMES[i] or h.dayText:GetText()))
            h.dayText:SetTextColor(unpack(t.textMuted))
        end
        local gridTop = y - 18
        local rowStep = lv.CALENDAR_MODERN_ROW_STEP
        for i = 1, 42 do
            local btn = dayButtons[i]
            if btn and btn:IsShown() then
                btn:ClearAllPoints()
                btn:SetPoint("TOPLEFT", CalFrame, "TOPLEFT", 14 + ((i - 1) % 7) * CELL_STEP_X, gridTop - math.floor((i - 1) / 7) * rowStep)
            end
        end

        -- Split each run at week rows; an end is rounded only where the event
        -- really starts or ends (not where it continues from or into another
        -- month).
        local segments = {}
        for _, run in ipairs(runs) do
            local record = run.record
            local sy, sm = CalendarDate(record.startTime)
            local ey, em = CalendarDate(record.endTime)
            local startedBefore = sy and (sy < month.year or (sy == month.year and sm < month.month))
            local endsAfter = ey and (ey > month.year or (ey == month.year and em > month.month))
            local opens = not (run.from == 1 and startedBefore)
            local closes = not (run.to == daysInMonth and endsAfter)
            local day = run.from
            while day <= run.to do
                local index = day - 1 + offset
                local row, col = math.floor(index / 7), index % 7
                local rowEnd = math.min(run.to, day + (6 - col))
                segments[#segments + 1] = {
                    record = record, row = row, startCol = col, endCol = (rowEnd - 1 + offset) % 7,
                    from = day, to = rowEnd,
                    roundStart = opens and day == run.from, roundEnd = closes and rowEnd == run.to,
                }
                day = rowEnd + 1
            end
        end
        table.sort(segments, function(a, b)
            if a.row ~= b.row then return a.row < b.row end
            if a.startCol ~= b.startCol then return a.startCol < b.startCol end
            return ByOrder(a.record, b.record)
        end)

        -- Lanes per week row: each segment takes the lowest lane free from its
        -- first column. Segments past the last lane count toward "+N".
        local laneEnds, overflow = {}, {}
        local drawn = 0
        for _, seg in ipairs(segments) do
            laneEnds[seg.row] = laneEnds[seg.row] or {}
            local lanes = laneEnds[seg.row]
            local lane = 1
            while lanes[lane] and lanes[lane] >= seg.startCol do lane = lane + 1 end
            lanes[lane] = seg.endCol
            if lane <= MAX_LANES then
                drawn = drawn + 1
                local bar = AcquireBar(barPool, drawn)
                local left = 14 + seg.startCol * CELL_STEP_X + (seg.roundStart and 3 or 0)
                local right = 14 + seg.endCol * CELL_STEP_X + CELL_W - (seg.roundEnd and 3 or 0)
                local top = gridTop - seg.row * rowStep - BAR_TOP - (lane - 1) * LANE_STEP
                bar:ClearAllPoints()
                bar:SetPoint("TOPLEFT", CalFrame, "TOPLEFT", left, top)
                -- A one-day piece is too short for a readable name: color only
                -- (the day's details line names it).
                local label = (seg.endCol > seg.startCol) and seg.record.title or nil
                PaintBar(bar, right - left, BAR_HEIGHT, EVENT_COLORS[seg.record.key] or EVENT_COLORS.bonus,
                    seg.roundStart, seg.roundEnd, label)
            else
                for d = seg.from, seg.to do overflow[d] = (overflow[d] or 0) + 1 end
            end
        end
        HidePool(barPool, drawn + 1)
        for i = 1, 42 do
            local btn = dayButtons[i]
            if btn and btn.moreText then
                local extra = btn.dayNum and overflow[btn.dayNum]
                if btn:IsShown() and extra then
                    btn.moreText:SetText("+" .. extra)
                    btn.moreText:SetTextColor(unpack(t.textSecondary))
                    btn.moreText:Show()
                else
                    btn.moreText:Hide()
                end
            end
        end

        -- Details for the selected day.
        local gridBottom = gridTop - (rows - 1) * rowStep - lv.CALENDAR_MODERN_DAY_HEIGHT
        local details = EnsureDetails()
        details:ClearAllPoints()
        details:SetPoint("TOPLEFT", CalFrame, "TOPLEFT", 14, gridBottom - 10)
        local inset = t.modernInset or t.backgroundSolid
        details.bg:SetVertexColor(inset[1], inset[2], inset[3], 1)
        local day = lv.calSelectedDay or 1
        local weekday = DAY_NAMES and DAY_NAMES[((day - 1 + offset) % 7) + 1] or ""
        local title = string.format("%s, %s", weekday, ShortDate(month.year or 0, month.month or 1, day))
        if month.today == day then
            title = title .. lv.TextSeparator() .. (_G.TODAY or "Today")
        end
        details.title:SetText(title)
        details.title:SetTextColor(unpack(t.textPrimary))
        -- Net gold first (short), then the day's events in type order.
        local entries = {}
        local stats = month.money and month.money[day]
        if stats and stats.net and stats.net ~= 0 then
            local gold = math.floor(math.abs(stats.net) / 10000)
            local formatted = lv.FormatGoldThousands and lv.FormatGoldThousands(gold) or tostring(gold)
            entries[#entries + 1] = {
                text = string.format("%s%sg", stats.net > 0 and "+" or "-", formatted),
                textColor = stats.net > 0 and { 0.333, 1, 0.333, 1 } or { 1, 0.4, 0.4, 1 },
            }
        end
        local dayEvents = {}
        for _, record in pairs(events) do
            if record.days[day] then dayEvents[#dayEvents + 1] = record end
        end
        table.sort(dayEvents, ByOrder)
        for _, record in ipairs(dayEvents) do
            entries[#entries + 1] = { color = EVENT_COLORS[record.key] or EVENT_COLORS.bonus, text = record.title }
        end
        if #entries == 0 then
            entries[1] = { text = _G.NONE or "None" }
        end
        local lines = LayoutDetailsItems(entries, t.textSecondary, maxDetailsLines)
        local detailsHeight = 26 + lines * DETAILS_LINE + 6
        details:SetHeight(detailsHeight)
        details:Show()

        -- Links: plain text, right-aligned along the bottom of the panel.
        for _, button in ipairs(links) do
            local width = button.Text and (button.Text:GetStringWidth() or 0) or 60
            button:SetSize(math.ceil(width) + 4, 18)
        end
        filterBtn:SetPoint("TOPRIGHT", CalFrame, "TOPRIGHT", -14, linkTop)
        worldEventsBtn:SetPoint("RIGHT", filterBtn, "LEFT", -LINK_GAP, 0)
        plannerBtn:SetPoint("RIGHT", worldEventsBtn, "LEFT", -LINK_GAP, 0)

        CalFrame:SetHeight(calHeight)
    end

end

-- Modern calendar grid sizes (day cells are tall enough for two event bars).
lv.CALENDAR_MODERN_WEEKDAY_TOP = -48
lv.CALENDAR_MODERN_GRID_TOP = -66
lv.CALENDAR_MODERN_ROW_STEP = 48
lv.CALENDAR_MODERN_DAY_HEIGHT = 44

-- 2. UPDATE LOGIC
function lv.UpdateCalendar()
    if not lv.calTitle or not lv.CalFrame then return end
    local today = date("*t")
    if not lv.VIEW_MONTH then lv.VIEW_MONTH, lv.VIEW_YEAR = today.month, today.year end

    local firstTime = time({year=lv.VIEW_YEAR, month=lv.VIEW_MONTH, day=1})
    local firstDay = date("*t", firstTime)
    -- Use localized month name
    local monthName = L["MONTH_" .. lv.VIEW_MONTH] or date("%B", firstTime)
    lv.calTitle:SetText(string.format(L["CALENDAR_MONTH_YEAR_FMT"], monthName, lv.VIEW_YEAR))
    
    if (lv.VIEW_YEAR % 4 == 0 and (lv.VIEW_YEAR % 100 ~= 0 or lv.VIEW_YEAR % 400 == 0)) then DAYS_IN_MONTH[2] = 29 else DAYS_IN_MONTH[2] = 28 end
    local startOffset = firstDay.wday - 1
    local moneyStatsByDay, bestMoneyDay, worstMoneyDay = GetCalendarMoneyStats(lv.VIEW_YEAR, lv.VIEW_MONTH)

    -- Modern event bars: every shown event's days this month, keyed by title.
    -- The selected day resets to today (or the 1st) when the month changes.
    local monthEvents = {}
    local monthKey = lv.VIEW_YEAR * 100 + lv.VIEW_MONTH
    if lv.calSelectedMonth ~= monthKey then
        lv.calSelectedMonth = monthKey
        local isThisMonth = (lv.VIEW_MONTH == today.month and lv.VIEW_YEAR == today.year)
        lv.calSelectedDay = isThisMonth and today.day or 1
    end

    for i=1, 42 do
        if not dayButtons[i] then
            dayButtons[i] = CreateFrame("Button", nil, lv.CalFrame, "BackdropTemplate")
            dayButtons[i]:SetSize(44, 44)
            dayButtons[i]:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Buttons\\UI-SliderBar-Border", edgeSize = 8, insets = { left = 2, right = 2, top = 2, bottom = 2 } })
            dayButtons[i].surfaceUpper = dayButtons[i]:CreateTexture(nil, "BACKGROUND", nil, 1)
            dayButtons[i].surfaceUpper:SetTexture("Interface\\Buttons\\WHITE8X8")
            dayButtons[i].surfaceUpper:SetPoint("TOPLEFT", 2, -2)
            dayButtons[i].surfaceUpper:SetPoint("TOPRIGHT", -2, -2)
            dayButtons[i].surfaceUpper:SetHeight(8)
            dayButtons[i].surfaceUpperTransition = dayButtons[i]:CreateTexture(nil, "BACKGROUND", nil, 1)
            dayButtons[i].surfaceUpperTransition:SetTexture("Interface\\Buttons\\WHITE8X8")
            dayButtons[i].surfaceUpperTransition:SetPoint("TOPLEFT", 2, -10)
            dayButtons[i].surfaceUpperTransition:SetPoint("TOPRIGHT", -2, -10)
            dayButtons[i].surfaceUpperTransition:SetHeight(8)
            dayButtons[i].surfaceLower = dayButtons[i]:CreateTexture(nil, "BACKGROUND", nil, 2)
            dayButtons[i].surfaceLower:SetTexture("Interface\\Buttons\\WHITE8X8")
            dayButtons[i].surfaceLower:SetPoint("BOTTOMLEFT", 2, 2)
            dayButtons[i].surfaceLower:SetPoint("BOTTOMRIGHT", -2, 2)
            dayButtons[i].surfaceLower:SetHeight(12)
            dayButtons[i].todayTint = dayButtons[i]:CreateTexture(nil, "BACKGROUND", nil, 3)
            dayButtons[i].todayTint:SetTexture("Interface\\Buttons\\WHITE8X8")
            dayButtons[i].todayTint:SetPoint("TOPLEFT", 2, -2)
            dayButtons[i].todayTint:SetPoint("TOPRIGHT", -2, -2)
            dayButtons[i].todayTint:SetHeight(8)
            dayButtons[i].todayTintTransition = dayButtons[i]:CreateTexture(nil, "BACKGROUND", nil, 3)
            dayButtons[i].todayTintTransition:SetTexture("Interface\\Buttons\\WHITE8X8")
            dayButtons[i].todayTintTransition:SetPoint("TOPLEFT", 2, -10)
            dayButtons[i].todayTintTransition:SetPoint("TOPRIGHT", -2, -10)
            dayButtons[i].todayTintTransition:SetHeight(8)
            dayButtons[i].todayTint:Hide()
            dayButtons[i].todayTintTransition:Hide()
            dayButtons[i].text = dayButtons[i]:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            dayButtons[i].text:SetPoint("TOPLEFT", 5, -5)
            dayButtons[i].bars = {}
            for j=1, 5 do 
                local t = dayButtons[i]:CreateTexture(nil, "ARTWORK")
                t:SetHeight(3); t:SetTexture("Interface\\Buttons\\WHITE8X8")
                dayButtons[i].bars[j] = t 
            end
            dayButtons[i]:SetScript("OnEnter", function(self)
                if self.dayNum then
                    local theme = lv.GetTheme()
                    local bg = self.restingBg or theme.calendarDayBg
                    local lift = theme.calendarHoverLift or 0
                    self:SetBackdropColor(math.min(1, bg[1] + lift), math.min(1, bg[2] + lift), math.min(1, bg[3] + lift), bg[4])
                    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                    GameTooltip:AddLine(string.format(L["TOOLTIP_ACTIVITY_FOR"], lv.VIEW_MONTH, self.dayNum, lv.VIEW_YEAR), 1, 1, 1)
                    if self.moneyStats then
                        GameTooltip:AddLine(" ")
                        local netColor = self.moneyStats.net >= 0 and "|cff55ff55" or "|cffff6666"
                        local netSign = self.moneyStats.net >= 0 and "+" or "-"
                        GameTooltip:AddLine(string.format("%s: %s%s|r", UIText("LABEL_NET"), netColor, netSign .. FormatTooltipMoney(self.moneyStats.net)))
                        if self.moneyStats.income > 0 then
                            GameTooltip:AddLine(string.format("%s: |cff55ff55+%s|r", UIText("LABEL_GAINED"), FormatTooltipMoney(self.moneyStats.income)))
                        end
                        if self.moneyStats.expense > 0 then
                            GameTooltip:AddLine(string.format("%s: |cffff6666-%s|r", UIText("LABEL_SPENT"), FormatTooltipMoney(self.moneyStats.expense)))
                        end
                    end
                    if self.eventList then
                        GameTooltip:AddLine(" ")
                        for _, evt in ipairs(self.eventList) do GameTooltip:AddLine(evt.title, 0.4, 0.6, 1) end
                    end
                    GameTooltip:Show() 
                end 
            end)
            dayButtons[i]:SetScript("OnLeave", function(self)
                if self.restingBg then
                    self:SetBackdropColor(unpack(self.restingBg))
                end
                GameTooltip:Hide()
            end)
            -- Clicking a day shows its events under the calendar.
            dayButtons[i]:SetScript("OnClick", function(self)
                if self.dayNum then
                    lv.calSelectedDay = self.dayNum
                    lv.UpdateCalendar()
                end
            end)
            -- "+N" in the corner when more events overlap than fit as bars.
            dayButtons[i].moreText = dayButtons[i]:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            dayButtons[i].moreText:SetPoint("TOPRIGHT", -4, -4)
            dayButtons[i].moreText:Hide()
        end

        local btn, dayNum = dayButtons[i], i - startOffset
        local t = lv.GetTheme()
        btn:SetBackdropColor(unpack(t.calendarDayBg))
        btn.surfaceUpper:SetVertexColor(unpack(t.calendarDayHighlight))
        btn.surfaceUpperTransition:SetVertexColor(unpack(t.calendarDayHighlightTransition))
        btn.surfaceLower:SetVertexColor(unpack(t.calendarDayLowerShade))
        btn.todayTint:SetVertexColor(unpack(t.calendarTodayTint))
        btn.todayTintTransition:SetVertexColor(unpack(t.calendarTodayTintTransition))
        btn.todayTint:Hide()
        btn.todayTintTransition:Hide()
        btn:SetBackdropBorderColor(unpack(t.calendarDayBorder))
        btn.text:SetTextColor(unpack(t.textPrimary))
        btn.dayNum = nil
        btn.eventList = nil
        btn.moneyStats = nil
        btn.isToday = false
        btn.profitDirection = nil
        for _, bar in ipairs(btn.bars) do bar:Hide() end

        if dayNum > 0 and dayNum <= DAYS_IN_MONTH[lv.VIEW_MONTH] then
            btn:Show()
            btn.text:SetText(dayNum)
            btn.dayNum = dayNum
            if dayNum == today.day and lv.VIEW_MONTH == today.month and lv.VIEW_YEAR == today.year then
                btn.isToday = true
                btn:SetBackdropBorderColor(unpack(t.calendarTodayBorder))
                btn.text:SetTextColor(unpack(t.textGold))
            end

            local moneyStats = moneyStatsByDay[dayNum]
            if CalendarProfitHighlightsEnabled() and moneyStats and moneyStats.net ~= 0 then
                btn.moneyStats = moneyStats
                if moneyStats.net > 0 then
                    btn.profitDirection = "gain"
                    btn.text:SetTextColor(unpack(t.textPrimary))
                    if not (dayNum == today.day and lv.VIEW_MONTH == today.month and lv.VIEW_YEAR == today.year) then
                        btn:SetBackdropBorderColor(0.18, 0.72, 0.28, 1)
                    end
                    if dayNum == bestMoneyDay then
                        btn:SetBackdropColor(unpack(t.calendarProfitPositiveBest))
                    else
                        btn:SetBackdropColor(unpack(t.calendarProfitPositive))
                    end
                    btn.surfaceUpper:SetVertexColor(unpack(t.calendarProfitPositiveHighlight))
                    btn.surfaceUpperTransition:SetVertexColor(unpack(t.calendarProfitPositiveHighlightTransition))
                else
                    btn.profitDirection = "loss"
                    btn.text:SetTextColor(unpack(t.textPrimary))
                    if not (dayNum == today.day and lv.VIEW_MONTH == today.month and lv.VIEW_YEAR == today.year) then
                        btn:SetBackdropBorderColor(0.78, 0.28, 0.28, 1)
                    end
                    if dayNum == worstMoneyDay then
                        btn:SetBackdropColor(unpack(t.calendarProfitNegativeWorst))
                    else
                        btn:SetBackdropColor(unpack(t.calendarProfitNegative))
                    end
                    btn.surfaceUpper:SetVertexColor(unpack(t.calendarProfitNegativeHighlight))
                    btn.surfaceUpperTransition:SetVertexColor(unpack(t.calendarProfitNegativeHighlightTransition))
                end
            end
            
            -- CHECK 1: Character Login Activity
            local checkDate = string.format("%d-%d-%d", lv.VIEW_YEAR, lv.VIEW_MONTH, dayNum)
            if LiteVaultDB then
                for name, data in pairs(LiteVaultDB) do
                    if type(data) == "table" and data.lastActive == checkDate
                        and (not data.region or data.region == lv.REGION) then
                        btn.eventList = btn.eventList or {}
                        local cc = C_ClassColor.GetClassColor(data.class or "WARRIOR")
                        table.insert(btn.eventList, { title = string.format(L["TEXT_CALENDAR_LOGGED_IN_FMT"], "|c" .. cc:GenerateHexColor() .. CharacterDisplayName(name) .. "|r") })
                    end
                end
            end

            -- CHECK 2: System Events
            local filters = (LiteVaultDB and LiteVaultDB.filters) or {}
            local numEvents = C_Calendar.GetNumDayEvents(0, dayNum)
            local activeBars = {}
            local eventConfig = lv.EVENT_CONFIG or {}
            
            if numEvents > 0 then
                local foundTypes = {}
                for e = 1, numEvents do
                    local event = C_Calendar.GetDayEvent(0, dayNum, e)
                    if not event then break end

                    local title = SafeString(event.title)

                    -- Only process if we got a valid title string
                    if title then
                        -- Forever types events itself: every holiday is shown.
                        local eventConfig = lv.GetCalendarEventConfig and lv.GetCalendarEventConfig(event, title) or eventConfig
                        -- Pre-check: does title contain any timewalking/pvp/dungeon keyword?
                        local titleHasTimewalking = false
                        local titleHasPvP = false
                        local titleHasDungeon = false
                        for checkKw, checkCfg in pairs(eventConfig) do
                            if string.find(title, checkKw) then
                                if checkCfg.key == "timewalking" then titleHasTimewalking = true end
                                if checkCfg.key == "pvp" then titleHasPvP = true end
                                if checkCfg.key == "dungeon" then titleHasDungeon = true end
                            end
                        end

                        for kw, cfg in pairs(eventConfig) do
                            if string.find(title, kw) then
                                -- Use cfg.key to determine event type (works across all locales)
                                local show = (cfg.key == "timewalking" and filters.timewalking) or
                                             (cfg.key == "darkmoon" and filters.darkmoon) or
                                             (cfg.key == "dungeon" and filters.dungeon and not titleHasTimewalking) or
                                             (cfg.key == "pvp" and filters.pvp) or
                                             (cfg.key == "bonus" and filters.bonus and not titleHasPvP and not titleHasDungeon)

                                if show then
                                    if not foundTypes[cfg.order] then table.insert(activeBars, cfg); foundTypes[cfg.order] = true end
                                    btn.eventList = btn.eventList or {}

                                    local rangeStr = ""
                                    local timeOk = pcall(function()
                                        if event.startTime and event.endTime then
                                            local sM, sD = event.startTime.month, event.startTime.monthDay
                                            local eM, eD = event.endTime.month, event.endTime.monthDay
                                            if sM == eM and sD == eD then
                                                rangeStr = string.format(" |cffaaaaaa(%d/%d)|r", sM, sD)
                                            else
                                                rangeStr = string.format(" |cffaaaaaa(%d/%d - %d/%d)|r", sM, sD, eM, eD)
                                            end
                                        end
                                    end)

                                    table.insert(btn.eventList, { title = title .. rangeStr })

                                    -- One record per occurrence: Blizzard repeats some
                                    -- events weekly under the same name, so the start
                                    -- date is part of the key.
                                    local occurrence = title
                                    pcall(function()
                                        if event.startTime then
                                            occurrence = string.format("%s@%d-%d-%d", title, event.startTime.year or 0,
                                                event.startTime.month or 0, event.startTime.monthDay or 0)
                                        end
                                    end)
                                    local record = monthEvents[occurrence]
                                    if not record then
                                        record = { title = title, key = cfg.key, order = cfg.order, days = {},
                                            startTime = event.startTime, endTime = event.endTime }
                                        monthEvents[occurrence] = record
                                    end
                                    record.days[dayNum] = true
                                    break -- FIX: Stop looking for other keywords once a match is found to prevent duplicates
                                end
                            end
                        end
                    end
                end
                table.sort(activeBars, function(a,b) return a.order < b.order end)
                for k, cfg in ipairs(activeBars) do 
                    if k <= 5 then 
                        local b = btn.bars[k]
                        b:SetVertexColor(cfg.r, cfg.g, cfg.b)
                        b:ClearAllPoints()
                        b:SetHeight(3)
                        b:SetPoint("BOTTOMLEFT", 3, 3 + ((k-1)*4))
                        b:SetPoint("BOTTOMRIGHT", -3, 3 + ((k-1)*4))
                        b:Show() 
                    end 
                end
            end
            if btn.isToday then
                btn.text:SetTextColor(unpack(t.textGold))
                btn.todayTint:Show()
                btn.todayTintTransition:Show()
            end
            StyleCalendarDay(btn)
            btn.restingBg = { btn:GetBackdropColor() }
            -- Modern days are shorter (the mockup's 36px) on a tighter grid.
            local gridTop = lv.CALENDAR_MODERN_GRID_TOP or -80
            local rowStep = lv.CALENDAR_MODERN_ROW_STEP or 46
            btn:SetSize(44, lv.CALENDAR_MODERN_DAY_HEIGHT or 44)
            btn:SetPoint("TOPLEFT", 14 + ((i-1)%7)*48, gridTop - math.floor((i-1)/7)*rowStep)
        else
            btn:Hide()
        end
    end

    if lv.LayoutCalendarBody then
        lv.calMonth = {
            events = monthEvents,
            startOffset = startOffset,
            daysInMonth = DAYS_IN_MONTH[lv.VIEW_MONTH],
            year = lv.VIEW_YEAR,
            month = lv.VIEW_MONTH,
            today = (lv.VIEW_MONTH == today.month and lv.VIEW_YEAR == today.year) and today.day or nil,
            money = moneyStatsByDay,
        }
        lv.LayoutCalendarBody(math.ceil((startOffset + DAYS_IN_MONTH[lv.VIEW_MONTH]) / 7))
    end
end

-- 3. WORLD EVENTS FRAME UPDATE
-- Translation mapping for world events (English key -> localized display)
local WORLD_EVENT_TRANSLATIONS = {
    ["Love is in the Air"] = "WORLD_EVENT_LOVE",
    ["Lunar Festival"] = "WORLD_EVENT_LUNAR",
    ["Noblegarden"] = "WORLD_EVENT_NOBLEGARDEN",
    ["Children's Week"] = "WORLD_EVENT_CHILDREN",
    ["Midsummer Fire Festival"] = "WORLD_EVENT_MIDSUMMER",
    ["Brewfest"] = "WORLD_EVENT_BREWFEST",
    ["Hallow's End"] = "WORLD_EVENT_HALLOWS",
    ["Feast of Winter Veil"] = "WORLD_EVENT_WINTERVEIL",
    ["Day of the Dead"] = "WORLD_EVENT_DEAD",
    ["Pirates' Day"] = "WORLD_EVENT_PIRATES",
    ["Trial of Style"] = "WORLD_EVENT_STYLE",
    ["Outland Cup"] = "WORLD_EVENT_OUTLAND",
    ["Northrend Cup"] = "WORLD_EVENT_NORTHREND",
    ["Kalimdor Cup"] = "WORLD_EVENT_KALIMDOR",
    ["Eastern Kingdoms Cup"] = "WORLD_EVENT_EASTERN",
    ["Winds of Mysterious Fortune"] = "WORLD_EVENT_WINDS",
}

local function BuildWorldEventAliases()
    local aliases = {}
    for englishName, localeKey in pairs(WORLD_EVENT_TRANSLATIONS) do
        aliases[englishName] = localeKey
        for _, localeData in pairs(lv.LocaleData or {}) do
            local localizedName = localeData and localeData[localeKey]
            if type(localizedName) == "string" and localizedName ~= "" then
                aliases[localizedName] = localeKey
            end
        end
    end
    return aliases
end

local function GetLocalizedEventName(title, localeKey)
    local key = localeKey or BuildWorldEventAliases()[title]
    if key then
        return L[key]
    end
    return title
end

local function CalendarDateTimestamp(calendarTime, fallbackYear)
    if not calendarTime then return nil end
    local year = tonumber(calendarTime.year) or fallbackYear
    local month = tonumber(calendarTime.month)
    local day = tonumber(calendarTime.monthDay)
    if not year or not month or not day then return nil end
    return time({ year = year, month = month, day = day, hour = 12, min = 0, sec = 0 })
end

function lv.UpdateWorldEventsFrame()
    if not lv.WorldEventsFrame then return end

    local today = date("*t")
    local viewMonth = lv.VIEW_MONTH or today.month
    local viewYear = lv.VIEW_YEAR or today.year
    local events = {}
    local foundEvents = {} -- Track unique events by title
    local worldEventAliases = BuildWorldEventAliases()

    -- Get days in viewed month
    local daysInMonth = DAYS_IN_MONTH[viewMonth]
    if viewMonth == 2 and (viewYear % 4 == 0 and (viewYear % 100 ~= 0 or viewYear % 400 == 0)) then
        daysInMonth = 29
    end

    -- Scan the currently viewed month for events
    for day = 1, daysInMonth do
        local numEvents = C_Calendar.GetNumDayEvents(0, day)
        for e = 1, numEvents do
            local event = C_Calendar.GetDayEvent(0, day, e)
            if event and event.calendarType == "HOLIDAY" then
                local title = SafeString(event.title)
                if title and not foundEvents[title] then
                    -- Forever lists every holiday, not only the ones Retail knows by name.
                    local aliases = lv.IsForever and { [title] = worldEventAliases[title] or false } or worldEventAliases
                    for eventName, localeKey in pairs(aliases) do
                        if string.find(title, eventName, 1, true) then
                            foundEvents[title] = true

                            local dateStr = ""
                            local isActive = false
                            if event.startTime and event.endTime then
                                dateStr = string.format("%d/%d - %d/%d",
                                    event.startTime.month, event.startTime.monthDay,
                                    event.endTime.month, event.endTime.monthDay)

                                local startYear = tonumber(event.startTime.year) or viewYear
                                local endYear = tonumber(event.endTime.year) or startYear
                                if not event.endTime.year then
                                    local startOrdinal = event.startTime.month * 100 + event.startTime.monthDay
                                    local endOrdinal = event.endTime.month * 100 + event.endTime.monthDay
                                    if endOrdinal < startOrdinal then endYear = startYear + 1 end
                                end
                                local startDate = CalendarDateTimestamp(event.startTime, startYear)
                                local endDate = CalendarDateTimestamp(event.endTime, endYear)
                                local todayDate = time({ year = today.year, month = today.month, day = today.day, hour = 12, min = 0, sec = 0 })
                                isActive = startDate and endDate and todayDate >= startDate and todayDate <= endDate or false
                            end

                            table.insert(events, {
                                title = GetLocalizedEventName(title, localeKey),
                                dates = dateStr,
                                isActive = isActive,
                                startMonth = event.startTime and event.startTime.month or 12,
                                startDay = event.startTime and event.startTime.monthDay or 31
                            })
                            break
                        end
                    end
                end
            end
        end
    end

    -- Sort by start date
    table.sort(events, function(a, b)
        if a.startMonth == b.startMonth then
            return a.startDay < b.startDay
        end
        return a.startMonth < b.startMonth
    end)

    -- Build display text
    local displayText = ""
    if #events > 0 then
        for _, evt in ipairs(events) do
            if evt.isActive then
                displayText = displayText .. "|cffffff00" .. evt.title .. "|r\n"
            else
                displayText = displayText .. "|cff888888" .. evt.title .. "|r\n"
            end
            if evt.dates ~= "" then
                displayText = displayText .. "|cffaaaaaa" .. evt.dates .. "|r\n\n"
            end
        end
    else
        displayText = "|cff888888" .. L["MSG_NO_WORLD_EVENTS"] .. "|r"
    end

    lv.WorldEventsFrame.content:SetText(displayText)
end
