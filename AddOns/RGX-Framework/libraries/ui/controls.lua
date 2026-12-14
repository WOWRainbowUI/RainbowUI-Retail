--[[
    RGX-Framework - UI Controls
    
    Shared UI components for RGX addons.
    
    Usage:
        local UI = RGX:GetModule("ui")
        
        -- Color picker
        UI:CreateColorPicker(parent, {
            key = "textColor",
            label = "Text Color",
            default = {r=1, g=1, b=1}
        })
        
        -- Slider
        UI:CreateSlider(parent, {
            key = "scale",
            label = "Scale",
            min = 0.5,
            max = 2,
            step = 0.1,
            default = 1
        })
        
        -- Toggle
        UI:CreateToggle(parent, {
            key = "enabled",
            label = "Enable",
            default = true
        })
--]]

local _, UI = ...
local RGX = _G.RGXFramework

if not RGX then
    error("RGX UI: RGX-Framework not loaded")
    return
end

UI.name = "ui"
UI.version = "1.0.0"

-- Control registry
UI.controls = {}
UI.backdrop = {
    bgFile = "Interface\\Buttons\\WHITE8x8",
    edgeFile = "Interface\\Buttons\\WHITE8x8",
    tile = false,
    edgeSize = 1,
    insets = {left = 0, right = 0, top = 0, bottom = 0}
}

-- Apply the framework default font to a label, preserving size/flags.
local function ApplyDefaultFont(fs)
    local Fonts = _G.RGXFonts
    if not (Fonts and type(Fonts.Apply) == "function" and type(Fonts.GetDefault) == "function") then return end
    if not (fs and fs.GetFont) then return end
    local _, size, flags = fs:GetFont()
    pcall(Fonts.Apply, Fonts, fs, Fonts:GetDefault(), size, flags)
end

function UI:CreateStatusBarDropdown(parent, options)
    options = options or {}

    local Textures = RGX:GetModule("textures")
    if not Textures or type(Textures.CreateBarSettingControl) ~= "function" then
        return self:CreateLabel(parent, {text = "RGX Textures not loaded", color = "red"})
    end

    return Textures:CreateBarSettingControl(parent, options)
end

UI.CreateTextureDropdown = UI.CreateStatusBarDropdown

--[[============================================================================
    COLOR PICKER CONTROL
============================================================================]]

-- Embeddable color-picker card: the full honeycomb spectrum + vertical
-- brightness bar + live Class Colors row inline in an options tab (not the
-- popup swatch), bound to storage[key] = {r,g,b}. Returns the widget frame
-- (with :SetColor/:GetColor), or a label if the module is missing. See
-- ColorPicker:CreateEmbedded for opts.
function UI:CreateColorPickerCard(parent, options)
    local CP = RGX:GetColorPicker()
    if not CP or not CP.CreateEmbedded then
        local LocaleMod = RGX:GetModule("locale")
        local LL = (LocaleMod and LocaleMod.L) or {}
        return self:CreateLabel(parent, { text = LL["UI_COLORPICKER_NOT_LOADED"] or "RGX ColorPicker not loaded", color = "red" })
    end
    return CP:CreateEmbedded(parent, options or {})
end

