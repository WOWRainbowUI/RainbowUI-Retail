--[[
    RGX-Framework - Minimap Module

    One-call minimap button with circular drag, persistent angle, tooltip, and
    show/hide — shared across all RGX addons so no addon has to reimplement it.

    Suite icons: the framework ships round and square brand icons — use
    "Interface\\AddOns\\RGX-Framework\\media\\round.tga" for minimap buttons
    and "Interface\\AddOns\\RGX-Framework\\media\\square.tga" for header/panel
    icons so every RGX addon shares one identity.

    Quick start:
        local MM = RGX:GetMinimap()

        local btn = MM:Create({
            name         = "MyAddonMinimapButton",
            icon         = "Interface\\AddOns\\MyAddon\\media\\logo.tga",
            defaultAngle = 220,

            -- Flat storage (reads/writes storage[angleKey] and storage[enabledKey])
            storage    = MyAddonDB,
            angleKey   = "minimapAngle",    -- default "minimapAngle"
            enabledKey = "minimapEnabled",  -- default "minimapEnabled"

            -- OR custom callbacks (takes priority over storage)
            getAngle = function() return db.angle end,
            setAngle = function(v) db.angle = v end,

            tooltip = {
                title = "|cffFF8000My Addon|r",
                icon  = "Interface\\AddOns\\MyAddon\\media\\logo.tga",
                lines = {
                    { left = "|cff58be81Left-Click|r",  right = "Open options" },
                    { left = "|cff4ecdc4Drag|r",        right = "Move around minimap" },
                    { left = "|cffe74c3cCtrl+Right|r",  right = "Hide icon" },
                },
            },

            onLeftClick  = function(btn) MyAddon:OpenOptions() end,
            onRightClick = function(btn) MyAddon:OpenContextMenu(btn) end,
            onCtrlRight  = function(btn) btn:SetVisible(false) end,
        })

        -- After creating
        btn:SetVisible(true)

    Button API:
        btn:SetVisible(bool)   — show/hide + save enabled state
        btn:Toggle()           — flip visibility
        btn:PlaceAtAngle()     — reposition from saved angle (call after Show)
        btn:GetAngle()
        btn:SetAngle(deg)
        btn:SetIcon(icon)      — path string or fileID
        btn:IsShown()
        btn.frame              — the raw WoW Button frame

    LibDBIcon migration (one call, existing saved table):
        RGX:GetMinimap():CreateFromDataObject(name, object, db)
--]]

local Minimap = {}
local RGX = _G.RGXFramework

if not RGX then
    error("RGX Minimap: RGX-Framework not loaded")
    return
end

Minimap.name    = "minimap"
Minimap.version = "1.0.0"

-- Active button registry (by frame name)
Minimap._buttons = {}

--[[============================================================================
    INTERNAL HELPERS
============================================================================]]

local function CalcMinimapRadius()
    if not _G.Minimap then return 80 end
    return math.max(_G.Minimap:GetWidth() or 140, _G.Minimap:GetHeight() or 140) / 2 + 10
end

local function PlaceButton(frame, angleDeg)
    if not _G.Minimap then return end
    if frame._rgxSecure and InCombatLockdown() then return end
    -- A collector owns layout after reparenting; keep its anchors intact.
    if frame.GetParent and frame:GetParent() ~= _G.Minimap then return end
    local rad = math.rad(angleDeg or 220)
    local r   = CalcMinimapRadius()
    frame:ClearAllPoints()
    frame:SetPoint("CENTER", _G.Minimap, "CENTER", math.cos(rad) * r, math.sin(rad) * r)
end

local function AngleFromCursor()
    if not _G.Minimap then return 220 end
    local mx, my  = _G.Minimap:GetCenter()
    if not mx or not my then return 220 end
    local scale   = _G.Minimap:GetEffectiveScale()
    local cx, cy  = GetCursorPosition()
    cx, cy        = cx / scale, cy / scale
    local deg     = math.deg(math.atan2(cy - my, cx - mx))
    if deg < 0 then deg = deg + 360 end
    return deg
