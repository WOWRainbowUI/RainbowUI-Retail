-----------------------------------------------------------------------
-- Description: The analysis window, a third window next to the main and
-- the currency window. It shows reports built from the history ledger
-- (Core/History.lua) and shares the window position with the other two
-- (profile.AcFramePoint).
--
-- The header (totals of the period, character dropdown, balance) is shared
-- by the pages, which are chosen with the tabs below it:
-- - Overview: income and expense as bars and the closing balance as a
--   curve, per day, week, month or year depending on the length of the period
-- - Categories: income and expense of each category, ranked
-- - Zones: income and expense of each zone, ranked, with the main
--   categories and sub-zones of each zone in the tooltip
-- - Hours: income, expense and online time by hour of the day
-- The period buttons right of the tabs choose the days every page covers:
-- the last 7, 30, 90 or 365 days, or everything since tracking began. The
-- arrows above them move that period back and forth in time. Clicking a
-- week, month or year of the Overview opens it day by day (a year: week by
-- week); the arrows then move by that unit and "Back" returns.
-- Transfers (the Warband bank) are never counted as income or expense.
-- Money found at login has no place and no hour, so it is only part of
-- the header, the Overview and the Categories page.
-----------------------------------------------------------------------

local _G = getfenv(0)
---@class ACNamespace
local private = select(2, ...)

local pairs, ipairs, next, tostring = _G.pairs, _G.ipairs, _G.next, _G.tostring
local format = string.format
local floor, max, min, log10 = math.floor, math.max, math.min, math.log10
local tsort = table.sort
local CreateFrame, UIParent, GameTooltip = _G.CreateFrame, _G.UIParent, _G.GameTooltip
local CreateFont, BreakUpLargeNumbers = _G.CreateFont, _G.BreakUpLargeNumbers
-- C_CurrencyInfo.GetCoinTextureString replaces the deprecated global; keep the global
-- as a fallback for clients without it.
local C_CurrencyInfo = _G.C_CurrencyInfo
local GetCoinTextureString = (C_CurrencyInfo and C_CurrencyInfo.GetCoinTextureString) or _G.GetCoinTextureString
local L = LibStub("AceLocale-3.0"):GetLocale(private.addon_name)
local LibDD = LibStub:GetLibrary("LibUIDropDownMenu-4.0") --[[@as ACLibUIDropDownMenu]]
local History = private.History
local Realm = private.Realm
local classic = private.Client.isAnyClassic

local FRAME_NAME = "AccountantClassicAnalysisFrame"
local ICON = "Interface\\Icons\\INV_Misc_Note_01"
local ALL = "All"
-- Days of the period buttons; ALL_TIME covers every recorded day.
local ALL_TIME = 0
local PERIODS = { 7, 30, 90, 365, ALL_TIME }
-- The Overview groups days into weeks, months, then years so that it never
-- shows more bars than these.
local MAX_DAILY_SLOTS, MAX_WEEKLY_SLOTS, MAX_MONTHLY_SLOTS = 92, 60, 96

-- Layout, relative to the top left of the window.
local CONTENT_LEFT, CONTENT_RIGHT = 24, 744
local TABS_TOP = -90
-- PLOT_LEFT leaves room for axis labels of large amounts, e.g. "2,000,000g".
local PLOT_LEFT, PLOT_WIDTH = 88, 646
local FLOW_TOP, FLOW_HEIGHT = -140, 114
local BALANCE_TOP, BALANCE_HEIGHT = -288, 146
local GRID_STEPS = 4
local RANK_TOP, RANK_ROW_HEIGHT, RANK_ROWS = -142, 24, 12
local RANK_COLUMN_WIDTH = 348

local COLOR_INCOME = { 0.25, 0.80, 0.30 }
local COLOR_EXPENSE = { 0.90, 0.28, 0.22 }
local COLOR_BALANCE = { 1.00, 0.82, 0.00 }
local COLOR_ONLINE = { 0.30, 0.60, 0.95 }
local COLOR_AFK = { 0.50, 0.50, 0.50 }

local PAGE_OVERVIEW, PAGE_CATEGORIES, PAGE_ZONES, PAGE_HOURS = 1, 2, 3, 4

---@type string charKey, or ALL
local selectedScope = ALL
local selectedPage = PAGE_OVERVIEW
---@type integer Days of the period, or ALL_TIME
local selectedDays = 30

---@return ACAddon?
local function getAddon()
	return _G.Accountant_Classic
end

---Gold with thousand separators when the "breakupnumbers" option is on,
---as in the main window.
---@param gold number Whole gold
---@return string
local function groupDigits(gold)
	local addon = getAddon()
	local profile = addon and addon.db and addon.db.profile
	if BreakUpLargeNumbers and (not profile or profile.breakupnumbers) then
		return BreakUpLargeNumbers(gold)
	end
	return format("%d", gold)
end

---Gold / silver / copper with coin icons, formatted like the main window.
---@param copper integer?
---@return string
local function money(copper)
	if not copper then return "-" end
	local negative = copper < 0
	local abs = negative and -copper or copper
	local addon = getAddon()
	local text = abs > 0 and addon and addon.GetFormattedValue and addon:GetFormattedValue(abs)
	if not text or text == "" then
		text = GetCoinTextureString and GetCoinTextureString(abs) or History.FormatCopper(abs)
	end
	if negative then return "|cffff2020-"..text.."|r" end
	return text
end

---@param value number
---@param unit string
---@return string
local function trim(value, unit)
	if value == floor(value) then return format("%d%s", value, unit) end
	return format("%.1f%s", value, unit)
end

---Short axis label, e.g. "2.5g", "40s", "7c".
---@param copper number
---@return string
local function shortMoney(copper)
	if copper <= 0 then return "0" end
	if copper >= 10000 then
		local gold = copper / 10000
		-- Large amounts are whole steps, so only they need separators.
		if gold >= 1000 and gold == floor(gold) then return groupDigits(gold).."g" end
		return trim(gold, "g")
	end
	if copper >= 100 then return trim(copper / 100, "s") end
	return format("%dc", floor(copper + 0.5))
end

---Top of a chart axis: GRID_STEPS round steps covering value.
---@param value number
---@return number
local function axisMax(value)
	if value <= 0 then return GRID_STEPS * 10000 end
	local raw = value / GRID_STEPS
	if raw <= 1 then return GRID_STEPS end
	local magnitude = 10 ^ floor(log10(raw))
	local norm = raw / magnitude
	local step = (norm <= 1 and 1) or (norm <= 2 and 2) or (norm <= 2.5 and 2.5) or (norm <= 5 and 5) or 10
	return step * magnitude * GRID_STEPS
end

---Short axis label of a duration, e.g. "2.5h", "40m".
---@param minutes number
---@return string
local function shortMinutes(minutes)
	if minutes <= 0 then return "0" end
	if minutes >= 60 then return trim(minutes / 60, "h") end
	return format("%dm", floor(minutes + 0.5))
end

---Top of a minutes axis: round minutes up to an hour, round hours above that.
---@param minutes number
---@return number
local function minutesAxisMax(minutes)
	if minutes <= 0 then return GRID_STEPS * 15 end
	if minutes <= 60 then return axisMax(minutes) end
	return axisMax(minutes / 60) * 60
end

---@param minutes integer
---@return string
local function duration(minutes)
	if minutes >= 60 then return format(L["%d hr %d min"], floor(minutes / 60), minutes % 60) end
	return format(L["%d min"], minutes)
end

---@param day integer YYYYMMDD
---@return string
local function shortDate(day)
	return format("%d/%d", floor(day / 100) % 100, day % 100)
end

---@param day integer YYYYMMDD
---@return string
local function longDate(day)
	return format("%d/%02d/%02d", floor(day / 10000), floor(day / 100) % 100, day % 100)
end

---Period shown by every page. from, to and latest are set by resolvePeriod().
---@type ACAnalysisPeriod
local period = { from = 0, to = 0, latest = true, trail = {} }

---@return string range Dates of the shown period
local function rangeText()
	if period.from == period.to then return longDate(period.from) end
	return format("%s - %s", longDate(period.from), longDate(period.to))
end

---Title for the selected period.
---@param daysKey string? Locale key with %d for the days; nil when unused
---@param allKey string Locale key for all time
---@param rangeKey string? Locale key with %s for the dates of an earlier or opened period
---@return string
local function periodTitle(daysKey, allKey, rangeKey)
	if not period.latest and rangeKey then return format(L[rangeKey], rangeText()) end
	if selectedDays ~= ALL_TIME and daysKey then return format(L[daysKey], selectedDays) end
	return L[allKey]
end

---Display name of a history category, as in the main window.
---@param category string
---@return string
local function categoryName(category)
	if category == "WARBAND" then return L["Warband bank"] end
	local data = private.constants.onlineData[category]
	return data and data.Title or category