function UI:CreateColorPicker(parent, options)
    options = options or {}
    local LocaleMod = RGX:GetModule("locale")
    local LL = (LocaleMod and LocaleMod.L) or {}
    local key = options.key or "color"
    local label = options.label or LL["UI_COLOR_DEFAULT_LABEL"] or "Color"
    local default = options.default or {r=1, g=1, b=1}
    local storage = options.storage or {}
    local onChange = options.onChange or function() end
    local previewOnClick = options.previewOnClick  -- Function to call when clicking swatch
    
    local container = CreateFrame("Frame", nil, parent)
    container:SetSize(200, 24)
    
    -- Label
    container.label = self:CreateLabel(container, {
        text = label,
		size = "normal",
        color = "muted"
    })
    container.label:SetPoint("LEFT", 0, 0)
    
    -- Color swatch button
    local swatch = CreateFrame("Button", nil, container)
    swatch:SetSize(20, 20)
    swatch:SetPoint("LEFT", container.label, "RIGHT", 10, 0)
    
    swatch.bg = swatch:CreateTexture(nil, "BACKGROUND")
    swatch.bg:SetAllPoints()
    swatch.bg:SetColorTexture(0, 0, 0, 1)
    
    swatch.tex = swatch:CreateTexture(nil, "ARTWORK")
    swatch.tex:SetSize(16, 16)
    swatch.tex:SetPoint("CENTER")
    
    -- Set initial color
    local currentColor = { r = 1, g = 1, b = 1 }
    local function refresh()
        local stored = storage[key] or default
        currentColor = { r = stored.r or 1, g = stored.g or 1, b = stored.b or 1 }
        swatch.tex:SetColorTexture(currentColor.r, currentColor.g, currentColor.b, 1)
    end
    refresh()
    
    swatch:SetScript("OnClick", function()
        refresh()
        -- Call preview function if provided (shows preview of what we're editing)
        if previewOnClick then
            previewOnClick()
        end
        
        local ColorPicker = RGX:GetModule("colorpicker")
        if ColorPicker then
            ColorPicker:Show({
                r = currentColor.r or 1,
                g = currentColor.g or 1,
                b = currentColor.b or 1
            }, function(r, g, b)
                currentColor = {r=r, g=g, b=b}
                storage[key] = currentColor
                swatch.tex:SetColorTexture(r, g, b, 1)
                onChange(r, g, b)
            end)
        else
            -- Fallback to Blizzard color picker
            local r, g, b = currentColor.r or 1, currentColor.g or 1, currentColor.b or 1
            ColorPickerFrame:SetupColorPickerAndShow({
                r = r, g = g, b = b,
                swatchFunc = function()
                    local nr, ng, nb = ColorPickerFrame:GetColorRGB()
                    currentColor = {r=nr, g=ng, b=nb}
                    storage[key] = currentColor
                    swatch.tex:SetColorTexture(nr, ng, nb, 1)
                    onChange(nr, ng, nb)
                end,
                -- Cancel puts back the colour the picker opened with.
                cancelFunc = function()
                    currentColor = {r=r, g=g, b=b}
                    storage[key] = currentColor
                    swatch.tex:SetColorTexture(r, g, b, 1)
                    onChange(r, g, b)
                end,
            })
        end
    end)
    
    -- Reset button
    local reset = self:CreateResetButton(container, function()
        -- default is a keyed {r,g,b} table, not an array -- unpack(default)
        -- returns nothing on a keyed table, so this silently reset storage[key]
        -- to an empty table instead of the default color.
        currentColor = { r = default.r or 1, g = default.g or 1, b = default.b or 1 }
        storage[key] = currentColor
        swatch.tex:SetColorTexture(currentColor.r, currentColor.g, currentColor.b, 1)
        onChange(currentColor.r, currentColor.g, currentColor.b)
    end)
    reset:SetPoint("LEFT", swatch, "RIGHT", 8, 0)
    
    container.swatch = swatch
    container.Refresh = refresh
    swatch:HookScript("OnShow", refresh)
    return container
end

--[[============================================================================
SLIDER CONTROL

Custom track-style slider using RGX theme colors.
- Drag, click, or scroll to change value
- Value label appears on hover
- Reset button snaps to default

Usage:
	UI:CreateSlider(parent, {
		key = "scale",
		label = "Scale",
		min = 0.5,
		max = 2,
		step = 0.1,
		default = 1,
		storage = myDB,
		suffix = "%",
		onChange = function(value) end,
		width = 200,
		progress = true,   -- optional; false hides the fill behind the thumb
	})
============================================================================]]

-- A small rounded piece (track, fill, thumb, dot) that answers the texture methods the controls call.
local function RoundedPiece(D, parent, w, h, colorKey, radius)
	local piece = CreateFrame("Frame", nil, parent)
	if w then piece:SetWidth(w) end
	piece:SetHeight(h)
	D:ApplyPanel(piece, { color = colorKey, borderColor = colorKey, radius = radius, line = false })
	function piece:SetColorTexture(r, g, b, a) self:SetPanelColor({ r, g, b }, { r, g, b }, a or 1) end
	function piece:SetVertexColor(r, g, b, a) self:SetPanelColor({ r, g, b }, { r, g, b }, a or 1) end
	return piece
end

function UI:CreateSlider(parent, options)
	options = options or {}
	local LocaleMod = RGX:GetModule("locale")
	local LL = (LocaleMod and LocaleMod.L) or {}
	local key = options.key or "value"
	local label = options.label or LL["UI_SLIDER_DEFAULT_LABEL"] or "Slider"
	local min = options.min or 0
	local max = options.max or 100
	local step = options.step or 1
	local default = options.default or min
	local storage = options.storage or {}
	local suffix = options.suffix or ""
	local onChange = options.onChange or function() end
	local sliderWidth = options.width or 200
	local valueDisplay = options.valueDisplay or "always"
	assert(valueDisplay == "always" or valueDisplay == "hover" or valueDisplay == "none",
		"RGX UI: slider valueDisplay must be always, hover, or none")
	-- progress: show the primary-colored fill behind the thumb. Defaults on so
	-- existing sliders are unchanged; pass progress = false for a bare track
	-- (some panels want the thumb without a running fill).
	local showProgress = options.progress
	if showProgress == nil then showProgress = true end

	local D = RGX:GetDesign()

	local container = CreateFrame("Frame", nil, parent)
	container:SetSize(sliderWidth + 32, 38)

	-- Static label above the track is the default. opts.noLabel drops it and
	-- the label moves into the track hover tooltip instead ("label: value").
	local hasLabel = options.noLabel ~= true
	local fullWidthTrack = hasLabel and options.fullWidthTrack == true
	local resetSpace = 28
	if hasLabel then
		container.label = self:CreateLabel(container, {
			text = label,
			size = "normal",
			color = "muted"
		})
		container.label:SetPoint("TOPLEFT", 0, 0)
	end

	container.valueLabel = self:CreateLabel(container, {
		text = (storage[key] or default) .. suffix,
		size = "normal"
	})
	container.valueLabel:SetPoint("TOPRIGHT", -resetSpace, 0)
	if valueDisplay ~= "always" then container.valueLabel:Hide() end

	local trackFrame = CreateFrame("Frame", nil, container)
	trackFrame:SetPoint("TOPLEFT", container.label or container, hasLabel and "BOTTOMLEFT" or "TOPLEFT", 0, hasLabel and -4 or 0)
	trackFrame:SetPoint("TOPRIGHT", container.valueLabel, "BOTTOMRIGHT", fullWidthTrack and resetSpace or 0, hasLabel and -4 or 0)
	trackFrame:SetHeight(18)

	local button = CreateFrame("Button", nil, trackFrame)
	button:SetAllPoints(trackFrame)
	button:SetHeight(18)

	local valueLabel = trackFrame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	valueLabel:SetTextColor(D:Unpack("subtext"))
	valueLabel:SetPoint("TOP", button, "BOTTOM", 0, 2)
	valueLabel:Hide()

	button:SetScript("OnEnter", function(self)
		if valueDisplay ~= "none" then valueLabel:Show() end
		if not hasLabel and GameTooltip then
			GameTooltip:SetOwner(self, "ANCHOR_TOP")
			GameTooltip:SetText(label .. ": " .. (storage[key] or default) .. suffix)
			GameTooltip:Show()
		end
	end)
	button:SetScript("OnLeave", function()
		valueLabel:Hide()
		if not hasLabel and GameTooltip then GameTooltip:Hide() end
	end)

	local track, fill, thumb
	if D.IsRoundedControls and D:IsRoundedControls() then
		-- "RGX Material Round": a rounded track and fill and a round thumb. The pieces are small rounded frames
		-- with the texture methods the slider code already calls (SetColorTexture, SetVertexColor).
		local level = trackFrame:GetFrameLevel() or 1
		track = RoundedPiece(D, trackFrame, nil, 6, "track", 3)
		track:SetPoint("LEFT", button, "LEFT", 0, 0)
		track:SetPoint("RIGHT", button, "RIGHT", 0, 0)
		track:SetPoint("CENTER", button, "CENTER", 0, 0)
		track:SetFrameLevel(level)
		track:SetColorTexture(D:Unpack("track"))

		fill = RoundedPiece(D, trackFrame, nil, 6, "primary", 3)
		fill:SetPoint("LEFT", track, "LEFT", 0, 0)
		fill:SetFrameLevel(level + 1)
		fill:SetColorTexture(D:Unpack("primary"))
		if not showProgress then fill:Hide() end

		thumb = RoundedPiece(D, trackFrame, 14, 14, "primary", 7)
		thumb:SetFrameLevel(level + 2)
		thumb:EnableMouse(false)
		thumb:SetVertexColor(D:Unpack("primary"))
	elseif D.UsesClientArt and D:UsesClientArt() then
		-- WoW Classic / WoW Forever: the client's own minimal slider art (bar with end caps and its knob). A thin
		-- primary fill keeps the mod's brand on the bar. A client without the atlases gets the flat bar below.
		track = trackFrame:CreateTexture(nil, "BORDER")
		track:SetHeight(10)
		track:SetPoint("LEFT", button, "LEFT", 4, 0)
		track:SetPoint("RIGHT", button, "RIGHT", -4, 0)
		track:SetPoint("CENTER", button, "CENTER", 0, 0)
		local art = D:SetAtlasOr(track, "_Minimal_SliderBar_Middle")
		if art then
			if track.SetHorizTile then track:SetHorizTile(true) end
			local left = trackFrame:CreateTexture(nil, "BORDER")
			D:SetAtlasOr(left, "Minimal_SliderBar_Left", nil, true)
			left:SetPoint("RIGHT", track, "LEFT", 0, 0)
			local right = trackFrame:CreateTexture(nil, "BORDER")
			D:SetAtlasOr(right, "Minimal_SliderBar_Right", nil, true)
			right:SetPoint("LEFT", track, "RIGHT", 0, 0)
		else
			track:SetHeight(4)
			track:SetColorTexture(D:Unpack("track"))
		end
		track._clientArt = art

		fill = trackFrame:CreateTexture(nil, "ARTWORK")
		fill:SetHeight(2)
		fill:SetPoint("LEFT", track, "LEFT", 0, 0)
		fill:SetColorTexture(D:Unpack("primary"))
		fill:SetAlpha(0.85)
		if not showProgress then fill:Hide() end

		thumb = trackFrame:CreateTexture(nil, "OVERLAY")
		if not D:SetAtlasOr(thumb, "Minimal_SliderBar_Button", nil, true) then
			thumb:SetSize(8, 8)
			thumb:SetTexture("Interface\\Buttons\\WHITE8x8")
			thumb:SetVertexColor(D:Unpack("primary"))
		end
	else
		track = trackFrame:CreateTexture(nil, "ARTWORK")
		track:SetHeight(4)
		track:SetPoint("LEFT", button, "LEFT", 0, 0)
		track:SetPoint("RIGHT", button, "RIGHT", 0, 0)
		track:SetPoint("CENTER", button, "CENTER", 0, 0)
		track:SetColorTexture(D:Unpack("track"))

		fill = trackFrame:CreateTexture(nil, "ARTWORK")
		fill:SetHeight(4)
		fill:SetPoint("LEFT", track, "LEFT", 0, 0)
		fill:SetColorTexture(D:Unpack("primary"))
		if not showProgress then fill:Hide() end

		thumb = trackFrame:CreateTexture(nil, "ARTWORK")
		thumb:SetSize(8, 8)
		thumb:SetTexture("Interface\\Buttons\\WHITE8x8")
		thumb:SetVertexColor(D:Unpack("primary"))
	end

	local function valueToPercent(value)
		if max == min then return 0 end
		return (value - min) / (max - min)
	end

	local function percentToValue(pct)
		local raw = min + pct * (max - min)
		local snapped = min + math.floor((raw - min) / step + 0.5) * step
		return math.max(min, math.min(max, snapped))
	end

	-- Position the fill/thumb from the current stored value. Returns false when
	-- the track has no width yet (frame not laid out, or built while hidden) so
	-- the caller can retry once geometry resolves.
	local function positionThumb()
		local current = storage[key] or default
		container.valueLabel:SetText(current .. suffix)
		valueLabel:SetText(current .. suffix)
		local trackWidth = track:GetWidth()
		if trackWidth < 1 then return false end
		local pct = math.max(0, math.min(1, valueToPercent(current)))
		-- Travel the thumb's centre between its own half-width and
		-- (trackWidth - half): at 0% and 100% the thumb used to overhang
		-- the track into the card inset, which read as misaligned rows
		-- across every consumer.
		local half = (thumb.GetWidth and thumb:GetWidth() or 8) / 2
		if half < 1 or half * 2 > trackWidth then half = 0 end
		local thumbX = half + (trackWidth - half * 2) * pct
		local fillW = math.max(4, trackWidth * pct)
		if showProgress then fill:SetWidth(fillW) end
		thumb:ClearAllPoints()
		thumb:SetPoint("CENTER", track, "LEFT", thumbX, 0)
		return true
	end

	-- Retry positioning until the track has a real width. OnUpdate never fires
	-- while a frame is hidden, so a slider built on a not-yet-shown panel would
	-- otherwise stay at the wrong spot until its value changed -- the "default
	-- position wrong on login until set/reset/reload" bug. OnShow re-arms this.
	local function positionThumbDeferred()
		if positionThumb() then trackFrame:SetScript("OnUpdate", nil); return end
		trackFrame:SetScript("OnUpdate", function()
			if positionThumb() then trackFrame:SetScript("OnUpdate", nil) end
		end)
	end

	-- Stores and draws the value; onChange runs only when the stored value actually changes (not at build, not
	-- on a refresh, not on every frame of a drag that stays on the same step).
	local function apply(value, silent)
		if type(value) ~= "number" then value = default end
		value = min + math.floor((value - min) / step + 0.5) * step
		value = math.max(min, math.min(max, value))
		local previous = storage[key]
		storage[key] = value
		container.valueLabel:SetText(value .. suffix)
		valueLabel:SetText(value .. suffix)
		positionThumbDeferred()
		if not silent and previous ~= value then onChange(value) end
	end

	local dragging = false

	button:SetScript("OnMouseDown", function(self, clickButton)
		if clickButton == "RightButton" then return end
		local cursorX = GetCursorPosition()
		local scale = self:GetEffectiveScale()
		local left = self:GetLeft() and (self:GetLeft() * scale) or 0
		local w = math.max(1, (self:GetWidth() or 1) * scale)
		local pct = math.max(0, math.min(1, (cursorX - left) / w))
		apply(percentToValue(pct))
		dragging = true
	end)

	button:SetScript("OnMouseUp", function()
		dragging = false
	end)

	button:SetScript("OnUpdate", function(self)
		if not dragging then return end
		if not IsMouseButtonDown("LeftButton") then
			dragging = false
			return
		end
		local cursorX = GetCursorPosition()
		local scale = self:GetEffectiveScale()
		local left = self:GetLeft() and (self:GetLeft() * scale) or 0
		local w = math.max(1, (self:GetWidth() or 1) * scale)
		local pct = math.max(0, math.min(1, (cursorX - left) / w))
		apply(percentToValue(pct))
	end)

	button:SetScript("OnMouseWheel", function(self, delta)
		local current = storage[key] or default
		local newVal = current + delta * step
		apply(newVal)
	end)
	button:EnableMouseWheel(true)

	local reset = self:CreateResetButton(container, function()
		apply(default)
	end)
    -- The reset sits in the 28px the slider reserves at the right of its own row (the value label is inset by
    -- that much). It used to anchor to the PARENT's right edge minus 8, which put it 8px inside a card row
    -- and over the end of the track, and far from the slider whenever the slider was narrower than its parent.
	if fullWidthTrack then
		reset:SetPoint("RIGHT", container.valueLabel, "RIGHT", resetSpace, 0)
	else
		self:AnchorRowReset(container, reset, trackFrame, 0)
	end

	-- Re-place the thumb every time the slider is shown: the first apply() below
	-- runs while the panel is usually still hidden (login/load), so this is what
	-- makes the initial position correct without needing a set/reset/reload.
	container:SetScript("OnShow", positionThumbDeferred)
	container:SetScript("OnSizeChanged", positionThumbDeferred)
	trackFrame:SetScript("OnSizeChanged", positionThumbDeferred)

	apply(storage[key] or default, true)

	container.SetValue = function(first, maybe)
		-- Support both control:SetValue(v) and control.SetValue(v); nil resets to the default.
		local value
		if first == container then value = maybe else value = first end
		apply(value == nil and default or value)
	end
	container.GetValue = function() return storage[key] or default end
	container.hoverValueLabel = valueLabel
	container.button = button
	container.resetButton = reset

	return container
end

--[[============================================================================
PANEL TRANSPARENCY CONTROL

0-100 slider bound to a storage key, with optional named snap presets. Reuses
the shipped slider mechanics (drag, scroll, reset, OnShow re-position) so the
consumer applies one plain number (usually SetAlpha(value / 100)).

Usage:
	UI:CreatePanelAlpha(parent, {
		key = "panelAlpha",
		label = "Panel Opacity",
		default = 100,
		storage = myDB,
		presets = {
			{ label = "Low", value = 25 },
			{ label = "Med", value = 50 },
			{ label = "High", value = 100 },
		},
		onChange = function(value) end,
	})
============================================================================]]

function UI:CreatePanelAlpha(parent, options)
	options = options or {}
	local container = self:CreateSlider(parent, {
		key          = options.key,
		label        = options.label,
		min          = 0,
		max          = 100,
		step         = options.step or 1,
		default      = options.default or 100,
		storage      = options.storage,
		suffix       = "%",
		width        = options.width,
		progress     = options.progress,
		valueDisplay = options.valueDisplay,
		onChange     = options.onChange,
	})

	container.presetButtons = {}
	local presets = options.presets
	if type(presets) == "table" and #presets > 0 then
		local presetWidth = options.presetWidth or 44
		local row = CreateFrame("Frame", nil, container)
		row:SetPoint("TOPLEFT", container, "BOTTOMLEFT", 0, -2)
		row:SetHeight(18)
		local x = 0
		for i = 1, #presets do
			local preset = presets[i]
			local value = type(preset) == "table" and tonumber(preset.value) or nil
			assert(preset and preset.label ~= nil and value,
				"RGX UI: panel alpha presets must be { label, value } entries")
			assert(value >= 0 and value <= 100,
				"RGX UI: panel alpha preset values must be between 0 and 100")
			local button = self:CreateButton(row, {
				text    = tostring(preset.label),
				width   = presetWidth,
				height  = 18,
				onClick = function() container:SetValue(value) end,
			})
			button:SetPoint("LEFT", row, "LEFT", x, 0)
			x = x + presetWidth + 4
			container.presetButtons[#container.presetButtons + 1] = button
		end
		row:SetWidth(math.max(1, x - 4))
		container.presetRow = row
		container:SetHeight((container:GetHeight() or 38) + 20)
	end

	return container
end

--[[============================================================================
VOLUME SLIDER CONTROL

3-position discrete slider (Low / Medium / High) using RGX theme colors.
Click or scroll to cycle. Label appears below on hover.

Usage:
	UI:CreateVolumeSlider(parent, {
		key = "volume",
		storage = myDB,
		default = "medium",
		onChange = function(volume) end,
	})

Options:
	key      - string, storage key (default "volume")
	storage  - table, SavedVariables ref (default {})
	default  - "low"|"medium"|"high" (default "medium")
	onChange - callback(volumeString) (default noop)
	width    - number, track width (default 64)
============================================================================]]

function UI:CreateVolumeSlider(parent, options)
	options = options or {}
	local key = options.key or "volume"
	local storage = options.storage or {}
	local default = options.default or "medium"
	local onChange = options.onChange or function() end
	local width = options.width or 64

	local D = RGX:GetDesign()

	local frame = CreateFrame("Frame", nil, parent)
	frame:SetSize(width, 18)

	local button = CreateFrame("Button", nil, frame)
	button:SetAllPoints(frame)
	button:SetHeight(18)

	local label = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	label:SetTextColor(D:Unpack("subtext"))
	label:SetPoint("TOP", button, "BOTTOM", 0, 2)
	label:Hide()

	button:SetScript("OnEnter", function() label:Show() end)
	button:SetScript("OnLeave", function() label:Hide() end)

	local track = frame:CreateTexture(nil, "ARTWORK")
	track:SetHeight(4)
	track:SetPoint("LEFT", button, "LEFT", 0, 0)
	track:SetPoint("RIGHT", button, "RIGHT", 0, 0)
	track:SetPoint("CENTER", button, "CENTER", 0, 0)
	track:SetColorTexture(D:Unpack("track"))

	local fill = frame:CreateTexture(nil, "ARTWORK")
	fill:SetHeight(4)
	fill:SetPoint("LEFT", track, "LEFT", 0, 0)
	fill:SetColorTexture(D:Unpack("primary"))

	local thumb = frame:CreateTexture(nil, "ARTWORK")
	thumb:SetSize(8, 8)
	thumb:SetTexture("Interface\\Buttons\\WHITE8x8")
	thumb:SetVertexColor(D:Unpack("primary"))

	local function getVolume()
		return storage[key] or default
	end

	local function setVolume(volume, silent)
		local previous = storage[key]
		storage[key] = volume
		if not silent and previous ~= volume then onChange(volume) end
	end

	local function updateVisuals()
			local volume = getVolume()
			local trackWidth = track:GetWidth()
			if trackWidth < 1 then return false end
			local pct = 0.50
			if volume == "low" then
				pct = 0.15
			elseif volume == "high" then
				pct = 0.85
			end
			local fillW = math.max(4, trackWidth * pct)
			fill:SetWidth(fillW)
			-- Same clamped travel as UI:CreateSlider so compact volume
			-- rows and full-width sliders share one alignment contract.
			local half = (thumb.GetWidth and thumb:GetWidth() or 8) / 2
			if half < 1 or half * 2 >= trackWidth then half = 0 end
			local thumbX = half + (trackWidth - half * 2) * pct
			thumb:ClearAllPoints()
			thumb:SetPoint("CENTER", track, "LEFT", thumbX, 0)
			label:SetText(volume:gsub("^%l", string.upper))
			return true
	end
	local function refreshVisuals()
		if not updateVisuals() then
			frame:SetScript("OnUpdate", function()
				if updateVisuals() then
					frame:SetScript("OnUpdate", nil)
				end
			end)
		else
			frame:SetScript("OnUpdate", nil)
		end
	end
	local function apply(volume, silent)
		if volume ~= "low" and volume ~= "high" then volume = "medium" end
		setVolume(volume, silent)
		refreshVisuals()
	end

	button:SetScript("OnMouseDown", function(self)
		local cursorX = GetCursorPosition()
		local scale = self:GetEffectiveScale()
		local left = self:GetLeft() and (self:GetLeft() * scale) or 0
		local w = math.max(1, (self:GetWidth() or 1) * scale)
		local percent = math.max(0, math.min(1, (cursorX - left) / w))
		if percent < 0.34 then
			apply("low")
		elseif percent > 0.66 then
			apply("high")
		else
			apply("medium")
		end
	end)

	button:SetScript("OnMouseWheel", function()
		local current = getVolume()
		if current == "low" then
			apply("medium")
		elseif current == "medium" then
			apply("high")
		else
			apply("low")
		end
	end)
	button:EnableMouseWheel(true)
	frame:SetScript("OnShow", refreshVisuals)
	frame:SetScript("OnSizeChanged", refreshVisuals)

	apply(getVolume(), true)

	frame.Refresh = function()
		apply(getVolume(), true)
	end

	return frame
end

--[[============================================================================
TOGGLE CONTROL
============================================================================]]

-- Normalize the widget API without teaching consumers removed method names.
-- Modern clients expose one combined setter; older clients used two setters.
-- Returns false when bounds cannot be applied (never reports a no-op success).
function UI:SetResizeBounds(frame, minWidth, minHeight, maxWidth, maxHeight)
    if not frame then return false end
    if type(frame.SetResizeBounds) == "function" then
        frame:SetResizeBounds(minWidth, minHeight, maxWidth, maxHeight)
        return true
    end
    if type(frame.SetMinResize) == "function" and type(frame.SetMaxResize) == "function"
        and maxWidth ~= nil and maxHeight ~= nil then
        frame:SetMinResize(minWidth, minHeight)
        frame:SetMaxResize(maxWidth, maxHeight)
        return true
    end
    return false
end

-- A label and 18px checkbox sharing a single layout frame. Consumers can
-- bind the check to their database or event handlers without recreating its
-- geometry, font, and artwork in each addon.
local function AttachCheckboxLabel(frame, checkbox, label)
    -- Limit the hit target to the text, not the entire row: neighboring
    -- controls remain independently clickable. Anchors track font changes.
    local target = CreateFrame("Button", nil, frame)
    target:SetPoint("TOPLEFT", label, "TOPLEFT", -4, 3)
    target:SetPoint("BOTTOMRIGHT", label, "BOTTOMRIGHT", 4, -3)
    target:SetScript("OnClick", function()
        if checkbox:IsEnabled() then checkbox:Click("LeftButton") end
    end)
    frame.labelButton = target
end

-- Hover callbacks compose with the skin instead of replacing scripts, and a
-- consumer error can never break unrelated rows or later hooks.
local function AttachHoverCallbacks(frame, opts, kind)
    if type(opts) ~= "table" then return end
    for _, entry in ipairs({ { "OnEnter", "onEnter" }, { "OnLeave", "onLeave" } }) do
        local callback = opts[entry[2]]
        if type(callback) == "function" then
            local script = entry[1]
            frame:HookScript(script, function(self, ...)
                local ok, err = pcall(callback, self, ...)
                if not ok and RGX and type(RGX.Error) == "function" then
                    RGX:Error("[RGXUI] " .. kind .. " " .. script .. " failed: " .. tostring(err))
                end
            end)
        end
    end
end

-- "RGX Material Round" checkbox: the Blizzard box textures are hidden and a rounded box drawn behind the
-- button, with the tick tinted in the primary colour. The shape lives in the button's parent, one level below,
-- so the tick (a texture of the button itself) stays on top.
-- The tick of every tick box is the building mod's primary colour, in every style (resolved at build time).
local function BrandTick(D, check)
    local tick = check.GetCheckedTexture and check:GetCheckedTexture()
    if type(tick) == "table" then
        if tick.SetDesaturated then tick:SetDesaturated(true) end
        if tick.SetVertexColor then tick:SetVertexColor(D:Unpack("primary")) end
    end
end

local function RoundCheckbox(D, check, inset)
    for _, getter in ipairs({ "GetNormalTexture", "GetPushedTexture", "GetDisabledTexture" }) do
        local tex = check[getter] and check[getter](check)
        if tex and tex.SetAlpha then tex:SetAlpha(0) end
    end
    local parent = check:GetParent()
    local shape = D:CreateRoundedShape(check, { parent = parent, level = math.max(0, (check:GetFrameLevel() or 1) - 1),
        inset = { inset, inset, inset, inset }, radius = 4, color = "surface", borderColor = "border" })
    local tick = check.GetCheckedTexture and check:GetCheckedTexture()
    if tick then
        if tick.SetDesaturated then tick:SetDesaturated(true) end
        if tick.SetVertexColor then tick:SetVertexColor(D:Unpack("primary")) end
    end
    check.shape = shape
    return shape
end

function UI:CreateCheckbox(parent, text, opts)
    local frame = CreateFrame("Frame", nil, parent)
    frame:SetSize(300, 20)
    -- A style that uses the client's own frames builds its tick box from the client's UICheckButtonTemplate.
    local style = RGX.GetDesign and RGX:GetDesign() and (RGX:GetDesign().styleOptions or {}).blizzard
    local checkbox
    if type(style) == "table" and style.checkbox == "native" then
        local ok, made = pcall(CreateFrame, "CheckButton", nil, frame, "UICheckButtonTemplate")
        if ok and type(made) == "table" then checkbox = made; checkbox._blizzardTemplate = true end
    end
    if not checkbox then
        checkbox = CreateFrame("CheckButton", nil, frame)
        checkbox:SetNormalTexture("Interface\\Buttons\\UI-CheckBox-Up")
        checkbox:SetPushedTexture("Interface\\Buttons\\UI-CheckBox-Down")
        checkbox:SetHighlightTexture("Interface\\Buttons\\UI-CheckBox-Highlight")
        checkbox:SetCheckedTexture("Interface\\Buttons\\UI-CheckBox-Check")
    end
    local boxSize = checkbox._blizzardTemplate and 24 or 18
    local boxOnRight = opts and opts.align == "right"
    checkbox:SetSize(boxSize, boxSize)
    checkbox:SetPoint(boxOnRight and "RIGHT" or "LEFT", 0, 0)
    local D = RGX.GetDesign and RGX:GetDesign()
    if D and D.IsRoundedControls and D:IsRoundedControls() then RoundCheckbox(D, checkbox, 0) end
    if D then BrandTick(D, checkbox) end
    local label = self:CreateLabel(frame, { text = text, size = "normal", color = "normal" })
    if boxOnRight then
        label:SetPoint("LEFT", frame, "LEFT", 0, 0)
    else
        label:SetPoint("LEFT", checkbox, "RIGHT", 5, 0)
    end
    frame.checkbox = checkbox
    frame.label = label
    -- The label wraps inside the row instead of running past the card edge: it takes the row's width less
    -- the box, and the row grows to the wrapped height. Fit runs whenever the row is sized.
    local function Fit()
        local w = frame:GetWidth() or 0
        if w < 60 or not label.SetWordWrap then return end
        label:SetWidth(w - boxSize - 5)
        label:SetWordWrap(true)
        if label.SetJustifyH then label:SetJustifyH("LEFT") end
        local text = label.GetStringHeight and label:GetStringHeight() or 0
        if type(text) ~= "number" or text <= 0 then return end
        local h = math.max(20, boxSize, math.ceil(text) + 6)
        if math.abs((frame:GetHeight() or 0) - h) > 0.5 then frame:SetHeight(h) end
    end
    for _, method in ipairs({ "SetWidth", "SetSize" }) do
        local base = frame[method]
        if type(base) == "function" then
            frame[method] = function(self, ...) base(self, ...); Fit() end
        end
    end
    if frame.HookScript then frame:HookScript("OnSizeChanged", Fit) end
    Fit()
    AttachCheckboxLabel(frame, checkbox, label)
    AttachHoverCallbacks(checkbox, opts, "checkbox")
    -- Optional binding: opts.storage + opts.key keep a saved boolean in step with the tick (opts.default when
    -- unset), and opts.onChange(value) runs on every click. This is the standard tick box for options.
    if type(opts) == "table" and type(opts.storage) == "table" and opts.key ~= nil then
        local function Project()
            local value = opts.storage[opts.key]
            if value == nil then value = opts.default end
            checkbox:SetChecked(value and true or false)
        end
        function frame:Refresh() Project() end
        -- Minimap shortcuts and profile switches can change storage while this
        -- cached row is hidden; re-project it whenever the panel is reopened.
        frame:HookScript("OnShow", Project)
        Project()
        checkbox:SetScript("OnClick", function(self)
            local checked = self:GetChecked() and true or false
            opts.storage[opts.key] = checked
            if type(opts.onChange) == "function" then
                local ok, err = pcall(opts.onChange, checked)
                if not ok and RGX and type(RGX.Error) == "function" then
                    RGX:Error("[RGXUI] checkbox onChange failed: " .. tostring(err))
                end
            end
        end)
    end
    return frame
end

function UI:CreateToggle(parent, options)
    options = options or {}
    local key = options.key or "enabled"
    local label = options.label or "Toggle"
    local default = options.default ~= false
    local storage = options.storage or {}
    local onChange = options.onChange or function() end
    
    local container = CreateFrame("Frame", nil, parent)
    container:SetSize(200, 24)
    
    -- Checkbox
    local check = CreateFrame("CheckButton", nil, container, "UICheckButtonTemplate")
    check:SetSize(24, 24)
    check:SetPoint("LEFT", 0, 0)
    do
        local D = RGX.GetDesign and RGX:GetDesign()
        if D and D.IsRoundedControls and D:IsRoundedControls() then RoundCheckbox(D, check, 3) end
        if D then BrandTick(D, check) end
    end
    local currentValue = storage[key]
    if type(currentValue) == "nil" then currentValue = default end
    check:SetChecked(currentValue and true or false)
    
    -- Label
    container.label = self:CreateLabel(container, {
        text = label,
        size = "normal"
    })
    container.label:SetPoint("LEFT", check, "RIGHT", 4, 0)
    AttachCheckboxLabel(container, check, container.label)
    
    check:SetScript("OnClick", function(self)
        local enabled = self:GetChecked()
        storage[key] = enabled
        onChange(enabled)
    end)
    AttachHoverCallbacks(check, options, "toggle")
    
    -- Reset
    local reset = self:CreateResetButton(container, function()
        check:SetChecked(default)
        storage[key] = default
        onChange(default)
    end)
    reset:SetPoint("LEFT", container.label, "RIGHT", 10, 0)
    
    container.check = check
    return container
end

--[[============================================================================
    TEXT INPUT
============================================================================]]

function UI:CreateTextInput(parent, options)
    options = options or {}
    local key = options.key or "text"
    local label = options.label or key
    local default = options.default or ""
    if type(default) ~= "string" then default = tostring(default) end
    local storage = options.storage or {}
    local onChange = options.onChange or function() end
    local inputWidth = options.width or 200
    local placeholder = options.placeholder

    local container = CreateFrame("Frame", nil, parent)
    container:SetSize(320, 24)

    -- Label
    local labelText = self:CreateLabel(container, {
        text = label,
        size = "normal"
    })
    labelText:SetPoint("LEFT", 0, 0)

    -- Input
    local input = CreateFrame("EditBox", nil, container, "InputBoxTemplate")
    input:SetSize(inputWidth, 22)
    input:SetPoint("LEFT", labelText, "RIGHT", 8, 0)
    if type(input.SetAutoFocus) == "function" then input:SetAutoFocus(false) end
    ApplyDefaultFont(input)

    local D = RGX:GetDesign()
    local focusRing
    if D and D.IsRoundedControls and D:IsRoundedControls() then
        -- "RGX Material Round": the Blizzard input skin is hidden and a rounded box drawn in its place, lit
        -- with the primary colour while the box has focus.
        for _, part in ipairs({ "Left", "Middle", "Right" }) do
            local tex = input[part]
            if type(tex) == "table" and tex.Hide then tex:Hide() end
        end
        local shape, paint = D:CreateRoundedShape(input, { inset = { -4, 0, -4, 0 }, radius = 8, color = "surface", borderColor = "border" })
        if input.SetTextInsets then input:SetTextInsets(4, 4, 0, 0) end
        input.shape = shape
        focusRing = paint
    end
    local nr, ng, nb, mr, mg, mb = 1, 1, 1, 0.6, 0.6, 0.6
    if D and type(D.Unpack) == "function" then
        nr, ng, nb = D:Unpack("text")
        mr, mg, mb = D:Unpack("subtext")
    end

    local function storedValue()
        local value = storage[key]
        if value == nil then value = default end
        return value
    end

    -- Placeholder text is display-only: it renders in the muted color while
    -- the stored value is empty and is never written back to storage. An
    -- empty commit resolves to the default (the Reset target).
    local showingPlaceholder = false
    local function project()
        local value = storedValue()
        showingPlaceholder = placeholder ~= nil and value == ""
        if showingPlaceholder then
            input:SetText(placeholder)
            input:SetTextColor(mr, mg, mb)
        else
            input:SetText(tostring(value))
            input:SetTextColor(nr, ng, nb)
        end
    end

    local function commit(text)
        text = text or ""
        if text == "" then text = default end
        storage[key] = text
        project()
        onChange(text)
    end

    local function commitAndBlur(widget)
        local text = widget:GetText()
        if showingPlaceholder then text = "" end
        commit(text)
        widget:ClearFocus()
    end

    input:SetScript("OnEditFocusGained", function()
        if showingPlaceholder then
            showingPlaceholder = false
            input:SetText("")
            input:SetTextColor(nr, ng, nb)
        end
    end)
    input:SetScript("OnEditFocusLost", function()
        project()
    end)
    input:SetScript("OnEnterPressed", commitAndBlur)
    -- Escape cancels the edit: the saved text comes back and nothing is stored.
    input:SetScript("OnEscapePressed", function(widget)
        widget:ClearFocus()
        project()
    end)
    if focusRing then
        -- Hooked after the SetScript calls above so the focus ring follows the scripts that stay.
        input:HookScript("OnEditFocusGained", function() focusRing.ring(D:Unpack("primary")) end)
        input:HookScript("OnEditFocusLost", function() focusRing.ring(D:Unpack("border")) end)
    end

    -- Reset
    local reset = self:CreateResetButton(container, function()
        commit(default)
    end)
    reset:SetPoint("LEFT", input, "RIGHT", 10, 0)

    if options.fitWidth then
        input:ClearAllPoints()
        reset:ClearAllPoints()
        reset:SetPoint("RIGHT", container, "RIGHT")
        input:SetPoint("RIGHT", reset, "LEFT", -10, 0)
        container:HookScript("OnSizeChanged", function(_, width)
            local labelWidth = math.min(labelText:GetStringWidth(), math.max(1, width * 0.4))
            labelText:SetWidth(labelWidth)
            input:SetWidth(math.max(1, math.min(inputWidth, width - labelWidth - reset:GetWidth() - 22)))
        end)
    end

    project()

    container.SetValue = function(first, maybe)
        -- Support both control:SetValue(v) and control.SetValue(v); nil resets to the default.
        local value
        if first == container then value = maybe else value = first end
        commit(value == nil and default or tostring(value))
    end
    container.GetValue = function() return storedValue() end
    container.Refresh = function() project() end

    container.label = labelText
    container.input = input
    container.resetButton = reset
    return container
end

--[[============================================================================
    LABEL
============================================================================]]

function UI:CreateLabel(parent, options)
    options = options or {}
    local text = options.text or ""
    local size = options.size or "normal"  -- small, normal, large
    local color = options.color or "normal"  -- normal, muted, accent, red, green
    local D = RGX:GetDesign()
    
    local label = parent:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    
    -- Set font size
    if size == "small" then
        label:SetFontObject("GameFontNormalSmall")
    elseif size == "large" then
        label:SetFontObject("GameFontNormalLarge")
    else
        label:SetFontObject("GameFontNormal")
    end
    ApplyDefaultFont(label)
    
    local colorKeys = {
        normal = "text",
        muted  = "subtext",
        accent = "accent",
        red    = "error",
        green  = "success",
        yellow = "warning",
    }

    if D then
        label:SetTextColor(D:Unpack(colorKeys[color] or "text"))
    else
        label:SetTextColor(1, 1, 1)
    end
    
    label:SetText(text)

    -- Long text (descriptions, help text) needs an explicit width to wrap at
    -- -- a FontString with no width auto-sizes to fit everything on one line
    -- and silently overflows the parent frame's edge instead of breaking.
    -- Wrapping is opt-in via options.width (fixed wrap width) or options.wrap
    -- (flow layouts supply the width, clamping the label to the row).
    if options.width then
        label:SetWidth(options.width)
        label:SetWordWrap(true)
        label:SetJustifyH(options.justify or "LEFT")
    elseif options.wrap then
        label:SetWordWrap(true)
        label:SetJustifyH(options.justify or "LEFT")
    end

    return label
end

--[[============================================================================
    RESET BUTTON
============================================================================]]

function UI:CreateResetButton(parent, onClick)
    local btn = CreateFrame("Button", nil, parent, "BackdropTemplate")
    local D = RGX:GetDesign()
    -- 24px wide: 2px transparent margin each side keeps the visual clear of adjacent controls
    btn:SetSize(24, 16)

    if D.UsesClientArt and D:UsesClientArt() then
        -- WoW Classic / WoW Forever: the client's own reset icon, with its highlight.
        btn:SetSize(18, 18)
        btn:SetNormalTexture("Interface\\Buttons\\UI-RefreshButton")
        btn:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight", "ADD")
        btn.bg = { SetColorTexture = function() end }
        btn.border = { SetBackdropBorderColor = function() end }
        btn.clientArt = true
    elseif D.IsRoundedControls and D:IsRoundedControls() then
        -- "RGX Material Round": a rounded chip with the same hover ring as the rounded buttons.
        local shape, paint = D:CreateRoundedShape(btn, { inset = { 2, 0, 2, 0 }, radius = 6, color = "surface", borderColor = "border" })
        btn.bg = { SetColorTexture = function(_, r, g, b) paint.fill(r, g, b, 1) end }
        btn.border = { SetBackdropBorderColor = function(_, r, g, b) paint.ring(r, g, b) end }
        btn.shape = shape
    else
        local bg = btn:CreateTexture(nil, "BACKGROUND")
        bg:SetPoint("TOPLEFT",     btn, "TOPLEFT",     2,  0)
        bg:SetPoint("BOTTOMRIGHT", btn, "BOTTOMRIGHT", -2, 0)
        bg:SetColorTexture(D:Unpack("surface"))
        btn.bg = bg

        local border = CreateFrame("Frame", nil, btn, "BackdropTemplate")
        border:SetPoint("TOPLEFT",     btn, "TOPLEFT",     2,  0)
        border:SetPoint("BOTTOMRIGHT", btn, "BOTTOMRIGHT", -2, 0)
        border:SetBackdrop({ edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
        border:SetBackdropBorderColor(D:Unpack("border"))
        btn.border = border
    end

    local lbl = btn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    lbl:SetAllPoints()
    lbl:SetJustifyH("CENTER")
    lbl:SetJustifyV("MIDDLE")
    lbl:SetText(btn.clientArt and "" or "R")
    lbl:SetTextColor(D:Unpack("subtext"))
    btn.lbl = lbl

    btn:SetScript("OnClick", onClick)
    btn:SetScript("OnEnter", function(self)
        local D = RGX:GetDesign()
        self.border:SetBackdropBorderColor(D:Unpack("primary"))
        self.bg:SetColorTexture(D:Unpack("hover"))
        self.lbl:SetTextColor(D:Unpack("primary"))
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText("Reset to default")
        GameTooltip:Show()
    end)
    btn:SetScript("OnLeave", function(self)
        local D = RGX:GetDesign()
        self.border:SetBackdropBorderColor(D:Unpack("border"))
        self.bg:SetColorTexture(D:Unpack("surface"))
        self.lbl:SetTextColor(D:Unpack("subtext"))
        GameTooltip:Hide()
    end)
    return btn
end

-- Click behavior uses the options table or SetScript("OnClick"). Hover
-- behavior must compose with the skin via HookScript or table callbacks.
-- Pcall-isolated like every other shared dispatch so
-- one consumer's handler error cannot break unrelated panels.
local function AttachButtonAction(btn, onClick)
    if type(onClick) ~= "function" then return btn end
    btn:SetScript("OnClick", function(self, button)
        local ok, err = pcall(onClick, self, button)
        if not ok and RGX and type(RGX.Error) == "function" then
            RGX:Error("[RGXUI] button onClick failed: " .. tostring(err))
        end
    end)
    return btn
end

local function UnpackButtonColor(button, key)
    local palette = button._rgxButtonColors
    if palette and palette[key] then return unpack(palette[key]) end
    local DD = RGX:GetDesign()
    if DD then return DD:Unpack(key) end
    return 1, 1, 1
end

-- UI:CreateButton(parent, textOrOpts[, w][, h])
-- Legacy positional form still works; the table form is the declared
-- ergonomic surface: { text, width, height, tooltip, onClick }.
function UI:CreateButton(parent, textOrOpts, w, h)
    local opts = nil
    local text = textOrOpts
    if type(textOrOpts) == "table" then
        opts = textOrOpts
        text = opts.text
        w = opts.width or w
        h = opts.height or h
    elseif type(textOrOpts) == "function" then
        -- UI:CreateButton(parent, onClickFn) is never valid — surface it.
        text = nil
        opts = { onClick = textOrOpts }
    end
    h = h or (opts and opts.height) or 22

    local D = RGX:GetDesign()
    local btn
    if D and type(D.CreateButton) == "function" then
        btn = D:CreateButton(parent, text, w, h,
            opts and opts.tooltip, opts and opts.tooltipBody)
    else
        btn = CreateFrame("Button", nil, parent, "BackdropTemplate")
        btn:SetSize(w or 120, h)
        local bg = btn:CreateTexture(nil, "BACKGROUND")
        btn.bg = bg
        bg:SetAllPoints()
        bg:SetColorTexture(D:Unpack("surface"))
        local border = CreateFrame("Frame", nil, btn, "BackdropTemplate")
        border:SetAllPoints()
        border:SetBackdrop({ edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
        border:SetBackdropBorderColor(D:Unpack("border"))
        btn.border = border
        local lbl = btn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        lbl:SetAllPoints()
        lbl:SetJustifyH("CENTER")
        lbl:SetJustifyV("MIDDLE")
        lbl:SetText(text or "")
        lbl:SetTextColor(D:Unpack("subtext"))
        btn.label = lbl
        btn:SetScript("OnEnter", function()
            local D2 = RGX:GetDesign()
            border:SetBackdropBorderColor(D2:Unpack("primary"))
            bg:SetColorTexture(D2:Unpack("hover"))
            lbl:SetTextColor(D2:Unpack("primary"))
        end)
        btn:SetScript("OnLeave", function()
            border:SetBackdropBorderColor(D:Unpack("border"))
            bg:SetColorTexture(D:Unpack("surface"))
            lbl:SetTextColor(D:Unpack("subtext"))
        end)
    end
    if opts and type(opts.onClick) == "function" then
        AttachButtonAction(btn, opts.onClick)
    end
    -- Optional selection state: a selected button keeps its hover styling
    -- after the pointer leaves (same contract as active option-tab buttons).
    -- Consumers call btn:SetSelected(bool); IsMouseOver is honored when present.
    btn._selected = false
    function btn:SetSelected(state)
        self._selected = state and true or false
        if self._selected then
            if self.border then self.border:SetBackdropBorderColor(UnpackButtonColor(self, "primary")) end
            if self.bg then self.bg:SetColorTexture(UnpackButtonColor(self, "hover")) end
            if self.label then self.label:SetTextColor(UnpackButtonColor(self, "primary")) end
        elseif not (self.IsMouseOver and self:IsMouseOver()) then
            if self.border then self.border:SetBackdropBorderColor(UnpackButtonColor(self, "border")) end
            if self.bg then self.bg:SetColorTexture(UnpackButtonColor(self, "surface")) end
            if self.label then self.label:SetTextColor(UnpackButtonColor(self, "subtext")) end
        end
    end
    if btn.IsSelected == nil then
        function btn:IsSelected() return self._selected == true end
    end
    btn:HookScript("OnLeave", function(self)
        if self._selected then self:SetSelected(true) end
    end)
    for _, entry in ipairs({ { "OnEnter", "onEnter" }, { "OnLeave", "onLeave" } }) do
        local callback = opts and opts[entry[2]]
        if type(callback) == "function" then
            local script = entry[1]
            btn:HookScript(script, function(self, ...)
                local ok, err = pcall(callback, self, ...)
                if not ok and RGX and type(RGX.Error) == "function" then
                    RGX:Error("[RGXUI] button " .. script .. " failed: " .. tostring(err))
                end
            end)
        end
    end
    return btn
end

-- Standard window close ("X") button attachable to any framework-built
-- window, dialog, or panel, so consumers never hand-roll window chrome.
-- Uses the native UIPanelCloseButton art on every supported flavor.
-- opts: width/height (default 30), point/relativePoint (default TOPRIGHT),
-- relativeTo (default parent), x/y (default 0), onClick (default hides the
-- parent), tooltip (optional hover text), hidden (start hidden).
-- Returns the button; find it later via parent.closeButton or your own ref.
function UI:CreateCloseButton(parent, opts)
    assert(parent, "RGX UI: CreateCloseButton requires a parent frame")
    opts = opts or {}
    local button = CreateFrame("Button", nil, parent, "UIPanelCloseButton")
    button:SetSize(opts.width or 30, opts.height or 30)
    button:ClearAllPoints()
    local point = opts.point or "TOPRIGHT"
    local relativeTo = opts.relativeTo or parent
    local relativePoint = opts.relativePoint or point
    button:SetPoint(point, relativeTo, relativePoint, opts.x or 0, opts.y or 0)
    local onClick = opts.onClick
    if type(onClick) ~= "function" then
        onClick = function()
            if parent and parent.Hide then parent:Hide() end
        end
    end
    button:SetScript("OnClick", onClick)
    if opts.tooltip then
        button:SetScript("OnEnter", function(self)
            if GameTooltip then
                GameTooltip:SetOwner(self, "ANCHOR_TOPLEFT")
                GameTooltip:SetText(opts.tooltip, 1, 1, 1, 1, true)
                GameTooltip:Show()
            end
        end)
        button:SetScript("OnLeave", function()
            if GameTooltip then GameTooltip:Hide() end
        end)
    end
    if opts.hidden then
        button:Hide()
    end
    parent.closeButton = button
    return button
end

-- Sub-menu configuration affordance: a small gear button attached to a
-- control (or any anchor frame) that opens a configuration dialog, so
-- consumers never hand-roll "advanced settings" chrome. opts: point /
-- relativeTo / relativePoint / x / y (default RIGHT of the anchor, 6, 0),
-- onClick (default: Show opts.dialog), dialog (frame to show), tooltip,
-- width/height (default 18), hidden. The button publishes itself as
-- opts.anchor.configButton when an anchor is given.
function UI:CreateConfigButton(anchor, opts)
    assert(anchor, "RGX UI: CreateConfigButton requires an anchor frame")
    opts = opts or {}
    local button = CreateFrame("Button", nil, anchor:GetParent() or anchor)
    button:SetSize(opts.width or 18, opts.height or 18)
    button:ClearAllPoints()
    local point = opts.point or "LEFT"
    local relativeTo = opts.relativeTo or anchor
    local relativePoint = opts.relativePoint or "RIGHT"
    button:SetPoint(point, relativeTo, relativePoint, opts.x or 6, opts.y or 0)
    local gear = button:CreateTexture(nil, "ARTWORK")
    gear:SetAllPoints()
    gear:SetTexture(opts.icon or "Interface\\WorldMap\\Gear_64.png")
    local texCoords = opts.texCoords or (opts.icon and { 0, 1, 0, 1 }) or { 0, 0.5, 0, 0.5 }
    gear:SetTexCoord(unpack(texCoords))
    local desaturate = opts.desaturate ~= false
    gear:SetDesaturated(desaturate)
    button.gear = gear
    button:SetScript("OnEnter", function(self)
        gear:SetDesaturated(false)
        if opts.tooltip and GameTooltip then
            GameTooltip:SetOwner(self, "ANCHOR_TOPLEFT")
            GameTooltip:SetText(opts.tooltip, 1, 1, 1, 1, true)
            GameTooltip:Show()
        end
    end)
    button:SetScript("OnLeave", function()
        gear:SetDesaturated(desaturate)
        if GameTooltip then GameTooltip:Hide() end
    end)
    local onClick = opts.onClick
    if type(onClick) ~= "function" then
        local dialog = opts.dialog
        onClick = function()
            if dialog and dialog.Show then dialog:Show() end
        end
    end
    button:SetScript("OnClick", onClick)
    if opts.hidden then
        button:Hide()
    end
    anchor.configButton = button
    return button
end

-- Deferred dialogs resolve the owner again at open time so suite overrides and
-- changes made since the panel was built use the same scope as panel content.
function UI:_WithPopupTheme(owner, build)
    while owner do
        if owner._withPopupTheme then
            return owner._withPopupTheme(build)
        end
        if owner._brand and type(owner._brand.Build) == "function" then
            return owner._brand:Build(build)
        end
        owner = type(owner.GetParent) == "function" and owner:GetParent() or nil
    end
    return build()
end

function UI:_PopupAppearanceKey()
    local D = RGX:GetDesign()
    if not D then return "" end
    local primaryR, primaryG, primaryB = D:Unpack("primary")
    local accentR, accentG, accentB = D:Unpack("accent")
    return string.format("%s:%s:%.17g:%.17g:%.17g:%.17g:%.17g:%.17g",
        type(D.GetStyleId) == "function" and D:GetStyleId() or "",
        D.cornerStyle or "", primaryR, primaryG, primaryB, accentR, accentG, accentB)
end

-- Titled configuration dialog for a control's advanced settings: design-skinned
-- frame with the framework close button and an optional Reset action.
-- opts: title (required), width/height (default 420x260), onReset (function),
-- onShow (function), strata (default "FULLSCREEN_DIALOG"), hidden (bool).
-- Consumers populate the returned frame; show it from a CreateConfigButton.
local function CreateConfigDialog(self, parent, opts)
    opts = opts or {}
    local D = RGX:GetDesign()
    local dialog
    if D and type(D.CreateFrame) == "function" then
        dialog = D:CreateFrame(parent or UIParent, {
            name = opts.name,
            width = opts.width or 420, height = opts.height or 260,
            square = opts.square, bgAlpha = 0.95,
        })
    else
        dialog = CreateFrame("Frame", opts.name, parent or UIParent, "BackdropTemplate")
        dialog:SetSize(opts.width or 420, opts.height or 260)
    end
    dialog:SetFrameStrata(opts.strata or "FULLSCREEN_DIALOG")
    dialog:SetClampedToScreen(true)
    dialog:EnableMouse(true)
    dialog:SetMovable(true)
    dialog:RegisterForDrag("LeftButton")
    dialog:SetScript("OnDragStart", function(self) self:StartMoving() end)
    dialog:SetScript("OnDragStop", function(self) self:StopMovingOrSizing() end)
    if not dialog.SetPanelColor then
        dialog:SetBackdrop({
            bgFile = "Interface\\Buttons\\WHITE8x8",
            edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1,
        })
        if D then
            dialog:SetBackdropColor(D:Unpack("surface"))
            dialog:SetBackdropBorderColor(D:Unpack("border"))
        else
            dialog:SetBackdropColor(0.05, 0.05, 0.05, 0.95)
            dialog:SetBackdropBorderColor(0.137, 0.137, 0.173)
        end
    end

    if opts.resizable == true and type(dialog.SetResizable) == "function" then
        dialog.resizable = self:SetResizeBounds(dialog, opts.minWidth or 280,
            opts.minHeight or 180, opts.maxWidth or 1400, opts.maxHeight or 1000)
        dialog:SetResizable(dialog.resizable)
        if dialog.resizable then
            local grip = CreateFrame("Button", nil, dialog)
            grip:SetSize(16, 16)
            grip:SetPoint("BOTTOMRIGHT", dialog, "BOTTOMRIGHT", -2, 2)
            grip:SetNormalTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
            grip:RegisterForDrag("LeftButton")
            grip:SetScript("OnDragStart", function() dialog:StartSizing("BOTTOMRIGHT") end)
            grip:SetScript("OnDragStop", function()
                dialog:StopMovingOrSizing()
                if type(opts.onResize) == "function" then
                    local ok, err = pcall(opts.onResize, dialog:GetWidth(), dialog:GetHeight(), dialog)
                    if not ok then RGX:Error("[RGXUI] resize callback failed: " .. tostring(err)) end
                end
            end)
            dialog.resizeGrip = grip
        end
    end

    local title = dialog:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 16, -12)
    title:SetText(opts.title or "Configuration")
    if D then
        title:SetTextColor(D:Unpack("primary"))
    end
    dialog.titleText = title

    self:CreateCloseButton(dialog, { onClick = function() dialog:Hide() end })

    if type(opts.onReset) == "function" then
        local reset = self:CreateButton(dialog, {
            text = "Reset",
            width = 90,
            onClick = function() opts.onReset() end,
        })
        reset:SetPoint("BOTTOMLEFT", 16, 14)
        dialog.resetButton = reset
    end

    if type(opts.onShow) == "function" then
        dialog:HookScript("OnShow", opts.onShow)
    end
    if opts.hidden ~= false then
        dialog:Hide()
    end
    return dialog
end

function UI:CreateConfigDialog(parent, opts)
    return self:_WithPopupTheme(parent, function()
        return CreateConfigDialog(self, parent, opts)
    end)
end

-- Themed StaticPopup replacement: one visible confirm dialog with a message
-- plus Confirm/Cancel, ESC-closable, reconfigured on every call so a popup
-- never needs a consumer-side StaticPopupDialogs table.
-- UI:Confirm({ title = "Reset", message = "Are you sure?",
--     confirm = "Yes", cancel = "No", onConfirm = fn,
--     width = 340, height = 160 })
local function ShowConfirm(self, opts)
    local width, height = opts.width or 340, opts.height or 160
    local host = self._confirmHost
    if not host then
        host = CreateFrame("Frame", "RGXConfirmDialog", UIParent)
        host:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
        host:SetSize(1, 1)
        host:SetScript("OnHide", function()
            if self._confirmDialog and self._confirmDialog:IsShown() then
                self._confirmDialog:Hide()
            end
        end)
        self._confirmHost = host
        self._confirmDialogs = {}
        if type(UISpecialFrames) == "table" then
            local listed = false
            for _, name in ipairs(UISpecialFrames) do
                if name == "RGXConfirmDialog" then listed = true break end
            end
            if not listed then table.insert(UISpecialFrames, "RGXConfirmDialog") end
        end
    end

    local appearance = self:_PopupAppearanceKey()
    local dialog = self._confirmDialogs[appearance]
    if not dialog then
        dialog = CreateConfigDialog(self, host, {
            title = opts.title or "Confirm",
            width = width, height = height,
        })
        dialog:SetPoint("CENTER", host, "CENTER", 0, 0)
        dialog.message = self:CreateLabel(dialog, {
            text = "", width = math.max(1, width - 32),
        })
        dialog.message:SetPoint("TOPLEFT", dialog, "TOPLEFT", 16, -44)
        dialog.confirmButton = self:CreateButton(dialog, {
            text = opts.confirm or "Confirm", width = 84, height = 22,
            onClick = function()
                local cb = dialog._onConfirm
                dialog._onConfirm = nil
                dialog:Hide()
                if type(cb) == "function" then
                    local ok, err = pcall(cb)
                    if not ok and RGX and type(RGX.Error) == "function" then
                        RGX:Error("[RGXUI] confirm callback failed: " .. tostring(err))
                    end
                end
            end,
        })
        dialog.cancelButton = self:CreateButton(dialog, {
            text = opts.cancel or "Cancel", width = 84, height = 22,
            onClick = function() dialog:Hide() end,
        })
        self._confirmDialogs[appearance] = dialog
        dialog:HookScript("OnHide", function()
            if self._confirmDialog == dialog and host:IsShown() then host:Hide() end
        end)
    end
    if self._confirmDialog and self._confirmDialog ~= dialog then
        self._confirmDialog:Hide()
        self._confirmDialog._onConfirm = nil
    end
    self._confirmDialog = dialog
    dialog:SetSize(width, height)
    if dialog.titleText then dialog.titleText:SetText(opts.title or "Confirm") end
    dialog.message:SetWidth(math.max(1, width - 32))
    dialog.message:SetText(opts.message or "")
    if dialog.confirmButton.label then
        dialog.confirmButton.label:SetText(opts.confirm or "Confirm")
    end
    if dialog.cancelButton.label then
        dialog.cancelButton.label:SetText(opts.cancel or "Cancel")
    end
    local pairWidth = 84 + 8 + 84
    dialog.confirmButton:ClearAllPoints()
    dialog.confirmButton:SetPoint("BOTTOMLEFT", dialog, "BOTTOMLEFT",
        math.max(0, (width - pairWidth) / 2), 14)
    dialog.cancelButton:ClearAllPoints()
    dialog.cancelButton:SetPoint("LEFT", dialog.confirmButton, "RIGHT", 8, 0)
    dialog._onConfirm = opts.onConfirm
    host:Show()
    dialog:Show()
    return dialog
end

function UI:Confirm(opts)
    opts = opts or {}
    return self:_WithPopupTheme(opts.parent, function()
        return ShowConfirm(self, opts)
    end)
end

--[[============================================================================
    SECTION/PANEL
============================================================================]]

-- A scrollable canvas for card layouts taller than an options tab. Keep the
-- scrollbar and clipping in the framework so consumers only position cards.
function UI:CreateScrollPage(parent, height)
    -- Intrinsic clipping viewport: framework pages never expose native bars.
    local scroll = CreateFrame("ScrollFrame", nil, parent)
    scroll:SetPoint("TOPLEFT", parent, "TOPLEFT", 8, -8)
    scroll:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", -8, 8)

    local canvas = CreateFrame("Frame", nil, scroll)
    canvas:SetHeight(height or 620)
    canvas:SetWidth(math.max(1, scroll:GetWidth()))
    scroll:SetScrollChild(canvas)
    local function clampScroll()
        local max = math.max(0, scroll:GetVerticalScrollRange())
        scroll:SetVerticalScroll(math.max(0, math.min(max, scroll:GetVerticalScroll())))
    end
    scroll:EnableMouseWheel(true)
    scroll:SetScript("OnMouseWheel", function(self, delta)
        local max = math.max(0, self:GetVerticalScrollRange())
        self:SetVerticalScroll(math.max(0, math.min(max, self:GetVerticalScroll() - delta * 30)))
    end)
    scroll:HookScript("OnShow", clampScroll)
    scroll:HookScript("OnSizeChanged", function(self, width)
        canvas:SetWidth(math.max(1, width))
        clampScroll()
    end)
    canvas:HookScript("OnSizeChanged", clampScroll)
    return canvas, scroll
end

function UI:CreateSection(parent, options)
    options = options or {}
    local title = options.title or "Section"
    local width = options.width or 300
    local height = options.height or 200
    local D = RGX:GetDesign()
    assert(D and type(D.CreateSection) == "function", "RGX UI: section design unavailable")
    -- Share the consumer-proven section skin; RGXUI owns placement, RGXDesign textures.
    -- The card body follows the interface style: a style whose header band is rounded (RGX Material Round,
    -- WoW Forever) gets a rounded body to match; the others keep the square backdrop. options.square overrides.
    local square = options.square
    if square == nil then
        local style = D.styleOptions or {}
        square = style.headerStyle ~= "rounded"
    end
    local section = D:CreateSection(parent, title ~= "" and title or nil, options.icon, { square = square })
    section:SetSize(width, height)
    section.headerBand = section.header
    -- Measure direct widgets after the consumer finishes building the card.
    -- Children can be Frames or FontStrings; do not depend on a fixed count,
    -- particular widget type, or the consumer's hand-maintained y offsets.
    function section:FitContent(padding)
        local top = self.content:GetTop()
        local deepest = 0
        local function measure(region)
            if not region or (region.IsShown and not region:IsShown()) then return end
            local bottom = region.GetBottom and region:GetBottom()
            if top and type(bottom) == "number" then
                deepest = math.max(deepest, top - bottom)
            elseif region.GetPoint and region.GetHeight then
                local _, relative, relativePoint, _, y = region:GetPoint(1)
                if relative == self.content and (relativePoint == "TOPLEFT" or relativePoint == "TOP")
                    and type(y) == "number" then
                    deepest = math.max(deepest, -y + (region:GetHeight() or 0))
                end
            end
        end
        for _, child in ipairs({self.content:GetChildren()}) do measure(child) end
        for _, region in ipairs({self.content:GetRegions()}) do measure(region) end
        if deepest > 0 then
            self:SetHeight(self.contentTopInset + deepest + self.contentBottomInset + (padding or 2))
        end
        return self:GetHeight()
    end
    return section
end

--[[============================================================================
    PREVIEW FRAME
============================================================================]]

function UI:CreatePreviewFrame(parent, options)
    options = options or {}
    local width = options.width or 250
    local height = options.height or 150
    local D = RGX:GetDesign()
    
    local frame = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    frame:SetSize(width, height)
    frame:SetBackdrop(self.backdrop)
    local sr, sg, sb = D:Unpack("surface")
    frame:SetBackdropColor(sr, sg, sb, 0.9)
    frame:SetBackdropBorderColor(D:Unpack("border"))
    
    -- Label
    frame.label = self:CreateLabel(frame, {
        text = options.title or "Preview",
        size = "normal",
        color = "muted"
    })
    frame.label:SetPoint("TOP", 0, -8)
    
    -- Preview content area
    frame.preview = CreateFrame("Frame", nil, frame)
    frame.preview:SetPoint("CENTER", 0, -10)
    frame.preview:SetSize(width - 20, height - 40)
    
    -- Background for preview
    frame.preview.bg = frame.preview:CreateTexture(nil, "BACKGROUND")
    frame.preview.bg:SetAllPoints()
    frame.preview.bg:SetColorTexture(D:Unpack("background"))
    
    return frame
end

--[[============================================================================
    SWITCH — sliding on/off control (consumer module-page style)

    UI:CreateSwitch(parent, options)
    options:
        key      storage key (when storage given)
        label    text shown left of the switch
        default  default state when storage has no value (default true)
        storage  settings table (optional; without it the switch is stateless
                 and reports via onChange)
        onChange function(enabled)
    Returns a container with .switchFrame / .toggle / .label / .Refresh and
    container.checkbox (a Button emulating GetChecked) for compatibility.
============================================================================]]

function UI:CreateSwitch(parent, options)
    options = options or {}
    local D = RGX:GetDesign()
    -- The ON track and the ON text are the building mod's primary colour (resolved now, inside its own theme
    -- scope: a later toggle happens when the shared theme may belong to another mod).
    local pr, pg, pb = 0.02, 0.87, 0.98
    if D then pr, pg, pb = D:Unpack("primary") end
    local onHex = string.format("|cff%02x%02x%02x", math.floor(pr * 255 + 0.5), math.floor(pg * 255 + 0.5), math.floor(pb * 255 + 0.5))
    local sr, sg, sb = 0.6, 0.6, 0.6
    if D then sr, sg, sb = D:Unpack("subtext") end
    local offHex = string.format("|cff%02x%02x%02x", math.floor(sr * 255 + 0.5), math.floor(sg * 255 + 0.5), math.floor(sb * 255 + 0.5))
    local br, bg_, bb = 0.30, 0.30, 0.30
    if D then br, bg_, bb = D:Unpack("border") end

    local container = CreateFrame("Button", nil, parent)
    container:SetSize(200, 22)
    container:RegisterForClicks("LeftButtonUp")

    -- Status text (right of label area, matches consumer module toggles)
    container.label = self:CreateLabel(container, {
        text = options.label or "",
        size = "small",
    })
    container.label:SetPoint("LEFT", 0, 0)

    local status = container:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    status:SetPoint("RIGHT", container, "RIGHT", -52, 0)
    ApplyDefaultFont(status)
    container.status = status

    -- Track
    local switchFrame = CreateFrame("Frame", nil, container)
    switchFrame:SetSize(44, 20)
    switchFrame:SetPoint("RIGHT", container, "RIGHT", 0, 0)
    container.switchFrame = switchFrame

    -- The label stops before the ON/OFF text, which itself sits left of the
    -- 44px track. Within that boundary the whole label wraps instead of being
    -- ellipsized; the row grows to its measured height before the flow layout
    -- positions the next control.
    container.label:ClearAllPoints()
    container.label:SetPoint("LEFT", container, "LEFT", 0, 0)
    container.label:SetJustifyH("LEFT")
    container.label:SetJustifyV("MIDDLE")
    if container.label.SetWordWrap then container.label:SetWordWrap(true) end
    local fittingLabel = false
    local function FitLabel()
        if fittingLabel then return end
        fittingLabel = true
        -- FontStrings need an explicit width to wrap and report their full
        -- height reliably, particularly when the host is a Settings canvas.
        container.label:SetWidth(math.max(1, container:GetWidth() - 90))
        local textHeight = container.label.GetStringHeight and container.label:GetStringHeight() or 12
        local wanted = math.max(22, math.ceil(textHeight + 8))
        if math.abs((container:GetHeight() or 0) - wanted) > 0.1 then container:SetHeight(wanted) end
        fittingLabel = false
    end
    -- Flow layouts assign width immediately before measuring row height. Wrap
    -- the native setters too, so fitting never depends on event timing.
    for _, method in ipairs({ "SetWidth", "SetSize" }) do
        local base = container[method]
        if type(base) == "function" then
            container[method] = function(self, ...) base(self, ...); FitLabel() end
        end
    end
    container:HookScript("OnSizeChanged", FitLabel)
    FitLabel()

    local switchBg, toggleBg
    local rounded = D and D.IsRoundedControls and D:IsRoundedControls()

    -- Thumb
    local toggle = CreateFrame("Frame", nil, switchFrame)
    toggle:SetSize(18, 18)
    toggle:EnableMouse(false)
    container.toggle = toggle

    local clientArt = D and D.UsesClientArt and D:UsesClientArt() and D.SetAtlasOr
    if clientArt then
        -- WoW Classic / WoW Forever: the client's own bar and knob art. The bar's middle shows the mod's primary
        -- colour when ON (a fill inside the bar), the knob is the client's slider knob.
        local mid = switchFrame:CreateTexture(nil, "BORDER")
        if D:SetAtlasOr(mid, "_Minimal_SliderBar_Middle") then
            mid:SetPoint("LEFT", switchFrame, "LEFT", 4, 0)
            mid:SetPoint("RIGHT", switchFrame, "RIGHT", -4, 0)
            mid:SetHeight(12)
            local left = switchFrame:CreateTexture(nil, "BORDER")
            D:SetAtlasOr(left, "Minimal_SliderBar_Left", nil, true)
            left:SetPoint("RIGHT", mid, "LEFT", 0, 0)
            local right = switchFrame:CreateTexture(nil, "BORDER")
            D:SetAtlasOr(right, "Minimal_SliderBar_Right", nil, true)
            right:SetPoint("LEFT", mid, "RIGHT", 0, 0)
            local fillTex = switchFrame:CreateTexture(nil, "ARTWORK")
            fillTex:SetPoint("TOPLEFT", mid, "TOPLEFT", 0, -3)
            fillTex:SetPoint("BOTTOMRIGHT", mid, "BOTTOMRIGHT", 0, 3)
            fillTex:SetTexture("Interface\\Buttons\\WHITE8x8")
            switchBg = { SetVertexColor = function(_, r, g, b) fillTex:SetVertexColor(r, g, b, (r == br and g == bg_ and b == bb) and 0 or 0.85) end }
            local knob = toggle:CreateTexture(nil, "OVERLAY")
            if D:SetAtlasOr(knob, "Minimal_SliderBar_Button", nil, true) then
                knob:SetPoint("CENTER", toggle, "CENTER", 0, 0)
            else
                knob:SetAllPoints(); knob:SetTexture("Interface\\Buttons\\WHITE8x8")
            end
            toggleBg = { SetVertexColor = function() end }
            container.clientArt = true
        else
            mid:Hide()
            clientArt = nil
        end
    end
    if clientArt then
        -- drawn above
    elseif rounded then
        -- "RGX Material Round": a pill track and a round thumb instead of two squares.
        local trackShape, trackPaint = D:CreateRoundedShape(switchFrame, { radius = 10, color = "border", borderColor = "border" })
        switchBg = { SetVertexColor = function(_, r, g, b, a) trackPaint.fill(r, g, b, a or 1) end }
        container.trackShape = trackShape
        local thumbShape, thumbPaint = D:CreateRoundedShape(toggle, { radius = 9, color = "text", borderColor = "text" })
        toggleBg = { SetVertexColor = function(_, r, g, b, a) thumbPaint.fill(r, g, b, a or 1); thumbPaint.ring(r, g, b) end }
        container.thumbShape = thumbShape
    else
        switchBg = switchFrame:CreateTexture(nil, "BACKGROUND")
        switchBg:SetAllPoints()
        switchBg:SetTexture("Interface\\Buttons\\WHITE8x8")

        toggleBg = toggle:CreateTexture(nil, "ARTWORK")
        toggleBg:SetAllPoints()
        toggleBg:SetTexture("Interface\\Buttons\\WHITE8x8")
    end
    toggleBg:SetVertexColor(0.92, 0.92, 0.92, 1)

    local storage   = options.storage
    local key       = options.key
    local default   = options.default
    if default == nil then default = true end
    local onChange  = options.onChange or function() end
    if not (storage and key) then
        container._enabled = (default == true)
    end

    local function IsEnabled()
        if storage and key then
            local v = storage[key]
            if v == nil then return default end
            return v and true or false
        end
        return container._enabled == true
    end

    function container:Refresh()
        local enabled = IsEnabled()
        toggle:ClearAllPoints()
        if enabled then
            toggle:SetPoint("RIGHT", switchFrame, "RIGHT", -1, 0)
            switchBg:SetVertexColor(pr, pg, pb, 1)
            status:SetText(onHex .. "ON|r")
        else
            toggle:SetPoint("LEFT", switchFrame, "LEFT", 1, 0)
            switchBg:SetVertexColor(br, bg_, bb, 1)
            status:SetText(offHex .. "OFF|r")
        end
    end

    container:SetScript("OnClick", function()
        local nextState = not IsEnabled()
        if storage and key then
            storage[key] = nextState
        else
            container._enabled = nextState
        end
        container:Refresh()
        onChange(nextState)
    end)

    -- Compatibility shim so generic refresh code can SetChecked/GetChecked
    local fake = { checked = IsEnabled() }
    function fake:GetChecked()  return IsEnabled() end
    function fake:SetChecked(s) if storage and key then storage[key] = s and true or false else container._enabled = s and true or false end; container:Refresh() end
    function fake:SetScript() end
    container.checkbox = fake

    container:Refresh()
    return container
end

--[[============================================================================
    DEBUG PAGE — the family diagnostics page

    Every RGX addon's debug page is this page, so the layout and the options
    read the same everywhere. Geometry follows BLU's debug page: a 44px page
    band carrying the icon, title, one-line hint, ON/OFF status and the master
    switch, then a "Debug Scopes" card with two centred columns of tick boxes
    and a description under every one of them.

    UI:CreateDebugPage(parent, options)
        title           band title                       ("Debug Options")
        description     band hint                        ("Choose diagnostic messages printed to chat")
        scopesTitle     scopes card title                ("Debug Scopes")
        icon            band, card and status icon       (gear)
        scopes          { { key, label, description, default }, ... } in display order
        state           table holding the master switch  (required for a live switch)
        masterKey       key in state for the master switch ("enabled")
        scopeStorage    table holding every scope flag   (default: state)
        scopeDefault    scope value when neither the scope entry nor scopeStorage sets one (true)
        onMasterChange  function(value) after the master switch changed
        onScopeChange   function(key, value) after a scope changed
        inset           page inset inside its host (10)
        scopesHeight    fixed card height in pixels      (fitted to the rows by default)

    Returns the page frame with .header, .title, .description, .status,
    .masterSwitch, .scopes (the card), .scopeRows, .Refresh() and .SetMaster(on).
    Consumers host the page inside their options panel, exactly like Terrain
    Indicator: the header bug icon selects the page, nothing pops out.
============================================================================]]

local DEBUG_PAGE = {
    inset = 10,
    bandHeight = 44,
    iconSize = 24,
    iconInset = 10,
    titleGap = 8,
    hintGap = 16,
    statusRight = -60,
    switchRight = -10,
    switchWidth = 44,
    switchHeight = 20,
    knobSize = 18,
    cardGap = 12,
    scopeTop = 4,
    rowStep = 40,
    scopeWidth = 226,
    detailWidth = 200,
    detailGap = 26,
    columnGap = 24,
    cardTopInset = 42,
    cardBottomInset = 12,
}

-- The master switch is BLU's: an 18px knob on a 44px track, the whole track a
-- hit area, the track in the building addon's primary colour while it is on.
local function CreateDebugSwitch(parent, initial, onToggle)
    local D = RGX:GetDesign()
    local pr, pg, pb = 0.02, 0.87, 0.98
    if D then pr, pg, pb = D:Unpack("primary") end

    local track = CreateFrame("Frame", nil, parent)
    track:SetSize(DEBUG_PAGE.switchWidth, DEBUG_PAGE.switchHeight)

    local trackBg = track:CreateTexture(nil, "BACKGROUND")
    trackBg:SetAllPoints()
    trackBg:SetTexture("Interface\\Buttons\\WHITE8x8")

    local button = CreateFrame("Button", nil, track)
    -- A button sized to the knob alone makes most of the visible switch dead,
    -- which reads as "the toggle does nothing".
    button:SetAllPoints(track)
    button:EnableMouse(true)

    local knob = button:CreateTexture(nil, "ARTWORK")
    knob:SetSize(DEBUG_PAGE.knobSize, DEBUG_PAGE.knobSize)
    knob:SetTexture("Interface\\Buttons\\WHITE8x8")
    knob:SetVertexColor(0.92, 0.92, 0.92, 1)

    local function Paint(on)
        knob:ClearAllPoints()
        if on then
            knob:SetPoint("RIGHT", track, "RIGHT", -1, 0)
            trackBg:SetVertexColor(pr, pg, pb, 1)
        else
            knob:SetPoint("LEFT", track, "LEFT", 1, 0)
            trackBg:SetVertexColor(0.3, 0.3, 0.3, 1)
        end
    end
    Paint(initial == true)

    button:SetScript("OnClick", function()
        if type(onToggle) == "function" then onToggle() end
    end)

    track.button, track.knob, track.track, track.Paint = button, knob, trackBg, Paint
    return track
end

function UI:CreateDebugPage(parent, options)
    options = options or {}
    local D = RGX:GetDesign()
    local scopes = options.scopes or {}
    local state = type(options.state) == "table" and options.state or {}
    local scopeStorage = type(options.scopeStorage) == "table" and options.scopeStorage or state
    local masterKey = options.masterKey or "enabled"
    local scopeDefault = options.scopeDefault
    if scopeDefault == nil then scopeDefault = true end
    local icon = options.icon or "Interface\\Icons\\INV_Misc_Gear_03"

    local function Unpack(role)
        if D and type(D.Unpack) == "function" then return D:Unpack(role) end
        return 1, 1, 1
    end
    local pr, pg, pb = Unpack("primary")
    local br, bg, bb = Unpack("background")
    local sr, sg, sb = Unpack("subtext")

    local inset = options.inset or DEBUG_PAGE.inset
    local content = CreateFrame("Frame", nil, parent)
    content:SetPoint("TOPLEFT", parent, "TOPLEFT", inset, -inset)
    content:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", -inset, inset)

    local pageBg = content:CreateTexture(nil, "BACKGROUND")
    pageBg:SetAllPoints()
    pageBg:SetColorTexture(br, bg, bb, 0.35)

    -- Page band. With the global theme override off it keeps the family's
    -- neutral band so branding lives on the title and never on the edge.
    local band = CreateFrame("Frame", nil, content, "BackdropTemplate")
    band:SetPoint("TOPLEFT", content, "TOPLEFT", 0, 0)
    band:SetPoint("TOPRIGHT", content, "TOPRIGHT", 0, 0)
    band:SetHeight(DEBUG_PAGE.bandHeight)
    if D and type(D.ApplyBackdrop) == "function" then
        D:ApplyBackdrop(band, "solid", 0.95)
    else
        band:SetBackdrop({
            bgFile = "Interface\\Buttons\\WHITE8x8",
            edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1,
        })
    end
    if D and type(D.IsThemeOverride) == "function" and not D:IsThemeOverride() then
        band:SetBackdropColor(0.06, 0.10, 0.16, 0.95)
        band:SetBackdropBorderColor(0.14, 0.20, 0.28, 1)
    elseif D and type(D.GetColor) == "function" then
        local fill, edge = D:GetColor("headerFill"), D:GetColor("border")
        band:SetBackdropColor(fill[1], fill[2], fill[3], 0.95)
        band:SetBackdropBorderColor(edge[1], edge[2], edge[3], 1)
    else
        band:SetBackdropColor(br, bg, bb, 0.95)
        band:SetBackdropBorderColor(0.14, 0.20, 0.28, 1)
    end

    local bandIcon = band:CreateTexture(nil, "ARTWORK")
    bandIcon:SetSize(DEBUG_PAGE.iconSize, DEBUG_PAGE.iconSize)
    bandIcon:SetPoint("LEFT", DEBUG_PAGE.iconInset, 0)
    bandIcon:SetTexture(icon)

    local title = band:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    ApplyDefaultFont(title)
    title:SetPoint("LEFT", bandIcon, "RIGHT", DEBUG_PAGE.titleGap, 0)
    title:SetJustifyV("MIDDLE")
    title:SetText(options.title or "Debug Options")
    title:SetTextColor(pr, pg, pb)

    local status = band:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    status:SetPoint("RIGHT", band, "RIGHT", DEBUG_PAGE.statusRight, 0)

    local hint = band:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    ApplyDefaultFont(hint)
    hint:SetPoint("LEFT", title, "RIGHT", DEBUG_PAGE.hintGap, 0)
    hint:SetPoint("RIGHT", status, "LEFT", -10, 0)
    hint:SetJustifyH("RIGHT")
    hint:SetJustifyV("MIDDLE")
    hint:SetWordWrap(false)
    hint:SetTextColor(sr, sg, sb)
    hint:SetText(options.description or "Choose diagnostic messages printed to chat")

    local function MasterOn()
        return state[masterKey] == true
    end

    local switch
    local function PaintMaster()
        local on = MasterOn()
        if switch then switch.Paint(on) end
        status:SetText(on and "|cff00ff00ON|r" or "|cffff0000OFF|r")
    end
    switch = CreateDebugSwitch(band, MasterOn(), function()
        local value = not MasterOn()
        state[masterKey] = value
        PaintMaster()
        if type(options.onMasterChange) == "function" then options.onMasterChange(value) end
    end)
    switch:SetPoint("RIGHT", band, "RIGHT", DEBUG_PAGE.switchRight, 0)
    PaintMaster()

    local rows = math.max(1, math.ceil(#scopes / 2))
    local card = self:CreateCard(content, {
        title = options.scopesTitle or "Debug Scopes",
        icon = icon,
        columns = 2,
        -- Pinned to BLU's row width and gap: the two columns centre as one
        -- block, the left one's descriptions end on the page centre and the
        -- right one's start just past it.
        columnWidth = DEBUG_PAGE.scopeWidth,
        columnGap = DEBUG_PAGE.columnGap,
        height = options.scopesHeight
            or (DEBUG_PAGE.cardTopInset + DEBUG_PAGE.scopeTop + rows * DEBUG_PAGE.rowStep + DEBUG_PAGE.cardBottomInset),
    })
    card:ClearAllPoints()
    card:SetPoint("TOPLEFT", band, "BOTTOMLEFT", 0, -DEBUG_PAGE.cardGap)
    card:SetPoint("TOPRIGHT", band, "BOTTOMRIGHT", 0, -DEBUG_PAGE.cardGap)

    local columns = card.columns or { card.content, card.content }
    local scopeRows = {}
    for index, scope in ipairs(scopes) do
        local column = columns[((index - 1) % 2) + 1] or card.content
        local row = math.floor((index - 1) / 2)
        local y = -DEBUG_PAGE.scopeTop - row * DEBUG_PAGE.rowStep

        local value = scopeStorage[scope.key]
        if value == nil then value = scope.default end
        if value == nil then value = scopeDefault end

        local key = scope.key
        local checkbox = self:CreateCheckbox(column, scope.label or key, {
            storage = scopeStorage, key = key, default = value,
            onChange = function(checked)
                if type(options.onScopeChange) == "function" then options.onScopeChange(key, checked) end
            end,
        })
        checkbox:SetWidth(DEBUG_PAGE.scopeWidth)
        checkbox:SetPoint("TOPLEFT", column, "TOPLEFT", 0, y)

        local detail = column:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        ApplyDefaultFont(detail)
        detail:SetPoint("TOPLEFT", checkbox, "BOTTOMLEFT", DEBUG_PAGE.detailGap, -1)
        detail:SetWidth(DEBUG_PAGE.detailWidth)
        detail:SetJustifyH("LEFT")
        detail:SetTextColor(sr, sg, sb)
        detail:SetText(scope.description or "")

        scopeRows[#scopeRows + 1] = { key = key, checkbox = checkbox, detail = detail, scope = scope }
    end

    content.header = band
    content.title = title
    content.description = hint
    content.status = status
    content.masterSwitch = switch
    content.scopes = card
    content.scopeRows = scopeRows
    content.Refresh = PaintMaster
    content.SetMaster = function(on)
        state[masterKey] = on and true or false
        PaintMaster()
    end
    return content
end

--[[============================================================================
    COLUMNS — centered multi-column page layout

    UI:CreateColumns(parent, count, options)
    options:
        colWidth  width per column (default: share the parent width evenly)
        gap       horizontal gap between columns (default 14)
        margin    extra inset from the parent edges when auto-sizing (default 0)

    Columns are centered as a block inside the parent, so two-column pages
    sit properly centered instead of hugging the edges.
    Returns one frame per column (unpack into locals).
============================================================================]]

function UI:CreateColumns(parent, count, options)
    options = options or {}
    count = count or 2
    local gap = options.gap or 14
    local margin = options.margin or 0
    local fixedWidth = options.colWidth

    local columns = {}
    for i = 1, count do
        columns[i] = CreateFrame("Frame", nil, parent)
    end

    -- Column width is derived from the parent, which may be anchor-sized and
    -- therefore report 0 until layout resolves. Recompute on size changes so
    -- the page settles at the right width instead of staying collapsed.
    local function layout()
        local colWidth = fixedWidth
        if not colWidth then
            local w = (parent.GetWidth and parent:GetWidth()) or 0
            if w <= 0 then
                colWidth = 360
            else
                colWidth = math.floor((w - (count - 1) * gap - margin * 2) / count)
                if colWidth < 0 then colWidth = 0 end
            end
        end
        for i = 1, count do
            local col = columns[i]
            col:SetWidth(colWidth)
            local xCenter = (i - 0.5 - count / 2) * (colWidth + gap)
            col:ClearAllPoints()
            col:SetPoint("TOP", parent, "TOP", xCenter, 0)
            col:SetPoint("BOTTOM", parent, "BOTTOM", xCenter, 0)
        end
    end
    layout()

    if parent.HookScript then
        parent:HookScript("OnSizeChanged", layout)
    end

    return unpack(columns)
end

-- Versioned label definitions: data-only editor/import surface. Keep this
-- validator congruent with contract/schemas/rgx-definition.schema.json and JS fixtures.
local definitionKeys = { version = true, kind = true, id = true, text = true,
    enabled = true, x = true, y = true, scale = true }
local function DefinitionValueAccessible(value)
    return RGX.API and type(RGX.API.CanAccessValue) == "function"
        and RGX.API.CanAccessValue(value) == true
end
local function DefinitionTableAccessible(value)
    return RGX.API and type(RGX.API.CanAccessTable) == "function"
        and RGX.API.CanAccessTable(value) == true
end
local function ValidDefinitionText(text)
    if #text > 256 then return false end
    local i = 1
    while i <= #text do
        local first = text:byte(i)
        local count, low, high = 0, 128, 191
        if first < 128 then
            if first < 32 or first == 127 then return false end
        elseif first >= 194 and first <= 223 then count = 1
        elseif first == 224 then count, low = 2, 160
        elseif first >= 225 and first <= 236 then count = 2
        elseif first == 237 then count, high = 2, 159
        elseif first >= 238 and first <= 239 then count = 2
        elseif first == 240 then count, low = 3, 144
        elseif first >= 241 and first <= 243 then count = 3
        elseif first == 244 then count, high = 3, 143
        else return false end
        for offset = 1, count do
            local byte = text:byte(i + offset)
            if not byte or byte < (offset == 1 and low or 128)
                or byte > (offset == 1 and high or 191) then return false end
        end
        i = i + count + 1
    end
    return true
end

function UI:NormalizeDefinition(value)
    if not DefinitionTableAccessible(value) or getmetatable(value) ~= nil then
        return nil, "definition must be an accessible plain table"
    end
    for key in pairs(value) do
        if not DefinitionValueAccessible(key) or not definitionKeys[key] then
            return nil, "unknown definition field"
        end
    end
    for key in pairs(definitionKeys) do
        if not DefinitionValueAccessible(value[key]) then return nil, "missing/inaccessible definition field" end
    end
    if value.version ~= 1 or value.kind ~= "label" then return nil, "unsupported definition version/kind" end
    if type(value.id) ~= "string" or #value.id > 48
        or not value.id:match("^[A-Za-z][A-Za-z0-9_-]*$") then return nil, "invalid definition id" end
    if type(value.text) ~= "string" or not ValidDefinitionText(value.text) then return nil, "invalid definition text" end
    if type(value.enabled) ~= "boolean" then return nil, "invalid definition enabled state" end
    for _, key in ipairs({ "x", "y", "scale" }) do
        local number = value[key]
        local min, max = -500, 500
        if key == "scale" then min, max = 25, 300 end
        if type(number) ~= "number" or number ~= number or number < min or number > max
            or number % 1 ~= 0 then return nil, "invalid definition number" end
    end
    return { version = 1, kind = "label", id = value.id, text = value.text,
        enabled = value.enabled, x = value.x == 0 and 0 or value.x,
        y = value.y == 0 and 0 or value.y, scale = value.scale }
end

function UI:ExportDefinition(value)
    local d, err = self:NormalizeDefinition(value)
    if not d then return nil, err end
    local text = d.text:gsub(".", function(char) return string.format("%%%02X", char:byte()) end)
    return table.concat({ "RGXD1", d.kind, d.id, d.enabled and "1" or "0",
        tostring(d.scale), tostring(d.x), tostring(d.y), text }, "|")
end

function UI:ImportDefinition(wire)
    if not DefinitionValueAccessible(wire) or type(wire) ~= "string" or #wire > 1024 then
        return nil, "invalid definition transfer"
    end
    local p = {}
    for part in (wire .. "|"):gmatch("(.-)|") do p[#p + 1] = part end
    if #p ~= 8 or p[1] ~= "RGXD1" or (p[4] ~= "0" and p[4] ~= "1")
        or p[8]:gsub("%%[%x][%x]", "") ~= "" then return nil, "invalid definition transfer" end
    for index = 5, 7 do
        if not p[index]:match("^-?%d+$") or p[index]:match("^-?0%d") then
            return nil, "invalid definition number"
        end
    end
    local text = p[8]:gsub("%%([%x][%x])", function(hex) return string.char(tonumber(hex, 16)) end)
    return self:NormalizeDefinition({ version = 1, kind = p[2], id = p[3], text = text,
        enabled = p[4] == "1", scale = tonumber(p[5]), x = tonumber(p[6]), y = tonumber(p[7]) })
end

function UI:CreateDefinitionSession(value, onSave)
    local owner = self
    local saved, err = owner:NormalizeDefinition(value)
    if not saved then return nil, err end
    local draft = owner:NormalizeDefinition(saved)
    local session = {}
    function session:GetDefinition() return owner:NormalizeDefinition(saved) end
    function session:GetDraft() return owner:NormalizeDefinition(draft) end
    function session:Patch(changes)
        if not DefinitionTableAccessible(changes) or getmetatable(changes) ~= nil then
            return nil, "changes must be an accessible plain table"
        end
        local nextDraft = owner:NormalizeDefinition(draft)
        if not nextDraft then return nil, "inaccessible draft" end
        for key, value in pairs(changes) do
            if not DefinitionValueAccessible(key) or not DefinitionValueAccessible(value)
                or not definitionKeys[key] then return nil, "invalid definition change" end
            nextDraft[key] = value
        end
        local normalized, errorText = owner:NormalizeDefinition(nextDraft)
        if not normalized then return nil, errorText end
        draft = normalized
        return self:GetDraft()
    end
    function session:Import(wire)
        local nextDraft, errorText = owner:ImportDefinition(wire)
        if not nextDraft then return nil, errorText end
        draft = nextDraft
        return self:GetDraft()
    end
    function session:Export() return owner:ExportDefinition(draft) end
    function session:Cancel()
        local nextDraft, errorText = owner:NormalizeDefinition(saved)
        if not nextDraft then return nil, errorText end
        draft = nextDraft
        return self:GetDraft()
    end
    function session:Save()
        local nextSaved, errorText = owner:NormalizeDefinition(draft)
        if not nextSaved then return nil, errorText end
        if type(onSave) == "function" then
            local ok, accepted = pcall(onSave, owner:NormalizeDefinition(nextSaved))
            if not ok or (type(accepted) ~= "nil" and
                (not DefinitionValueAccessible(accepted) or accepted ~= true)) then
                return nil, "definition save rejected"
            end
        end
        saved = nextSaved
        return self:GetDefinition()
    end
    return session
end

function UI:CreateDefinitionEditor(parent, options)
    options = options or {}
    local session, err = self:CreateDefinitionSession(options.definition, options.onSave)
    if not session then return nil, err end
    local frame = CreateFrame("Frame", nil, parent)
    frame:SetSize(480, 390)
    frame.session = session
    local scene = self:CreateSection(frame, { title = "Label preview", width = 460, height = 100 })
    scene:SetPoint("TOPLEFT", 10, 0)
    local previewCanvas = self:CreateScrollPage(scene.content, 48)
    local preview = CreateFrame("Frame", nil, previewCanvas)
    preview:SetSize(1, 1)
    local label = self:CreateLabel(preview, { text = "" })
    label:SetPoint("CENTER")
    local status = self:CreateLabel(frame, { text = "", width = 460, color = "muted" })
    status:SetPoint("TOPLEFT", 10, -350)
    local fields, syncing, invalidFields = {}, false, {}
    local function updatePreview()
        local d = session:GetDraft()
        if not d then return end
        label:SetText(d.text:gsub("|", "||")) -- plain text, matching browser textContent
        preview:ClearAllPoints()
        preview:SetPoint("CENTER", previewCanvas, "CENTER", d.x, d.y)
        preview:SetScale(d.scale / 100)
        if d.enabled then preview:Show() else preview:Hide() end
    end
    local function input(title, y, onChange)
        local caption = self:CreateLabel(frame, { text = title })
        caption:SetPoint("TOPLEFT", 10, y)
        local box = CreateFrame("EditBox", nil, frame, "InputBoxTemplate")
        box:SetSize(320, 24)
        box:SetPoint("TOPLEFT", 140, y + 4)
        if type(box.SetAutoFocus) == "function" then box:SetAutoFocus(false) end
        ApplyDefaultFont(box)
        box:SetScript("OnEscapePressed", function(widget) widget:ClearFocus() end)
        box:SetScript("OnEnterPressed", function(widget) widget:ClearFocus() end)
        box:SetScript("OnTextChanged", function(widget, userInput)
            if syncing or not userInput or not onChange then return end
            local ok, errorText = onChange(widget:GetText())
            invalidFields[title] = not ok or nil
            status:SetText(ok and "Draft changed; Save to persist." or (errorText or "Invalid value"))
            updatePreview()
        end)
        return box
    end
    fields.text = input("Text", -120, function(text) return session:Patch({ text = text }) end)
    for index, key in ipairs({ "x", "y", "scale" }) do
        local fieldKey = key
        fields[key] = input(key == "scale" and "Scale (%)" or key:upper(), -120 - index * 30,
            function(text)
                local number = tonumber(text)
                if not number then return nil, "Enter an integer" end
                return session:Patch({ [fieldKey] = number })
            end)
    end
    local toggle = self:CreateToggle(frame, { label = "Enabled", storage = { enabled = session:GetDraft().enabled },
        default = true, onChange = function(value) session:Patch({ enabled = value }); updatePreview() end })
    toggle:SetPoint("TOPLEFT", 10, -242)
    fields.transfer = input("Import / export", -274)
    local function refresh(message)
        syncing = true
        invalidFields = {}
        local d = session:GetDraft()
        if d then
            fields.text:SetText(d.text)
            for _, key in ipairs({ "x", "y", "scale" }) do fields[key]:SetText(tostring(d[key])) end
            toggle.check:SetChecked(d.enabled)
            fields.transfer:SetText(session:Export() or "")
        end
        syncing = false
        status:SetText(message or "Draft ready; changes are saved only on Save.")
        updatePreview()
    end
    for index, action in ipairs({ "Import", "Export", "Save", "Cancel" }) do
        local name = action
        local button = self:CreateButton(frame, { text = name, width = 100, onClick = function()
            if name == "Export" then fields.transfer:SetText(session:Export() or ""); return end
            local result, errorText
            if name == "Import" then result, errorText = session:Import(fields.transfer:GetText())
            elseif name == "Save" then
                if next(invalidFields) then status:SetText("Fix invalid fields before saving."); return end
                result, errorText = session:Save()
            else result, errorText = session:Cancel() end
            if result then refresh(name .. " complete") else status:SetText(errorText or "Operation failed") end
        end })
        button:SetPoint("TOPLEFT", 10 + (index - 1) * 115, -312)
    end
    function frame:Refresh() refresh() end
    frame:SetScript("OnHide", function() session:Cancel(); refresh() end)
    refresh()
    return frame
end

--[[============================================================================
    INITIALIZATION
============================================================================]]

function UI:Init()
    RGX:RegisterModule("ui", self, { category = "library", depends = { "fonts", "colors", "textures", "dropdowns" } })
    _G.RGXUI = self
end

UI:Init()
