local addonName, lv = ...

-- Modern look for the Instances and Mythic+ tabs of the Instances window.
-- UI/InstancePanel.lua builds every widget in a base layout; this file then
-- moves and restyles those widgets:
--   * flat cards one shade lighter than the window, no border, small gray
--     uppercase labels;
--   * Instances: Current Run, Instance Cap (ten slot pills) and Today in a row
--     of three cards, then Recent Runs as a ranked list (60%) beside Legacy
--     Raids;
--   * Mythic+: the summary card, Season Bests and the history stacked, pill
--     filter and plan buttons, divider lines instead of striped rows.

lv.InstanceModern = lv.InstanceModern or {}
local M = lv.InstanceModern

local TOP = 58          -- under the title and subtitle
local ROW1 = 96         -- the three top cards
local GAP = 10
local RECENT_ROW = 22
local GOLD = { 1, 0.82, 0, 1 }
local DARK_ON_GOLD = { 0.23, 0.16, 0 }

-- ---------------------------------------------------------------------------
-- Placement and text helpers
-- ---------------------------------------------------------------------------

local function Place(region, ...)
    if not region then return end
    region:ClearAllPoints()
    region:SetPoint(...)
end

local function AddPoint(region, ...)
    if not region then return end
    region:SetPoint(...)
end

local function Size(region, width, height)
    if not region then return end
    region:SetSize(width, height)
end

local function Font(fs, size, flags)
    if not fs then return end
    fs:SetFont(lv.LocaleFont(STANDARD_TEXT_FONT), size, flags or "")
end

local function Color(fs, color)
    if not fs then return end
    fs:SetTextColor(color[1], color[2], color[3], color[4] or 1)
end

local function Muted(t) return t.textMuted or t.textSecondary end

-- ---------------------------------------------------------------------------
-- Extra parts (created hidden, shown when styled)
-- ---------------------------------------------------------------------------

local function Part(region)
    region:Hide()
    return region
end

local function Line(parent)
    local line = parent:CreateTexture(nil, "BACKGROUND")
    line:SetTexture("Interface\\Buttons\\WHITE8X8")
    line:SetHeight(1)
    return Part(line)
end

-- A base button drawn as a rounded pill. `isActive` (optional) makes it gold;
-- hovering lightens it.
local function PaintPill(button, t, hovered)
    button:SetBackdropColor(0, 0, 0, 0)
    button:SetBackdropBorderColor(0, 0, 0, 0)
    local active = button.lvPillActive and button.lvPillActive(button)
    if active then
        lv.SetCapsule(button, GOLD)
    else
        lv.SetCapsule(button, hovered and (t.buttonBgHover or t.buttonBg) or (t.buttonBg or t.backgroundAlt))
    end
    if button.Text then
        local c = active and DARK_ON_GOLD or (hovered and t.textPrimary or t.textSecondary)
        button.Text:SetTextColor(c[1], c[2], c[3], 1)
    end
end

