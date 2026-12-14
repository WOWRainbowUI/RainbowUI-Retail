--[[
    RGX-Framework - UI Layout Engine

    Algorithmic placement for option pages. Pure geometry only: this module
    never touches textures, fonts, or colors. Visual styling lives in
    libraries/design/design.lua and the section factory in controls.lua
    (UI:CreateSection). Layout and skin stay separate modules.

    Usage:
        local UI = RGX:GetUI()

        -- Flow layout: pack widgets top-down inside any host frame
        local flow = UI:CreateFlowLayout(host, { gap = 8 })
        flow:Add(label)
        flow:AddRow({ label, { child = btn, align = "right" } })
        flow:AddSpacer(6)
        local used = flow:Apply()   -- places children, returns used height

        -- Columns: consumer-proven split (edge to center to edge)
        -- Returns the content frame of each column (usable as a parent).
        local left, right = UI:CreateColumns(parent, 2, { gap = 8 })

        -- Cards: section visuals (Design) + attached flow + auto height
        local card = UI:CreateCard(parent, { title = "Section" })
        card.flow:AddRow({ { child = switch, align = "right" } })
        card:AutoHeight()
]]

local _, UI = ...
local RGX = _G.RGXFramework

if not RGX then
    error("RGX UI Layout: RGX-Framework not loaded")
    return
end

-- Constants kept in sync with UI:CreateSection content insets in controls.lua.
local TITLED_CONTENT_TOP = 42   -- Design:CreateSection content inset
local UNTITLED_CONTENT_TOP = 10
local CONTENT_BOTTOM = 12

local DEFAULT_GAP = 8
local MIN_ROW_HEIGHT = 12

-- Shared control-row alignment: one right inset for every reset control,
-- while the vertical center follows the actual track or dropdown trigger.
function UI:AnchorRowReset(row, reset, control, inset)
    local anchor = CreateFrame("Frame", nil, row)
    anchor:SetWidth(reset:GetWidth())
    anchor:SetPoint("TOP", control, "TOP")
    anchor:SetPoint("BOTTOM", control, "BOTTOM")
    anchor:SetPoint("RIGHT", row, "RIGHT", -(inset or 8), 0)
    reset:ClearAllPoints()
    reset:SetPoint("CENTER", anchor, "CENTER")
    return anchor
end

