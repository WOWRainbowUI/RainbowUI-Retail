--[[
    RGX-Framework - Dropdowns Module

    Generic dropdown helpers for WoW addons. Designed to be a first-class
    dropdown library: nested menus, auto-width, inline buttons, icons,
    separators, and headers — all driven by a simple item table.

    Quick start:
        local Drops = RGX:GetDropdowns()

        -- Simple nested dropdown
        local dd = Drops:CreateNestedDropdown(parent, {
            label = "Choose Sound",
            width = 300,
            items = {
                { text = "Sounds",  children = {
                    { text = "Fanfare",  value = "fanfare"  },
                    { text = "Chime",    value = "chime"    },
                }},
                { isSeparator = true },
                { text = "None", value = "" },
            },
            onChange = function(value, item) print("selected:", value) end,
        })

        -- Inline button per item (e.g. preview/play button)
        local dd = Drops:CreateNestedDropdown(parent, {
            items = sounds,
            onButtonCreated = function(buttonFrame, item)
                local preview = Drops:AddInlineButton(buttonFrame, {
                    text = "▶",
                    width = 34, height = 16,
                    onClick = function() PlaySound(item.soundID) end,
                })
            end,
            autoWidth = { minWidth = 260, leftInset = 10 },
        })

    Utility functions (work on any UIDropDownMenu):
        Drops:ForceWidth(level, minWidth, leftInset, opts)
        Drops:GetListFrame(level)
        Drops:ShortenLabel(text, maxChars)
--]]

local _, Dropdowns = ...
local RGX = _G.RGXFramework

if not RGX then
    error("RGX Dropdowns: RGX-Framework not loaded")
    return
end

Dropdowns.name    = "dropdowns"
Dropdowns.version = "2.0.0"

local _dropdownCounter = 0

-- Inline Play/Stop buttons added by the onPreview option of CreateNestedDropdown.
local PREVIEW_KEY = "rgxPreviewBtn"

-- WoW measures buttons as listFrame:GetWidth() - (BORDER * 2)
local BORDER_THICKNESS = UIDROPDOWNMENU_BORDER_THICKNESS or 15
local BORDER_PAD       = BORDER_THICKNESS * 2

local function EnsureDropDownAPI()
    if type(UIDropDownMenu_Initialize) == "function"
        and type(UIDropDownMenu_AddButton) == "function"
        and type(UIDropDownMenu_CreateInfo) == "function"
        and type(ToggleDropDownMenu) == "function" then
        return true
    end

    local loadAddon = nil
    if C_AddOns and type(C_AddOns.LoadAddOn) == "function" then
        loadAddon = C_AddOns.LoadAddOn
    elseif type(LoadAddOn) == "function" then
        loadAddon = LoadAddOn
    end

    if loadAddon then
        pcall(loadAddon, "Blizzard_UIDropDownMenu")
        pcall(loadAddon, "Blizzard_Deprecated")
    end

    return type(UIDropDownMenu_Initialize) == "function"
        and type(UIDropDownMenu_AddButton) == "function"
        and type(UIDropDownMenu_CreateInfo) == "function"
        and type(ToggleDropDownMenu) == "function"
end

local function SetDropdownText(dropdown, text)
    if RGX and type(RGX.SafeUIDropDownMenu_SetText) == "function" then
        return RGX:SafeUIDropDownMenu_SetText(dropdown, text)
    end
    if type(UIDropDownMenu_SetText) == "function" then
        UIDropDownMenu_SetText(dropdown, text)
        return true
    end
    return false
end

local function InitializeDropdown(dropdown, initializer, displayMode)
    if RGX and type(RGX.SafeUIDropDownMenu_Initialize) == "function" then
        return RGX:SafeUIDropDownMenu_Initialize(dropdown, initializer, displayMode)
    end
    if type(UIDropDownMenu_Initialize) == "function" then
        UIDropDownMenu_Initialize(dropdown, initializer, displayMode)
        return true
    end
    return false
end

local function EnableDropdown(dropdown)
    if RGX and type(RGX.SafeUIDropDownMenu_EnableDropDown) == "function" then
        return RGX:SafeUIDropDownMenu_EnableDropDown(dropdown)
    end
    if type(UIDropDownMenu_EnableDropDown) == "function" then
        UIDropDownMenu_EnableDropDown(dropdown)
        return true
    end
    return false
end

local function DisableDropdown(dropdown)
    if RGX and type(RGX.SafeUIDropDownMenu_DisableDropDown) == "function" then
        return RGX:SafeUIDropDownMenu_DisableDropDown(dropdown)
    end
    if type(UIDropDownMenu_DisableDropDown) == "function" then
        UIDropDownMenu_DisableDropDown(dropdown)
        return true
    end
    return false
end

local function CloseMenus()
    if RGX and type(RGX.SafeCloseDropDownMenus) == "function" then
        return RGX:SafeCloseDropDownMenus()
    end
    if type(CloseDropDownMenus) == "function" then
        CloseDropDownMenus()
        return true
    end
    return false
end

--[[============================================================================
    ITEM NORMALIZATION
============================================================================]]

local function CopyItem(item)
    if type(item) ~= "table" then return nil end

    local copy = {}
    for k, v in pairs(item) do
        if k == "children" and type(v) == "table" then
            local children = {}
            for i, child in ipairs(v) do
                children[i] = CopyItem(child)
            end
            copy.children = children
        else
            copy[k] = v
        end
    end

    -- UIDropDownMenu compatibility layer
    -- Normalize old schema fields to RGXDropdowns schema
    local originalText = copy.text
    local originalValue = copy.value

    copy.text = copy.text or copy.label or copy.name or ""

    -- Handle legacy value fields
    if copy.value == nil then
        if copy.arg1 ~= nil then
            copy.value = copy.arg1
            RGX:Debug("Dropdowns:Normalize", "Converted arg1->value", tostring(copy.arg1))
        elseif copy.font ~= nil then
            copy.value = copy.font
            RGX:Debug("Dropdowns:Normalize", "Converted font->value", tostring(copy.font))
        elseif copy.name ~= nil and copy.path ~= nil then
            copy.value = copy.name
            RGX:Debug("Dropdowns:Normalize", "Converted name->value", tostring(copy.name))
        end
    end

    -- Log normalization if values changed
    if (originalText ~= copy.text or originalValue ~= copy.value) then
        RGX:Debug("Dropdowns:Normalize", "Item text:", tostring(originalText), "->", tostring(copy.text), "value:", tostring(originalValue), "->", tostring(copy.value))
    end

    -- Convert menuList to children
    if copy.menuList then
        copy.children = copy.children or copy.menuList
        copy.menuList = nil
    end

    -- Recursively normalize children
    if type(copy.children) == "table" then
        copy.children = Dropdowns:NormalizeItems(copy.children)
    end

    -- Preserve legacy callback as onClick wrapper
    if copy.func and not copy.onClick then
        local func = copy.func
        copy.onClick = function() func(copy, copy.arg1, copy.arg2, nil) end
    end

    return copy
end

