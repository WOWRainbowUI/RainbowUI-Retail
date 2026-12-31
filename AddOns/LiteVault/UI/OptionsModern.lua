local addonName, lv = ...

-- Look of the Options tab. List.lua builds the option widgets (a title,
-- checkboxes with descriptions and a button per language); this file lays out
-- and styles them:
--   * the title with a gray subtitle, as on the other Modern tabs;
--   * flat cards in two columns: Language and Game on the left, Appearance and
--     Features on the right, each with a small gray uppercase title;
--   * every option is a full-width row (label, gray description) with an
--     on/off switch at the right; the whole row toggles it;
--   * every language is a pill, the current one gold.

lv.OptionsModern = lv.OptionsModern or {}
local M = lv.OptionsModern

local TOP = 58            -- under the title and subtitle
local GAP = 12            -- between cards and columns
local PAD = 16            -- inside a card
local CARD_TITLE = 36     -- card title band
local SWITCH_W, SWITCH_H = 34, 18
local PILL_H, PILL_GAP = 24, 8
local GOLD = { 1, 0.82, 0, 1 }
local DARK_ON_GOLD = { 0.23, 0.16, 0, 1 }

-- Row ids (from List.lua's optionRows) for each card, in order.
local SECTIONS = {
    { column = 1, titleKey = "TITLE_LANGUAGE_SELECT", fallback = "Language", language = true },
    { column = 1, titleKey = "SECTION_OPTIONS_GAME", fallback = "Game", rows = { "timePlayed", "volumeFog", "levelUpVoice", "levelUpScreenshot", "levelUpEmote" } },
    { column = 2, titleKey = "SECTION_OPTIONS_APPEARANCE", fallback = "Appearance",
        rows = { "calendarHighlights", "miniFolio", "clock24", "classArt" } },
    { column = 2, titleKey = "SECTION_OPTIONS_FEATURES", fallback = "Features",
        rows = { "bagViewing", "overlay", "teleports", "runestonePins" } },
}
M.SECTIONS = SECTIONS

local cards, dividers = {}, {}
M.cards = cards
local switches = {}       -- checkbox -> { track, knob }

local function T(key, fallback)
    local L = lv.L
    local value = L and L[key]
    if value == nil or value == key then return fallback or key end
    return value
end

-- ---------------------------------------------------------------------------
-- Placement and text helpers
-- ---------------------------------------------------------------------------

local function Place(region, ...)
    region:ClearAllPoints()
    region:SetPoint(...)
end

local function Size(region, width, height)
    region:SetSize(width, height)
end

local function Width(region, width)
    region:SetWidth(width)
end

-- Font objects keep WoW's per-language font families, so Chinese, Korean and
-- Russian always have their glyphs.
local function FontObject(fs, object)
    fs:SetFontObject(object)
end

local function Color(fs, color)
    fs:SetTextColor(color[1], color[2], color[3], color[4] or 1)
end

local function HitRect(button, l, r, t, b)
    if button.SetHitRectInsets then button:SetHitRectInsets(l, r, t, b) end
end

local function CheckTextures(cb)
    return { cb:GetNormalTexture(), cb:GetPushedTexture(), cb:GetHighlightTexture(),
        cb:GetCheckedTexture(), cb:GetDisabledCheckedTexture() }
end

local function Part(region)
    region:Hide()
    return region
end

-- ---------------------------------------------------------------------------
-- Switches and rows
-- ---------------------------------------------------------------------------

-- { track, knob } for an option's checkbox, once the layout has built it.
function M.GetSwitch(cb)
    return switches[cb]
end

function M.PaintSwitch(cb)
    local switch = switches[cb]
    if not switch then return end
    local t = lv.GetTheme()
    local on = cb:GetChecked() and true or false
    switch.track:Show()
    lv.SetCapsule(switch.track, on and GOLD or (t.buttonBg or t.backgroundAlt))
    lv.SetCapsule(switch.knob, on and DARK_ON_GOLD or (t.textSecondary or { 0.8, 0.8, 0.8, 1 }))
    switch.knob:ClearAllPoints()
    if on then
        switch.knob:SetPoint("RIGHT", switch.track, "RIGHT", -3, 0)
    else
        switch.knob:SetPoint("LEFT", switch.track, "LEFT", 3, 0)
    end
    local hover = t.buttonBgHover or t.buttonBg
    cb.lvRowHover:SetColorTexture(hover[1], hover[2], hover[3], 0.35)
    cb.lvRowHover:SetShown(cb.lvHovered and true or false)
end

local function EnsureSwitch(cb)
    if switches[cb] then return end
    local track = Part(CreateFrame("Frame", nil, cb))
    track:SetSize(SWITCH_W, SWITCH_H)
    local knob = CreateFrame("Frame", nil, track)
    knob:SetSize(SWITCH_H - 6, SWITCH_H - 6)
    switches[cb] = { track = track, knob = knob }

    local hover = Part(cb:CreateTexture(nil, "BACKGROUND"))
    hover:SetAllPoints(cb)
    cb.lvRowHover = hover

    -- Repaint whenever the box is ticked from code (OnShow refresh) or a click.
    hooksecurefunc(cb, "SetChecked", function(self) M.PaintSwitch(self) end)
    cb:HookScript("OnClick", function(self) M.PaintSwitch(self) end)
    cb:HookScript("OnEnter", function(self) self.lvHovered = true; M.PaintSwitch(self) end)
    cb:HookScript("OnLeave", function(self) self.lvHovered = false; M.PaintSwitch(self) end)
end

-- One option row at (x, y) in the scroll content; returns its height.
local function LayoutRow(row, content, x, y, width, t)
    local cb, desc = row.checkbox, row.desc
    EnsureSwitch(cb)
    local textWidth = width - PAD * 2 - SWITCH_W - 14
    local button = row.button -- optional, to the left of the switch
    if button then
        Size(button, math.ceil(button.text:GetStringWidth() or 0) + 20, 22)
        textWidth = textWidth - button:GetWidth() - 10
    end

    FontObject(cb.Text, "GameFontHighlight")
    Color(cb.Text, t.textPrimary)
    Place(cb.Text, "TOPLEFT", cb, "TOPLEFT", PAD, -12)
    Width(cb.Text, textWidth)
    FontObject(desc, "GameFontHighlightSmall")
    Color(desc, t.textMuted or t.textSecondary)
    Place(desc, "TOPLEFT", cb.Text, "BOTTOMLEFT", 0, -4)
    Width(desc, textWidth)

    local labelHeight = math.max(14, math.ceil(cb.Text:GetStringHeight() or 0))
    local descHeight = math.max(12, math.ceil(desc:GetStringHeight() or 0))
    local height = 12 + labelHeight + 4 + descHeight + 12

    Place(cb, "TOPLEFT", content, "TOPLEFT", x, y)
    Size(cb, width, height)
    HitRect(cb, 0, 0, 0, 0)
    for _, texture in ipairs(CheckTextures(cb)) do texture:SetAlpha(0) end

    local track = switches[cb].track
    track:ClearAllPoints()
    track:SetPoint("TOPRIGHT", cb, "TOPRIGHT", -PAD, -12)
    if button then
        Place(button, "RIGHT", track, "LEFT", -10, 0)
        lv.ApplyGhostButton(button)
    end
    M.PaintSwitch(cb)
    return height
end

-- ---------------------------------------------------------------------------
-- Language pills
-- ---------------------------------------------------------------------------

-- Style for one language button: a pill, gold for the current language.
function M.StyleLangButton(button, hovered)
    local t = lv.GetTheme()
    button:SetBackdropColor(0, 0, 0, 0)
    button:SetBackdropBorderColor(0, 0, 0, 0)
    local current = M.isCurrentLang and M.isCurrentLang(button.langCode)
    if current then
        lv.SetCapsule(button, GOLD)
        button.Text:SetTextColor(unpack(DARK_ON_GOLD))
    else
        lv.SetCapsule(button, hovered and (t.buttonBgHover or t.buttonBg) or (t.buttonBg or t.backgroundAlt))
        button.Text:SetTextColor(unpack(hovered and t.textPrimary or t.textSecondary))
    end
end

-- Pills flow left to right and wrap; returns the height they use.
local function LayoutLanguages(ctx, content, x, y, width)
    local left, cursorX, cursorY = x + PAD, x + PAD, y
    local right = x + width - PAD
    for _, button in ipairs(ctx.langButtons) do
        local pillWidth = math.ceil(button.Text:GetStringWidth() or 0) + 28
        if cursorX > left and cursorX + pillWidth > right then
            cursorX = left
            cursorY = cursorY - PILL_H - PILL_GAP
        end
        Place(button, "TOPLEFT", content, "TOPLEFT", cursorX, cursorY)
        Size(button, pillWidth, PILL_H)
        button:Show()
        M.StyleLangButton(button, false)
        cursorX = cursorX + pillWidth + PILL_GAP
    end
    return (y - cursorY) + PILL_H
end

-- ---------------------------------------------------------------------------
-- Layout
-- ---------------------------------------------------------------------------

local function Card(index, content)
    local card = cards[index]
    if not card then
        card = {
            bg = Part(content:CreateTexture(nil, "BACKGROUND")),
            title = Part(content:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")),
        }
        card.bg:SetTexture("Interface\\Buttons\\WHITE8X8")
        card.title:SetJustifyH("LEFT")
        cards[index] = card
    end
    return card
end

local function Divider(index, content)
    local line = dividers[index]
    if not line then
        line = Part(content:CreateTexture(nil, "BORDER"))
        line:SetTexture("Interface\\Buttons\\WHITE8X8")
        line:SetHeight(1)
        dividers[index] = line
    end
    return line
end

-- ctx (from List.lua): panel, title, scroll, content, rows (each with id,
-- checkbox, desc and maybe a button), langTitle, langButtons, isCurrentLang(code).
function M.Layout(ctx)
    M.langButtons = ctx.langButtons
    M.isCurrentLang = ctx.isCurrentLang
    local t = lv.GetTheme()
    local panel, content, scroll = ctx.panel, ctx.content, ctx.scroll

    if panel.SetBackdropColor then
        panel:SetBackdropColor(unpack(t.modernWindow or t.backgroundSolid or t.background))
    end

    -- Header: title and gray subtitle.
    FontObject(ctx.title, "GameFontNormalLarge")
    Color(ctx.title, t.textPrimary)
    Place(ctx.title, "TOPLEFT", panel, "TOPLEFT", 14, -12)
    if not M.subtitle then
        M.subtitle = Part(panel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"))
        M.subtitle:SetJustifyH("LEFT")
    end
    M.subtitle:ClearAllPoints()
    M.subtitle:SetPoint("TOPLEFT", ctx.title, "BOTTOMLEFT", 0, -4)
    M.subtitle:SetText(T("TEXT_OPTIONS_SUBTITLE", "Language, appearance and features"))
    M.subtitle:SetTextColor(unpack(t.textMuted or t.textSecondary))
    M.subtitle:Show()

    -- The scroll area fills the panel under the header.
    Place(scroll, "TOPLEFT", panel, "TOPLEFT", 12, -TOP)
    scroll:SetPoint("BOTTOMRIGHT", panel, "BOTTOMRIGHT", -12, 12)
    -- The panel's own width (the scroll frame's may not have resolved yet).
    local contentWidth = math.max(400, math.floor((panel:GetWidth() or 924) - 24))
    content:SetWidth(contentWidth)
    local columnWidth = math.floor((contentWidth - GAP) / 2)

    local rowsById = {}
    for _, row in ipairs(ctx.rows) do rowsById[row.id] = row end

    local columnY, dividerIndex
    local cardColor = t.backgroundSolid or t.backgroundAlt
    local lineColor = t.modernBorder or t.borderSubdued or t.borderPrimary
    -- Places every card, each at least minHeight tall; returns the tallest one's height.
    local function LayoutCards(minHeight)
        local tallest = 0
        columnY, dividerIndex = { 0, 0 }, 0
        for index, section in ipairs(SECTIONS) do
            local x = (section.column == 1) and 0 or (columnWidth + GAP)
            local top = columnY[section.column]
            local card = Card(index, content)

            -- The language card reuses List.lua's language title.
            local title = section.language and ctx.langTitle or card.title
            title:SetText(lv.ModernLabel(T(section.titleKey, section.fallback)))
            if section.language then
                FontObject(title, "GameFontNormalSmall")
                Color(title, t.textMuted or t.textSecondary)
                Place(title, "TOPLEFT", content, "TOPLEFT", x + PAD, top - 14)
            else
                title:SetTextColor(unpack(t.textMuted or t.textSecondary))
                title:ClearAllPoints()
                title:SetPoint("TOPLEFT", content, "TOPLEFT", x + PAD, top - 14)
                title:Show()
            end

            local y = top - CARD_TITLE
            if section.language then
                y = y - LayoutLanguages(ctx, content, x, y, columnWidth) - PAD
            else
                for i, id in ipairs(section.rows) do
                    local row = rowsById[id]
                    if row then
                        if i > 1 then
                            dividerIndex = dividerIndex + 1
                            local line = Divider(dividerIndex, content)
                            line:ClearAllPoints()
                            line:SetPoint("TOPLEFT", content, "TOPLEFT", x + PAD, y)
                            line:SetPoint("TOPRIGHT", content, "TOPLEFT", x + columnWidth - PAD, y)
                            line:SetColorTexture(lineColor[1], lineColor[2], lineColor[3], 0.6)
                            line:Show()
                        end
                        y = y - LayoutRow(row, content, x, y, columnWidth, t)
                    end
                end
                y = y - 4
            end

            tallest = math.max(tallest, top - y)
            y = math.min(y, top - minHeight)
            card.bg:ClearAllPoints()
            card.bg:SetPoint("TOPLEFT", content, "TOPLEFT", x, top)
            card.bg:SetSize(columnWidth, top - y)
            card.bg:SetColorTexture(cardColor[1], cardColor[2], cardColor[3], 1)
            card.bg:Show()
            columnY[section.column] = y - GAP
        end
        return tallest
    end
    local tallest = LayoutCards(0)
    -- Forever's four cards hold about the same, so they all get the same size.
    -- Retail's differ too much for that.
    if lv.IsForever then LayoutCards(tallest) end
    for i = dividerIndex + 1, #dividers do dividers[i]:Hide() end

    local height = math.max(scroll:GetHeight() or 0, -math.min(columnY[1], columnY[2]))
    content:SetHeight(height)
    scroll:SetVerticalScroll(math.min(scroll:GetVerticalScroll(), math.max(0, height - (scroll:GetHeight() or 0))))
end
