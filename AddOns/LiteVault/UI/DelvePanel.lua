local addonName, lv = ...

-- Delves and Labyrinths tabs of the Instances window. The Instances panel
-- (UI/InstancePanel.lua) owns the window, the tab buttons and the section
-- boxes; this file builds the two tabs' content in those boxes and fills them
-- from lv.DelveTracker and the saved character records.

lv.DelvePanel = lv.DelvePanel or {}
local DP = lv.DelvePanel

local GOLD = { 1, 0.82, 0 }
local TOP_ROW_HEIGHT = 96
local GAP = 10
local ROW_HEIGHT = 22
local LAB_ROW_HEIGHT = 36
local LIST_ROWS = 20

local w = {} -- widgets
local T = function(key, fallback) return fallback or key end

local function ClassHex(class)
    local color = class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
    return (color and color.colorStr) or "ffffffff"
end

local function CharName(charKey)
    return (type(charKey) == "string" and charKey:match("^([^-]+)")) or UNKNOWN or "?"
end

local function ColoredName(charKey, class)
    return string.format("|c%s%s|r", ClassHex(class), CharName(charKey))
end

local function Duration(seconds)
    if lv.Stats and lv.Stats.FormatDuration then return lv.Stats.FormatDuration(seconds) end
    return tostring(seconds or 0)
end

local function Muted(text)
    return "|cff8b96a1" .. tostring(text or "") .. "|r"
end

local function Text(parent, template, size)
    local fs = parent:CreateFontString(nil, "OVERLAY", template or "GameFontHighlight")
    fs:SetJustifyH("LEFT")
    fs:SetWordWrap(false)
    if size and lv.ApplyLocaleFont then lv.ApplyLocaleFont(fs, size) end
    return fs
end

-- A thin rounded progress bar: a track and a gold fill.
local function CreateBar(parent)
    local bar = CreateFrame("Frame", nil, parent)
    bar:SetHeight(5)
    bar.fill = CreateFrame("Frame", nil, bar)
    bar.fill:SetPoint("TOPLEFT")
    bar.fill:SetPoint("BOTTOMLEFT")
    bar.fill:SetWidth(1)
    return bar
end

local function SetBar(bar, fraction, t)
    fraction = math.max(0, math.min(1, tonumber(fraction) or 0))
    lv.SetCapsule(bar, t.buttonBg or t.backgroundSolid)
    local width = math.floor((bar:GetWidth() or 0) * fraction + 0.5)
    if width < 5 then
        bar.fill:Hide()
    else
        bar.fill:SetWidth(width)
        bar.fill:Show()
        lv.SetCapsule(bar.fill, GOLD)
    end
end

-- A small rounded label (vault slots, tier badges).
local function CreatePill(parent, width)
    local pill = CreateFrame("Frame", nil, parent)
    pill:SetSize(width or 56, 18)
    pill.text = pill:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    pill.text:SetPoint("CENTER")
    return pill
end

local function SetPill(pill, text, active, t)
    pill.text:SetText(text or "")
    if active then
        lv.SetCapsule(pill, GOLD)
        pill.text:SetTextColor(0.23, 0.16, 0)
    else
        lv.SetCapsule(pill, t.buttonBg or t.backgroundAlt)
        pill.text:SetTextColor(unpack(t.textSecondary or t.textPrimary))
    end
end

local function CreateRows(box, count, height, builder)
    local rows = {}
    for i = 1, count do
        local row = CreateFrame("Frame", nil, box)
        row:SetHeight(height)
        builder(row)
        rows[i] = row
    end
    return rows
end

-- ---------------------------------------------------------------------------
-- Build
-- ---------------------------------------------------------------------------