end

-----------------------------------------------------------------------
-- Window
-----------------------------------------------------------------------
local frame = CreateFrame("Frame", FRAME_NAME, UIParent) --[[@as ACAnalysisFrame]]
frame:SetSize(768, 512)
frame:SetPoint("TOPLEFT", UIParent, "TOPLEFT", 0, -104)
frame:SetToplevel(true)
frame:EnableMouse(true)
frame:SetMovable(true)
frame:SetClampedToScreen(true)
frame:RegisterForDrag("LeftButton")
frame:Hide()
table.insert(_G.UISpecialFrames, FRAME_NAME)

frame.Portrait = frame:CreateTexture(FRAME_NAME.."Portrait", "BACKGROUND")
frame.Portrait:SetSize(60, 60)
frame.Portrait:SetPoint("TOPLEFT", frame, "TOPLEFT", 7, -6)

local left = frame:CreateTexture(nil, "ARTWORK")
left:SetTexture("Interface\\AddOns\\Accountant_Classic\\Images\\AccountantClassicFrame-Left")
left:SetSize(512, 512)
left:SetPoint("TOPLEFT")
local right = frame:CreateTexture(nil, "ARTWORK")
right:SetTexture("Interface\\AddOns\\Accountant_Classic\\Images\\AccountantClassicFrame-Right")
right:SetSize(256, 512)
right:SetPoint("TOPLEFT", frame, "TOPLEFT", 512, 0)

---Font string anchored to the top left of its parent.
---@param parent Frame
---@param name string?
---@param font string
---@param point FramePoint
---@param x number
---@param y number
---@param justify JustifyHorizontal?
---@return FontString
local function text(parent, name, font, point, x, y, justify)
	local object = parent:CreateFontString(name and (FRAME_NAME..name), "OVERLAY", font)
	object:SetPoint(point, parent, "TOPLEFT", x, y)
	if justify then object:SetJustifyH(justify) end
	return object
end

frame.TitleText = text(frame, "TitleText", "GameFontHighlight", "TOP", 384, -21)
frame.TitleText:SetSize(748, 14)
frame.TitleText:SetText(format("%s - %s", L["Accountant Classic"], L["Analysis"]))

-- Totals of the period, laid out like the main window.
text(frame, nil, "GameFontHighlightSmall", "TOPLEFT", 75, -40):SetText(L["Total Incomings"])
text(frame, nil, "GameFontHighlightSmall", "TOPLEFT", 75, -56):SetText(L["Total Outgoings"])
text(frame, nil, "GameFontHighlightSmall", "TOPLEFT", 75, -72):SetText(L["Net Profit / Loss"])
frame.IncomeValue = text(frame, "IncomeValue", "NumberFontNormal", "TOPRIGHT", 330, -40)
frame.ExpenseValue = text(frame, "ExpenseValue", "NumberFontNormal", "TOPRIGHT", 330, -56)
frame.NetValue = text(frame, "NetValue", "NumberFontNormal", "TOPRIGHT", 330, -72)
-- Balance and the balance it is compared with, on two lines between the
-- totals and the character dropdown, so that large amounts have room.
frame.BalanceValue = text(frame, "BalanceValue", "GameFontHighlightSmall", "TOPLEFT", 350, -56, "LEFT")
frame.OpeningValue = text(frame, "OpeningValue", "GameFontHighlightSmall", "TOPLEFT", 350, -72, "LEFT")

frame.EmptyText = text(frame, "EmptyText", "GameFontDisable", "CENTER", 384, -280)
frame.EmptyText:SetText(L["No history recorded yet."])
frame.EmptyText:Hide()

local close = CreateFrame("Button", FRAME_NAME.."CloseButton", frame, "UIPanelCloseButton")
if (classic) then
	close:SetPoint("TOPRIGHT", frame, "TOPRIGHT", 4, -11)
	close:SetSize(34, 34)
else
	close:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -4, -18)
	close:SetSize(20, 20)
end

---@param name string
---@param caption string
---@param point FramePoint
---@param relative Region
---@param relativePoint FramePoint
---@param x number
---@param click fun(self: Button)
---@return Button
local function actionButton(name, caption, point, relative, relativePoint, x, click)
	local button = CreateFrame("Button", name, frame, "UIPanelButtonTemplate") --[[@as Button]]
	button:SetSize(92, 22)
	button:SetText(caption)
	button:SetPoint(point, relative, relativePoint, x, point == "BOTTOMRIGHT" and 17 or 0)
	button:SetScript("OnClick", click)
	return button
end

local exitBtn = actionButton(FRAME_NAME.."ExitButton", _G.ACCLOC_EXIT or L["Exit"], "BOTTOMRIGHT", frame, "BOTTOMRIGHT", -10, function()
	frame:Hide()
end)
actionButton(FRAME_NAME.."GoldButton", _G.ACCLOC_GOLD or L["Gold"], "TOPRIGHT", exitBtn, "TOPLEFT", 2, function()
	local addon = getAddon()
	if addon then addon:ShowMainWindow(frame) end
end)

-----------------------------------------------------------------------
-- Pages and tabs
-----------------------------------------------------------------------
local refresh

-----------------------------------------------------------------------
-- Period
-----------------------------------------------------------------------
---@return integer weekstart 1 = Sunday ... 7 = Saturday, from the classic option
local function weekStart()
	local addon = getAddon()
	local profile = addon and addon.db and addon.db.profile
	return profile and tonumber(profile.weekstart) or 1
end

---First day of the week, month or year that contains day.
---@param unit "week"|"month"|"year"
---@param day integer YYYYMMDD
---@return integer day YYYYMMDD
local function unitFirstDay(unit, day)
	if unit == "year" then return floor(day / 10000) * 10000 + 101 end
	if unit == "month" then return floor(day / 100) * 100 + 1 end
	local weekday = tonumber(_G.date("%w", History.DayToTime(day))) + 1
	return History.AddDays(day, -((weekday - weekStart()) % 7))
end

---Last day of the week, month or year that starts at first.
---@param unit "week"|"month"|"year"
---@param first integer YYYYMMDD
---@return integer day YYYYMMDD
local function unitLastDay(unit, first)
	if unit == "week" then return History.AddDays(first, 6) end
	-- 31 or 366 days later is always inside the next month or year.
	local later = History.AddDays(first, unit == "month" and 31 or 366)
	return History.AddDays(unitFirstDay(unit, later), -1)
end

---Works out the days to show and stores them in period. A period that ends
---before the first recorded day of the scope moves forward to that day.
---@param scope ACHistoryScope?
---@return integer first First recorded day of the scope
---@return integer today
local function resolvePeriod(scope)
	local today = History.DayKey()
	local first = min(History:GetFirstDay(scope) or today, today)
	if period.unit then
		if unitLastDay(period.unit, period.unitStart) < first then
			period.unitStart = unitFirstDay(period.unit, first)
		end
		period.to = min(unitLastDay(period.unit, period.unitStart), today)
		period.from = min(period.unitStart, period.to)
		period.latest = false
	elseif selectedDays == ALL_TIME then
		period.from, period.to, period.latest = first, today, true
	else
		local to = period.endDay or today
		if to < first then to = History.AddDays(first, selectedDays - 1) end
		-- No endDay: the period keeps following today, also past midnight.
		period.latest = to >= today
		period.endDay = not period.latest and to or nil
		period.to = min(to, today)
		period.from = History.AddDays(period.to, 1 - selectedDays)
	end
	return first, today
end

---Moves the period by its own length, or by one unit when one is opened.
---@param direction integer -1 for earlier, 1 for later
local function shiftPeriod(direction)
	if period.unit then
		if direction < 0 then
			period.unitStart = unitFirstDay(period.unit, History.AddDays(period.unitStart, -1))
		else
			period.unitStart = History.AddDays(unitLastDay(period.unit, period.unitStart), 1)
		end
	elseif selectedDays ~= ALL_TIME then
		period.endDay = History.AddDays(period.to, direction * selectedDays)
	end
end

---Leaves an opened week, month or year without going back step by step.
local function closeUnit()
	period.unit, period.unitStart = nil, nil
	period.trail = {}
end

---@param name string
---@return Frame
local function createPage(name)
	local page = CreateFrame("Frame", FRAME_NAME..name, frame)
	page:SetAllPoints(frame)
	page:Hide()
	return page
end

---@type Frame[]
local pages = {
	[PAGE_OVERVIEW] = createPage("OverviewPage"),
	[PAGE_CATEGORIES] = createPage("CategoriesPage"),
	[PAGE_ZONES] = createPage("ZonesPage"),
	[PAGE_HOURS] = createPage("HoursPage"),
}
frame.Pages = pages

---@type ACAnalysisTab[]
local tabs = {}
frame.Tabs = tabs
local setTabSelected