local function MakePill(button, isActive)
    if not button then return end
    M.pills = M.pills or {}
    if not button.lvModernPill then
        button.lvModernPill = true
        button.lvPillActive = isActive
        M.pills[#M.pills + 1] = button
        button:HookScript("OnEnter", function(self) PaintPill(self, lv.GetTheme(), true) end)
        button:HookScript("OnLeave", function(self) PaintPill(self, lv.GetTheme(), false) end)
    end
end

local function EnsureParts(w, ctx)
    if M.built then return end
    M.built = true
    M.widgets = w

    -- Ten slot pills for the hourly instance cap.
    w.capSlots = {}
    for i = 1, 10 do
        local slot = Part(CreateFrame("Frame", nil, w.capBox))
        slot:SetSize(18, 12)
        slot:SetPoint("TOPLEFT", 14 + (i - 1) * 22, -32)
        w.capSlots[i] = slot
    end

    -- Ranked recent runs: number, name, time and gold, with a divider.
    for _, row in ipairs(w.recentRows) do
        row.mIndex = Part(row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"))
        row.mIndex:SetPoint("LEFT", 0, 0)
        row.mIndex:SetWidth(20)
        row.mIndex:SetJustifyH("LEFT")
        row.mGold = Part(row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"))
        row.mGold:SetPoint("RIGHT", 0, 0)
        row.mGold:SetWidth(96)
        row.mGold:SetJustifyH("RIGHT")
        row.mTime = Part(row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"))
        row.mTime:SetPoint("RIGHT", row.mGold, "LEFT", -8, 0)
        row.mTime:SetWidth(60)
        row.mTime:SetJustifyH("RIGHT")
        row.mName = Part(row:CreateFontString(nil, "OVERLAY", "GameFontHighlight"))
        row.mName:SetPoint("LEFT", row.mIndex, "RIGHT", 4, 0)
        row.mName:SetPoint("RIGHT", row.mTime, "LEFT", -8, 0)
        row.mName:SetJustifyH("LEFT")
        row.mName:SetWordWrap(false)
        if lv.ApplyLocaleFont then lv.ApplyLocaleFont(row.mName, 12) end
        row.mLine = Line(row)
        row.mLine:SetPoint("TOPLEFT")
        row.mLine:SetPoint("TOPRIGHT")
    end

    -- Dividers for the Season Bests and history rows.
    for _, row in ipairs(w.mplusSeasonRows) do
        row.mLine = Line(row)
        row.mLine:SetPoint("TOPLEFT")
        row.mLine:SetPoint("TOPRIGHT")
    end

    -- Pill buttons.
    for _, button in ipairs(w.mplusFilterButtons) do
        MakePill(button, function(self) return self.filterKey == ctx.getFilter() end)
    end
    MakePill(w.mplusPlanButton)
    MakePill(w.plannerBack)
    MakePill(w.plannerCalculate)
    for _, button in ipairs(w.plannerAvoidButtons) do MakePill(button) end
end

-- ---------------------------------------------------------------------------
-- Layout (positions and sizes), run after the base layout pass.
-- ---------------------------------------------------------------------------

function M.Layout(w, panel, contentWidth, ctx)
    if not w.capBox then return end
    EnsureParts(w, ctx)
    local panelHeight = panel:GetHeight() or 730
    local colWidth = math.floor((contentWidth - 2 * GAP) / 3)
    local listTop = TOP + ROW1 + GAP
    local listWidth = math.floor((contentWidth - GAP) * 0.6)
    local sideWidth = contentWidth - GAP - listWidth
    local listHeight = math.max(160, panelHeight - listTop - 12)
    local half = math.floor(colWidth / 2)

    -- Instances: three cards, then the list and Legacy Raids.
    for i, box in ipairs({ w.currentBox, w.capBox, w.perfBox }) do
        Place(box, "TOPLEFT", panel, "TOPLEFT", 12 + (i - 1) * (colWidth + GAP), -TOP)
        Size(box, colWidth, ROW1)
    end
    Place(w.recentBox, "TOPLEFT", panel, "TOPLEFT", 12, -listTop)
    Size(w.recentBox, listWidth, listHeight)
    Place(w.legacyBox, "TOPLEFT", panel, "TOPLEFT", 12 + listWidth + GAP, -listTop)
    Size(w.legacyBox, sideWidth, listHeight)

    Place(w.currentName, "TOPLEFT", 14, -30)
    AddPoint(w.currentName, "RIGHT", w.currentBox, "RIGHT", -12, 0)
    Place(w.currentDuration, "TOPLEFT", 14, -56)
    Place(w.currentMountsBtn, "BOTTOMRIGHT", -12, 8)
    Size(w.currentMountsBtn, colWidth - 24, 20)

    Place(w.capCurrent, "TOPLEFT", 14, -54)
    Place(w.capStatus, "TOPRIGHT", w.capBox, "TOPRIGHT", -12, -54)
    Place(w.capNext, "TOPLEFT", 14, -74)

    Place(w.dungeonsToday, "TOPLEFT", 14, -30)
    Place(w.raidsToday, "TOPLEFT", half, -30)
    Place(w.avgDungeon, "TOPLEFT", 14, -54)
    Place(w.avgRaid, "TOPLEFT", half, -54)

    Place(w.legacyRuns, "TOPLEFT", 14, -34)
    Place(w.legacyGold, "TOPLEFT", 14, -56)
    Place(w.legacyAvg, "TOPLEFT", 14, -78)

    Place(w.recentScroll, "TOPLEFT", 12, -32)
    AddPoint(w.recentScroll, "BOTTOMRIGHT", -12, 8)
    Size(w.recentContent, listWidth - 24, w.recentContent:GetHeight() or 1)
    for i, row in ipairs(w.recentRows) do
        Place(row, "TOPLEFT", 0, -(i - 1) * RECENT_ROW)
        Size(row, listWidth - 24, RECENT_ROW)
    end

    for _, title in ipairs({ w.currentTitle, w.capTitle, w.perfTitle, w.legacyTitle, w.recentTitle,
        w.mplusTitle, w.mplusSeasonTitle, w.mplusRecentTitle, w.mplusPlannerTitle }) do
        Place(title, "TOPLEFT", 14, -12)
    end

    -- Mythic+: summary, then Season Bests (or the planner), then the history.
    local seasonTop = TOP + 132 + GAP
    local historyTop = seasonTop + 188 + GAP
    Place(w.mplusBox, "TOPLEFT", panel, "TOPLEFT", 12, -TOP)
    Size(w.mplusBox, contentWidth, 132)
    Place(w.mplusSeasonBox, "TOPLEFT", panel, "TOPLEFT", 12, -seasonTop)
    Size(w.mplusSeasonBox, contentWidth, 188)
    Place(w.mplusRecentBox, "TOPLEFT", panel, "TOPLEFT", 12, -historyTop)
    Size(w.mplusRecentBox, contentWidth, math.max(120, panelHeight - historyTop - 12))
    Place(w.mplusPlannerBox, "TOPLEFT", panel, "TOPLEFT", 12, -seasonTop)
    Size(w.mplusPlannerBox, contentWidth, math.max(300, panelHeight - seasonTop - 12))
    Place(w.mplusSeasonSubtitle, "TOPRIGHT", w.mplusSeasonBox, "TOPRIGHT", -14, -12)
    Place(w.mplusWarbandTitle, "TOPLEFT", 335, -12)
    for i, row in ipairs(w.mplusSeasonRows) do
        Place(row, "TOPLEFT", 10, -46 - (i - 1) * 17)
    end
    for i, header in ipairs(w.mplusSeasonHeaders) do
        local point = { header.fontString:GetPoint(1) }
        Place(header.fontString, "TOPLEFT", point[4] or 0, -30)
    end
    for i, button in ipairs(w.mplusFilterButtons) do
        Place(button, "TOPRIGHT", w.mplusRecentBox, "TOPRIGHT", -12 - (3 - i) * 112, -8)
    end
    Place(w.mplusHeaderRow, "TOPLEFT", 12, -36)
    Place(w.mplusRecentScroll, "TOPLEFT", 10, -54)
    AddPoint(w.mplusRecentScroll, "BOTTOMRIGHT", -10, 8)
    if lv.LayoutForeverInstances then lv.LayoutForeverInstances(w, contentWidth) end
end

-- ---------------------------------------------------------------------------
-- Style (colors, fonts and the Modern-only parts), run after each refresh.
-- ---------------------------------------------------------------------------

local function Label(fs, t)
    if not fs then return end
    Font(fs, 10)
    Color(fs, Muted(t))
    fs:SetText(lv.ModernLabel(fs:GetText() or ""))
end

local function FlatCard(box, t)
    box:SetBackdropColor(unpack(t.backgroundSolid or t.background))
    box:SetBackdropBorderColor(0, 0, 0, 0)
end

local function StyleInstances(w, t, ctx)
    for _, box in ipairs({ w.currentBox, w.capBox, w.perfBox, w.legacyBox, w.recentBox }) do FlatCard(box, t) end
    for _, title in ipairs({ w.currentTitle, w.capTitle, w.perfTitle, w.legacyTitle, w.recentTitle }) do Label(title, t) end

    Font(w.currentName, 16)
    Color(w.currentDuration, Muted(t))
    Color(w.capNext, Muted(t))
    for _, fs in ipairs({ w.avgDungeon, w.avgRaid, w.legacyAvg }) do Color(fs, Muted(t)) end

    -- Slot pills: one per run this hour, red when the cap is reached.
    local count = ctx.capCount or 0
    local locked = ctx.capStatus == "LOCKED"
    for i, slot in ipairs(w.capSlots) do
        slot:Show()
        if i <= count then
            lv.SetCapsule(slot, locked and { 0.9, 0.25, 0.25, 1 } or GOLD)
        else
            lv.SetCapsule(slot, t.buttonBg or t.backgroundAlt)
        end
    end

    -- Recent runs as a ranked list.
    local line = t.buttonBg or t.backgroundAlt
    for i, row in ipairs(w.recentRows) do
        local run = row.run
        row.text:SetShown(not run)
        for _, region in ipairs({ row.mIndex, row.mName, row.mTime, row.mGold }) do region:SetShown(run and true or false) end
        row.mLine:SetShown(run and i > 1 and true or false)
        row.mLine:SetVertexColor(line[1], line[2], line[3], 1)
        if run then
            local muted = Muted(t)
            row.mIndex:SetText(tostring(i))
            row.mIndex:SetTextColor(muted[1], muted[2], muted[3], 1)
            local name = ctx.charName(run)
            local text = name and string.format("|c%s%s|r  ", ctx.classHex(ctx.charClass(run)), name) or ""
            local crest = ctx.crest(run, true)
            row.mName:SetText(text .. "|cff8b96a1" .. ctx.title(run) .. (crest and ("  " .. crest) or "") .. "|r")
            row.mTime:SetText(ctx.duration(run.duration or 0))
            row.mTime:SetTextColor(muted[1], muted[2], muted[3], 1)
            row.mGold:SetText((run.gold and run.gold > 0) and ctx.coins(run.gold) or "")
        else
            Color(row.text, Muted(t))
        end
    end
end

local function StyleMPlus(w, t)
    for _, box in ipairs({ w.mplusBox, w.mplusSeasonBox, w.mplusRecentBox, w.mplusPlannerBox }) do FlatCard(box, t) end
    for _, title in ipairs({ w.mplusTitle, w.mplusSeasonTitle, w.mplusRecentTitle, w.mplusPlannerTitle, w.mplusWarbandTitle }) do Label(title, t) end
    for _, fs in ipairs({ w.mplusCharacterLabel, w.mplusCurrentKeyLabel, w.mplusScoreLabel }) do Label(fs, t) end
    for _, fs in ipairs(w.mplusWeekStatLabels) do Label(fs, t) end
    for _, header in ipairs(w.mplusSeasonHeaders) do Label(header.fontString, t) end
    for _, header in ipairs(w.mplusHeaders) do Label(header, t) end
    for _, fs in ipairs({ w.plannerCurrentLabel, w.plannerTargetLabel, w.plannerMinLabel, w.plannerMaxLabel, w.plannerAvoidTitle }) do Label(fs, t) end

    -- Score in a rounded badge.
    w.mplusScoreBadge:SetBackdropColor(0, 0, 0, 0)
    w.mplusScoreBadge:SetBackdropBorderColor(0, 0, 0, 0)
    lv.SetCapsule(w.mplusScoreBadge, t.modernInset or t.buttonBg)

    local line = t.buttonBg or t.backgroundAlt
    for i, row in ipairs(w.mplusSeasonRows) do
        row:SetBackdropColor(0, 0, 0, 0)
        row.mLine:SetVertexColor(line[1], line[2], line[3], 1)
        row.mLine:SetShown(row:IsShown() and i > 1)
    end
    for _, button in ipairs(M.pills or {}) do PaintPill(button, t, false) end
end

function M.Style(w, t, ctx)
    if not M.built then return end
    StyleInstances(w, t, ctx)
    StyleMPlus(w, t)
    if lv.StyleForeverInstances then lv.StyleForeverInstances(w) end
end

-- History rows: no stripes or borders, a raised fill on hover and a divider
-- between rows.
function M.StyleHistoryRow(row, t, hovered)
    if not row.mLine then
        row.mLine = Line(row)
        row.mLine:SetPoint("TOPLEFT")
        row.mLine:SetPoint("TOPRIGHT")
    end
    if hovered then
        local c = t.buttonBg or t.backgroundAlt
        row:SetBackdropColor(c[1], c[2], c[3], 1)
    else
        row:SetBackdropColor(0, 0, 0, 0)
    end
    row:SetBackdropBorderColor(0, 0, 0, 0)
    local line = t.buttonBg or t.backgroundAlt
    row.mLine:SetVertexColor(line[1], line[2], line[3], 1)
    row.mLine:SetShown((row.rowIndex or 1) > 1)
    return true
end