function Dropdowns:NormalizeItems(items)
    if type(items) ~= "table" then return {} end
    local out = {}
    for _, item in ipairs(items) do
        local c = CopyItem(item)
        if c then out[#out + 1] = c end
    end
    return out
end

--[[============================================================================
    LAYOUT UTILITIES (usable on any UIDropDownMenu)
============================================================================]]

--- Get the WoW dropdown list frame for a given menu level.
function Dropdowns:GetListFrame(level)
    return _G["DropDownList" .. (level or 1)]
        or _G["LibDropDownMenu_List" .. (level or 1)]
end

--- Truncate text to maxChars, appending "..." if needed.
function Dropdowns:ShortenLabel(text, maxChars)
    if type(text) ~= "string" then return "", false end
    if #text <= maxChars then return text, false end
    return string.sub(text, 1, maxChars - 3) .. "...", true
end

--[[
    ForceWidth(level, minWidth, leftInset, opts)

    Auto-size a UIDropDownMenu list frame + buttons after WoW renders them.
    Runs deferred via RGX:After(0) so it fires after UIDropDownMenu_AddButton.

    opts:
        inlineKeys  (table of strings) — button field names for inline widgets
                    e.g. { "rgxPreviewBtn", "rgxDeleteBtn" }
        compactRight (bool) — anchor inline buttons just after label text
                    instead of right-aligning them (default false)
        countKey    (string) — field name for a count label widget
]]
-- Applies one ForceWidth layout pass to a list frame. Separate from ForceWidth so it
-- can run synchronously from the list frame's OnShow (no one-frame overflow flash)
-- as well as on the next frame.
local function ApplyListLayout(listFrame, p)
    local maxButtons = UIDROPDOWNMENU_MAXBUTTONS or 32

    -- Pass 1: measure widest content needed
    local neededContent = (p.minWidth or 200) - BORDER_PAD
    local visible = 0
    for i = 1, maxButtons do
        local btn = _G[listFrame:GetName() .. "Button" .. i]
        if btn and btn:IsShown() then
            visible = visible + 1
            local nt          = _G[btn:GetName() .. "NormalText"]
            local expandArrow = _G[btn:GetName() .. "ExpandArrow"]
            local tw          = nt and math.ceil(nt:GetStringWidth() or 0) or 0
            local countLabel  = p.countKey and btn[p.countKey]
            local cw          = (countLabel and countLabel:IsShown())
                                and math.ceil(countLabel:GetStringWidth() or 0) or 0
            local hasArrow    = expandArrow and expandArrow:IsShown()

            -- measure rightmost inline widget
            local inlineW = 0
            for _, key in ipairs(p.inlineKeys) do
                if btn[key] and btn[key]:IsShown() then
                    inlineW = math.max(inlineW, btn[key]:GetWidth() or 0)
                end
            end

            local rightRes = inlineW > 0 and (inlineW + 14)
                or (hasArrow and 14 or 6) + (cw > 0 and (cw + 6) or 0)
            neededContent = math.max(neededContent, p.leftInset + tw + rightRes)
        end
    end

    if visible == 0 then return end

    -- Pass 2: apply widths and re-anchor
    local btnWidth   = neededContent
    local frameWidth = neededContent + BORDER_PAD
    listFrame:SetWidth(frameWidth)

    for i = 1, maxButtons do
        local btn = _G[listFrame:GetName() .. "Button" .. i]
        if btn and btn:IsShown() then
            btn:SetWidth(btnWidth)
            local nt          = _G[btn:GetName() .. "NormalText"]
            local expandArrow = _G[btn:GetName() .. "ExpandArrow"]
            local countLabel  = p.countKey and btn[p.countKey]
            local hasArrow    = expandArrow and expandArrow:IsShown()
            local hasCount    = countLabel and countLabel:IsShown()

            -- Find rightmost visible inline widget
            local inlineBtn = nil
            for _, key in ipairs(p.inlineKeys) do
                if btn[key] and btn[key]:IsShown() then
                    inlineBtn = btn[key]
                    break
                end
            end

            if inlineBtn then
                if p.compactRight and nt then
                    local tw = math.ceil(nt:GetStringWidth() or 0)
                    inlineBtn:ClearAllPoints()
                    inlineBtn:SetPoint("LEFT", btn, "LEFT", p.leftInset + tw + 4, 0)
                else
                    inlineBtn:ClearAllPoints()
                    inlineBtn:SetPoint("RIGHT", btn, "RIGHT", -6, 0)
                end
            end

            if nt then
                nt:ClearAllPoints()
                nt:SetPoint("LEFT", btn, "LEFT", p.leftInset, 0)
                nt:SetJustifyH("LEFT")
                if hasCount and countLabel then
                    if hasArrow and expandArrow then
                        expandArrow:ClearAllPoints()
                        expandArrow:SetPoint("RIGHT", btn, "RIGHT", -3, 0)
                        countLabel:ClearAllPoints()
                        countLabel:SetPoint("RIGHT", expandArrow, "LEFT", -4, 0)
                    else
                        countLabel:ClearAllPoints()
                        countLabel:SetPoint("RIGHT", btn, "RIGHT", -6, 0)
                    end
                    nt:SetPoint("RIGHT", countLabel, "LEFT", -6, 0)
                elseif not inlineBtn and not p.compactRight then
                    nt:SetPoint("RIGHT", btn, "RIGHT", hasArrow and -16 or -6, 0)
                end
            end

            if expandArrow and not hasCount and not inlineBtn then
                expandArrow:ClearAllPoints()
                expandArrow:SetPoint("RIGHT", btn, "RIGHT", -3, 0)
            end
        end
    end
end

-- Dropdown list frames are shared by every addon's menus, so the skin and the
-- re-layout only apply while a menu opened by a ForceWidth caller is showing.
local SKIN_PARTS = { "Border", "MenuBackdrop", "Backdrop" }

local function SetNativeChromeAlpha(listFrame, alpha)
    local name = listFrame:GetName()
    for _, part in ipairs(SKIN_PARTS) do
        local frame = rawget(listFrame, part) or (name and _G[name .. part])
        if frame and frame.SetAlpha then frame:SetAlpha(alpha) end
    end
end

local function ApplyListTheme(listFrame, colors)
    local D = RGX and RGX.GetDesign and RGX:GetDesign()
    colors = colors or {}
    local function token(key, fr, fg, fb)
        -- An addon palette passed through ForceWidth's `skin` option wins over
        -- the shared design tokens, so a menu matches its addon's own frames.
        local override = colors[key]
        if type(override) == "table" then return override[1], override[2], override[3] end
        if D and D.Unpack then
            local r, g, b = D:Unpack(key)
            if r then return r, g, b end
        end
        return fr, fg, fb
    end

    local skin = listFrame._rgxSkin
    if not skin then
        skin = CreateFrame("Frame", nil, listFrame, "BackdropTemplate")
        -- Inset from the list frame so the skin hugs the rows instead of the
        -- 15px native border zone.
        skin:SetPoint("TOPLEFT", listFrame, "TOPLEFT", 6, -6)
        skin:SetPoint("BOTTOMRIGHT", listFrame, "BOTTOMRIGHT", -6, 6)
        skin:SetFrameLevel(listFrame:GetFrameLevel())
        skin:SetBackdrop({
            bgFile = "Interface\\Buttons\\WHITE8x8",
            edgeFile = "Interface\\Buttons\\WHITE8x8",
            tile = false, edgeSize = 1,
            insets = { left = 0, right = 0, top = 0, bottom = 0 },
        })
        listFrame._rgxSkin = skin
    end
    local sr, sg, sb = token("surface", 0.08, 0.10, 0.13)
    local alpha = type(colors.surface) == "table" and colors.surface[4] or 0.98
    skin:SetBackdropColor(sr, sg, sb, alpha)
    skin:SetBackdropBorderColor(token("border", 0.14, 0.20, 0.28))
    skin:Show()
    SetNativeChromeAlpha(listFrame, 0)
    listFrame._rgxThemed = true
end

local function RestoreListTheme(listFrame)
    if not listFrame._rgxThemed then return end
    if listFrame._rgxSkin then listFrame._rgxSkin:Hide() end
    SetNativeChromeAlpha(listFrame, 1)
    listFrame._rgxThemed = nil
end

-- Run fn in the owning addon's brand (its live colours and style) when the dropdown has one.
local function InBrand(owner, fn)
    local brand = owner and rawget(owner, "_rgxBrand")
    if type(brand) == "table" and type(brand.Build) == "function" then
        local ok = pcall(brand.Build, brand, fn)
        if ok then return end
    end
    fn()
end

local function ReapplyIfOwned(listFrame)
    local layout = listFrame._rgxLayout
    if layout and layout.owner ~= nil and layout.owner == _G.UIDROPDOWNMENU_OPEN_MENU then
        ApplyListLayout(listFrame, layout)
        InBrand(layout.owner, function() ApplyListTheme(listFrame, layout.skin) end)
    else
        RestoreListTheme(listFrame)
    end
end

local function HookListFrame(listFrame)
    if listFrame._rgxHooked then return end
    listFrame._rgxHooked = true
    listFrame:HookScript("OnShow", function(self) ReapplyIfOwned(self) end)
    listFrame:HookScript("OnHide", function(self)
        self._rgxLayout = nil
        RestoreListTheme(self)
    end)
end

local sizeHookInstalled = false
local function InstallSizeHook(self_ref)
    if sizeHookInstalled or type(hooksecurefunc) ~= "function" then return end
    if type(_G.UIDropDownMenu_RefreshDropDownSize) ~= "function" then return end
    sizeHookInstalled = true
    -- The client re-sizes rows from its own measurements after selection/refresh,
    -- which would drop the reserved inline-button width again.
    hooksecurefunc("UIDropDownMenu_RefreshDropDownSize", function(listFrame)
        if listFrame and listFrame._rgxLayout then ReapplyIfOwned(listFrame) end
    end)
end

function Dropdowns:ForceWidth(level, minWidth, leftInset, opts)
    opts = opts or {}
    local layout = {
        minWidth     = minWidth,
        leftInset    = leftInset or 10,
        inlineKeys   = opts.inlineKeys or {},
        compactRight = opts.compactRight == true,
        countKey     = opts.countKey,
        skin         = opts.skin,
        owner        = _G.UIDROPDOWNMENU_OPEN_MENU,
    }
    local self_ref = self

    local early = self:GetListFrame(level)
    if early then
        early._rgxLayout = layout
        HookListFrame(early)
        InstallSizeHook(self)
    end

    RGX:After(0, function()
        local listFrame = self_ref:GetListFrame(level)
        if not listFrame or not listFrame:IsShown() then return end
        listFrame._rgxLayout = layout
        HookListFrame(listFrame)
        ApplyListLayout(listFrame, layout)
        if layout.owner ~= nil then InBrand(layout.owner, function() ApplyListTheme(listFrame, layout.skin) end) end
    end)
end

--[[============================================================================
    INLINE BUTTON HELPER
============================================================================]]

--[[
    AddInlineButton(buttonFrame, opts) -> Button

    Attaches a small inline button to an existing UIDropDownMenu button frame.
    The button persists across re-renders of the same menu slot — call Show()
    after each UIDropDownMenu_AddButton call that should show it, and Hide() on
    slots that should not.

    opts:
        key      (string)   — field name on buttonFrame (default "rgxInlineBtn")
        text     (string)   — button label
        width    (number)   — default 34
        height   (number)   — default 16
        onClick  (function) — called with (buttonFrame) on click
        tooltip  (string)   — GameTooltip text
]]
function Dropdowns:AddInlineButton(buttonFrame, opts)
    opts = opts or {}
    local key     = opts.key or "rgxInlineBtn"
    local existing = buttonFrame[key]

    if not existing then
        existing = CreateFrame("Button", nil, buttonFrame, "BackdropTemplate")
        existing:SetSize(opts.width or 34, opts.height or 16)
        existing:SetBackdrop({
            bgFile   = "Interface\\Buttons\\WHITE8x8",
            edgeFile = "Interface\\Buttons\\WHITE8x8",
            tile = false, edgeSize = 1,
            insets = {left=0, right=0, top=0, bottom=0}
        })
        -- Theme from the design system, matching the dropdown trigger (surface, border, primary on hover).
        local D = RGX and RGX.GetDesign and RGX:GetDesign()
        local function token(name, fr, fg, fb)
            local colors = existing._rgxColors
            local override = colors and colors[name]
            if type(override) == "table" then return override[1], override[2], override[3] end
            if D and D.Unpack then
                local r, g, b = D:Unpack(name)
                if r then return r, g, b end
            end
            return fr, fg, fb
        end
        local lbl = existing:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        lbl:SetAllPoints()
        lbl:SetJustifyH("CENTER")
        existing.label = lbl
        local function restState(btn)
            local sr, sg, sb = token("surface", 0.08, 0.10, 0.13)
            btn:SetBackdropColor(sr, sg, sb, 0.95)
            btn:SetBackdropBorderColor(token("border", 0.14, 0.20, 0.28))
            lbl:SetTextColor(token("text", 0.91, 0.91, 0.93))
        end
        existing._rgxRest = restState
        restState(existing)

        existing:HookScript("OnEnter", function(btn)
            btn:SetBackdropBorderColor(token("primary", 0, 0.9, 1))
        end)
        existing:HookScript("OnLeave", function(btn) restState(btn) end)

        existing:HookScript("OnLeave", function() GameTooltip:Hide() end)
        buttonFrame[key] = existing
        -- Native menu rows are recycled by other dropdowns after closing.
        -- An inline action must be explicitly shown for its new row owner.
        buttonFrame:HookScript("OnHide", function() existing:Hide() end)
    end

    -- Update per-call properties
    -- opts.colors = { surface = {r,g,b}, border = {r,g,b}, primary = {r,g,b}, text = {r,g,b} }
    -- lets an addon match the button to its own palette.
    existing._rgxColors = opts.colors
    if existing._rgxRest then existing._rgxRest(existing) end
    existing.label:SetText(opts.text or "")
    if opts.width  then existing:SetSize(opts.width,  existing:GetHeight()) end
    if opts.height then existing:SetSize(existing:GetWidth(), opts.height)  end

    existing:SetScript("OnClick", function()
        if type(opts.onClick) == "function" then opts.onClick(buttonFrame) end
    end)

    if opts.tooltip then
        existing:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText(opts.tooltip)
            GameTooltip:Show()
        end)
    else
        existing:SetScript("OnEnter", nil)
    end

    existing:Show()
    return existing