local function updateTabs()
	for index, tab in ipairs(tabs) do
		local selected = index == selectedPage
		setTabSelected(tab, selected)
		pages[index]:SetShown(selected)
	end
end

---@param index integer
local function selectPage(index)
	selectedPage = index
	updateTabs()
	if _G.PlaySound then _G.PlaySound(841) end -- same click sound as the main window tabs
	refresh()
end

---Flat button in the tab row, used for the page tabs and the period buttons.
---@param name string
---@param x number Left edge
---@param width number
---@param caption string
---@return ACAnalysisTab
local function createTabButton(name, x, width, caption)
	local tab = CreateFrame("Button", FRAME_NAME..name, frame) --[[@as ACAnalysisTab]]
	tab:SetSize(width, 20)
	tab:SetPoint("TOPLEFT", frame, "TOPLEFT", x, TABS_TOP)
	local bg = tab:CreateTexture(nil, "BACKGROUND")
	bg:SetAllPoints()
	bg:SetColorTexture(0, 0, 0, 0.45)
	tab.selected = tab:CreateTexture(nil, "BORDER")
	tab.selected:SetAllPoints()
	tab.selected:SetColorTexture(1, 0.82, 0, 0.18)
	tab.underline = tab:CreateTexture(nil, "ARTWORK")
	tab.underline:SetHeight(2)
	tab.underline:SetPoint("BOTTOMLEFT")
	tab.underline:SetPoint("BOTTOMRIGHT")
	tab.underline:SetColorTexture(1, 0.82, 0, 0.9)
	local highlight = tab:CreateTexture(nil, "HIGHLIGHT")
	highlight:SetAllPoints()
	highlight:SetColorTexture(1, 1, 1, 0.08)
	tab:SetNormalFontObject("GameFontNormalSmall")
	tab:SetText(caption)
	return tab
end

---@param tab ACAnalysisTab
---@param selected boolean
function setTabSelected(tab, selected)
	tab.selected:SetShown(selected)
	tab.underline:SetShown(selected)
	tab:SetNormalFontObject(selected and "GameFontHighlightSmall" or "GameFontNormalSmall")
end

for index, caption in ipairs({ L["Overview"], L["Categories"], L["By zone"], L["By hour"] }) do
	local tab = createTabButton("Tab"..index, CONTENT_LEFT + (index - 1) * 96, 92, caption)
	tab.index = index
	tab:SetScript("OnClick", function(self) selectPage(self.index) end)
	tabs[index] = tab
end

-- Period buttons, right-aligned in the tab row. Each is as wide as its
-- caption needs, at least PERIOD_BUTTON_WIDTH, so long translations such as
-- "Depuis le début" do not run into the next button.
local PERIOD_BUTTON_WIDTH, PERIOD_BUTTON_GAP, PERIOD_BUTTON_PADDING = 52, 4, 14
---@type ACAnalysisPeriodButton[]
local periodButtons = {}
frame.PeriodButtons = periodButtons

local function updatePeriodButtons()
	for _, button in ipairs(periodButtons) do
		setTabSelected(button, not period.unit and button.days == selectedDays)
	end
end

---Width of a period button for caption.
---@param button Button
---@return number
local function periodButtonWidth(button)
	local fontString = button:GetFontString()
	local width = fontString and fontString:GetStringWidth() or 0
	return max(PERIOD_BUTTON_WIDTH, floor(width + PERIOD_BUTTON_PADDING + 0.5))
end

for index, days in ipairs(PERIODS) do
	local caption = days == ALL_TIME and L["All time"] or format(L["%d days"], days)
	local button = createTabButton("Period"..index, 0, PERIOD_BUTTON_WIDTH, caption) --[[@as ACAnalysisPeriodButton]]
	button.index = index
	button.days = days
	button:SetScript("OnClick", function(self)
		if selectedDays == self.days and not period.unit then return end
		-- The new period ends on the same day as the one shown now.
		if period.unit then period.endDay = period.to end
		if self.days == ALL_TIME then period.endDay = nil end
		closeUnit()
		selectedDays = self.days
		updatePeriodButtons()
		if _G.PlaySound then _G.PlaySound(841) end
		refresh()
	end)
	periodButtons[index] = button