end

--[[============================================================================
    BUTTON WRAPPER
============================================================================]]

local Button = {}
Button.__index = Button

-- Durable per-button position store inside the framework's own
-- SavedVariables. An addon's own SavedVariables can be lost during client
-- crashes or storage wipes; the framework database survives those, so
-- minimap button positions recorded here are restored instead of resetting
-- to the default angle.
local function GetDurablePositions()
    local db = _G.RGXFrameworkDB
    if type(db) ~= "table" then return nil end
    if type(db.RGXMinimapPositions) ~= "table" then
        db.RGXMinimapPositions = {}
    end
    return db.RGXMinimapPositions
end

function Button:GetAngle()
    -- The durable framework store is the authoritative source for every
    -- consumer type. An addon's own SavedVariables (flat storage or
    -- profile-proxy callbacks) are the first thing a client crash or storage
    -- wipe loses; positions mirrored here survive. Read durable before any
    -- consumer-owned source so wins always come from the stickier store.
    if self._name then
        local durable = GetDurablePositions()
        if durable then
            local saved = tonumber(durable[self._name])
            if saved then
                if self._storage and self._angleKey then
                    self._storage[self._angleKey] = saved
                end
                return saved
            end
        end
    end
    if type(self._getAngle) == "function" then
        return self._getAngle() or self._defaultAngle
    end
    if self._storage and self._angleKey then
        return tonumber(self._storage[self._angleKey]) or self._defaultAngle
    end
    return self._defaultAngle
end

function Button:SetAngle(deg)
    self._angle = deg
    if type(self._setAngle) == "function" then
        self._setAngle(deg)
    elseif self._storage and self._angleKey then
        self._storage[self._angleKey] = deg
    end
    if self._name then
        local durable = GetDurablePositions()
        if durable then
            durable[self._name] = deg
        end
    end
end

function Button:PlaceAtAngle()
    PlaceButton(self.frame, self:GetAngle())
end

function Button:IsShown()
    return self.frame:IsShown()
end

function Button:Show()
    if self._secure and InCombatLockdown() then return false end
    self:PlaceAtAngle()
    self.frame:Show()
end

function Button:Hide()
    if self._secure and InCombatLockdown() then return false end
    self.frame:Hide()
end

function Button:Toggle()
    if self:IsShown() then
        self:SetVisible(false)
    else
        self:SetVisible(true)
    end
end

function Button:SetVisible(show)
    if self._secure and InCombatLockdown() then return false end
    if show then
        self:Show()
    else
        self:Hide()
    end
    -- Persist enabled state
    if type(self._setVisible) == "function" then
        self._setVisible(show)
    elseif self._storage and self._enabledKey then
        self._storage[self._enabledKey] = show and true or false
    end
    if type(self._onVisibilityChanged) == "function" then
        self._onVisibilityChanged(show, self)
    end
end

function Button:GetEnabled()
    if type(self._getVisible) == "function" then
        return self._getVisible() ~= false
    end
    if self._storage and self._enabledKey then
        local v = self._storage[self._enabledKey]
        return v ~= false
    end
    return true
end

function Button:SetIcon(icon)
    local kind = type(icon)
    if kind ~= "string" and kind ~= "number" then return false end
    if self.frame.icon then self.frame.icon:SetTexture(icon) end
    return true
end

-- Secure preparation applies to the next hardware left-click, never right-click.
function Button:SetItemAction(itemID)
    if not self._secure or InCombatLockdown() then return false end
    if itemID ~= nil and (type(itemID) ~= "number" or itemID <= 0 or itemID % 1 ~= 0) then
        return false
    end
    self.frame:SetAttribute("type1", itemID and "item" or nil)
    self.frame:SetAttribute("item1", itemID and ("item:" .. itemID) or nil)
    return true