end

--- Hide all inline buttons with the given key on every visible slot.
function Dropdowns:HideInlineButtons(level, key)
    key = key or "rgxInlineBtn"
    local listFrame = self:GetListFrame(level)
    if not listFrame then return end
    local maxButtons = UIDROPDOWNMENU_MAXBUTTONS or 32
    for i = 1, maxButtons do
        local btn = _G[listFrame:GetName() .. "Button" .. i]
        if btn and btn[key] then btn[key]:Hide() end
    end
end

--[[============================================================================
    NESTED DROPDOWN WIDGET
============================================================================]]

--[[
    CreateNestedDropdown(parent, opts) -> holder

    opts:
        label           (string)
        width           (number)           — holder frame width
        buttonWidth     (number)           — UIDropDownMenu inner button width
        value           (any)              — initially selected value
        placeholder     (string)           — text when nothing selected
        items           (table|function)   — flat or nested item list, or fn(holder)
        onChange        (fn(value, item, holder))
        getItemText     (fn(item, value, holder)) -> string
        getValueText    (fn(value, holder)) -> string
        isItemChecked   (fn(item, value, holder)) -> bool
        onButtonCreated (fn(buttonFrame, item)) — called after each AddButton for
                        leaf items; use Drops:AddInlineButton here
        autoWidth       (table)            — { minWidth, leftInset, opts }
                        triggers ForceWidth on each open
        onPreview       (fn(value, item, holder)) - Play/Stop button on each leaf with a value.
                        Forces the UIDropDownMenu path. Set item.preview = false to skip a row.
        previewLabel    (string)  - default "Play"
        previewStopLabel(string)  - default "Stop"
        isPreviewing    (fn(value, item, holder)) -> bool - chooses Play or Stop

    Item fields:
        text        (string)
        value       (any)
        label       (string)   — alias for text
        children    (table)    — sub-items (triggers nested sub-menu)
        icon        (string)   — texture path shown as left icon
        colorCode   (string)   — WoW color escape, e.g. "|cFF00FF00"
        isSeparator (bool)     — horizontal divider (no value, not selectable)
        isHeader    (bool)     — styled category label (bold, not checkable)
        disabled    (bool)
        notCheckable(bool)
        tooltipTitle(string)
        tooltipText (string)
        keepOpen    (bool)     — don't CloseDropDownMenus on select
        preview     (bool)     - false hides this leaf's Play button (onPreview)
        keepShownOnClick(bool) — UIDropDownMenu-compatible alias for keepOpen
]]
-- ─────────────────────────────────────────────────────────────────────────────
-- MenuUtil path (TWW / Midnight 12.x).
--
-- Prefer the modern menu description API when its selection template is
-- available. Legacy APIs remain client capabilities, not guarantees derived
-- from a flavor name. Neither path establishes protected-action/taint safety.
-- ─────────────────────────────────────────────────────────────────────────────