end
-- Place the buttons right to left now that their widths are known. The
-- selected caption uses GameFontHighlightSmall, the same size as
-- GameFontNormalSmall, so the widths do not change on selection.
do
	local right = CONTENT_RIGHT
	for index = #periodButtons, 1, -1 do
		local button = periodButtons[index]
		local width = periodButtonWidth(button)
		button:SetWidth(width)
		button:ClearAllPoints()
		button:SetPoint("TOPLEFT", frame, "TOPLEFT", right - width, TABS_TOP)
		right = right - width - PERIOD_BUTTON_GAP
	end
	-- Long period captions: narrow the page tabs, which leave room around
	-- their captions, so that they stay clear of the period buttons.
	local room = right - 8 - CONTENT_LEFT
	local tabWidth = floor((room - (#tabs - 1) * 4) / #tabs)
	if tabWidth < 92 then
		for index, tab in ipairs(tabs) do
			tab:SetWidth(tabWidth)
			tab:ClearAllPoints()
			tab:SetPoint("TOPLEFT", frame, "TOPLEFT", CONTENT_LEFT + (index - 1) * (tabWidth + 4), TABS_TOP)
		end
	end
end
-- Period navigation between the character dropdown and the period buttons:
-- arrow, dates, arrow. The dates lead back to the latest period.
local NAV_TOP, NAV_DATE_WIDTH = -68, 144

---@param self Button
---@param caption string
local function showNavTooltip(self, caption)
	GameTooltip:SetOwner(self, "ANCHOR_TOP")
	GameTooltip:SetText(caption)
	GameTooltip:Show()
end

---Redraws after the period was changed with a click.
local function periodChanged()
	GameTooltip:Hide()
	updatePeriodButtons()
	if _G.PlaySound then _G.PlaySound(841) end
	refresh()
end

---@param name string
---@param art string Part of the texture names, "PrevPage" or "NextPage"
---@param x number Left edge
---@param direction integer
---@param caption string
---@return Button
local function createArrow(name, art, x, direction, caption)
	local button = CreateFrame("Button", FRAME_NAME..name, frame) --[[@as Button]]
	button:SetSize(20, 20)
	button:SetPoint("TOPLEFT", frame, "TOPLEFT", x, NAV_TOP)
	local texture = "Interface\\Buttons\\UI-SpellbookIcon-"..art
	button:SetNormalTexture(texture.."-Up")
	button:SetPushedTexture(texture.."-Down")
	button:SetDisabledTexture(texture.."-Disabled")
	button:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight", "ADD")
	button:SetScript("OnClick", function()
		shiftPeriod(direction)
		periodChanged()
	end)
	button:SetScript("OnEnter", function(self) showNavTooltip(self, caption) end)
	button:SetScript("OnLeave", function() GameTooltip:Hide() end)
	return button
end

frame.NextButton = createArrow("NextButton", "NextPage", CONTENT_RIGHT - 15, 1, L["Next period"])
frame.PrevButton = createArrow("PrevButton", "PrevPage", CONTENT_RIGHT - 45 - NAV_DATE_WIDTH, -1, L["Previous period"])

frame.DateButton = CreateFrame("Button", FRAME_NAME.."DateButton", frame) --[[@as Button]]
frame.DateButton:SetSize(NAV_DATE_WIDTH, 20)
frame.DateButton:SetPoint("TOPLEFT", frame, "TOPLEFT", CONTENT_RIGHT - 20 - NAV_DATE_WIDTH, NAV_TOP)
frame.DateButton:SetNormalFontObject("GameFontHighlightSmall")
frame.DateButton:SetHighlightFontObject("GameFontNormalSmall")
frame.DateButton:SetScript("OnClick", function()
	if period.latest then return end
	closeUnit()
	period.endDay = nil
	periodChanged()
end)
frame.DateButton:SetScript("OnEnter", function(self)
	if not period.latest then showNavTooltip(self, L["Click to return to the latest period."]) end
end)
frame.DateButton:SetScript("OnLeave", function() GameTooltip:Hide() end)

frame.BackButton = actionButton(FRAME_NAME.."BackButton", _G.BACK or "Back", "TOPRIGHT", _G[FRAME_NAME.."GoldButton"], "TOPLEFT", 2, function()
	local previous = table.remove(period.trail)
	if not previous then return end
	period.unit, period.unitStart = previous.unit, previous.unitStart
	periodChanged()
end)
frame.BackButton:Hide()

---Opens one week, month or year of the Overview.
---@param unit "week"|"month"|"year"
---@param first integer YYYYMMDD, first day of the unit
local function openUnit(unit, first)
	period.trail[#period.trail + 1] = { unit = period.unit, unitStart = period.unitStart }
	period.unit, period.unitStart = unit, first
	periodChanged()
end

---@param first integer First recorded day of the scope
---@param today integer
local function updateNavigation(first, today)
	local movable = period.unit ~= nil or selectedDays ~= ALL_TIME
	frame.PrevButton:SetEnabled(movable and period.from > first)
	frame.NextButton:SetEnabled(movable and period.to < today)
	frame.DateButton:SetText(rangeText())
	frame.BackButton:SetShown(#period.trail > 0)
end

---@param shown boolean
local function showNavigation(shown)
	frame.PrevButton:SetShown(shown)
	frame.NextButton:SetShown(shown)
	frame.DateButton:SetShown(shown)
	if not shown then frame.BackButton:Hide() end
end

-- Bottom edge of the tab row.
local tabLine = frame:CreateTexture(nil, "ARTWORK")
tabLine:SetHeight(1)
tabLine:SetPoint("TOPLEFT", frame, "TOPLEFT", CONTENT_LEFT, TABS_TOP - 20)
tabLine:SetPoint("TOPRIGHT", frame, "TOPLEFT", CONTENT_RIGHT, TABS_TOP - 20)
tabLine:SetColorTexture(1, 0.82, 0, 0.35)

---Colour square and caption, placed right to left.
---@param parent Frame
---@param color number[]
---@param caption string
---@param x number Right edge of the first entry
---@param y number
---@param anchor Region? Entry to the right of this one; nil for the first entry
---@return Texture swatch
local function legend(parent, color, caption, x, y, anchor)
	local label = parent:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	label:SetText(caption)
	if anchor then
		label:SetPoint("RIGHT", anchor, "LEFT", -10, 0)
	else
		label:SetPoint("TOPRIGHT", parent, "TOPLEFT", x, y)
	end
	local swatch = parent:CreateTexture(nil, "OVERLAY")
	swatch:SetSize(10, 10)
	swatch:SetColorTexture(color[1], color[2], color[3])
	swatch:SetPoint("RIGHT", label, "LEFT", -4, 0)
	return swatch
end

-----------------------------------------------------------------------
-- Overview page
-----------------------------------------------------------------------
local overview = pages[PAGE_OVERVIEW]
local flowTitle = text(overview, "FlowTitle", "GameFontNormal", "TOPLEFT", CONTENT_LEFT, FLOW_TOP + 20)
local balanceTitle = text(overview, "BalanceTitle", "GameFontNormal", "TOPLEFT", CONTENT_LEFT, BALANCE_TOP + 20)
legend(overview, COLOR_INCOME, L["Incomings"], 0, 0,
	legend(overview, COLOR_EXPENSE, L["Outgoings"], PLOT_LEFT + PLOT_WIDTH, FLOW_TOP + 18))

-- Axis labels, one point smaller than GameFontHighlightSmall so that large
-- amounts fit left of the plots.
local axisFont = CreateFont(FRAME_NAME.."AxisFont")
axisFont:CopyFontObject(_G.GameFontHighlightSmall)
do
	local file, size, flags = axisFont:GetFont()
	if file and size then axisFont:SetFont(file, size - 1, flags or "") end
end

---Plot area with horizontal grid lines and axis labels.
---@param parent Frame Page
---@param name string
---@param top number
---@param height number
---@return ACAnalysisPlot
local function createPlot(parent, name, top, height)
	local plot = CreateFrame("Frame", FRAME_NAME..name, parent) --[[@as ACAnalysisPlot]]
	plot:SetSize(PLOT_WIDTH, height)
	plot:SetPoint("TOPLEFT", parent, "TOPLEFT", PLOT_LEFT, top)
	local bg = plot:CreateTexture(nil, "BACKGROUND")
	bg:SetAllPoints()
	bg:SetColorTexture(0, 0, 0, 0.25)
	plot.grid, plot.labels = {}, {}
	for step = 0, GRID_STEPS do
		local line = plot:CreateTexture(nil, "BORDER")
		line:SetHeight(1)
		line:SetPoint("BOTTOMLEFT", plot, "BOTTOMLEFT", 0, height * step / GRID_STEPS)
		line:SetPoint("BOTTOMRIGHT", plot, "BOTTOMRIGHT", 0, height * step / GRID_STEPS)
		line:SetColorTexture(1, 1, 1, step == 0 and 0.35 or 0.10)
		plot.grid[step] = line
		local label = plot:CreateFontString(nil, "OVERLAY")
		label:SetFontObject(axisFont)
		label:SetPoint("RIGHT", plot, "BOTTOMLEFT", -4, height * step / GRID_STEPS)
		label:SetJustifyH("RIGHT")
		plot.labels[step] = label
	end
	return plot
end

---@param plot ACAnalysisPlot
---@param top number Axis maximum (copper, or minutes with shortMinutes)
---@param label (fun(value: number): string)? Defaults to shortMoney
local function setAxis(plot, top, label)
	label = label or shortMoney
	for step = 0, GRID_STEPS do
		plot.labels[step]:SetText(label(top * step / GRID_STEPS))
	end
end

---@param hit ACAnalysisHit
---@param topPlot ACAnalysisPlot
---@param bottomPlot ACAnalysisPlot
---@param x number Left edge, relative to the plots
---@param width number
local function placeHoverColumn(hit, topPlot, bottomPlot, x, width)
	hit:ClearAllPoints()
	hit:SetPoint("TOPLEFT", topPlot, "TOPLEFT", x, 0)
	hit:SetPoint("BOTTOMRIGHT", bottomPlot, "BOTTOMLEFT", x + width, 0)
end

---Hover column across two plots, with a highlight and a tooltip.
---@param parent Frame Page
---@param topPlot ACAnalysisPlot
---@param bottomPlot ACAnalysisPlot
---@param x number Left edge, relative to the plots
---@param width number
---@param index integer
---@param onEnter fun(self: ACAnalysisHit)
---@return ACAnalysisHit
local function createHoverColumn(parent, topPlot, bottomPlot, x, width, index, onEnter)
	local hit = CreateFrame("Frame", nil, parent) --[[@as ACAnalysisHit]]
	placeHoverColumn(hit, topPlot, bottomPlot, x, width)
	hit:SetFrameLevel(bottomPlot:GetFrameLevel() + 2)
	hit:EnableMouse(true)
	local highlight = hit:CreateTexture(nil, "BACKGROUND")
	highlight:SetAllPoints()
	highlight:SetColorTexture(1, 1, 1, 0.08)
	highlight:Hide()
	hit.index = index
	hit:SetScript("OnEnter", function(self)
		highlight:Show()
		onEnter(self)
	end)
	hit:SetScript("OnLeave", function()
		highlight:Hide()
		GameTooltip:Hide()
	end)
	return hit
end

---@param bar Texture
---@param value integer
---@param top number Axis maximum
---@param height number? Plot height, FLOW_HEIGHT by default
local function setBar(bar, value, top, height)
	if value > 0 then
		bar:SetHeight(max(1, value / top * (height or FLOW_HEIGHT)))
		bar:Show()
	else
		bar:Hide()
	end
end

local flowPlot = createPlot(overview, "FlowPlot", FLOW_TOP, FLOW_HEIGHT)
local balancePlot = createPlot(overview, "BalancePlot", BALANCE_TOP, BALANCE_HEIGHT)
local canDrawLines = balancePlot.CreateLine ~= nil

-- Smallest gap between two date labels, and the label intervals allowed per unit.
local LABEL_SPACING = 56
local LABEL_STEPS = {
	day = { 1, 2, 5, 7, 10, 15, 30 },
	week = { 1, 2, 4, 8, 13, 26 },
	month = { 1, 2, 3, 6, 12 },
	year = { 1, 2, 5, 10 },
}
local FLOW_TITLES = {
	day = { "Daily income and expense (last %d days)", "Daily income and expense (all time)", "Daily income and expense (%s)" },
	week = { "Weekly income and expense (last %d days)", "Weekly income and expense (all time)", "Weekly income and expense (%s)" },
	-- Only all time is long enough for months or years.
	month = { nil, "Monthly income and expense (all time)" },
	year = { nil, "Yearly income and expense (all time)" },
}

---@type ACAnalysisDay[]
local slots = {}
local slotCount = 0

---@param self ACAnalysisHit
local function showDayTooltip(self)
	local data = slots[self.index].data
	if not data then return end
	local single = data.lastDay == data.day
	GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
	if single then
		GameTooltip:SetText(longDate(data.day))
	else
		GameTooltip:SetText(format("%s - %s", longDate(data.day), longDate(data.lastDay)))
	end
	if data.noData then
		GameTooltip:AddLine(L["Not tracked yet"], 0.6, 0.6, 0.6)
	else
		GameTooltip:AddDoubleLine(L["Incomings"], money(data.income), 1, 1, 1, 1, 1, 1)
		GameTooltip:AddDoubleLine(L["Outgoings"], money(data.expense), 1, 1, 1, 1, 1, 1)
		GameTooltip:AddDoubleLine(L["Net Profit / Loss"], money(data.net), 1, 1, 1, 1, 1, 1)
	end
	if data.balance then
		GameTooltip:AddDoubleLine(L["Balance"], money(data.balance), 1, 0.82, 0, 1, 1, 1)
		if data.carried then
			GameTooltip:AddLine(single and L["No record that day; the last known balance is shown."]
				or L["No record in this period; the last known balance is shown."], 0.6, 0.6, 0.6, true)
		end
	end
	if data.unit ~= "day" and not data.noData then
		GameTooltip:AddLine(L["Click to view this period in detail."], 0.25, 0.80, 0.30, true)
	end
	GameTooltip:Show()
end

---@param self ACAnalysisHit
---@param button string
local function onSlotClick(self, button)
	local data = slots[self.index].data
	if button ~= "LeftButton" or not data or data.noData or data.unit == "day" then return end
	openUnit(data.unit, data.unitStart)
end

---Regions of one bar slot, created on first use.
---@param i integer
---@return ACAnalysisDay
local function getSlot(i)
	if slots[i] then return slots[i] end
	local slot = {} --[[@as ACAnalysisDay]]
	slot.income = flowPlot:CreateTexture(nil, "ARTWORK")
	slot.income:SetColorTexture(COLOR_INCOME[1], COLOR_INCOME[2], COLOR_INCOME[3])
	slot.expense = flowPlot:CreateTexture(nil, "ARTWORK")
	slot.expense:SetColorTexture(COLOR_EXPENSE[1], COLOR_EXPENSE[2], COLOR_EXPENSE[3])
	slot.dot = balancePlot:CreateTexture(nil, "OVERLAY")
	slot.dot:SetColorTexture(COLOR_BALANCE[1], COLOR_BALANCE[2], COLOR_BALANCE[3])
	if canDrawLines then
		slot.line = balancePlot:CreateLine(nil, "ARTWORK")
		slot.line:SetThickness(2)
		slot.line:SetColorTexture(COLOR_BALANCE[1], COLOR_BALANCE[2], COLOR_BALANCE[3], 0.9)
	end
	slot.dateText = balancePlot:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	slot.hit = createHoverColumn(overview, flowPlot, balancePlot, 0, 1, i, showDayTooltip)
	slot.hit:SetScript("OnMouseUp", onSlotClick)
	slots[i] = slot
	return slot
end

---Spreads count slots over the plot width and hides the rest.
---@param count integer
local function layoutSlots(count)
	if count == slotCount then return end
	local width = PLOT_WIDTH / count
	local barWidth = min(24, max(1, floor(width * 0.36)))
	local dotSize = width >= 10 and 5 or 3
	for i = 1, max(count, #slots) do
		if i <= count then
			local slot = getSlot(i)
			local x = (i - 1) * width
			slot.income:SetWidth(barWidth)
			slot.income:ClearAllPoints()
			slot.income:SetPoint("BOTTOMRIGHT", flowPlot, "BOTTOMLEFT", x + width / 2, 0)
			slot.expense:SetWidth(barWidth)
			slot.expense:ClearAllPoints()
			slot.expense:SetPoint("BOTTOMLEFT", flowPlot, "BOTTOMLEFT", x + width / 2, 0)
			slot.dot:SetSize(dotSize, dotSize)
			slot.dateText:ClearAllPoints()
			slot.dateText:SetPoint("TOP", balancePlot, "BOTTOMLEFT", x + width / 2, -4)
			placeHoverColumn(slot.hit, flowPlot, balancePlot, x, width)
			slot.hit:Show()
		else
			local slot = slots[i]
			slot.data = nil
			slot.income:Hide()
			slot.expense:Hide()
			slot.dot:Hide()
			if slot.line then slot.line:Hide() end
			slot.dateText:SetText("")
			slot.hit:Hide()
		end
	end
	slotCount = count
end

---Unit of the Overview bars for a period of dayCount days.
---@param dayCount integer
---@return "day"|"week"|"month"|"year"
local function overviewUnit(dayCount)
	if dayCount <= MAX_DAILY_SLOTS then return "day" end
	if dayCount <= MAX_WEEKLY_SLOTS * 7 then return "week" end
	if dayCount <= MAX_MONTHLY_SLOTS * 28 then return "month" end
	return "year"
end

---Points of the Overview: one per day, or one per week, month or year.
---@param flows ACHistoryDailyPoint[]
---@param balances ACHistoryBalanceSeries
---@param unit "day"|"week"|"month"|"year"
---@return ACAnalysisDayData[]
local function overviewPoints(flows, balances, unit)
	local points = {}
	local groups = unit ~= "day" and History:AggregateBy(flows, unit, weekStart()) or nil
	local g = 0
	for i, p in ipairs(flows) do
		local b = balances.total[i]
		local point
		if groups then
			-- Groups follow the days in order; the first one may start before the period.
			while groups[g + 1] and (g == 0 or p.day >= groups[g + 1].day) do g = g + 1 end
			point = points[g]
			if not point then
				local group = groups[g]
				point = {
					day = p.day, income = group.income, expense = group.expense, net = group.net,
					noData = group.noData, carried = false, unit = unit, unitStart = group.day,
				}
				points[g] = point
			end
		else
			point = {
				day = p.day, income = p.income, expense = p.expense, net = p.net,
				noData = p.noData, carried = false, unit = unit, unitStart = p.day,
			}
			points[i] = point
		end
		point.lastDay = p.day
		if b.bal then
			point.balance = b.bal
			if not b.carried then point.recorded = true end
		end
	end
	for _, point in ipairs(points) do
		point.carried = point.balance ~= nil and not point.recorded
		point.recorded = nil
	end
	return points
end

---@param day integer YYYYMMDD, first day of the point
---@param unit "day"|"week"|"month"|"year"
---@return string
local function pointLabel(day, unit)
	if unit == "month" then return format("%d/%02d", floor(day / 10000), floor(day / 100) % 100) end
	if unit == "year" then return tostring(floor(day / 10000)) end
	return shortDate(day)
end

---@param flows ACHistoryDailyPoint[]
---@param balances ACHistoryBalanceSeries
local function drawOverview(flows, balances)
	local unit = overviewUnit(#flows)
	local titles = FLOW_TITLES[unit]
	flowTitle:SetText(periodTitle(titles[1], titles[2], titles[3]))
	balanceTitle:SetText(periodTitle("Balance (last %d days)", "Balance (all time)", "Balance (%s)"))

	local points = overviewPoints(flows, balances, unit)
	local count = #points
	layoutSlots(count)
	local width = PLOT_WIDTH / count

	local flowMax, balanceMax = 0, 0
	for _, p in ipairs(points) do
		flowMax = max(flowMax, p.income, p.expense)
		if p.balance then balanceMax = max(balanceMax, p.balance) end
	end
	local flowTop, balanceTop = axisMax(flowMax), axisMax(balanceMax)
	setAxis(flowPlot, flowTop)
	setAxis(balancePlot, balanceTop)

	local steps = LABEL_STEPS[unit]
	local labelStep = steps[#steps]
	for _, step in ipairs(steps) do
		if step * width >= LABEL_SPACING then
			labelStep = step
			break
		end
	end

	local prevX, prevY
	for i, p in ipairs(points) do
		local slot = slots[i]
		slot.data = p
		setBar(slot.income, p.noData and 0 or p.income, flowTop)
		setBar(slot.expense, p.noData and 0 or p.expense, flowTop)

		local x = (i - 0.5) * width
		local y = p.balance and (p.balance / balanceTop * BALANCE_HEIGHT) or nil
		if y then
			slot.dot:ClearAllPoints()
			slot.dot:SetPoint("CENTER", balancePlot, "BOTTOMLEFT", x, y)
			-- Without lines, every point gets a dot; with lines, only the recorded ones.
			slot.dot:SetShown(not canDrawLines or not p.carried)
		else
			slot.dot:Hide()
		end
		if slot.line then
			if y and prevY then
				slot.line:SetStartPoint("BOTTOMLEFT", balancePlot, prevX, prevY)
				slot.line:SetEndPoint("BOTTOMLEFT", balancePlot, x, y)
				slot.line:Show()
			else
				slot.line:Hide()
			end
		end
		prevX, prevY = x, y

		-- Counted back from the last point so that the latest one is labelled.
		slot.dateText:SetText((count - i) % labelStep == 0 and pointLabel(p.day, unit) or "")
	end
end

-----------------------------------------------------------------------
-- Categories page
-----------------------------------------------------------------------
local categoriesPage = pages[PAGE_CATEGORIES]
-- Row: rank (20) | name | bar | value, within RANK_COLUMN_WIDTH. The value is
-- right-aligned and sized to its text, which leaves it about 110 pixels.
local NAME_WIDTH, BAR_MAX = 110, 96

---@param data ACAnalysisRankData
---@param owner Frame
local function showRankTooltip(data, owner)
	GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
	GameTooltip:SetText(data.name)
	GameTooltip:AddDoubleLine(data.income and L["Incomings"] or L["Outgoings"], money(data.amount), 1, 1, 1, 1, 1, 1)
	GameTooltip:AddDoubleLine(L["Share"], format("%.1f%%", data.share * 100), 1, 1, 1, 1, 1, 1)
	if data.count > 0 then
		GameTooltip:AddDoubleLine(L["Records"], tostring(data.count), 1, 1, 1, 1, 1, 1)
		GameTooltip:AddDoubleLine(L["Average"], money(floor(data.amount / data.count + 0.5)), 1, 1, 1, 1, 1, 1)
	end
	if data.largest and data.largest > 0 then
		GameTooltip:AddDoubleLine(L["Largest"], money(data.largest), 1, 1, 1, 1, 1, 1)
	end
	if data.details then
		for _, line in ipairs(data.details) do
			if line[2] then
				GameTooltip:AddDoubleLine(line[1], line[2], 0.8, 0.8, 0.8, 1, 1, 1)
			else
				GameTooltip:AddLine(" ")
				GameTooltip:AddLine(line[1], 1, 0.82, 0)
			end
		end
	end
	if data.merged then
		GameTooltip:AddLine(data.merged, 0.6, 0.6, 0.6, true)
	end
	GameTooltip:Show()
end

---One ranked list (income or expense).
---@param parent Frame Page
---@param name string
---@param x number Left edge
---@param caption string
---@param color number[]
---@param nameWidth number
---@param barMax number Width of the longest bar
---@return ACAnalysisRankColumn
local function createRankColumn(parent, name, x, caption, color, nameWidth, barMax)
	local column = { rows = {}, barMax = barMax } --[[@as ACAnalysisRankColumn]]
	text(parent, name.."Title", "GameFontNormal", "TOPLEFT", x, RANK_TOP + 22):SetText(caption)
	column.total = text(parent, name.."Total", "GameFontHighlightSmall", "TOPRIGHT", x + RANK_COLUMN_WIDTH, RANK_TOP + 20, "RIGHT")
	column.empty = text(parent, name.."Empty", "GameFontDisable", "TOPLEFT", x + 4, RANK_TOP - 6)
	column.empty:SetText(L["No records in this period."])
	for i = 1, RANK_ROWS do
		local row = CreateFrame("Frame", nil, parent) --[[@as ACAnalysisRankRow]]
		row:SetSize(RANK_COLUMN_WIDTH, RANK_ROW_HEIGHT - 2)
		row:SetPoint("TOPLEFT", parent, "TOPLEFT", x, RANK_TOP - (i - 1) * RANK_ROW_HEIGHT)
		row:EnableMouse(true)
		local bg = row:CreateTexture(nil, "BACKGROUND")
		bg:SetAllPoints()
		bg:SetColorTexture(1, 1, 1, i % 2 == 0 and 0.03 or 0.06)
		local highlight = row:CreateTexture(nil, "BORDER")
		highlight:SetAllPoints()
		highlight:SetColorTexture(1, 1, 1, 0.10)
		highlight:Hide()
		row.rank = row:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
		row.rank:SetPoint("LEFT", row, "LEFT", 4, 0)
		row.rank:SetText(tostring(i))
		row.name = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
		row.name:SetPoint("LEFT", row, "LEFT", 20, 0)
		row.name:SetSize(nameWidth, RANK_ROW_HEIGHT - 2)
		row.name:SetJustifyH("LEFT")
		if row.name.SetWordWrap then row.name:SetWordWrap(false) end
		row.bar = row:CreateTexture(nil, "ARTWORK")
		row.bar:SetHeight(10)
		row.bar:SetPoint("LEFT", row, "LEFT", 20 + nameWidth + 4, 0)
		row.bar:SetColorTexture(color[1], color[2], color[3], 0.85)
		row.value = row:CreateFontString(nil, "OVERLAY", "NumberFontNormalSmall")
		row.value:SetPoint("RIGHT", row, "RIGHT", -4, 0)
		row.value:SetJustifyH("RIGHT")
		row:SetScript("OnEnter", function(self)
			highlight:Show()
			if self.data then showRankTooltip(self.data, self) end
		end)
		row:SetScript("OnLeave", function()
			highlight:Hide()
			GameTooltip:Hide()
		end)
		column.rows[i] = row
	end
	return column
end

local incomeColumn = createRankColumn(categoriesPage, "IncomeRank", CONTENT_LEFT, L["Income by category"], COLOR_INCOME, NAME_WIDTH, BAR_MAX)
local expenseColumn = createRankColumn(categoriesPage, "ExpenseRank", CONTENT_RIGHT - RANK_COLUMN_WIDTH, L["Expense by category"], COLOR_EXPENSE, NAME_WIDTH, BAR_MAX)
local transferText = text(categoriesPage, "TransferText", "GameFontDisableSmall", "TOPLEFT", CONTENT_LEFT, RANK_TOP - RANK_ROWS * RANK_ROW_HEIGHT - 6)
transferText:SetWidth(CONTENT_RIGHT - CONTENT_LEFT)
transferText:SetJustifyH("LEFT")

---Sorts list, merges the rows past RANK_ROWS into one and fills the column.
---@param column ACAnalysisRankColumn
---@param list ACAnalysisRankData[]
---@param sum integer Total of the period; shares are taken of it
---@param otherName string Caption of the merged row
local function fillRankColumn(column, list, sum, otherName)
	tsort(list, function(a, b)
		if a.amount ~= b.amount then return a.amount > b.amount end
		return a.name < b.name
	end)
	-- More entries than rows: the smallest ones share the last row.
	if #list > RANK_ROWS then
		local rest = { name = otherName, amount = 0, income = list[1].income, count = 0, share = 0 }
		local names = {}
		for i = RANK_ROWS, #list do
			rest.amount = rest.amount + list[i].amount
			rest.count = rest.count + list[i].count
			names[#names + 1] = list[i].name
			list[i] = nil
		end
		rest.merged = table.concat(names, ", ")
		list[RANK_ROWS] = rest
	end

	local top = list[1] and list[1].amount or 0
	for i, row in ipairs(column.rows) do
		local data = list[i]
		row.data = data
		if data then
			data.share = sum > 0 and data.amount / sum or 0
			row.name:SetText(data.name)
			row.value:SetText(money(data.amount))
			row.bar:SetWidth(max(1, data.amount / top * column.barMax))
			row:Show()
		else
			row:Hide()
		end
	end
	column.empty:SetShown(#list == 0)
	column.total:SetText(sum > 0 and money(sum) or "")
end

---@param column ACAnalysisRankColumn
---@param totals table<string, ACHistoryBucket>
---@param income boolean
---@param sum integer Total income or expense of the period
local function drawRankColumn(column, totals, income, sum)
	---@type ACAnalysisRankData[]
	local list = {}
	for category, b in pairs(totals) do
		local amount = income and b.i or b.o
		if not History.TRANSFER_CATEGORIES[category] and amount > 0 then
			list[#list + 1] = {
				name = categoryName(category), amount = amount, income = income,
				count = income and b.ni or b.no, largest = income and b.mi or b.mo, share = 0,
			}
		end
	end
	fillRankColumn(column, list, sum, L["Other categories"])
end

---@param totals table<string, ACHistoryBucket>
---@param summary ACHistorySummary
local function drawCategories(totals, summary)
	drawRankColumn(incomeColumn, totals, true, summary.income)
	drawRankColumn(expenseColumn, totals, false, summary.expense)
	if summary.transferIn > 0 or summary.transferOut > 0 then
		-- WARBAND in = taken from the Warband bank, out = put into it.
		transferText:SetText(format(L["Warband bank transfers, not counted above: deposited %s, withdrawn %s"],
			money(summary.transferOut), money(summary.transferIn)))
	else
		transferText:SetText("")
	end
end

-----------------------------------------------------------------------
-- Zones page
-----------------------------------------------------------------------
local zonesPage = pages[PAGE_ZONES]
-- Zone names are longer than category names, so the bars are shorter.
local ZONE_NAME_WIDTH, ZONE_BAR_MAX = 150, 56
local TOOLTIP_CATEGORIES, TOOLTIP_SUBZONES = 3, 5

local incomeZones = createRankColumn(zonesPage, "IncomeZone", CONTENT_LEFT, L["Income by zone"], COLOR_INCOME, ZONE_NAME_WIDTH, ZONE_BAR_MAX)
local expenseZones = createRankColumn(zonesPage, "ExpenseZone", CONTENT_RIGHT - RANK_COLUMN_WIDTH, L["Expense by zone"], COLOR_EXPENSE, ZONE_NAME_WIDTH, ZONE_BAR_MAX)
local unplacedText = text(zonesPage, "UnplacedText", "GameFontDisableSmall", "TOPLEFT", CONTENT_LEFT, RANK_TOP - RANK_ROWS * RANK_ROW_HEIGHT - 6)
unplacedText:SetWidth(CONTENT_RIGHT - CONTENT_LEFT)
unplacedText:SetJustifyH("LEFT")

---Largest entries of a location bucket map, as tooltip lines under a heading.
---@param details table[] Lines to add to
---@param heading string
---@param map table<any, ACHistoryLocationBucket>
---@param income boolean
---@param limit integer
---@param nameOf fun(key: any): string
local function addTopEntries(details, heading, map, income, limit, nameOf)
	local list = {}
	for key, b in pairs(map) do
		local amount = income and b.i or b.o
		if amount > 0 then list[#list + 1] = { name = nameOf(key), amount = amount } end
	end
	if #list == 0 then return end
	tsort(list, function(a, b)
		if a.amount ~= b.amount then return a.amount > b.amount end
		return a.name < b.name
	end)
	details[#details + 1] = { heading }
	for i = 1, min(limit, #list) do
		details[#details + 1] = { list[i].name, money(list[i].amount) }
	end
end

---@param mapID integer
---@return string
local function zoneName(mapID)
	if mapID == History.UNKNOWN_MAP then return L["Unknown"] end
	return (History:GetLocationKeyName(mapID))
end

---@param column ACAnalysisRankColumn
---@param zones table<integer, ACHistoryLocationTotal>
---@param income boolean
---@param sum integer Total income or expense of the period
---@return integer placed Part of sum that has a location
local function drawZoneColumn(column, zones, income, sum)
	---@type ACAnalysisRankData[]
	local list = {}
	local placed = 0
	for mapID, zt in pairs(zones) do
		local amount = income and zt.i or zt.o
		if amount > 0 then
			placed = placed + amount
			local details = {}
			addTopEntries(details, L["Main categories"], zt.categories, income, TOOLTIP_CATEGORIES, categoryName)
			if zt.subZones then
				addTopEntries(details, L["Main sub-zones"], zt.subZones, income, TOOLTIP_SUBZONES, function(subKey)
					local _, subZone = History:GetLocationKeyName(mapID, subKey)
					return subZone or subKey
				end)
			end
			list[#list + 1] = {
				name = zoneName(mapID), amount = amount, income = income,
				count = income and zt.ni or zt.no, share = 0, details = details,
			}
		end
	end
	fillRankColumn(column, list, sum, L["Other zones"])
	return placed
end

---@param zones table<integer, ACHistoryLocationTotal>
---@param summary ACHistorySummary
local function drawZones(zones, summary)
	local placedIn = drawZoneColumn(incomeZones, zones, true, summary.income)
	local placedOut = drawZoneColumn(expenseZones, zones, false, summary.expense)
	-- Money found at login, or logged before locations were recorded, has no zone.
	local unplacedIn, unplacedOut = summary.income - placedIn, summary.expense - placedOut
	if unplacedIn > 0 or unplacedOut > 0 then
		unplacedText:SetText(format(L["Without a location (found at login, or before locations were recorded): income %s, expense %s"],
			money(max(0, unplacedIn)), money(max(0, unplacedOut))))
	else
		unplacedText:SetText("")
	end
end

-----------------------------------------------------------------------
-- Hours page
-----------------------------------------------------------------------
local hoursPage = pages[PAGE_HOURS]
local HOURS = 24
local HOUR_SLOT = PLOT_WIDTH / HOURS
local hourFlowTitle = text(hoursPage, "HourFlowTitle", "GameFontNormal", "TOPLEFT", CONTENT_LEFT, FLOW_TOP + 20)
local hourOnlineTitle = text(hoursPage, "HourOnlineTitle", "GameFontNormal", "TOPLEFT", CONTENT_LEFT, BALANCE_TOP + 20)
legend(hoursPage, COLOR_INCOME, L["Incomings"], 0, 0,
	legend(hoursPage, COLOR_EXPENSE, L["Outgoings"], PLOT_LEFT + PLOT_WIDTH, FLOW_TOP + 18))
legend(hoursPage, COLOR_ONLINE, L["Online"], 0, 0,
	legend(hoursPage, COLOR_AFK, L["AFK"], PLOT_LEFT + PLOT_WIDTH, BALANCE_TOP + 18))

local hourFlowPlot = createPlot(hoursPage, "HourFlowPlot", FLOW_TOP, FLOW_HEIGHT)
local hourOnlinePlot = createPlot(hoursPage, "HourOnlinePlot", BALANCE_TOP, BALANCE_HEIGHT)
local hourBarWidth = max(2, floor(HOUR_SLOT * 0.36))
local onlineBarWidth = max(2, floor(HOUR_SLOT * 0.6))

---@type ACAnalysisHour[]
local hourSlots = {}

---@param self ACAnalysisHit
local function showHourTooltip(self)
	local data = hourSlots[self.index].data
	if not data then return end
	GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
	GameTooltip:SetText(format("%02d:00 - %02d:59", data.hour, data.hour))
	if data.i == 0 and data.o == 0 and data.m == 0 then
		GameTooltip:AddLine(L["No records in this period."], 0.6, 0.6, 0.6)
	else
		GameTooltip:AddDoubleLine(L["Incomings"], money(data.i), 1, 1, 1, 1, 1, 1)
		GameTooltip:AddDoubleLine(L["Outgoings"], money(data.o), 1, 1, 1, 1, 1, 1)
		GameTooltip:AddDoubleLine(L["Net Profit / Loss"], money(data.i - data.o), 1, 1, 1, 1, 1, 1)
		GameTooltip:AddDoubleLine(L["Online time"], duration(data.m), 1, 1, 1, 1, 1, 1)
		if data.a > 0 then
			GameTooltip:AddDoubleLine(L["AFK time"], duration(data.a), 1, 1, 1, 1, 1, 1)
		end
		if data.m > 0 then
			GameTooltip:AddDoubleLine(L["Income per online hour"], money(floor(data.i * 60 / data.m + 0.5)), 1, 0.82, 0, 1, 1, 1)
		end
	end
	GameTooltip:Show()
end

for hour = 0, HOURS - 1 do
	local i = hour + 1
	local x = hour * HOUR_SLOT
	local slot = {} --[[@as ACAnalysisHour]]
	slot.income = hourFlowPlot:CreateTexture(nil, "ARTWORK")
	slot.income:SetColorTexture(COLOR_INCOME[1], COLOR_INCOME[2], COLOR_INCOME[3])
	slot.income:SetWidth(hourBarWidth)
	slot.income:SetPoint("BOTTOMRIGHT", hourFlowPlot, "BOTTOMLEFT", x + HOUR_SLOT / 2, 0)
	slot.expense = hourFlowPlot:CreateTexture(nil, "ARTWORK")
	slot.expense:SetColorTexture(COLOR_EXPENSE[1], COLOR_EXPENSE[2], COLOR_EXPENSE[3])
	slot.expense:SetWidth(hourBarWidth)
	slot.expense:SetPoint("BOTTOMLEFT", hourFlowPlot, "BOTTOMLEFT", x + HOUR_SLOT / 2, 0)
	-- Online time: AFK minutes at the bottom, the active minutes stacked on top.
	slot.afk = hourOnlinePlot:CreateTexture(nil, "ARTWORK")
	slot.afk:SetColorTexture(COLOR_AFK[1], COLOR_AFK[2], COLOR_AFK[3])
	slot.afk:SetWidth(onlineBarWidth)
	slot.afk:SetPoint("BOTTOM", hourOnlinePlot, "BOTTOMLEFT", x + HOUR_SLOT / 2, 0)
	slot.active = hourOnlinePlot:CreateTexture(nil, "ARTWORK")
	slot.active:SetColorTexture(COLOR_ONLINE[1], COLOR_ONLINE[2], COLOR_ONLINE[3])
	slot.active:SetWidth(onlineBarWidth)
	slot.hourText = hourOnlinePlot:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	slot.hourText:SetPoint("TOP", hourOnlinePlot, "BOTTOMLEFT", x + HOUR_SLOT / 2, -4)
	slot.hourText:SetText(hour % 3 == 0 and format("%02d:00", hour) or "")
	slot.hit = createHoverColumn(hoursPage, hourFlowPlot, hourOnlinePlot, x, HOUR_SLOT, i, showHourTooltip)
	hourSlots[i] = slot
end

---@param hours ACHistoryHour[] Index 0-23
local function drawHours(hours)
	hourFlowTitle:SetText(periodTitle("Income and expense by hour (last %d days)", "Income and expense by hour (all time)", "Income and expense by hour (%s)"))
	hourOnlineTitle:SetText(periodTitle("Online time by hour (last %d days)", "Online time by hour (all time)", "Online time by hour (%s)"))
	local flowMax, onlineMax = 0, 0
	for hour = 0, HOURS - 1 do
		local h = hours[hour]
		flowMax = max(flowMax, h.i, h.o)
		onlineMax = max(onlineMax, h.m)
	end
	local flowTop, onlineTop = axisMax(flowMax), minutesAxisMax(onlineMax)
	setAxis(hourFlowPlot, flowTop)
	setAxis(hourOnlinePlot, onlineTop, shortMinutes)

	for hour = 0, HOURS - 1 do
		local slot, h = hourSlots[hour + 1], hours[hour]
		local afk = min(h.a or 0, h.m)
		slot.data = { hour = hour, i = h.i, o = h.o, m = h.m, a = afk }
		setBar(slot.income, h.i, flowTop)
		setBar(slot.expense, h.o, flowTop)
		local afkHeight = afk > 0 and max(1, afk / onlineTop * BALANCE_HEIGHT) or 0
		setBar(slot.afk, afk, onlineTop, BALANCE_HEIGHT)
		slot.active:ClearAllPoints()
		slot.active:SetPoint("BOTTOM", hourOnlinePlot, "BOTTOMLEFT", (hour + 0.5) * HOUR_SLOT, afkHeight)
		setBar(slot.active, h.m - afk, onlineTop, BALANCE_HEIGHT)
	end
end

-----------------------------------------------------------------------
-- Scope dropdown
-----------------------------------------------------------------------
---@return ACHistoryScope?
local function currentScope()
	if selectedScope == ALL then return nil end
	return { char = selectedScope }
end

---@param key string
---@param node ACHistoryChar
---@return string
local function charLabel(key, node)
	local name = (private.GetClassColorPrefix(node.class))..(node.name or key).."|r"
	local realm = Realm.DisplayName(node.server or "", L["Unknown Realm"])
	if node.deleted then
		return format("%s - %s |cff808080(%s)|r", name, realm, L["Removed character"])
	end
	return format("%s - %s", name, realm)
end

local dropDown = LibDD:Create_UIDropDownMenu(FRAME_NAME.."ScopeDropDown", frame)
dropDown:SetPoint("TOPRIGHT", frame, "TOPRIGHT", 0, -38)

---@param self ACDropDownButton
local function onScopeClick(self)
	selectedScope = self.value
	LibDD:UIDropDownMenu_SetSelectedValue(dropDown, self.value)
	refresh()
end

local function initScopeDropDown()
	local info = LibDD:UIDropDownMenu_CreateInfo()
	info.text = L["All Chars"]
	info.value = ALL
	info.func = onScopeClick
	info.checked = selectedScope == ALL
	LibDD:UIDropDownMenu_AddButton(info)
	local db = History:GetDB()
	if not db then return end
	local keys = {}
	for key in pairs(db.chars) do keys[#keys + 1] = key end
	tsort(keys, function(a, b)
		local na, nb = db.chars[a], db.chars[b]
		if (na.deleted ~= nil) ~= (nb.deleted ~= nil) then return nb.deleted ~= nil end
		return a < b
	end)
	for _, key in ipairs(keys) do
		info = LibDD:UIDropDownMenu_CreateInfo()
		info.text = charLabel(key, db.chars[key])
		info.value = key
		info.func = onScopeClick
		info.checked = selectedScope == key
		LibDD:UIDropDownMenu_AddButton(info)
	end
end

local function setupScopeDropDown()
	local db = History:GetDB()
	if selectedScope ~= ALL and not (db and db.chars[selectedScope]) then selectedScope = ALL end
	LibDD:UIDropDownMenu_Initialize(dropDown, initScopeDropDown)
	LibDD:UIDropDownMenu_SetWidth(dropDown, 170)
	LibDD:UIDropDownMenu_SetSelectedValue(dropDown, selectedScope)
	if selectedScope == ALL then
		LibDD:UIDropDownMenu_SetText(dropDown, L["All Chars"])
	else
		LibDD:UIDropDownMenu_SetText(dropDown, charLabel(selectedScope, db.chars[selectedScope]))
	end
end

-----------------------------------------------------------------------
-- Drawing
-----------------------------------------------------------------------
refresh = function()
	local db = History:GetDB()
	local hasData = db and next(db.chars) ~= nil
	frame.EmptyText:SetShown(not hasData)
	for index, page in ipairs(pages) do page:SetShown(hasData and index == selectedPage) end
	showNavigation(hasData and true or false)
	if not hasData then
		frame.IncomeValue:SetText("")
		frame.ExpenseValue:SetText("")
		frame.NetValue:SetText("")
		frame.BalanceValue:SetText("")
		frame.OpeningValue:SetText("")
		return
	end

	local scope = currentScope()
	local first, today = resolvePeriod(scope)
	updateNavigation(first, today)
	local fromDay, toDay = period.from, period.to
	local totals, summary = History:GetTotals(scope, fromDay, toDay)
	local balances = History:GetBalanceSeries(scope, fromDay, toDay)
	frame.IncomeValue:SetText(money(summary.income))
	frame.ExpenseValue:SetText(money(summary.expense))
	frame.NetValue:SetText(money(summary.net))
	if selectedDays == ALL_TIME and not period.unit then
		-- Nothing comes before the first day, so compare with the first known balance.
		local firstBalance
		for _, point in ipairs(balances.total) do
			if point.bal then
				firstBalance = point.bal
				break
			end
		end
		frame.OpeningValue:SetText(format(L["Start of tracking: %s"], money(firstBalance)))
	else
		frame.OpeningValue:SetText(format(L["Opening balance: %s"], money(balances.opening)))
	end
	if toDay < today then
		frame.BalanceValue:SetText(format(L["Balance (%s): %s"], shortDate(toDay), money(balances.closing)))
	else
		frame.BalanceValue:SetText(format(L["Balance: %s"], money(balances.closing)))
	end

	if selectedPage == PAGE_OVERVIEW then
		drawOverview(History:GetDailySeries(scope, fromDay, toDay), balances)
	elseif selectedPage == PAGE_CATEGORIES then
		drawCategories(totals, summary)
	elseif selectedPage == PAGE_ZONES then
		drawZones(History:GetLocationTotals(scope, fromDay, toDay), summary)
	elseif selectedPage == PAGE_HOURS then
		drawHours(History:GetHourlyTotals(scope, fromDay, toDay))
	end
end

-- Redraw shortly after money changes while the window is open.
local refreshPending = false
hooksecurefunc(History, "Record", function()
	if refreshPending or not frame:IsShown() then return end
	refreshPending = true
	_G.C_Timer.After(0.5, function()
		refreshPending = false
		if frame:IsShown() then refresh() end
	end)
end)

frame:SetScript("OnShow", function(self)
	local addon = getAddon()
	if addon then addon:ApplyWindowPosition(self) end
	_G.SetPortraitTexture(self.Portrait, "player")
	setupScopeDropDown()
	updateTabs()
	updatePeriodButtons()
	refresh()
end)
frame:SetScript("OnMouseDown", function(self, button)
	if button == "LeftButton" then self:StartMoving() end
end)
frame:SetScript("OnMouseUp", function(self)
	self:StopMovingOrSizing()
	local addon = getAddon()
	if addon then addon:SaveWindowPosition(self) end
end)

-----------------------------------------------------------------------
-- Title bar button of the main window, left of its close button
-----------------------------------------------------------------------
local main = _G.AccountantClassicFrame
if main then
	local button = CreateFrame("Button", "AccountantClassicFrameAnalysisButton", main)
	button:SetSize(16, 16)
	-- Inside the title bar of the frame art, left of the close button slot.
	button:SetPoint("TOPRIGHT", main, "TOPRIGHT", -28, -20)
	local icon = button:CreateTexture(nil, "ARTWORK")
	icon:SetAllPoints()
	icon:SetTexture(ICON)
	icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
	button:SetNormalTexture(icon)
	button:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")
	button:SetScript("OnMouseDown", function() icon:SetTexCoord(0.12, 0.88, 0.12, 0.88) end)
	button:SetScript("OnMouseUp", function() icon:SetTexCoord(0.08, 0.92, 0.08, 0.92) end)
	button:SetScript("OnClick", function()
		local addon = getAddon()
		if addon then addon:ShowAnalysisWindow() end
	end)
	button:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_BOTTOMLEFT")
		GameTooltip:SetText(L["Analysis"])
		GameTooltip:AddLine(L["Open the analysis window."], 1, 1, 1, true)
		GameTooltip:Show()
	end)
	button:SetScript("OnLeave", function() GameTooltip:Hide() end)
	main.AnalysisButton = button
end