end

--[[============================================================================
    TOOLTIP BUILDER
============================================================================]]

local function ShowTooltip(btn, opts, owner, anchor)
    if not GameTooltip then return end

    -- LibDataBroker/LibDBIcon data objects expose OnTooltipShow(tooltip).
    -- Accept that shape without changing the declarative line-based tooltip.
    if type(opts.onTooltip) == "function" then
        GameTooltip:SetOwner(owner or btn.frame, anchor or "ANCHOR_LEFT")
        GameTooltip:ClearLines()
        local ok, err = pcall(opts.onTooltip, GameTooltip, btn)
        if not ok then
            pcall(function() RGX:Debug("[RGXMinimap] onTooltip error: " .. tostring(err)) end)
        end
        GameTooltip:Show()
        return
    end

    local tt = opts.tooltip
    if not tt then return end

    GameTooltip:SetOwner(owner or btn.frame, anchor or "ANCHOR_LEFT")
    GameTooltip:ClearLines()

    local title = tt.title or ""
    if tt.icon and tt.icon ~= "" then
        title = "|T" .. tt.icon .. ":18:18:0:0|t " .. title
    end
    GameTooltip:AddLine(title)

    if tt.description then
        GameTooltip:AddLine(" ")
        GameTooltip:AddLine(tt.description, 1, 1, 1, true)
    end

    local lines = type(tt.getLines) == "function" and tt.getLines(btn) or tt.lines
    if type(lines) == "table" and #lines > 0 then
        GameTooltip:AddLine(" ")
        for _, line in ipairs(lines) do
            if line.left and line.right then
                GameTooltip:AddDoubleLine(line.left, line.right, 1, 1, 1, 1, 1, 1)
            elseif line.text then
                GameTooltip:AddLine(line.text, 1, 1, 1, true)
            end
        end
    end

    GameTooltip:Show()
end

--[[============================================================================
    ADDON COMPARTMENT
    Blizzard's "Addons" menu on the minimap (AddonCompartmentFrame). Every
    button created here gets an entry there too, so the addon stays reachable
    when the round button is hidden, collected by another addon, or the
    player keeps the compartment as their only addon launcher.
============================================================================]]

local function RegisterCompartment(btn, opts)
    local compartment = _G.AddonCompartmentFrame
    btn._compartmentOpts = opts
    if opts.compartment == false then return end
    if not compartment or type(compartment.RegisterAddon) ~= "function" then return end
    if btn._compartmentData then return end

    local tt = opts.tooltip
    local text = opts.compartmentText or opts.title or (tt and tt.title)
    if type(text) ~= "string" or text == "" then
        text = (opts.name:gsub("MinimapButton$", ""):gsub("_$", ""))
    end

    local data = {
        text = text,
        icon = opts.icon,
        notCheckable = true,
        registerForAnyClick = true,
        func = function(_, menuInputData)
            local mouseButton = menuInputData and menuInputData.buttonName
            if mouseButton == "RightButton" and type(opts.onRightClick) == "function" then
                opts.onRightClick(btn)
            elseif type(opts.onLeftClick) == "function" then
                opts.onLeftClick(btn)
            end
        end,
        funcOnEnter = function(menuButton)
            ShowTooltip(btn, opts, menuButton, "ANCHOR_LEFT")
        end,
        funcOnLeave = function()
            if GameTooltip then GameTooltip:Hide() end
        end,
    }
    btn._compartmentData = data
    local ok = pcall(compartment.RegisterAddon, compartment, data)
    if not ok then btn._compartmentData = nil end
end