-- A centered group retains its alignment as its parent card changes width.
function UI:CreateButtonGroup(parent, labels, opts)
    opts = opts or {}
    local width, height, gap = opts.buttonWidth or 84, opts.height or 20, opts.gap or 8
    local group = CreateFrame("Frame", nil, parent)
    group:SetSize(#labels * width + math.max(0, #labels - 1) * gap, height)
    group:SetPoint("TOP", parent, "TOP", 0, opts.y or 0)
    group.buttons = {}
    for i, text in ipairs(labels) do
        local button = self:CreateButton(group, text, width, height)
        button:SetPoint("TOPLEFT", group, "TOPLEFT", (i - 1) * (width + gap), 0)
        group.buttons[i] = button
    end
    return group
end

-- Measure a child's natural size. FontStrings auto-size once their text is
-- set; frames report whatever SetSize gave them. Zero widths are treated as
-- "fill the row" candidates by the packing algorithm.
local function NaturalWidth(child)
    if child and child.GetWidth then
        local w = child:GetWidth()
        if type(w) == "number" and w > 0 then
            return w
        end
    end
    return nil
end

local function NaturalHeight(child, fallback)
    if child and child.GetHeight then
        local h = child:GetHeight()
        if type(h) == "number" and h > 0 then
            return h
        end
    end
    return fallback
end

local function Place(child, x, y, w)
    child:ClearAllPoints()
    if w then
        child:SetWidth(w)
    end
    child:SetPoint("TOPLEFT", x, y)
end

--[[============================================================================
    Flow layout
============================================================================]]

function UI:CreateFlowLayout(host, opts)
    opts = opts or {}
    local defaultGap = opts.gap or DEFAULT_GAP
    local gapY = opts.gapY or defaultGap
    local gapX = opts.gapX or defaultGap

    local entries = {} -- sequence of { kind = "row"|"spacer", ... }
    local layout

    local function Normalize(children)
        -- Accept a bare frame or an entry table { child = ..., align = ... }
        local out = {}
        for i = 1, #children do
            local e = children[i]
            if type(e) == "table" and e.child then
                out[#out + 1] = e
            else
                out[#out + 1] = { child = e }
            end
        end
        return out
    end

    layout = {
        -- Add one full-width row item. opts: align ("left"|"center"|"right"),
        -- width (fixed px), fill (bool: share remaining width).
        Add = function(_, child, itemOpts)
            entries[#entries + 1] = {
                kind = "row",
                children = { { child = child, align = (itemOpts or {}).align,
                    width = (itemOpts or {}).width, fill = (itemOpts or {}).fill } },
                opts = itemOpts or {},
            }
            return child
        end,

        -- Add one row of children packed left-to-right; entries tagged
        -- align = "right" are packed from the right edge instead.
        -- opts: gap (px between children), height (row height override).
        AddRow = function(_, children, rowOpts)
            rowOpts = rowOpts or {}
            entries[#entries + 1] = {
                kind = "row",
                children = Normalize(children or {}),
                opts = rowOpts,
            }
        end,

        AddSpacer = function(_, px)
            entries[#entries + 1] = { kind = "spacer", px = px or gapY }
        end,

        -- Pack and place everything. Returns the used content height.
        Apply = function()
            local avail = host:GetWidth()
            if not avail or avail <= 0 then
                avail = 0
            end
            local y = 0

            for _, entry in ipairs(entries) do
                if entry.kind == "spacer" then
                    y = y + entry.px
                else
                    local rowOpts = entry.opts
                    local gap = rowOpts.gap or gapX
                    local children = entry.children

                    -- Partition into left group and right group.
                    local leftGroup, rightGroup = {}, {}
                    for _, e in ipairs(children) do
                        if e.align == "right" then
                            rightGroup[#rightGroup + 1] = e
                        else
                            leftGroup[#leftGroup + 1] = e
                        end
                    end

                    -- Fixed widths first, then distribute the remainder
                    -- among fill entries (left group only).
                    local fixedTotal, rightTotal = 0, 0
                    local widths = {}
                    for _, e in ipairs(rightGroup) do
                        widths[e] = e.width or NaturalWidth(e.child) or 0
                        rightTotal = rightTotal + widths[e]
                    end
                    for _, e in ipairs(leftGroup) do
                        if e.width then
                            widths[e] = e.width
                            fixedTotal = fixedTotal + e.width
                        elseif e.fill then
                            -- counted below
                        else
                            local w = NaturalWidth(e.child)
                            if w then
                                widths[e] = w
                                fixedTotal = fixedTotal + w
                            end
                        end
                    end
                    local fillCount = 0
                    for _, e in ipairs(leftGroup) do
                        if not e.width and (e.fill or not NaturalWidth(e.child)) then
                            fillCount = fillCount + 1
                        end
                    end

                    local fillWidth = 0
                    if fillCount > 0 then
                        local room = avail - fixedTotal - rightTotal - gap * math.max(0, #children - 1)
                        fillWidth = math.max(0, room / fillCount)
                    end
                    -- Set allocated widths before measuring wrapped labels.
                    for _, e in ipairs(leftGroup) do
                        if not widths[e] then widths[e] = fillWidth end
                        if e.fill or e.width then
                            e.child:SetWidth(widths[e])
                        else
                            -- Wrappable children (FontStrings) wider than their
                            -- own available room are clamped and word-wrapped
                            -- instead of bleeding past the host edge. The
                            -- pre-clamp natural width is remembered so a later,
                            -- wider Apply restores the single-line form.
                            local contribution = widths[e]
                            local stored = e.child._rgxFlowNaturalWidth
                            if stored then widths[e] = stored end
                            local wrappable = type(e.child.SetWordWrap) == "function"
                            local ownRoom = avail - (fixedTotal - contribution) - rightTotal
                                - gap * math.max(0, #children - 1)
                            if wrappable and ownRoom > 0 and widths[e] > ownRoom then
                                e.child._rgxFlowNaturalWidth = stored or widths[e]
                                widths[e] = ownRoom
                                e.child:SetWordWrap(true)
                                e.child:SetWidth(ownRoom)
                            elseif stored and wrappable then
                                e.child:SetWidth(widths[e])
                            end
                        end
                    end

                    -- Row height.
                    local rowH = rowOpts.height
                    if not rowH then
                        rowH = MIN_ROW_HEIGHT
                        for _, e in ipairs(children) do
                            local h = NaturalHeight(e.child, MIN_ROW_HEIGHT)
                            if h > rowH then rowH = h end
                        end
                    end

                    -- Place the left group from the left edge.
                    local x = 0
                    for _, e in ipairs(leftGroup) do
                        local w = widths[e]
                        local h = NaturalHeight(e.child, MIN_ROW_HEIGHT)
                        local childY = y + (rowH - h) / 2
                        Place(e.child, x, -childY, (e.fill or e.width or not NaturalWidth(e.child)) and w or nil)
                        x = x + w + gap
                    end

                    -- Place the right group from the right edge.
                    local rx = avail
                    for i = #rightGroup, 1, -1 do
                        local e = rightGroup[i]
                        local w = widths[e]
                        rx = rx - w
                        local h = NaturalHeight(e.child, MIN_ROW_HEIGHT)
                        local childY = y + (rowH - h) / 2
                        Place(e.child, rx, -childY, e.width and w or nil)
                        rx = rx - gap
                    end

                    -- Single-item alignment for plain Add() rows.
                    if #children == 1 and children[1].align == "center" then
                        local e = children[1]
                        local w = widths[e]
                        local xOff = (avail - w) / 2
                        local h = NaturalHeight(e.child, MIN_ROW_HEIGHT)
                        Place(e.child, xOff, -(y + (rowH - h) / 2),
                            (e.fill or e.width or not NaturalWidth(e.child)) and w or nil)
                    end

                    y = y + rowH + gapY
                end
            end

            -- No trailing gap after the final row.
            local used = y - (entries[#entries] and (entries[#entries].kind == "row" and gapY or 0) or 0)
            return math.max(0, used)
        end,
    }

    return layout
end

--[[============================================================================
    Pill tabs

    Sub-category navigation: a row of rounded chip buttons, one selected at a
    time. Visuals come from Design (rounded panel, primary accent, text and
    subtext roles), so the chips follow the active theme and per-addon brand
    colours and repaint on a theme change. Use on its own, or hand `tabs`
    labels to CreatePager to page with chips instead of Prev/Next.

        local bar = UI:CreatePillTabs(host, {
            items = { "Combat", "Alerts", "Music" },
            onSelect = function(index) ... end,
        })
        bar:SetSelected(2)
============================================================================]]

function UI:CreatePillTabs(parent, opts)
    opts = opts or {}
    local items = opts.items or {}
    local height = opts.height or 22
    local gap = opts.gap or 6
    local padX = opts.padX or 12
    local align = opts.align or "left"
    local onSelect = opts.onSelect
    local D = RGX:GetDesign()
    local selected = opts.selected or 1

    local bar = CreateFrame("Frame", nil, parent)
    bar:SetHeight(height)
    bar:SetWidth(opts.width or 10)

    local buttons = {}

    local function ItemLabel(item)
        if type(item) == "table" then
            return item.label or item.text or ""
        end
        return tostring(item)
    end

    local function Blend(from, to, amount)
        return {
            from[1] + (to[1] - from[1]) * amount,
            from[2] + (to[2] - from[2]) * amount,
            from[3] + (to[3] - from[3]) * amount,
        }
    end

    local function Paint()
        local surface = D:GetColor("surface") or { 0.1, 0.1, 0.13 }
        local primary = D:GetColor("primary") or { 0, 0.9, 1 }
        local ring = D:GetColor("border") or D:GetColor("ring") or { 0.2, 0.2, 0.26 }
        local tr, tg, tb = D:Unpack("text")
        local sr, sg, sb = D:Unpack("subtext")
        for index, button in ipairs(buttons) do
            local active = index == selected
            local hover = button._hover and not active
            if active then
                button:SetPanelColor(Blend(surface, primary, 0.22), primary, 1)
                button.label:SetTextColor(D:Unpack("primary"))
            elseif hover then
                button:SetPanelColor(Blend(surface, primary, 0.10), primary, 1)
                button.label:SetTextColor(tr, tg, tb)
            else
                button:SetPanelColor(surface, ring, 1)
                button.label:SetTextColor(sr, sg, sb)
            end
        end
    end

    local previous
    for index, item in ipairs(items) do
        local button = CreateFrame("Button", nil, bar)
        button:SetHeight(height)
        local label = button:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        label:SetPoint("CENTER", 0, 0)
        label:SetText(ItemLabel(item))
        local textWidth = label.GetUnboundedStringWidth and label:GetUnboundedStringWidth() or label:GetStringWidth()
        button:SetWidth(math.ceil(textWidth or 40) + padX * 2)
        button.label = label
        button.index = index
        D:ApplyPanel(button, { radius = math.floor(height / 2), color = "surface", borderColor = "border" })

        if previous then
            button:SetPoint("TOPLEFT", previous, "TOPRIGHT", gap, 0)
        else
            button:SetPoint("TOPLEFT", bar, "TOPLEFT", 0, 0)
        end
        previous = button
        button:SetScript("OnEnter", function()
            button._hover = true
            Paint()
        end)
        button:SetScript("OnLeave", function()
            button._hover = false
            Paint()
        end)
        button:SetScript("OnClick", function()
            bar:SetSelected(index)
            if onSelect then
                onSelect(index)
            end
        end)
        buttons[index] = button
    end

    -- Centering only moves the first chip: the rest are anchored to it, so the
    -- whole row slides as one. Recomputed when the bar is resized.
    local function Layout()
        local first = buttons[1]
        if not first then return end
        local x = 0
        if align == "center" then
            local total = -gap
            for _, button in ipairs(buttons) do
                total = total + (button:GetWidth() or 0) + gap
            end
            local width = bar:GetWidth() or 0
            if width > total then
                x = math.floor((width - total) / 2)
            end
        end
        first:ClearAllPoints()
        first:SetPoint("TOPLEFT", bar, "TOPLEFT", x, 0)
    end
    bar:HookScript("OnSizeChanged", Layout)
    bar.Layout = Layout

    bar.buttons = buttons
    function bar:SetSelected(index)
        selected = math.min(math.max(1, index or 1), math.max(1, #buttons))
        Paint()
    end
    function bar:GetSelected()
        return selected
    end
    bar.Refresh = Paint

    if D and type(D.OnThemeChanged) == "function" then
        D:OnThemeChanged(Paint)
    end

    Layout()
    Paint()
    return bar
end

--[[============================================================================
    Pager

    Consumer-style tab content paging: a "Page X of Y" label with Prev/Next
    buttons anchored top-right of the host, and N full-size page frames of
    which only the active one is shown. Single-page pagers hide the chrome
    entirely. Passing `tabs` (one label per page) replaces the Prev/Next
    chrome with a pill-tab row along the top-left of the host; SetPage keeps
    the chips in sync either way. Visuals come from Design (buttons/labels);
    this module owns only the paging algorithm.
============================================================================]]

function UI:CreatePager(parent, opts)
    opts = opts or {}
    local format = string.format
    local pageCount = math.max(1, opts.pages or 1)
    local startPage = math.min(math.max(1, opts.startPage or 1), pageCount)
    local onPageChanged = opts.onPageChanged
    local buttonWidth = opts.buttonWidth or 56
    local buttonHeight = opts.buttonHeight or 20
    local D = RGX:GetDesign()
    local useTabs = type(opts.tabs) == "table" and pageCount > 1
    -- An external tab host owns the chip row's position in the consumer's own
    -- layout, so the pager reserves no vertical space for navigation.
    local externalTabs = useTabs and opts.tabHost ~= nil

    local navHeight = useTabs and ((opts.tabHeight or 22) + 8) or (buttonHeight + 8)
    local topOffset = (pageCount > 1 and not externalTabs) and -navHeight or 0

    local frames = {}
    for i = 1, pageCount do
        local f = CreateFrame("Frame", nil, parent)
        f:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, topOffset)
        f:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", 0, 0)
        f:Hide()
        frames[i] = f
    end

    local pager

    local nav = CreateFrame("Frame", nil, parent)
    nav:SetHeight(buttonHeight)
    nav:SetWidth(buttonWidth * 2 + 8 + 110)
    nav:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -8, -4)

    local nextBtn = UI:CreateButton(nav, "Next", buttonWidth, buttonHeight)
    nextBtn:SetPoint("TOPRIGHT", nav, "TOPRIGHT", 0, 0)
    local prevBtn = UI:CreateButton(nav, "Prev", buttonWidth, buttonHeight)
    prevBtn:SetPoint("TOPRIGHT", nextBtn, "TOPLEFT", -8, 0)

    local label = nav:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    label:SetPoint("RIGHT", prevBtn, "LEFT", -10, 0)
    label:SetJustifyH("RIGHT")
    label:SetTextColor(D:Unpack("subtext"))

    -- Pill-tab navigation: the chips replace the Prev/Next row entirely but
    -- drive the same SetPage path, so page callbacks behave identically.
    local pillTabs
    if useTabs then
        pillTabs = UI:CreatePillTabs(externalTabs and opts.tabHost or parent, {
            items = opts.tabs,
            height = opts.tabHeight or 22,
            align = opts.tabAlign,
            onSelect = function(index) pager:SetPage(index) end,
        })
        if externalTabs then
            pillTabs:SetPoint("TOPLEFT", opts.tabHost, "TOPLEFT", 0, 0)
            pillTabs:SetPoint("TOPRIGHT", opts.tabHost, "TOPRIGHT", 0, 0)
        else
            pillTabs:SetPoint("TOPLEFT", parent, "TOPLEFT", 8, -4)
            pillTabs:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -8, -4)
        end
        nav:Hide()
    end

    local function UpdateNav()
        if pillTabs then
            pillTabs:SetSelected(pager.page)
        end
        label:SetText(format("Page %d of %d", pager.page, pageCount))
        local tr, tg, tb = D:Unpack("text")
        local sr, sg, sb = D:Unpack("subtext")
        if pager.page > 1 then
            prevBtn:Enable()
            if prevBtn.label then prevBtn.label:SetTextColor(tr, tg, tb) end
        else
            prevBtn:Disable()
            if prevBtn.label then prevBtn.label:SetTextColor(sr, sg, sb) end
        end
        if pager.page < pageCount then
            nextBtn:Enable()
            if nextBtn.label then nextBtn.label:SetTextColor(tr, tg, tb) end
        else
            nextBtn:Disable()
            if nextBtn.label then nextBtn.label:SetTextColor(sr, sg, sb) end
        end
    end

    pager = {
        frames = frames,
        nav = nav,
        label = label,
        prevBtn = prevBtn,
        nextBtn = nextBtn,
        pillTabs = pillTabs,
        page = startPage,
        pageCount = pageCount,
        SetPage = function(self, n)
            n = math.min(math.max(1, n or self.page), pageCount)
            local changed = n ~= self.page
            -- A color popup belongs to the page that opened it.
            RGX:DismissColorPicker()
            self.page = n
            for i = 1, pageCount do
                frames[i]:SetShown(i == n)
            end
            UpdateNav()
            if changed and onPageChanged then
                onPageChanged(n)
            end
        end,
        Next = function(self) self:SetPage(self.page + 1) end,
        Prev = function(self) self:SetPage(self.page - 1) end,
        GetPage = function(self) return self.page end,
    }

    prevBtn:SetScript("OnClick", function() pager:Prev() end)
    nextBtn:SetScript("OnClick", function() pager:Next() end)

    if pageCount <= 1 then
        nav:Hide()
    end

    for i = 1, pageCount do
        frames[i]:SetShown(i == startPage)
    end
    UpdateNav()
    if onPageChanged then
        onPageChanged(startPage)
    end

    return pager
end

--[[============================================================================
    Card

    A titled or untitled section (visuals from UI:CreateSection / Design)
    with an attached flow layout and algorithmic auto height.
============================================================================]]

function UI:CreateCard(parent, opts)
    opts = opts or {}
    local card = UI:CreateSection(parent, {
        title = opts.title or "",
        icon = opts.icon,
        height = opts.height or 120,
    })

    -- Fill the parent width immediately so flow measurement (fill children,
    -- AutoHeight) sees the real available width. A parent flow's Apply()
    -- re-anchors cards it manages, overriding these anchors.
    card:ClearAllPoints()
    card:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, 0)
    card:SetPoint("TOPRIGHT", parent, "TOPRIGHT", 0, 0)

    -- Module switch: opts.switch = { storage, key, default, onChange } puts an on/off switch in the card header.
    -- It turns the whole card's options on or off at once: off dims the card and stops its rows taking clicks.
    if type(opts.switch) == "table" and card.headerBand then
        local cfg = opts.switch
        local store = type(cfg.storage) == "table" and cfg.storage or {}
        local function apply(on)
            on = on and true or false
            card.moduleEnabled = on
            if card.content.SetAlpha then card.content:SetAlpha(on and 1 or 0.45) end
            if card.blocker then if on then card.blocker:Hide() else card.blocker:Show() end end
        end
        card.blocker = CreateFrame("Frame", nil, card.content)
        card.blocker:SetAllPoints(card.content)
        card.blocker:SetFrameLevel((card.content:GetFrameLevel() or 1) + 40)
        card.blocker:EnableMouse(true)
        card.moduleSwitch = UI:CreateSwitch(card.headerBand, {
            label = "",
            storage = store, key = cfg.key, default = cfg.default,
            onChange = function(value)
                apply(value)
                if type(cfg.onChange) == "function" then cfg.onChange(value) end
            end,
        })
        card.moduleSwitch:SetSize(84, 20)
        card.moduleSwitch:SetPoint("RIGHT", card.headerBand, "RIGHT", -8, 0)
        local initial = store[cfg.key]
        if initial == nil then initial = cfg.default end
        apply(initial ~= false)
        function card:SetModuleEnabled(on)
            store[cfg.key] = on and true or false
            if card.moduleSwitch.Refresh then card.moduleSwitch:Refresh() end
            apply(on)
        end
    end

    card.flows = {}
    if opts.columns then
        assert(opts.columns == 1 or opts.columns == 2, "RGX UI: cards support one or two columns")
        -- columnWidth pins the block instead of sharing the card evenly, so a
        -- page that needs one fixed column size (the debug scopes) keeps the
        -- same centred geometry at every panel width.
        card.columns = { UI:CreateColumns(card.content, opts.columns, {
            gap = opts.columnGap or DEFAULT_GAP, card = false, colWidth = opts.columnWidth,
        }) }
        for i, column in ipairs(card.columns) do
            card.flows[i] = UI:CreateFlowLayout(column, { gap = opts.gap or DEFAULT_GAP })
        end
    else
        card.flows[1] = UI:CreateFlowLayout(card.content, { gap = opts.gap or DEFAULT_GAP })
    end
    card.flow = card.flows[1]

    -- Resize the card to exactly fit its flow content. Call after all
    -- flow:Add/AddRow calls. Extra px can be appended via the argument.
    card.AutoHeight = function(first, extra)
        -- Normal method calls pass the card first. Keep the original dot-call
        -- form available to consumers that already use AutoHeight(extra).
        if first ~= card then extra = first end
        if card._heightUpdating then return card end
        card._heightUpdating = true
        card._heightExtra = extra or 0
        local ok, err = pcall(function()
            local used = 0
            for _, flow in ipairs(card.flows) do used = math.max(used, flow:Apply()) end
            local top = card.headerBand and TITLED_CONTENT_TOP or UNTITLED_CONTENT_TOP
            card:SetHeight(top + used + CONTENT_BOTTOM + (extra or 0))
            card._contentWidth = card.content:GetWidth()
        end)
        card._heightUpdating = nil
        if not ok then error(err, 0) end
        return card
    end
    card.content:HookScript("OnSizeChanged", function()
        if card._heightExtra ~= nil and card.content:GetWidth() ~= card._contentWidth then
            card:AutoHeight(card._heightExtra)
        end
    end)
    card:HookScript("OnShow", function()
        if card._heightExtra ~= nil then card:AutoHeight(card._heightExtra) end
    end)

    return card
end