function DP.Create(panel, createSection, translate)
    if w.built then return end
    w.built = true
    T = translate or T
    w.panel = panel

    -- Delves tab -------------------------------------------------------------
    w.keysBox, w.keysTitle = createSection(-42, TOP_ROW_HEIGHT, "")
    w.keysValue = Text(w.keysBox, "GameFontHighlightLarge", 17)
    w.keysValue:SetPoint("TOPLEFT", 12, -30)
    w.shardsLabel = Text(w.keysBox, "GameFontHighlightSmall", 11)
    w.shardsLabel:SetPoint("TOPLEFT", 12, -56)
    w.shardsValue = Text(w.keysBox, "GameFontHighlightSmall", 11)
    w.shardsValue:SetJustifyH("RIGHT")
    w.shardsValue:SetPoint("TOPRIGHT", -12, -56)
    w.shardsBar = CreateBar(w.keysBox)
    w.shardsBar:SetPoint("TOPLEFT", 12, -74)
    w.shardsBar:SetPoint("TOPRIGHT", -12, -74)

    w.vaultBox, w.vaultTitle = createSection(-42, TOP_ROW_HEIGHT, "")
    w.vaultPills = {}
    for i = 1, 3 do
        local pill = CreatePill(w.vaultBox, 64)
        pill:SetPoint("TOPLEFT", 12 + (i - 1) * 70, -32)
        w.vaultPills[i] = pill
    end
    w.vaultNote = Text(w.vaultBox, "GameFontHighlightSmall", 11)
    w.vaultNote:SetPoint("TOPLEFT", 12, -62)

    w.bountyBox, w.bountyTitle = createSection(-42, TOP_ROW_HEIGHT, "")
    w.bountyLines = {}
    for i = 1, 4 do
        local line = Text(w.bountyBox, "GameFontHighlightSmall", 11)
        line:SetPoint("TOPLEFT", 12, -28 - (i - 1) * 15)
        line:SetPoint("RIGHT", -12, 0)
        w.bountyLines[i] = line
    end

    w.recentBox, w.recentTitle = createSection(-148, 300, "")
    w.recentRows = CreateRows(w.recentBox, LIST_ROWS, ROW_HEIGHT, function(row)
        row.name = Text(row, "GameFontHighlight", 12)
        row.name:SetPoint("LEFT", 0, 0)
        row.time = Text(row, "GameFontHighlightSmall", 11)
        row.time:SetJustifyH("RIGHT")
        row.time:SetPoint("RIGHT", 0, 0)
        row.time:SetWidth(70)
        row.tier = CreatePill(row, 54)
        row.tier:SetPoint("RIGHT", row.time, "LEFT", -8, 0)
        row.name:SetPoint("RIGHT", row.tier, "LEFT", -8, 0)
        row.line = row:CreateTexture(nil, "BACKGROUND")
        row.line:SetPoint("TOPLEFT")
        row.line:SetPoint("TOPRIGHT")
        row.line:SetHeight(1)
        row.line:SetTexture("Interface\\Buttons\\WHITE8X8")
    end)

    w.warbandBox, w.warbandTitle = createSection(-148, 300, "")
    w.warbandRows = CreateRows(w.warbandBox, LIST_ROWS, 30, function(row)
        row.name = Text(row, "GameFontHighlight", 12)
        row.name:SetPoint("TOPLEFT", 0, -2)
        row.value = Text(row, "GameFontHighlightSmall", 11)
        row.value:SetJustifyH("RIGHT")
        row.value:SetPoint("TOPRIGHT", 0, -3)
        row.bar = CreateBar(row)
        row.bar:SetPoint("TOPLEFT", 0, -20)
        row.bar:SetPoint("TOPRIGHT", 0, -20)
    end)

    -- Labyrinths tab -----------------------------------------------------------
    w.labCurrentBox, w.labCurrentTitle = createSection(-42, TOP_ROW_HEIGHT, "")
    w.labCurrentValue = Text(w.labCurrentBox, "GameFontHighlightLarge", 17)
    w.labCurrentValue:SetPoint("TOPLEFT", 12, -30)
    w.labCurrentValue:SetPoint("RIGHT", -12, 0)
    w.labCurrentSub = Text(w.labCurrentBox, "GameFontHighlightSmall", 11)
    w.labCurrentSub:SetPoint("TOPLEFT", 12, -56)
    w.labCurrentSub:SetPoint("RIGHT", -12, 0)

    w.labBestBox, w.labBestTitle = createSection(-42, TOP_ROW_HEIGHT, "")
    w.labBestValue = Text(w.labBestBox, "GameFontHighlightLarge", 17)
    w.labBestValue:SetPoint("TOPLEFT", 12, -30)
    w.labBestSub = Text(w.labBestBox, "GameFontHighlightSmall", 11)
    w.labBestSub:SetPoint("TOPLEFT", 12, -56)
    w.labBestSub:SetPoint("RIGHT", -12, 0)

    w.labWeekBox, w.labWeekTitle = createSection(-42, TOP_ROW_HEIGHT, "")
    w.labWeekStats, w.labWeekLabels = {}, {}
    for i = 1, 2 do
        local value = Text(w.labWeekBox, "GameFontHighlightLarge", 17)
        value:SetPoint("TOPLEFT", 12 + (i - 1) * 90, -30)
        local label = Text(w.labWeekBox, "GameFontHighlightSmall", 11)
        label:SetPoint("TOPLEFT", value, "BOTTOMLEFT", 0, -4)
        w.labWeekStats[i], w.labWeekLabels[i] = value, label
    end

    w.labRecentBox, w.labRecentTitle = createSection(-148, 300, "")
    w.labRecentRows = CreateRows(w.labRecentBox, LIST_ROWS, LAB_ROW_HEIGHT, function(row)
        row.name = Text(row, "GameFontHighlight", 12)
        row.name:SetPoint("TOPLEFT", 0, -4)
        row.time = Text(row, "GameFontHighlightSmall", 11)
        row.time:SetJustifyH("RIGHT")
        row.time:SetPoint("TOPRIGHT", 0, -5)
        row.time:SetWidth(70)
        row.tier = CreatePill(row, 54)
        row.tier:SetPoint("TOPRIGHT", row.time, "TOPLEFT", -8, 2)
        row.name:SetPoint("RIGHT", row.tier, "LEFT", -8, 0)
        row.chambers = Text(row, "GameFontHighlightSmall", 10)
        row.chambers:SetPoint("TOPLEFT", 0, -21)
        row.chambers:SetPoint("RIGHT", 0, 0)
        row.line = row:CreateTexture(nil, "BACKGROUND")
        row.line:SetPoint("TOPLEFT")
        row.line:SetPoint("TOPRIGHT")
        row.line:SetHeight(1)
        row.line:SetTexture("Interface\\Buttons\\WHITE8X8")
    end)

    w.labWarbandBox, w.labWarbandTitle = createSection(-148, 300, "")
    w.labWarbandRows = CreateRows(w.labWarbandBox, LIST_ROWS, 30, function(row)
        row.name = Text(row, "GameFontHighlight", 12)
        row.name:SetPoint("TOPLEFT", 0, -2)
        row.value = Text(row, "GameFontHighlightSmall", 11)
        row.value:SetJustifyH("RIGHT")
        row.value:SetPoint("TOPRIGHT", 0, -3)
        row.bar = CreateBar(row)
        row.bar:SetPoint("TOPLEFT", 0, -20)
        row.bar:SetPoint("TOPRIGHT", 0, -20)
    end)

    w.delveBoxes = { w.keysBox, w.vaultBox, w.bountyBox, w.recentBox, w.warbandBox }
    w.labBoxes = { w.labCurrentBox, w.labBestBox, w.labWeekBox, w.labRecentBox, w.labWarbandBox }
    w.titles = {
        [w.keysBox] = w.keysTitle, [w.vaultBox] = w.vaultTitle, [w.bountyBox] = w.bountyTitle,
        [w.recentBox] = w.recentTitle, [w.warbandBox] = w.warbandTitle,
        [w.labCurrentBox] = w.labCurrentTitle, [w.labBestBox] = w.labBestTitle, [w.labWeekBox] = w.labWeekTitle,
        [w.labRecentBox] = w.labRecentTitle, [w.labWarbandBox] = w.labWarbandTitle,
    }
    for _, box in ipairs(w.delveBoxes) do box:Hide() end
    for _, box in ipairs(w.labBoxes) do box:Hide() end