--- Show or hide this button's entry in the Blizzard "Addons" minimap menu at runtime, so an addon can
--- offer it as a setting. Returns true when the menu now matches `show`; false when the client has no
--- addon menu (or cannot remove an entry), in which case the choice applies after the next reload.
function Button:SetCompartmentVisible(show)
    show = show and true or false
    local opts = self._compartmentOpts
    local compartment = _G.AddonCompartmentFrame
    if not opts or not compartment then return false end
    if show then
        opts.compartment = nil
        RegisterCompartment(self, opts)
        return self._compartmentData ~= nil
    end
    opts.compartment = false
    local data = self._compartmentData
    if not data then return true end
    if type(compartment.UnregisterAddon) == "function" then
        local ok = pcall(compartment.UnregisterAddon, compartment, data)
        if ok then self._compartmentData = nil end
        return ok
    end
    return false
end

function Button:IsCompartmentVisible()
    return self._compartmentData ~= nil
end

--[[============================================================================
    CREATE
============================================================================]]

--[[
    Create(opts) -> Button wrapper

    opts:
        name           (string, required) — unique global frame name
        icon           (string, required) — icon texture path
        defaultAngle   (number)  — starting angle in degrees (default 220)
        buttonSize     (number)  — frame size (default 32)
        iconSize       (number)  — icon texture size (default 19)
        iconOffsetX    (number)  — icon center x offset (default 0)
        iconOffsetY    (number)  — icon center y offset (default -1)
        secure         (boolean) — opt-in secure item action button (default false)
                                   SetItemAction(itemID/nil), out of combat only

        -- Storage (flat table)
        storage        (table)
        angleKey       (string)  — default "minimapAngle"
        enabledKey     (string)  — default "minimapEnabled"

        -- Storage (custom callbacks, override storage)
        getAngle       (fn() -> number)
        setAngle       (fn(number))
        getVisible     (fn() -> boolean)
        setVisible     (fn(boolean))
        getLocked      (fn() -> boolean) — true blocks drag

        -- Tooltip
        tooltip        (table)
            .title       (string)
            .icon        (string)
            .description (string)
            .lines       ({ left, right } or { text })
        onTooltip      (fn(tooltip, btn)) — replaces the line builder; used by CreateFromDataObject

        -- Click handlers
        onLeftClick    (fn(btn))       — left click (not during drag)
        onRightClick   (fn(btn))       — right click; nil = no action
        onCtrlRight    (fn(btn))       — Ctrl+Right; default = btn:SetVisible(false)

        -- Visibility change
        onVisibilityChanged (fn(visible, btn))

        -- Addon compartment (Blizzard "Addons" minimap menu)
        compartment     (boolean) — default true; false skips the entry
        compartmentText (string)  — menu label (default opts.title, tooltip.title, or name)
]]
function Minimap:Create(opts)
    assert(type(opts) == "table", "RGXMinimap:Create requires an options table")
    assert(type(opts.name) == "string" and opts.name ~= "", "RGXMinimap:Create requires opts.name")
    local iconKind = type(opts.icon)
    assert(
        (iconKind == "string" and opts.icon ~= "") or iconKind == "number",
        "RGXMinimap:Create requires opts.icon (path string or fileID)"
    )

    if not _G.Minimap then
        RGX:Debug("RGXMinimap: Minimap frame not available yet")
        return nil
    end

    -- Return existing if already created
    if _G[opts.name] then
        return self._buttons[opts.name] or _G[opts.name]
    end

    local defaultAngle = opts.defaultAngle or 220
    local buttonSize   = opts.buttonSize   or 32
    local iconSize     = opts.iconSize     or 19
    local iconOffX     = opts.iconOffsetX  or 0
    local iconOffY     = opts.iconOffsetY  or -1

    -- Build the WoW Button frame
    local secure = opts.secure == true
    if secure and InCombatLockdown() then return nil end
    local frame = CreateFrame("Button", opts.name, _G.Minimap,
        secure and "SecureActionButtonTemplate" or nil)
    frame._rgxSecure = secure
    frame:SetFrameStrata("MEDIUM")
    frame:SetFrameLevel((_G.Minimap:GetFrameLevel() or 1) + 8)
    frame:SetSize(buttonSize, buttonSize)
    frame:SetMovable(true)
    frame:EnableMouse(true)
    if secure then
        -- Release-edge actions preserve drag behavior and two-click ordering
        -- regardless of the player's action-bar key-down preference.
        frame:SetAttribute("useOnKeyDown", false)
        frame:RegisterForClicks("AnyDown", "AnyUp")
    else
        frame:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    end
    frame:RegisterForDrag("LeftButton")

    -- Circular background (dark circle)
    local backdrop = frame:CreateTexture(nil, "BACKGROUND")
    backdrop:SetSize(24, 24)
    backdrop:SetPoint("CENTER", frame, "CENTER", 1, 0)
    backdrop:SetTexture("Interface\\Buttons\\WHITE8X8")
    if backdrop.SetMask then
        backdrop:SetMask("Interface\\CharacterFrame\\TempPortraitAlphaMaskSmall")
    end
    backdrop:SetVertexColor(0.03, 0.03, 0.03, 0.98)
    -- Collector addons reserve .backdrop for a Frame, never a Texture.
    frame.backgroundTexture = backdrop

    -- Tracking border ring overlay
    local ring = frame:CreateTexture(nil, "OVERLAY")
    ring:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
    ring:SetSize(54, 54)
    ring:SetPoint("TOPLEFT", frame, "TOPLEFT", 0, 0)
    frame.ring = ring

    -- Addon icon
    local icon = frame:CreateTexture(nil, "ARTWORK")
    icon:SetTexture(opts.icon)
    icon:SetSize(iconSize, iconSize)
    icon:SetPoint("CENTER", frame, "CENTER", iconOffX, iconOffY)
    icon:SetTexCoord(0.02, 0.98, 0.02, 0.98)
    frame.icon = icon

    -- Hover highlight
    frame:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")

    -- Build the wrapper object
    local btn = setmetatable({}, Button)
    btn.frame          = frame
    btn._secure        = secure
    btn._name         = opts.name
    btn._defaultAngle  = defaultAngle
    btn._storage       = opts.storage
    btn._angleKey      = opts.angleKey   or "minimapAngle"
    btn._enabledKey    = opts.enabledKey or "minimapEnabled"
    btn._getAngle      = opts.getAngle
    btn._setAngle      = opts.setAngle
    btn._getVisible    = opts.getVisible
    btn._setVisible    = opts.setVisible
    btn._getLocked     = opts.getLocked
    btn._onVisibilityChanged = opts.onVisibilityChanged

    local onLeftClick  = opts.onLeftClick
    local onRightClick = opts.onRightClick
    local onCtrlRight  = opts.onCtrlRight or function(b) b:SetVisible(false) end

    -- Scripts
    frame:SetScript("OnEnter", function()
        if not frame.isDragging then
            ShowTooltip(btn, opts)
        end
    end)

    frame:SetScript("OnLeave", function()
        if GameTooltip then GameTooltip:Hide() end
    end)

    -- If an addon changes a line after creation, OnEnter and post-click calls
    -- re-render it from the current binding rather than stale literal text.
    function btn:RefreshTooltip()
        if type(ShowTooltip) == "function" then ShowTooltip(self, opts) end
    end

    local function OnClick(_, mouseButton, down)
        if secure and (down or InCombatLockdown()) then return end
        if frame.isDragging then return end

        if mouseButton == "RightButton" and IsControlKeyDown() then
            if GameTooltip then GameTooltip:Hide() end
            onCtrlRight(btn)
            return
        end

        if mouseButton == "RightButton" then
            if GameTooltip then GameTooltip:Hide() end
            if type(onRightClick) == "function" then onRightClick(btn) end
        else
            if type(onLeftClick) == "function" then onLeftClick(btn) end
        end
    end
    if secure then
        -- Preserve the template's secure OnClick; prepare after its action.
        frame:HookScript("PostClick", OnClick)
    else
        frame:SetScript("OnClick", OnClick)
    end

    frame:SetScript("OnDragStart", function()
        if secure and InCombatLockdown() then return end
        if opts.locked then return end
        if type(opts.getLocked) == "function" and opts.getLocked() then return end
        frame.isDragging = true
        if GameTooltip then GameTooltip:Hide() end
        frame:SetScript("OnUpdate", function()
            if not frame.isDragging then return end
            if secure and InCombatLockdown() then return end
            local deg = AngleFromCursor()
            btn:SetAngle(deg)
            PlaceButton(frame, deg)
        end)
    end)

    frame:SetScript("OnDragStop", function()
        frame.isDragging = false
        if secure and InCombatLockdown() then return end
        frame:SetScript("OnUpdate", nil)
        btn:PlaceAtAngle()
    end)

    self._buttons[opts.name] = btn
    _G[opts.name] = frame

    RegisterCompartment(btn, opts)

    return btn