-- The open menu of a modern dropdown, drawn in the owning addon's brand. RGX Framework and RGX Material Round
-- put their own box (square or rounded, the brand's ring) behind the rows and hide the client's menu
-- background; WoW Classic and WoW Forever keep the client's menu, which is already the game's look. Menu frames
-- are pooled and reused by every addon, so the skin comes off again when the menu is released.
local function SkinMenu(menu, owner)
    if type(menu) ~= "table" or not menu.GetRegions then return end
    InBrand(owner, function()
        local D = RGX:GetDesign()
        if not D or (D.UsesClientArt and D:UsesClientArt()) then return end
        local hidden = {}
        for _, region in ipairs({ menu:GetRegions() }) do
            if region.GetAlpha and region:IsShown() then
                hidden[#hidden + 1] = { region, region:GetAlpha() }
                region:SetAlpha(0)
            end
        end
        menu._rgxHiddenRegions = hidden
        local skin = D:CreateFrame(menu, { color = "surface", borderColor = "ring", radius = 6, role = false })
        skin:SetPoint("TOPLEFT", menu, "TOPLEFT", 0, 0)
        skin:SetPoint("BOTTOMRIGHT", menu, "BOTTOMRIGHT", 0, 0)
        if skin.SetFrameLevel and menu.GetFrameLevel then skin:SetFrameLevel(math.max(0, menu:GetFrameLevel() - 1)) end
        if skin.EnableMouse then skin:EnableMouse(false) end
        menu._rgxMenuSkin = skin
    end)
end

local function UnskinMenu(menu)
    if type(menu) ~= "table" then return end
    if menu._rgxMenuSkin then
        menu._rgxMenuSkin:Hide()
        if menu._rgxMenuSkin.SetParent then menu._rgxMenuSkin:SetParent(nil) end
        menu._rgxMenuSkin = nil
    end
    for _, pair in ipairs(menu._rgxHiddenRegions or {}) do
        pair[1]:SetAlpha(pair[2])
    end
    menu._rgxHiddenRegions = nil
end

-- Private test hooks (tools/ci/style-matrix-check.mjs): not part of the public API.
Dropdowns._SkinMenu, Dropdowns._UnskinMenu = SkinMenu, UnskinMenu

local function HasMenuUtil()
    return _G.MenuUtil ~= nil and type(_G.MenuUtil.CreateContextMenu) == "function"
end

local _hasModernDropdownTemplate = nil
local function HasModernDropdownTemplate()
    -- WowStyle1ArrowDropdownTemplate is the new selection dropdown widget.
    -- We can probe its existence by trying to create one; the template is
    -- registered globally as soon as UIParent loads on a TWW+ client.
    if _hasModernDropdownTemplate ~= nil then
        return _hasModernDropdownTemplate
    end
    if not HasMenuUtil() then return false end
    local probe = pcall(CreateFrame, "DropdownButton", nil, UIParent, "WowStyle1ArrowDropdownTemplate")
    _hasModernDropdownTemplate = probe == true
    return _hasModernDropdownTemplate
end

function Dropdowns:CreateNestedDropdown_MenuUtil(parent, opts)
    opts = opts or {}
    parent = parent or UIParent

    local holder = CreateFrame("Frame", nil, parent)
    holder:SetSize(opts.width or 260, opts.height or 56)

    holder.label = holder:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    holder.label:SetPoint("TOPLEFT", 0, 0)
    holder.label:SetText(opts.label or "Select")
    -- Field labels follow the theme's primary colour instead of the client's
    -- gold GameFontNormal default, matching section titles and brand labels.
    local labelDesign = RGX.GetDesign and RGX:GetDesign()
    if labelDesign then holder.label:SetTextColor(labelDesign:Unpack("primary")) end

    holder.value = opts.value

    _dropdownCounter = _dropdownCounter + 1
    holder.dropdown = CreateFrame("DropdownButton", "RGXDropdown_" .. _dropdownCounter, holder, "WowStyle1ArrowDropdownTemplate")
    holder.dropdown:SetPoint("TOPLEFT", holder.label, "BOTTOMLEFT", 0, -2)
    holder.dropdown:SetWidth(opts.buttonWidth or 210)
    if type(holder.dropdown.SetDefaultText) == "function" then
        holder.dropdown:SetDefaultText(opts.placeholder or "Select")
    end

    -- Item helpers (same names/shapes as the legacy path so the holder is
    -- API-compatible with Fonts:CreateFontDropdown and similar callers).
    function holder:GetItems()
        if type(opts.items) == "function" then
            return Dropdowns:NormalizeItems(opts.items(self))
        end
        return Dropdowns:NormalizeItems(opts.items)
    end

    function holder:GetItemText(item)
        if type(opts.getItemText) == "function" then
            return opts.getItemText(item, self.value, self) or ""
        end
        return item and (item.text or item.label or tostring(item.value or "")) or ""
    end

    function holder:GetValueText(value)
        if type(opts.getValueText) == "function" then
            return opts.getValueText(value, self) or ""
        end
        local function findText(items)
            for _, item in ipairs(items) do
                if item.value == value then return self:GetItemText(item) end
                if type(item.children) == "table" then
                    local n = findText(item.children)
                    if n then return n end
                end
            end
        end
        return findText(self:GetItems()) or opts.placeholder or "Select"
    end

    -- Locate an item by value across the (possibly nested) tree, so onChange
    -- can receive the same `(value, item, holder)` arguments as the legacy
    -- dropdown — callers like Fonts and PB2 rely on the item being passed.
    local function FindItemByValue(items, target)
        for _, item in ipairs(items or {}) do
            if item.value == target then return item end
            if type(item.children) == "table" then
                local found = FindItemByValue(item.children, target)
                if found then return found end
            end
        end
        return nil
    end

    -- Generator runs every time the menu opens, so radio "checked" state
    -- always reflects the current holder.value.
	local _genCalledOnce = false
	local function generator(_, rootDescription)
		if not _genCalledOnce then
			_genCalledOnce = true
			local items = holder:GetItems()
			local leafCount, groupCount = 0, 0
			for _, it in ipairs(items or {}) do
				if type(it.children) == "table" and #it.children > 0 then groupCount = groupCount + 1 else leafCount = leafCount + 1 end
			end
			RGX:Debug("RGXDropdown:generator first call, items=" .. #items .. " groups=" .. groupCount .. " leafs=" .. leafCount)
		end
		-- Draw the open menu in the addon's brand, and take the skin off when the pooled menu is released.
		if type(rootDescription.AddMenuAcquiredCallback) == "function" then
			rootDescription:AddMenuAcquiredCallback(function(menu) SkinMenu(menu, holder) end)
		end
		if type(rootDescription.AddMenuReleasedCallback) == "function" then
			rootDescription:AddMenuReleasedCallback(function(menu) UnskinMenu(menu) end)
		end
		local function isSelected(value) return holder.value == value end
        local function setSelected(value)
            holder.value = value
            holder:Refresh(value)
            local item = FindItemByValue(holder:GetItems(), value)
            if type(opts.onChange) == "function" then
                opts.onChange(value, item, holder)
            end
        end

            local function addItems(items, parentDesc)
                for _, item in ipairs(items or {}) do
                    local element
                    if item.isSeparator then
                        parentDesc:CreateDivider()
                    elseif item.isHeader then
                        element = parentDesc:CreateTitle(holder:GetItemText(item))
                    elseif type(item.children) == "table" and #item.children > 0 then
                        -- Submenu: a button whose own description we add children to.
                        element = parentDesc:CreateButton(holder:GetItemText(item))
                        addItems(item.children, element)
                    else
                        -- Leaf. Selectable items (with a value, not flagged
                        -- notCheckable) become radios; everything else becomes a
                        -- plain button that fires onChange like the legacy path.
                        if item.value ~= nil and item.notCheckable ~= true then
                            element = parentDesc:CreateRadio(holder:GetItemText(item), isSelected, setSelected, item.value)
                        else
                            local label = holder:GetItemText(item)
                            element = parentDesc:CreateButton(label, function()
                                if type(opts.onChange) == "function" then
                                    opts.onChange(item.value, item, holder)
                                end
                            end)
                        end
                    end
                    if element and type(opts.onButtonCreated) == "function" and type(element.AddInitializer) == "function" then
                        element:AddInitializer(function(button, description, menu)
                            opts.onButtonCreated(button, item)
                        end)
                    end
                end
            end

        addItems(holder:GetItems(), rootDescription)
        
        if type(opts.menuHeight) == "number" and type(rootDescription.SetScrollMode) == "function" then
            rootDescription:SetScrollMode(opts.menuHeight)
        end
        if type(opts.menuWidth) == "number" and type(rootDescription.SetMinimumWidth) == "function" then
            rootDescription:SetMinimumWidth(opts.menuWidth)
        end
    end

    holder.dropdown:SetupMenu(generator)

    function holder:Refresh(value)
        if value ~= nil then self.value = value end
        local text = self:GetValueText(self.value)
        -- OverrideText pins the displayed label regardless of which radio is
        -- currently selected; useful for getValueText callers (e.g. fonts)
        -- that format the displayed label differently from the menu items.
        if type(self.dropdown.OverrideText) == "function" then
            self.dropdown:OverrideText(text)
        end
    end

    function holder:SetEnabled(enabled)
        local on = enabled ~= false
        self.label:SetAlpha(on and 1 or 0.6)
        if type(self.dropdown.SetEnabled) == "function" then
            self.dropdown:SetEnabled(on)
        end
        self.dropdown:SetAlpha(on and 1 or 0.45)
    end

    holder:Refresh(holder.value)
    return holder
end

-- ─────────────────────────────────────────────────────────────────────────────
-- Legacy UIDropDownMenu path (Classic Era / Cata Classic / MoP Classic).
-- Used as a fallback when MenuUtil is unavailable.
-- ─────────────────────────────────────────────────────────────────────────────

function Dropdowns:CreateNestedDropdown_Legacy(parent, opts)
    opts = opts or {}
    parent = parent or UIParent

    if not EnsureDropDownAPI() then
        RGX:Debug("RGXDropdowns: UIDropDownMenu API unavailable")
        return nil
    end

    local holder = CreateFrame("Frame", nil, parent)
    holder:SetSize(opts.width or 260, opts.height or 56)

    holder.label = holder:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    holder.label:SetPoint("TOPLEFT", 0, 0)
    holder.label:SetText(opts.label or "Select")
    -- Field labels follow the theme's primary colour instead of the client's
    -- gold GameFontNormal default, matching section titles and brand labels.
    local labelDesign = RGX.GetDesign and RGX:GetDesign()
    if labelDesign then holder.label:SetTextColor(labelDesign:Unpack("primary")) end

    holder.value = opts.value

    _dropdownCounter = _dropdownCounter + 1
    holder.dropdown = CreateFrame("Frame", "RGXDropdown_" .. _dropdownCounter, holder, "UIDropDownMenuTemplate")
    holder.dropdown:SetPoint("TOPLEFT", holder.label, "BOTTOMLEFT", -18, -2)
    if type(UIDropDownMenu_SetWidth) == "function" then
        UIDropDownMenu_SetWidth(holder.dropdown, opts.buttonWidth or 210)
    elseif holder.dropdown.SetWidth then
        holder.dropdown:SetWidth((opts.buttonWidth or 210) + 40)
    end

    -- Item helpers
    function holder:GetItems()
        if type(opts.items) == "function" then
            return Dropdowns:NormalizeItems(opts.items(self))
        end
        return Dropdowns:NormalizeItems(opts.items)
    end

    function holder:GetItemText(item)
        if type(opts.getItemText) == "function" then
            return opts.getItemText(item, self.value, self) or ""
        end
        return item and (item.text or item.label or tostring(item.value or "")) or ""
    end

    function holder:GetValueText(value)
        if type(opts.getValueText) == "function" then
            return opts.getValueText(value, self) or ""
        end
        local function findText(items)
            for _, item in ipairs(items) do
                if item.value == value then return self:GetItemText(item) end
                if type(item.children) == "table" then
                    local n = findText(item.children)
                    if n then return n end
                end
            end
        end
        return findText(self:GetItems()) or opts.placeholder or "Select"
    end

    function holder:IsItemChecked(item)
        if type(opts.isItemChecked) == "function" then
            return opts.isItemChecked(item, self.value, self) == true
        end
        return item and item.value == self.value
    end

    function holder:Select(item)
        if not item then return end
        self.value = item.value
        SetDropdownText(self.dropdown, self:GetValueText(self.value))
        if type(opts.onChange) == "function" then
            opts.onChange(item.value, item, self)
        end
        if not item.keepOpen and not item.keepShownOnClick then
            CloseMenus()
        end
    end

    local autoW = opts.autoWidth

    -- String-key registry for sub-menu children (TWW UIDropDownMenu compat:
    -- table references in menuList may not survive the callback round-trip).
    holder._menuData = {}
    local menuKeyCounter = 0

    -- Play/Stop state. Only used when opts.onPreview is set.
    local onPreview = opts.onPreview
    local previewLabel = opts.previewLabel or "Play"
    local previewStopLabel = opts.previewStopLabel or "Stop"
    local isPreviewing = opts.isPreviewing
    holder._previewButtons = {}

    local function previewTextFor(item)
        if type(isPreviewing) == "function" and isPreviewing(item.value, item, holder) then
            return previewStopLabel
        end
        return previewLabel
    end

    -- The row that UIDropDownMenu_AddButton has just created on this level.
    local function lastButtonAt(level)
        local listFrame = Dropdowns:GetListFrame(level)
        if not listFrame or not listFrame.numButtons then return nil end
        return _G[listFrame:GetName() .. "Button" .. listFrame.numButtons]
    end

    local function addItems(items, level)
        -- List rows are shared by every open UIDropDownMenu and recycled between opens, so
        -- clear Play buttons left by any earlier menu, including one from another dropdown.
        Dropdowns:HideInlineButtons(level, PREVIEW_KEY)
        for _, item in ipairs(items or {}) do
            local info = UIDropDownMenu_CreateInfo()

            -- Separator
            if item.isSeparator then
                info.isSeparator   = true
                info.notCheckable  = true
                info.disabled      = true
                UIDropDownMenu_AddButton(info, level)
                -- no onButtonCreated for separators

            -- Header
            elseif item.isHeader then
                info.isTitle       = true
                info.text          = holder:GetItemText(item)
                info.notCheckable  = true
                info.disabled      = true
                UIDropDownMenu_AddButton(info, level)

            -- Sub-menu group
            elseif type(item.children) == "table" and #item.children > 0 then
                info.text          = holder:GetItemText(item)
                info.notCheckable  = item.notCheckable ~= false
                info.hasArrow      = true
                info.disabled      = item.disabled
                info.tooltipTitle  = item.tooltipTitle
                info.tooltipText   = item.tooltipText
                if item.icon       then info.icon = item.icon end
                if item.colorCode  then info.colorCode = item.colorCode end
                menuKeyCounter = menuKeyCounter + 1
                local key = "m" .. menuKeyCounter
                holder._menuData[key] = item.children
                info.menuList = key
                UIDropDownMenu_AddButton(info, level)

            -- Leaf item
            else
                info.text          = holder:GetItemText(item)
                info.notCheckable  = item.notCheckable
                if info.notCheckable == nil then
                    info.notCheckable = item.value == nil
                end
                if not info.notCheckable then
                    info.checked = holder:IsItemChecked(item)
                end
                info.disabled      = item.disabled
                info.tooltipTitle  = item.tooltipTitle
                info.tooltipText   = item.tooltipText
                if item.icon       then info.icon = item.icon end
                if item.colorCode  then info.colorCode = item.colorCode end
                info.func = function()
                    holder:Select(item)
                end
                info.keepShownOnClick = item.keepShownOnClick or item.keepOpen
                UIDropDownMenu_AddButton(info, level)

                -- Let the caller attach inline buttons
                if type(opts.onButtonCreated) == "function" then
                    local listFrame = Dropdowns:GetListFrame(level)
                    if listFrame then
                        local maxButtons = UIDROPDOWNMENU_MAXBUTTONS or 32
                        for i = maxButtons, 1, -1 do
                            local btn = _G[listFrame:GetName() .. "Button" .. i]
                            if btn and btn:IsShown() then
                                opts.onButtonCreated(btn, item)
                                break
                            end
                        end
                    end
                end

                -- Play/Stop button. A leaf with a value gets one unless item.preview is false.
                if onPreview and item.value ~= nil and item.preview ~= false then
                    local row = lastButtonAt(level)
                    if row then
                        local preview = Dropdowns:AddInlineButton(row, {
                            key = PREVIEW_KEY,
                            text = previewTextFor(item),
                            width = 34,
                            height = 16,
                            onClick = function(rowFrame)
                                onPreview(item.value, item, holder)
                                local inline = rowFrame[PREVIEW_KEY]
                                if inline and inline.label then
                                    inline.label:SetText(previewTextFor(item))
                                end
                            end,
                        })
                        preview.item = item
                        holder._previewButtons[#holder._previewButtons + 1] = preview
                    end
                end
            end
        end

        -- Auto-width after all items added at this level. Play buttons take row width too,
        -- so the preview key is reserved here and consumers do not list it in autoWidth.opts.
        if autoW or onPreview then
            local fo = autoW and autoW.opts or {}
            local inlineKeys = {}
            for _, key in ipairs(fo.inlineKeys or {}) do
                inlineKeys[#inlineKeys + 1] = key
            end
            if onPreview then
                inlineKeys[#inlineKeys + 1] = PREVIEW_KEY
            end
            Dropdowns:ForceWidth(level,
                (autoW and autoW.minWidth) or 200,
                (autoW and autoW.leftInset) or 10,
                { inlineKeys = inlineKeys, countKey = fo.countKey, compactRight = fo.compactRight })
        end
    end

    InitializeDropdown(holder.dropdown, function(_, level, menuList)
        level = level or 1
        if level == 1 then
            -- Rebuild data registry fresh on every open (consumer-proven pattern).
            -- Prevents stale key accumulation and ensures TWW compat.
            holder._menuData = {}
            menuKeyCounter = 0
            holder._previewButtons = {}
            addItems(holder:GetItems(), level)
        else
            local children = type(menuList) == "table" and menuList
                or (holder._menuData and holder._menuData[menuList])
            if type(children) == "table" then
                addItems(children, level)
            end
        end
    end)

    function holder:Refresh(value)
        if value ~= nil then self.value = value end
        SetDropdownText(self.dropdown, self:GetValueText(self.value))
    end

    -- Re-read Play/Stop labels, for example after the consumer's playback ends.
    function holder:RefreshPreviews()
        for _, preview in ipairs(self._previewButtons or {}) do
            if preview:IsShown() and preview.label and preview.item then
                preview.label:SetText(previewTextFor(preview.item))
            end
        end
    end

    function holder:SetEnabled(enabled)
        local on = enabled ~= false
        self.label:SetAlpha(on and 1 or 0.6)
        DisableDropdown(self.dropdown)
        if on then EnableDropdown(self.dropdown) end
        self.dropdown:SetAlpha(on and 1 or 0.45)
    end

    holder:Refresh(holder.value)
    return holder
end

-- A consumer's retail trigger is a visual overlay for an existing nested dropdown.
-- The existing MenuUtil / UIDropDownMenu menus still own items and selection;
-- only the visible button changes. Consumers opt in per control.
function Dropdowns:ApplyRetailTrigger(holder, opts)
    local D = RGX:GetDesign()
    local native = holder.dropdown
    local trigger = CreateFrame("Button", nil, holder, "BackdropTemplate")
    trigger:SetFrameLevel(native:GetFrameLevel() + 1)
    trigger:SetSize(opts.buttonWidth or 180, 22)
    if opts.label == "" then
        trigger:SetPoint("TOPLEFT", holder, "TOPLEFT", 0, -2)
    else
        trigger:SetPoint("TOPLEFT", holder.label, "BOTTOMLEFT", 0, -5)
    end
    -- The trigger is drawn in the active interface style: the style's own surface, hover and ring colours (taken
    -- when it is built, inside the mod's own theme scope), as a framed or rounded box when the style shapes its
    -- controls, otherwise as the flat backdrop.
    local surface, hoverFill, ringColor, primary = { D:Unpack("surface") }, { D:Unpack("hover") }, { D:Unpack("border") }, { D:Unpack("primary") }
    local paintFill, paintRing
    local clientArt = D.UsesClientArt and D:UsesClientArt()
    if clientArt then
        -- WoW Classic / WoW Forever: the client's own input-box frame (left cap, middle, right cap) and the
        -- client's scroll-down arrow; the client highlight lights it on hover.
        local coords = { { 0, 0.0625 }, { 0.0625, 0.9375 }, { 0.9375, 1 } }
        local parts = {}
        for i, c in ipairs(coords) do
            local tex = trigger:CreateTexture(nil, "BACKGROUND")
            tex:SetTexture("Interface\\Common\\Common-Input-Border")
            tex:SetTexCoord(c[1], c[2], 0, 0.625)
            parts[i] = tex
        end
        parts[1]:SetPoint("TOPLEFT"); parts[1]:SetPoint("BOTTOMLEFT"); parts[1]:SetWidth(8)
        parts[3]:SetPoint("TOPRIGHT"); parts[3]:SetPoint("BOTTOMRIGHT"); parts[3]:SetWidth(8)
        parts[2]:SetPoint("TOPLEFT", parts[1], "TOPRIGHT"); parts[2]:SetPoint("BOTTOMRIGHT", parts[3], "BOTTOMLEFT")
        if trigger.SetHighlightTexture then trigger:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight", "ADD") end
        trigger.clientArt = true
        paintFill = function() end
        paintRing = function() end
    elseif D.IsRoundedControls and D:IsRoundedControls() and type(D.CreateRoundedShape) == "function" then
        local shape, paint = D:CreateRoundedShape(trigger, { parent = holder, level = math.max(0, (trigger:GetFrameLevel() or 1) - 1),
            radius = 6, color = "surface", borderColor = "border" })
        trigger.shape = shape
        paintFill = function(c) paint.fill(c[1], c[2], c[3], 1) end
        paintRing = function(c) paint.ring(c[1], c[2], c[3]) end
    else
        trigger:SetBackdrop({
            bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
            edgeFile = "Interface\\Buttons\\WHITE8x8",
            tile = true, tileSize = 16, edgeSize = 1,
            insets = { left = 1, right = 1, top = 1, bottom = 1 },
        })
        paintFill = function(c) trigger:SetBackdropColor(c[1], c[2], c[3], 0.96) end
        paintRing = function(c) trigger:SetBackdropBorderColor(c[1], c[2], c[3]) end
    end
    paintFill(surface)
    paintRing(ringColor)
    trigger:RegisterForClicks("LeftButtonUp")
    local justifyH = opts.justifyH
    if justifyH ~= "CENTER" and justifyH ~= "RIGHT" then justifyH = "LEFT" end
    local leftInset  = justifyH == "LEFT"  and 8  or (18)
    local rightInset = justifyH == "LEFT"  and -18 or (-8)
    local text = trigger:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    text:SetPoint("LEFT", leftInset, 0)
    text:SetPoint("RIGHT", rightInset, 0)
    text:SetJustifyH(justifyH)
    text:SetTextColor(D:Unpack("text"))
    if clientArt then
        local arrowTex = trigger:CreateTexture(nil, "OVERLAY")
        arrowTex:SetSize(16, 16)
        arrowTex:SetPoint("RIGHT", -3, 0)
        arrowTex:SetTexture("Interface\\ChatFrame\\UI-ChatIcon-ScrollDown-Up")
    else
        local arrow = trigger:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        arrow:SetPoint("RIGHT", -6, 0)
        arrow:SetText("v")
        arrow:SetTextColor(D:Unpack("subtext"))
    end

    -- Disable the original hit area; programmatic opening retains the native
    -- nested menu implementation and its radio/selection semantics.
    native:SetAlpha(0)
    if native.EnableMouse then native:EnableMouse(false) end
    trigger:SetScript("OnClick", function(self)
        if type(native.OpenMenu) == "function" then
            native:OpenMenu()
        elseif type(native.Click) == "function" then
            native:Click()
        elseif type(ToggleDropDownMenu) == "function" then
            ToggleDropDownMenu(1, nil, native, self, 0, 0)
        end
    end)
    trigger:SetScript("OnEnter", function() paintFill(hoverFill); paintRing(primary) end)
    trigger:SetScript("OnLeave", function() paintFill(surface); paintRing(ringColor) end)
    local function fitTrigger()
        local width = holder:GetWidth()
        if type(width) == "number" and width > 20 then
            trigger:SetWidth(width)
        end
    end
    fitTrigger()
    holder:HookScript("OnSizeChanged", fitTrigger)
    local refresh = holder.Refresh
    function holder:Refresh(value)
        refresh(self, value)
        text:SetText(self:GetValueText(self.value))
        native:SetAlpha(0)
    end
    local setEnabled = holder.SetEnabled
    function holder:SetEnabled(enabled)
        setEnabled(self, enabled)
        trigger:SetEnabled(enabled ~= false)
        trigger:SetAlpha(enabled ~= false and 1 or 0.45)
        native:SetAlpha(0)
    end
    holder.retailTrigger = trigger
    -- The old 56px holder reserved space below a 22px trigger. Size the
    -- labeled control to its actual content so containing cards can fit it.
    if not opts.height then
        local labelHeight = opts.label == "" and 0 or math.max(14, holder.label:GetHeight())
        holder:SetHeight(labelHeight + (opts.label == "" and 2 or 5) + trigger:GetHeight())
    end
    holder:Refresh(holder.value)
    return holder
end

function Dropdowns:CreateNestedDropdown(parent, opts)
    opts = opts or {}
    local holder
    -- Play buttons need UIDropDownMenu list frames, where ForceWidth reserves row width.
    -- MenuUtil rows expose no list frame, so onPreview always takes the legacy path.
    if HasModernDropdownTemplate() and opts.onPreview == nil then
        RGX:Debug("RGXDropdown: dispatching to MenuUtil path")
        holder = self:CreateNestedDropdown_MenuUtil(parent, opts)
    else
        RGX:Debug("RGXDropdown: dispatching to Legacy path")
        holder = self:CreateNestedDropdown_Legacy(parent, opts)
    end
    if holder then
        -- Remember the addon brand being built, so the open menu and list follow its live colours and style.
        local D = RGX and RGX.GetDesign and RGX:GetDesign()
        local brand = D and type(D.GetBuildBrand) == "function" and D:GetBuildBrand() or nil
        holder._rgxBrand = brand
        if holder.dropdown then holder.dropdown._rgxBrand = brand end
        -- Programmatic restoration is silent; only native menu selection
        -- dispatches onChange. Both menu implementations share this surface.
        function holder:SetValue(value) return self:Refresh(value) end
    end
    if holder and opts.triggerStyle == "retail" then
        return self:ApplyRetailTrigger(holder, opts)
    end
    return holder
end

--[[============================================================================
    CONTEXT MENU WIDGET
============================================================================]]

function Dropdowns:CreateContextMenu(opts)
    opts = opts or {}
    
    -- Context menus do not instantiate a selection DropdownButton. Their
    -- availability must not depend on that unrelated template probe.
    if HasMenuUtil() then
        local generator = function(owner, rootDescription)
            local items = type(opts.items) == "function" and opts.items() or opts.items
            items = Dropdowns:NormalizeItems(items)
            
            local function addItems(items, parentDesc)
                for _, item in ipairs(items or {}) do
                    local element
                    if item.isSeparator then
                        parentDesc:CreateDivider()
                    elseif item.isHeader then
                        element = parentDesc:CreateTitle(item.text or item.label or tostring(item.value or ""))
                    elseif type(item.children) == "table" and #item.children > 0 then
                        element = parentDesc:CreateButton(item.text or item.label or tostring(item.value or ""))
                        addItems(item.children, element)
                    else
                        local label = item.text or item.label or tostring(item.value or "")
                        if type(item.checked) == "function" or item.isNotRadio then
                            local isSelected = item.checked or function() return false end
                            local setSelected = item.func or function() end
                            if item.isNotRadio then
                                element = parentDesc:CreateCheckbox(label, isSelected, setSelected)
                            else
                                element = parentDesc:CreateRadio(label, isSelected, setSelected)
                            end
                        else
                            element = parentDesc:CreateButton(label, function()
                                if type(item.func) == "function" then item.func(item) end
                            end)
                        end
                    end
                    if element and type(opts.onButtonCreated) == "function" and type(element.AddInitializer) == "function" then
                        element:AddInitializer(function(button, description, menu)
                            opts.onButtonCreated(button, item)
                        end)
                    end
                end
            end
            addItems(items, rootDescription)
        end
        
        local parentRegion = opts.parentFrame or UIParent
        local menu = MenuUtil.CreateContextMenu(parentRegion, generator)
        if opts.anchor == "cursor" and menu then
            local x, y = GetCursorPosition()
            local s = UIParent:GetEffectiveScale()
            menu:ClearAllPoints()
            menu:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", x/s, y/s)
        end
        return menu
    else
        -- Legacy path
        if not EnsureDropDownAPI() then return nil end
        if not self._contextMenuFrame then
            self._contextMenuFrame = CreateFrame("Frame", "RGXContextMenuFrame", UIParent, "UIDropDownMenuTemplate")
            self._contextMenuFrame.displayMode = "MENU"
        end
        
        local items = type(opts.items) == "function" and opts.items() or opts.items
        items = Dropdowns:NormalizeItems(items)
        
        self._contextMenuFrame._menuData = {}
        local menuKeyCounter = 0
        
        local function addItems(items, level)
            for _, item in ipairs(items or {}) do
                local info = UIDropDownMenu_CreateInfo()
                if item.isSeparator then
                    info.isSeparator = true
                    info.notCheckable = true
                    info.disabled = true
                    UIDropDownMenu_AddButton(info, level)
                elseif item.isHeader then
                    info.isTitle = true
                    info.text = item.text or item.label or tostring(item.value or "")
                    info.notCheckable = true
                    info.disabled = true
                    UIDropDownMenu_AddButton(info, level)
                elseif type(item.children) == "table" and #item.children > 0 then
                    info.text = item.text or item.label or tostring(item.value or "")
                    info.notCheckable = item.notCheckable ~= false
                    info.hasArrow = true
                    info.disabled = item.disabled
                    menuKeyCounter = menuKeyCounter + 1
                    local key = "cm" .. menuKeyCounter
                    self._contextMenuFrame._menuData[key] = item.children
                    info.menuList = key
                    UIDropDownMenu_AddButton(info, level)
                else
                    info.text = item.text or item.label or tostring(item.value or "")
                    info.notCheckable = item.notCheckable
                    if info.notCheckable == nil then info.notCheckable = type(item.checked) ~= "function" end
                    if not info.notCheckable and type(item.checked) == "function" then
                        info.checked = item.checked()
                    end
                    info.isNotRadio = item.isNotRadio
                    info.disabled = item.disabled
                    info.keepShownOnClick = item.keepShownOnClick or item.keepOpen
                    info.func = function()
                        if type(item.func) == "function" then item.func(item) end
                    end
                    UIDropDownMenu_AddButton(info, level)
                    
                    if type(opts.onButtonCreated) == "function" then
                        local listFrame = Dropdowns:GetListFrame(level)
                        if listFrame then
                            local maxBtns = UIDROPDOWNMENU_MAXBUTTONS or 32
                            for i = maxBtns, 1, -1 do
                                local btn = _G[listFrame:GetName().."Button"..i]
                                if btn and btn:IsShown() then
                                    opts.onButtonCreated(btn, item)
                                    break
                                end
                            end
                        end
                    end
                end
            end
        end
        
        InitializeDropdown(self._contextMenuFrame, function(_, level, menuList)
            level = level or 1
            if level == 1 then
                self._contextMenuFrame._menuData = {}
                menuKeyCounter = 0
                addItems(items, level)
            else
                local children = self._contextMenuFrame._menuData[menuList]
                if children then addItems(children, level) end
            end
        end, "MENU")
        
        local x = opts.x or 0
        local y = opts.y or 0
        local anchor = opts.anchor or "cursor"
        ToggleDropDownMenu(1, nil, self._contextMenuFrame, anchor, x, y, items)
        return self._contextMenuFrame
    end
end

--[[============================================================================
    INITIALIZATION
============================================================================]]

function Dropdowns:Init()
    RGX:RegisterModule("dropdowns", self, { category = "library" })
    _G.RGXDropdowns = self
end

Dropdowns:Init()