end

function DP.GetBoxes()
    local boxes = {}
    for _, box in ipairs(w.delveBoxes or {}) do boxes[#boxes + 1] = box end
    for _, box in ipairs(w.labBoxes or {}) do boxes[#boxes + 1] = box end
    return boxes
end

DP.widgets = w

-- ---------------------------------------------------------------------------
-- Layout: three cards on top, a list (60%) and a warband column below.
-- ---------------------------------------------------------------------------

local function PlaceRows(rows, box, rowHeight, top)
    local usable = (box:GetHeight() or 0) - top - 8
    local fit = math.max(1, math.floor(usable / rowHeight))
    for i, row in ipairs(rows) do
        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", box, "TOPLEFT", 12, -top - (i - 1) * rowHeight)
        row:SetPoint("TOPRIGHT", box, "TOPRIGHT", -12, -top - (i - 1) * rowHeight)
        row.fits = i <= fit
    end
end

function DP.Layout(contentWidth, panelHeight, top)
    if not w.built then return end
    top = top or 42
    local colWidth = math.floor((contentWidth - 2 * GAP) / 3)
    local bottomTop = top + TOP_ROW_HEIGHT + GAP
    local bottomHeight = math.max(160, (panelHeight or 730) - bottomTop - 12)
    local listWidth = math.floor((contentWidth - GAP) * 0.6)
    local sideWidth = contentWidth - GAP - listWidth

    for _, set in ipairs({ w.delveBoxes, w.labBoxes }) do
        for i = 1, 3 do
            local box = set[i]
            box:ClearAllPoints()
            box:SetPoint("TOPLEFT", w.panel, "TOPLEFT", 12 + (i - 1) * (colWidth + GAP), -top)
            box:SetSize(colWidth, TOP_ROW_HEIGHT)
        end
        set[4]:ClearAllPoints()
        set[4]:SetPoint("TOPLEFT", w.panel, "TOPLEFT", 12, -bottomTop)
        set[4]:SetSize(listWidth, bottomHeight)
        set[5]:ClearAllPoints()
        set[5]:SetPoint("TOPLEFT", w.panel, "TOPLEFT", 12 + listWidth + GAP, -bottomTop)
        set[5]:SetSize(sideWidth, bottomHeight)
    end
    PlaceRows(w.recentRows, w.recentBox, ROW_HEIGHT, 30)
    PlaceRows(w.warbandRows, w.warbandBox, 30, 32)
    PlaceRows(w.labRecentRows, w.labRecentBox, LAB_ROW_HEIGHT, 30)
    PlaceRows(w.labWarbandRows, w.labWarbandBox, 30, 32)
end

-- ---------------------------------------------------------------------------
-- Data helpers
-- ---------------------------------------------------------------------------

local function CharacterRecords()
    local list = {}
    if type(LiteVaultDB) ~= "table" then return list end
    for charKey, data in pairs(LiteVaultDB) do
        local isChar = lv.IsLiteVaultCharacterRecord and lv.IsLiteVaultCharacterRecord(charKey, data)
        if isChar and (not data.region or not lv.REGION or data.region == lv.REGION) then
            list[#list + 1] = { key = charKey, data = data }
        end
    end
    return list
end

local function CurrencyAmount(data, name)
    local entry = type(data) == "table" and data.currencies and data.currencies[name]
    return (entry and tonumber(entry.amount)) or 0
end

-- World row: total progress, the threshold of the next locked slot (or the last one).
local function WorldVault(data)
    local delve = type(data) == "table" and data.vaultDetails and data.vaultDetails.delve
    local slots = (delve and delve.slotData) or {}
    local progress = (delve and tonumber(delve.progress)) or 0
    local nextThreshold
    for i = 1, 3 do
        local slot = slots[i]
        if slot and (slot.threshold or 0) > 0 and not slot.unlocked then
            nextThreshold = slot.threshold
            break
        end
    end
    local last = slots[3] and slots[3].threshold or 8
    return progress, nextThreshold, (last and last > 0) and last or 8, slots
end
DP.WorldVault = WorldVault

local function TierText(tier)
    if not tier then return T("LABEL_NOT_AVAILABLE", "--") end
    return string.format(T("LABEL_TIER_FMT", "Tier %d"), tier)
end

local function Divider(row, index, t)
    local c = t.buttonBg or t.backgroundAlt
    row.line:SetVertexColor(c[1], c[2], c[3], 1)
    row.line:SetShown(index > 1)
end

-- Flat cards one shade lighter than the window, no border, and small gray
-- uppercase labels.
local function StyleBoxes(boxes, t)
    for _, box in ipairs(boxes) do
        local title = w.titles[box]
        title:ClearAllPoints()
        box:SetBackdropColor(unpack(t.backgroundSolid or t.background))
        box:SetBackdropBorderColor(0, 0, 0, 0)
        title:SetPoint("TOPLEFT", 14, -12)
        title:SetFont(lv.LocaleFont(STANDARD_TEXT_FONT), 10, "")
        title:SetTextColor(unpack(t.textMuted or t.textSecondary))
    end
end

-- ---------------------------------------------------------------------------
-- Render
-- ---------------------------------------------------------------------------

local function TitleCase(fontString, text)
    fontString:SetText(lv.ModernLabel(text))
end

local function RenderDelves(t)
    local tracker = lv.DelveTracker
    local data = LiteVaultDB and lv.PLAYER_KEY and LiteVaultDB[lv.PLAYER_KEY]

    TitleCase(w.keysTitle, T("SECTION_COFFER_KEYS", "Coffer Keys"))
    w.keysValue:SetText(string.format(T("LABEL_DELVE_KEYS_FMT", "%d keys · %d shards"),
        CurrencyAmount(data, "Restored Coffer Key"), CurrencyAmount(data, "Coffer Key Shards")))
    local earned, cap = 0, 0
    if tracker then earned, cap = tracker.GetShardsThisWeek(data) end
    w.shardsLabel:SetText(Muted(T("LABEL_SHARDS_THIS_WEEK", "Shards this week")))
    w.shardsValue:SetText(cap > 0 and string.format("%d / %d", earned, cap) or tostring(earned))
    SetBar(w.shardsBar, cap > 0 and earned / cap or 0, t)

    TitleCase(w.vaultTitle, T("SECTION_VAULT_WORLD", "Great Vault · World"))
    local progress, nextThreshold, _, slots = WorldVault(data)
    for i, pill in ipairs(w.vaultPills) do
        local slot = slots[i] or {}
        if slot.unlocked then
            SetPill(pill, TierText(slot.highest and slot.highest > 0 and slot.highest or nil), true, t)
        else
            SetPill(pill, string.format("%d / %d", math.min(progress, slot.threshold or 0), slot.threshold or 0), false, t)
        end
    end
    if nextThreshold then
        w.vaultNote:SetText(Muted(string.format(T("TEXT_VAULT_NEXT_SLOT_FMT", "%d more to unlock the next slot"), nextThreshold - progress)))
    else
        w.vaultNote:SetText(Muted(T("TEXT_VAULT_ALL_SLOTS", "All slots unlocked")))
    end

    TitleCase(w.bountyTitle, T("SECTION_BOUNTIFUL_TODAY", "Bountiful Today"))
    local bountiful = tracker and tracker.GetBountiful()
    for i, line in ipairs(w.bountyLines) do
        if bountiful and bountiful[i] then
            line:SetText(bountiful[i])
            line:SetTextColor(unpack(t.textPrimary))
        elseif i == 1 then
            line:SetText(Muted(bountiful and T("TEXT_BOUNTIFUL_NONE", "No bountiful Delves today.")
                or T("TEXT_BOUNTIFUL_UNKNOWN", "Not checked yet today.")))
        else
            line:SetText("")
        end
    end

    TitleCase(w.recentTitle, T("SECTION_RECENT_DELVES", "Recent Delves"))
    local runs = tracker and tracker.GetRuns("delve", nil, LIST_ROWS) or {}
    for i, row in ipairs(w.recentRows) do
        local run = runs[i]
        if run and row.fits then
            row.name:SetText(ColoredName(run.charKey, run.class) .. "  " .. Muted(run.name or UNKNOWN))
            SetPill(row.tier, TierText(run.tier), false, t)
            row.tier.text:SetTextColor(unpack(GOLD))
            row.tier:Show()
            if run.inProgress then
                -- The Delve you are in: "In Progress" instead of a finish time.
                local status = tostring(T("STATUS_IN_PROGRESS", "In Progress")):gsub("^%[", ""):gsub("%]$", ""):gsub("%-", " ")
                row.time:SetText(status)
                row.time:SetTextColor(unpack(GOLD))
            else
                row.time:SetText(Muted(Duration(run.duration)))
            end
            Divider(row, i, t)
            row:Show()
        elseif i == 1 and row.fits then
            row.name:SetText(Muted(T("TEXT_NO_DELVES", "No Delves recorded yet.")))
            row.tier:Hide()
            row.time:SetText("")
            row.line:Hide()
            row:Show()
        else
            row:Hide()
        end
    end

    TitleCase(w.warbandTitle, T("SECTION_WARBAND_WORLD_VAULT", "Warband · World Vault"))
    local chars = CharacterRecords()
    for _, entry in ipairs(chars) do
        entry.progress, entry.next, entry.last = WorldVault(entry.data)
        entry.keys = CurrencyAmount(entry.data, "Restored Coffer Key")
    end
    table.sort(chars, function(a, b)
        if a.progress ~= b.progress then return a.progress > b.progress end
        if a.keys ~= b.keys then return a.keys > b.keys end
        return a.key < b.key
    end)
    for i, row in ipairs(w.warbandRows) do
        local entry = chars[i]
        if entry and row.fits then
            row.name:SetText(ColoredName(entry.key, entry.data.class))
            row.value:SetText(Muted(string.format(T("LABEL_VAULT_KEYS_FMT", "%d / %d · %d keys"),
                math.min(entry.progress, entry.last), entry.last, entry.keys)))
            row:Show()
            SetBar(row.bar, entry.progress / entry.last, t)
        else
            row:Hide()
        end
    end
end

local function RenderLabyrinths(t)
    local tracker = lv.DelveTracker

    TitleCase(w.labCurrentTitle, T("SECTION_CURRENT_RUN", "Current Run"))
    local current = tracker and tracker.GetCurrentRun()
    if current and current.kind == "labyrinth" then
        w.labCurrentValue:SetText(current.stepTitle or current.name or UNKNOWN)
        w.labCurrentSub:SetText(Muted(TierText(current.tier) .. lv.TextSeparator()
            .. string.format(T("LABEL_CHAMBERS_CLEARED_FMT", "%d chambers cleared"), current.chambers or 0)))
    else
        w.labCurrentValue:SetText(T("TEXT_NOT_IN_LABYRINTH", "Not in a Labyrinth"))
        w.labCurrentSub:SetText("")
    end

    TitleCase(w.labBestTitle, T("SECTION_BEST_RUN", "Best Run"))
    local best, bestByChar = nil, {}
    if tracker then best, bestByChar = tracker.GetLabyrinthBests() end
    if best then
        w.labBestValue:SetText(string.format(T("LABEL_CHAMBERS_FMT", "%d chambers"), best.chambers or 0))
        w.labBestSub:SetText(Muted(TierText(best.tier) .. lv.TextSeparator()) .. ColoredName(best.charKey, best.class))
    else
        w.labBestValue:SetText(T("LABEL_NOT_AVAILABLE", "--"))
        w.labBestSub:SetText(Muted(T("TEXT_NO_LABYRINTH_RUNS", "No Labyrinth runs recorded yet.")))
    end

    TitleCase(w.labWeekTitle, T("SECTION_THIS_WEEK", "This Week"))
    local weekRuns = tracker and tracker.GetWeekRuns("labyrinth") or {}
    local chambers = 0
    for _, run in ipairs(weekRuns) do chambers = chambers + (run.chambers or 0) end
    w.labWeekStats[1]:SetText(tostring(#weekRuns))
    w.labWeekStats[2]:SetText(tostring(chambers))
    w.labWeekLabels[1]:SetText(Muted(T("LABEL_RUNS", "Runs")))
    w.labWeekLabels[2]:SetText(Muted(T("LABEL_CHAMBERS", "Chambers")))

    TitleCase(w.labRecentTitle, T("SECTION_RECENT_RUNS", "Recent Runs"))
    local runs = tracker and tracker.GetRuns("labyrinth", nil, LIST_ROWS) or {}
    for i, row in ipairs(w.labRecentRows) do
        local run = runs[i]
        if run and row.fits then
            row.name:SetText(ColoredName(run.charKey, run.class) .. "  "
                .. Muted(string.format(T("LABEL_CHAMBERS_FMT", "%d chambers"), run.chambers or 0)))
            SetPill(row.tier, TierText(run.tier), false, t)
            row.tier.text:SetTextColor(unpack(GOLD))
            row.tier:Show()
            row.time:SetText(Muted(Duration(run.duration)))
            row.chambers:SetText(Muted(table.concat(run.chamberNames or {}, lv.TextSeparator())))
            Divider(row, i, t)
            row:Show()
        elseif i == 1 and row.fits then
            row.name:SetText(Muted(T("TEXT_NO_LABYRINTH_RUNS", "No Labyrinth runs recorded yet.")))
            row.tier:Hide()
            row.time:SetText("")
            row.chambers:SetText("")
            row.line:Hide()
            row:Show()
        else
            row:Hide()
        end
    end

    TitleCase(w.labWarbandTitle, T("SECTION_WARBAND_BEST_RUN", "Warband · Best Run"))
    local chars = CharacterRecords()
    local most = 0
    for _, entry in ipairs(chars) do
        entry.best = bestByChar[entry.key]
        most = math.max(most, entry.best and entry.best.chambers or 0)
    end
    table.sort(chars, function(a, b)
        local ac, bc = a.best and a.best.chambers or -1, b.best and b.best.chambers or -1
        if ac ~= bc then return ac > bc end
        return a.key < b.key
    end)
    for i, row in ipairs(w.labWarbandRows) do
        local entry = chars[i]
        if entry and row.fits then
            row.name:SetText(ColoredName(entry.key, entry.data.class))
            if entry.best then
                row.value:SetText(Muted(string.format(T("LABEL_CHAMBERS_FMT", "%d chambers"), entry.best.chambers or 0)
                    .. lv.TextSeparator() .. TierText(entry.best.tier)))
            else
                row.value:SetText(Muted(T("TEXT_NO_RUNS_YET", "No runs yet")))
            end
            row:Show()
            SetBar(row.bar, most > 0 and entry.best and (entry.best.chambers or 0) / most or 0, t)
        else
            row:Hide()
        end
    end
end

-- Shows the boxes of the given tab ("delves" or "labyrinths") and fills them;
-- any other tab hides both.
function DP.Update(tab, t)
    if not w.built then return end
    t = t or lv.GetTheme()
    local showDelves, showLabyrinths = tab == "delves", tab == "labyrinths"
    if not (InCombatLockdown and InCombatLockdown()) then
        for _, box in ipairs(w.delveBoxes) do box:SetShown(showDelves) end
        for _, box in ipairs(w.labBoxes) do box:SetShown(showLabyrinths) end
    end
    if showDelves then StyleBoxes(w.delveBoxes, t); RenderDelves(t) end
    if showLabyrinths then StyleBoxes(w.labBoxes, t); RenderLabyrinths(t) end
end