end

--[[
    LibDBIcon-shaped entry point.

    An addon that currently calls
        LibDBIcon:Register(name, object, db)
    can migrate with one call:
        RGX:GetMinimap():CreateFromDataObject(name, object, db)

    object is a LibDataBroker data object (icon, OnClick, OnTooltipShow).
    db is the existing LibDBIcon saved table (minimapPos, hide, lock), so the
    player keeps the icon position and visibility they already had.
]]
function Minimap:CreateFromDataObject(name, object, db)
    assert(type(name) == "string" and name ~= "",
        "RGXMinimap:CreateFromDataObject requires a name")
    assert(type(object) == "table",
        "RGXMinimap:CreateFromDataObject requires a data object")

    local existing = self._buttons[name]
    if existing then return existing end

    db = type(db) == "table" and db or {}

    local icon = object.icon
    if icon == nil then
        icon = "Interface\\Icons\\INV_Misc_QuestionMark"
    end

    local onClick = object.OnClick
    local onTooltipShow = object.OnTooltipShow

    local btn = self:Create({
        name = name,
        icon = icon,
        -- LibDBIcon never adds an Addons-menu entry; keep the migrated button
        -- faithful unless the caller opts into the compartment explicitly.
        compartment = false,
        defaultAngle = tonumber(db.minimapPos) or 225,
        getAngle = function() return tonumber(db.minimapPos) end,
        setAngle = function(deg) db.minimapPos = deg end,
        getVisible = function() return db.hide ~= true end,
        setVisible = function(show) db.hide = not show end,
        getLocked = function() return db.lock == true end,
        onLeftClick = onClick and function(b) onClick(b.frame, "LeftButton") end or nil,
        onRightClick = onClick and function(b) onClick(b.frame, "RightButton") end or nil,
        onTooltip = onTooltipShow and function(tooltip) onTooltipShow(tooltip) end or nil,
    })
    if not btn then return nil end

    -- LibDBIcon watches icon attribute changes and repaints the button. Mirror
    -- that behaviour from the RGX registry so a state-dependent launcher icon
    -- keeps updating after migration.
    local broker = RGX.GetDataBroker and RGX:GetDataBroker()
    if broker and type(broker.OnAttributeChanged) == "function" then
        broker:OnAttributeChanged(function(changedName, key, value)
            if changedName == name and key == "icon" then
                btn:SetIcon(value)
            end
        end)
    end

    btn:PlaceAtAngle()
    if db.hide then
        btn.frame:Hide()
    else
        btn.frame:Show()
    end
    return btn
end

--- Get a previously created button by name.
function Minimap:Get(name)
    return self._buttons[name]
end

--[[============================================================================
    INITIALIZATION
============================================================================]]

function Minimap:Init()
    RGX:RegisterModule("minimap", self, { category = "library" })
    _G.RGXMinimap = self
end

Minimap:Init()
