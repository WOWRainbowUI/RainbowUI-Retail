--=====================================================================================
-- RGX-Framework | Options Panel Builder
-- Gives any addon a fully styled, tabbed options window in ~10 lines.
--
-- Usage:
--   local panel = RGX:GetUI():CreateOptionsPanel({
--       addonName = "MyAddon",      -- TOC addon name (for GetAddOnMetadata)
--       title     = "My Addon",     -- header title (color codes OK)
--       subtitle  = "Does cool stuff",
--       icon      = "Interface\\AddOns\\MyAddon\\icon.tga",
--       version   = nil,            -- auto-read from TOC if nil
--       author    = "Me",
--       website   = "https://realmgx.com",
--       closeButton = true,         -- standard window close button (hidden when embedded in Settings)
--       maxPerRow = 6,              -- tabs per row before wrapping
--       tabs = {
--           { text = "General", icon = "Interface\\Icons\\...", content = function(frame) ... end },
--           { text = "Sounds",  icon = "Interface\\Icons\\...", content = function(frame) ... end },
--       },
--   })
--
--   panel:Open()
--   panel:SelectTab(1)
--   panel:SelectTabByName("Sounds")
--   panel:InvalidateAllTabs()
--   panel:Refresh()
--=====================================================================================

local addonName, RGX = ...

-- This file extends the existing RGXUI module registered in controls.lua.
-- It waits until UI is available via the module system.
-- GetUI/GetDesign read _G directly: options.lua patches RGXUI after the module
-- registers itself, so RGX:GetUI() / RGX:GetDesign() are equivalent but the
-- _G read makes the bootstrap dependency explicit and avoids a forward reference.

local function GetUI()
    return _G.RGXUI
end

local UI = _G.RGXUI

local function GetDesign()
    return _G.RGXDesign
end

-- Apply the framework default font (Blizzard-compatible) to panel header text
local function ApplyDefaultFont(fs)
    local Fonts = _G.RGXFonts
    if not (Fonts and type(Fonts.Apply) == "function" and type(Fonts.GetDefault) == "function") then return end
    if not (fs and fs.GetFont) then return end
    local _, size, flags = fs:GetFont()
    pcall(Fonts.Apply, Fonts, fs, Fonts:GetDefault(), size, flags)
end

-- ── Layout constants ──────────────────────────────────────────────────────────

local TAB_W = 94
local TAB_H        = 22
local TAB_SPACING  = 6
local TAB_ROW_PAD  = 8
local CONTENT_PAD_CLIENT_ART = 14   -- extra clearance for the game's framed content artwork
local TAB_ROW_GAP  = 3
local TAB_AREA_GAP = 2
local HEADER_H     = 64

-- ── TOC metadata helper ───────────────────────────────────────────────────────

local function GetMeta(name, key)
    if C_AddOns and C_AddOns.GetAddOnMetadata then
        local ok, v = pcall(C_AddOns.GetAddOnMetadata, name, key)
        return ok and v or nil
    elseif GetAddOnMetadata then
        local ok, v = pcall(GetAddOnMetadata, name, key)
        return ok and v or nil
    end
end

-- ── Tab row math ──────────────────────────────────────────────────────────────

local function GetRowCount(tabs, maxPerRow)
    return math.ceil(#tabs / maxPerRow)
end

local function GetTabContainerHeight(rowCount)
    return TAB_ROW_PAD
        + rowCount * TAB_H
        + (rowCount - 1) * TAB_ROW_GAP
        + TAB_ROW_PAD
end

-- ── Create a single tab button ────────────────────────────────────────────────

local function GetTabPrimary(panelRef, D)
    local theme = panelRef.theme
    if type(theme) == "table" then
        local c = theme.primary or theme.highlight or theme.highlightColor or theme.themeColor
        if type(c) == "table" and type(c[1]) == "number" then
            return c[1], c[2] or 1, c[3] or 1
        end
    end
    return D:Unpack('primary')
end

local function GetTabAccent(panelRef, D)
    local theme = panelRef.theme
    if type(theme) == "table" then
        local c = theme.accent or theme.secondary or theme.secondaryHighlight
        if type(c) == "table" and type(c[1]) == "number" then
            return c[1], c[2] or 1, c[3] or 1
        end
    end
    return D:Unpack('accent')
end

-- Panel chrome (outer container, header, tab content). Styles that shape their header bands (Material
-- Round's rounded panels, Forever's and Classic's client frames) draw these boxes with the same panel
-- primitive as the cards, so the page header and content area match the cards inside them. The framework
-- style keeps its flat square backdrop.
local SQUARE_BOX = {
    bgFile   = "Interface\\Tooltips\\UI-Tooltip-Background",
    edgeFile = "Interface\\Buttons\\WHITE8x8",
    tile = true, tileSize = 16, edgeSize = 1,
    insets = {left=1, right=1, top=1, bottom=1},
}

local function UsesShapedChrome(D)
    return D and type(D.ApplyPanel) == "function"
        and (D.styleOptions or {}).headerStyle == "rounded"
end

local function StyleChromeBoxInner(frame, D, colorKey, borderKey, fillOnly)
    if fillOnly and UsesShapedChrome(D) and type(D.UsesClientArt) == "function" and D:UsesClientArt() then
        -- The game's frames: the settings window already frames the page (the outer frame), so the outer box
        -- is a plain fill; the header and the tab content area are inner (inset) frames, the cards sit inside.
        -- The fill is reused across restyles: one texture per frame, recoloured in place.
        local fill = frame._rgxClientFill
        if not fill then
            fill = frame:CreateTexture(nil, "BACKGROUND", nil, -8)
            fill:SetAllPoints(frame)
            frame._rgxClientFill = fill
        end
        local r, g, b = D:Unpack(colorKey)
        fill:SetColorTexture(r, g, b, 0.95)
        fill:Show()
        frame._rgxShapedChrome = true
        return
    end
    if UsesShapedChrome(D) then
        D:ApplyPanel(frame, { role = "card", color = colorKey, borderColor = borderKey or "border",
            bgAlpha = 0.95, radius = 8, line = false })
        frame._rgxShapedChrome = true
        return
    end
    -- Route square chrome through the same pixel-snapped backdrop path as shaped panels and buttons, so a
    -- card at a fractional position cannot lose an edge between physical pixels (#74).
    if type(D.HidePanelChrome) == "function" then D:HidePanelChrome(frame) end
    if type(D.SetPixelBackdrop) == "function" then
        D:SetPixelBackdrop(frame, SQUARE_BOX)
    else
        frame:SetBackdrop(SQUARE_BOX)
    end
    local r, g, b = D:Unpack(colorKey)
    frame:SetBackdropColor(r, g, b, 0.95)
    frame:SetBackdropBorderColor(D:Unpack(borderKey or "border"))
end

-- Everything the chrome adds to a frame (textures, the client-frame child, backdrop pieces) is remembered so a
-- theme change can take it off again and draw the new style, and so clearing a tab's content keeps it.
local function Snapshot(frame)
    local set = {}
    for _, r in ipairs({ frame:GetRegions() }) do set[r] = true end
    for _, c in ipairs({ frame:GetChildren() }) do set[c] = true end
    return set
end

local function StyleChromeBox(frame, D, colorKey, borderKey, fillOnly)
    frame._rgxChromeSpec = { colorKey, borderKey, fillOnly }
    local before = Snapshot(frame)
    StyleChromeBoxInner(frame, D, colorKey, borderKey, fillOnly)
    local added = {}
    for _, r in ipairs({ frame:GetRegions() }) do if not before[r] then added[r] = true end end
    for _, c in ipairs({ frame:GetChildren() }) do if not before[c] then added[c] = true end end
    frame._rgxChromeSet = added
end

local function ClearChrome(frame)
    for obj in pairs(frame._rgxChromeSet or {}) do
        if obj.Hide then obj:Hide() end
    end
    frame._rgxChromeSet = nil
    if frame._rgxClientFill then frame._rgxClientFill:Hide() end
    if frame.SetBackdrop and frame.backdropInfo then frame:SetBackdrop(nil) end
    frame._panelBorder, frame._panelFill, frame._panelLine, frame._blizzardFrame = nil, nil, nil, nil
    frame._rgxShapedChrome = nil
end

-- Redraw a chrome box in the style and theme active now (call inside the panel's theme scope).
local function RestyleChromeBox(frame, D)
    local spec = frame._rgxChromeSpec
    if not spec then return end
    ClearChrome(frame)
    StyleChromeBox(frame, D, spec[1], spec[2], spec[3])
end

-- The header line stays primary unless the panel theme opts in with
-- accentHeader: existing consumers keep the chrome they already had.
local function GetHeaderLineColor(panelRef, D)
    local theme = panelRef.theme
    if type(theme) == "table" and theme.accentHeader then
        return GetTabAccent(panelRef, D)
    end
    return GetTabPrimary(panelRef, D)
end

-- The tab look of the active style on a button: the client's tab art (WoW Classic / WoW Forever), a rounded chip
-- (RGX Material Round) or the flat tab (RGX Framework). Sets btn.bg / btn.border (colour targets) and, for the
-- client art, btn._clientTab(active). Shared by the options panel tabs and UI:SkinTab.
local function SkinTabButton(btn, D)
    local sr, sg, sb = D:Unpack("surface")
    local bg, border
    local clientTab
    if D.UsesClientArt and D:UsesClientArt() then
        -- WoW Classic / WoW Forever: the client's own tab art (left cap, centre, right cap), swapped to the
        -- active-tab art when selected. A client without the atlases falls through to the flat tab below.
        local pieces = {}
        for i, part in ipairs({ "left", "center", "right" }) do
            local tex = btn:CreateTexture(nil, "BACKGROUND")
            pieces[i] = tex
        end
        -- The game's options window uses top-facing tabs (Options_Tab_*). Clients without them fall back to
        -- the frame tabs, which hang downward, flipped so they face up like the panel's tab row.
        local function flip(tex)
            if not (tex.GetTexCoord and tex.SetTexCoord) then return end
            local ulx, uly, llx, lly, urx = tex:GetTexCoord()
            if type(ulx) == "number" and type(lly) == "number" and type(urx) == "number" then
                tex:SetTexCoord(ulx, urx, lly, uly)
            end
        end
        local function paint(active)
            local opt = active and "Options_Tab_Active_" or "Options_Tab_"
            if D:SetAtlasOr(pieces[1], opt .. "Left", nil, true)
                and D:SetAtlasOr(pieces[2], opt .. "Middle", nil, true)
                and D:SetAtlasOr(pieces[3], opt .. "Right", nil, true) then
                return true
            end
            local stem = active and "uiframe-activetab-" or "uiframe-tab-"
            local okL = D:SetAtlasOr(pieces[1], stem .. "left", nil, true)
            local okC = D:SetAtlasOr(pieces[2], "_" .. stem .. "center", nil, true)
            local okR = D:SetAtlasOr(pieces[3], stem .. "right", nil, true)
            if okL and okC and okR then
                for _, tex in ipairs(pieces) do flip(tex) end
                return true
            end
            return false
        end
        if paint(false) then
            -- The art fills the tab exactly: the caps keep their own width, the centre stretches between them.
            pieces[1]:SetPoint("TOPLEFT", btn, "TOPLEFT", 0, 0)
            pieces[1]:SetPoint("BOTTOMLEFT", btn, "BOTTOMLEFT", 0, 0)
            pieces[3]:SetPoint("TOPRIGHT", btn, "TOPRIGHT", 0, 0)
            pieces[3]:SetPoint("BOTTOMRIGHT", btn, "BOTTOMRIGHT", 0, 0)
            pieces[2]:SetPoint("TOPLEFT", pieces[1], "TOPRIGHT", 0, 0)
            pieces[2]:SetPoint("BOTTOMRIGHT", pieces[3], "BOTTOMLEFT", 0, 0)
            if pieces[2].SetHorizTile then pieces[2]:SetHorizTile(false) end
            clientTab = paint
            bg = { SetColorTexture = function() end }
            border = { SetBackdropBorderColor = function() end }
        else
            for _, tex in ipairs(pieces) do if tex.Hide then tex:Hide() end end
        end
    end
    if clientTab then
        btn._clientTab = clientTab
    elseif D.IsRoundedControls and D:IsRoundedControls() then
        -- "RGX Material Round": rounded tab chips, lit with the panel's primary colour like the buttons.
        local shape, paint = D:CreateRoundedShape(btn, { radius = 6, color = "surface", borderColor = "border" })
        bg = { SetColorTexture = function(_, r, g, b, a) paint.fill(r, g, b, a or 1) end }
        border = { SetBackdropBorderColor = function(_, r, g, b) paint.ring(r, g, b) end }
        btn.shape = shape
        bg:SetColorTexture(sr, sg, sb, 0.90)
        border:SetBackdropBorderColor(D:Unpack("border"))
    else
        bg = btn:CreateTexture(nil, "BACKGROUND")
        bg:SetAllPoints()
        bg:SetColorTexture(sr, sg, sb, 0.90)

        border = CreateFrame("Frame", nil, btn, "BackdropTemplate")
        border:SetAllPoints()
        border:SetBackdrop({ edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
        border:SetBackdropBorderColor(D:Unpack("border"))
    end
    btn.bg = bg
    btn.border = border
    return btn
end

local function CreateTabButton(parent, text, tabIndex, row, col, panelRef, icon, addonKey)
    local D = GetDesign()
    local sr, sg, sb = D:Unpack("surface")
    local frameName = "RGXTab_" .. addonKey .. "_" .. tabIndex
    local btn = CreateFrame("Button", frameName, parent)
    btn:SetSize(TAB_W, TAB_H)
    btn.tabIndex = tabIndex
    btn.tabRow   = row
    btn.tabCol   = col
    -- Positioning is handled externally by RepositionTabs for dynamic centering.

    SkinTabButton(btn, D)

    local btnText = btn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    ApplyDefaultFont(btnText)
    if icon then
        local iconTex = btn:CreateTexture(nil, "ARTWORK")
        iconTex:SetSize(14, 14)
        iconTex:SetPoint("LEFT", 8, 0)
        iconTex:SetTexture(icon)
        btn.iconTex = iconTex
        btnText:SetPoint("LEFT", iconTex, "RIGHT", 4, 0)
        btnText:SetPoint("RIGHT", -4, 0)
        btnText:SetJustifyH("LEFT")
    else
        btnText:SetPoint("CENTER", 0, 0)
    end
    btnText:SetText(text)
    btnText:SetTextColor(D:Unpack("subtext"))
    btn.text = btnText

    btn:SetScript("OnClick", function()
        panelRef:SelectTab(tabIndex)
    end)

    btn:SetScript("OnEnter", function(self)
        if not self.isActive then
            local D = GetDesign()
            local pr, pg, pb = GetTabPrimary(panelRef, D)
            self.border:SetBackdropBorderColor(pr, pg, pb)
            self.text:SetTextColor(pr, pg, pb)
        end
    end)
    btn:SetScript("OnLeave", function(self)
        if not self.isActive then
            local D = GetDesign()
            self.border:SetBackdropBorderColor(D:Unpack("border"))
            self.text:SetTextColor(D:Unpack("subtext"))
        end
    end)

    function btn:SetActive(active)
        self.isActive = active
        if self._clientTab then self._clientTab(active and true or false) end
        if active then
            local D = GetDesign()
            self.bg:SetColorTexture(D:Unpack("hover"))
            local pr, pg, pb = GetTabPrimary(panelRef, D)
            self.border:SetBackdropBorderColor(pr, pg, pb)
            self.text:SetTextColor(pr, pg, pb)
            if self.iconTex then self.iconTex:SetDesaturated(false); self.iconTex:SetAlpha(1) end
        else
            local D = GetDesign()
            local sr, sg, sb = D:Unpack("surface")
            self.bg:SetColorTexture(sr, sg, sb, 0.90)
            self.border:SetBackdropBorderColor(D:Unpack("border"))
            self.text:SetTextColor(D:Unpack("subtext"))
            if self.iconTex then self.iconTex:SetDesaturated(false); self.iconTex:SetAlpha(0.90) end
        end
    end

    return btn
end

-- ── Auto-layout helper (passed to tab content functions) ─────────────────────
-- Widgets stack vertically through the framework's scroll page + flow layout:
-- rows are positioned and clipped by the framework, so authors never call
-- SetPoint for routine content and tall pages scroll instead of overflowing.
--
-- Usage inside a tab content function:
--   content = function(add)
--       add:Toggle("Enable",  db, "enabled")
--       add:Slider("Volume",  db, "volume",  0, 100)
--       add:Color("Bar Color", db, "barColor")
--   end

local function CreateAddHelper(frame)
    -- The helper frame stays a valid WoW frame: callers may parent manual
    -- widgets to it directly. Managed controls land in the scroll canvas.
    local UI = GetUI()
    local D = GetDesign()
    frame._frame = frame

    if not (UI and UI.CreateScrollPage and UI.CreateFlowLayout) then
        return frame
    end

    local canvas, scroll = UI:CreateScrollPage(frame)
    if scroll and frame._rgxShapedChrome and D and D.UsesClientArt and D:UsesClientArt() and scroll.ClearAllPoints then
        -- Only the game's framed artwork needs extra edge clearance. Material
        -- Round uses the same 8px content inset as the square Framework style.
        scroll:ClearAllPoints()
        scroll:SetPoint("TOPLEFT", frame, "TOPLEFT", CONTENT_PAD_CLIENT_ART, -CONTENT_PAD_CLIENT_ART)
        scroll:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -CONTENT_PAD_CLIENT_ART, CONTENT_PAD_CLIENT_ART)
    end
    local flow = UI:CreateFlowLayout(canvas)

    frame._rgxCanvas = canvas
    frame._rgxFlow = flow

    -- Custom compositors share the same reflow owner as managed controls.
    -- A declared extent survives tab refreshes without exposing private canvas fields.
    function frame:SetContentHeight(height)
        if type(height) ~= "number" or height ~= height or height < 0 or height == math.huge then
            return false
        end
        canvas._rgxMinHeight = height
        canvas:SetHeight(math.max(1, height, flow:Apply()))
        return true
    end

    local function Add(w)
        if w then flow:Add(w) end
        return w
    end

    function frame:Toggle(label, storage, key, default, onChange)
        local w = UI:CreateToggle(canvas, {
            label    = label,
            storage  = storage,
            key      = key,
            default  = default ~= false,
            onChange = onChange,
        })
        Add(w)
        return w
    end

    function frame:Textbox(label, storage, key, default, opts)
        opts = opts or {}
        local w = UI:CreateTextInput(canvas, {
            label       = label,
            storage     = storage,
            key         = key,
            default     = default or "",
            width       = opts.width,
            placeholder = opts.placeholder,
            onChange    = opts.onChange,
        })
        Add(w)
        return w
    end

    function frame:PanelAlpha(label, storage, key, default, opts)
        opts = opts or {}
        local w = UI:CreatePanelAlpha(canvas, {
            label    = label,
            storage  = storage,
            key      = key,
            default  = default or 100,
            width    = opts.width,
            presets  = opts.presets,
            onChange = opts.onChange,
        })
        Add(w)
        return w
    end

    function frame:Slider(label, storage, key, min, max, default, suffix)
        local w = UI:CreateSlider(canvas, {
            label   = label,
            storage = storage,
            key     = key,
            min     = min or 0,
            max     = max or 100,
            step    = 1,
            default = default,
            suffix  = suffix or "",
        })
        Add(w)
        return w
    end

    function frame:Color(label, storage, key, default)
        local w = UI:CreateColorPicker(canvas, {
            label   = label,
            storage = storage,
            key     = key,
            default = default or { r = 1, g = 1, b = 1 },
        })
        Add(w)
        return w
    end

    function frame:Section(title)
        local w = UI:CreateLabel(canvas, { text = title, size = "normal", color = "accent" })
        Add(w)
        return w
    end

    function frame:Text(text)
        local w = UI:CreateLabel(canvas, { text = text, size = "small", color = "muted", wrap = true })
        Add(w)
        return w
    end

    return frame
end

-- ── Build the full content area ───────────────────────────────────────────────

local function ClearContent(frame)
    local keep = frame._rgxChromeSet or {}
    for _, child in ipairs({frame:GetChildren()}) do
        if not keep[child] then
            child:Hide()
            child:SetParent(nil)
        end
    end
    for _, region in ipairs({frame:GetRegions()}) do
        if not keep[region] then region:Hide() end
    end
    frame.Refresh = nil
end

-- ── Declarative options compositor (private addon-factory seam) ───────────────
-- Core validates declarations and owns lifecycle/storage. UI owns widget
-- construction and layout; resolveControl preserves the existing string grammar
-- and live table-list behavior without creating a second interpreter here.
local function BuildAddonOptionTabs(UI, addon, options, columns, resolveControl, standard, welcome)
    local Drops = RGX:GetDropdowns()
    local tabs = {}

    -- The settings every RGX addon offers (minimap toggle, chat output, login
    -- message) belong on the addon's first tab by default, so a declarative
    -- addon cannot ship without them. The RGXAddon `standard` key opts out
    -- (false) or forwards overrides to UI:CreateStandardCard (table).
    local function AddStandardCard(host, flow)
        local opts = { description = false, loginMessage = not not welcome }
        if type(standard) == "table" then
            for key, value in pairs(standard) do opts[key] = value end
        end
        if opts.storage == nil then opts.storage = addon.db end
        if opts.minimapEnabledKey == nil then opts.minimapEnabledKey = addon._minimapEnabledKey end
        if opts.minimap == nil then
            -- Resolved lazily: the minimap button is created before the panel,
            -- but tab content is built later still, on first open.
            opts.minimap = addon.minimapButton or false
        end
        local general, chat = UI:CreateStandardCard(host, opts, true)
        flow:Add(general, { fill = true })
        if chat then flow:Add(chat, { fill = true }) end
        return chat and 2 or 1
    end

    local function Boundaries(count, buckets)
        local perColumn, remainder = math.floor(count / buckets), count % buckets
        local boundaries, start = {}, 1
        for i = 1, buckets do
            local size = perColumn + (i <= remainder and 1 or 0)
            boundaries[i] = { start = start, stop = start + size - 1 }
            start = start + size
        end
        return boundaries
    end

    local function SlotFor(index, boundaries)
        for i = 1, #boundaries do
            if index <= boundaries[i].stop then return i end
        end
        return #boundaries
    end

    -- onChange(addon, ...) runs after the widget has stored the new value. A failure is reported to the game's
    -- error handler and never thrown back into the widget.
    local function ChangeCallback(ctrl, key)
        if type(ctrl.onChange) ~= "function" then return nil end
        return function(...)
            local ok, err = pcall(ctrl.onChange, addon, ...)
            if not ok then
                local message = "[" .. tostring(addon.name) .. "] onChange(" .. tostring(key) .. "): " .. tostring(err)
                local report = type(geterrorhandler) == "function" and geterrorhandler() or nil
                if type(report) ~= "function" or not pcall(report, message) then
                    RGX._errorLog = RGX._errorLog or {}
                    RGX._errorLog[#RGX._errorLog + 1] = message
                end
            end
        end
    end

    -- The default a control resets to: its own declared default, else the addon's declared db default for that key.
    local function DeclaredDefault(ctrl, key)
        if ctrl.default ~= nil then return ctrl.default end
        local defaults = type(addon.db) == "table" and rawget(addon.db, "_defaults") or nil
        if type(defaults) == "table" then return defaults[key] end
        return nil
    end

    local function AddControl(host, flow, rawControl)
        local ctrl = resolveControl(rawControl)
        if not (ctrl and type(ctrl) == "table") then return end
        local w
        if type(ctrl.toggle) == "string" then
            -- Canonical on/off element: the declarative toggle renders the
            -- consumer-proven switch. CreateToggle stays as a legacy helper.
            w = UI:CreateSwitch(host, { key = ctrl.toggle, label = ctrl.label or ctrl.toggle:gsub("^%l", string.upper), storage = addon.db, default = DeclaredDefault(ctrl, ctrl.toggle), onChange = ChangeCallback(ctrl, ctrl.toggle) })
            if w and w.HookScript and w.Refresh then
                w:HookScript("OnShow", function() w:Refresh() end)
            end
        elseif type(ctrl.slider) == "string" then
            w = UI:CreateSlider(host, { key = ctrl.slider, label = ctrl.label or ctrl.slider:gsub("^%l", string.upper), storage = addon.db, default = DeclaredDefault(ctrl, ctrl.slider), min = ctrl.min or 0, max = ctrl.max or 100, step = ctrl.step or 1, suffix = ctrl.suffix, progress = ctrl.progress, valueDisplay = ctrl.valueDisplay, onChange = ChangeCallback(ctrl, ctrl.slider) })
        elseif type(ctrl.panel_alpha) == "string" then
            w = UI:CreatePanelAlpha(host, { key = ctrl.panel_alpha, label = ctrl.label or ctrl.panel_alpha:gsub("^%l", string.upper), storage = addon.db, default = DeclaredDefault(ctrl, ctrl.panel_alpha) or 100, presets = ctrl.presets, onChange = ChangeCallback(ctrl, ctrl.panel_alpha) })
        elseif type(ctrl.textbox) == "string" then
            w = UI:CreateTextInput(host, { key = ctrl.textbox, label = ctrl.label or ctrl.textbox:gsub("^%l", string.upper), storage = addon.db, default = DeclaredDefault(ctrl, ctrl.textbox) or "", placeholder = ctrl.placeholder, onChange = ChangeCallback(ctrl, ctrl.textbox), fitWidth = true })
        elseif type(ctrl.color) == "string" then
            w = UI:CreateColorPicker(host, { key = ctrl.color, label = ctrl.label or ctrl.color:gsub("^%l", string.upper), storage = addon.db, default = DeclaredDefault(ctrl, ctrl.color) or addon.db[ctrl.color], onChange = function(r, g, b)
                addon.db[ctrl.color] = { r = r, g = g, b = b }
                local changed = ChangeCallback(ctrl, ctrl.color)
                if changed then changed(r, g, b) end
            end })
        elseif type(ctrl.font) == "string" then
            local Fonts = RGX:GetFonts()
            if Fonts and Fonts.AttachFontSelector then
                w = Fonts:AttachFontSelector(host, addon.db, ctrl.font, { label = ctrl.label or "Font" })
                if w and w.HookScript then
                    w:HookScript("OnShow", function() w:RefreshFromDB() end)
                end
            end
        elseif type(ctrl.dropdown) == "string" and Drops then
            local items = {}
            for _, v in ipairs(ctrl.items or {}) do items[#items + 1] = { text = tostring(v), value = v } end
            w = Drops:CreateNestedDropdown(host, { label = ctrl.label or ctrl.dropdown:gsub("^%l", string.upper), items = items, width = ctrl.width or 260, value = addon.db[ctrl.dropdown], onChange = function(v)
                addon.db[ctrl.dropdown] = v
                local changed = ChangeCallback(ctrl, ctrl.dropdown)
                if changed then changed(v) end
            end })
        elseif type(ctrl.button) == "string" and type(ctrl.action) == "function" then
            w = UI:CreateButton(host, { text = ctrl.button, width = ctrl.width, height = ctrl.height, onClick = ctrl.action })
        elseif type(ctrl.section) == "string" then
            w = UI:CreateLabel(host, { text = ctrl.section, size = "normal", color = "accent" })
        end
        if w then flow:Add(w, { fill = type(ctrl.toggle) == "string" or type(ctrl.textbox) == "string" }) end
    end

    local function RenderLegacyControls(frame, controls, includeStandard)
        local canvas = UI:CreateScrollPage(frame)
        local hosts, flows
        if columns > 1 and UI.CreateColumns then
            hosts = { UI:CreateColumns(canvas, columns) }
            flows = {}
            for _, host in ipairs(hosts) do
                flows[#flows + 1] = UI:CreateFlowLayout(host)
            end
        else
            hosts = { canvas }
            flows = { UI:CreateFlowLayout(canvas) }
        end
        if includeStandard then AddStandardCard(hosts[1], flows[1]) end
        -- A section heading stays with the controls under it: the list is cut into groups at each heading and
        -- whole groups are spread over the columns (the shortest column takes the next group).
        local groups, current = {}, nil
        for _, rawControl in ipairs(controls) do
            local ctrl = resolveControl(rawControl)
            if type(ctrl) == "table" and type(ctrl.section) == "string" or not current then
                current = {}
                groups[#groups + 1] = current
            end
            current[#current + 1] = rawControl
        end
        local hasSections = false
        for _, rawControl in ipairs(controls) do
            local ctrl = resolveControl(rawControl)
            if type(ctrl) == "table" and type(ctrl.section) == "string" then hasSections = true break end
        end
        if not hasSections then
            -- No headings: fill the columns in declaration order (five controls in two columns: 3 + 2).
            local boundaries = Boundaries(#controls, #flows)
            for index, rawControl in ipairs(controls) do
                local slot = SlotFor(index, boundaries)
                AddControl(hosts[slot], flows[slot], rawControl)
            end
            groups = {}
        end
        local load = {}
        for i = 1, #flows do load[i] = 0 end
        for _, group in ipairs(groups) do
            local slot = 1
            for i = 2, #flows do if load[i] < load[slot] then slot = i end end
            for _, rawControl in ipairs(group) do AddControl(hosts[slot], flows[slot], rawControl) end
            load[slot] = load[slot] + #group
        end
        local function reflow()
            if canvas:GetWidth() <= 0 then return end
            local used = 0
            for _, flow in ipairs(flows) do used = math.max(used, flow:Apply()) end
            canvas:SetHeight(math.max(1, used))
        end
        reflow()
        canvas:HookScript("OnShow", reflow)
        canvas:HookScript("OnSizeChanged", reflow)
    end

    local function RenderPageLayout(frame, pages, includeStandard)
        local pager = UI:CreatePager(frame, { pages = #pages })
        for pageIndex, page in ipairs(pages) do
            local pageFrame = pager.frames[pageIndex]
            local pageCanvas = UI:CreateScrollPage(pageFrame)
            local grid = page.grid or 1
            local hosts
            if grid > 1 and UI.CreateColumns then
                hosts = { UI:CreateColumns(pageCanvas, grid) }
            else
                hosts = { pageCanvas }
            end
            local flows = {}
            for _, host in ipairs(hosts) do
                flows[#flows + 1] = UI:CreateFlowLayout(host)
            end

            local offset = 0
            if includeStandard and pageIndex == 1 then
                offset = AddStandardCard(hosts[1], flows[1])
            end
            local cardBoundaries = Boundaries(#page.cards + offset, #flows)
            for cardIndex, cardNode in ipairs(page.cards) do
                local slot = SlotFor(cardIndex + offset, cardBoundaries)
                local card = UI:CreateCard(hosts[slot], {
                    title = cardNode.card,
                    columns = cardNode.columns,
                })
                -- Optional one-line explanation rendered at the top of the card
                -- before its controls (small muted wrapped label).
                if type(cardNode.description) == "string" and cardNode.description ~= "" then
                    card.flow:Add(UI:CreateLabel(card.content, { text = cardNode.description, size = "small", color = "muted", wrap = true }))
                end
                local cardFlows = card.flows
                local controlBoundaries = Boundaries(#cardNode.controls, #cardFlows)
                for controlIndex, rawControl in ipairs(cardNode.controls) do
                    local cardSlot = SlotFor(controlIndex, controlBoundaries)
                    -- Controls are parented to a frame: a column, or the card's content (card.flow is a layout).
                    AddControl(card.columns and card.columns[cardSlot] or card.content, cardFlows[cardSlot], rawControl)
                end
                card:AutoHeight()
                -- fill: the card takes its grid column's width (a section's natural width is a fixed 300px).
                flows[slot]:Add(card, { fill = true })
            end

            local function reflow()
                if pageCanvas:GetWidth() <= 0 then return end
                local used = 0
                for _, flow in ipairs(flows) do used = math.max(used, flow:Apply()) end
                pageCanvas:SetHeight(math.max(1, used))
            end
            reflow()
            pageCanvas:HookScript("OnShow", reflow)
            pageCanvas:HookScript("OnSizeChanged", reflow)
        end
        return pager
    end

    local function IsPageNode(entry)
        return type(entry) == "table" and type(entry.page) == "string"
    end

    -- Tabs declared as a name-keyed table have no order of their own, so they come in a stable one: General first,
    -- then the rest by name (pairs() order would change from load to load).
    local tabNames = {}
    for tabName in pairs(options) do tabNames[#tabNames + 1] = tabName end
    table.sort(tabNames, function(a, b)
        if a == "General" then return b ~= "General" end
        if b == "General" then return false end
        return tostring(a) < tostring(b)
    end)
    for _, tabName in ipairs(tabNames) do
        local controls = options[tabName]
        -- The standard card lives on the first tab only (General sorts first),
        -- never as a tab of its own.
        local includeStandard = #tabs == 0 and standard ~= false
        tabs[#tabs + 1] = {
            text = tabName,
            content = function(frame)
                local pageCount = 0
                for _, entry in ipairs(controls) do
                    if IsPageNode(entry) then pageCount = pageCount + 1 end
                end
                if pageCount > 0 then
                    RenderPageLayout(frame, controls, includeStandard)
                    return
                end
                RenderLegacyControls(frame, controls, includeStandard)
            end,
        }
    end
    return tabs
end

-- ── CreateOptionsPanel ────────────────────────────────────────────────────────

-- Click-to-copy for header contact links. Each panel gets one dialog built in
-- its own brand/style, from the same framework dialog, input, button and label
-- factories as the rest of its UI. The address is selected so Ctrl+C takes it.
local function ShowCopyBox(text, title, panel)
    local ui = assert(_G.RGXUI, "RGX UI is not ready")
    local f = panel._copyBox
    if not f then
        local function Build()
            local baseName = panel.GetName and panel:GetName() or "RGX"
            f = ui:CreateConfigDialog(UIParent, {
                name = baseName .. "CopyBox",
                title = title or "Copy",
                width = 420, height = 150,
                strata = "FULLSCREEN_DIALOG",
            })
            f:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
            f.heading = f.titleText

            local inputRow = ui:CreateTextInput(f, { label = "", width = 356, storage = {} })
            inputRow:SetSize(388, 24)
            inputRow:SetPoint("TOPLEFT", f, "TOPLEFT", 16, -48)
            inputRow.label:Hide()
            inputRow.resetButton:Hide()
            f.edit = inputRow.input
            f.edit:ClearAllPoints()
            f.edit:SetPoint("LEFT", inputRow, "LEFT", 4, 0)
            f.edit:HookScript("OnEscapePressed", function(self)
                self:ClearFocus()
                f:Hide()
            end)

            local close = ui:CreateButton(f, {
                text = CLOSE or "Close", width = 90, height = 22,
                onClick = function() f:Hide() end,
            })
            close:SetPoint("BOTTOM", f, "BOTTOM", 0, 14)
            local hint = ui:CreateLabel(f, { text = "Press Ctrl+C to copy", size = "small", color = "muted" })
            hint:SetPoint("BOTTOM", close, "TOP", 0, 6)
        end
        -- A branded panel keeps its own colors and client/framework style in
        -- the dialog instead of falling back to stock Blizzard window art.
        if panel._brand and type(panel._brand.Build) == "function" then
            panel._brand:Build(Build)
        else
            local D = GetDesign()
            if panel.style and D and type(D.WithStyle) == "function" then
                D:WithStyle(panel.style, Build)
            else
                Build()
            end
        end
        panel._copyBox = f
        if type(UISpecialFrames) == "table" and f.GetName and f:GetName() then
            local listed = false
            for _, name in ipairs(UISpecialFrames) do if name == f:GetName() then listed = true break end end
            if not listed then table.insert(UISpecialFrames, f:GetName()) end
        end
    end
    f.heading:SetText(title or "Copy")
    f.edit:SetText(text or "")
    f:Show()
    f.edit:SetFocus()
    f.edit:HighlightText()
    return f
end

-- Wrap an existing header FontString in an invisible Button with exactly the
-- text's rect, so the layout does not move and the line becomes a copy link.
local function LinkifyHeaderText(fontString, copyText, copyTitle, panel)
    if not fontString then return nil end
    local parent = fontString:GetParent()
    local button = CreateFrame("Button", nil, parent)
    button:SetAllPoints(fontString)
    local r, g, b, a = fontString:GetTextColor()
    button:SetScript("OnClick", function() ShowCopyBox(copyText, copyTitle, panel) end)
    button:SetScript("OnEnter", function(self)
        fontString:SetTextColor(1, 1, 1, 1)
        if GameTooltip then
            GameTooltip:SetOwner(self, "ANCHOR_TOP")
            GameTooltip:SetText("Click to copy: " .. tostring(copyText))
            GameTooltip:Show()
        end
    end)
    button:SetScript("OnLeave", function()
        fontString:SetTextColor(r or 1, g or 1, b or 1, a or 1)
        if GameTooltip then GameTooltip:Hide() end
    end)
    fontString.linkButton = button
    return button
end

-- ── Shared addon header ──────────────────────────────────────────────────────
-- One geometry owner for the standard options panel and consumers with their
-- own navigation (BLU). Returns a 64px header with a 42px logo, three left text
-- rows, right-aligned version/author/brand, and click-to-copy contact lines.
function UI:CreateAddonHeader(parent, opts)
    assert(parent, "RGX UI: CreateAddonHeader requires a parent frame")
    opts = opts or {}
    local D = GetDesign()
    local addonName = opts.addonName
    local header = CreateFrame("Frame", opts.name, parent, "BackdropTemplate")
    header:SetHeight(HEADER_H)
    header:SetPoint("TOPLEFT", 8, -8)
    header:SetPoint("TOPRIGHT", -8, -8)
    StyleChromeBox(header, D, "surface")

    local accent = header:CreateTexture(nil, "ARTWORK")
    accent:SetHeight(2)
    accent:SetPoint("BOTTOMLEFT", 8, 0)
    accent:SetPoint("BOTTOMRIGHT", -8, 0)
    local ar, ag, ab
    if opts.accentColor then
        ar, ag, ab = unpack(opts.accentColor)
    else
        ar, ag, ab = GetHeaderLineColor(opts.panel or parent, D)
    end
    accent:SetColorTexture(ar, ag, ab)
    header._accentLine = accent

    if opts.icon then
        local logo = header:CreateTexture(nil, "ARTWORK")
        logo:SetSize(42, 42)
        logo:SetPoint("LEFT", 11, 0)
        logo:SetTexture(opts.icon)
        header.logo = logo
    end

    local leftX, rightX = opts.icon and 62 or 14, -14
    local action = opts.headerAction
    local defaultDebug = false
    -- Options panels supply an inline action. Standalone headers retain
    -- their safe fallback unless the caller supplies an action or opts out.
    if action == nil and opts.debugAction ~= false then
        action = {
            icon = opts.debugIcon or "Interface\\AddOns\\RGX-Framework\\media\\debug.tga",
            tooltip = opts.debugTooltip or "Debug",
            onClick = type(opts.onDebug) == "function" and opts.onDebug or function()
                if DEFAULT_CHAT_FRAME and DEFAULT_CHAT_FRAME.AddMessage then
                    DEFAULT_CHAT_FRAME:AddMessage("|cff8b1538RGX|r Debug is not wired for this addon yet.")
                end
            end,
        }
        opts.headerAction = action
        defaultDebug = true
    end
    local hasAction = type(action) == "table" and type(action.onClick) == "function"
    if hasAction then
        local anchor = CreateFrame("Frame", nil, header)
        -- Sit the action on the header's own 8px inner edge, the same inset
        -- the accent line uses. The old -14 left a visible band to the right
        -- of the 14px icon (reported as "too much space" after the shared
        -- action landed). A panel that shows the Blizzard close control
        -- still reserves its corner: the close spans 22px into the header.
        local actionX = opts.hasCloseButton and -26 or -8
        anchor:SetSize(14, 14)
        anchor:SetPoint("RIGHT", header, "TOPRIGHT", actionX, -16)
        header.actionSlot = anchor
        header.actionButton = self:CreateConfigButton(anchor, {
            point = "CENTER", relativePoint = "CENTER", x = 0, y = 0,
            width = 14, height = 14, icon = action.icon, texCoords = action.texCoords,
            desaturate = action.desaturate, tooltip = action.tooltip, onClick = action.onClick,
        })
        rightX = actionX - 20
        if defaultDebug then
            header.debugButton = header.actionButton
        end
    end

    -- Left-hand text is anchored to the right column only after that column
    -- has been built: reserving the header centre clipped long subtitles with
    -- an ellipsis even when the right column was one short version string.
    local pendingLeftTexts = {}
    local function PlaceHeaderText(text, side, y)
        if side == "LEFT" then
            text:SetPoint("LEFT", header, "TOPLEFT", leftX, y)
            if hasAction then
                pendingLeftTexts[#pendingLeftTexts + 1] = { text = text, y = y }
            end
        else
            -- Right column: anchor the right edge only. Single-line text is
            -- drawn from the string's left edge, so pairing it with a left
            -- anchor at the header centre made "by ..." and "RGX Mods" end
            -- short of the version instead of flush right.
            text:SetPoint("RIGHT", header, "TOPRIGHT", rightX, y)
        end
        if hasAction then
            text:SetJustifyH(side)
            text:SetWordWrap(false)
        end
    end

    local title = header:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    PlaceHeaderText(title, "LEFT", -16)
    title:SetJustifyV("MIDDLE")
    local function TitleText()
        if type(opts.title) == "function" then
            local ok, value = pcall(opts.title)
            if ok and value then return value end
        end
        return type(opts.title) == "string" and opts.title or addonName
    end
    title:SetText(TitleText() or "")
    ApplyDefaultFont(title)
    header._titleText = title
    header._titleResolver = TitleText
    header.title = title

    if opts.subtitle then
        local sub = header:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        PlaceHeaderText(sub, "LEFT", -30)
        sub:SetJustifyV("MIDDLE")
        sub:SetText(opts.subtitle)
        sub:SetTextColor(D:Unpack("subtext"))
        ApplyDefaultFont(sub)
        header.subtitle = sub
    end

    local contact = opts.websiteUrl or (opts.website and opts.website:match("https?://[%w%p]+")) or (addonName and GetMeta(addonName, "X-Discord")) or "discord.gg/N7kdKAHVVF"
    if type(contact) == "string" and not contact:match("^https?://") then contact = "https://" .. contact end
    local email = opts.authorEmail or opts.contactEmail or (addonName and GetMeta(addonName, "X-Email")) or "donniedice@protonmail.com"
    local brandUrl = opts.brandUrl or "https://rgxmods.com"
    local author = opts.author
    if author == nil and addonName then author = GetMeta(addonName, "Author") end
    local website = opts.website
    if website == nil then
        local discord = addonName and GetMeta(addonName, "X-Discord") or "discord.gg/N7kdKAHVVF"
        website = "|cff7289daDiscord:|r |cffffd700" .. discord .. "|r"
    end
    local brand = opts.brand
    if brand == nil then brand = "|cff8b4b5cRGX|r |cffffd700Mods|r" end

    local copyPanel = {
        _brand = opts.brandObj or (opts.panel and opts.panel._brand) or (parent and parent._brand),
        style = opts.style or (opts.panel and opts.panel.style) or (parent and parent.style),
        GetName = opts.panel and opts.panel.GetName or parent.GetName,
    }

    if website then
        local site = header:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        PlaceHeaderText(site, "LEFT", -44)
        site:SetJustifyV("MIDDLE")
        site:SetText(website)
        site:SetTextColor(D:Unpack("text"))
        ApplyDefaultFont(site)
        header._websiteLink = LinkifyHeaderText(site, contact, "Discord", copyPanel)
    end

    local version = opts.version or (addonName and GetMeta(addonName, "Version")) or ""
    if version ~= "" then
        if not version:match("^v") then version = "v" .. version end
        local ver = header:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        PlaceHeaderText(ver, "RIGHT", -16)
        ver:SetJustifyV("MIDDLE")
        ver:SetJustifyH("RIGHT")
        ver:SetText(version)
        ver:SetTextColor(D:Unpack("primary"))
        ApplyDefaultFont(ver)
        header._versionText = ver
        header.version = ver
        if type(opts.onVersionClick) == "function" then
            local button = CreateFrame("Button", nil, header)
            button:SetAllPoints(ver)
            button:SetScript("OnClick", function() opts.onVersionClick(version, header) end)
            header.versionButton = button
        end
    end

    if author then
        local auth = header:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        PlaceHeaderText(auth, "RIGHT", -30)
        auth:SetJustifyV("MIDDLE")
        auth:SetJustifyH("RIGHT")
        auth:SetText("by " .. tostring(author))
        auth:SetTextColor(D:Unpack("subtext"))
        ApplyDefaultFont(auth)
        header._authorLink = LinkifyHeaderText(auth, email, "Author email", copyPanel)
    end

    if brand then
        local mark = header:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        PlaceHeaderText(mark, "RIGHT", -44)
        mark:SetJustifyV("MIDDLE")
        mark:SetJustifyH("RIGHT")
        mark:SetText(brand)
        ApplyDefaultFont(mark)
        header._brandLink = LinkifyHeaderText(mark, brandUrl, "RGX Mods", copyPanel)
    end

    if hasAction then
        -- Reserve exactly what the right column occupies (plus a small gap).
        -- The previous hard-coded centre anchor shortened the title/subtitle
        -- with "..." on every panel that used a header action.
        local reserve = 0
        for _, rightText in ipairs({ header.version, header._authorLink, header._brandLink }) do
            if type(rightText) == "table" and type(rightText.GetStringWidth) == "function" then
                local ok, width = pcall(rightText.GetStringWidth, rightText)
                if ok and type(width) == "number" then
                    reserve = math.max(reserve, width)
                end
            end
        end
        local bound = rightX - math.max(24, reserve + 10)
        for _, entry in ipairs(pendingLeftTexts) do
            entry.text:SetPoint("RIGHT", header, "TOPRIGHT", bound, entry.y)
        end
    end

    header._copyPanel = copyPanel
    return header
end

local _panelCounter = 0

local function CreateOptionsPanel(UI, opts)
    opts = opts or {}
    local D = GetDesign()
    -- Apply the requested theme for the build, then restore the previous
    -- global theme so addons do not leak theme colors into later panels.
    -- Tab buttons honor panel.theme at runtime via GetTabPrimary.
    local _prevPrimary = D and D.Theme and D.Theme.primary
    local _prevAccent  = D and D.Theme and D.Theme.accent
    if D and type(D.SetTheme) == "function" then
        D:SetTheme(opts.theme or opts.colors or opts)
    end
    local sr, sg, sb = D:Unpack("surface")
    local br, bg, bb = D:Unpack("background")

    local tAddonName = opts.addonName or addonName
    local tabs       = opts.tabs or {}
    local singlePage = #tabs == 0 and type(opts.content) == "function"
    if singlePage then
        -- Reuse the existing lazy content lifecycle without drawing a tab row.
        tabs = { { text = "", content = opts.content } }
    end
    -- A page with one tab can hide the tab row so the content starts right under the header (opts.hideTabRow).
    -- One tab is no choice at all, so a lone tab (usually "General") no longer draws a button row by default;
    -- opts.hideTabRow = false keeps the old affordance for consumers that want it.
    -- An explicit boolean is a contract: consumers that draw their own navigation (a custom nav block) pass
    -- hideTabRow = true and need the framework's strip gone even though they register many tabs.
    local function ShouldHideTabRow(count)
        if singlePage then return true end
        if type(opts.hideTabRow) == "boolean" then return opts.hideTabRow end
        return count == 1
    end
    local hideTabRow = ShouldHideTabRow(#tabs)
    local maxPerRow  = opts.maxPerRow or 6

    _panelCounter = _panelCounter + 1
    local addonKey = tAddonName:gsub("[^%w]", "_") .. "_" .. _panelCounter

    -- ── Panel frame ───────────────────────────────────────────────────────────
    local panel = CreateFrame("Frame", "RGXOptionsPanel_" .. addonKey, UIParent, "BackdropTemplate")
    panel:SetSize(opts.width or 760, opts.height or 632)
    panel:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
    panel:SetFrameStrata("DIALOG")
    panel:EnableMouse(true)
    local sidebarName = opts.sidebarTitle or (type(opts.title) == "string" and opts.title) or tAddonName
    if opts.sidebarIcon ~= false then
        local sidebarIcon = opts.icon or GetMeta(tAddonName, "IconTexture")
        if sidebarIcon then
            -- Settings draws the texture inline in its category label.
            sidebarName = format("|T%s:16:16:0:-6|t %s", sidebarIcon, sidebarName)
        end
    end
    panel.name = sidebarName
    panel.settingsCategoryName = sidebarName
    panel.tabs     = {}
    panel.contents = {}
    panel.theme    = opts.theme or opts.colors
    -- The addon brand the panel belongs to (opts.addonBrand, or the brand whose Build is running): the panel resolves
    -- its colours and style from it, live, and redraws itself when the theme changes.
    -- (opts.brand is the header's brand text; the brand object is opts.addonBrand.)
    local addonBrand = opts.addonBrand
    if not (type(addonBrand) == "table" and type(addonBrand.OnChange) == "function") then
        addonBrand = D and type(D.GetBuildBrand) == "function" and D:GetBuildBrand() or nil
    end
    panel._brand   = addonBrand
    -- The interface style the panel was built in (opts.style, or the style active when it was created). Tab
    -- content is built later, when the panel first opens, outside whatever WithStyle scope built the panel, so
    -- the style is remembered here and re-applied for every content build.
    panel.style    = D and type(D.GetStyleId) == "function" and D:GetStyleId() or nil

    -- Outer container
    local container = CreateFrame("Frame", nil, panel, "BackdropTemplate")
    container:SetAllPoints()
    StyleChromeBox(container, D, "surface", nil, true)

    local onDebug = opts.onDebug
    local debugState, debugContent, previousDebugTab, ToggleDebugPage
    if opts.headerAction == nil and opts.debugAction ~= false and type(onDebug) ~= "function" then
        debugState = { enabled = false, navigation = true, builds = true }
        onDebug = function() ToggleDebugPage() end
    end

    -- ── Header (shared geometry owner) ────────────────────────────────────────
    local header = UI:CreateAddonHeader(container, {
        panel = panel, addonName = tAddonName,
        title = opts.title, subtitle = opts.subtitle, icon = opts.icon,
        website = opts.website, websiteUrl = opts.websiteUrl,
        author = opts.author, authorEmail = opts.authorEmail,
        brand = opts.brand, brandUrl = opts.brandUrl,
        version = opts.version, style = opts.style,
        onVersionClick = opts.onVersionClick, headerAction = opts.headerAction,
        onDebug = onDebug, debugAction = opts.debugAction,
        debugIcon = opts.debugIcon, debugTooltip = opts.debugTooltip,
        hasCloseButton = opts.closeButton ~= false and not opts.openInSettings,
    })
    panel._accentLine = header._accentLine
    panel._titleText = header._titleText
    panel._titleResolver = header._titleResolver
    panel._versionText = header._versionText
    panel.headerActionSlot = header.actionSlot
    panel.headerActionButton = header.actionButton
    panel._websiteLink = header._websiteLink
    panel._authorLink = header._authorLink
    panel._brandLink = header._brandLink

    -- ── Close button ─────────────────────────────────────────────────────
    -- The panel uses the shared framework close-button factory so consumers
    -- see one chrome primitive everywhere. Hidden while the panel is hosted
    -- inside the Settings canvas (which owns its own chrome; hiding the
    -- canvas child would blank the category). opts.closeButton == false
    -- skips it.
    local closeBtn
    if opts.closeButton ~= false then
        closeBtn = GetUI():CreateCloseButton(panel, {
            onClick = function()
                if not panel._settingsEmbedded then panel:Hide() end
            end,
        })
        panel.closeButton = closeBtn
    end

    -- ── Banner (optional, sits between header and tabs) ───────────────────────
    local tabAnchor = header  -- tabs anchor to this; swapped to banner when present

    if opts.bannerHeight and opts.bannerHeight > 0 then
        -- The banner is a plain content area on the panel surface, not a
        -- second card: the panel container already provides the backdrop,
        -- so a boxed frame here renders as extra chrome around consumer
        -- content (reported around a consumer's nameplate preview).
        local bannerFrame = CreateFrame("Frame", nil, container)
        bannerFrame:SetHeight(opts.bannerHeight)
        bannerFrame:SetPoint("TOPLEFT",  header, "BOTTOMLEFT",  0, -2)
        bannerFrame:SetPoint("TOPRIGHT", header, "BOTTOMRIGHT", 0, -2)
        -- Divider along the banner's bottom: separates banner content
        -- (e.g. the preview's type buttons) from the tab row below.
        local bannerDivider = bannerFrame:CreateTexture(nil, "ARTWORK")
        bannerDivider:SetHeight(2)
        bannerDivider:SetPoint("BOTTOMLEFT",  bannerFrame, "BOTTOMLEFT",  0, 0)
        bannerDivider:SetPoint("BOTTOMRIGHT", bannerFrame, "BOTTOMRIGHT", 0, 0)
        bannerDivider:SetColorTexture(D:Unpack("border"))
        bannerFrame.divider = bannerDivider
        bannerFrame.dividerGap = TAB_AREA_GAP + TAB_ROW_PAD
        panel.bannerFrame = bannerFrame
        tabAnchor = bannerFrame
    end

    -- ── Tab container ─────────────────────────────────────────────────────────
    local rowCount      = GetRowCount(tabs, maxPerRow)
    -- 1px, not 0: the content frame anchors to this area's bottom edge, and a zero-height anchor is not a safe layout edge.
    local tabAreaHeight = hideTabRow and 1 or GetTabContainerHeight(rowCount)

    local tabArea = CreateFrame("Frame", nil, container)
    tabArea:SetPoint("TOPLEFT",  tabAnchor, "BOTTOMLEFT",  0, -TAB_AREA_GAP)
    tabArea:SetPoint("TOPRIGHT", tabAnchor, "BOTTOMRIGHT", 0, -TAB_AREA_GAP)
    tabArea:SetHeight(tabAreaHeight)

    local tabBg = tabArea:CreateTexture(nil, "BACKGROUND")
    tabBg:SetAllPoints()
    tabBg:SetColorTexture(br, bg, bb, 0.60)
    if hideTabRow then tabBg:Hide() end

    local function CreateContentFrame()
        local content = CreateFrame("Frame", nil, container, "BackdropTemplate")
        content:SetPoint("TOPLEFT", tabArea, "BOTTOMLEFT", 1, -2)
        content:SetPoint("BOTTOMRIGHT", container, "BOTTOMRIGHT", -7, 8)
        StyleChromeBox(content, D, "background")
        content:Hide()
        return content
    end

    -- ── Build tabs and content frames ─────────────────────────────────────────
    panel._tabStyleKey = panel.style or "default"
    for i, tabInfo in ipairs(tabs) do
        local row = math.ceil(i / maxPerRow)
        local col = ((i - 1) % maxPerRow) + 1

        local tabBtn = CreateTabButton(
            tabArea, tabInfo.text, i, row, col, panel, tabInfo.icon, addonKey
        )
        panel.tabs[i] = tabBtn
        if hideTabRow then tabBtn:Hide() end

        panel.contents[i] = CreateContentFrame()
        panel.tabs[i]._tabInfo = tabInfo
    end

    -- ── Dynamic centered tab positioning ─────────────────────────────────────
    -- Group buttons by row, then center each row within the tab area width.
    local rowGroups = {}
    for _, btn in ipairs(panel.tabs) do
        local r = btn.tabRow
        rowGroups[r] = rowGroups[r] or {}
        table.insert(rowGroups[r], btn)
    end

    local function RepositionTabs()
        local w = tabArea:GetWidth()
        if w <= 0 then return end
        for row, btns in pairs(rowGroups) do
            local count    = #btns
            local rowWidth = count * TAB_W + (count - 1) * TAB_SPACING
            local startX   = math.floor((w - rowWidth) / 2 + 0.5)
            local yOff     = -(TAB_ROW_PAD + (row - 1) * (TAB_H + TAB_ROW_GAP))
            for idx, btn in ipairs(btns) do
                local xOff = startX + (idx - 1) * (TAB_W + TAB_SPACING)
                btn:ClearAllPoints()
                btn:SetPoint("TOPLEFT", tabArea, "TOPLEFT", xOff, yOff)
            end
        end
    end

    tabArea:HookScript("OnSizeChanged", RepositionTabs)
    tabArea:HookScript("OnShow",        RepositionTabs)
    RepositionTabs()

    function panel:AddTab(tabInfo)
        local i = #self.tabs + 1
        local row = math.ceil(i / maxPerRow)
        local col = ((i - 1) % maxPerRow) + 1

        local tabBtn = CreateTabButton(
            tabArea, tabInfo.text, i, row, col, panel, tabInfo.icon, addonKey
        )
        self.tabs[i] = tabBtn
        self.tabs[i]._tabInfo = tabInfo

        self.contents[i] = CreateContentFrame()

        rowGroups[row] = rowGroups[row] or {}
        table.insert(rowGroups[row], tabBtn)

        local rowCount = GetRowCount(self.tabs, maxPerRow)
        local rowHidden = ShouldHideTabRow(#self.tabs)
        tabArea:SetHeight(rowHidden and 1 or GetTabContainerHeight(rowCount))
        if rowHidden then tabBg:Hide() else tabBg:Show() end
        for _, button in ipairs(self.tabs) do
            if rowHidden then button:Hide() else button:Show() end
        end

        RepositionTabs()
        return i
    end

local function RunSoon(delay, fn)
  -- Prefer RGX timer API for framework budget/diagnostics
  if RGX and type(RGX.After) == "function" then
    RGX:After(delay or 0, fn, "Options:RunSoon")
  elseif C_Timer and type(C_Timer.After) == "function" then
    C_Timer.After(delay or 0, fn)
  else
    fn()
  end
end

    -- Run a build/refresh callback under the panel's own theme, then restore
    -- the shared global theme so later panels/addons are unaffected. Falls
    -- back to a direct call when the panel carries no theme. Content callbacks
    -- keep their own pcall isolation; this only scopes the color surface.
    local function withPanelTheme(fn)
        if panel._brand then
            local theme, style = panel._brand:Resolve()
            if theme and theme.primary then
                panel.theme = { primary = theme.primary, accent = theme.accent,
                    accentHeader = type(panel.theme) == "table" and panel.theme.accentHeader or nil }
            end
            panel.style = style or panel.style
        end
        local run = fn
        if panel.style and D and type(D.WithStyle) == "function" and type(D.GetStyleId) == "function"
            and D:GetStyleId() ~= panel.style then
            run = function() return D:WithStyle(panel.style, fn) end
        end
        if type(panel.theme) == "table" then
            return D:WithTheme(panel.theme, run)
        else
            return run()
        end
    end
    panel._withPopupTheme = function(fn)
        if not panel._brand and type(D.WithAddonTheme) == "function" then
            return D:WithAddonTheme(panel.theme, panel.style, fn)
        end
        return withPanelTheme(fn)
    end

    local bannerQueued = false

    local function BuildBanner()
        if panel._bannerBuilt then
            return
        end

        panel._bannerBuilt = true
        if panel.bannerFrame and type(opts.banner) == "function" then
            withPanelTheme(function()
                local ok, err = pcall(opts.banner, panel.bannerFrame)
                if not ok then RGX:Debug("[RGXOptions] Banner build error: " .. tostring(err)) end
            end)
        end
    end

    local function QueueBannerBuild()
        if panel._bannerBuilt or bannerQueued then
            return
        end

        bannerQueued = true
        RunSoon(opts.bannerDelay or 0.05, function()
            bannerQueued = false
            if panel:IsShown() then
                BuildBanner()
            end
        end)
    end

    -- ── SelectTab ─────────────────────────────────────────────────────────────
    -- Flow content lands in _rgxCanvas when the helper is used; after every
    -- build or refresh, pack the rows and size the scroll child to the used
    -- height so long pages scroll and short ones fit.
    local function ReflowScrollContent(content)
        local flow = content._rgxFlow
        local canvas = content._rgxCanvas
        if not flow or not canvas then return end
        local ok = pcall(function()
            local used = flow:Apply()
            -- A page that places its widgets itself declares its height (canvas._rgxMinHeight) so it scrolls.
            canvas:SetHeight(math.max(1, used, canvas._rgxMinHeight or 0))
        end)
    end

    local function TracePanel(scope, action, page)
        if debugState and debugState.enabled and debugState[scope] then
            RGX:Print(tAddonName .. " options: " .. action .. " " .. (page ~= "" and page or "General"))
        end
    end

    local function BuildDebugContent()
        withPanelTheme(function()
            if not debugContent then debugContent = CreateContentFrame() end
            if debugContent._built and not debugContent._dirty then return end
            if debugContent._dirty then
                ClearContent(debugContent)
                RestyleChromeBox(debugContent, D)
            end
            UI:CreateDebugPage(debugContent, {
                description = "Options diagnostics for this session",
                state = debugState,
                scopes = {
                    { key = "navigation", label = "Navigation", description = "Report the options page selected." },
                    { key = "builds", label = "Page builds", description = "Report when a page builds or fails." },
                },
            })
            debugContent._dirty, debugContent._built = nil, true
        end)
    end

    ToggleDebugPage = function()
        if debugContent and debugContent:IsShown() then
            panel:SelectTab(previousDebugTab)
            return
        end
        previousDebugTab = panel._activeTab
        BuildDebugContent()
        panel:SelectTab(nil)
        debugContent:Show()
    end

    function panel:SelectTab(index)
        QueueBannerBuild()
        -- A color popup belongs to the page that opened it.
        RGX:DismissColorPicker()
        if debugContent then debugContent:Hide() end

        for i = 1, #self.tabs do
            if self.tabs[i] then
                self.tabs[i]:SetActive(i == index)
            end
            if self.contents[i] then
                self.contents[i]:SetShown(i == index)
                if i == index then
                    local content = self.contents[i]
                    local tabInfo = self.tabs[i] and self.tabs[i]._tabInfo
                    if not content._built or content._dirty then
                        withPanelTheme(function()
                            if content._dirty then
                                ClearContent(content)
                                content._dirty = nil
                            end
                            if tabInfo and type(tabInfo.content) == "function" then
                                local clock = type(debugprofilestop) == "function" and debugprofilestop or nil
                                local buildStart = clock and clock()
                                local ok, err = pcall(tabInfo.content, CreateAddHelper(content))
                                TracePanel("builds", ok and "built" or "could not build", tostring(tabInfo.text or ""))
                                if clock then
                                    self.tabBuildTimings = self.tabBuildTimings or {}
                                    local spent = clock() - buildStart
                                    self.tabBuildTimings[i] = spent
                                    if spent > 250 then
                                        RGX:Debug(string.format("[RGXOptions] %s tab built in %.0fms", tostring(tabInfo.text), spent))
                                    end
                                end
                                content._built = ok
                                if not ok then
                                    RGX:Error("[RGXOptions] " .. tostring(tabInfo.text) .. " tab build failed: " .. tostring(err))
                                    ClearContent(content)
                                end
                            else
                                content._built = true
                            end
                            ReflowScrollContent(content)
                        end)
                    elseif type(content.Refresh) == "function" then
                        withPanelTheme(function()
                            pcall(content.Refresh, content)
                            ReflowScrollContent(content)
                        end)
                    end
                    if tabInfo and type(tabInfo.onSelect) == "function" then
                        pcall(tabInfo.onSelect)
                    end
                end
            end
        end
        local selected = self.tabs[index]
        if selected and self._activeTab ~= index then
            TracePanel("navigation", "opened", tostring(selected._tabInfo.text or ""))
        end
        self._activeTab = index
    end

    function panel:SelectTabByName(name)
        for i, tab in ipairs(self.tabs) do
            if tab.text and tab.text:GetText() == name then
                self:SelectTab(i)
                return
            end
        end
    end

    -- A consumer may show a preview-selected subpage inside the current tab.
    -- Keep its content visible while clearing the tab-row active state.
    function panel:ClearTabHighlight()
        for _, tab in ipairs(self.tabs) do tab:SetActive(false) end
    end

    function panel:InvalidateAllTabs()
        for _, content in ipairs(self.contents) do
            content._dirty = true
        end
    end

    function panel:Refresh()
        QueueBannerBuild()

        withPanelTheme(function()
            for i, content in ipairs(self.contents) do
                if content:IsShown() then
                    if content._dirty then
                        local tabInfo = self.tabs[i] and self.tabs[i]._tabInfo
                        if tabInfo then
                            ClearContent(content)
                            content._dirty = nil
                            if type(tabInfo.content) == "function" then
                                local ok = pcall(tabInfo.content, CreateAddHelper(content))
                                content._built = ok == true
                                if not ok then ClearContent(content) end
                            end
                        end
                    elseif type(content.Refresh) == "function" then
                        pcall(content.Refresh, content)
                    end
                    ReflowScrollContent(content)
                end
            end
        end)
    end

    -- Apply a theme at runtime and repaint the panel's own chrome without
    -- leaking it into the shared global theme: the theme is scoped (save/apply/
    -- restore) exactly like construction, then the accent line (accent color
    -- only when the theme opts in with accentHeader, else primary), version
    -- label and tab styling (primary color) are re-derived from the panel's
    -- normalized theme. Bound color controls repaint through their own
    -- Refresh; content rebuilds pick up the theme through withPanelTheme.
    function panel:SetTheme(theme)
        if not D then return end
        local prevPrimary = D.Theme.primary
        local prevAccent  = D.Theme.accent
        D:SetTheme(theme)
        self.theme = { primary = D.Theme.primary, accent = D.Theme.accent }
        if type(theme) == "table" and theme.accentHeader then
            self.theme.accentHeader = true
        end
        D.Theme.primary = prevPrimary
        D.Theme.accent  = prevAccent

        local pr, pg, pb = GetTabPrimary(self, D)
        if self._versionText then self._versionText:SetTextColor(pr, pg, pb) end
        if self._accentLine then self._accentLine:SetColorTexture(GetHeaderLineColor(self, D)) end

        local active = self._activeTab or -1
        for i, tab in ipairs(self.tabs) do
            if tab and type(tab.SetActive) == "function" then
                tab:SetActive(i == active)
            end
        end
    end

    local function ExtractCategoryID(category)
        if type(category) ~= "table" then
            return nil
        end

        if type(category.GetID) == "function" then
            local ok, id = pcall(category.GetID, category)
            if ok and type(id) == "number" then
                return id
            end
        end

        if type(category.ID) == "number" then
            return category.ID
        end

        if type(category.GetOrder) == "function" then
            local ok, id = pcall(category.GetOrder, category)
            if ok and type(id) == "number" then
                return id
            end
        end
    end

    -- A sidebar title may carry an inline icon ("|Tpath:16:16|t Name"). The
    -- client stores that markup in the category name but does not always match
    -- it when opening the category by name, so keep a plain form for lookups.
    local function PlainCategoryName(name)
        if type(name) ~= "string" then return nil end
        local plain = name:gsub("|T[^|]*|t%s*", "")
        plain = plain:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
        return plain ~= "" and plain or nil
    end

    function panel:ResolveCategoryID()
        if self._categoryID ~= nil then
            return self._categoryID
        end

        local directID = ExtractCategoryID(self._category)
        if directID ~= nil then
            self._categoryID = directID
            return directID
        end

        if Settings and type(Settings.GetCategory) == "function" then
            local names = {
                self.settingsCategoryName,
                PlainCategoryName(self.settingsCategoryName),
                self.name,
                opts.categoryName,
                opts.title,
                tAddonName,
            }

            for _, categoryName in ipairs(names) do
                if type(categoryName) == "string" and categoryName ~= "" then
                    local ok, category = pcall(Settings.GetCategory, categoryName)
                    if ok and category then
                        local id = ExtractCategoryID(category)
                        if id ~= nil then
                            self._category = self._category or category
                            self._categoryID = id
                            return id
                        end
                    end
                end
            end
        end
    end

    local function TryOpenToCategory(target)
        if not target or not Settings or type(Settings.OpenToCategory) ~= "function" then
            return false
        end

        local ok, result = pcall(Settings.OpenToCategory, target)

        -- Some client builds return nil even when the Settings panel opens.
        -- Treat only an explicit error/false as failure so we do not continue
        -- into protected Blizzard panel fallbacks after a successful open.
        return ok and result ~= false
    end

    local function TryLegacyOpen(settingsPanel)
        if type(InterfaceOptionsFrame_OpenToCategory) ~= "function" or not settingsPanel then
            return false
        end

        -- Blizzard's legacy path often needs two calls to select the category.
        local okFirst = pcall(InterfaceOptionsFrame_OpenToCategory, settingsPanel)
        local okSecond = pcall(InterfaceOptionsFrame_OpenToCategory, settingsPanel)
        return okFirst or okSecond
    end

local function DeferOptionsOpen(fn)
  -- Zero delay means "next frame", not "next timer tick". The framework timer
  -- queue updates on a coarse cadence, so After(0) could wait up to a full
  -- tick before the panel even started opening (#49/#61).
  if C_Timer and type(C_Timer.After) == "function" then
    C_Timer.After(0, fn)
  elseif RGX and type(RGX.After) == "function" then
    RGX:After(0, fn, "Options:DeferOptionsOpen")
  else
    fn()
  end
end

    -- Visibility must include the host: a Settings page can remain shown
    -- internally even while the containing Settings window is hidden.
    function panel:Close()
        local host = self
        if self._settingsEmbedded then
            if SettingsPanel and SettingsPanel:IsShown() then host = SettingsPanel
            elseif InterfaceOptionsFrame and InterfaceOptionsFrame:IsShown() then host = InterfaceOptionsFrame end
        end
        RGX:SafeHide(host)
    end

    function panel:Toggle()
        if self:IsVisible() then self:Close() else self:Open() end
    end

    -- ── Open ──────────────────────────────────────────────────────────────────
    function panel:Open()
        if InCombatLockdown and InCombatLockdown() then
            RGX:Debug("[RGXOptions] Options open queued until combat ends")
            if RGX and type(RGX.QueueForCombat) == "function" then
                return RGX:QueueForCombat(function()
                    return panel:Open()
                end)
            end
            return false
        end

        if opts.openInSettings ~= false and not self._rgxOpeningDeferred and not self._rgxOpeningNow then
            self._rgxOpeningDeferred = true
            DeferOptionsOpen(function()
                if self then
                    self._rgxOpeningDeferred = nil
                    self._rgxOpeningNow = true
                    self:Open()
                    self._rgxOpeningNow = nil
                end
            end)
            return true
        end

        local opened = false
        -- Where an open spends its time (#49/#61): category lookup, the open call, and showing. Read with
        -- panel.openTimings; an open over the slow threshold also reports its phases to the debug log.
        local clock = type(debugprofilestop) == "function" and debugprofilestop or nil
        local started = clock and clock() or 0
        local timings = { category = 0, open = 0, show = 0, total = 0 }
        local mark = started

        if opts.openInSettings ~= false then
            local categoryID = self:ResolveCategoryID()
            if clock then local now = clock(); timings.category = now - mark; mark = now end
            local categoryName = self.settingsCategoryName or self.name
            local canOpenCategory = Settings and type(Settings.OpenToCategory) == "function"

            if canOpenCategory and categoryID ~= nil then
                opened = TryOpenToCategory(categoryID)
            end

            -- A category id can go stale when the client rebuilds its settings
            -- list (observed on Classic Era after the window is closed). Drop the
            -- cached id and resolve once more before falling back to names.
            if canOpenCategory and not opened and categoryID ~= nil then
                self._category, self._categoryID = nil, nil
                local fresh = self:ResolveCategoryID()
                if fresh ~= nil and fresh ~= categoryID then
                    opened = TryOpenToCategory(fresh)
                end
            end

            if canOpenCategory and not opened and categoryName then
                opened = TryOpenToCategory(categoryName)
            end

            -- The sidebar title carries inline icon markup; the client does not
            -- always match that name, so retry with the plain title.
            if canOpenCategory and not opened then
                local plain = PlainCategoryName(categoryName)
                if plain and plain ~= categoryName then
                    opened = TryOpenToCategory(plain)
                end
            end

            if canOpenCategory and not opened then
                local host = _G.SettingsPanel or _G.InterfaceOptionsFrame
                if type(host) == "table" and type(host.IsShown) == "function" then
                    -- The call can report failure while the page did open, or
                    -- leave the host closed after it was dismissed. Show the host
                    -- that owns this page rather than opening nothing at all.
                    if host:IsShown() then
                        opened = true
                    elseif type(host.Show) == "function" then
                        -- Only a page parented under the host renders when it
                        -- shows; a detached panel keeps the standalone path.
                        local node, embedded = self, false
                        while node do
                            if node == host then embedded = true break end
                            node = node.GetParent and node:GetParent() or nil
                        end
                        if embedded then
                            host:Show()
                            opened = host:IsShown() and true or false
                        end
                    end
                end
            end

            if not canOpenCategory and not opened then
                opened = TryLegacyOpen(self)
            end

            if canOpenCategory and not opened then
                RGX:Debug("[RGXOptions] Settings.OpenToCategory failed for", categoryName or categoryID)
                return false
            end
        end
        if clock then local now = clock(); timings.open = now - mark; mark = now end

        if not opened then
            self:ClearAllPoints()
            self:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
            self:Show()
        end
        if clock then
            local now = clock()
            timings.show = now - mark
            timings.total = now - started
            if timings.total > 250 then
                RGX:Debug(string.format("[RGXOptions] open took %.0fms: category %.0fms, open %.0fms, show %.0fms",
                    timings.total, timings.category, timings.open, timings.show))
            end
        end
        self.openTimings = timings

        -- Track hosting so the close button can tell floating panels
        -- (safe to hide) from Settings-canvas hosting (canvas owns chrome).
        self._settingsEmbedded = opened and true or false
        if closeBtn then closeBtn:SetShown(not self._settingsEmbedded) end
    end

    panel:SetScript("OnShow", function(self)
        -- Settings-canvas hosting: Blizzard re-parents the category panel into
        -- its own canvas container. Fill it so the panel IS the canvas page;
        -- a fixed-size centered panel inside the canvas shows the container's
        -- own frame and background as a visible border around ours.
        local parent = self:GetParent()
        if parent and parent ~= UIParent and not self._settingsEmbedded then
            self._settingsEmbedded = true
            self:ClearAllPoints()
            self:SetAllPoints(parent)
            if closeBtn then closeBtn:Hide() end
        end
        if #self.tabs > 0 and not self._activeTab and not (debugContent and debugContent:IsShown()) then
            local initialTab = opts.initialTab or 1
            local function selectInitialTab()
                if self:IsShown() and not self._activeTab and not (debugContent and debugContent:IsShown()) then
                    self:SelectTab(initialTab)
                end
            end

            RunSoon(0, selectInitialTab)
        else
            QueueBannerBuild()
        end
    end)

    -- ── Register with WoW Settings ────────────────────────────────────────────
    -- ── Live theme changes ────────────────────────────────────────────────────────
    -- Redraw the panel in the theme and style active now: the chrome boxes, the tab row, the header colours
    -- and title, the banner and every tab's content (rebuilt lazily; the open tab at once).
    -- Tab buttons are skinned for one style when they are made, and frames cannot be destroyed, so they are kept per
    -- style and reused: a colour change re-uses the same buttons and a style change makes one set per style at most,
    -- instead of a new set (and new leaked frames) on every theme change.
    panel._tabPool = panel._tabPool or {}
    local function RebuildTabs()
        for key in pairs(rowGroups) do rowGroups[key] = nil end
        local rowHidden = ShouldHideTabRow(#panel.tabs)
        tabArea:SetHeight(rowHidden and 1 or GetTabContainerHeight(GetRowCount(panel.tabs, maxPerRow)))
        if rowHidden then tabBg:Hide() else tabBg:Show() end
        local styleKey = (D and type(D.GetStyleId) == "function" and D:GetStyleId()) or "default"
        local oldKey = panel._tabStyleKey
        panel._tabPool[oldKey] = panel._tabPool[oldKey] or {}
        for i, old in ipairs(panel.tabs) do panel._tabPool[oldKey][i] = old end
        local pool = panel._tabPool[styleKey] or {}
        panel._tabStyleKey = styleKey
        for i, old in ipairs(panel.tabs) do
            local info = old._tabInfo
            local wasShown = old:IsShown()
            old:Hide()
            local row = math.ceil(i / maxPerRow)
            local col = ((i - 1) % maxPerRow) + 1
            local btn = pool[i]
            if not (btn and btn._tabInfo == info) then
                btn = CreateTabButton(tabArea, info and info.text or "", i, row, col, panel, info and info.icon, addonKey)
            else
                btn.tabRow, btn.tabCol = row, col
                if btn.SetActive then btn:SetActive(false) end
            end
            btn._tabInfo = info
            if rowHidden or not wasShown then btn:Hide() else btn:Show() end
            panel.tabs[i] = btn
            rowGroups[row] = rowGroups[row] or {}
            table.insert(rowGroups[row], btn)
        end
        RepositionTabs()
    end

    function panel:Retheme()
        if not D then return end
        if not self._brand then
            -- No brand: the panel follows the framework's shared theme and style.
            self.style = type(D.GetStyleId) == "function" and D:GetStyleId() or self.style
        end
        withPanelTheme(function()
            RestyleChromeBox(container, D)
            RestyleChromeBox(header, D)
            for _, content in ipairs(self.contents) do RestyleChromeBox(content, D) end
            RebuildTabs()
            if self._titleText and self._titleResolver then self._titleText:SetText(self._titleResolver()) end
        end)
        if type(self.theme) == "table" then self:SetTheme(self.theme) end
        for _, content in ipairs(self.contents) do
            if content._built then content._dirty = true end
        end
        if self.bannerFrame and self._bannerBuilt then
            ClearContent(self.bannerFrame)
            self._bannerBuilt = false
            QueueBannerBuild()
        end
        if debugContent then
            debugContent._dirty = true
            if debugContent:IsShown() then BuildDebugContent() end
        end
        if self._activeTab then self:SelectTab(self._activeTab) end
    end

    do
        -- Deferred one frame: a control on the page may be the one that changed the theme.
        local function onThemeChanged() RunSoon(0, function() panel:Retheme() end) end
        if panel._brand then
            panel._brand:OnChange(onThemeChanged)
        elseif D and type(D.OnThemeChanged) == "function" and opts.theme == nil and opts.colors == nil
            and opts.style == nil then
            -- A panel with no brand and no theme of its own (the framework's settings page) follows the shared
            -- theme; a panel that passed its own theme or style keeps it.
            D:OnThemeChanged(onThemeChanged)
        end
    end

    if opts.registerInSettings == false then
        panel._category = panel
    elseif type(Settings) == "table"
        and type(Settings.RegisterCanvasLayoutCategory) == "function"
        and type(Settings.RegisterAddOnCategory) == "function" then
        -- Both calls are required: registering a canvas without its category
        -- leaves the panel unreachable, so a partial Settings API falls back
        -- to the legacy registration path below instead.
        local cat = Settings.RegisterCanvasLayoutCategory(panel, panel.settingsCategoryName)
        Settings.RegisterAddOnCategory(cat)
        panel._category = cat
        panel._categoryID = ExtractCategoryID(cat)
    else
        -- Classic / pre-10.x
        panel.name = panel.settingsCategoryName
        if InterfaceOptions_AddCategory then
            InterfaceOptions_AddCategory(panel)
        end
        panel._category = panel
    end

    -- Normalize and cache the panel's theme (accepting named or array colors)
    -- now that all tabs and chrome exist, so runtime SetTheme and tab styling
    -- have a canonical value before the global theme is restored below.
    if type(panel.theme) == "table" then
        panel:SetTheme(panel.theme)
    end

    panel:Hide()

    if type(UISpecialFrames) == "table" and panel.GetName and panel:GetName() then
        table.insert(UISpecialFrames, panel:GetName())
    end

    -- Restore the previous global theme (see save above).
    if _prevPrimary then D.Theme.primary = _prevPrimary end
    if _prevAccent  then D.Theme.accent  = _prevAccent  end

    return panel
end

-- ── Standard options card ────────────────────────────────────────────────────
-- The settings every RGX addon offers, in one card, under the same storage keys, so every mod behaves alike:
--   minimapIconEnabled  show the minimap button           (opts.minimap = false omits both launcher rows)
--   addonMenu           list the addon in Blizzard's Addons minimap menu
--   chatOutput          print messages to chat            (read by RGX:CreateChat)
--   loginMessage        print a loaded message at login   (read by RGX:CreateChat)
-- Absent keys mean on. opts: storage (table, required), minimap (the minimap button, or a function returning it
-- because the button may not exist yet), labels (override any string for localisation), title, onChange(key, value).

local STANDARD_LABELS = {
    title = "General",
    description = "Minimap button, Addons menu and chat messages.",
    minimap = "Show the minimap button",
    addonMenu = "Show in the Addons menu",
    chat = "Print messages to chat",
    login = "Print a loaded message at login",
}

local function CreateStandardCard(UI, parent, opts, declarative)
    opts = opts or {}
    local labels = {}
    for key, text in pairs(STANDARD_LABELS) do labels[key] = (opts.labels and opts.labels[key]) or text end
    local storage = opts.storage
    if type(storage) ~= "table" then
        error("RGX UI: CreateStandardCard needs opts.storage (the addon's saved-variables table)", 2)
    end

    local function Changed(key, value)
        if type(opts.onChange) == "function" then pcall(opts.onChange, key, value) end
    end
    local function Button()
        local button = opts.minimap
        if type(button) == "function" then button = button() end
        return button
    end
    local function Tick(target, label, key, onChange)
        local widget = UI:CreateCheckbox(target.content, label, {
            storage = storage, key = key, default = true, align = "right",
            onChange = function(value) if onChange then onChange(value) end; Changed(key, value) end,
        })
        target.flow:Add(widget, { fill = true })
    end

    local chat
    if declarative and opts.loginMessage ~= false then
        chat = UI:CreateCard(parent, {
            title = opts.labels and opts.labels.chatTitle or "Chat",
            switch = { storage = storage, key = "chatOutput", default = true,
                onChange = function(value) Changed("chatOutput", value) end },
        })
        Tick(chat, labels.login, "loginMessage")
        chat:AutoHeight()
        if opts.minimap == false then return chat end
    end
    local card = UI:CreateCard(parent, { title = opts.title or labels.title })
    if opts.description ~= false then
        card.flow:Add(UI:CreateLabel(card.content, { text = labels.description, size = "small", color = "muted", wrap = true }), { fill = true })
    end

    if opts.minimap ~= false then
        Tick(card, labels.minimap, opts.minimapEnabledKey or "minimapIconEnabled", function(value)
            local button = Button()
            if button and button.SetVisible then button:SetVisible(value) end
        end)
        -- Do not offer a launcher preference on clients without the menu.
        local compartment = _G.AddonCompartmentFrame
        if not declarative and compartment and type(compartment.RegisterAddon) == "function" then
            Tick(card, labels.addonMenu, "addonMenu", function(value)
                local button = Button()
                if button and button.SetCompartmentVisible then button:SetCompartmentVisible(value) end
            end)
        end
    end
    if not chat then
        Tick(card, labels.chat, "chatOutput")
        if opts.loginMessage ~= false then Tick(card, labels.login, "loginMessage") end
    end
    card:AutoHeight()
    return card, chat
end

-- ── Inject into RGXUI once it's available ────────────────────────────────────
-- controls.lua runs first and sets up RGXUI; this file extends it.

local function Inject()
    local UI = _G.RGXUI
    if not UI then return false end
    UI.CreateOptionsPanel = function(self, opts)
        -- opts.style builds the whole panel, header and content, in that interface style (for example
        -- "materialround") without changing the operator's global choice.
        local D = GetDesign()
        if type(opts) == "table" and type(opts.addonBrand) == "table" and type(opts.addonBrand.Build) == "function" then
            -- A brand builds the panel in its resolved theme and style; the panel follows it live from then on.
            local brand = opts.addonBrand
            return brand:Build(function()
                if opts.theme == nil then
                    local theme = brand:Resolve()
                    opts.theme = { primary = theme.primary, accent = theme.accent }
                end
                return CreateOptionsPanel(self, opts)
            end)
        end
        local style = type(opts) == "table" and opts.style or nil
        local id = style and D and type(D.ResolveStyle) == "function" and D:ResolveStyle(style) or nil
        if id and type(D.WithStyle) == "function" and D:GetStyleId() ~= id then
            return D:WithStyle(id, function() return CreateOptionsPanel(self, opts) end)
        end
        return CreateOptionsPanel(self, opts)
    end
    -- Give any button the active style's tab look and colour it for its state (for addons with their own tab
    -- row, so their tabs match the framework's in every style).
    --   UI:SkinTab(button)                      once, when the button is built (inside the addon's brand)
    --   UI:PaintTab(button, "active"|"hover"|"idle"[, primary])
    UI.SkinTab = function(self, btn)
        local D = GetDesign()
        if not (D and btn) then return btn end
        return SkinTabButton(btn, D)
    end
    UI.PaintTab = function(self, btn, state, primary)
        local D = GetDesign()
        if not (D and btn and btn.bg and btn.border) then return end
        local pr, pg, pb
        if type(primary) == "table" then pr, pg, pb = primary[1], primary[2], primary[3] else pr, pg, pb = D:Unpack("primary") end
        if btn._clientTab then btn._clientTab(state == "active") end
        if state == "active" then
            btn.bg:SetColorTexture(D:Unpack("hover"))
            btn.border:SetBackdropBorderColor(pr, pg, pb)
            if btn.text then btn.text:SetTextColor(pr, pg, pb) end
        elseif state == "hover" then
            btn.border:SetBackdropBorderColor(pr, pg, pb)
            if btn.text then btn.text:SetTextColor(pr, pg, pb) end
        else
            local sr, sg, sb = D:Unpack("surface")
            btn.bg:SetColorTexture(sr, sg, sb, 0.90)
            btn.border:SetBackdropBorderColor(D:Unpack("border"))
            if btn.text then btn.text:SetTextColor(D:Unpack("subtext")) end
        end
    end
    UI.CreateStandardCard = function(self, parent, opts, declarative)
        return CreateStandardCard(self, parent, opts, declarative)
    end
    UI._BuildAddonOptionTabs = BuildAddonOptionTabs
    return true
end

-- controls.lua loads before this file, so inject immediately in normal loads.
-- Keep an event-bus fallback for unusual load-order changes without creating
-- another raw event frame.
if not Inject() then
    RGX:RegisterEvent("ADDON_LOADED", function(_, name)
        if name == addonName and Inject() then
            RGX:UnregisterEvent("ADDON_LOADED", "RGX_UIOptionsInject")
        end
    end, "RGX_UIOptionsInject")
end
