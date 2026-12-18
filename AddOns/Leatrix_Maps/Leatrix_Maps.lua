
	----------------------------------------------------------------------
	-- 	Leatrix Maps 12.1.26 (17th December 2026)
	----------------------------------------------------------------------

	-- 10:Func, 20:Comm, 30:Evnt, 40:Panl

	-- Leatrix_Maps.blp (256x128) texture coordinates (left, right, top, bottom):
	-- Button: 0.5, 1, 0, 0.25 | Button highlight: 0, 0.5, 0, 0.25 | White close cross: 0, 0.125, 0.25, 0.5 | Red close cross: 0, 0.25, 0.5, 1
	-- Maximise: 0.25, 0.5, 0.5, 1 | Restore: 0.5, 0.75, 0.5, 1 | Mountains (discovery button): 0.75, 1, 0.5, 1

	-- Create global table
	_G.LeaMapsDB = _G.LeaMapsDB or {}

	-- Create local tables
	local LeaMapsLC, LeaMapsCB, LeaConfigList, LeaLockList = {}, {}, {}, {}

	-- Version
	LeaMapsLC["AddonVer"] = "12.1.26"

	-- Get locale table
	local void, Leatrix_Maps = ...
	local L = Leatrix_Maps.L

	-- Check Wow version is valid
	do
		local gameversion, gamebuild, gamedate, gametocversion = GetBuildInfo()
		if gametocversion and gametocversion < 120000 then
			-- Game client is not Midnight
			C_Timer.After(2, function()
				print(L["LEATRIX MAPS: WRONG VERSION INSTALLED!"])
			end)
			return
		end
		if gametocversion and gametocversion >= 120200 then -- 12.2.0
			LeaMapsLC.NewPatch = true
		end
	end

	-- Check for addons
	if C_AddOns.IsAddOnLoaded("ElvUI") then LeaMapsLC.ElvUI = unpack(ElvUI) end

	-- Compatibility
	do
		local n=strlower((...))
		local f=CreateFrame("FRAME")f:RegisterEvent("ADDON_LOADED")f:RegisterEvent("PLAYER_LOGIN")f:SetScript("OnEvent",function(f,e,a)
			if e=="PLAYER_LOGIN"then f:UnregisterAllEvents()return end
			local d,o=C_AddOns.GetAddOnOptionalDependencies(a)if o or not d or strlower(d)~=n or C_AddOns.GetAddOnDependencies(a)then return end local x,g=EnumerateFrames(f)
			while x do
				if not x:GetName()and not x:GetParent()and x:IsEventRegistered("PLAYER_LOGIN")and x:IsEventRegistered("PLAYER_ENTERING_WORLD")and not x:IsEventRegistered("ADDON_LOADED")and x:GetScript("OnEvent")and not x:GetScript("OnUpdate")then g=x end x=EnumerateFrames(x)
			end
			if g then g:UnregisterAllEvents()g:SetScript("OnEvent",nil)f:UnregisterAllEvents()end
		end)
	end

	-- Function to check if the pointer is over the world map itself (IsMouseOver alone is true even when a panel or
	-- another frame is on top of the map, so the frame the pointer is actually over must be the map or something on it)
	function LeaMapsLC:IsPointerOnMap()
		local container = WorldMapFrame.ScrollContainer
		if not container:IsMouseOver() then return false end
		local foci = GetMouseFoci()
		local focus = foci and foci[1]
		while focus do
			if focus == container then return true end
			focus = focus:GetParent()
		end
		return false
	end

	-- Create a random global name that changes every time the addon loads
	function LeaMapsLC:CreateRandomName()
		local chars = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
		local name
		repeat
			local parts = {"F"} -- Start with a letter
			for i = 1, 16 do
				local n = math.random(#chars)
				parts[#parts + 1] = chars:sub(n, n)
			end
			name = table.concat(parts)
		until not _G[name] -- Make sure the name is not already in use
		return name
	end

	-- Create a dropdown menu (the standard dropdown button but it opens a pop-up list instead of the game's menu, see
	-- LeaMapsLC:CreatePopupList for why)
	function LeaMapsLC:CreateDropdown(frame, label, width, anchor, parent, relative, x, y, reload, items, tip)

		local dropdown = CreateFrame("DropdownButton", nil, parent, "WowStyle1DropdownTemplate")
		LeaMapsCB[frame] = dropdown
		dropdown:SetPoint(anchor, parent, relative, x, y)
		dropdown:SetWidth(width)

		local lf = dropdown:CreateFontString(nil, "OVERLAY", "GameFontNormal"); lf:SetPoint("TOPLEFT", dropdown, 0, 20); lf:SetPoint("TOPRIGHT", dropdown, -5, 20); lf:SetJustifyH("LEFT"); lf:SetText(L[label])

		-- Tooltip (if one is given; it stays while the pointer is over the button)
		if tip then
			dropdown.tiptitle = L[label]
			dropdown.tiptext = L[tip]
			if reload then dropdown.tipnotes = {L["Requires UI reload."]} end
			dropdown:HookScript("OnEnter", LeaMapsLC.TipSee)
			dropdown:HookScript("OnLeave", LeaMapsLC.HideTip)
		end

		-- List entries
		local entries = {}
		for i = 1, #items do
			entries[i] = {name = items[i][1], value = items[i][2]}
		end

		-- Function to show the current option on the button
		local function UpdateText()
			for i = 1, #entries do
				if entries[i].value == LeaMapsLC[frame] then
					dropdown:OverrideText(entries[i].name)
					return
				end
			end
			dropdown:OverrideText("")
		end

		-- Function to apply an option (runs dropdown.onChange if it's set)
		local function SetValue(value)
			LeaMapsLC[frame] = value
			UpdateText()
			if dropdown.onChange then dropdown.onChange(value) end
			if reload then
				LeaMapsLC:ReloadCheck()
			end
		end

		local popup = LeaMapsLC:CreatePopupList(parent)

		local function IsCurrent(entry)
			return entry.value == LeaMapsLC[frame]
		end

		local function Choose(entry)
			SetValue(entry.value)
		end

		-- Function to step to the next or previous option (scroll down for the next option, up for the previous one, stops at either end)
		local function Step(delta)
			local index = 1
			for i = 1, #entries do
				if entries[i].value == LeaMapsLC[frame] then index = i; break end
			end
			index = index + (delta < 0 and 1 or -1)
			if index < 1 or index > #entries then return end
			SetValue(entries[index].value)
			popup:Refresh()
		end

		-- Open or close the list when the button is clicked
		dropdown:HookScript("OnMouseDown", function(self, button)
			if button ~= "LeftButton" or not self:IsEnabled() then return end
			popup:Toggle(self, entries, IsCurrent, Choose, "TOPLEFT", "BOTTOMLEFT", 0, -2, Step)
		end)

		-- Scrolling over the closed button does nothing (the mousewheel only steps through the options over the open list)

		-- Show the current option when the button is shown
		dropdown:HookScript("OnShow", UpdateText)
		UpdateText()

	end

	----------------------------------------------------------------------
	-- Pop-up lists
	----------------------------------------------------------------------

	-- The game's menus keep their state on the menu frame and the world map reads the frame under the pointer every
	-- frame, so menu entries made by an addon spread taint into the map's own code. Lists shown over the map use these
	-- pop-up lists instead. They are frames of our own, so the map never reads anything the addon wrote.

	function LeaMapsLC:CreatePopupList(parent)

		local rowHeight, rowsPerColumn, columnWidth = 20, 25, 180
		local rows = {}
		local owner, entries, isChecked, onClick, onWheel
		local highlightColor -- Row highlight color (set with popup:SetColors)
		local rowColorFunc -- Optional function giving each row its own highlight color (set with popup:SetColors)

		local list = CreateFrame("Frame", nil, parent, "BackdropTemplate")
		list:SetFrameStrata("FULLSCREEN_DIALOG")
		list:SetClampedToScreen(true)
		list:EnableMouse(true)
		list:EnableMouseWheel(true)
		-- Mousewheel runs the wheel function if there is one (and stops the map zooming under the list)
		list:SetScript("OnMouseWheel", function(self, delta)
			if onWheel then onWheel(delta) end
		end)
		list:SetBackdrop({bgFile = "Interface\\Buttons\\WHITE8X8"})
		list:SetBackdropColor(0.05, 0.05, 0.05, 0.95)

		-- Border (four lines sized in whole screen pixels when the list opens, so it's the same width all the way round)
		local borderLines = {}
		for i = 1, 4 do
			borderLines[i] = list:CreateTexture(nil, "BORDER")
			borderLines[i]:SetTexture("Interface\\Buttons\\WHITE8X8")
			borderLines[i]:SetVertexColor(0.3, 0.3, 0.3, 1)
		end
		local lineColor = {0.3, 0.3, 0.3} -- (line entries use the border color)

		-- Function to set the border lines to 1 screen pixel
		local function SetBorderPixels()
			local scale = list:GetEffectiveScale()
			if issecretvalue and issecretvalue(scale) then return end -- Frame scales can be secret in combat
			local px = PixelUtil and PixelUtil.GetNearestPixelSize(1, scale, 1) or 1
			local top, bottom, left, right = borderLines[1], borderLines[2], borderLines[3], borderLines[4]
			top:ClearAllPoints(); top:SetPoint("TOPLEFT"); top:SetPoint("TOPRIGHT"); top:SetHeight(px)
			bottom:ClearAllPoints(); bottom:SetPoint("BOTTOMLEFT"); bottom:SetPoint("BOTTOMRIGHT"); bottom:SetHeight(px)
			left:ClearAllPoints(); left:SetPoint("TOPLEFT", 0, -px); left:SetPoint("BOTTOMLEFT", 0, px); left:SetWidth(px)
			right:ClearAllPoints(); right:SetPoint("TOPRIGHT", 0, -px); right:SetPoint("BOTTOMRIGHT", 0, px); right:SetWidth(px)
			for i = 1, #rows do rows[i].Line:SetHeight(px) end -- (line entries are 1 screen pixel too)
		end
		list:Hide()

		-- Animation (only for a list with popup.animate set, the animations are made the first time it opens): it fades in
		-- and slides down a little when it opens, and fades out quickly when it closes (animation groups, no OnUpdate).
		-- The slide starts with the list a little higher up and moves it down to where it goes, then it's anchored there.
		local animIn, animOut, finalPoint
		local function MakeAnimations()
			animIn = list:CreateAnimationGroup()
			local fadeIn = animIn:CreateAnimation("Alpha")
			fadeIn:SetFromAlpha(0)
			fadeIn:SetToAlpha(1)
			fadeIn:SetDuration(0.15)
			fadeIn:SetSmoothing("OUT")
			local slide = animIn:CreateAnimation("Translation")
			slide:SetOffset(0, -6)
			slide:SetDuration(0.15)
			slide:SetSmoothing("OUT")
			animIn:SetScript("OnFinished", function()
				list:ClearAllPoints()
				list:SetPoint(finalPoint[1], finalPoint[2], finalPoint[3], finalPoint[4], finalPoint[5])
			end)
			animOut = list:CreateAnimationGroup()
			animOut:SetToFinalAlpha(true)
			local fadeOut = animOut:CreateAnimation("Alpha")
			fadeOut:SetFromAlpha(1)
			fadeOut:SetToAlpha(0)
			fadeOut:SetDuration(0.1)
			fadeOut:SetSmoothing("IN")
			animOut:SetScript("OnFinished", function() list:Hide() end)
		end

		-- Function to close the list (fades out first if it's animated)
		local function HideList()
			if not list:IsShown() then return end
			if animOut then
				if animOut:IsPlaying() then return end
				if animIn:IsPlaying() then
					animIn:Stop()
					animIn:GetScript("OnFinished")() -- (anchored where it goes)
				end
				animOut:Play()
			else
				list:Hide()
			end
		end

		-- Close the list when clicking anywhere else (only watched while the list is showing)
		list:SetScript("OnShow", function(self) self:RegisterEvent("GLOBAL_MOUSE_DOWN") end)
		list:SetScript("OnHide", function(self)
			self:UnregisterEvent("GLOBAL_MOUSE_DOWN")
			if animIn then animIn:Stop(); animOut:Stop() end
			self:SetAlpha(1)
		end)
		list:SetScript("OnEvent", function(self)
			if not self:IsMouseOver() and not (owner and owner:IsMouseOver()) then
				HideList()
			end
		end)

		-- Function to show a row as checked or not (headings are in gold with no check, blank lines and lines have no text)
		local function SetRowCheck(row)
			if row.entry.isHeading or row.entry.isBlank or row.entry.isLine then
				row.Check:Hide()
				row.Text:SetTextColor(NORMAL_FONT_COLOR:GetRGB())
			elseif isChecked(row.entry) then
				row.Check:Show()
				row.Text:SetTextColor(NORMAL_FONT_COLOR:GetRGB())
			else
				row.Check:Hide()
				row.Text:SetTextColor(HIGHLIGHT_FONT_COLOR:GetRGB())
			end
		end

		-- Function to get a row (rows are created when first needed and reused)
		local function GetRow(index)
			local row = rows[index]
			if not row then
				row = CreateFrame("Button", nil, list)
				row:SetSize(columnWidth, rowHeight)
				row:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
				if highlightColor then row:GetHighlightTexture():SetVertexColor(highlightColor[1], highlightColor[2], highlightColor[3]) end
				row.Check = row:CreateTexture(nil, "ARTWORK")
				row.Check:SetTexture("Interface\\Buttons\\UI-CheckBox-Check")
				row.Check:SetSize(16, 16)
				row.Check:SetPoint("LEFT", 4, 0)
				row.Text = row:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
				row.Text:SetPoint("LEFT", 22, 0)
				row.Text:SetPoint("RIGHT", -4, 0)
				row.Text:SetJustifyH("LEFT")
				row.Text:SetWordWrap(false)
				row.Line = row:CreateTexture(nil, "ARTWORK") -- (shown for line entries, its height is set with the border, see SetBorderPixels)
				row.Line:SetTexture("Interface\\Buttons\\WHITE8X8")
				row.Line:SetVertexColor(lineColor[1], lineColor[2], lineColor[3], 1)
				row.Line:SetHeight(1)
				row.Line:SetPoint("LEFT", 4, 0)
				row.Line:SetPoint("RIGHT", -4, 0)
				row.Line:Hide()
				row:SetScript("OnClick", function(self)
					-- The click function returns true to keep the list open (such as for checkboxes)
					if onClick(self.entry) then
						for i = 1, #entries do SetRowCheck(rows[i]) end
					else
						HideList()
					end
				end)
				rows[index] = row
			end
			return row
		end

		local popup = {}

		-- Close the list
		function popup:Close()
			HideList()
		end

		-- Set the list colors (background, border and row highlight, used by the map theme)
		-- (rowFunc is optional, it is called with the row number and row count and returns a highlight color for that row)
		function popup:SetColors(bgR, bgG, bgB, borderR, borderG, borderB, hlR, hlG, hlB, rowFunc, bgA)
			self.colors = {bgR, bgG, bgB, borderR, borderG, borderB, bgA or 0.97} -- (the discovery button's tooltip uses them too)
			list:SetBackdropColor(bgR, bgG, bgB, bgA or 0.97)
			for i = 1, #borderLines do borderLines[i]:SetVertexColor(borderR, borderG, borderB, 1) end
			lineColor[1], lineColor[2], lineColor[3] = borderR, borderG, borderB
			for i = 1, #rows do rows[i].Line:SetVertexColor(borderR, borderG, borderB, 1) end
			highlightColor = {hlR, hlG, hlB}
			rowColorFunc = rowFunc
			for i = 1, #rows do
				rows[i]:GetHighlightTexture():SetVertexColor(hlR, hlG, hlB)
			end
		end

		-- The list frame (so the map theme can add textures to it)
		popup.frame = list

		-- Update the checks in the open list
		function popup:Refresh()
			if not list:IsShown() then return end
			for i = 1, #entries do SetRowCheck(rows[i]) end
		end

		-- Sections for lists with headings (the size of each section, and the column and first row each one goes in)
		local sectionSize, sectionColumn, sectionSlot = {}, {}, {}

		-- Function to place the sections of a list with headings in columns (a section is a heading and the entries under it,
		-- each section is kept together in one column with a gap between sections in the same column, in list order).  The
		-- column height that needs the fewest columns is used (the lowest if more than one does), from the tallest section up
		-- to a little more than the usual column height.  Returns the number of columns and the column height.
		local function PlaceSections(items, count)
			table.wipe(sectionSize)
			local tallest = 0
			for i = 1, count do
				local item = items[i]
				if item.isHeading then
					sectionSize[#sectionSize + 1] = 1
				elseif not item.isBlank and #sectionSize > 0 then
					sectionSize[#sectionSize] = sectionSize[#sectionSize] + 1
				end
			end
			for k = 1, #sectionSize do tallest = math.max(tallest, sectionSize[k]) end
			local bestColumns, bestHeight
			for height = tallest, math.max(tallest, math.ceil(rowsPerColumn * 1.2)) do
				local columns, used = 1, 0
				for k = 1, #sectionSize do
					local need = sectionSize[k] + (used > 0 and 1 or 0)
					if used + need > height then
						columns, used = columns + 1, sectionSize[k]
					else
						used = used + need
					end
				end
				if not bestColumns or columns < bestColumns then bestColumns, bestHeight = columns, height end
			end
			-- Place each section in the chosen columns
			local column, used = 0, 0
			for k = 1, #sectionSize do
				local gap = used > 0 and 1 or 0
				if used + gap + sectionSize[k] > bestHeight then
					column, used, gap = column + 1, 0, 0
				end
				sectionColumn[k], sectionSlot[k] = column, used + gap
				used = used + gap + sectionSize[k]
			end
			return bestColumns, bestHeight
		end

		-- Show the list next to a button (long lists are split into columns)
		-- Entries can be headings (isHeading), blank lines (isBlank) or lines (isLine), which can't be clicked.  In a list that starts with a
		-- heading, each heading and the entries under it are kept in one column (see PlaceSections) and blank lines are not
		-- shown (the gap between sections is made by the layout).
		function popup:Open(button, items, checkedFunc, clickFunc, point, relativePoint, x, y, wheelFunc)
			local count = #items
			if count == 0 then return end
			owner, entries, isChecked, onClick, onWheel = button, items, checkedFunc, clickFunc, wheelFunc
			local hasSections = items[1].isHeading
			local columns, perColumn
			if hasSections then
				columns, perColumn = PlaceSections(items, count)
			else
				columns = math.ceil(count / rowsPerColumn)
				perColumn = math.ceil(count / columns)
			end
			local section, column, slot = 0, 0, 0
			for i = 1, count do
				local row = GetRow(i)
				-- (a row keeps the highlight color it was given when it was made or the colors were last set, and only
				-- rows with colors of their own have it set each time)
				if rowColorFunc then
					row:GetHighlightTexture():SetVertexColor(rowColorFunc(i, count))
				end
				local item = items[i]
				local isLabel = item.isHeading or item.isBlank or item.isLine
				row.entry = item
				row.Text:SetText(item.name)
				row:SetEnabled(not isLabel)
				row.Line:SetShown(item.isLine == true)
				SetRowCheck(row)
				if hasSections then
					if item.isHeading then
						section = section + 1
						column, slot = sectionColumn[section], sectionSlot[section]
					end
				else
					column, slot = math.floor((i - 1) / perColumn), (i - 1) % perColumn
				end
				if hasSections and item.isBlank then
					row:Hide()
				else
					row:ClearAllPoints()
					row:SetPoint("TOPLEFT", list, "TOPLEFT", 8 + column * columnWidth, -8 - slot * rowHeight)
					row:Show()
					slot = slot + 1
				end
			end
			for i = count + 1, #rows do
				rows[i]:Hide()
				rows[i].entry = nil
			end
			list:SetSize(columns * columnWidth + 16, perColumn * rowHeight + 16)
			list:ClearAllPoints()
			list:SetFrameLevel(button:GetFrameLevel() + 20)
			if self.animate then
				if not animIn then MakeAnimations() end
				animOut:Stop()
				list:SetAlpha(1)
				finalPoint = finalPoint or {} -- (the table is reused each time the list opens)
				finalPoint[1], finalPoint[2], finalPoint[3], finalPoint[4], finalPoint[5] = point, button, relativePoint, x, y
				list:SetPoint(point, button, relativePoint, x, y + 6) -- (it slides down 6 to here, see MakeAnimations)
			else
				list:SetPoint(point, button, relativePoint, x, y)
			end
			SetBorderPixels()
			list:Show()
			if self.animate then
				animIn:Stop()
				animIn:Play()
			end
		end

		-- Open the list for a button or close it if it's already open for that button
		function popup:Toggle(button, ...)
			if list:IsShown() and owner == button and not (animOut and animOut:IsPlaying()) then
				HideList()
			else
				self:Open(button, ...)
			end
		end

		return popup

	end

	----------------------------------------------------------------------
	-- L00: Leatrix Maps
	----------------------------------------------------------------------

	-- Main function
	function LeaMapsLC:MainFunc()

		-- Get player faction
		local playerFaction = UnitFactionGroup("player")

		-- Remove blackout frame (the option doesn't need a reload). Turning it off puts back the blackout frame's alpha and
		-- mouse setting from before the option first changed them.
		-- Keep it this way when changing this code: if the option is unchecked at login, nothing here may run at login
		-- (the blackout frame must not be touched), apart from the checkbox click hook. Anything new goes in
		-- SetBlackoutFrame, which only runs when the option is on or has been on.
		do
			local blackoutAlpha, blackoutMouse -- Blackout frame settings from before the option first changed them
			local blackoutPending, blackoutWaiting

			-- Function to set the blackout frame (if the map frame can't be changed now, it's done when it can be)
			local function SetBlackoutFrame()
				local blackout = WorldMapFrame.BlackoutFrame
				if not blackout then return end
				if not LeaMapsLC:CanChangeMap() then
					blackoutPending = true
					if not blackoutWaiting then
						blackoutWaiting = true
						LeaMapsLC:AddMapLock(function(lock)
							if not lock and blackoutPending then SetBlackoutFrame() end
						end)
					end
					return
				end
				blackoutPending = nil
				if LeaMapsLC["HideBlackoutFrame"] == "On" then
					if blackoutAlpha == nil then blackoutAlpha, blackoutMouse = blackout:GetAlpha(), blackout:IsMouseEnabled() end
					blackout:SetAlpha(0)
					blackout:EnableMouse(false)
				elseif blackoutAlpha ~= nil then
					blackout:SetAlpha(blackoutAlpha)
					blackout:EnableMouse(blackoutMouse)
				end
			end

			-- Set the blackout frame at login if the option is on and when the option is clicked
			if LeaMapsLC["HideBlackoutFrame"] == "On" then SetBlackoutFrame() end
			LeaMapsCB["HideBlackoutFrame"]:HookScript("OnClick", LeaMapsLC:OutOfCombat(SetBlackoutFrame, "HideBlackoutFrame"))
		end

		-- Hide the world map tutorial button
		WorldMapFrame.BorderFrame.Tutorial:HookScript("OnShow", WorldMapFrame.BorderFrame.Tutorial.Hide)
		SetCVarBitfield("closedInfoFrames", LE_FRAME_TUTORIAL_WORLD_MAP_FRAME, true)

		----------------------------------------------------------------------
		-- Gemfall
		----------------------------------------------------------------------

		-- The gem game.  It's played on the Gamer map theme's console (simple map frame only) and from the Gemfall map button
		-- (Show Gemfall button) with any map frame, so it's here rather than in the simple map frame code.  Only functions
		-- and tables are made at login: the board is made the first time the game is shown.  gemApi is how the console
		-- works the game: the console keeps the power state in it (powerOn, powerAnim), gives it the power screen (screen)
		-- and its hint label (hintLabel), and calls the game's functions in it.
		local gemApi = {powerOn = true}
		do

			local hhWhite = "Interface\\Buttons\\WHITE8X8"
			local frameLevel = WorldMapFrame:GetFrameLevel() -- (the map's frame level can be secret in the new patch)
			if issecretvalue and issecretvalue(frameLevel) then frameLevel = 1 end
			frameLevel = math.min(frameLevel + 2000, 9000) -- (the same as the simple map frame's)
			local GemMusic -- Defined below (the console's power switch turns it off and on, through gemApi.Music)

			-- Function to play a sound (fades it out after stopAfter seconds if it's a long one, the console uses it too)
			local function PlayPowerSound(fileID, stopAfter)
				local willPlay, handle = PlaySoundFile(fileID, "Master")
				if willPlay and handle and stopAfter then
					C_Timer.After(stopAfter, function() StopSound(handle, 250) end)
				end
			end
			gemApi.PlaySound = PlayPowerSound

			-- The game's own sounds are muted with the mute button (a third round button by the full screen and menu
			-- buttons, it's saved with the addon settings), so from here on the game's sounds don't play while it's on.
			-- The console's game controls are muted with it too (the gemfall and reset buttons play their sounds here, the
			-- D-pad and hint button through gemApi.GameSound), the rest of the console (its power switch, and the Retro TV
			-- theme's knob) keeps its sounds through gemApi.PlaySound above.
			local ConsoleSound = PlayPowerSound
			PlayPowerSound = function(fileID, stopAfter)
				if LeaMapsLC["GemMute"] == "On" then return end
				ConsoleSound(fileID, stopAfter)
			end
			gemApi.GameSound = PlayPowerSound

			-- Gem match (a match 3 game over the map: gemfall deals a new board, swap two gems next to each other to make a
			-- line of 3 or more of the same gem, matched gems clear, the gems above fall down, new gems drop in from the top
			-- and chain reactions score more). Drag a gem towards a gem next to it, or click a gem and then a gem next to
			-- it, to swap them, or move the highlight with the D-pad, press A to pick up a gem and press a direction to swap
			-- it that way (A again puts it down). A swap that makes no line swaps back. If no swap can make a line, the gems
			-- are shuffled (the game never ends, New game starts again). Gemfall hides the game and shows it again where it
			-- was left (closing the map hides it too), reset starts a new game, and the best score is saved with the addon
			-- settings. The game can also be played with any other map theme from the Gemfall map button on the map (Show
			-- Gemfall button): it's the same game, with the same progress and best score. Three round buttons in the top right
			-- corner of the map mute the game, show the game full screen and open the game menu (hint, how to play, new game
			-- and close game), so it can be played without the console. The gems are the game's gem icons on colored tiles. The board
			-- is a frame of our own over the map which takes the mouse while it's showing, so the map underneath isn't
			-- clicked by mistake. The animations run in an OnUpdate that is only set while gems are moving.
			local gems -- Board frame

			-- Function to check if the map is covered by the gem board or the handheld's power screen (the points of
			-- interest use it so their tooltips and clicks don't come through the board)
			LeaMapsLC.IsMapCovered = function()
				return (gems and gems:IsVisible()) or (gemApi.screen and gemApi.screen:IsVisible()) or false
			end
			local gemSize = 8 -- Squares across and down
			local gemIcons = { -- Icon and tile color of each kind of gem
				{"Interface\\Icons\\INV_Misc_Gem_Ruby_02", 0.85, 0.15, 0.18},
				{"Interface\\Icons\\INV_Misc_Gem_Sapphire_02", 0.15, 0.35, 0.90},
				{"Interface\\Icons\\INV_Misc_Gem_Emerald_02", 0.15, 0.70, 0.25},
				{"Interface\\Icons\\INV_Misc_Gem_Topaz_02", 0.95, 0.65, 0.10},
				{"Interface\\Icons\\INV_Misc_Gem_Amethyst_02", 0.60, 0.25, 0.85},
				{"Interface\\Icons\\INV_Misc_Gem_Diamond_02", 0.85, 0.88, 0.95},
			}
			-- Match sound: every match shatters like crystal (fx_uni_crystal_shatter_01, it fades out after 0.35 seconds so it
			-- doesn't go on too long). Chains and lines of 4 or more also get a word with its own bigger sound (see gemWords).
			local gemShatter = 568269
			local gemBoard, gemTiles = {}, {} -- Kind of gem on each square, tile for each square ([column][row], row 1 at the top)
			local gemCell = 40 -- Size of a square
			local gemState -- nil (no game), "play" (waiting for a move) or "busy" (gems are moving)
			local gemScore, gemCombo = 0, 0
			local gemBestAtStart, gemNewBest, gemRecordDone = 0, false, false -- Best score when the game started, new best to celebrate, new best celebrated
			local gemCursorC, gemCursorR, gemPickC, gemPickR = 1, 1, nil, nil -- D-pad highlight, gem picked up
			local gemAnim, gemAnimTime, gemAnimLength, gemAnimDone -- Animation playing ("move" or "clear"), time, length, function to run after it
			local gemMatched = {} -- Squares in matched lines (column * 100 + row)
			-- Special gems ([column][row]: "flame", "star" or "cube", a hypercube's kind on the board is 0 so it never makes a
			-- line) and special gem state (runs: the lines found, swapA and swapB: the two squares of the move, forced: a
			-- hypercube set the squares to clear, preBlasts: its effect, newBoard: a fresh board after the chain ends, snapshot:
			-- the game as it was before the move being played, saved instead while gems are moving)
			local gemSpecial, gemX = {}, {runs = {}}
			local gemDirs = {U = {0, -1}, D = {0, 1}, L = {-1, 0}, R = {1, 0}}
			local gemNext = {{1, 0}, {0, 1}} -- The squares to the right and below (each pair of neighbours is checked once)
			local GemResolve -- Defined below

			-- Function to check if the gem on a square is in a line of 3 or more
			local function GemLineAt(c, r)
				local k = gemBoard[c][r]
				if k == 0 then return false end -- A hypercube never makes a line
				local n, i = 1, c - 1
				while i >= 1 and gemBoard[i][r] == k do n = n + 1; i = i - 1 end
				i = c + 1
				while i <= gemSize and gemBoard[i][r] == k do n = n + 1; i = i + 1 end
				if n >= 3 then return true end
				n, i = 1, r - 1
				while i >= 1 and gemBoard[c][i] == k do n = n + 1; i = i - 1 end
				i = r + 1
				while i <= gemSize and gemBoard[c][i] == k do n = n + 1; i = i + 1 end
				return n >= 3
			end

			-- Function to swap two gems on the board (data only)
			local function GemSwapData(c1, r1, c2, r2)
				gemBoard[c1][r1], gemBoard[c2][r2] = gemBoard[c2][r2], gemBoard[c1][r1]
			end

			-- Function to check if any swap can make a line
			local function GemHasMove()
				-- A hypercube can always be swapped
				for c = 1, gemSize do
					for r = 1, gemSize do
						if gemSpecial[c] and gemSpecial[c][r] == "cube" then return true end
					end
				end
				for c = 1, gemSize do
					for r = 1, gemSize do
						for void, d in ipairs(gemNext) do
							local c2, r2 = c + d[1], r + d[2]
							if c2 <= gemSize and r2 <= gemSize then
								GemSwapData(c, r, c2, r2)
								local found = GemLineAt(c, r) or GemLineAt(c2, r2)
								GemSwapData(c, r, c2, r2)
								if found then return true end
							end
						end
					end
				end
				return false
			end

			-- Function to find every square in a line of 3 or more (returns how many)
			local function GemFindMatches()
				table.wipe(gemMatched)
				table.wipe(gemX.runs)
				local count = 0
				for pass = 1, 2 do -- Rows, then columns
					for a = 1, gemSize do
						local b = 1
						while b <= gemSize do
							local c, r = pass == 1 and b or a, pass == 1 and a or b
							local k, e = gemBoard[c][r], b
							while e + 1 <= gemSize and gemBoard[pass == 1 and e + 1 or a][pass == 1 and a or e + 1] == k do e = e + 1 end
							if e - b + 1 >= 3 and k ~= 0 then
								-- Each line is kept (its squares and whether it's a row) to make special gems from
								local run = {horiz = pass == 1}
								gemX.runs[#gemX.runs + 1] = run
								for s = b, e do run[#run + 1] = pass == 1 and s * 100 + a or a * 100 + s end
								for s = b, e do
									local key = pass == 1 and s * 100 + a or a * 100 + s
									if not gemMatched[key] then
										gemMatched[key] = true
										count = count + 1
									end
								end
							end
							b = e + 1
						end
					end
				end
				return count
			end

			-- Function to make special gems from the lines just found (5 in a line makes a hypercube, an L or T shape makes a
			-- star gem, 4 in a line makes a flame gem). The special gem goes on the square that was moved if it's in the
			-- line, otherwise in the middle of the line, and that square isn't cleared. Returns what was made.
			gemX.Make = function()
				local made, used, inRow, inCol = {}, {}, {}, {}
				local function Pick(run)
					for void, key in ipairs({gemX.swapA or 0, gemX.swapB or 0}) do
						for i = 1, #run do
							if run[i] == key and not gemSpecial[math.floor(key / 100)][key % 100] then return key end
						end
					end
					local mid = run[math.ceil(#run / 2)]
					for i = 0, #run - 1 do
						local key = run[(math.ceil(#run / 2) - 1 + i) % #run + 1]
						if not gemSpecial[math.floor(key / 100)][key % 100] then return key end
					end
					return mid
				end
				for void, run in ipairs(gemX.runs) do
					for i = 1, #run do
						if run.horiz then inRow[run[i]] = run else inCol[run[i]] = run end
					end
				end
				for void, run in ipairs(gemX.runs) do
					if #run >= 5 then made[#made + 1] = {Pick(run), "cube"}; used[run] = true end
				end
				for key, rowRun in pairs(inRow) do
					local colRun = inCol[key]
					if colRun and not used[rowRun] and not used[colRun] and not gemSpecial[math.floor(key / 100)][key % 100] then
						made[#made + 1] = {key, "star"}
						used[rowRun], used[colRun] = true, true
					end
				end
				for void, run in ipairs(gemX.runs) do
					if #run == 4 and not used[run] then made[#made + 1] = {Pick(run), "flame"}; used[run] = true end
				end
				for void, m in ipairs(made) do
					local c, r = math.floor(m[1] / 100), m[1] % 100
					gemMatched[m[1]] = nil
					gemSpecial[c][r] = m[2]
					if m[2] == "cube" then gemBoard[c][r] = 0 end
				end
				return made
			end

			-- Function to set off the special gems in the squares being cleared (a flame gem clears the 3 x 3 round it, a star
			-- gem clears its row and column, a hypercube caught in one clears every gem of a random kind). Special gems
			-- caught in a blast go off too. Returns the blasts (for the effects).
			gemX.Detonate = function()
				local blasts, queue, done = {}, {}, {}
				for key in pairs(gemMatched) do
					if gemSpecial[math.floor(key / 100)][key % 100] then queue[#queue + 1] = key end
				end
				local function Hit(c, r)
					if c < 1 or c > gemSize or r < 1 or r > gemSize then return end
					local key = c * 100 + r
					if not gemMatched[key] then
						gemMatched[key] = true
						if gemSpecial[c][r] then queue[#queue + 1] = key end
					end
				end
				local i = 1
				while i <= #queue do
					local key = queue[i]
					i = i + 1
					if not done[key] then
						done[key] = true
						local c, r = math.floor(key / 100), key % 100
						local kind = gemSpecial[c][r]
						local blast = {kind = kind, c = c, r = r}
						if kind == "flame" then
							for dc = -1, 1 do for dr = -1, 1 do Hit(c + dc, r + dr) end end
						elseif kind == "star" then
							for s = 1, gemSize do Hit(s, r); Hit(c, s) end
						elseif kind == "cube" then
							blast.color = math.random(#gemIcons)
							for cc = 1, gemSize do
								for rr = 1, gemSize do
									if gemBoard[cc][rr] == blast.color then Hit(cc, rr) end
								end
							end
						end
						blasts[#blasts + 1] = blast
					end
				end
				return blasts
			end

			-- Function to fill the board with no lines and at least one swap that makes a line
			local function GemFill()
				for c = 1, gemSize do gemSpecial[c] = {} end -- No special gems on a new board
				repeat
					for c = 1, gemSize do
						gemBoard[c] = gemBoard[c] or {}
						for r = 1, gemSize do
							local k
							repeat
								k = math.random(#gemIcons)
							until not ((c > 2 and gemBoard[c - 1][r] == k and gemBoard[c - 2][r] == k) or (r > 2 and gemBoard[c][r - 1] == k and gemBoard[c][r - 2] == k))
							gemBoard[c][r] = k
						end
					end
				until GemHasMove()
			end

			-- Function to shuffle the gems on the board (each gem keeps its special, they're put in a random order with no
			-- lines and at least one swap that makes a line, a new board is dealt if no order is found after 100 tries)
			local function GemShuffle()
				local pool = {}
				for c = 1, gemSize do
					for r = 1, gemSize do pool[#pool + 1] = {gemBoard[c][r], gemSpecial[c][r]} end
				end
				for try = 1, 100 do
					for i = #pool, 2, -1 do
						local j = math.random(i)
						pool[i], pool[j] = pool[j], pool[i]
					end
					local n = 0
					for c = 1, gemSize do
						for r = 1, gemSize do
							n = n + 1
							gemBoard[c][r], gemSpecial[c][r] = pool[n][1], pool[n][2]
						end
					end
					if GemFindMatches() == 0 and GemHasMove() then return end
				end
				GemFill()
			end

			-- Function to show how many hints are left on the hint button's label (just HINT when there's no game) (the game
			-- menu shows it too, worked out when the menu opens)
			LeaMapsLC.GemHintLabel = function()
				local left = gems and gemState and gems.hints
				if gemApi.hintLabel then
					gemApi.hintLabel:SetText(left and (L["HINT"] .. " " .. left) or L["HINT"])
				end
			end

			-- Function to show the score
			local function GemScoreText()
				local best = LeaMapsLC["GemBest"] or 0
				if gemScore > best then
					LeaMapsLC["GemBest"], best = gemScore, gemScore
					-- Beating a best score from before this game is celebrated once
					if gemBestAtStart > 0 and not gemRecordDone then gemRecordDone, gemNewBest = true, true end
				end
				gems.score:SetFormattedText("%s: %d     %s: %d", L["Score"], gemScore, L["Best"], best) -- The level is on the level bar
				-- Level bar (fills up with the gems cleared on this level, with the level and how far along it is on it)
				local need = 24 + 12 * (gems.level or 1)
				local have = math.min(need, gems.levelGems or 0)
				local fillWidth = math.max(1, (gemSize * gemCell - 2 * (gems.insetPx or 1)) * have / need)
				gems.bar.fill:SetWidth(fillWidth)
				-- The light sweeps the whole fill at the same speed whatever its width (restarted when the fill changes)
				if gems.bar.sweepWidth ~= math.floor(fillWidth) then
					gems.bar.sweepWidth = math.floor(fillWidth)
					gems.bar.sweep:Stop()
					if fillWidth > 20 then
						gems.bar.sweepMove:SetOffset(fillWidth + 70, 0)
						gems.bar.sweepMove:SetDuration(0.8 + (fillWidth + 70) / 220)
						gems.bar.sweep:Play()
					end
				end
				gems.bar.text:SetFormattedText("%s %d     %d / %d", L["Level"], gems.level or 1, have, need)
				LeaMapsLC.GemHintLabel()
			end

			-- Function to show a message in the middle of the board (nothing hides it)
			local function GemMessage(message, hint)
				gems.message:SetText(message or "")
				gems.hint:SetText(hint or "")
			end

			-- Function to place a tile's gem (it can be moved away from its square, made smaller and faded)
			local function GemPlaceArt(tile)
				tile.art:ClearAllPoints()
				tile.art:SetPoint("CENTER", tile, "CENTER", tile.ox, tile.oy)
				local s = math.max(1, (gemCell - 4) * tile.scale)
				tile.art:SetSize(s, s)
				tile.art:SetAlpha(tile.alpha)
			end

			-- Function to show the gem on a tile's square
			local function GemShow(tile)
				local kind = gemBoard[tile.c][tile.r]
				if kind == 0 then
					-- Hypercube (a brilliant shard on a white tile)
					tile.icon:SetTexture("Interface\\Icons\\INV_Enchant_ShardBrilliantLarge")
					tile.icon:SetDesaturated(false)
					tile.icon:SetVertexColor(1, 1, 1)
					tile.bg:SetColorTexture(0.90, 0.90, 1, 0.45)
				else
					-- (a flame gem is a fireball and a star gem a burst of holy light, both turned completely into the gem's
					-- color, so the shape shows what it is and the color shows what it matches)
					local g = gemIcons[kind]
					local special = gemSpecial[tile.c] and gemSpecial[tile.c][tile.r]
					if special == "flame" or special == "star" then
						tile.icon:SetTexture(special == "flame" and "Interface\\Icons\\Spell_Fire_Fireball02" or "Interface\\Icons\\Spell_Holy_HolyBolt")
						tile.icon:SetDesaturated(true)
						local boost = 1 / math.max(g[2], g[3], g[4], 0.01)
						tile.icon:SetVertexColor(math.min(1, g[2] * boost * 1.1), math.min(1, g[3] * boost * 1.1), math.min(1, g[4] * boost * 1.1))
						tile.bg:SetColorTexture(g[2], g[3], g[4], 0.55)
					else
						tile.icon:SetTexture(g[1])
						tile.icon:SetDesaturated(false)
						tile.icon:SetVertexColor(1, 1, 1)
						tile.bg:SetColorTexture(g[2], g[3], g[4], 0.40)
					end
				end
				if gems.SpecialLook then gems.SpecialLook(tile, gemSpecial[tile.c] and gemSpecial[tile.c][tile.r], kind) end
				tile.ox, tile.oy, tile.scale, tile.alpha = 0, 0, 1, 1
				GemPlaceArt(tile)
			end

			-- Function to show every gem
			local function GemShowAll()
				for c = 1, gemSize do
					for r = 1, gemSize do GemShow(gemTiles[c][r]) end
				end
			end

			-- Function to set the tile edges (gold for the gem picked up, white for the D-pad highlight)
			local function GemEdges()
				for c = 1, gemSize do
					for r = 1, gemSize do
						local edge = gemTiles[c][r].edge
						if gemPickC == c and gemPickR == r then
							edge:SetColorTexture(1, 0.82, 0, 1)
						elseif gemState == "play" and gems.dpadActive and gemCursorC == c and gemCursorR == r then
							edge:SetColorTexture(1, 1, 1, 0.85)
						else
							edge:SetColorTexture(0, 0, 0, 0)
						end
					end
				end
			end

			-- Function to fit the board to the map (runs for a new game and when the map changes size)
			local function GemLayout()
				gems:Fit()
				local w, h = gems:GetWidth(), gems:GetHeight()
				if not w or not h or (issecretvalue and (issecretvalue(w) or issecretvalue(h))) then return false end
				gemCell = math.floor(math.min((w - 30) / gemSize, (h - 104) / gemSize)) -- Room above for the score and level bar, below for the coordinates
				if gemCell < 16 then return false end
				gems.grid:SetSize(gemSize * gemCell, gemSize * gemCell)
				for c = 1, gemSize do
					for r = 1, gemSize do
						local tile = gemTiles[c][r]
						tile:SetSize(gemCell, gemCell)
						tile:ClearAllPoints()
						tile:SetPoint("TOPLEFT", gems.grid, "TOPLEFT", (c - 1) * gemCell, -(r - 1) * gemCell)
						GemPlaceArt(tile)
					end
				end
				-- Background glow and stars fit the board and the screen
				-- (the rings are ovals that fit inside the screen, so nothing spills over the console)
				for i = 1, #gems.glows do
					local dx, dy = w / 2 * gems.glows[i].size, h / 2 * gems.glows[i].size
					gems.glows[i]:ClearAllPoints()
					gems.glows[i]:SetPoint("TOPLEFT", gems, "CENTER", -dx, dy)
					gems.glows[i]:SetPoint("BOTTOMRIGHT", gems, "CENTER", dx, -dy)
				end
				for i = 1, #gems.stars do
					local s = gems.stars[i]
					s:ClearAllPoints()
					s:SetPoint("CENTER", gems, "TOPLEFT", w * s.fx, -h * s.fy)
				end
				if gems.level then GemScoreText() end
				gems:SetPixelInsets()
				return true
			end

			-- Function to run the animation (runs every frame while gems are moving)
			local function GemUpdate(self, elapsed)
				gemAnimTime = gemAnimTime + elapsed
				local f = math.min(gemAnimTime / gemAnimLength, 1)
				if gemAnim == "move" then
					-- Gems slide from where they started to their squares
					local e = f * f * (3 - 2 * f)
					for c = 1, gemSize do
						for r = 1, gemSize do
							local tile = gemTiles[c][r]
							if tile.sx then
								tile.ox, tile.oy = tile.sx * (1 - e), tile.sy * (1 - e)
								GemPlaceArt(tile)
								if f >= 1 then tile.sx, tile.sy = nil, nil end
							end
						end
					end
				elseif gemAnim == "clear" then
					-- Matched gems shrink and fade away
					for key in pairs(gemMatched) do
						local tile = gemTiles[math.floor(key / 100)][key % 100]
						tile.scale, tile.alpha = 1 - 0.6 * f, 1 - f
						GemPlaceArt(tile)
					end
				end
				if f < 1 then return end
				self:SetScript("OnUpdate", nil)
				local done = gemAnimDone
				gemAnim, gemAnimDone = nil, nil
				if done then done() end
			end

			-- Function to start an animation (done runs when it ends)
			local function GemPlay(kind, length, done)
				gemAnim, gemAnimTime, gemAnimLength, gemAnimDone = kind, 0, length, done
				gems:SetScript("OnUpdate", GemUpdate)
				GemUpdate(gems, 0)
			end

			-- Function to drop every gem in from above the board (for a new board or a shuffle)
			local function GemDropAll(done)
				GemShowAll()
				for c = 1, gemSize do
					for r = 1, gemSize do
						local tile = gemTiles[c][r]
						tile.sx, tile.sy = 0, gemSize * gemCell
					end
				end
				GemPlay("move", 0.45, done)
			end

			-- Function to let gems fall into the gaps left by matched gems, with new gems dropping in from the top
			local function GemCollapse()
				for c = 1, gemSize do
					local write = gemSize
					for r = gemSize, 1, -1 do
						if not gemMatched[c * 100 + r] then
							if write ~= r then
								gemBoard[c][write] = gemBoard[c][r]
								gemSpecial[c][write] = gemSpecial[c][r]
								gemTiles[c][write].fall = (write - r) * gemCell
							end
							write = write - 1
						end
					end
					-- New gems for the squares left at the top, they start above the board
					for r = write, 1, -1 do
						gemBoard[c][r] = math.random(#gemIcons)
						gemSpecial[c][r] = nil
						gemTiles[c][r].fall = write * gemCell
					end
				end
				for c = 1, gemSize do
					for r = 1, gemSize do
						local tile = gemTiles[c][r]
						GemShow(tile)
						if tile.fall then
							tile.sx, tile.sy, tile.fall = 0, tile.fall, nil
						end
					end
				end
				GemPlay("move", 0.25, GemResolve)
			end

			-- Celebrations (the better the move, the bigger the show: sparkles in the gem's color fly out of every cleared gem
			-- and the points float up from the line, a chain or a line of 4 or more slams a word into the middle with its own
			-- sound, a starburst and a ring of sparkles, and flashes and shakes the board). They're drawn on a frame
			-- of our own over the board which takes no mouse clicks, and run in an OnUpdate that is only set while they play.
			local gemFxParts, gemSparkSpare, gemTextSpare = {}, {}, {} -- Sparkles and points playing, spare sparkles, spare points
			local gemShake, gemShakeRate, gemFlash, gemBannerTime = 0, 0, 0, nil
			local gemWords = { -- Word, color and sound for each level of move (each sound is bigger than the last)
				{L["Nice!"], 0.60, 0.85, 1, 1138111}, -- ui_loot_toast_lesser_item_won_01
				{L["Great!"], 0.45, 1, 0.45, 2174248}, -- ui_80_azeriteloot_toast
				{L["Awesome!"], 1, 0.85, 0.20, 642829}, -- ui_epicloot_toast_01
				{L["Amazing!"], 1, 0.55, 0.15, 1130983}, -- ui_raid_loot_banner_01
				{L["Incredible!"], 1, 0.35, 0.85, 4906957}, -- ui_tradingpost_purchasecelebration_01
			}

			-- Function to put the board back in its place (after it has been shaking)
			local function GemGridHome(x, y)
				gems.grid:ClearAllPoints()
				gems.grid:SetPoint("CENTER", gems, "CENTER", x or 0, (y or 0) - 6)
			end

			-- Function to run the celebrations (runs every frame while they play)
			local function GemFxUpdate(self, elapsed)
				-- Sparkles fly out and fall, points float up, both fade away
				local i = 1
				while i <= #gemFxParts do
					local p = gemFxParts[i]
					p.age = p.age + elapsed
					if p.age >= p.life then
						p.region:Hide()
						p.spare[#p.spare + 1] = p
						gemFxParts[i] = gemFxParts[#gemFxParts]
						gemFxParts[#gemFxParts] = nil
					else
						local f = p.age / p.life
						p.x, p.y = p.x + p.vx * elapsed, p.y + p.vy * elapsed
						if p.isText then
							p.region:SetAlpha(f < 0.6 and 1 or (1 - f) / 0.4)
						else
							p.vy = p.vy - 260 * elapsed
							local s = p.size * (1 - 0.5 * f)
							p.region:SetSize(s, s)
							p.region:SetAlpha(1 - f)
						end
						p.region:ClearAllPoints()
						p.region:SetPoint("CENTER", gems.grid, "TOPLEFT", p.x, p.y)
						i = i + 1
					end
				end
				-- Flash fades away
				if gemFlash > 0 then
					gemFlash = math.max(0, gemFlash - elapsed * 2)
					self.flash:SetAlpha(gemFlash)
				end
				-- Shake dies down
				if gemShake > 0 then
					gemShake = math.max(0, gemShake - gemShakeRate * elapsed)
					if gemShake > 0 then
						GemGridHome((math.random() * 2 - 1) * gemShake, (math.random() * 2 - 1) * gemShake)
					else
						GemGridHome()
					end
				end
				-- Word slams in from big, overshoots, bounces back and settles, a starburst flares out behind it, then it floats
				-- up and fades away
				if gemBannerTime then
					gemBannerTime = gemBannerTime + elapsed
					local t = gemBannerTime
					if t >= 1.15 then
						gemBannerTime = nil
						self.banner:Hide()
						self.burst:Hide()
					else
						local s
						if t < 0.12 then s = 2.4 - 1.55 * (t / 0.12)
						elseif t < 0.22 then s = 0.85 + 0.27 * ((t - 0.12) / 0.10)
						elseif t < 0.30 then s = 1.12 - 0.12 * ((t - 0.22) / 0.08)
						else s = 1 end
						self.banner:SetScale(s)
						self.banner:SetAlpha(t < 0.08 and t / 0.08 or (t > 0.8 and 1 - (t - 0.8) / 0.35 or 1))
						local rise = t > 0.8 and (t - 0.8) / 0.35 * 18 or 0
						self.banner:ClearAllPoints()
						self.banner:SetPoint("CENTER", gems.grid, "CENTER", 0, rise / s) -- Offsets are scaled with the word
						if t < 0.45 then
							local f = t / 0.45
							local size = 40 + 260 * f
							self.burst:SetSize(size, size)
							self.burst:SetAlpha(0.9 * (1 - f))
							self.burst:Show()
						else
							self.burst:Hide()
						end
					end
				end
				-- Hint glows pulse and fade (they go as soon as a move is made)
				if gems.fx.hintTime then
					gems.fx.hintTime = gems.fx.hintTime + elapsed
					if gems.fx.hintTime >= 1.5 or gemState ~= "play" then
						gems.fx.hintTime = nil
						gems.fx.hint[1]:Hide()
						gems.fx.hint[2]:Hide()
					else
						local a = (0.35 + 0.35 * math.sin(gems.fx.hintTime * 10)) * (1 - gems.fx.hintTime / 3)
						gems.fx.hint[1]:SetAlpha(a)
						gems.fx.hint[2]:SetAlpha(a)
					end
				end
				if #gemFxParts == 0 and gemFlash <= 0 and gemShake <= 0 and not gemBannerTime and not gems.fx.hintTime then
					self:SetScript("OnUpdate", nil)
				end
			end

			-- Function to add a sparkle flying out from a point on the board (spare sparkles are reused)
			local function GemSpark(x, y, r, g, b)
				local p = table.remove(gemSparkSpare)
				if not p then
					p = {spare = gemSparkSpare}
					p.region = gems.fx:CreateTexture(nil, "OVERLAY")
					p.region:SetTexture("Interface\\Cooldown\\star4")
					p.region:SetBlendMode("ADD")
				end
				local angle, speed = math.random() * 2 * math.pi, 60 + math.random() * 110
				p.x, p.y, p.vx, p.vy = x, y, math.cos(angle) * speed, math.sin(angle) * speed + 40
				p.age, p.life, p.size = 0, 0.5 + math.random() * 0.3, 10 + math.random(8)
				p.region:SetVertexColor(r, g, b, 1)
				p.region:SetSize(p.size, p.size)
				p.region:Show()
				gemFxParts[#gemFxParts + 1] = p
			end

			-- Function to add text floating up from a point on the board, such as points (spare ones are reused)
			local function GemText(x, y, text, r, g, b, speed, life)
				local p = table.remove(gemTextSpare)
				if not p then
					p = {spare = gemTextSpare, isText = true}
					p.region = gems.fx:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
					local font = p.region:GetFont()
					if font then p.region:SetFont(font, 18, "OUTLINE") end
				end
				p.region:SetText(text)
				p.region:SetTextColor(r, g, b)
				p.x, p.y, p.vx, p.vy, p.age, p.life = x, y, 0, speed, 0, life
				p.region:SetAlpha(1)
				p.region:Show()
				gemFxParts[#gemFxParts + 1] = p
				gems.fx:SetScript("OnUpdate", GemFxUpdate)
			end

			-- Function to show a word in the middle of the board with its starburst and a ring of sparkles (sound is played
			-- separately)
			local function GemBanner(word, r, g, b, sparks)
				gems.fx.levelWord = nil
				gems.fx.bannerText:SetText(word)
				gems.fx.bannerText:SetTextColor(r, g, b)
				gems.fx.burst:SetVertexColor(r, g, b, 1)
				gems.fx.banner:SetScale(2.4)
				gems.fx.banner:SetAlpha(0)
				gems.fx.banner:Show()
				gemBannerTime = 0
				local cx, cy = gemSize * gemCell / 2, -gemSize * gemCell / 2
				for s = 1, sparks do GemSpark(cx, cy, r, g, b) end
				gems.fx:SetScript("OnUpdate", GemFxUpdate)
			end

			-- Function to celebrate a match (count is how many gems cleared, combo is how far into a chain it is)
			local function GemCelebrate(count, combo)
				local big = combo >= 3 or count >= 5
				local sumX, sumY, n = 0, 0, 0
				for key in pairs(gemMatched) do
					local c, r = math.floor(key / 100), key % 100
					local x, y = (c - 0.5) * gemCell, -(r - 0.5) * gemCell
					local g = gemIcons[gemBoard[c][r]] or {nil, 1, 1, 1} -- (a hypercube's sparkles are white)
					for s = 1, big and 7 or 4 do GemSpark(x, y, g[2], g[3], g[4]) end
					sumX, sumY, n = sumX + x, sumY + y, n + 1
				end
				-- Points (gold for a chain, white otherwise)
				if combo >= 2 then
					GemText(sumX / n, sumY / n, "+" .. count * 10 * combo * (gems.level or 1), 1, 0.85, 0.2, 45, 0.9)
				else
					GemText(sumX / n, sumY / n, "+" .. count * 10 * combo * (gems.level or 1), 1, 1, 1, 45, 0.9)
				end
				-- Combo counter for a chain (under the middle of the board, it grows with the chain)
				if combo >= 2 then
					GemText(gemSize * gemCell / 2, -gemSize * gemCell / 2 - 46, string.format(L["Combo x%d!"], combo), 1, 0.75 + math.min(combo, 6) * 0.04, 0.2, 14, 1.2)
				end
				-- Word, flash and shake for a chain or a line of 4 or more (bigger for better moves)
				local level = combo >= 2 and math.min(combo - 1, #gemWords) or 0
				if count >= 5 then level = math.max(level, 3) elseif count >= 4 then level = math.max(level, 1) end
				if level > 0 then
					local w = gemWords[level]
					-- (a level up word stays until it's finished)
					if not gems.levelUp:IsShown() then GemBanner(w[1], w[2], w[3], w[4], 8 + 3 * level) end
					PlayPowerSound(w[5], 1.6) -- The word's own sound
					gemFlash = math.max(gemFlash, 0.12 + 0.06 * level)
					gemShake = math.max(gemShake, 2 + 1.5 * level)
					gemShakeRate = gemShake / 0.35
				end
				gems.fx:SetScript("OnUpdate", GemFxUpdate)
			end

			-- Function to stop the celebrations straight away (when the game ends)
			local function GemFxStop()
				if not gems or not gems.fx then return end
				gems.fx:SetScript("OnUpdate", nil)
				for i = #gemFxParts, 1, -1 do
					local p = gemFxParts[i]
					p.region:Hide()
					p.spare[#p.spare + 1] = p
					gemFxParts[i] = nil
				end
				gemShake, gemFlash, gemBannerTime = 0, 0, nil
				gems.fx.flash:SetAlpha(0)
				gems.fx.banner:Hide()
				gems.fx.burst:Hide()
				gems.fx.hintTime = nil
				gems.fx.hint[1]:Hide()
				gems.fx.hint[2]:Hide()
				gems.levelUp:Hide()
				GemGridHome()
			end

			-- Function to clear any lines (chain reactions score more), shuffle if no swap can make a line, or wait for a move
			GemResolve = function()
				local count, made, blasts
				if gemX.forced then
					-- A hypercube chose the squares to clear
					gemX.forced = nil
					table.wipe(gemX.runs)
					count = 1
				else
					count = GemFindMatches()
				end
				if count > 0 then
					-- New special gems from the lines, then special gems being cleared go off
					made = gemX.Make()
					blasts = gemX.Detonate()
					if gemX.preBlasts then
						for i = #gemX.preBlasts, 1, -1 do table.insert(blasts, 1, gemX.preBlasts[i]) end
						gemX.preBlasts = nil
					end
					count = 0
					for key in pairs(gemMatched) do count = count + 1 end
					gemCombo = gemCombo + 1
					gemScore = gemScore + count * 10 * gemCombo * gems.level
					-- Clearing gems fills the level bar, a full bar is the next level (each level needs 12 more gems than
					-- the last, and points are multiplied by the level)
					gems.levelGems = gems.levelGems + count
					local levelUp
					if gems.levelGems >= 24 + 12 * gems.level then
						gems.levelGems = gems.levelGems - (24 + 12 * gems.level)
						gems.level = gems.level + 1
						gems.hints = math.min(3, (gems.hints or 0) + 1) -- Each level up gives a hint back (up to 3)
						gemX.newBoard = true -- A fresh board rains in when the chain ends
						levelUp = true
					end
					GemScoreText()
					GemCelebrate(count, gemCombo)
					gems.SpecialFx(made, blasts)
					if gemNewBest then
						-- New best score (ui_challengemode_newrecord)
						gemNewBest = false
						PlayPowerSound(774376)
						GemBanner(L["New best!"], 1, 0.82, 0, 20)
					end
					if levelUp then
						-- Level up (the biggest show: a big LEVEL UP logo pops in over spinning golden rays with a burst of
						-- light, a ring of sparkles, a bright flash and a shake, with the artifact forge final trait unlocked
						-- sound, ui_72_artifact_forge_final_trait_unlocked)
						PlayPowerSound(1600378, 2.5)
						gems.levelUp:Play(gems.level)
						local cx, cy = gemSize * gemCell / 2, -gemSize * gemCell / 2
						for s = 1, 36 do GemSpark(cx, cy, 1, 0.85, 0.3) end
						gems.fx:SetScript("OnUpdate", GemFxUpdate)
						gems.bar.flash:Play()
						GemMusic() -- The new level's ambience
						gems:SetLevelColors(gems.level) -- And its colors
						gemFlash = math.max(gemFlash, 0.5)
						gemShake = math.max(gemShake, 7)
						gemShakeRate = gemShake / 0.45
					end
					PlayPowerSound(gemShatter, 0.35) -- Cut short with a quick fade
					GemPlay("clear", 0.22, GemCollapse)
					return
				end
				gemCombo = 0
				gemX.swapA, gemX.swapB = nil, nil
				if gemX.newBoard then
					-- Level up: the old board shatters away and a fresh one rains in
					gemX.newBoard = nil
					gems.NewBoard()
					return
				end
				if not GemHasMove() then
					-- No swap can make a line, so the gems are shuffled (the game never ends: the score, level, hints and
					-- special gems are kept). A sign is sprayed on over the board and stays for 2 seconds, then it's wiped off
					-- as the gems fade away, and they rain back in a new order. (The wait is a timer that does nothing if a new
					-- game was started meanwhile.)
					gemState = "busy"
					gemPickC, gemPickR = nil, nil
					GemEdges()
					gems.shuffleBox:Pop()
					local token = {}
					gemX.shuffleToken = token
					C_Timer.After(2, function()
						if gemX.shuffleToken ~= token then return end
						gemX.shuffleToken = nil
						gems.shuffleBox:Wipe()
						if gems:IsVisible() then PlayPowerSound(568678, 1.2) end -- arcaneexplosion (not while it's hidden)
						table.wipe(gemMatched)
						for c = 1, gemSize do
							for r = 1, gemSize do gemMatched[c * 100 + r] = true end
						end
						GemPlay("clear", 0.6, function()
							GemShuffle()
							GemDropAll(function()
								gemState = "play"
								GemEdges()
							end)
						end)
					end)
					return
				end
				gemState = "play"
				GemEdges()
			end

			-- Function to swap two gems next to each other (it swaps back if it makes no line). A hypercube swapped with a
			-- gem clears every gem of that kind, two hypercubes swapped together clear the whole board.
			local function GemSwap(c1, r1, c2, r2)
				gemX.snapshot = LeaMapsLC.GemSaveText() -- (taken while it's still waiting for a move)
				gemState = "busy"
				gemX.swapA, gemX.swapB = c2 * 100 + r2, c1 * 100 + r1
				gemPickC, gemPickR = nil, nil
				GemEdges()
				PlayPowerSound(567407) -- uchatscrollbutton
				local function Slide()
					GemSwapData(c1, r1, c2, r2)
					gemSpecial[c1][r1], gemSpecial[c2][r2] = gemSpecial[c2][r2], gemSpecial[c1][r1]
					local t1, t2 = gemTiles[c1][r1], gemTiles[c2][r2]
					GemShow(t1); GemShow(t2)
					t1.sx, t1.sy = (c2 - c1) * gemCell, -(r2 - r1) * gemCell
					t2.sx, t2.sy = (c1 - c2) * gemCell, -(r1 - r2) * gemCell
				end
				Slide()
				GemPlay("move", 0.15, function()
					local a, b = gemSpecial[c1][r1], gemSpecial[c2][r2]
					if a == "cube" or b == "cube" then
						gemCombo = 0
						table.wipe(gemMatched)
						local blast
						if a == "cube" and b == "cube" then
							for c = 1, gemSize do for r = 1, gemSize do gemMatched[c * 100 + r] = true end end
							blast = {kind = "cube", c = c2, r = r2, all = true}
						else
							local cc, cr, oc, orow = c1, r1, c2, r2
							if b == "cube" then cc, cr, oc, orow = c2, r2, c1, r1 end
							local color = gemBoard[oc][orow]
							gemMatched[cc * 100 + cr] = true
							for c = 1, gemSize do
								for r = 1, gemSize do
									if gemBoard[c][r] == color then gemMatched[c * 100 + r] = true end
								end
							end
							blast = {kind = "cube", c = cc, r = cr, color = color}
						end
						if a == "cube" then gemSpecial[c1][r1] = nil end -- Used up
						if b == "cube" then gemSpecial[c2][r2] = nil end
						gemX.forced, gemX.preBlasts = true, {blast}
						GemResolve()
					elseif GemLineAt(c1, r1) or GemLineAt(c2, r2) then
						gemCombo = 0
						GemResolve()
					else
						Slide()
						gemX.swapA, gemX.swapB = nil, nil
						GemPlay("move", 0.15, function()
							gemState = "play"
							GemEdges()
						end)
					end
				end)
			end

			-- Function for clicking a gem or pressing A on it (pick it up, put it down, or swap it with the gem picked up)
			local function GemClick(c, r)
				if gemState ~= "play" then return end
				gemCursorC, gemCursorR = c, r
				if gemPickC == c and gemPickR == r then
					gemPickC, gemPickR = nil, nil
				elseif gemPickC and math.abs(gemPickC - c) + math.abs(gemPickR - r) == 1 then
					GemSwap(gemPickC, gemPickR, c, r)
					return
				else
					gemPickC, gemPickR = c, r
				end
				GemEdges()
			end

			-- Function to swap a gem by dragging it (the gem swaps with the one next to it in the direction it was dragged)
			local function GemDrag(c, r, key)
				if gemState ~= "play" then return end
				local d = gemDirs[key]
				local c2, r2 = c + d[1], r + d[2]
				if c2 < 1 or c2 > gemSize or r2 < 1 or r2 > gemSize then return end
				gemCursorC, gemCursorR = c2, r2
				GemSwap(c, r, c2, r2)
			end

			-- Function to check if the D-pad and A button can play the game (the game is on the screen, the power is on and
			-- the help and the reset box aren't over the board)
			gemX.CanPlay = function()
				return gems and gems:IsVisible() and gemApi.powerOn and not gemApi.powerAnim and not gems.help:IsShown() and not gems.confirm:IsShown()
			end

			-- Function for the D-pad (moves the highlight, or swaps the gem picked up that way)
			local function GemDpad(key)
				if gemState ~= "play" or not gemX.CanPlay() then return end
				gems.dpadActive = true
				local d = gemDirs[key]
				if gemPickC then
					local c2, r2 = gemPickC + d[1], gemPickR + d[2]
					if c2 >= 1 and c2 <= gemSize and r2 >= 1 and r2 <= gemSize then
						gemCursorC, gemCursorR = c2, r2
						GemSwap(gemPickC, gemPickR, c2, r2)
					end
					return
				end
				gemCursorC = math.max(1, math.min(gemSize, gemCursorC + d[1]))
				gemCursorR = math.max(1, math.min(gemSize, gemCursorR + d[2]))
				GemEdges()
			end

			-- Function to show a hint: the two gems of a random possible move pulse with a gold glow for a moment (mapping),
			-- there are 3 hints in each game and each level up gives one back (up to 3), with none left the button just clicks
			-- (used by the A button and by Hint in the game menu)
			gemX.Hint = function()
				if not gemX.CanPlay() then return end
				if gemState == "play" and (gems.hints or 0) > 0 then
					if gems.ShowHint() then
						gems.hints = gems.hints - 1
						LeaMapsLC.GemHintLabel()
						PlayPowerSound(567416)
					end
				end
			end

			-- Function for the A button (shows a hint, or while playing with the D-pad picks up, puts down or swaps the
			-- highlighted gem)
			local function GemButtonA()
				if not gemX.CanPlay() then return end
				if gems.dpadActive or gemPickC then
					GemClick(gemCursorC, gemCursorR)
				else
					gemX.Hint()
				end
			end

			-- Ambience while the gem game is on the screen (Crystalsong Forest's soft crystal hum from the game,
			-- crystalsongforestdaynight, no music). It plays on the sound effects channel, so it uses the effects volume and the
			-- zone music carries on as normal, and it repeats with no gap: the first time it plays, a ticker watches for it to
			-- end (if the game can say whether a sound is still playing) to learn how long it is, then each copy starts just
			-- before the last one ends and the last one fades out under it. The ticker only runs until the length is known,
			-- after that a timer starts each copy. It fades out when the game is hidden, the map is closed, the power is
			-- turned off or the game is muted (and comes back when it's unmuted).
			-- Each level has its own ambience, always the same one for that level: level 1 to 50 go through the list below
			-- (calm forests and glades first, then coasts, jungles and marshes, then snow, cities and stranger places, and
			-- the darkest and most dramatic last), levels 51 to 100 go back through it from 50 to 1, then it starts again
			-- (101 is level 1's ambience, and so on). Moving up a level fades the old ambience out under the new one.
			local gemAmbiences = {
				594384, 594486, 538990, 539058, 594528, 594456, 539131, 539108, 539056, 539128,
				594345, 594540, 539047, 538994, 594546, 594513, 539048, 539125, 594561, 594570,
				539001, 538999, 594471, 594381, 539097, 539092, 539084, 539103, 594396, 594447,
				594351, 594342, 594573, 594408, 539013, 539023, 594504, 594465, 594489, 594366,
				594450, 594480, 594360, 594423, 594333, 594552, 594510, 539073, 594372, 539011,
				lengths = {}, -- How long each ambience is (learned the first time it plays)
			}
			gemAmbiences.For = function(level)
				local count = #gemAmbiences
				local i = (level - 1) % (count * 2)
				if i < count then return gemAmbiences[i + 1] end
				return gemAmbiences[count * 2 - i]
			end
			local gemAmbHandle, gemAmbStart, gemAmbTicker, gemAmbTimer
			local GemAmbPlay
			local function GemAmbWatch()
				if gemAmbHandle and not C_Sound.IsPlaying(gemAmbHandle) then
					-- It has ended, so now its length is known
					gemAmbiences.lengths[gemAmbiences.playing] = GetTime() - gemAmbStart
					gemAmbTicker:Cancel()
					gemAmbTicker, gemAmbHandle = nil, nil
					GemAmbPlay()
				end
			end
			GemAmbPlay = function()
				local id = gemAmbiences.For(gems and gems.level or 1)
				local changed = gemAmbHandle and id ~= gemAmbiences.playing -- A new level's ambience
				local willPlay, handle = PlaySoundFile(id, "SFX")
				if not willPlay then return end
				local last = gemAmbHandle
				gemAmbHandle, gemAmbStart, gemAmbiences.playing = handle, GetTime(), id
				if last then StopSound(last, changed and 1500 or 600) end -- The last copy fades out under the new one
				local length = gemAmbiences.lengths[id]
				if length and length > 2 then
					gemAmbTimer = C_Timer.NewTimer(length - 0.6, GemAmbPlay)
				elseif not length and C_Sound and C_Sound.IsPlaying then
					gemAmbTicker = C_Timer.NewTicker(0.05, GemAmbWatch)
				end
			end
			local gemAmbOn = false
			GemMusic = function()
				-- Turning the power off hides the game (it's kept, gemfall carries on where you were once the power is back
				-- on). The board stays under the screen while it fades to black so the map doesn't show through, then it's
				-- hidden.
				if not gemApi.powerOn and gems and gems:IsShown() and not gems.powerHide then
					gems.powerHide = true
					C_Timer.After(1, function()
						gems.powerHide = nil
						if not gemApi.powerOn then gems:Hide() end
					end)
				end
				-- The menu, full screen and mute buttons go with the power (they're drawn above the power screen, so they're hidden
				-- while it's off and while it boots, the end of the boot hides the power screen, which calls this again), and
				-- the menu, how to play and the new game question close (the question is the same as no)
				if gems and gems.muteButton then
					local on = gemApi.powerOn and not gemApi.powerAnim
					if not on then
						gems.menu:Close()
						gems.help:Hide()
						gems.confirm:Hide()
					end
					gems.menuButton:SetShown(on)
					gems.fullButton:SetShown(on)
					gems.muteButton:SetShown(on)
				end
				LeaMapsLC.GemHintLabel()
				local want = gems and gems:IsVisible() and gemApi.powerOn and gemState ~= nil and LeaMapsLC["GemMute"] ~= "On"
				if want and gemAmbOn and gemAmbiences.For(gems.level or 1) ~= gemAmbiences.playing then
					-- Level changed (or a new game), so the ambience changes to the new level's
					if gemAmbTicker then gemAmbTicker:Cancel() end
					if gemAmbTimer then gemAmbTimer:Cancel() end
					gemAmbTicker, gemAmbTimer = nil, nil
					GemAmbPlay()
				elseif want and not gemAmbOn then
					gemAmbOn = true
					GemAmbPlay()
				elseif not want and gemAmbOn then
					gemAmbOn = false
					if gemAmbTicker then gemAmbTicker:Cancel() end
					if gemAmbTimer then gemAmbTimer:Cancel() end
					if gemAmbHandle then StopSound(gemAmbHandle, 800) end
					gemAmbTicker, gemAmbTimer, gemAmbHandle = nil, nil, nil
				end
			end

			-- Function to start a new game (a new board and the score back to 0, the best score is kept)
			local function GemNew()
				gems:SetScript("OnUpdate", nil)
				gemAnim, gemAnimDone = nil, nil
				GemFxStop()
				gems:Show() -- Shown first so its size can be read
				if not GemLayout() then
					gemState = nil
					gems:Hide()
					return
				end
				GemFill()
				gemX.snapshot = nil -- (a new game that's still dropping in isn't saved)
				gemScore, gemCombo, gemCursorC, gemCursorR, gemPickC, gemPickR = 0, 0, 1, 1, nil, nil
				gems.dpadActive = false
				gems.level, gems.levelGems, gems.hints = 1, 0, 3
				gems:SetLevelColors(1)
				gemBestAtStart, gemNewBest, gemRecordDone = LeaMapsLC["GemBest"] or 0, false, false
				GemScoreText()
				GemMessage()
				gems.shuffleBox:Clear() -- (a new game started in the middle of a shuffle)
				gemX.shuffleToken = nil
				gemState = "busy"
				GemMusic()
				GemDropAll(function()
					gemState = "play"
					GemEdges()
				end)
			end

			-- Function for the gemfall button and the Gemfall map button (hides the game, or shows it again where it was left, or
			-- starts a new game if there isn't one, not while the power is off or turning on or off). A
			-- hidden game is paused, gems that were moving carry on when it's shown again.
			local function GemStart()
				PlayPowerSound(567481) -- iuiinterfacebuttona
				if not gemApi.powerOn or gemApi.powerAnim then return end
				if gems and gems.fadeOut:IsPlaying() then
					-- Pressed again while it's fading out, so it fades back in
					gems.fadeOut:Stop()
					gems:SetAlpha(1)
					gems.fadeIn:Play()
				elseif not gemState then
					GemNew()
				elseif gems:IsShown() then
					gems.fadeOut:Play() -- Fades out, then it's hidden
				else
					gems:Show()
					GemLayout()
					GemScoreText()
					GemEdges()
				end
			end

			-- Function for the reset button (starts a new game, not while the power is off or turning on or off)
			-- (a game being played asks first: a box on the board asks to start a new game, yes or no, only yes starts it,
			-- the game is shown if it was hidden so the box can be seen)
			local function GemReset()
				PlayPowerSound(567407) -- uchatscrollbutton
				if not gemApi.powerOn or gemApi.powerAnim then return end
				if gems and gemState then
					if gems.confirm:IsShown() then return end -- Already asking (yes has to be clicked)
					if not gems:IsShown() then
						gems:Show()
						GemLayout()
						GemScoreText()
						GemEdges()
					end
					gems.help:Hide()
					gems.confirm:Show()
					return
				end
				GemNew()
			end

			-- Function to create the board
			local function CreateGems()
				gems = CreateFrame("Frame", nil, WorldMapFrame)
				gems:SetFrameStrata("HIGH")
				gems:SetFrameLevel(math.min(frameLevel + 17, 10000))
				gems:SetAllPoints(WorldMapFrame.ScrollContainer)
				-- The game screen leaves the bottom right corner open so the quest log toggle button there can be seen and
				-- clicked: the screen stops short of the button's column, and a strip of our own (the cap) covers that
				-- column above the button with the background colors it would have there. The button is only looked at.
				gems.cap = CreateFrame("Frame", nil, gems)
				gems.cap:EnableMouse(true)
				gems.cap:Hide()
				gems.cap.back = gems.cap:CreateTexture(nil, "BACKGROUND")
				gems.cap.back:SetTexture(hhWhite)
				gems.cap.back:SetAllPoints()
				function gems:Fit()
					if self.full then -- (full screen covers the whole screen, see gems:SetFull)
						self.cap:Hide()
						if self.helpSide then self.helpSide:Hide() end
						return
					end
					local container = WorldMapFrame.ScrollContainer
					local toggle = WorldMapFrame.SidePanelToggle
					if not toggle then
						for void, frame in ipairs(WorldMapFrame.overlayFrames or {}) do
							if frame.OpenButton and frame.CloseButton then toggle = frame break end
						end
					end
					local gap, tall = 0, 0
					if toggle and toggle:IsShown() then
						local w, h = toggle:GetSize()
						if w and h and not (issecretvalue and (issecretvalue(w) or issecretvalue(h))) then
							gap, tall = w + 2, h + 2
						else
							gap, tall = 34, 34
						end
					end
					if gap ~= self.fitGap then
						self.fitGap = gap
						self:ClearAllPoints()
						self:SetPoint("TOPLEFT", container, "TOPLEFT")
						self:SetPoint("BOTTOMRIGHT", container, "BOTTOMRIGHT", -gap, 0)
					end
					if gap > 0 then
						self.cap:ClearAllPoints()
						self.cap:SetPoint("TOPLEFT", self, "TOPRIGHT")
						self.cap:SetPoint("BOTTOMRIGHT", container, "BOTTOMRIGHT", 0, tall)
						-- Background colors at the top and bottom of the cap (it ends above the button)
						local full = container:GetHeight()
						local f = 1
						if full and not (issecretvalue and issecretvalue(full)) and full > tall then f = (full - tall) / full end
						local top, bottom = self.palette and self.palette.top or {0.09, 0.06, 0.17}, self.palette and self.palette.bottom or {0.02, 0.02, 0.05}
						local tr, tg, tb, br, bg, bb = top[1], top[2], top[3], bottom[1], bottom[2], bottom[3]
						self.cap.back:SetGradient("VERTICAL", CreateColor(tr + (br - tr) * f, tg + (bg - tg) * f, tb + (bb - tb) * f, 1), CreateColor(tr, tg, tb, 1))
						self.cap:Show()
						-- The help's piece over the cap (the help's colors, ending at the same point as the cap)
						if self.helpSide then
							self.helpSide:SetGradient("VERTICAL", CreateColor(0.08 - 0.05 * f, 0.06 - 0.035 * f, 0.15 - 0.09 * f, 0.97), CreateColor(0.08, 0.06, 0.15, 0.97))
							self.helpSide:Show()
						end
					else
						self.cap:Hide()
						if self.helpSide then self.helpSide:Hide() end
					end
				end
				gems:EnableMouse(true)
				gems:Hide()
				-- Game screen background (covers the map: deep indigo fading to near black, a soft violet glow behind the
				-- board made of faint rings that light up one after another from the outside in, slowly and over and over,
				-- and a scatter of faint stars that twinkle). The movement uses animation groups, which the game runs itself,
				-- so there's no OnUpdate.
				local back = gems:CreateTexture(nil, "BACKGROUND", nil, 0)
				back:SetTexture(hhWhite)
				back:SetGradient("VERTICAL", CreateColor(0.02, 0.02, 0.05, 1), CreateColor(0.09, 0.06, 0.17, 1))
				back:SetAllPoints()
				-- Board (in the middle, a little below the score, gems dropping in from above are clipped to it)
				gems.grid = CreateFrame("Frame", nil, gems)
				gems.grid:SetPoint("CENTER", 0, -6)
				gems.grid:SetSize(1, 1)
				gems.grid:SetClipsChildren(true)
				for i, size in ipairs({1.0, 0.86, 0.72, 0.58, 0.44}) do -- Size of each ring as a fraction of the screen
					local glow = gems:CreateTexture(nil, "BACKGROUND", nil, i)
					glow:SetTexture(hhWhite)
					glow:SetBlendMode("ADD") -- Adds a little light (a dark color added is a faint glow)
					glow:SetVertexColor(0.07, 0.04, 0.13, 1)
					glow:SetAlpha(0.3)
					-- Each ring brightens and fades over 3 seconds, a little after the ring outside it, every 7 seconds
					local ripple = glow:CreateAnimationGroup()
					ripple:SetLooping("REPEAT")
					local up = ripple:CreateAnimation("Alpha")
					up:SetFromAlpha(0.3)
					up:SetToAlpha(1)
					up:SetDuration(1.5)
					up:SetStartDelay((i - 1) * 0.55)
					up:SetSmoothing("IN_OUT")
					up:SetOrder(1)
					local down = ripple:CreateAnimation("Alpha")
					down:SetFromAlpha(1)
					down:SetToAlpha(0.3)
					down:SetDuration(1.5)
					down:SetEndDelay(4 - (i - 1) * 0.55)
					down:SetSmoothing("IN_OUT")
					down:SetOrder(2)
					ripple:Play()
					glow:SetPoint("TOPLEFT", gems.grid, "CENTER", 0, 0)
					glow:SetPoint("BOTTOMRIGHT", gems.grid, "CENTER", 0, 0)
					glow.size = size
					if gems.CreateMaskTexture then -- Round (the mask is made on the same frame as the glow)
						local mask = gems:CreateMaskTexture()
						mask:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
						mask:SetAllPoints(glow)
						glow:AddMaskTexture(mask)
					end
					gems.glows = gems.glows or {}
					gems.glows[i] = glow
				end
				for void, star in ipairs({{0.06, 0.12, 9}, {0.14, 0.78, 7}, {0.09, 0.46, 6}, {0.92, 0.18, 8}, {0.86, 0.64, 6}, {0.95, 0.88, 9}, {0.22, 0.93, 5}, {0.78, 0.07, 5}, {0.04, 0.95, 7}, {0.97, 0.42, 5}, {0.18, 0.26, 5}, {0.12, 0.62, 8}, {0.83, 0.34, 6}, {0.90, 0.76, 5}, {0.30, 0.05, 6}, {0.70, 0.95, 6}}) do
					local s = gems:CreateTexture(nil, "BACKGROUND", nil, 4)
					s:SetTexture("Interface\\Cooldown\\star4")
					s:SetBlendMode("ADD")
					s:SetVertexColor(0.75, 0.70, 1, 0.35)
					s:SetSize(star[3] * 2, star[3] * 2)
					s.fx, s.fy = star[1], star[2]
					-- Twinkle (each star dims and shrinks then brightens and grows again, at its own speed)
					local twinkle = s:CreateAnimationGroup()
					twinkle:SetLooping("BOUNCE")
					local speed = 0.9 + (void * 7 % 5) * 0.35
					local fade = twinkle:CreateAnimation("Alpha")
					fade:SetFromAlpha(1)
					fade:SetToAlpha(0.1)
					fade:SetDuration(speed)
					fade:SetSmoothing("IN_OUT")
					local shrink = twinkle:CreateAnimation("Scale")
					shrink:SetScale(0.45, 0.45)
					shrink:SetDuration(speed)
					shrink:SetSmoothing("IN_OUT")
					twinkle:Play()
					gems.stars = gems.stars or {}
					gems.stars[#gems.stars + 1] = s
				end
				-- Dark panel behind the gems with a faint edge
				local edge = gems:CreateTexture(nil, "BORDER", nil, 0)
				edge:SetTexture(hhWhite)
				edge:SetVertexColor(0.40, 0.32, 0.60, 0.55)
				edge:SetPoint("TOPLEFT", gems.grid, "TOPLEFT", -5, 5)
				edge:SetPoint("BOTTOMRIGHT", gems.grid, "BOTTOMRIGHT", 5, -5)
				local panel = gems:CreateTexture(nil, "BORDER", nil, 1)
				panel:SetTexture(hhWhite)
				panel:SetVertexColor(0.03, 0.025, 0.06, 0.95)
				panel:SetPoint("TOPLEFT", edge, "TOPLEFT", 1, -1) -- (set in screen pixels, see gems:SetPixelInsets)
				panel:SetPoint("BOTTOMRIGHT", edge, "BOTTOMRIGHT", -1, 1)
				-- Insets set in whole screen pixels so the edges are the same width all the way round at any map or UI scale
				-- (the texture, the frame or texture it's inside and how many pixels in, see gems:SetPixelInsets)
				gems.insets = {{panel, edge, 1}}
				-- Each level has its own colors for the background, glow rings, stars and panel edge (always the same colors
				-- for the same level: level 1 is violet and each level after it moves round the color wheel by the golden
				-- angle, so neighbouring levels always look clearly different and no two levels look the same). The
				-- animations stay the same, only the colors change, when you level up or start a game.
				function gems:SetLevelColors(level)
					local hue = (0.712 + ((level or 1) - 1) * 0.618034) % 1
					local function HSV(s, v)
						local i = math.floor(hue * 6)
						local f = hue * 6 - i
						local p, q, w = v * (1 - s), v * (1 - s * f), v * (1 - s * (1 - f))
						i = i % 6
						if i == 0 then return v, w, p elseif i == 1 then return q, v, p elseif i == 2 then return p, v, w
						elseif i == 3 then return p, q, v elseif i == 4 then return w, p, v else return v, p, q end
					end
					local tr, tg, tb = HSV(0.65, 0.17)
					local br, bg, bb = HSV(0.60, 0.05)
					self.palette = {top = {tr, tg, tb}, bottom = {br, bg, bb}}
					back:SetGradient("VERTICAL", CreateColor(br, bg, bb, 1), CreateColor(tr, tg, tb, 1))
					local rr, rg, rb = HSV(0.69, 0.13)
					for i = 1, #self.glows do self.glows[i]:SetVertexColor(rr, rg, rb, 1) end
					local sr, sg, sb = HSV(0.30, 1)
					for i = 1, #self.stars do self.stars[i]:SetVertexColor(sr, sg, sb, 0.35) end
					local er, eg, eb = HSV(0.47, 0.60)
					edge:SetVertexColor(er, eg, eb, 0.55)
					if self.Fit then self:Fit() end -- The cap by the quest log toggle matches the background
				end
				-- Celebrations (over the board and not clipped to it so sparkles can fly outside it, takes no mouse clicks):
				-- a flash over the board and a word in the middle
				gems.fx = CreateFrame("Frame", nil, gems)
				gems.fx:SetAllPoints()
				gems.fx:SetFrameLevel(gems.grid:GetFrameLevel() + 30)
				gems.fx:EnableMouse(false)
				gems.fx.flash = gems.fx:CreateTexture(nil, "BACKGROUND")
				gems.fx.flash:SetTexture(hhWhite)
				gems.fx.flash:SetBlendMode("ADD")
				gems.fx.flash:SetAllPoints(gems.grid)
				gems.fx.flash:SetAlpha(0)
				gems.fx.hint = {}
				for i = 1, 2 do
					gems.fx.hint[i] = gems.fx:CreateTexture(nil, "ARTWORK")
					gems.fx.hint[i]:SetTexture(hhWhite)
					gems.fx.hint[i]:SetBlendMode("ADD")
					gems.fx.hint[i]:SetVertexColor(1, 0.85, 0.35, 1)
					gems.fx.hint[i]:Hide()
				end
				gems.fx.burst = gems.fx:CreateTexture(nil, "ARTWORK")
				gems.fx.burst:SetTexture("Interface\\Cooldown\\starburst")
				gems.fx.burst:SetBlendMode("ADD")
				gems.fx.burst:SetPoint("CENTER", gems.grid, "CENTER")
				gems.fx.burst:Hide()
				-- Level up logo (LEVEL UP in big gold letters with the new level under it, over golden rays that spin and a
				-- burst of light: it pops in big, settles, holds, then fades away, all animation groups)
				gems.levelUp = CreateFrame("Frame", nil, gems)
				gems.levelUp:SetSize(320, 140)
				gems.levelUp:SetPoint("CENTER", gems.grid, "CENTER", 0, 0)
				gems.levelUp:SetFrameLevel(gems.fx:GetFrameLevel() + 3)
				gems.levelUp:Hide()
				local rays = gems.levelUp:CreateTexture(nil, "BACKGROUND")
				rays:SetTexture("Interface\\Cooldown\\starburst")
				rays:SetBlendMode("ADD")
				rays:SetVertexColor(1, 0.80, 0.25, 0.9)
				rays:SetSize(420, 420)
				rays:SetPoint("CENTER")
				local spin = rays:CreateAnimationGroup()
				spin:SetLooping("REPEAT")
				local turn = spin:CreateAnimation("Rotation")
				turn:SetDegrees(-360)
				turn:SetDuration(6)
				local burst = gems.levelUp:CreateTexture(nil, "BORDER")
				burst:SetTexture("Interface\\Cooldown\\star4")
				burst:SetBlendMode("ADD")
				burst:SetVertexColor(1, 0.95, 0.70, 1)
				burst:SetSize(90, 90)
				burst:SetPoint("CENTER")
				burst:SetAlpha(0)
				local bang = burst:CreateAnimationGroup()
				local grow = bang:CreateAnimation("Scale")
				grow:SetScale(5, 5)
				grow:SetDuration(0.5)
				grow:SetSmoothing("OUT")
				local bangFade = bang:CreateAnimation("Alpha")
				bangFade:SetFromAlpha(1)
				bangFade:SetToAlpha(0)
				bangFade:SetDuration(0.5)
				local title = gems.levelUp:CreateFontString(nil, "OVERLAY", "GameFontNormalHuge")
				title:SetPoint("CENTER", 0, 14)
				local titleFont = title:GetFont()
				if titleFont then title:SetFont(titleFont, 52, "THICKOUTLINE") end
				title:SetTextColor(1, 0.84, 0.15)
				title:SetShadowOffset(3, -3)
				title:SetText(L["LEVEL UP!"])
				local sub = gems.levelUp:CreateFontString(nil, "OVERLAY", "GameFontHighlightHuge")
				sub:SetPoint("TOP", title, "BOTTOM", 0, -6)
				local subFont = sub:GetFont()
				if subFont then sub:SetFont(subFont, 26, "OUTLINE") end
				sub:SetTextColor(0.55, 0.90, 1)
				local show = gems.levelUp:CreateAnimationGroup()
				local fadeIn = show:CreateAnimation("Alpha")
				fadeIn:SetFromAlpha(0)
				fadeIn:SetToAlpha(1)
				fadeIn:SetDuration(0.12)
				fadeIn:SetOrder(1)
				local pop = show:CreateAnimation("Scale")
				pop:SetScale(1.3, 1.3)
				pop:SetDuration(0.16)
				pop:SetSmoothing("OUT")
				pop:SetOrder(1)
				local settle = show:CreateAnimation("Scale")
				settle:SetScale(1 / 1.3, 1 / 1.3)
				settle:SetDuration(0.18)
				settle:SetSmoothing("IN_OUT")
				settle:SetOrder(2)
				local fadeOut = show:CreateAnimation("Alpha")
				fadeOut:SetFromAlpha(1)
				fadeOut:SetToAlpha(0)
				fadeOut:SetStartDelay(1.5)
				fadeOut:SetDuration(0.5)
				fadeOut:SetOrder(3)
				show:SetScript("OnFinished", function()
					spin:Stop()
					gems.levelUp:Hide()
				end)
				function gems.levelUp:Play(level)
					sub:SetFormattedText(L["Level %d"], level)
					self:Show()
					show:Stop()
					bang:Stop()
					spin:Play()
					bang:Play()
					show:Play()
				end
				gems.levelUp:SetScript("OnHide", function()
					show:Stop()
					bang:Stop()
					spin:Stop()
				end)
				-- Shuffle sign (NO MORE MOVES! in big gold letters with SHUFFLING under it, on a dark panel with a gold edge in
				-- the middle of the board). It's sprayed on from left to right while the gems clear, with a glowing spray of
				-- light leading it, and wiped off from left to right as the new gems rain in. The sign is on a frame of our own
				-- that clips it, and the clip's edges move in an OnUpdate that's only set while it's sprayed on or wiped off.
				gems.shuffleBox = CreateFrame("Frame", nil, gems)
				gems.shuffleBox:SetClipsChildren(true)
				gems.shuffleBox:SetFrameLevel(gems.fx:GetFrameLevel() + 4)
				gems.shuffleBox:Hide()
				local sign = CreateFrame("Frame", nil, gems.shuffleBox)
				sign:SetPoint("CENTER", gems.grid, "CENTER", 0, 0)
				local shuffleEdge = sign:CreateTexture(nil, "BACKGROUND", nil, 0)
				shuffleEdge:SetTexture(hhWhite)
				shuffleEdge:SetVertexColor(1, 0.84, 0.15, 1)
				shuffleEdge:SetAllPoints()
				local shuffleBack = sign:CreateTexture(nil, "BACKGROUND", nil, 1)
				shuffleBack:SetTexture(hhWhite)
				shuffleBack:SetGradient("VERTICAL", CreateColor(0.03, 0.025, 0.06, 0.95), CreateColor(0.12, 0.08, 0.22, 0.95))
				shuffleBack:SetPoint("TOPLEFT", 2, -2)
				shuffleBack:SetPoint("BOTTOMRIGHT", -2, 2)
				gems.insets[#gems.insets + 1] = {shuffleBack, sign, 2}
				local shuffleTitle = sign:CreateFontString(nil, "OVERLAY", "GameFontNormalHuge")
				shuffleTitle:SetPoint("TOP", 0, -16)
				local shuffleTitleFont = shuffleTitle:GetFont()
				if shuffleTitleFont then shuffleTitle:SetFont(shuffleTitleFont, 40, "THICKOUTLINE") end
				shuffleTitle:SetTextColor(1, 0.84, 0.15)
				shuffleTitle:SetShadowOffset(3, -3)
				shuffleTitle:SetText(L["No more moves!"])
				local shuffleSub = sign:CreateFontString(nil, "OVERLAY", "GameFontHighlightHuge")
				shuffleSub:SetPoint("TOP", shuffleTitle, "BOTTOM", 0, -8)
				local shuffleSubFont = shuffleSub:GetFont()
				if shuffleSubFont then shuffleSub:SetFont(shuffleSubFont, 24, "OUTLINE") end
				shuffleSub:SetTextColor(0.55, 0.90, 1)
				shuffleSub:SetText(L["Shuffling..."])
				-- Spray (a flickering gold glow with a white star in it, at the moving edge, not clipped)
				local spray = CreateFrame("Frame", nil, gems)
				spray:SetFrameLevel(gems.fx:GetFrameLevel() + 5)
				spray:Hide()
				local sprayGlow = spray:CreateTexture(nil, "OVERLAY")
				sprayGlow:SetTexture("Interface\\Cooldown\\starburst")
				sprayGlow:SetBlendMode("ADD")
				sprayGlow:SetVertexColor(1, 0.80, 0.25, 1)
				sprayGlow:SetAllPoints()
				local sprayStar = spray:CreateTexture(nil, "OVERLAY", nil, 1)
				sprayStar:SetTexture("Interface\\Cooldown\\star4")
				sprayStar:SetBlendMode("ADD")
				sprayStar:SetVertexColor(1, 1, 0.85, 1)
				sprayStar:SetPoint("CENTER")
				local sprayMode, sprayTime, sprayWidth = "on", 0, 1
				-- (the clip runs from 4 left of the sign to 4 right of it, so its edge is never cut off)
				local function SprayUpdate(self, elapsed)
					sprayTime = sprayTime + elapsed
					local t = math.min(1, sprayTime / 0.45)
					local x = -4 + sprayWidth * (1 - (1 - t) * (1 - t)) -- (eases out)
					self:ClearAllPoints()
					if sprayMode == "on" then
						self:SetPoint("TOPLEFT", sign, "TOPLEFT", -4, 4)
						self:SetPoint("BOTTOMRIGHT", sign, "BOTTOMLEFT", math.max(x, -3.9), -4)
					else
						self:SetPoint("TOPLEFT", sign, "TOPLEFT", math.min(x, sprayWidth - 4.1), 4)
						self:SetPoint("BOTTOMRIGHT", sign, "BOTTOMRIGHT", 4, -4)
					end
					spray:ClearAllPoints()
					spray:SetPoint("CENTER", sign, "LEFT", x, 0)
					sprayGlow:SetAlpha(0.55 + math.random() * 0.45)
					if t >= 1 then
						self:SetScript("OnUpdate", nil)
						spray:Hide()
						if sprayMode == "off" then self:Hide() end
					end
				end
				-- Function to spray the sign on or wipe it off
				local function Spray(mode)
					sprayMode, sprayTime = mode, 0
					local size = sign:GetHeight()
					if issecretvalue and issecretvalue(size) then size = 110 end
					spray:SetSize(size * 1.5, size * 1.5)
					sprayStar:SetSize(size * 0.5, size * 0.5)
					spray:Show()
					gems.shuffleBox:Show()
					gems.shuffleBox:SetScript("OnUpdate", SprayUpdate)
					SprayUpdate(gems.shuffleBox, 0)
				end
				-- Function to spray the sign on (sized to its words, with room round them)
				function gems.shuffleBox:Pop()
					local w = math.max(shuffleTitle:GetStringWidth() or 0, shuffleSub:GetStringWidth() or 0)
					if issecretvalue and issecretvalue(w) then w = 320 end
					sign:SetSize(w + 60, 16 + 40 + 8 + 24 + 22)
					sprayWidth = w + 60 + 8
					Spray("on")
				end
				-- Function to wipe the sign off
				function gems.shuffleBox:Wipe()
					if self:IsShown() then Spray("off") end
				end
				-- Function to take the sign away straight away (a new game started in the middle of a shuffle)
				function gems.shuffleBox:Clear()
					self:SetScript("OnUpdate", nil)
					self:Hide()
					spray:Hide()
				end
				gems.fx.banner = CreateFrame("Frame", nil, gems.fx)
				gems.fx.banner:SetSize(1, 1)
				gems.fx.banner:SetPoint("CENTER", gems.grid, "CENTER")
				gems.fx.banner:Hide()
				gems.fx.bannerText = gems.fx.banner:CreateFontString(nil, "OVERLAY", "GameFontNormalHuge")
				local bannerFont = gems.fx.bannerText:GetFont()
				if bannerFont then gems.fx.bannerText:SetFont(bannerFont, 36, "THICKOUTLINE") end
				gems.fx.bannerText:SetPoint("CENTER")
				local gridBack = gems.grid:CreateTexture(nil, "BACKGROUND")
				gridBack:SetTexture(hhWhite)
				gridBack:SetVertexColor(0.08, 0.07, 0.10, 0.85)
				gridBack:SetAllPoints()
				-- Tiles (an edge for the highlight, and the gem: a colored tile with the gem icon, lighter when the pointer
				-- is over it)
				for c = 1, gemSize do
					gemTiles[c] = {}
					for r = 1, gemSize do
						local tile = CreateFrame("Button", nil, gems.grid)
						tile.c, tile.r = c, r
						tile.ox, tile.oy, tile.scale, tile.alpha = 0, 0, 1, 1
						tile.edge = tile:CreateTexture(nil, "BACKGROUND")
						tile.edge:SetPoint("TOPLEFT", 1, -1)
						tile.edge:SetPoint("BOTTOMRIGHT", -1, 1)
						tile.edge:SetColorTexture(0, 0, 0, 0)
						tile.art = CreateFrame("Frame", nil, tile)
						tile.bg = tile.art:CreateTexture(nil, "BORDER")
						tile.bg:SetAllPoints()
						tile.icon = tile.art:CreateTexture(nil, "ARTWORK")
						tile.icon:SetPoint("TOPLEFT", 3, -3)
						tile.icon:SetPoint("BOTTOMRIGHT", -3, 3)
						tile.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
						tile.hover = tile.art:CreateTexture(nil, "OVERLAY")
						tile.hover:SetAllPoints()
						tile.hover:SetColorTexture(1, 1, 1, 0.15)
						tile.hover:Hide()
						tile:SetScript("OnEnter", function(self) self.hover:Show() end)
						tile:SetScript("OnLeave", function(self) self.hover:Hide() end)
						-- Click a gem and then a gem next to it to swap them, or drag a gem towards the gem to swap it with.
						-- Dragging uses the game's drag start (it fires once when the mouse moves a little while held), the
						-- direction is from where the mouse was pressed, and the click that follows the drag is ignored.
						tile:RegisterForDrag("LeftButton")
						tile:SetScript("OnMouseDown", function(self, button)
							if button ~= "LeftButton" then return end
							self.downX, self.downY = GetCursorPosition()
							self.dragged = nil
							gems.dpadActive = false -- Playing with the mouse
						end)
						tile:SetScript("OnDragStart", function(self)
							if not self.downX then return end
							local x, y = GetCursorPosition()
							local dx, dy = x - self.downX, y - self.downY
							if dx == 0 and dy == 0 then return end
							self.dragged = true
							gemPickC, gemPickR = nil, nil
							local key
							if math.abs(dx) > math.abs(dy) then key = dx > 0 and "R" or "L" else key = dy > 0 and "U" or "D" end
							GemDrag(self.c, self.r, key)
						end)
						tile:SetScript("OnClick", function(self)
							if self.dragged then
								self.dragged = nil
								return
							end
							GemClick(self.c, self.r)
						end)
						gemTiles[c][r] = tile
					end
				end
				-- Special gem looks (made to stand out: the tile gets a bright colored frame and its whole square glows and
				-- gently pulses, two big bursts of light spin round it in opposite directions). Flame gems are fiery orange and
				-- yellow, star gems gold and white with a spinning star on top, and hypercubes have red, green and blue bursts
				-- that make a rainbow. All animation groups, made the first time a tile shows a special gem and only playing while
				-- it does. The help pages use it too, on their pictures of special gems (host is a tile or a help picture cell,
				-- each has an art frame the looks are made on, kind is the gem kind for the colors).
				local specialColors = { -- (made once, flame and star gems use their gem's color instead, see below)
					flame = {frame = {1, 0.45, 0.05}, aura = {1, 0.40, 0.05}, bursts = {{1, 0.35, 0}, {1, 0.80, 0.10}}},
					star = {frame = {1, 0.90, 0.40}, aura = {1, 0.90, 0.50}, bursts = {{1, 0.85, 0.30}, {1, 1, 0.85}}},
					cube = {frame = {0.85, 0.75, 1}, aura = {0.70, 0.55, 1}, bursts = {{1, 0.15, 0.15}, {0.15, 1, 0.25}, {0.25, 0.40, 1}}},
				}
				gems.SpecialLook = function(tile, special, kind)
					if not special and not tile.looks then return end
					if not tile.looks then
						local looks = {anims = {}}
						tile.looks = looks
						local function Spin(region, degrees, seconds)
							local group = region:CreateAnimationGroup()
							group:SetLooping("REPEAT")
							local turn = group:CreateAnimation("Rotation")
							turn:SetDegrees(degrees)
							turn:SetDuration(seconds)
							looks.anims[#looks.anims + 1] = group
						end
						local function Pulse(region, low, seconds)
							local group = region:CreateAnimationGroup()
							group:SetLooping("BOUNCE")
							local fade = group:CreateAnimation("Alpha")
							fade:SetFromAlpha(1)
							fade:SetToAlpha(low)
							fade:SetDuration(seconds)
							fade:SetSmoothing("IN_OUT")
							looks.anims[#looks.anims + 1] = group
						end
						-- Bright frame round the square (it shows round the edge and lights up the see-through tile)
						looks.frame = tile.art:CreateTexture(nil, "BORDER", nil, -2)
						looks.frame:SetTexture(hhWhite)
						looks.frame:SetPoint("TOPLEFT", -2, 2)
						looks.frame:SetPoint("BOTTOMRIGHT", 2, -2)
						Pulse(looks.frame, 0.85, 0.9) -- (only a gentle pulse)
						-- Glow over the square, under the gem
						looks.aura = tile.art:CreateTexture(nil, "BORDER", nil, 2)
						looks.aura:SetTexture(hhWhite)
						looks.aura:SetBlendMode("ADD")
						looks.aura:SetAllPoints()
						Pulse(looks.aura, 0.6, 0.9)
						-- Bursts of light spinning round the gem (three for a hypercube)
						looks.bursts = {}
						for i = 1, 3 do
							local burst = tile.art:CreateTexture(nil, "BORDER", nil, 3)
							burst:SetTexture("Interface\\Cooldown\\starburst")
							burst:SetBlendMode("ADD")
							local out = 10 + i * 4
							burst:SetPoint("TOPLEFT", -out, out)
							burst:SetPoint("BOTTOMRIGHT", out, -out)
							Spin(burst, i == 2 and 360 or -360, 2.5 + i)
							looks.bursts[i] = burst
						end
						-- Badge in the bottom right corner (fireball for a flame gem, holy light for a star gem)
						looks.badge = tile.art:CreateTexture(nil, "OVERLAY", nil, 2)
						looks.badge:SetTexCoord(0.08, 0.92, 0.08, 0.92)
						looks.badge:SetPoint("BOTTOMRIGHT", -1, 1)
						looks.badge:SetPoint("TOPLEFT", tile.art, "CENTER", 0, 0)
						looks.badgeEdge = tile.art:CreateTexture(nil, "OVERLAY", nil, 1)
						looks.badgeEdge:SetTexture(hhWhite)
						looks.badgeEdge:SetVertexColor(0, 0, 0, 1)
						looks.badgeEdge:SetPoint("TOPLEFT", looks.badge, "TOPLEFT", -1, 1)
						looks.badgeEdge:SetPoint("BOTTOMRIGHT", looks.badge, "BOTTOMRIGHT", 1, -1)
						-- Spinning star on top (star gems)
						looks.star = tile.art:CreateTexture(nil, "OVERLAY", nil, -1)
						looks.star:SetTexture("Interface\\Cooldown\\star4")
						looks.star:SetBlendMode("ADD")
						looks.star:SetPoint("TOPLEFT", -8, 8)
						looks.star:SetPoint("BOTTOMRIGHT", 8, -8)
						Spin(looks.star, 360, 2.5)
						Pulse(looks.star, 0.5, 0.35)
					end
					local looks = tile.looks
					local set = specialColors[special]
					-- The frame, glow and bursts are the gem's color for flame and star gems (so you can see which color they
					-- match, the bursts a bright and a pale shade of it)
					local g = gemIcons[kind]
					if set and g and special ~= "cube" then
						set = {frame = {g[2], g[3], g[4]}, aura = {g[2], g[3], g[4]}, bursts = {{g[2], g[3], g[4]}, {0.5 + g[2] * 0.5, 0.5 + g[3] * 0.5, 0.5 + g[4] * 0.5}}}
					end
					looks.badge:Hide()
					looks.badgeEdge:Hide()
					looks.frame:SetShown(set ~= nil)
					looks.aura:SetShown(set ~= nil)
					looks.star:SetShown(special == "star")
					for i = 1, 3 do looks.bursts[i]:SetShown(set ~= nil and set.bursts[i] ~= nil) end
					if set then
						looks.frame:SetVertexColor(set.frame[1], set.frame[2], set.frame[3], 1)
						looks.aura:SetVertexColor(set.aura[1], set.aura[2], set.aura[3], 0.6)
						for i = 1, #set.bursts do looks.bursts[i]:SetVertexColor(set.bursts[i][1], set.bursts[i][2], set.bursts[i][3], 1) end
						looks.star:SetVertexColor(1, 1, 0.9, 1)
					end
					for i = 1, #looks.anims do
						if set then
							if not looks.anims[i]:IsPlaying() then looks.anims[i]:Play() end
						else
							looks.anims[i]:Stop()
						end
					end
				end

				-- Light beams across the board for star gems (a few are made and reused, they flash and fade with an
				-- animation group)
				gems.beams = {}
				local function Beam()
					for i = 1, #gems.beams do
						if not gems.beams[i]:IsShown() then return gems.beams[i] end
					end
					local beam = gems.fx:CreateTexture(nil, "ARTWORK", nil, 1)
					beam:SetTexture(hhWhite)
					beam:SetBlendMode("ADD")
					beam:Hide()
					beam.flash = beam:CreateAnimationGroup()
					local fade = beam.flash:CreateAnimation("Alpha")
					fade:SetFromAlpha(1)
					fade:SetToAlpha(0)
					fade:SetDuration(0.5)
					fade:SetSmoothing("IN")
					beam.flash:SetScript("OnFinished", function() beam:Hide() end)
					gems.beams[#gems.beams + 1] = beam
					return beam
				end

				-- Function to show the special gem effects: a burst of sparkles and a word for each special gem made, a
				-- fireball for a flame gem going off, beams of light along the row and column for a star gem, lightning to
				-- every gem a hypercube clears (one sound for each kind of effect)
				gems.SpecialFx = function(made, blasts)
					local played = {}
					local function Sound(id, cut)
						if played[id] then return end
						played[id] = true
						PlayPowerSound(id, cut)
					end
					local names = {flame = {L["Flame Gem!"], 1, 0.5, 0.1}, star = {L["Star Gem!"], 1, 0.9, 0.4}, cube = {L["Hypercube!"], 0.8, 0.65, 1}}
					for void, m in ipairs(made or {}) do
						local c, r = math.floor(m[1] / 100), m[1] % 100
						local x, y = (c - 0.5) * gemCell, -(r - 0.5) * gemCell
						local n = names[m[2]]
						for s = 1, 14 do GemSpark(x, y, n[2], n[3], n[4]) end
						GemText(x, y + 10, n[1], n[2], n[3], n[4], 30, 1.1)
						GemShow(gemTiles[c][r])
						Sound(m[2] == "cube" and 569771 or 569631, 1.2) -- holyimpactddhigh or arcanemissileimpact1a
					end
					for void, b in ipairs(blasts or {}) do
						local x, y = (b.c - 0.5) * gemCell, -(b.r - 0.5) * gemCell
						if b.kind == "flame" then
							for s = 1, 22 do GemSpark(x, y, 1, 0.35 + math.random() * 0.35, 0.05) end
							gemFlash = math.max(gemFlash, 0.35)
							gemShake = math.max(gemShake, 6)
							gemShakeRate = gemShake / 0.4
							Sound(568461, 1.4) -- fireballimpacta
						elseif b.kind == "star" then
							local size = gemSize * gemCell
							local across, down = Beam(), Beam()
							across:ClearAllPoints()
							across:SetPoint("LEFT", gems.grid, "TOPLEFT", 0, y)
							across:SetSize(size, gemCell * 0.6)
							down:ClearAllPoints()
							down:SetPoint("TOP", gems.grid, "TOPLEFT", x, 0)
							down:SetSize(gemCell * 0.6, size)
							for void, beam in ipairs({across, down}) do
								beam:SetVertexColor(1, 0.92, 0.55, 1)
								beam:Show()
								beam.flash:Stop()
								beam.flash:Play()
							end
							for s = 1, gemSize do
								GemSpark((s - 0.5) * gemCell, y, 1, 0.9, 0.5)
								GemSpark(x, -(s - 0.5) * gemCell, 1, 0.9, 0.5)
							end
							gemFlash = math.max(gemFlash, 0.3)
							gemShake = math.max(gemShake, 5)
							gemShakeRate = gemShake / 0.4
							Sound(568516, 1.4) -- lightningboltimpact
						elseif b.kind == "cube" then
							for key in pairs(gemMatched) do
								local c, r = math.floor(key / 100), key % 100
								if b.all or gemBoard[c][r] == b.color then
									for s = 1, 3 do GemSpark((c - 0.5) * gemCell, -(r - 0.5) * gemCell, 0.75, 0.85, 1) end
								end
							end
							for s = 1, 20 do GemSpark(x, y, 0.85, 0.7, 1) end
							gemFlash = math.max(gemFlash, b.all and 0.8 or 0.5)
							gemShake = math.max(gemShake, b.all and 10 or 7)
							gemShakeRate = gemShake / 0.5
							Sound(568678, 1.6) -- arcaneexplosion
							C_Timer.After(0.05, function() PlayPowerSound(566735, 1.4) end) -- blastedlandslightningbolt
						end
					end
					gems.fx:SetScript("OnUpdate", GemFxUpdate)
				end

				-- Function for a level up's fresh board (every gem shatters with sparkles in its color, then a new board
				-- rains in, special gems are lost)
				gems.NewBoard = function()
					gemState = "busy"
					table.wipe(gemMatched)
					for c = 1, gemSize do
						for r = 1, gemSize do
							gemMatched[c * 100 + r] = true
							local g = gemIcons[gemBoard[c][r]] or {nil, 1, 1, 1}
							GemSpark((c - 0.5) * gemCell, -(r - 0.5) * gemCell, g[2], g[3], g[4])
						end
					end
					gems.fx:SetScript("OnUpdate", GemFxUpdate)
					PlayPowerSound(568678, 1.2) -- arcaneexplosion
					GemPlay("clear", 0.4, function()
						GemFill()
						GemDropAll(function()
							gemState = "play"
							GemEdges()
						end)
					end)
				end

				-- Function to find a possible move and make its two gems pulse with a gold glow for a moment (returns false
				-- if there's none). A hypercube next to any gem is always a possible move.
				gems.ShowHint = function()
					local moves = {}
					for c = 1, gemSize do
						for r = 1, gemSize do
							for void, d in ipairs(gemNext) do
								local c2, r2 = c + d[1], r + d[2]
								if c2 <= gemSize and r2 <= gemSize then
									if gemSpecial[c][r] == "cube" or gemSpecial[c2][r2] == "cube" then
										moves[#moves + 1] = {c, r, c2, r2}
									elseif gemBoard[c][r] ~= gemBoard[c2][r2] then
										GemSwapData(c, r, c2, r2)
										local found = GemLineAt(c, r) or GemLineAt(c2, r2)
										GemSwapData(c, r, c2, r2)
										if found then moves[#moves + 1] = {c, r, c2, r2} end
									end
								end
							end
						end
					end
					if #moves == 0 then return false end
					local m = moves[math.random(#moves)]
					gems.fx.hint[1]:SetAllPoints(gemTiles[m[1]][m[2]])
					gems.fx.hint[2]:SetAllPoints(gemTiles[m[3]][m[4]])
					gems.fx.hint[1]:Show()
					gems.fx.hint[2]:Show()
					gems.fx.hintTime = 0
					gems.fx:SetScript("OnUpdate", GemFxUpdate)
					return true
				end

				-- Idle shimmer: every few seconds a random gem catches the light with a little glint (an animation group
				-- that moves the glint to another gem each time it repeats). The help pages' pictures have one too.
				local function MakeGlint(frame)
					local glint = frame:CreateTexture(nil, "OVERLAY", nil, 7)
					glint:SetTexture("Interface\\Cooldown\\star4")
					glint:SetBlendMode("ADD")
					glint:SetVertexColor(1, 1, 1, 0.9)
					glint:SetAlpha(0)
					local shimmer = glint:CreateAnimationGroup()
					shimmer:SetLooping("REPEAT")
					local glintIn = shimmer:CreateAnimation("Alpha")
					glintIn:SetFromAlpha(0)
					glintIn:SetToAlpha(1)
					glintIn:SetDuration(0.25)
					glintIn:SetOrder(1)
					local glintGrow = shimmer:CreateAnimation("Scale")
					glintGrow:SetScale(1.6, 1.6)
					glintGrow:SetDuration(0.25)
					glintGrow:SetOrder(1)
					local glintOut = shimmer:CreateAnimation("Alpha")
					glintOut:SetFromAlpha(1)
					glintOut:SetToAlpha(0)
					glintOut:SetDuration(0.35)
					glintOut:SetEndDelay(2.4)
					glintOut:SetOrder(2)
					local glintShrink = shimmer:CreateAnimation("Scale")
					glintShrink:SetScale(1 / 1.6, 1 / 1.6)
					glintShrink:SetDuration(0.35)
					glintShrink:SetOrder(2)
					return glint, shimmer
				end
				local glint, shimmer = MakeGlint(gems.fx) -- (on the effects frame so it shows over the gems)
				local function MoveGlint()
					local tile = gemTiles[math.random(gemSize)][math.random(gemSize)]
					glint:ClearAllPoints()
					glint:SetPoint("CENTER", tile, "CENTER", gemCell * 0.18, gemCell * 0.18)
					glint:SetSize(gemCell * 0.5, gemCell * 0.5)
					glint:SetShown(gemState == "play")
				end
				shimmer:SetScript("OnLoop", MoveGlint)
				MoveGlint()
				shimmer:Play()

				-- Score, and a message in the middle (when the board is shuffled)
				gems.score = gems:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
				gems.score:SetPoint("TOPLEFT", 10, -8)
				gems.score:SetTextColor(0.78, 0.74, 0.92)
				-- Level bar (above the board, as wide as it, with a bright edge, a glowing fill that gently pulses, the level and
				-- how many gems of how many are cleared written on it, and a flash when you level up, all animation groups)
				gems.bar = CreateFrame("Frame", nil, gems)
				gems.bar:SetPoint("BOTTOMLEFT", gems.grid, "TOPLEFT", 0, 9)
				gems.bar:SetPoint("BOTTOMRIGHT", gems.grid, "TOPRIGHT", 0, 9)
				gems.bar:SetHeight(22)
				gems.bar:SetFrameLevel(gems.grid:GetFrameLevel() + 1)
				local barEdge = gems.bar:CreateTexture(nil, "BACKGROUND", nil, 0)
				barEdge:SetTexture(hhWhite)
				barEdge:SetVertexColor(0.62, 0.50, 0.95, 1)
				barEdge:SetAllPoints()
				local barBack = gems.bar:CreateTexture(nil, "BACKGROUND", nil, 1)
				barBack:SetTexture(hhWhite)
				barBack:SetVertexColor(0.05, 0.04, 0.09, 1)
				barBack:SetPoint("TOPLEFT", 1, -1)
				barBack:SetPoint("BOTTOMRIGHT", -1, 1)
				gems.insets[#gems.insets + 1] = {barBack, gems.bar, 1}
				gems.bar.fill = gems.bar:CreateTexture(nil, "BORDER")
				gems.bar.fill:SetTexture(hhWhite)
				gems.bar.fill:SetGradient("HORIZONTAL", CreateColor(0.62, 0.28, 1, 1), CreateColor(0.35, 0.90, 1, 1))
				gems.bar.fill:SetPoint("TOPLEFT", 1, -1)
				gems.bar.fill:SetPoint("BOTTOMLEFT", 1, 1)
				gems.insets[#gems.insets + 1] = {gems.bar.fill, gems.bar, 1, true} -- (left side only, its width is the fill)
				gems.bar.fill:SetWidth(1)
				-- A band of light sweeps along the fill over and over (like a copy progress bar), it's kept inside the fill by
				-- a frame that clips it, and the sweep's length and speed are set to the fill's width (see GemScoreText)
				gems.bar.clip = CreateFrame("Frame", nil, gems.bar)
				gems.bar.clip:SetPoint("TOPLEFT", gems.bar.fill, "TOPLEFT")
				gems.bar.clip:SetPoint("BOTTOMRIGHT", gems.bar.fill, "BOTTOMRIGHT")
				gems.bar.clip:SetClipsChildren(true)
				local sweepFrame = CreateFrame("Frame", nil, gems.bar.clip)
				sweepFrame:SetSize(70, 22)
				sweepFrame:SetPoint("RIGHT", gems.bar.clip, "LEFT", 0, 0) -- Starts just before the fill
				for i = 1, 2 do
					local half = sweepFrame:CreateTexture(nil, "ARTWORK")
					half:SetTexture(hhWhite)
					half:SetBlendMode("ADD")
					half:SetSize(35, 22)
					if i == 1 then
						half:SetPoint("LEFT")
						half:SetGradient("HORIZONTAL", CreateColor(1, 1, 1, 0), CreateColor(1, 1, 1, 0.55))
					else
						half:SetPoint("RIGHT")
						half:SetGradient("HORIZONTAL", CreateColor(1, 1, 1, 0.55), CreateColor(1, 1, 1, 0))
					end
				end
				gems.bar.sweep = sweepFrame:CreateAnimationGroup()
				gems.bar.sweep:SetLooping("REPEAT")
				gems.bar.sweepMove = gems.bar.sweep:CreateAnimation("Translation")
				gems.bar.sweepMove:SetSmoothing("IN_OUT")
				gems.bar.sweepMove:SetEndDelay(2) -- Pause between sweeps
				local barFlash = gems.bar:CreateTexture(nil, "ARTWORK", nil, 1)
				barFlash:SetTexture(hhWhite)
				barFlash:SetBlendMode("ADD")
				barFlash:SetAllPoints()
				barFlash:SetAlpha(0)
				gems.bar.flash = barFlash:CreateAnimationGroup()
				local flashUp = gems.bar.flash:CreateAnimation("Alpha")
				flashUp:SetFromAlpha(0)
				flashUp:SetToAlpha(1)
				flashUp:SetDuration(0.12)
				flashUp:SetOrder(1)
				local flashDown = gems.bar.flash:CreateAnimation("Alpha")
				flashDown:SetFromAlpha(1)
				flashDown:SetToAlpha(0)
				flashDown:SetDuration(0.7)
				flashDown:SetSmoothing("OUT")
				flashDown:SetOrder(2)
				gems.bar.text = gems.bar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
				gems.bar.text:SetPoint("CENTER", 0, 0)
				local barFont = gems.bar.text:GetFont()
				if barFont then gems.bar.text:SetFont(barFont, 13, "OUTLINE") end
				gems.message = gems:CreateFontString(nil, "OVERLAY", "GameFontNormalHuge")
				gems.message:SetPoint("CENTER", 0, 12)
				gems.hint = gems:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
				gems.hint:SetPoint("TOP", gems.message, "BOTTOM", 0, -8)
				-- Function to draw a music note (the mute button, and its picture on the help's buttons page): an oval head,
				-- a stem and a flag made from plain textures, s times the size of the mute button's note (the button is 20
				-- by 20), and with withCross, a red cross over it for muted (hidden until it's needed). Returns the note's pieces
				-- and the cross.
				local function MakeNote(owner, anchor, s, layer, withCross)
					local note, cross = {}, {}
					local head = owner:CreateTexture(nil, layer)
					head:SetTexture(hhWhite)
					head:SetSize(6 * s, 5 * s)
					head:SetPoint("CENTER", anchor, "CENTER", -2 * s, -4 * s)
					if owner.CreateMaskTexture then
						local mask = owner:CreateMaskTexture()
						mask:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
						mask:SetAllPoints(head)
						head:AddMaskTexture(mask)
					end
					note[1] = head
					local stem = owner:CreateTexture(nil, layer)
					stem:SetTexture(hhWhite)
					stem:SetSize(2 * s, 11 * s)
					stem:SetPoint("BOTTOMRIGHT", anchor, "CENTER", 1 * s, -4 * s)
					note[2] = stem
					local flag = owner:CreateTexture(nil, layer)
					flag:SetTexture(hhWhite)
					flag:SetSize(2 * s, 6 * s)
					flag:SetPoint("CENTER", anchor, "CENTER", 2.5 * s, 4.5 * s)
					if flag.SetRotation then flag:SetRotation(math.rad(50)) end
					note[3] = flag
					for n = 1, withCross and 2 or 0 do
						local bar = owner:CreateTexture(nil, layer, nil, 2)
						bar:SetTexture(hhWhite)
						bar:SetVertexColor(0.95, 0.15, 0.15, 1)
						bar:SetSize(2 * s, 16 * s)
						bar:SetPoint("CENTER", anchor, "CENTER")
						if bar.SetRotation then bar:SetRotation(math.rad(n == 1 and 45 or -45)) end
						bar:Hide()
						cross[n] = bar
					end
					return note, cross
				end
				-- Help (How to play in the game menu shows or hides a panel over the board explaining the game, the board
				-- can't be played while it shows)
				gems.help = CreateFrame("Frame", nil, gems)
				-- (it fills the whole map, the menu, mute and full screen buttons stay over it, and the column by the quest log
				-- toggle is filled down to the button by a piece over the cap, so the button still shows and can be clicked)
				gems.help:SetAllPoints()
				gems.help:SetFrameLevel(gems.fx:GetFrameLevel() + 5)
				gems.help:EnableMouse(true)
				gems.help:Hide()
				local helpBack = gems.help:CreateTexture(nil, "BACKGROUND", nil, 1)
				helpBack:SetTexture(hhWhite)
				helpBack:SetGradient("VERTICAL", CreateColor(0.03, 0.025, 0.06, 0.97), CreateColor(0.08, 0.06, 0.15, 0.97))
				helpBack:SetAllPoints()
				gems.helpSide = gems.help:CreateTexture(nil, "BACKGROUND", nil, 1)
				gems.helpSide:SetTexture(hhWhite)
				gems.helpSide:SetAllPoints(gems.cap)
				gems.helpSide:Hide() -- (shown with the cap, see gems:Fit)
				local helpTitle = gems.help:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
				helpTitle:SetPoint("TOP", 0, -42)
				local helpTitleFont = helpTitle:GetFont()
				if helpTitleFont then helpTitle:SetFont(helpTitleFont, 22, "") end
				helpTitle:SetText(L["How to play Gemfall"])
				-- Help pages (one topic on each page: a big heading, a picture that shows it, and a few short lines, with
				-- arrow buttons and the mouse wheel to go between pages and the page number between the arrows)
				local G = function(n) return gemIcons[n][1] end -- Picture of a gem kind
				local fireball, holy, shard = "Interface\\Icons\\Spell_Fire_Fireball02", "Interface\\Icons\\Spell_Holy_HolyBolt", "Interface\\Icons\\INV_Enchant_ShardBrilliantLarge"
				-- Each page: heading, picture (rows of icons, "=" is an arrow, the colors are tile colors), text
				local helpPages = {
					{L["Match gems"], {{G(1), G(1), G(1)}}, {1, 1, 1},
						L["Swap two gems side by side to make a line of 3 or more of the same color."] .. "\n\n" .. L["Drag a gem onto its neighbour, or click one gem then the other."]},
					{L["Score big"], {{G(2), G(2), G(2), G(2)}}, {2, 2, 2, 2},
						L["Longer lines score more."] .. "\n\n" .. L["When falling gems make more lines, that's a chain. Chains score more each time."]},
					{L["Flame gem"], {{G(1), G(1), G(1), G(1), "=", fireball}}, {1, 1, 1, 1, 0, 1},
						L["Line up 4 gems of the same color to make a Flame gem of that color."] .. "\n\n" .. L["Match it with gems of its color and it explodes, clearing the gems round it."]},
					{L["Star gem"], {{G(3), "", ""}, {G(3), "", ""}, {G(3), G(3), G(3)}, {"", "=", holy}}, {3, 0, 0, 3, 0, 0, 3, 3, 3, 0, 0, 3},
						L["Match 5 gems of the same color in an L or T shape to make a Star gem of that color."] .. "\n\n" .. L["Match it with gems of its color and it clears its whole row and column."]},
					{L["Hypercube"], {{G(4), G(4), G(4), G(4), G(4), "=", shard}}, {4, 4, 4, 4, 4, 0, -1},
						L["Line up 5 gems of the same color to make a Hypercube."] .. "\n\n" .. L["Swap it with any gem next to it and every gem of that color is cleared. Two Hypercubes together clear the board."]},
					{L["Level up"], {{"art:arrow"}}, {0},
						L["Clearing gems fills the bar above the board. A full bar takes you up a level."] .. "\n\n" .. L["Each level scores more, shatters the board for a fresh one, and has its own colors and sound."]},
					{L["Hints"], {{"btn:hint"}}, {0},
						L["Press Hint to light up a possible move. You get 3 each game, and each level up gives one back."]},
					{L["Buttons"], quad = {
						{"btn:full", L["Shows the game full screen. Click it again to go back. It can't be used in combat."]},
						{"btn:mute", L["Turns the game's sounds off or on. The note has a red cross while they're off. It's remembered after logging out."]},
						{"btn:menu", L["Opens the game menu: hint, how to play, new game and close game. A closed game is paused."]},
					}},
					{L["Saving"], {}, {},
						L["Your game carries on after a reload or logging out."] .. "\n\n" .. L["Your best score is kept. If there are no moves left, the gems are shuffled and you carry on."]},
				}
				-- Buttons as they look (color, letter on the button, name under it): the console's hint button, and the mute,
				-- full screen and game menu buttons on the board (they work with any theme, drawn with a music note, corner
				-- marks and three lines)
				local helpButtons = {
					["btn:hint"] = {0.74, 0.40, 0.64, "A", L["HINT"]},
					["btn:mute"] = {0.30, 0.22, 0.48, "", L["Mute"]},
					["btn:full"] = {0.30, 0.22, 0.48, "", L["Full screen"]},
					["btn:menu"] = {0.30, 0.22, 0.48, "", L["Menu"]},
				}
				-- Without the console (the game played from the Gemfall map button with another map theme, or in full screen), the
				-- hints page has no picture of the console's hint button
				local boardPages = {}
				for i, page in ipairs(helpPages) do
					if page[2] and page[2][1] and page[2][1][1] == "btn:hint" then
						page = {page[1], {}, {}, page[4]}
					end
					boardPages[i] = page
				end
				local helpPage = 1
				local helpArea = CreateFrame("Frame", nil, gems.help)
				helpArea:SetPoint("TOPLEFT", 42, -80)
				helpArea:SetPoint("BOTTOMRIGHT", -42, 118)
				-- (the heading, picture and text are a block in the middle of the page, up and down and side to side)
				local block = CreateFrame("Frame", nil, helpArea)
				block:SetPoint("LEFT")
				block:SetPoint("RIGHT")
				block:SetHeight(1)
				local pageHead = block:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
				pageHead:SetPoint("TOP", 0, 0)
				local pageHeadFont = pageHead:GetFont()
				if pageHeadFont then pageHead:SetFont(pageHeadFont, 26, "") end
				local picture = CreateFrame("Frame", nil, block)
				picture:SetPoint("TOP", pageHead, "BOTTOM", 0, -16)
				local pictureIcons = {}
				-- Glint on the normal gems in the pictures (like the board's, on a frame over the pictures, it plays only while
				-- the help shows a page with normal gems on it)
				local glintCells = {} -- The normal gem cells on the page shown
				local helpGlintFrame = CreateFrame("Frame", nil, picture)
				helpGlintFrame:SetAllPoints()
				helpGlintFrame:SetFrameLevel(picture:GetFrameLevel() + 10)
				local helpGlint, helpShimmer = MakeGlint(helpGlintFrame)
				helpGlint:SetSize(22, 22)
				local function MoveHelpGlint()
					local cell = #glintCells > 0 and glintCells[math.random(#glintCells)]
					if not cell then return end
					helpGlint:ClearAllPoints()
					helpGlint:SetPoint("CENTER", cell.art, "CENTER", 8, 8)
				end
				helpShimmer:SetScript("OnLoop", MoveHelpGlint)
				-- Function to start or stop the glint for the page shown
				local function HelpGlint()
					if #glintCells > 0 then
						MoveHelpGlint()
						helpGlint:Show()
						if not helpShimmer:IsPlaying() then helpShimmer:Play() end
					else
						helpShimmer:Stop()
						helpGlint:Hide()
					end
				end
				-- Level up picture: a green arrow pointing up (a gradient shaft and a chevron head with a soft green glow
				-- behind it), it gently floats up and fades in over and over (animation group)
				local arrowArt = CreateFrame("Frame", nil, picture)
				arrowArt:SetSize(44, 44)
				arrowArt:Hide()
				local arrowGlow = arrowArt:CreateTexture(nil, "BACKGROUND")
				arrowGlow:SetTexture("Interface\\Cooldown\\starburst")
				arrowGlow:SetBlendMode("ADD")
				arrowGlow:SetVertexColor(0.30, 1, 0.35, 0.55)
				arrowGlow:SetPoint("CENTER", 0, 2)
				arrowGlow:SetSize(84, 84)
				local shaft = arrowArt:CreateTexture(nil, "ARTWORK")
				shaft:SetTexture(hhWhite)
				shaft:SetGradient("VERTICAL", CreateColor(0.05, 0.45, 0.10, 1), CreateColor(0.35, 1, 0.40, 1))
				shaft:SetSize(12, 26)
				shaft:SetPoint("BOTTOM", 0, 2)
				for side = -1, 1, 2 do
					local wing = arrowArt:CreateTexture(nil, "ARTWORK", nil, 1)
					wing:SetTexture(hhWhite)
					wing:SetVertexColor(0.35, 1, 0.40, 1)
					wing:SetSize(10, 26)
					wing:SetPoint("TOP", side * 4, -2)
					if wing.SetRotation then wing:SetRotation(side * math.rad(40)) end
				end
				local float = arrowArt:CreateAnimationGroup()
				float:SetLooping("REPEAT")
				local rise = float:CreateAnimation("Translation")
				rise:SetOffset(0, 8)
				rise:SetDuration(1.1)
				rise:SetSmoothing("OUT")
				local fadeUp = float:CreateAnimation("Alpha")
				fadeUp:SetFromAlpha(0.35)
				fadeUp:SetToAlpha(1)
				fadeUp:SetDuration(1.1)
				local pageText = block:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
				pageText:SetPoint("TOP", picture, "BOTTOM", 0, -18)
				pageText:SetPoint("LEFT", 10, 0)
				pageText:SetPoint("RIGHT", -10, 0)
				local pageTextFont = pageText:GetFont()
				if pageTextFont then pageText:SetFont(pageTextFont, 19, "") end
				pageText:SetJustifyH("CENTER")
				pageText:SetJustifyV("TOP")
				pageText:SetSpacing(3)
				-- Buttons page: three buttons side by side with their names and what they do under them
				local quadHead = helpArea:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
				quadHead:SetPoint("TOP", 0, -6)
				if pageHeadFont then quadHead:SetFont(pageHeadFont, 26, "") end
				local quadArea = CreateFrame("Frame", nil, helpArea)
				quadArea:SetPoint("TOPLEFT", 0, -44)
				quadArea:SetPoint("BOTTOMRIGHT")
				-- (the buttons sit on an inner frame in the middle so they can be shrunk to fit without changing the page area)
				local quadInner = CreateFrame("Frame", nil, quadArea)
				quadInner:SetPoint("CENTER")
				local quads = {}
				for i = 1, 3 do
					local q = CreateFrame("Frame", nil, quadInner)
					q.col = i - 1
					q.disc = q:CreateTexture(nil, "ARTWORK")
					q.disc:SetTexture(hhWhite)
					q.disc:SetSize(64, 64)
					if q.CreateMaskTexture then
						local mask = q:CreateMaskTexture()
						mask:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
						mask:SetAllPoints(q.disc)
						q.disc:AddMaskTexture(mask)
					end
					q.letter = q:CreateFontString(nil, "OVERLAY", "GameFontHighlightHuge")
					q.letter:SetPoint("CENTER", q.disc, "CENTER")
					q.lines = {} -- Three lines for the menu button
					for n = 1, 3 do
						local line = q:CreateTexture(nil, "OVERLAY")
						line:SetTexture(hhWhite)
						line:SetSize(28, 4)
						line:SetPoint("CENTER", q.disc, "CENTER", 0, (2 - n) * 10)
						line:Hide()
						q.lines[n] = line
					end
					q.marks = {} -- Four corner marks for the full screen button
					for void, corner in ipairs({"TOPLEFT", "TOPRIGHT", "BOTTOMLEFT", "BOTTOMRIGHT"}) do
						local sx = (corner == "TOPLEFT" or corner == "BOTTOMLEFT") and -1 or 1
						local sy = (corner == "TOPLEFT" or corner == "TOPRIGHT") and 1 or -1
						for n = 1, 2 do
							local mark = q:CreateTexture(nil, "OVERLAY")
							mark:SetTexture(hhWhite)
							if n == 1 then mark:SetSize(13, 5) else mark:SetSize(5, 13) end
							mark:SetPoint(corner, q.disc, "CENTER", sx * 16, sy * 16)
							mark:Hide()
							q.marks[#q.marks + 1] = mark
						end
					end
					q.note = MakeNote(q, q.disc, 3.2, "OVERLAY") -- Music note for the mute button
					for n = 1, #q.note do q.note[n]:Hide() end
					q.name = q:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
					local nameFont = q.name:GetFont()
					if nameFont then q.name:SetFont(nameFont, 20, "") end
					q.name:SetPoint("TOP", q.disc, "BOTTOM", 0, -10)
					q.text = q:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
					if pageTextFont then q.text:SetFont(pageTextFont, 17, "") end
					q.text:SetPoint("TOP", q.name, "BOTTOM", 0, -6)
					q.text:SetJustifyH("CENTER")
					q.text:SetSpacing(2)
					quads[i] = q
				end
				-- Function to lay out the buttons (they line up with each other, and the layout is shrunk to fit if it is too
				-- tall for the page, such as on a small map)
				local function MeasureQuads(w)
					local total = 0
					for i, q in ipairs(quads) do
						q.text:SetWidth(w / 3 - 24)
						total = math.max(total, 64 + 10 + q.name:GetStringHeight() + 6 + q.text:GetStringHeight())
					end
					return total
				end
				local function SizeQuads()
					local w, h = quadArea:GetWidth(), quadArea:GetHeight()
					if not w or not h or (issecretvalue and (issecretvalue(w) or issecretvalue(h))) or w < 10 or h < 10 then return end
					local total = MeasureQuads(w)
					local scale = 1
					if total > h then
						-- (the text has more room to spread out when shrunk, so measure it again)
						scale = h / total
						total = MeasureQuads(w / scale)
					end
					quadInner:SetScale(scale)
					quadInner:SetSize(w / scale, h / scale)
					w, h = w / scale, h / scale
					-- The row sits in the middle of the page
					local y = (h - total) / 2
					for i, q in ipairs(quads) do
						q:ClearAllPoints()
						q:SetPoint("TOPLEFT", q.col * w / 3, 0)
						q:SetSize(w / 3, h)
						q.disc:ClearAllPoints()
						q.disc:SetPoint("TOP", q, "TOP", 0, -y)
					end
				end
				quadArea:SetScript("OnSizeChanged", SizeQuads)
				local pageNumber = gems.help:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
				pageNumber:SetPoint("CENTER", gems.help, "BOTTOM", 0, 88) -- (between the arrows)
				-- Function to show a page
				local function ShowPage(page)
					table.wipe(glintCells)
					local pages = gemX.console and not gems.full and helpPages or boardPages
					helpPage = math.max(1, math.min(#pages, page))
					local p = pages[helpPage]
					-- The buttons page has its own layout
					arrowArt:Hide()
					block:SetShown(not p.quad)
					quadHead:SetShown(p.quad ~= nil)
					quadArea:SetShown(p.quad ~= nil)
					pageNumber:SetFormattedText("%d / %d", helpPage, #pages)
					gems.help.prev:SetEnabled(helpPage > 1)
					gems.help.next:SetEnabled(helpPage < #pages)
					if p.quad then
						quadHead:SetText(p[1])
						for i, q in ipairs(quads) do
							local b = helpButtons[p.quad[i][1]]
							q.disc:SetVertexColor(b[1], b[2], b[3], 1)
							q.letter:SetText(b[4])
							for n = 1, 3 do q.lines[n]:SetShown(p.quad[i][1] == "btn:menu") end
							for n = 1, #q.marks do q.marks[n]:SetShown(p.quad[i][1] == "btn:full") end
							for n = 1, #q.note do q.note[n]:SetShown(p.quad[i][1] == "btn:mute") end
							q.name:SetText(b[5])
							q.text:SetText(p.quad[i][2])
						end
						SizeQuads()
						HelpGlint()
						return
					end
					block:SetScale(1) -- (measured at full size, it is shrunk below if it is too tall for the page)
					pageHead:SetText(p[1])
					local size, gap, n = 44, 4, 0
					local rows, cols = #p[2], 0
					for r = 1, rows do cols = math.max(cols, #p[2][r]) end
					local buttons = p[2][1] and p[2][1][1] and helpButtons[p[2][1][1]]
					if buttons then gap = 34 end -- (buttons are spread out with their names under them)
					local picHeight = rows > 0 and (rows * size + (rows - 1) * gap + (buttons and 18 or 0)) or 1
					picture:SetSize(math.max(1, cols * size + (cols - 1) * gap), picHeight)
					for r = 1, rows do
						for c = 1, #p[2][r] do
							n = n + 1
							local cell = pictureIcons[n]
							if not cell then
								-- (each gem is on a frame of its own, like a board tile, so special gems can have the board's looks)
								cell = {art = CreateFrame("Frame", nil, picture), arrow = picture:CreateFontString(nil, "OVERLAY", "GameFontNormalHuge")}
								cell.bg = cell.art:CreateTexture(nil, "BORDER")
								cell.bg:SetTexture(hhWhite)
								cell.bg:SetAllPoints()
								cell.icon = cell.art:CreateTexture(nil, "ARTWORK")
								cell.icon:SetPoint("TOPLEFT", 4, -4)
								cell.icon:SetPoint("BOTTOMRIGHT", -4, 4)
								cell.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
								cell.disc = picture:CreateTexture(nil, "ARTWORK", nil, 1)
								cell.disc:SetTexture(hhWhite)
								if picture.CreateMaskTexture then
									local mask = picture:CreateMaskTexture()
									mask:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
									mask:SetAllPoints(cell.disc)
									cell.disc:AddMaskTexture(mask)
								end
								cell.letter = picture:CreateFontString(nil, "OVERLAY", "GameFontHighlightLarge")
								cell.label = picture:CreateFontString(nil, "OVERLAY", "GameFontNormal")
								cell.arrow:SetText(">")
								pictureIcons[n] = cell
							end
							local x, y = (c - 1) * (size + gap), -(r - 1) * (size + gap)
							local what, color = p[2][r][c], p[3][n]
							cell.art:ClearAllPoints()
							cell.art:SetPoint("TOPLEFT", x, y)
							cell.art:SetSize(size, size)
							cell.art:Show()
							cell.arrow:ClearAllPoints()
							cell.arrow:SetPoint("CENTER", picture, "TOPLEFT", x + size / 2, y - size / 2)
							cell.arrow:SetShown(what == "=")
							cell.icon:SetShown(what ~= "=" and what ~= "")
							cell.bg:SetShown(what ~= "=" and what ~= "" and color ~= 0)
							-- (a flame or star gem is a fireball or holy light in its gem's color, with the same looks as on the
							-- board, and so is a hypercube, and a normal gem can have the glint, see below)
							local special = what == fireball or what == holy
							local looks = what == fireball and "flame" or what == holy and "star" or what == shard and "cube" or nil
							gems.SpecialLook(cell, looks, color)
							if not looks and what ~= "=" and what ~= "" and color and color > 0 then glintCells[#glintCells + 1] = cell end
							-- Level up arrow picture
							if what == "art:arrow" then
								arrowArt:ClearAllPoints()
								arrowArt:SetPoint("TOPLEFT", x, y)
								arrowArt:Show()
								float:Play()
								cell.icon:Hide()
								cell.bg:Hide()
							end
							-- Console button picture
							local button = helpButtons[what]
							cell.disc:SetShown(button ~= nil)
							cell.letter:SetShown(button ~= nil)
							cell.label:SetShown(button ~= nil)
							if button then
								cell.disc:ClearAllPoints()
								cell.disc:SetPoint("TOPLEFT", x, y)
								cell.disc:SetSize(size, size)
								cell.disc:SetVertexColor(button[1], button[2], button[3], 1)
								cell.letter:ClearAllPoints()
								cell.letter:SetPoint("CENTER", cell.disc, "CENTER")
								cell.letter:SetText(button[4])
								cell.label:ClearAllPoints()
								cell.label:SetPoint("TOP", cell.disc, "BOTTOM", 0, -6)
								cell.label:SetText(button[5])
								cell.icon:Hide()
								cell.bg:Hide()
							end
							if what ~= "=" and what ~= "" and not button and what ~= "art:arrow" then
								cell.icon:SetTexture(what)
								cell.icon:SetDesaturated(special)
								if special then
									local g = gemIcons[color]
									local boost = 1 / math.max(g[2], g[3], g[4], 0.01)
									cell.icon:SetVertexColor(math.min(1, g[2] * boost * 1.1), math.min(1, g[3] * boost * 1.1), math.min(1, g[4] * boost * 1.1))
								else
									cell.icon:SetVertexColor(1, 1, 1)
								end
							end
							if color and color > 0 then
								local g = gemIcons[color]
								-- (a special gem's tile is solid, a normal gem's see-through)
								local solid = what == fireball or what == holy
								cell.bg:SetVertexColor(g[2], g[3], g[4], solid and 0.55 or 0.40)
							elseif color == -1 then
								cell.bg:SetVertexColor(0.90, 0.90, 1, 0.45) -- Hypercube tile
							end
						end
					end
					for i = n + 1, #pictureIcons do
						pictureIcons[i].art:Hide()
						gems.SpecialLook(pictureIcons[i], nil) -- (its animations stop)
						pictureIcons[i].arrow:Hide()
						pictureIcons[i].disc:Hide()
						pictureIcons[i].letter:Hide()
						pictureIcons[i].label:Hide()
					end
					HelpGlint()
					pageText:SetText(p[4])
					-- Center the block on the page
					local height = pageHead:GetStringHeight() + 16 + picHeight + 18 + pageText:GetStringHeight()
					block:SetHeight(height)
					-- If it is taller than the page (such as on a small map), shrink it to fit so it doesn't cover the title or the arrows
					local room = helpArea:GetHeight()
					if room and not (issecretvalue and issecretvalue(room)) and room > 0 and height > room then
						block:SetScale(room / height)
						-- (the text has more room to spread out when shrunk, so measure it again)
						block:SetHeight(pageHead:GetStringHeight() + 16 + picHeight + 18 + pageText:GetStringHeight())
					end
					block:ClearAllPoints()
					block:SetPoint("LEFT", helpArea, "LEFT")
					block:SetPoint("RIGHT", helpArea, "RIGHT")
				end
				-- Arrow buttons (previous and next page, either side of the page number)
				for void, side in ipairs({{"prev", "Prev", -80, -1}, {"next", "Next", 80, 1}}) do
					local button = CreateFrame("Button", nil, gems.help)
					button:SetSize(44, 44)
					button:SetPoint("CENTER", gems.help, "BOTTOM", side[3], 88)
					button:SetNormalTexture("Interface\\Buttons\\UI-SpellbookIcon-" .. side[2] .. "Page-Up")
					button:SetPushedTexture("Interface\\Buttons\\UI-SpellbookIcon-" .. side[2] .. "Page-Down")
					button:SetDisabledTexture("Interface\\Buttons\\UI-SpellbookIcon-" .. side[2] .. "Page-Disabled")
					button:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight", "ADD")
					button:SetScript("OnClick", function()
						PlayPowerSound(567407) -- uchatscrollbutton
						ShowPage(helpPage + side[4])
					end)
					gems.help[side[1]] = button
				end
				-- Back to game button (under the arrows, closes the help, the same as How to play in the game menu)
				local backButton = CreateFrame("Button", nil, gems.help)
				backButton:SetSize(140, 28)
				backButton:SetPoint("BOTTOM", gems.help, "BOTTOM", 0, 28)
				local backButtonBack = backButton:CreateTexture(nil, "BACKGROUND")
				backButtonBack:SetTexture(hhWhite)
				backButtonBack:SetVertexColor(0.30, 0.22, 0.48, 1)
				backButtonBack:SetAllPoints()
				local backButtonText = backButton:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
				backButtonText:SetPoint("CENTER")
				backButtonText:SetText(L["Back to game"])
				backButton:SetScript("OnEnter", function() backButtonBack:SetVertexColor(0.42, 0.32, 0.66, 1) end)
				backButton:SetScript("OnLeave", function() backButtonBack:SetVertexColor(0.30, 0.22, 0.48, 1) end)
				backButton:SetScript("OnClick", function()
					PlayPowerSound(567407) -- uchatscrollbutton
					gems.help:Hide()
				end)
				gems.help:EnableMouseWheel(true)
				gems.help:SetScript("OnMouseWheel", function(self, delta) ShowPage(helpPage - delta) end)
				gems.help:SetScript("OnShow", function() ShowPage(1) end) -- Starts at the first page each time
				-- Fit the page again if the map is resized while the help shows
				helpArea:SetScript("OnSizeChanged", function() if gems.help:IsShown() then ShowPage(helpPage) end end)
				-- Reset confirmation (a box in the middle of the board asking to start a new game, with yes and no buttons,
				-- the board can't be played while it shows)
				gems.confirm = CreateFrame("Frame", nil, gems)
				gems.confirm:SetSize(300, 116)
				gems.confirm:SetPoint("CENTER", gems.grid, "CENTER", 0, 0)
				gems.confirm:SetFrameLevel(gems.help:GetFrameLevel() + 1)
				gems.confirm:EnableMouse(true)
				gems.confirm:Hide()
				local confirmEdge = gems.confirm:CreateTexture(nil, "BACKGROUND", nil, 0)
				confirmEdge:SetTexture(hhWhite)
				confirmEdge:SetVertexColor(0.62, 0.50, 0.95, 1)
				confirmEdge:SetAllPoints()
				local confirmBack = gems.confirm:CreateTexture(nil, "BACKGROUND", nil, 1)
				confirmBack:SetTexture(hhWhite)
				confirmBack:SetGradient("VERTICAL", CreateColor(0.03, 0.025, 0.06, 0.98), CreateColor(0.10, 0.07, 0.18, 0.98))
				confirmBack:SetPoint("TOPLEFT", 1, -1)
				confirmBack:SetPoint("BOTTOMRIGHT", -1, 1)
				gems.insets[#gems.insets + 1] = {confirmBack, gems.confirm, 1}
				-- Function to set the insets in whole screen pixels (when the board is fitted, so it's right on the map and in
				-- full screen, only changed when the scale changes)
				function gems:SetPixelInsets()
					local scale = self:GetEffectiveScale()
					if not scale or (issecretvalue and issecretvalue(scale)) then return end
					local px = PixelUtil and PixelUtil.GetNearestPixelSize(1, scale, 1) or 1
					if px == self.insetPx then return end
					self.insetPx = px
					for void, inset in ipairs(self.insets) do
						local tex, outer, n = inset[1], inset[2], inset[3] * px
						tex:ClearAllPoints()
						tex:SetPoint("TOPLEFT", outer, "TOPLEFT", n, -n)
						if inset[4] then
							tex:SetPoint("BOTTOMLEFT", outer, "BOTTOMLEFT", n, n)
						else
							tex:SetPoint("BOTTOMRIGHT", outer, "BOTTOMRIGHT", -n, n)
						end
					end
					if gems.level then GemScoreText() end -- (the level bar's fill fits inside its edge)
				end
				local confirmTitle = gems.confirm:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
				confirmTitle:SetPoint("TOP", 0, -16)
				confirmTitle:SetText(L["Start a new game?"])
				local confirmText = gems.confirm:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
				confirmText:SetPoint("TOP", confirmTitle, "BOTTOM", 0, -8)
				confirmText:SetText(L["Your score and level will be lost."])
				local function ConfirmButton(label, x, action)
					local button = CreateFrame("Button", nil, gems.confirm)
					button:SetSize(96, 26)
					button:SetPoint("BOTTOM", x, 14)
					local back = button:CreateTexture(nil, "BACKGROUND")
					back:SetTexture(hhWhite)
					back:SetVertexColor(0.30, 0.22, 0.48, 1)
					back:SetAllPoints()
					local text = button:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
					text:SetPoint("CENTER")
					text:SetText(label)
					button:SetScript("OnEnter", function() back:SetVertexColor(0.42, 0.32, 0.66, 1) end)
					button:SetScript("OnLeave", function() back:SetVertexColor(0.30, 0.22, 0.48, 1) end)
					button:SetScript("OnClick", function()
						PlayPowerSound(567481) -- iuiinterfacebuttona
						gems.confirm:Hide()
						action()
					end)
				end
				ConfirmButton(L["Yes"], -56, function() GemNew() end)
				ConfirmButton(L["No"], 56, function() end)
				-- Game menu (a round button with three lines in the top right corner of the map opens a list laid out like the
				-- zone menus: hint with how many are left, how to play which shows or hides the help, new game and close
				-- game).  It's kept out of the way of the board.  The list is a pop-up list of our own (see
				-- LeaMapsLC:CreatePopupList) in the game's colors, and it fades in and out.
				gems.menuButton = CreateFrame("Button", nil, gems)
				gems.menuButton:SetSize(20, 20)
				gems.menuButton:SetPoint("TOPRIGHT", WorldMapFrame.ScrollContainer, "TOPRIGHT", -6, -6) -- (the map's corner, see gems:SetFull)
				gems.menuButton:SetFrameLevel(gems.help:GetFrameLevel() + 2)
				local menuDisc = gems.menuButton:CreateTexture(nil, "BACKGROUND")
				menuDisc:SetTexture(hhWhite)
				menuDisc:SetVertexColor(0.30, 0.22, 0.48, 1)
				menuDisc:SetAllPoints()
				if gems.menuButton.CreateMaskTexture then
					local mask = gems.menuButton:CreateMaskTexture()
					mask:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
					mask:SetAllPoints(menuDisc)
					menuDisc:AddMaskTexture(mask)
				end
				for n = 1, 3 do
					local line = gems.menuButton:CreateTexture(nil, "ARTWORK")
					line:SetTexture(hhWhite)
					line:SetVertexColor(1, 1, 1, 0.9)
					line:SetSize(10, 2)
					line:SetPoint("CENTER", 0, (2 - n) * 4)
				end
				local menu = LeaMapsLC:CreatePopupList(gems)
				gems.menu = menu -- (closed when the console's power is turned off)
				menu.animate = true
				menu:SetColors(0.05, 0.04, 0.09, 0.62, 0.50, 0.95, 0.62, 0.50, 0.95, nil, 0.98)
				local menuEntries = {}
				local function NoCheck() return false end
				local function ChooseMenu(entry)
					if entry.click then PlayPowerSound(567481) end -- iuiinterfacebuttona (new game and close game play their own)
					entry.action()
				end
				local menuHint = {click = true, action = function() gemX.Hint() end}
				local menuNew = {name = L["New game"], action = function() GemReset() end}
				local menuHelp = {click = true, action = function()
					gems.confirm:Hide() -- (asking to start a new game is the same as no)
					gems.help:SetShown(not gems.help:IsShown())
				end}
				local menuClose = {name = L["Close game"], action = function() LeaMapsLC.GemHide() end}
				gems.menuButton:SetScript("OnEnter", function() menuDisc:SetVertexColor(0.42, 0.32, 0.66, 1) end)
				gems.menuButton:SetScript("OnLeave", function() menuDisc:SetVertexColor(0.30, 0.22, 0.48, 1) end)
				gems.menuButton:SetScript("OnClick", function(self)
					PlayPowerSound(567407) -- uchatscrollbutton
					-- (the entries are made again each time it opens, so the hints left and the help are up to date)
					local left = gemState and gems.hints
					menuHint.name = left and (L["Hint"] .. " (" .. left .. ")") or L["Hint"]
					menuHelp.name = gems.help:IsShown() and L["Hide how to play"] or L["How to play"]
					table.wipe(menuEntries)
					menuEntries[1], menuEntries[2], menuEntries[3], menuEntries[4] = menuHint, menuHelp, menuNew, menuClose
					menu:Toggle(self, menuEntries, NoCheck, ChooseMenu, "TOPRIGHT", "BOTTOMRIGHT", 0, -4)
				end)
				-- Full screen: a round button to the left of the mute button shows the game over the whole screen, and the same
				-- button goes back to the map (its four corner marks point out for full screen and in for going back).  The
				-- three buttons are in the top right corner of the screen in full screen, the same as on the map.  The board is a
				-- frame of our own: in full screen it's moved from the map to the screen (UIParent) and back again, nothing of
				-- the game's is changed, moved, hooked or read for it.  It goes back to the map when the game is closed, when
				-- the map is closed (a frame of our own on the map tells it), and when you enter combat (see gems.fullEvents).
				gems.fullButton = CreateFrame("Button", nil, gems)
				gems.fullButton:SetSize(20, 20) -- (placed to the left of the mute button, see below)
				gems.fullButton:SetFrameLevel(gems.menuButton:GetFrameLevel())
				local fullDisc = gems.fullButton:CreateTexture(nil, "BACKGROUND")
				fullDisc:SetTexture(hhWhite)
				fullDisc:SetVertexColor(0.30, 0.22, 0.48, 1)
				fullDisc:SetAllPoints()
				if gems.fullButton.CreateMaskTexture then
					local mask = gems.fullButton:CreateMaskTexture()
					mask:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
					mask:SetAllPoints(fullDisc)
					fullDisc:AddMaskTexture(mask)
				end
				-- Corner marks (each is two short lines meeting at a corner: at the corners of a square in the middle of the disc
				-- with the lines going in, or near the middle with the lines going out for going back)
				local fullMarks = {}
				for void, corner in ipairs({{"TOPLEFT", "BOTTOMRIGHT", -1, 1}, {"TOPRIGHT", "BOTTOMLEFT", 1, 1}, {"BOTTOMLEFT", "TOPRIGHT", -1, -1}, {"BOTTOMRIGHT", "TOPLEFT", 1, -1}}) do
					for n = 1, 2 do
						local mark = gems.fullButton:CreateTexture(nil, "ARTWORK")
						mark:SetTexture(hhWhite)
						mark:SetVertexColor(1, 1, 1, 0.9)
						if n == 1 then mark:SetSize(4, 2) else mark:SetSize(2, 4) end
						mark.corner = corner
						fullMarks[#fullMarks + 1] = mark
					end
				end
				function gems.fullButton:SetMarks(back)
					for void, mark in ipairs(fullMarks) do
						local c = mark.corner -- (outer point, inner point, side across, side up)
						mark:ClearAllPoints()
						if back then
							mark:SetPoint(c[2], self, "CENTER", c[3], c[4])
						else
							mark:SetPoint(c[1], self, "CENTER", c[3] * 5, c[4] * 5)
						end
					end
				end
				gems.fullButton:SetMarks(false)
				gems.fullButton:SetScript("OnEnter", function(self) if self:IsEnabled() then fullDisc:SetVertexColor(0.42, 0.32, 0.66, 1) end end)
				gems.fullButton:SetScript("OnLeave", function() fullDisc:SetVertexColor(0.30, 0.22, 0.48, 1) end)
				gems.fullButton:SetScript("OnClick", function()
					PlayPowerSound(567407) -- uchatscrollbutton
					gems:SetFull(not gems.full)
				end)
				-- Mute: a round button between the full screen and menu buttons with a music note on it turns the game's sounds
				-- and its ambience off or on (the game just doesn't play them while it's muted, no sound setting of the game's is
				-- changed). The note has a red cross while it's muted, so you can always see why there's no sound, and it's
				-- saved with the addon settings. It moves with the menu button.
				gems.muteButton = CreateFrame("Button", nil, gems)
				gems.muteButton:SetSize(20, 20)
				gems.muteButton:SetPoint("RIGHT", gems.menuButton, "LEFT", -6, 0)
				gems.fullButton:SetPoint("RIGHT", gems.muteButton, "LEFT", -6, 0)
				gems.muteButton:SetFrameLevel(gems.menuButton:GetFrameLevel())
				local muteDisc = gems.muteButton:CreateTexture(nil, "BACKGROUND")
				muteDisc:SetTexture(hhWhite)
				muteDisc:SetVertexColor(0.30, 0.22, 0.48, 1)
				muteDisc:SetAllPoints()
				if gems.muteButton.CreateMaskTexture then
					local mask = gems.muteButton:CreateMaskTexture()
					mask:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
					mask:SetAllPoints(muteDisc)
					muteDisc:AddMaskTexture(mask)
				end
				local muteNote, muteCross = MakeNote(gems.muteButton, gems.muteButton, 1, "ARTWORK", true)
				-- Function to show the button as muted (the note dims and the red cross shows) or not
				local function SetMuteLook()
					local muted = LeaMapsLC["GemMute"] == "On"
					for n = 1, #muteNote do muteNote[n]:SetVertexColor(1, 1, 1, muted and 0.5 or 0.9) end
					muteCross[1]:SetShown(muted)
					muteCross[2]:SetShown(muted)
				end
				SetMuteLook()
				gems.muteButton:SetScript("OnEnter", function() muteDisc:SetVertexColor(0.42, 0.32, 0.66, 1) end)
				gems.muteButton:SetScript("OnLeave", function() muteDisc:SetVertexColor(0.30, 0.22, 0.48, 1) end)
				gems.muteButton:SetScript("OnClick", function()
					LeaMapsLC["GemMute"] = LeaMapsLC["GemMute"] == "On" and "Off" or "On"
					SetMuteLook()
					PlayPowerSound(567407) -- uchatscrollbutton (only heard when it's turned back on)
					GemMusic() -- (the ambience fades out, or starts again)
				end)
				-- Combat: the full screen button is dimmed and can't be clicked in combat, and full screen goes back to the map
				-- as combat starts (so the screen is never covered in a fight).  The combat events are only registered while
				-- the button is on the screen (while the game is showing), so nothing runs while the game isn't.
				gems.fullEvents = CreateFrame("Frame")
				local function SetFullLocked(locked)
					gems.fullButton:SetEnabled(not locked)
					gems.fullButton:SetAlpha(locked and 0.4 or 1)
					fullDisc:SetVertexColor(0.30, 0.22, 0.48, 1) -- (no hover look while it's locked)
				end
				gems.fullEvents:SetScript("OnEvent", function(self, event)
					if event == "PLAYER_REGEN_DISABLED" then
						gems:SetFull(false)
						SetFullLocked(true)
					else
						SetFullLocked(false)
					end
				end)
				gems.fullButton:SetScript("OnShow", function()
					gems.fullEvents:RegisterEvent("PLAYER_REGEN_DISABLED")
					gems.fullEvents:RegisterEvent("PLAYER_REGEN_ENABLED")
					SetFullLocked(InCombatLockdown())
				end)
				gems.fullButton:SetScript("OnHide", function() gems.fullEvents:UnregisterAllEvents() end)
				-- A frame of our own on the map, so the game knows when the map is closed while it's in full screen
				gems.mapWatch = CreateFrame("Frame", nil, WorldMapFrame)
				gems.mapWatch:SetSize(1, 1)
				gems.mapWatch:SetPoint("TOPLEFT")
				gems.mapWatch:SetScript("OnHide", function()
					if gems.full then
						gems:SetFull(false)
						gems:Hide() -- (as the map is closed)
					end
				end)
				-- Function to show the game in full screen or on the map
				function gems:SetFull(full)
					full = full and true or nil
					if full == self.full then return end
					if full and InCombatLockdown() then return end -- (not in combat)
					self.full = full
					self:ClearAllPoints()
					if full then
						self:SetParent(UIParent)
						self:SetAllPoints(UIParent)
					else
						self:SetParent(WorldMapFrame)
						self.fitGap = nil -- (so it's fitted to the map again)
					end
					self:SetFrameStrata("HIGH")
					self:SetFrameLevel(math.min(frameLevel + 17, 10000))
					self.fullButton:SetMarks(full)
					self.menuButton:ClearAllPoints()
					if full then
						self.menuButton:SetPoint("TOPRIGHT", self, "TOPRIGHT", -6, -6)
					else
						self.menuButton:SetPoint("TOPRIGHT", WorldMapFrame.ScrollContainer, "TOPRIGHT", -6, -6)
					end
					self:Fit()
					if gemState then GemLayout() end
					if self.help:IsShown() then self.help:Hide(); self.help:Show() end -- (the help pages for the console or the board)
					GemScoreText()
					GemEdges()
				end
				-- The game fades in when it's shown and fades out when it's hidden by the gemfall button, the Gemfall map button or
				-- Close game (animation groups, so there's no OnUpdate)
				gems.fadeIn = gems:CreateAnimationGroup()
				local fadeIn = gems.fadeIn:CreateAnimation("Alpha")
				fadeIn:SetFromAlpha(0)
				fadeIn:SetToAlpha(1)
				fadeIn:SetDuration(0.3)
				fadeIn:SetSmoothing("OUT")
				gems.fadeOut = gems:CreateAnimationGroup()
				gems.fadeOut:SetToFinalAlpha(true)
				local fadeOut = gems.fadeOut:CreateAnimation("Alpha")
				fadeOut:SetFromAlpha(1)
				fadeOut:SetToAlpha(0)
				fadeOut:SetDuration(0.3)
				fadeOut:SetSmoothing("IN")
				gems.fadeOut:SetScript("OnFinished", function()
					gems:Hide()
					gems:SetAlpha(1)
				end)
				-- Hide the game when the map is closed, fit the board again when the map changes size
				gems:SetScript("OnHide", function(self)
					self:Hide() -- Stays hidden when the map is opened again
					if self.full then self:SetFull(false) end -- (it opens on the map the next time)
					self.help:Hide()
					self.confirm:Hide()
					self.menu.frame:Hide() -- (straight away, so the menu isn't open when the game is shown again)
					self.levelUp:Hide()
					self.fadeIn:Stop()
					self.fadeOut:Stop()
					self:SetAlpha(1)
					GemMusic()
					if LeaMapsLC.OnGameShown then LeaMapsLC.OnGameShown() end -- (the Gemfall map button's glow)
				end)
				gems:SetScript("OnShow", function(self)
					self.fadeIn:Play()
					GemMusic()
					if LeaMapsLC.OnGameShown then LeaMapsLC.OnGameShown() end
				end)
				gems:SetScript("OnSizeChanged", function() if gemState then GemLayout() end end)
				gems:SetLevelColors(1)
				-- Carry on with a game that was saved when the UI was last reloaded or you logged out (it's checked first: 64
				-- gems with no lines and at least one move, a game that doesn't check out is dropped). It stays hidden until
				-- the game is shown (the gemfall button or the Gemfall map button).
				local board, score, best, void, level, levelGems, hints, specials = string.match(LeaMapsLC["GemGame"] or "", "^(%d+):(%d+):(%d+):(%d):?(%d*):?(%d*):?(%d*):?(%d*)$")
				if specials and #specials ~= gemSize * gemSize then specials = nil end
				LeaMapsLC["GemGame"] = ""
				if board and #board == gemSize * gemSize then
					local names = {"flame", "star", "cube"}
					for c = 1, gemSize do
						gemBoard[c] = gemBoard[c] or {}
						gemSpecial[c] = {}
						for r = 1, gemSize do
							local i = (c - 1) * gemSize + r
							local k = tonumber(string.sub(board, i, i))
							local s = specials and names[tonumber(string.sub(specials, i, i))]
							gemSpecial[c][r] = s
							if k == 0 and s == "cube" then gemBoard[c][r] = 0 else gemBoard[c][r] = gemIcons[k] and k or nil end
							if not gemBoard[c][r] or (s == "cube" and k ~= 0) then board = nil end
						end
					end
					if board and GemFindMatches() == 0 and GemHasMove() then
						gemScore, gemCombo, gemCursorC, gemCursorR, gemPickC, gemPickR = tonumber(score), 0, 1, 1, nil, nil
						gemBestAtStart, gemNewBest = tonumber(best), false
						gemRecordDone = gemBestAtStart > 0 and gemScore > gemBestAtStart
						gems.dpadActive = false
						gems.level, gems.levelGems = math.max(1, tonumber(level) or 1), tonumber(levelGems) or 0
						gems.hints = math.min(3, tonumber(hints) or 3)
						gems:SetLevelColors(gems.level)
						GemMessage()
						GemShowAll()
						gemState = "play" -- Stays hidden until the game is shown
					end
				end
			end

			-- Function to get the game to save when the UI is reloaded or you log out (empty if there's no game to carry on:
			-- none started, a game that was never loaded this session is kept). While gems are moving
			-- (including a game hidden or switched off in the middle of a move), the game as it was before that move is saved.
			LeaMapsLC.GemSaveText = function()
				if not gems then return LeaMapsLC["GemGame"] or "" end
				if gemState == "busy" then return gemX.snapshot or "" end
				if gemState ~= "play" then return "" end
				local digits = {}
				for c = 1, gemSize do
					for r = 1, gemSize do digits[#digits + 1] = gemBoard[c][r] end
				end
				local specials, codes = {}, {flame = 1, star = 2, cube = 3}
				for c = 1, gemSize do
					for r = 1, gemSize do specials[#specials + 1] = codes[gemSpecial[c][r]] or 0 end
				end
				return table.concat(digits) .. ":" .. gemScore .. ":" .. gemBestAtStart .. ":" .. (gems:IsShown() and "1" or "0") .. ":" .. gems.level .. ":" .. gems.levelGems .. ":" .. gems.hints .. ":" .. table.concat(specials)
			end

			-- Functions for the console: its buttons, the power switch (music), the gem pictures (for the theme preview), and
			-- making the board when the console is first made
			gemApi.Start, gemApi.Reset, gemApi.Dpad, gemApi.ButtonA, gemApi.Music = GemStart, GemReset, GemDpad, GemButtonA, GemMusic
			gemApi.icons = gemIcons
			gemApi.CreateBoard = function()
				if not gems then CreateGems() end
			end

			-- Function to tell the game when the console is shown or hidden (the help pages are for the console or for the
			-- game menu, and the game isn't hidden when the theme changes, as it can be played without the console)
			gemApi.SetConsole = function(show)
				show = show and true or false
				if gemX.console == show then return end
				gemX.console = show
				if gems and gems.help:IsShown() then gems.help:Hide(); gems.help:Show() end
			end

			-- Functions for the Gemfall map button on the map (Show Gemfall button): show or hide the game (the same as the gemfall
			-- button: the board is made the first time it's needed, and it carries on with the same game and best score),
			-- and check if the game is showing (for the button's glow)
			LeaMapsLC.GemToggle = function()
				if not gems then CreateGems() end
				GemStart()
			end
			LeaMapsLC.IsGameShown = function()
				return gems and gems:IsShown() and not gems.fadeOut:IsPlaying() or false
			end
			-- Function to hide the game (the Gemfall map button while the game is showing, the same as Close game)
			LeaMapsLC.GemHide = function()
				if gems and gems:IsShown() and not gems.fadeOut:IsPlaying() then
					PlayPowerSound(567481) -- iuiinterfacebuttona
					gems.fadeOut:Play()
				end
			end

		end

		----------------------------------------------------------------------
		-- Simple map frame
		----------------------------------------------------------------------

		-- Map theme (simple map frame only, ApplyMapTheme is set when the simple map frame is created)
		-- mapTheme holds the parts the theme colors (title bar, buttons, menus, lists, coordinates background)
		local ApplyMapTheme, mapTheme = nil, {}

		if LeaMapsLC["SimpleMapFrame"] == "On" and not LeaLockList["SimpleMapFrame"] then

			-- Function to check if a frame can be changed (protected frames cannot be changed during combat)
			local function CanChange(frame)
				return not InCombatLockdown() or not frame:IsProtected()
			end

			-- Function to hide a frame or texture permanently
			local function HideFrame(frame)
				frame:SetAlpha(0)
				if frame:IsObjectType("Frame") then
					if CanChange(frame) then
						frame:Hide()
						frame:EnableMouse(false)
					end
					frame:HookScript("OnShow", function()
						if CanChange(frame) then frame:Hide() else frame:SetAlpha(0) end
					end)
				end
			end

			----------------------------------------------------------------------
			-- Hide map elements
			----------------------------------------------------------------------

			-- Hide border, portrait, title and maximise button (but not close button)
			for i, v in pairs({WorldMapFrame.BorderFrame:GetRegions()}) do
				HideFrame(v)
			end
			for i, v in pairs({WorldMapFrame.BorderFrame:GetChildren()}) do
				if v ~= WorldMapFrame.BorderFrame.CloseButton and v ~= WorldMapFrame.BorderFrame.MaximizeMinimizeFrame then
					HideFrame(v)
				end
			end

			-- Hide border background (the game moves it from the border frame to the map frame)
			HideFrame(WorldMapFrame.BorderFrame.Bg)

			-- Hide navigation bar
			HideFrame(WorldMapFrame.NavBar)

			----------------------------------------------------------------------
			-- Create map frame
			----------------------------------------------------------------------

			-- (the map's frame level can be secret in the new patch, level 1 is used then, like the Gemfall code)
			local frameLevel = WorldMapFrame:GetFrameLevel()
			if issecretvalue and issecretvalue(frameLevel) then frameLevel = 1 end

			-- Create border (covers the map and the quest log when it's shown)
			local borderFrame = CreateFrame("Frame", nil, WorldMapFrame, "BackdropTemplate")
			borderFrame:SetFrameLevel(frameLevel)
			borderFrame.placed = {} -- What the border and footer were last placed for (see SetPixelEdges)

			-- Level the title bar, its buttons and the theme screens go above
			frameLevel = math.min(frameLevel + 2000, 9000)
			borderFrame:SetBackdrop({bgFile = "Interface\\Buttons\\WHITE8X8"})
			borderFrame:SetBackdropColor(0, 0, 0, 0.9)

			-- Create black edge with a soft drop shadow around the border (sized in whole screen pixels in SetPixelEdges)
			-- (the shadow layers stack so the shadow fades out naturally from the edge)
			local edgeTextures = {}
			for i = 1, 5 do
				local tex = borderFrame:CreateTexture(nil, "BACKGROUND", nil, -8 + i)
				tex:SetTexture("Interface\\Buttons\\WHITE8X8")
				if i == 5 then tex:SetVertexColor(0, 0, 0, 1) else tex:SetVertexColor(0, 0, 0, 0.12) end
				edgeTextures[i] = tex
			end

			-- Create title bar (uses the space left by the navigation bar)
			local titleFrame = CreateFrame("Frame", nil, WorldMapFrame)
			titleFrame:SetFrameStrata("HIGH")
			titleFrame:SetFrameLevel(frameLevel)
			titleFrame:SetHeight(22)

			-- Assign file level scope to title bar (needed for Unlock map frame)
			LeaMapsCB["MapTitleFrame"] = titleFrame

			local titleTexture = titleFrame:CreateTexture(nil, "BACKGROUND")
			titleTexture:SetAllPoints()
			titleTexture:SetTexture("Interface\\Buttons\\WHITE8X8") -- Colors are set by the map theme
			mapTheme.titleBar = titleFrame
			mapTheme.titleTexture = titleTexture

			-- Create frame for title bar text
			local titleTextFrame = CreateFrame("Frame", nil, titleFrame)
			titleTextFrame:SetAllPoints()
			titleTextFrame:SetFrameLevel(frameLevel + 2)

			-- Create map title (centered over the map, positioned in the layout function)
			local titleText = titleTextFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
			titleText:SetPoint("CENTER")
			titleText:SetWordWrap(false)

			-- Assign file level scope to map title (needed for Show zone menus)
			LeaMapsCB["MapTitleText"] = titleText

			-- Create quest count
			local questCount = titleTextFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
			questCount:SetPoint("LEFT", 8, 0)

			-- Assign file level scope to quest count (needed for Show zone menus)
			LeaMapsCB["MapQuestCount"] = questCount

			----------------------------------------------------------------------
			-- Title bar buttons
			----------------------------------------------------------------------

			-- Set button sizes to fit the title bar
			WorldMapFrame.BorderFrame.CloseButton:SetSize(20, 20)
			WorldMapFrame.BorderFrame.MaximizeMinimizeFrame:SetSize(20, 20)

			-- Function to replace button art with a white icon (the button still works as normal)
			-- The icon and hover box colors are set by the map theme (the icon turns white on hover)
			mapTheme.buttons = {}
			local function SetButtonIcon(button, file, left, right, top, bottom)
				for i, v in pairs({button:GetNormalTexture(), button:GetPushedTexture(), button:GetHighlightTexture(), button:GetDisabledTexture()}) do
					v:SetAlpha(0)
				end
				-- Hover background
				local box = button:CreateTexture(nil, "BACKGROUND")
				box:SetAllPoints()
				box:SetTexture("Interface\\Buttons\\WHITE8X8")
				box:Hide()
				-- Icon
				local icon = button:CreateTexture(nil, "OVERLAY")
				icon:SetTexture("Interface\\AddOns\\Leatrix_Maps\\" .. file)
				if left then icon:SetTexCoord(left, right, top, bottom) end
				icon:SetAllPoints()
				local entry = {box = box, icon = icon, color = {0.8, 0.8, 0.8}}
				icon:SetVertexColor(unpack(entry.color))
				mapTheme.buttons[#mapTheme.buttons + 1] = entry
				button:HookScript("OnEnter", function()
					box:Show()
					icon:SetVertexColor(1, 1, 1)
				end)
				button:HookScript("OnLeave", function()
					box:Hide()
					icon:SetVertexColor(unpack(entry.color))
				end)
			end

			-- Set button icons (the close cross, maximise and restore icons are in Leatrix_Maps.blp)
			SetButtonIcon(WorldMapFrame.BorderFrame.CloseButton, "Leatrix_Maps.blp", 0, 0.125, 0.25, 0.5)
			SetButtonIcon(WorldMapFrame.BorderFrame.MaximizeMinimizeFrame.MaximizeButton, "Leatrix_Maps.blp", 0.25, 0.5, 0.5, 1)
			SetButtonIcon(WorldMapFrame.BorderFrame.MaximizeMinimizeFrame.MinimizeButton, "Leatrix_Maps.blp", 0.5, 0.75, 0.5, 1)

			-- Restyle quest search box to match the title bar (flat dark box filling the gap between the gold lines)
			local searchBox = QuestScrollFrame.SearchBox
			if searchBox then

				-- Hide the default rounded box art (alpha is never changed by Blizzard)
				for i, key in pairs({"Left", "Middle", "Mid", "Right"}) do
					if searchBox[key] then searchBox[key]:SetAlpha(0) end
				end

				-- Background (fills the title bar gap without covering the gold lines)
				local searchBg = searchBox:CreateTexture(nil, "BACKGROUND")
				searchBg:SetPoint("TOPLEFT", -4, -1)
				searchBg:SetPoint("BOTTOMRIGHT", 0, 0)

				-- Set background color (slightly lighter while typing, colors are set by the map theme)
				local function SetSearchBg(focused)
					local color = focused and mapTheme.searchFocused or mapTheme.searchNormal
					if color then
						searchBg:SetColorTexture(color[1], color[2], color[3], color[4] or 1)
					elseif focused then
						searchBg:SetColorTexture(0.19, 0.18, 0.17, 1)
					else
						searchBg:SetColorTexture(0.13, 0.12, 0.11, 1)
					end
				end
				SetSearchBg(false)
				searchBox:HookScript("OnEditFocusGained", function() SetSearchBg(true) end)
				searchBox:HookScript("OnEditFocusLost", function() SetSearchBg(false) end)
				mapTheme.SetSearchBg = function() SetSearchBg(searchBox:HasFocus()) end

			end

			----------------------------------------------------------------------
			-- Map title bar and quest count
			----------------------------------------------------------------------

			-- Function to set map title
			local function SetMapTitle()
				local mapID = WorldMapFrame.mapID
				if mapID then
					local mapInfo = C_Map.GetMapInfo(mapID)
					if mapInfo then
						titleText:SetText(mapInfo.name)
					end
				end
			end

			-- Set map title when map is changed
			hooksecurefunc(WorldMapFrame, "OnMapChanged", SetMapTitle)

			-- Function to set quest count (the text is only changed when the count does, the quest log updates often)
			local shownQuests, shownMax
			local function SetQuestCount()
				local numQuests = 0
				for i = 1, C_QuestLog.GetNumQuestLogEntries() do
					local info = C_QuestLog.GetInfo(i)
					if info and not info.isHeader and not info.isHidden and not info.isTask and not info.isBounty then
						numQuests = numQuests + 1
					end
				end
				local maxQuests = C_QuestLog.GetMaxNumQuestsCanAccept()
				if numQuests == shownQuests and maxQuests == shownMax then return end
				shownQuests, shownMax = numQuests, maxQuests
				if numQuests > maxQuests then
					questCount:SetFormattedText("%s%d|r/%d", RED_FONT_COLOR_CODE, numQuests, maxQuests)
				else
					questCount:SetFormattedText("%s%d|r/%d", "|cffffffff", numQuests, maxQuests)
				end
			end

			----------------------------------------------------------------------
			-- Map frame layout
			----------------------------------------------------------------------

			local detailsHeight, detailsScrollHeight

			-- Function to set the border and its edge in whole screen pixels (so the edge is the same width all the way
			-- round at any map scale or UI scale). The border is 1 pixel bigger than the map, then 1 pixel of black edge
			-- and 4 pixels of shadow.
			-- (protected frames, secret sizes and the clickable area are skipped in combat, so if the layout or the edge is set
			-- in combat, the layout is done again after combat, see mapEvents)
			local edgeQuestWidth, layoutInCombat = 0
			local function SetPixelEdges()
				if InCombatLockdown() then layoutInCombat = true end
				local scale = borderFrame:GetEffectiveScale()
				if issecretvalue and issecretvalue(scale) then return end -- Frame scales can be secret in combat
				local px = PixelUtil and PixelUtil.GetNearestPixelSize(1, scale, 1) or 1
				local footer = mapTheme.footerFrame
				local maximized = footer and WorldMapFrame:IsMaximized() or false
				local gap = 0
				if maximized then
					-- (the footer stops short of the quest log toggle button in the bottom right corner of the maximised map so
					-- the button can be seen and clicked, the button is only looked at, never changed)
					local toggle = WorldMapFrame.SidePanelToggle
					if not toggle then
						for void, frame in ipairs(WorldMapFrame.overlayFrames or {}) do
							if frame.OpenButton and frame.CloseButton then toggle = frame break end
						end
					end
					if toggle and toggle:IsShown() then
						local width = toggle:GetWidth()
						gap = (width and not (issecretvalue and issecretvalue(width)) and width or 32) + 4
					end
				end
				-- The border and footer are frames of our own anchored to the map, so they're only placed again when something
				-- they depend on changes (the game's coordinates are placed in the footer every time, as they're the game's)
				local placed = borderFrame.placed
				if placed.px ~= px or placed.footer ~= footer or placed.maximized ~= maximized or placed.gap ~= gap or placed.questWidth ~= edgeQuestWidth then
					placed.px, placed.footer, placed.maximized, placed.gap, placed.questWidth = px, footer, maximized, gap, edgeQuestWidth
					borderFrame:ClearAllPoints()
					borderFrame:SetPoint("TOPLEFT", titleFrame, "TOPLEFT", -px, px)
					if maximized then
						-- Maximised map fills the screen so the coordinates footer goes inside the bottom of the map
						footer:ClearAllPoints()
						footer:SetPoint("BOTTOMLEFT", WorldMapFrame.ScrollContainer, "BOTTOMLEFT", 0, 0)
						footer:SetPoint("BOTTOMRIGHT", WorldMapFrame.ScrollContainer, "BOTTOMRIGHT", -gap, 0)
						borderFrame:SetPoint("BOTTOMRIGHT", WorldMapFrame.ScrollContainer, "BOTTOMRIGHT", edgeQuestWidth + px, -px)
					elseif footer then
						-- Coordinates footer under the map and quest log (the border goes round it)
						footer:ClearAllPoints()
						footer:SetPoint("TOPLEFT", WorldMapFrame.ScrollContainer, "BOTTOMLEFT", 0, 0)
						footer:SetPoint("TOPRIGHT", WorldMapFrame.ScrollContainer, "BOTTOMRIGHT", edgeQuestWidth, 0)
						borderFrame:SetPoint("BOTTOMRIGHT", footer, "BOTTOMRIGHT", px, -px)
					else
						borderFrame:SetPoint("BOTTOMRIGHT", WorldMapFrame.ScrollContainer, "BOTTOMRIGHT", edgeQuestWidth + px, -px)
					end
				end
				if footer then mapTheme.PlaceCoords(maximized) end
				-- (the edge is anchored to the border, so it's only placed again when the pixel size or the casing changes)
				local pads = mapTheme.pads -- Casing round the border (Retro TV and Handheld themes), left, right, top and bottom
				if edgeTextures.px ~= px or edgeTextures.pads ~= pads then
					edgeTextures.px, edgeTextures.pads = px, pads
					local pl, pr, pt, pb = 0, 0, 0, 0
					if pads then pl, pr, pt, pb = pads[1], pads[2], pads[3], pads[4] end
					for i = 1, #edgeTextures do
						local out = (i == 5 and 1 or 6 - i) * px -- Edge 1 pixel out, shadow 2 to 5 pixels out
						local tex = edgeTextures[i]
						tex:ClearAllPoints()
						tex:SetPoint("TOPLEFT", borderFrame, "TOPLEFT", -out - pl, out + pt)
						tex:SetPoint("BOTTOMRIGHT", borderFrame, "BOTTOMRIGHT", out + pr, -out - pb)
					end
				end
				-- Glass theme rim is 1 screen pixel wide
				if mapTheme.SizeGlassRim then mapTheme.SizeGlassRim(px) end
				-- Clickable area for themes with a casing
				if LeaMapsLC.SetCasingHitRect then LeaMapsLC.SetCasingHitRect() end
			end

			-- Map frame clickable area for themes with a casing (Retro TV and Handheld), and for every theme while Unlock map
			-- frame is on. The casing is outside the map frame, so while one of those themes is used the clickable area is made
			-- to match the border plus the casing (plus the Unlock map frame grab area while that option is on), so clicking
			-- the casing doesn't click the game world. While Unlock map frame is on, the clickable area is the visible border
			-- plus the grab area (the map frame itself goes well above the title bar, so using the map frame would leave a
			-- strip above the title bar that can't be seen but takes clicks). Other themes keep the normal clickable area
			-- (Unlock map frame sets it, or it's put back to what it was). It's not changed while the map frame can't be
			-- changed (in combat when it's protected), it's set again when combat ends. It's set now and once more on the
			-- next frame, after the game has finished laying out the map.
			local casingHitSet, casingHitQueued, casingHitSaved
			local function SetCasingHitRectNow()
				local pads = mapTheme.pads
				if not pads and not (LeaMapsLC["UnlockMap"] == "On" and LeaMapsLC.RestoreMapHitRect) then
					-- Not a casing theme, put the normal clickable area back if a casing theme changed it
					if casingHitSet and LeaMapsLC:CanChangeMap() then
						casingHitSet = nil
						if LeaMapsLC.RestoreMapHitRect then
							LeaMapsLC.RestoreMapHitRect()
						elseif casingHitSaved then
							WorldMapFrame:SetHitRectInsets(casingHitSaved[1], casingHitSaved[2], casingHitSaved[3], casingHitSaved[4])
						else
							WorldMapFrame:SetHitRectInsets(0, 0, 0, 0)
						end
					end
					return
				end
				if not LeaMapsLC:CanChangeMap() then return end
				local mL, mR, mT, mB = WorldMapFrame:GetLeft(), WorldMapFrame:GetRight(), WorldMapFrame:GetTop(), WorldMapFrame:GetBottom()
				local bL, bR, bT, bB = borderFrame:GetLeft(), borderFrame:GetRight(), borderFrame:GetTop(), borderFrame:GetBottom()
				if not (mL and mR and mT and mB and bL and bR and bT and bB) then return end
				if issecretvalue and (issecretvalue(mL) or issecretvalue(mR) or issecretvalue(mT) or issecretvalue(mB)
				or issecretvalue(bL) or issecretvalue(bR) or issecretvalue(bT) or issecretvalue(bB)) then
					return -- Can be secret in combat
				end
				-- Keep the clickable area from before the first change (used to put it back if Unlock map frame is off)
				if not casingHitSaved and not LeaMapsLC.RestoreMapHitRect then
					local l, r, t, b = WorldMapFrame:GetHitRectInsets()
					if l and not (issecretvalue and (issecretvalue(l) or issecretvalue(r) or issecretvalue(t) or issecretvalue(b))) then
						casingHitSaved = {l, r, t, b}
					end
				end
				local grab = LeaMapsLC["UnlockMap"] == "On" and 10 or 0
				local pl, pr, pt, pb = 0, 0, 0, 0
				if pads then pl, pr, pt, pb = pads[1], pads[2], pads[3], pads[4] end
				WorldMapFrame:SetHitRectInsets(bL - mL - grab - pl, mR - bR - grab - pr, mT - bT - grab - pt, bB - mB - grab - pb)
				casingHitSet = true
			end
			local function CasingHitQueued()
				casingHitQueued = nil
				SetCasingHitRectNow()
			end
			LeaMapsLC.SetCasingHitRect = function()
				SetCasingHitRectNow()
				if not casingHitQueued then
					casingHitQueued = true
					C_Timer.After(0, CasingHitQueued)
				end
			end
			-- Set it again when combat ends (in case it couldn't be changed during combat)
			LeaMapsLC:AddMapLock(function(lock)
				if not lock then LeaMapsLC.SetCasingHitRect() end
			end)

			-- Make an edge function available to code that changes the map scale. It sets the edge now and once more on
			-- the next frame, after the game has finished laying out the scaled map. Only one next-frame pass is queued
			-- at a time. Nothing is done while the map is closed, as the edge is set by the layout when the map is shown.
			local edgeQueued
			local function EdgeQueued()
				edgeQueued = nil
				if WorldMapFrame:IsShown() then SetPixelEdges() end
			end
			LeaMapsLC.RefreshMapLines = function()
				if not WorldMapFrame:IsShown() then return end
				SetPixelEdges()
				if not edgeQueued then
					edgeQueued = true
					C_Timer.After(0, EdgeQueued)
				end
			end

			-- Update the edge when the UI scale or resolution changes
			local edgeEvents = CreateFrame("Frame")
			edgeEvents:RegisterEvent("UI_SCALE_CHANGED")
			edgeEvents:RegisterEvent("DISPLAY_SIZE_CHANGED")
			edgeEvents:SetScript("OnEvent", function()
				LeaMapsLC.RefreshMapLines() -- (it does nothing while the map is closed, it's done when the map is shown)
			end)

			-- Function to set map frame layout
			local maxChildren -- Maximise button's children
			local function SetFrameLayout()

				-- Get quest log width (if it's shown)
				local questWidth = 0
				if QuestMapFrame:IsShown() then questWidth = WorldMapFrame.questLogWidth end

				-- Set title bar and border to cover the map and quest log, and center the map title over the map (the quest log
				-- part of the title bar is used by the search box). They're frames of our own, so they're only placed again when
				-- the quest log width changes.
				if titleFrame.questWidth ~= questWidth then
					titleFrame.questWidth = questWidth
					titleFrame:ClearAllPoints()
					titleFrame:SetPoint("BOTTOMLEFT", WorldMapFrame.ScrollContainer, "TOPLEFT", 0, 0)
					titleFrame:SetPoint("BOTTOMRIGHT", WorldMapFrame.ScrollContainer, "TOPRIGHT", questWidth, 0)
					titleText:ClearAllPoints()
					titleText:SetPoint("CENTER", titleFrame, "CENTER", -questWidth / 2, 0)
				end
				edgeQuestWidth = questWidth
				SetPixelEdges()

				-- Move filter button inside the map (it's anchored to the navigation bar which is hidden)
				local filterButton = WorldMapFrame.WorldMapTrackingOptionsButton
				if filterButton and CanChange(filterButton) then
					filterButton:ClearAllPoints()
					filterButton:SetPoint("TOPRIGHT", WorldMapFrame.ScrollContainer, "TOPRIGHT", -4, -2)
				end

				-- Move close button to the right of the title bar
				local closeButton = WorldMapFrame.BorderFrame.CloseButton
				if CanChange(closeButton) then
					closeButton:ClearAllPoints()
					closeButton:SetPoint("RIGHT", titleFrame, "RIGHT", -2, 0)
					closeButton:SetFrameLevel(frameLevel + 5)
				end

				-- Show maximise button in the title bar (it's anchored to the left of the close button)
				local maxButton = WorldMapFrame.BorderFrame.MaximizeMinimizeFrame
				if CanChange(maxButton) then
					maxButton:ClearAllPoints()
					maxButton:SetPoint("RIGHT", closeButton, "LEFT", -2, 0)
					maxButton:SetFrameLevel(frameLevel + 6)
					maxChildren = maxChildren or {maxButton:GetChildren()} -- (the button's children don't change, so they're only listed once)
					for i = 1, #maxChildren do
						maxChildren[i]:SetFrameLevel(frameLevel + 7)
					end
				end

				if QuestMapFrame:IsShown() and CanChange(QuestScrollFrame) then

					-- Move quest list under the title bar (so it's the same height as the map)
					QuestScrollFrame:ClearAllPoints()
					QuestScrollFrame:SetPoint("TOPLEFT", QuestScrollFrame:GetParent(), "TOPLEFT", 0, -50)
					QuestScrollFrame:SetPoint("BOTTOMRIGHT", QuestScrollFrame:GetParent(), "BOTTOMRIGHT", 0, 0)

					-- Move map legend and events under the title bar too (the same as the quest list, their own title then sits
					-- behind the title bar instead of poking out above the map frame)
					local contents = QuestMapFrame.ContentsAnchor
					if contents then
						for void, frame in ipairs({QuestMapFrame.MapLegend, QuestMapFrame.EventsFrame}) do
							if frame and CanChange(frame) then
								frame:ClearAllPoints()
								frame:SetPoint("TOPLEFT", contents, "TOPLEFT", 0, -50)
								frame:SetPoint("BOTTOMRIGHT", contents, "BOTTOMRIGHT", -22, 0)
							end
						end
					end

					-- Move quest details under the title bar and shorten it so the bottom stays in place
					local detailsFrame = QuestMapFrame.DetailsFrame
					if CanChange(detailsFrame) and CanChange(detailsFrame.ScrollFrame) then
						if not detailsHeight then
							-- Frame sizes can be secret in combat (they are not stored then and are read again next time)
							local height, scrollHeight = detailsFrame:GetHeight(), detailsFrame.ScrollFrame:GetHeight()
							if not (issecretvalue and (issecretvalue(height) or issecretvalue(scrollHeight))) then
								detailsHeight, detailsScrollHeight = height, scrollHeight
							end
						end
						if detailsHeight then
							detailsFrame:ClearAllPoints()
							detailsFrame:SetPoint("TOPRIGHT", detailsFrame:GetParent(), "TOPRIGHT", 0, -47)
							detailsFrame:SetHeight(detailsHeight - 46)
							detailsFrame.ScrollFrame:SetHeight(detailsScrollHeight - 46)
							detailsFrame.Bg:SetPoint("BOTTOMLEFT", detailsFrame, "BOTTOMLEFT", 0, 0)
							detailsFrame.Bg:SetPoint("BOTTOMRIGHT", detailsFrame, "BOTTOMRIGHT", 0, 0)
						end
					end

					-- Move quest settings button to the left of the close button
					local settingsButton = QuestScrollFrame.SettingsDropdown
					if CanChange(settingsButton) and CanChange(maxButton) then
						settingsButton:ClearAllPoints()
						settingsButton:SetPoint("RIGHT", maxButton, "LEFT", -2, 0)
						settingsButton:SetFrameLevel(frameLevel + 5)
					end

					-- Move quest search box into the title bar (from the left of the quest log to the settings button)
					local searchBox = QuestScrollFrame.SearchBox
					if searchBox and CanChange(searchBox) and CanChange(settingsButton) then
						searchBox:ClearAllPoints()
						searchBox:SetPoint("LEFT", titleFrame, "RIGHT", -questWidth + 10, 1)
						searchBox:SetPoint("RIGHT", settingsButton, "LEFT", -6, 1)
						searchBox:SetHeight(17)
						searchBox:SetFrameLevel(frameLevel + 5)
					end

				end

			end

			-- Set map frame layout when map is shown, quest log is toggled and on startup
			WorldMapFrame:HookScript("OnShow", function()
				SetQuestCount()
				SetFrameLayout()
			end)
			hooksecurefunc(WorldMapFrame, "OnFrameSizeChanged", SetFrameLayout)
			QuestMapFrame:HookScript("OnShow", SetFrameLayout)
			QuestMapFrame:HookScript("OnHide", SetFrameLayout)
			SetFrameLayout()
			SetQuestCount()

			-- Set quest count when quest log is updated and set map after combat (the count is also set when the map
			-- is shown, so it's only updated here while the map is open)
			local mapEvents = CreateFrame("Frame")
			mapEvents:RegisterEvent("QUEST_LOG_UPDATE")
			mapEvents:RegisterEvent("PLAYER_REGEN_ENABLED")
			-- (the quest log update event often comes several times at once, so the count is updated once, on the next frame)
			mapEvents.CountQueued = function()
				mapEvents.countQueued = nil
				if WorldMapFrame:IsShown() then SetQuestCount() end
			end
			mapEvents:SetScript("OnEvent", function(self, event)
				if event == "QUEST_LOG_UPDATE" then
					if WorldMapFrame:IsShown() and not self.countQueued then
						self.countQueued = true
						C_Timer.After(0, self.CountQueued)
					end
				elseif event == "PLAYER_REGEN_ENABLED" and layoutInCombat then
					layoutInCombat = nil
					if WorldMapFrame:IsShown() then SetFrameLayout() end -- (it's done when the map is shown otherwise)
				end
			end)

			----------------------------------------------------------------------
			-- Map theme
			----------------------------------------------------------------------

			-- Map themes (the theme colors the title bar and coordinates background, the edge is black). The accent color is
			-- used for the title bar buttons and zone lists, the hover color for the zone menus.
			-- Themes with a base color (color = {r, g, b}) all use the same recipe as Class color: a dark wash of the color on
			-- the title bar and the color itself for the accents, so they look like a matching set.
			-- Theme numbers are saved, so new themes are added at the end (the dropdown sets the order they are listed in).
			local mapThemes = {
				-- 1: Classic (neutral black with a muted gold accent)
				{bgBottom = {0.04, 0.04, 0.04}, bgTop = {0.09, 0.09, 0.09}, accent = {0.45, 0.37, 0.20}, hover = {1, 1, 1, 0.12}},
				-- 2: Warm (dark brown with a bronze accent)
				{bgBottom = {0.06, 0.04, 0.02}, bgTop = {0.12, 0.08, 0.045}, accent = {0.55, 0.42, 0.22}, hover = {1, 0.85, 0.6, 0.14}},
				-- 3: Charcoal (cool slate)
				{bgBottom = {0.05, 0.05, 0.06}, bgTop = {0.13, 0.13, 0.15}, accent = {0.32, 0.36, 0.42}, hover = {0.75, 0.85, 1, 0.14}},
				-- 4: Class color (base color is the player's class color, filled in when the theme is applied)
				{classColor = true},
				-- 5: Pink
				{color = {1, 0.35, 0.70}},
				-- 6: Alliance
				{color = {0.25, 0.50, 1}},
				-- 7: Horde
				{color = {0.90, 0.15, 0.10}},
				-- 8: Purple
				{color = {0.60, 0.30, 1}},
				-- 9: Teal
				{color = {0.10, 0.80, 0.75}},
				-- 10: Green
				{color = {0.30, 0.85, 0.25}},
				-- 11: Rainbow (dark rainbow from left to right, violet accent to match the right-hand end)
				{rainbow = true, bgBottom = {0.04, 0.04, 0.04}, bgTop = {0.09, 0.09, 0.09}, accent = {0.65, 0.40, 1}, hover = {1, 1, 1, 0.15}},
				-- Themes 13 to 15 have the same numbers as in the other game versions (12 is a theme those versions have).
				-- 13: Glass (see-through frosted title bar and coordinates background with a bright rim and a light reflection,
				-- the game world shows through behind them, the map itself stays solid). bgBottom and bgTop have an alpha
				-- value, icon and box are the title bar button colors, list is the zone list and dungeon level menu colors
				-- (background, border and background alpha), search is the quest search box colors (normal and typing).
				[13] = {glass = true, bgBottom = {0.10, 0.12, 0.16, 0.50}, bgTop = {0.32, 0.37, 0.45, 0.40},
				accent = {0.85, 0.90, 1}, hover = {1, 1, 1, 0.18}, icon = {0.90, 0.94, 1}, box = {1, 1, 1, 0.22},
				list = {0.08, 0.10, 0.14, 0.75, 0.82, 0.92, 0.82}, search = {{0, 0, 0, 0.35}, {0, 0, 0, 0.55}}},
				-- 14: Handheld (the map is the screen of a chunky games handheld held sideways: a rounded charcoal black plastic
				-- body, a dark screen surround with a red power light, a D-pad on the left, round buttons and speaker holes
				-- on the right). pads is the body size on the left, right, top and bottom.
				[14] = {handheld = true, pads = {96, 96, 18, 30}, bgBottom = {0.07, 0.07, 0.09}, bgTop = {0.12, 0.115, 0.15}, accent = {0.80, 0.45, 0.70}, hover = {0.90, 0.55, 0.80, 0.20}, icon = {0.88, 0.85, 0.94},
				list = {0.12, 0.11, 0.15, 0.62, 0.58, 0.72, 0.97}},
				-- 15: Retro TV (the map is the screen of an old wooden TV: a wood casing with a dark bezel, a side panel with
				-- two knobs, a speaker grille and a power light, and scanlines, a dark vignette and a glass glare on the
				-- screen). pads is the casing size on the left, right, top and bottom.
				[15] = {tv = true, pads = {12, 62, 12, 16}, bgBottom = {0.04, 0.04, 0.04}, bgTop = {0.08, 0.08, 0.08}, accent = {0.80, 0.62, 0.30}, hover = {1, 0.85, 0.55, 0.15},
				list = {0.16, 0.10, 0.05, 0.80, 0.62, 0.30, 0.97}},
			}

			-- Rainbow colors (left to right) and how dark they are drawn so the text stays readable
			local rainbowColors = {{1, 0.15, 0.15}, {1, 0.55, 0.10}, {1, 0.90, 0.15}, {0.25, 0.90, 0.30}, {0.20, 0.50, 1}, {0.65, 0.35, 1}}
			local rainbowShade = 0.30

			-- Function to get the rainbow for a bar (created the first time the rainbow theme is used)
			-- (inset keeps the rainbow inside a border, such as the zone list's 1 pixel border)
			local function GetRainbow(bar, inset)
				if bar.leaRainbow then return bar.leaRainbow end
				inset = inset or 0
				local rainbow = {}
				local count = #rainbowColors - 1
				for i = 1, count do
					local seg = bar:CreateTexture(nil, "BACKGROUND", nil, 1)
					seg:SetTexture("Interface\\Buttons\\WHITE8X8")
					local c1, c2 = rainbowColors[i], rainbowColors[i + 1]
					seg:SetGradient("HORIZONTAL", CreateColor(c1[1] * rainbowShade, c1[2] * rainbowShade, c1[3] * rainbowShade, 1), CreateColor(c2[1] * rainbowShade, c2[2] * rainbowShade, c2[3] * rainbowShade, 1))
					if i == 1 then
						seg:SetPoint("TOPLEFT", inset, -inset); seg:SetPoint("BOTTOMLEFT", inset, inset)
					else
						seg:SetPoint("TOPLEFT", rainbow[i - 1], "TOPRIGHT"); seg:SetPoint("BOTTOMLEFT", rainbow[i - 1], "BOTTOMRIGHT")
					end
					if i == count then
						seg:SetPoint("TOPRIGHT", -inset, -inset); seg:SetPoint("BOTTOMRIGHT", -inset, inset)
					end
					rainbow[i] = seg
				end
				-- Shade the bottom of the bar like the other themes
				local shade = bar:CreateTexture(nil, "BACKGROUND", nil, 2)
				shade:SetPoint("TOPLEFT", inset, -inset); shade:SetPoint("BOTTOMRIGHT", -inset, inset)
				shade:SetTexture("Interface\\Buttons\\WHITE8X8")
				shade:SetGradient("VERTICAL", CreateColor(0, 0, 0, 0.45), CreateColor(0, 0, 0, 0))
				rainbow.shade = shade
				-- Keep the segments evenly spaced when the bar changes size (the last one fills the rest)
				local function SetWidths()
					local barWidth = bar:GetWidth()
					if issecretvalue and issecretvalue(barWidth) then return end -- Frame sizes can be secret in combat
					local width = (barWidth - inset * 2) / count
					for i = 1, count - 1 do rainbow[i]:SetWidth(width) end
				end
				bar:HookScript("OnSizeChanged", SetWidths)
				SetWidths()
				bar.leaRainbow = rainbow
				return rainbow
			end

			-- Function to get the rainbow color for a list row (rows run through the rainbow from top to bottom)
			local function RainbowRowColor(index, count)
				local pos = count > 1 and (index - 1) / (count - 1) * (#rainbowColors - 1) or 0
				local i = math.min(math.floor(pos) + 1, #rainbowColors - 1)
				local f = pos - (i - 1)
				local c1, c2 = rainbowColors[i], rainbowColors[i + 1]
				return c1[1] + (c2[1] - c1[1]) * f, c1[2] + (c2[2] - c1[2]) * f, c1[3] + (c2[3] - c1[3]) * f
			end

			-- Function to show or hide the rainbow on a bar
			local function SetRainbow(bar, show, inset)
				show = show and true or false
				if not show and not bar.leaRainbow then return end
				local rainbow = GetRainbow(bar, inset)
				if rainbow.shown == show then return end -- (only shown or hidden when that changes)
				rainbow.shown = show
				for i = 1, #rainbow do
					if show then rainbow[i]:Show() else rainbow[i]:Hide() end
				end
				if show then rainbow.shade:Show() else rainbow.shade:Hide() end
			end

			-- Glass theme parts (a 1 pixel rim round the frame and a light reflection on the top of the title bar, created
			-- the first time the theme is used)
			local glassRim, glassSheen, glassPx = nil, nil, 1

			-- Function to set the rim to 1 screen pixel (runs from SetPixelEdges, the rim is anchored to the border so it's only
			-- placed again when the pixel size changes)
			local function SizeGlassRim(px)
				glassPx = px
				if not glassRim or glassRim.px == px then return end
				glassRim.px = px
				local top, bottom, left, right = glassRim[1], glassRim[2], glassRim[3], glassRim[4]
				top:ClearAllPoints(); top:SetPoint("TOPLEFT", borderFrame); top:SetPoint("TOPRIGHT", borderFrame); top:SetHeight(px)
				bottom:ClearAllPoints(); bottom:SetPoint("BOTTOMLEFT", borderFrame); bottom:SetPoint("BOTTOMRIGHT", borderFrame); bottom:SetHeight(px)
				left:ClearAllPoints(); left:SetPoint("TOPLEFT", borderFrame, 0, -px); left:SetPoint("BOTTOMLEFT", borderFrame, 0, px); left:SetWidth(px)
				right:ClearAllPoints(); right:SetPoint("TOPRIGHT", borderFrame, 0, -px); right:SetPoint("BOTTOMRIGHT", borderFrame, 0, px); right:SetWidth(px)
			end
			mapTheme.SizeGlassRim = SizeGlassRim

			-- Function to show or hide the Glass theme (the frame background, edge and shadow are removed so the game world
			-- shows through the see-through title bar and coordinates background)
			local function SetGlass(show)
				if show and not glassRim then
					glassRim = {}
					for i = 1, 4 do
						glassRim[i] = borderFrame:CreateTexture(nil, "BORDER")
						glassRim[i]:SetTexture("Interface\\Buttons\\WHITE8X8")
						glassRim[i]:SetVertexColor(1, 1, 1, 0.55)
					end
					SizeGlassRim(glassPx)
					glassSheen = titleFrame:CreateTexture(nil, "BACKGROUND", nil, 4)
					glassSheen:SetTexture("Interface\\Buttons\\WHITE8X8")
					glassSheen:SetPoint("TOPLEFT"); glassSheen:SetPoint("TOPRIGHT")
					glassSheen:SetHeight(11)
					glassSheen:SetGradient("VERTICAL", CreateColor(1, 1, 1, 0), CreateColor(1, 1, 1, 0.12))
				end
				if glassRim then
					for i = 1, 4 do glassRim[i]:SetShown(show) end
					glassSheen:SetShown(show)
				end
				borderFrame:SetBackdropColor(0, 0, 0, show and 0 or 0.9) -- (the edge and shadow are hidden too, see ApplyMapTheme)
			end

			-- Retro TV theme (created the first time the theme is used). The casing, bezel, knobs, grille and power light are
			-- textures on the border frame (the lowest part of the map frame, so the map and bars always draw above them).
			-- The scanlines, vignette and glare are on a frame of our own over the map (it takes no mouse clicks).
			local tvParts, tvScreen, tvScanlines = nil, nil, {}
			local tvPowerRing, tvPowerPointer, tvLight, tvGlow -- Power knob ring and pointer, power light and its glow
			local tvHoldRing, tvHoldPointer -- Vertical hold knob ring and pointer
			local tvWhite = "Interface\\Buttons\\WHITE8X8"

			-- Function to create a texture on the border frame
			local function TVTexture(layer, sublevel, r, g, b, a)
				local t = borderFrame:CreateTexture(nil, layer, nil, sublevel)
				t:SetTexture(tvWhite)
				t:SetVertexColor(r, g, b, a)
				tvParts[#tvParts + 1] = t
				return t
			end

			-- Function to make a texture round (square if the game's round mask is not in the client)
			local function MakeRound(t)
				if not borderFrame.CreateMaskTexture then return end
				local mask = borderFrame:CreateMaskTexture()
				mask:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
				mask:SetAllPoints(t)
				t:AddMaskTexture(mask)
			end

			-- Function to create a knob (dark ring, metal face, center cap and a pointer at an angle in degrees)
			local function CreateKnob(y, angle)
				local ring = TVTexture("ARTWORK", 0, 0.10, 0.07, 0.05, 1)
				ring:SetSize(36, 36)
				ring:SetPoint("CENTER", borderFrame, "TOPRIGHT", 36, y)
				MakeRound(ring)
				local face = TVTexture("ARTWORK", 1, 1, 1, 1, 1)
				face:SetSize(30, 30)
				face:SetPoint("CENTER", ring)
				face:SetGradient("VERTICAL", CreateColor(0.28, 0.26, 0.23, 1), CreateColor(0.68, 0.64, 0.57, 1))
				MakeRound(face)
				local cap = TVTexture("ARTWORK", 2, 0.20, 0.18, 0.16, 1)
				cap:SetSize(10, 10)
				cap:SetPoint("CENTER", ring)
				MakeRound(cap)
				local pointer = borderFrame:CreateLine(nil, "ARTWORK", nil, 3)
				pointer:SetThickness(2)
				pointer:SetColorTexture(0.95, 0.92, 0.85, 1)
				local rad = math.rad(angle)
				pointer:SetStartPoint("CENTER", ring, math.cos(rad) * 5, math.sin(rad) * 5)
				pointer:SetEndPoint("CENTER", ring, math.cos(rad) * 13, math.sin(rad) * 13)
				tvParts[#tvParts + 1] = pointer
				return ring, pointer
			end

			-- Function to lay out the scanlines (one line every 3 units down the screen, more are made if the map gets taller)
			local function LayoutScanlines()
				if not tvScreen or not tvScreen:IsShown() then return end
				local h = tvScreen:GetHeight()
				if not h or (issecretvalue and issecretvalue(h)) or h <= 0 then return end
				local count = math.floor(h / 3)
				if count == tvScanlines.count then return end -- (already laid out for this height)
				tvScanlines.count = count
				for i = 1, count do
					local line = tvScanlines[i]
					if not line then
						line = tvScreen:CreateTexture(nil, "ARTWORK")
						line:SetTexture(tvWhite)
						line:SetVertexColor(0, 0, 0, 0.13)
						line:SetPoint("TOPLEFT", 0, -3 * i)
						line:SetPoint("TOPRIGHT", 0, -3 * i)
						line:SetHeight(1)
						tvScanlines[i] = line
					end
					line:Show()
				end
				for i = count + 1, #tvScanlines do tvScanlines[i]:Hide() end
			end

			-- Power knob (the top knob turns the TV off and on like an old TV: turning it off squeezes the picture into a
			-- bright line, then into a dot that fades away, turning it on draws the dot out into a line that opens up into
			-- the picture). The map stays open. While the TV is off the screen is covered by a frame of our own which takes
			-- the mouse, so nothing on the dark screen can be clicked by mistake. The TV is always on when the map is opened.
			-- The animation runs in an OnUpdate that is only set while it plays (about half a second).
			local tvPower, tvPowerParts, tvPowerButton, tvPowerHighlight
			local tvPowerOn, tvPowerAnim, tvPowerTime, tvPowerResetting = true, nil, 0, false

			-- Function to ease a value from 0 to 1 (fast at the start, slow at the end)
			local function PowerEase(f) return 1 - (1 - f) * (1 - f) end

			-- Function to set the knob pointer and power light for on or off
			local function SetPowerKnob(on)
				local rad = math.rad(on and 120 or 210)
				tvPowerPointer:SetStartPoint("CENTER", tvPowerRing, math.cos(rad) * 5, math.sin(rad) * 5)
				tvPowerPointer:SetEndPoint("CENTER", tvPowerRing, math.cos(rad) * 13, math.sin(rad) * 13)
				if on then tvLight:SetVertexColor(1, 0.30, 0.15, 1) else tvLight:SetVertexColor(0.25, 0.08, 0.05, 1) end
				tvGlow:SetAlpha(on and 1 or 0)
			end

			-- Function to draw the screen cover (bg: dark screen, cv: height of the dark top and bottom, ch: width of the
			-- dark left and right, bw, bh and ba: size and alpha of the bright band in the middle, ds and da: size and alpha
			-- of the bright dot in the middle)
			local function PowerDraw(bg, cv, ch, bw, bh, ba, ds, da)
				local p = tvPowerParts
				p.bg:SetShown(bg)
				p.top:SetShown(cv > 0); p.bottom:SetShown(cv > 0)
				if cv > 0 then p.top:SetHeight(cv); p.bottom:SetHeight(cv) end
				p.left:SetShown(ch > 0); p.right:SetShown(ch > 0)
				if ch > 0 then p.left:SetWidth(ch); p.right:SetWidth(ch) end
				p.band:SetShown(ba > 0)
				if ba > 0 then p.band:SetSize(math.max(bw, 1), math.max(bh, 1)); p.band:SetAlpha(ba) end
				p.dot:SetShown(da > 0); p.glow:SetShown(da > 0)
				if da > 0 then p.dot:SetSize(ds, ds); p.dot:SetAlpha(da); p.glow:SetAlpha(da * 0.6) end
			end

			-- Function to play the animation (runs every frame while it plays)
			local function PowerUpdate(self, elapsed)
				tvPowerTime = tvPowerTime + elapsed
				local t = tvPowerTime
				local w, h = self:GetWidth(), self:GetHeight()
				if not w or not h or (issecretvalue and (issecretvalue(w) or issecretvalue(h))) then
					w, h, t = 0, 0, 99 -- Size can't be read so skip to the end
				end
				if tvPowerAnim == "off" then
					if t < 0.15 then
						-- Picture squeezes into a bright line
						local f = PowerEase(t / 0.15)
						local gap = h * (1 - f) + 2 * f
						PowerDraw(false, (h - gap) / 2, 0, w, gap, 0.85 * f, 0, 0)
					elseif t < 0.30 then
						-- Line shrinks to a dot
						local f = PowerEase((t - 0.15) / 0.15)
						local bw = w * (1 - f) + 6 * f
						PowerDraw(false, (h - 2) / 2, (w - bw) / 2, bw, 2, 1, 0, 0)
					elseif t < 0.65 then
						-- Dot fades away
						local f = (t - 0.30) / 0.35
						PowerDraw(true, 0, 0, 0, 0, 0, 7 - 3 * f, 1 - f)
					else
						PowerDraw(true, 0, 0, 0, 0, 0, 0, 0)
						tvPowerAnim = nil
						self:SetScript("OnUpdate", nil)
					end
				elseif tvPowerAnim == "on" then
					if t < 0.12 then
						-- Dot lights up
						PowerDraw(true, 0, 0, 0, 0, 0, 7, t / 0.12)
					elseif t < 0.26 then
						-- Dot draws out into a line
						local f = PowerEase((t - 0.12) / 0.14)
						PowerDraw(true, 0, 0, 6 + (w - 6) * f, 2, 1, 0, 0)
					elseif t < 0.44 then
						-- Line opens up into the picture
						local f = PowerEase((t - 0.26) / 0.18)
						local gap = 2 + (h - 2) * f
						PowerDraw(false, (h - gap) / 2, 0, w, gap, 0.9 - 0.55 * f, 0, 0)
					elseif t < 0.60 then
						-- Bright picture settles down
						PowerDraw(false, 0, 0, w, h, 0.35 * (1 - (t - 0.44) / 0.16), 0, 0)
					else
						tvPowerAnim = nil
						self:SetScript("OnUpdate", nil)
						self:Hide()
					end
				end
			end

			-- Power knob sounds (game sound files, each is the file ID, when it starts and, if it's a long one, when it fades
			-- out, in seconds from the click). Off: knob click, a tube shutting down and static fading with the dot. On: knob
			-- click, a small spark as the tube warms up and a burst of radio static as the picture opens up.
			local tvPowerSounds = {
				off = {{567407, 0}, {566159, 0.02, 0.40}, {569693, 0.12, 0.40}},		-- uchatscrollbutton, collectortubeshutdown, uni_fx_radiostatic_01
				on = {{567407, 0}, {2428610, 0.05}, {568039, 0.24, 0.75}},		-- uchatscrollbutton, fx_spark_cast_small_01, uni_fx_radiostatic_02
			}

			-- Function to play one power knob sound (fades it out after stopAfter seconds if it's a long one, shared with the
			-- gem game)
			local PlayPowerSound = gemApi.PlaySound

			-- Function to play the power knob sounds for turning the TV on or off
			local function PlayPowerSounds(on)
				for void, sound in ipairs(tvPowerSounds[on and "on" or "off"]) do
					local fileID, start, stop = sound[1], sound[2], sound[3]
					if start > 0 then
						C_Timer.After(start, function() PlayPowerSound(fileID, stop and stop - start) end)
					else
						PlayPowerSound(fileID, stop)
					end
				end
			end

			-- Function to turn the TV off or on (a turn of the knob is ignored while the last one is still playing)
			local function TogglePower()
				if tvPowerAnim then return end
				tvPowerOn = not tvPowerOn
				SetPowerKnob(tvPowerOn)
				PlayPowerSounds(tvPowerOn)
				tvPowerAnim = tvPowerOn and "on" or "off"
				tvPowerTime = 0
				tvPower:Show()
				tvPower:SetScript("OnUpdate", PowerUpdate)
				PowerUpdate(tvPower, 0)
			end

			-- Function to turn the TV back on straight away (when the map is closed or the theme is changed)
			local function ResetPower()
				if not tvPower or tvPowerResetting then return end
				tvPowerResetting = true
				tvPowerOn, tvPowerAnim = true, nil
				tvPower:SetScript("OnUpdate", nil)
				tvPower:Hide()
				SetPowerKnob(true)
				tvPowerResetting = false
			end

			-- Function to create the screen cover and the knob button
			local function CreatePower()
				-- Screen cover (over the whole screen inside the bezel: title bar, map, quest log and coordinates)
				tvPower = CreateFrame("Frame", nil, WorldMapFrame)
				tvPower:SetFrameStrata("HIGH")
				tvPower:SetFrameLevel(math.min(frameLevel + 20, 10000))
				tvPower:SetAllPoints(borderFrame)
				tvPower:EnableMouse(true)
				tvPower:Hide()
				local function PowerTexture(layer, sublevel, r, g, b)
					local t = tvPower:CreateTexture(nil, layer, nil, sublevel)
					t:SetTexture(tvWhite)
					t:SetVertexColor(r, g, b, 1)
					return t
				end
				local function PowerRound(t)
					if not tvPower.CreateMaskTexture then return end
					local mask = tvPower:CreateMaskTexture()
					mask:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
					mask:SetAllPoints(t)
					t:AddMaskTexture(mask)
				end
				local p = {}
				p.bg = PowerTexture("BACKGROUND", 0, 0.015, 0.015, 0.02)
				p.bg:SetAllPoints()
				p.top = PowerTexture("BORDER", 0, 0.015, 0.015, 0.02)
				p.top:SetPoint("TOPLEFT"); p.top:SetPoint("TOPRIGHT")
				p.bottom = PowerTexture("BORDER", 0, 0.015, 0.015, 0.02)
				p.bottom:SetPoint("BOTTOMLEFT"); p.bottom:SetPoint("BOTTOMRIGHT")
				p.left = PowerTexture("BORDER", 0, 0.015, 0.015, 0.02)
				p.left:SetPoint("TOPLEFT"); p.left:SetPoint("BOTTOMLEFT")
				p.right = PowerTexture("BORDER", 0, 0.015, 0.015, 0.02)
				p.right:SetPoint("TOPRIGHT"); p.right:SetPoint("BOTTOMRIGHT")
				p.band = PowerTexture("ARTWORK", 0, 0.85, 0.92, 1)
				p.band:SetPoint("CENTER")
				p.glow = PowerTexture("OVERLAY", 0, 0.75, 0.85, 1)
				p.glow:SetSize(26, 26)
				p.glow:SetPoint("CENTER")
				PowerRound(p.glow)
				p.dot = PowerTexture("OVERLAY", 1, 1, 1, 1)
				p.dot:SetPoint("CENTER")
				PowerRound(p.dot)
				tvPowerParts = p
				-- Closing the map turns the TV back on for next time
				tvPower:SetScript("OnHide", ResetPower)
				-- Knob button (over the top knob, the knob lights up a little when the pointer is over it)
				tvPowerHighlight = TVTexture("ARTWORK", 4, 1, 1, 1, 0.18)
				tvPowerHighlight:SetSize(30, 30)
				tvPowerHighlight:SetPoint("CENTER", tvPowerRing)
				MakeRound(tvPowerHighlight)
				tvPowerButton = CreateFrame("Button", nil, borderFrame)
				tvPowerButton:SetSize(36, 36)
				tvPowerButton:SetPoint("CENTER", tvPowerRing)
				tvPowerButton:SetFrameStrata("HIGH")
				tvPowerButton:SetFrameLevel(math.min(frameLevel + 20, 10000))
				tvPowerButton:RegisterForClicks("LeftButtonUp")
				tvPowerButton:SetScript("OnClick", TogglePower)
				tvPowerButton:SetScript("OnEnter", function() tvPowerHighlight:SetAlpha(1) end)
				tvPowerButton:SetScript("OnLeave", function() tvPowerHighlight:SetAlpha(0) end)
				tvPowerHighlight:SetAlpha(0)
				tvParts[#tvParts + 1] = tvPowerButton
			end

			-- Vertical hold knob (the second knob, just for fun: the picture loses its vertical hold for a moment, so the
			-- dark bar between frames rolls down the screen three times, slowing down until the picture catches, with
			-- tearing lines and a flicker). It's drawn on a frame of our own over the screen which takes no mouse clicks.
			-- The animation runs in an OnUpdate that is only set while it plays.
			local tvHold, tvHoldParts, tvHoldButton, tvHoldHighlight
			local tvHoldTime, tvHoldTear, tvHoldLength = 0, 0, 1.4

			-- Function to set a knob pointer to an angle in degrees
			local function SetKnobAngle(ring, pointer, angle)
				local rad = math.rad(angle)
				pointer:SetStartPoint("CENTER", ring, math.cos(rad) * 5, math.sin(rad) * 5)
				pointer:SetEndPoint("CENTER", ring, math.cos(rad) * 13, math.sin(rad) * 13)
			end

			-- Function to play the animation (runs every frame while it plays)
			local function HoldUpdate(self, elapsed)
				tvHoldTime = tvHoldTime + elapsed
				local t = tvHoldTime
				local h = self:GetHeight()
				if t >= tvHoldLength or not h or (issecretvalue and issecretvalue(h)) then
					self:Hide() -- OnHide puts everything back
					return
				end
				local p = tvHoldParts
				-- Rolling bar (three rolls, slowing down, it ends just above the top of the screen so it's out of sight)
				local k = 1 - t / tvHoldLength
				local rolls = 3 * (1 - k * k * k)
				local barH = h * 0.22
				local y = (rolls % 1) * (h + barH) - barH
				p.barTop:ClearAllPoints()
				p.barTop:SetPoint("TOPLEFT", p.holder, "TOPLEFT", 0, -y)
				p.barTop:SetPoint("TOPRIGHT", p.holder, "TOPRIGHT", 0, -y)
				p.barTop:SetHeight(barH / 2)
				p.barBottom:SetHeight(barH / 2)
				-- Flicker (fades away as the picture catches)
				p.flicker:SetAlpha(math.random() * 0.07 * k)
				-- Tearing lines (new ones every few frames, fewer as the picture catches)
				tvHoldTear = tvHoldTear - elapsed
				if tvHoldTear <= 0 then
					tvHoldTear = 0.04
					for i = 1, #p.tears do
						local tear = p.tears[i]
						if math.random() < 0.75 * k then
							tear:ClearAllPoints()
							local ty = math.random() * h
							tear:SetPoint("TOPLEFT", p.holder, "TOPLEFT", 0, -ty)
							tear:SetPoint("TOPRIGHT", p.holder, "TOPRIGHT", 0, -ty)
							tear:SetHeight(math.random(1, 3))
							if math.random() < 0.5 then
								tear:SetVertexColor(1, 1, 1, 0.10 + math.random() * 0.15)
							else
								tear:SetVertexColor(0, 0, 0, 0.35)
							end
							tear:Show()
						else
							tear:Hide()
						end
					end
				end
			end

			-- Function to start the animation (not while the TV is off, turning on or off, or already rolling)
			local function StartHold()
				if not tvPowerOn or tvPowerAnim or tvHold:IsShown() then return end
				SetKnobAngle(tvHoldRing, tvHoldPointer, 75)
				-- Knob click and a short burst of static (uchatscrollbutton, uni_fx_radiostatic_03)
				PlayPowerSound(567407)
				C_Timer.After(0.02, function() PlayPowerSound(568977, 1.1) end)
				tvHoldTime, tvHoldTear = 0, 0
				tvHold:Show()
				tvHold:SetScript("OnUpdate", HoldUpdate)
				HoldUpdate(tvHold, 0) -- First frame straight away so nothing shows unplaced
			end

			-- Function to create the vertical hold effect and the knob button
			local function CreateHold()
				-- Effect frame over the whole screen inside the bezel (just below the power cover), its children are
				-- clipped to the screen so the rolling bar does not show outside it
				tvHold = CreateFrame("Frame", nil, WorldMapFrame)
				tvHold:SetFrameStrata("HIGH")
				tvHold:SetFrameLevel(math.min(frameLevel + 19, 10000))
				tvHold:SetAllPoints(borderFrame)
				tvHold:EnableMouse(false)
				tvHold:SetClipsChildren(true)
				tvHold:Hide()
				local p = {}
				p.holder = CreateFrame("Frame", nil, tvHold)
				p.holder:SetAllPoints()
				p.holder:EnableMouse(false)
				local function HoldTexture(layer)
					local t = p.holder:CreateTexture(nil, layer)
					t:SetTexture(tvWhite)
					return t
				end
				-- Rolling bar (dark in the middle, fading out at the top and bottom)
				local dark, clear = CreateColor(0, 0, 0, 0.85), CreateColor(0, 0, 0, 0)
				p.barTop = HoldTexture("ARTWORK")
				p.barTop:SetGradient("VERTICAL", dark, clear)
				p.barBottom = HoldTexture("ARTWORK")
				p.barBottom:SetPoint("TOPLEFT", p.barTop, "BOTTOMLEFT")
				p.barBottom:SetPoint("TOPRIGHT", p.barTop, "BOTTOMRIGHT")
				p.barBottom:SetGradient("VERTICAL", clear, dark)
				-- Flicker over the whole screen
				p.flicker = HoldTexture("BORDER")
				p.flicker:SetAllPoints()
				p.flicker:SetVertexColor(1, 1, 1, 1)
				p.flicker:SetAlpha(0)
				-- Tearing lines
				p.tears = {}
				for i = 1, 6 do
					p.tears[i] = HoldTexture("OVERLAY")
					p.tears[i]:Hide()
				end
				tvHoldParts = p
				-- Put everything back when it ends, the map is closed or the theme is changed
				tvHold:SetScript("OnHide", function(self)
					self:SetScript("OnUpdate", nil)
					SetKnobAngle(tvHoldRing, tvHoldPointer, 30)
				end)
				-- Knob button (over the second knob, the knob lights up a little when the pointer is over it)
				tvHoldHighlight = TVTexture("ARTWORK", 4, 1, 1, 1, 0.18)
				tvHoldHighlight:SetSize(30, 30)
				tvHoldHighlight:SetPoint("CENTER", tvHoldRing)
				MakeRound(tvHoldHighlight)
				tvHoldHighlight:SetAlpha(0)
				tvHoldButton = CreateFrame("Button", nil, borderFrame)
				tvHoldButton:SetSize(36, 36)
				tvHoldButton:SetPoint("CENTER", tvHoldRing)
				tvHoldButton:SetFrameStrata("HIGH")
				tvHoldButton:SetFrameLevel(math.min(frameLevel + 20, 10000))
				tvHoldButton:RegisterForClicks("LeftButtonUp")
				tvHoldButton:SetScript("OnClick", StartHold)
				tvHoldButton:SetScript("OnEnter", function() tvHoldHighlight:SetAlpha(1) end)
				tvHoldButton:SetScript("OnLeave", function() tvHoldHighlight:SetAlpha(0) end)
				tvParts[#tvParts + 1] = tvHoldButton
			end

			-- Function to create the TV
			local function CreateTV()
				tvParts = {}
				local pl, pr, pt, pb = 12, 62, 12, 16 -- Same as the theme casing size
				-- Wood casing (wood color, the game's frame background for grain and a darker bottom)
				local wood = TVTexture("BACKGROUND", -2, 0.40, 0.24, 0.12, 1)
				wood:SetPoint("TOPLEFT", borderFrame, "TOPLEFT", -pl, pt)
				wood:SetPoint("BOTTOMRIGHT", borderFrame, "BOTTOMRIGHT", pr, -pb)
				local grain = TVTexture("BACKGROUND", -1, 0.55, 0.35, 0.18, 0.55)
				grain:SetTexture("Interface\\FrameGeneral\\UI-Background-Rock", "REPEAT", "REPEAT")
				grain:SetHorizTile(true)
				grain:SetVertTile(true)
				grain:SetAllPoints(wood)
				local shade = TVTexture("BACKGROUND", 0, 1, 1, 1, 1)
				shade:SetAllPoints(wood)
				shade:SetGradient("VERTICAL", CreateColor(0, 0, 0, 0.35), CreateColor(1, 0.9, 0.7, 0.06))
				-- Bevel (light top and left edge, dark bottom and right edge)
				local bevelTop = TVTexture("BACKGROUND", 1, 1, 0.85, 0.65, 0.30)
				bevelTop:SetPoint("TOPLEFT", wood); bevelTop:SetPoint("TOPRIGHT", wood); bevelTop:SetHeight(2)
				local bevelLeft = TVTexture("BACKGROUND", 1, 1, 0.85, 0.65, 0.20)
				bevelLeft:SetPoint("TOPLEFT", wood); bevelLeft:SetPoint("BOTTOMLEFT", wood); bevelLeft:SetWidth(2)
				local bevelBottom = TVTexture("BACKGROUND", 1, 0, 0, 0, 0.45)
				bevelBottom:SetPoint("BOTTOMLEFT", wood); bevelBottom:SetPoint("BOTTOMRIGHT", wood); bevelBottom:SetHeight(2)
				local bevelRight = TVTexture("BACKGROUND", 1, 0, 0, 0, 0.35)
				bevelRight:SetPoint("TOPRIGHT", wood); bevelRight:SetPoint("BOTTOMRIGHT", wood); bevelRight:SetWidth(2)
				-- Dark bezel round the screen (the map, bars and quest log draw over the middle of it)
				local bezel = TVTexture("BORDER", -8, 0.05, 0.05, 0.05, 1)
				bezel:SetPoint("TOPLEFT", borderFrame, "TOPLEFT", -5, 5)
				bezel:SetPoint("BOTTOMRIGHT", borderFrame, "BOTTOMRIGHT", 5, -5)
				local bezelLip = TVTexture("BORDER", -7, 0.20, 0.18, 0.16, 1)
				bezelLip:SetPoint("TOPLEFT", borderFrame, "TOPLEFT", -2, 2)
				bezelLip:SetPoint("BOTTOMRIGHT", borderFrame, "BOTTOMRIGHT", 2, -2)
				local bezelInner = TVTexture("BORDER", -6, 0, 0, 0, 1)
				bezelInner:SetAllPoints(borderFrame)
				-- Side panel (a darker inset strip with two knobs, a speaker grille and a power light). The knobs and grille
				-- start well down the panel so the map tabs at the top right (room for at least four) do not cover them
				local panel = TVTexture("BORDER", -8, 0, 0, 0, 0.25)
				panel:SetPoint("TOPLEFT", borderFrame, "TOPRIGHT", 12, -2)
				panel:SetPoint("BOTTOMRIGHT", borderFrame, "BOTTOMRIGHT", pr - 2, 2)
				tvPowerRing, tvPowerPointer = CreateKnob(-282, 120)
				tvHoldRing, tvHoldPointer = CreateKnob(-330, 30)
				for i = 1, 12 do
					local slat = TVTexture("ARTWORK", 0, 0.07, 0.05, 0.03, 0.85)
					slat:SetSize(34, 2)
					slat:SetPoint("TOP", borderFrame, "TOPRIGHT", 36, -364 - (i - 1) * 6)
					local slatLight = TVTexture("ARTWORK", 0, 1, 0.85, 0.65, 0.12)
					slatLight:SetSize(34, 1)
					slatLight:SetPoint("TOP", slat, "BOTTOM", 0, 0)
				end
				local glow = TVTexture("ARTWORK", 0, 1, 0.25, 0.10, 0.35)
				glow:SetSize(16, 16)
				glow:SetPoint("CENTER", borderFrame, "BOTTOMRIGHT", 36, 18)
				MakeRound(glow)
				local light = TVTexture("ARTWORK", 1, 1, 0.30, 0.15, 1)
				light:SetSize(7, 7)
				light:SetPoint("CENTER", glow)
				MakeRound(light)
				tvLight, tvGlow = light, glow
				-- Screen effects over the map (scanlines, a dark vignette round the edges and a glare at the top)
				tvScreen = CreateFrame("Frame", nil, WorldMapFrame)
				tvScreen:SetAllPoints(WorldMapFrame.ScrollContainer)
				local level = WorldMapFrame.ScrollContainer:GetFrameLevel() -- (can be secret in the new patch, the border's level is used then)
				if issecretvalue and issecretvalue(level) then level = borderFrame:GetFrameLevel() end
				tvScreen:SetFrameLevel(level + 100)
				tvScreen:EnableMouse(false)
				local function Edge(point1, point2, size, horizontal, fromStart)
					local t = tvScreen:CreateTexture(nil, "BORDER")
					t:SetTexture(tvWhite)
					t:SetPoint(point1); t:SetPoint(point2)
					if horizontal then t:SetWidth(size) else t:SetHeight(size) end
					local dark, clear = CreateColor(0, 0, 0, 0.45), CreateColor(0, 0, 0, 0)
					if fromStart then t:SetGradient(horizontal and "HORIZONTAL" or "VERTICAL", dark, clear) else t:SetGradient(horizontal and "HORIZONTAL" or "VERTICAL", clear, dark) end
				end
				Edge("TOPLEFT", "TOPRIGHT", 30, false, false)
				Edge("BOTTOMLEFT", "BOTTOMRIGHT", 30, false, true)
				Edge("TOPLEFT", "BOTTOMLEFT", 30, true, true)
				Edge("TOPRIGHT", "BOTTOMRIGHT", 30, true, false)
				local glare = tvScreen:CreateTexture(nil, "OVERLAY")
				glare:SetTexture(tvWhite)
				glare:SetPoint("TOPLEFT"); glare:SetPoint("TOPRIGHT")
				glare:SetHeight(70)
				glare:SetGradient("VERTICAL", CreateColor(1, 1, 1, 0), CreateColor(1, 1, 1, 0.07))
				tvScreen:SetScript("OnSizeChanged", LayoutScanlines)
				tvScreen:SetScript("OnShow", LayoutScanlines)
				-- Power knob and vertical hold knob
				CreatePower()
				CreateHold()
			end

			-- Function to show or hide the Retro TV theme
			-- (the parts are only shown or hidden when that changes, tvParts.shown is the last state)
			local function SetTV(show)
				if show and not tvParts then CreateTV() end
				if not tvParts or tvParts.shown == show then return end
				tvParts.shown = show
				if not show then ResetPower(); tvHold:Hide() end
				for i = 1, #tvParts do tvParts[i]:SetShown(show) end
				tvScreen:SetShown(show)
				if show then LayoutScanlines() end
			end

			-- Handheld theme (created the first time the theme is used). Everything is drawn on the border frame (the lowest
			-- part of the map frame, so the map and bars always draw above it). Round corners and buttons use the game's round
			-- mask (see MakeRound). The rectangle edge and shadow are hidden as they would show square corners.
			local hhParts
			local hhWhite = "Interface\\Buttons\\WHITE8X8"

			-- Function to create a texture on the border frame
			local function HHTexture(layer, sublevel, r, g, b, a)
				local t = borderFrame:CreateTexture(nil, layer, nil, sublevel)
				t:SetTexture(hhWhite)
				t:SetVertexColor(r, g, b, a)
				hhParts[#hhParts + 1] = t
				return t
			end

			-- Function to create a round texture centered on a point of the border frame
			local function HHDisc(layer, sublevel, size, r, g, b, a, point, x, y)
				local t = HHTexture(layer, sublevel, r, g, b, a)
				t:SetSize(size, size)
				t:SetPoint("CENTER", borderFrame, point, x, y)
				MakeRound(t)
				return t
			end

			-- Function to create a rectangle with round corners round the border (l, r, t and b are how far it goes past the
			-- border on each side, rad is the corner size, dy moves it down). It's two rectangles and four round corners, so
			-- it must be fully opaque (the parts overlap).
			local function HHRoundRect(layer, sublevel, cr, cg, cb, l, r, t, b, rad, dy)
				dy = dy or 0
				local tall = HHTexture(layer, sublevel, cr, cg, cb, 1)
				tall:SetPoint("TOPLEFT", borderFrame, "TOPLEFT", -l + rad, t + dy)
				tall:SetPoint("BOTTOMRIGHT", borderFrame, "BOTTOMRIGHT", r - rad, -b + dy)
				local wide = HHTexture(layer, sublevel, cr, cg, cb, 1)
				wide:SetPoint("TOPLEFT", borderFrame, "TOPLEFT", -l, t - rad + dy)
				wide:SetPoint("BOTTOMRIGHT", borderFrame, "BOTTOMRIGHT", r, -b + rad + dy)
				HHDisc(layer, sublevel, rad * 2, cr, cg, cb, 1, "TOPLEFT", -l + rad, t - rad + dy)
				HHDisc(layer, sublevel, rad * 2, cr, cg, cb, 1, "TOPRIGHT", r - rad, t - rad + dy)
				HHDisc(layer, sublevel, rad * 2, cr, cg, cb, 1, "BOTTOMLEFT", -l + rad, -b + rad + dy)
				HHDisc(layer, sublevel, rad * 2, cr, cg, cb, 1, "BOTTOMRIGHT", r - rad, -b + rad + dy)
			end

			-- Function to create a rectangle centered on a point of the border frame
			local function HHRect(layer, sublevel, w, h, r, g, b, a, point, x, y)
				local t = HHTexture(layer, sublevel, r, g, b, a)
				t:SetSize(w, h)
				t:SetPoint("CENTER", borderFrame, point, x, y)
				return t
			end

			-- Function to create text on the border frame
			local function HHText(text, r, g, b, point, x, y)
				local fs = borderFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
				fs:SetText(text)
				fs:SetTextColor(r, g, b)
				fs:SetShadowColor(0, 0, 0, 0)
				fs:SetPoint("CENTER", borderFrame, point, x, y)
				hhParts[#hhParts + 1] = fs
				return fs
			end

			-- Handheld power and gem match (like the knobs on the Retro TV theme, the power button turns it off and on and the
			-- gemfall button starts a gem matching game). Turning the power off fades the screen out like an old handheld
			-- screen, the picture lingers faintly for a moment, and the power light goes out. Turning it on plays a boot
			-- sequence like a 90s disc console (our own emblem and sounds from the game): the screen fades to white, four
			-- colored diamonds glide in and lock together into the emblem with a shimmer and the name appears, then it cuts
			-- to black with the emblem small and the product name, and fades into the map. The buttons are frames of our own
			-- over the drawn buttons, the screen cover is a frame of our own over the screen (it takes the mouse while the
			-- power is off, so nothing on the dark screen can be clicked by mistake). The animations run in an OnUpdate that
			-- is only set while they play. The power is always on when the map is opened.
			local hhLed, hhLedGlow -- Power light and its glow
			local hhScreen, hhPowerTime, hhResetting = nil, 0, false -- (the power state is in gemApi, the game uses it too)
			local hhBootSounds = {} -- Boot sounds that have played this time
			local hhRevealed -- The boot has reached the fade into the map (the discovery button fades in with it)

			-- Function to create a button frame over a drawn button (onDown and onUp run when it's pressed and let go, onUp
			-- also runs if it's hidden while held, onEnter and onLeave run when the pointer goes over it and off it, onLeave
			-- also runs if it's hidden)
			local function HHButton(point, x, y, w, h, onDown, onUp, onEnter, onLeave)
				local button = CreateFrame("Button", nil, borderFrame)
				button:SetSize(w, h)
				button:SetPoint("CENTER", borderFrame, point, x, y)
				button:SetFrameStrata("HIGH")
				button:SetFrameLevel(math.min(frameLevel + 20, 10000))
				button:EnableMouse(true)
				local held
				button:SetScript("OnMouseDown", function(self, mouseButton)
					if mouseButton ~= "LeftButton" or held then return end
					held = true
					onDown()
				end)
				local function LetGo()
					if not held then return end
					held = nil
					onUp()
				end
				button:SetScript("OnMouseUp", LetGo)
				button:SetScript("OnHide", function()
					LetGo()
					onLeave()
				end)
				button:SetScript("OnEnter", onEnter)
				button:SetScript("OnLeave", onLeave)
				hhParts[#hhParts + 1] = button
				return button
			end

			-- Function to set the power light for on or off
			local function HHSetLed(on)
				if on then hhLed:SetVertexColor(1, 0.25, 0.25, 1) else hhLed:SetVertexColor(0.25, 0.06, 0.06, 1) end
				hhLedGlow:SetAlpha(on and 1 or 0)
			end

			-- Boot sounds (file ID, when it plays and when it fades out, in seconds): two airy swells building up as the
			-- diamonds glide in (fx_ghostly_swells01 and 03), two glassy chime clusters cascading as they lock together
			-- (fx_chimemult_01 and 04) with a magic chime sparkle after them (amb_flavorkit_valsharah_chime_magic_01), and a
			-- single soft chime as it cuts to black (fx_chimesingle_03)
			local HHBootSoundList = {
				{795741, 0.1, 1.4}, {795745, 0.6, 1.0},
				{1514311, 1.3, 1.6}, {1514314, 1.45, 1.4}, {1250608, 1.6, 1.4},
				{1514320, 3.0, 1.2},
			}

			-- Boot emblem diamonds (direction they glide in from, and color: magenta, purple, teal, slate)
			local hhPieceDirs = {{0, 1, 0.86, 0.25, 0.66}, {1, 0, 0.56, 0.36, 0.95}, {0, -1, 0.20, 0.74, 0.74}, {-1, 0, 0.30, 0.30, 0.38}}

			-- Function to ease a value from 0 to 1 (fast at the start, slow at the end)
			local function HHEase(f) return 1 - (1 - f) * (1 - f) end

			-- Function to place the four emblem diamonds (scale is the size, spread is 0 when locked together and 1 when far
			-- out, alpha is how visible they are, y moves the emblem up). Each diamond is a thick line at 45 degrees, which
			-- draws a square standing on its corner.
			local function HHPlacePieces(scale, spread, alpha, y)
				local side = 26 * scale
				local gap = (side + 4) / math.sqrt(2) -- Distance from the middle to each diamond when they're locked together
				local half = side / 2 * 0.7071
				for i = 1, 4 do
					local piece = hhScreen.boot.pieces[i]
					local dir = hhPieceDirs[i]
					local cx, cy = dir[1] * (gap + spread * 110), dir[2] * (gap + spread * 110) + y
					piece:SetThickness(side)
					piece:SetStartPoint("CENTER", hhScreen.holder, cx - half, cy - half)
					piece:SetEndPoint("CENTER", hhScreen.holder, cx + half, cy + half)
					piece:SetAlpha(alpha)
				end
			end

			-- Function to play the power animation (runs every frame while it plays)
			local function HHPowerUpdate(self, elapsed)
				hhPowerTime = hhPowerTime + elapsed
				local t = hhPowerTime
				if gemApi.powerAnim == "off" then
					if t < 0.35 then
						-- Screen fades out quickly
						local f = t / 0.35
						self.dark:SetAlpha(0.88 * (1 - (1 - f) * (1 - f)))
					elseif t < 0.95 then
						-- The picture lingers faintly, then it's gone
						self.dark:SetAlpha(0.88 + 0.12 * (t - 0.35) / 0.6)
					else
						self.dark:SetAlpha(1)
						gemApi.powerAnim = nil
						self:SetScript("OnUpdate", nil)
					end
				elseif gemApi.powerAnim == "on" then
					-- Boot sounds (each plays once at its time and fades out after a while, see HHBootSoundList)
					for i = 1, #HHBootSoundList do
						local sound = HHBootSoundList[i]
						if t >= sound[2] and not hhBootSounds[i] then
							hhBootSounds[i] = true
							PlayPowerSound(sound[1], sound[3])
						end
					end
					local p = self.boot
					if t < 0.4 then
						-- Screen 1: the dark screen fades to white
						p.white:SetAlpha(t / 0.4)
						HHPlacePieces(1, 1, 0, 14)
						p.word:SetAlpha(0); p.sub:SetAlpha(0); p.flash:SetAlpha(0)
					elseif t < 1.3 then
						-- The four diamonds glide in from each side
						p.white:SetAlpha(1)
						local f = HHEase((t - 0.4) / 0.9)
						HHPlacePieces(1, 1 - f, f, 14)
					elseif t < 1.8 then
						-- They lock together with a flash and the name fades in underneath
						HHPlacePieces(1, 0, 1, 14)
						p.flash:SetAlpha(math.max(0, 0.7 * (1 - (t - 1.3) / 0.3)))
						local f = (t - 1.3) / 0.5
						p.word:SetAlpha(f); p.sub:SetAlpha(f)
					elseif t < 2.6 then
						-- Hold
						p.flash:SetAlpha(0)
						p.word:SetAlpha(1); p.sub:SetAlpha(1)
					elseif t < 3.0 then
						-- Fade to black
						local f = (t - 2.6) / 0.4
						p.white:SetAlpha(1 - f)
						HHPlacePieces(1, 0, 1 - f, 14)
						p.word:SetAlpha(1 - f); p.sub:SetAlpha(1 - f)
					elseif t < 3.4 then
						-- Screen 2: the emblem small with the product name on black
						local f = (t - 3.0) / 0.4
						p.white:SetAlpha(0); p.word:SetAlpha(0); p.sub:SetAlpha(0)
						HHPlacePieces(0.6, 0, f, 24)
						p.name:SetAlpha(f); p.licence:SetAlpha(f)
					elseif t < 4.3 then
						-- Hold
						HHPlacePieces(0.6, 0, 1, 24)
						p.name:SetAlpha(1); p.licence:SetAlpha(1)
					elseif t < 4.8 then
						-- Everything fades away to show the map (the discovery button fades in with it, once)
						if not hhRevealed then
							hhRevealed = true
							if LeaMapsLC.OnScreenCover then LeaMapsLC.OnScreenCover(false) end
							if LeaMapsLC.OnGamesCover then LeaMapsLC.OnGamesCover(false) end -- (the Gemfall map button too)
						end
						local f = (t - 4.3) / 0.5
						self.dark:SetAlpha(1 - f)
						HHPlacePieces(0.6, 0, 1 - f, 24)
						p.name:SetAlpha(1 - f); p.licence:SetAlpha(1 - f)
					else
						gemApi.powerAnim = nil
						self:SetScript("OnUpdate", nil)
						self:Hide()
					end
				end
			end

			-- Function to turn the power off or on (a press is ignored while the last one is still playing)
			local function HHTogglePower()
				if gemApi.powerAnim then return end
				gemApi.powerOn = not gemApi.powerOn
				PlayPowerSound(567407) -- uchatscrollbutton
				if not gemApi.powerOn then PlayPowerSound(3749039, 1.0) end -- Power off sound (ui_adventures_fast_forward_deactivated)
				HHSetLed(gemApi.powerOn)
				hhPowerTime = 0
				hhRevealed = nil
				table.wipe(hhBootSounds)
				gemApi.powerAnim = gemApi.powerOn and "on" or "off"
				gemApi.Music() -- (after the power state is set, so the game's buttons stay hidden while it boots)
				hhScreen.dark:SetAlpha(gemApi.powerOn and 1 or 0)
				local p = hhScreen.boot
				p.white:SetAlpha(0); p.flash:SetAlpha(0); p.word:SetAlpha(0); p.sub:SetAlpha(0); p.name:SetAlpha(0); p.licence:SetAlpha(0)
				for i = 1, 4 do p.pieces[i]:SetAlpha(0) end
				hhScreen:Show()
				hhScreen:SetScript("OnUpdate", HHPowerUpdate)
				HHPowerUpdate(hhScreen, 0)
			end

			-- Function to turn the power back on straight away (when the map is closed or the theme is changed)
			local function HHResetPower()
				if not hhScreen or hhResetting then return end
				hhResetting = true
				gemApi.powerOn, gemApi.powerAnim = true, nil
				hhScreen:SetScript("OnUpdate", nil)
				hhScreen:Hide()
				HHSetLed(true)
				hhResetting = false
				gemApi.Music()
			end

			-- Function to create the screen cover and the gem board
			local function CreateHandheldScreen()
				-- Screen cover for the power (over the whole screen inside the surround, takes the mouse while it shows,
				-- its children are clipped to the screen so the logo can slide in from above it)
				hhScreen = CreateFrame("Frame", nil, WorldMapFrame)
				gemApi.screen = hhScreen -- (the game checks if it covers the map)
				hhScreen:SetFrameStrata("HIGH")
				hhScreen:SetFrameLevel(math.min(frameLevel + 20, 10000))
				hhScreen:SetAllPoints(borderFrame)
				hhScreen:EnableMouse(true)
				hhScreen:SetClipsChildren(true)
				hhScreen:Hide()
				hhScreen.dark = hhScreen:CreateTexture(nil, "BACKGROUND")
				hhScreen.dark:SetTexture(hhWhite)
				hhScreen.dark:SetVertexColor(0.06, 0.065, 0.07, 1)
				hhScreen.dark:SetAllPoints()
				hhScreen.holder = CreateFrame("Frame", nil, hhScreen)
				hhScreen.holder:SetAllPoints()
				-- Boot screen parts (white screen, the four emblem diamonds, a flash, the name on the white screen, and the
				-- product name and licence line on the black screen)
				local p = {}
				p.white = hhScreen:CreateTexture(nil, "BACKGROUND", nil, 1)
				p.white:SetTexture(hhWhite)
				p.white:SetVertexColor(0.97, 0.97, 0.98, 1)
				p.white:SetAllPoints()
				p.white:SetAlpha(0)
				p.pieces = {}
				for i = 1, 4 do
					local dir = hhPieceDirs[i]
					local piece = hhScreen.holder:CreateLine(nil, "ARTWORK")
					piece:SetColorTexture(dir[3], dir[4], dir[5], 1)
					piece:SetAlpha(0)
					p.pieces[i] = piece
				end
				p.flash = hhScreen.holder:CreateTexture(nil, "OVERLAY")
				p.flash:SetTexture(hhWhite)
				p.flash:SetVertexColor(1, 1, 1, 1)
				p.flash:SetAllPoints()
				p.flash:SetAlpha(0)
				local function BootText(size, r, g, b, y, text)
					local fs = hhScreen.holder:CreateFontString(nil, "OVERLAY", "GameFontNormalHuge")
					local font = fs:GetFont()
					if font then fs:SetFont(font, size, "") end
					fs:SetTextColor(r, g, b)
					fs:SetShadowColor(0, 0, 0, 0)
					fs:SetPoint("CENTER", hhScreen.holder, "CENTER", 0, y)
					fs:SetText(text)
					fs:SetAlpha(0)
					return fs
				end
				p.word = BootText(28, 0.24, 0.12, 0.30, -52, "LEATRIX")
				p.sub = BootText(10, 0.40, 0.32, 0.46, -74, L["POCKET ENTERTAINMENT"])
				p.name = BootText(18, 0.85, 0.85, 0.90, -30, L["LEATRIX POCKET MAP"])
				p.licence = BootText(9, 0.55, 0.55, 0.60, -52, L["Licensed for use in Azeroth"])
				hhScreen.boot = p
				hhScreen:SetScript("OnHide", HHResetPower)
				-- Tell the discovery button and the Gemfall map button when the screen is covered (they're above the screen
				-- cover, so they fade out with the screen while the power is off and come back when the screen shows the map
				-- again)
				hhScreen:HookScript("OnShow", function()
					if LeaMapsLC.OnScreenCover then LeaMapsLC.OnScreenCover(true) end
					if LeaMapsLC.OnGamesCover then LeaMapsLC.OnGamesCover(true) end
				end)
				hhScreen:HookScript("OnHide", function()
					if LeaMapsLC.OnScreenCover then LeaMapsLC.OnScreenCover(false) end
					if LeaMapsLC.OnGamesCover then LeaMapsLC.OnGamesCover(false) end
				end)
				-- Gem board (unless it was already made by the Gemfall map button)
				gemApi.CreateBoard()
			end

			-- Function to create the handheld
			local function CreateHandheld()
				hhParts = {}
				local pl, pr, pt, pb = 96, 96, 18, 30 -- Same as the theme body size
				-- Body (charcoal black like the black editions of real handhelds, a darker copy a little lower shows as the
				-- thickness of the plastic, a faint gloss line along the top)
				HHRoundRect("BACKGROUND", -2, 0.04, 0.04, 0.05, pl, pr, pt, pb, 40, -4)
				HHRoundRect("BACKGROUND", -1, 0.13, 0.13, 0.15, pl, pr, pt, pb, 40)
				local shine = HHTexture("BACKGROUND", 1, 1, 1, 1, 0.14)
				shine:SetPoint("TOPLEFT", borderFrame, "TOPLEFT", -pl + 40, pt)
				shine:SetPoint("TOPRIGHT", borderFrame, "TOPRIGHT", pr - 40, pt)
				shine:SetHeight(2)
				-- Screen surround (glossy near black, round corners, the map and bars draw over the middle of it) and the name
				-- under the screen
				HHRoundRect("BACKGROUND", 0, 0.05, 0.05, 0.06, 12, 12, 10, 22, 8)
				HHText("LEATRIX  ·  POCKET MAP", 0.42, 0.42, 0.47, "BOTTOM", 0, -12)
				-- Red power light on the left of the screen
				hhLedGlow = HHDisc("ARTWORK", 0, 14, 1, 0.20, 0.20, 0.35, "LEFT", -6, 0)
				hhLed = HHDisc("ARTWORK", 1, 7, 1, 0.25, 0.25, 1, "LEFT", -6, 0)
				-- D-pad (with a darker copy below for depth and a dimple in the middle)
				local dx, dy = -54, 24
				HHRect("ARTWORK", 0, 20, 60, 0.01, 0.01, 0.01, 1, "LEFT", dx, dy - 3)
				HHRect("ARTWORK", 0, 60, 20, 0.01, 0.01, 0.01, 1, "LEFT", dx, dy - 3)
				HHRect("ARTWORK", 1, 20, 60, 0.06, 0.06, 0.07, 1, "LEFT", dx, dy)
				HHRect("ARTWORK", 1, 60, 20, 0.06, 0.06, 0.07, 1, "LEFT", dx, dy)
				HHDisc("ARTWORK", 2, 12, 0.11, 0.11, 0.12, 1, "LEFT", dx, dy)
				-- D-pad arms (each arm lights up a little when the pointer is over it and darkens while it's held, with a soft
				-- click, uchatscrollbutton, and moves the highlight or swaps the gem picked up in the gem game)
				for void, arm in ipairs({{"U", 0, 20}, {"D", 0, -20}, {"L", -20, 0}, {"R", 20, 0}}) do
					local key, ax, ay = arm[1], dx + arm[2], dy + arm[3]
					local glow = borderFrame:CreateTexture(nil, "ARTWORK", nil, 2)
					glow:SetTexture(hhWhite)
					glow:SetVertexColor(1, 1, 1, 0.14)
					glow:SetSize(20, 20)
					glow:SetPoint("CENTER", borderFrame, "LEFT", ax, ay)
					glow:Hide()
					local shade = borderFrame:CreateTexture(nil, "ARTWORK", nil, 3)
					shade:SetTexture(hhWhite)
					shade:SetVertexColor(0, 0, 0, 0.6)
					shade:SetSize(20, 20)
					shade:SetPoint("CENTER", borderFrame, "LEFT", ax, ay)
					shade:Hide()
					HHButton("LEFT", ax, ay, 20, 20, function()
						shade:Show()
						gemApi.GameSound(567407) -- (muted with the game)
						gemApi.Dpad(key)
					end, function() shade:Hide() end, function() glow:Show() end, function() glow:Hide() end)
				end
				-- A button under the gemfall button with a label underneath (with a darker copy below for depth, it lights up a
				-- little when the pointer is over it, presses down and darkens while it's held, with a click, iuiinterfacebuttona,
				-- and shows a hint in the gem game)
				local faceTop, faceBottom = CreateColor(0.74, 0.40, 0.64, 1), CreateColor(0.48, 0.17, 0.40, 1)
				local heldTop, heldBottom = CreateColor(0.58, 0.28, 0.50, 1), CreateColor(0.38, 0.12, 0.31, 1)
				for void, button in ipairs({{"A", "RIGHT", 54, -30, 567481, gemApi.ButtonA, L["HINT"]}}) do
					local key, point, x, y, sound, action = button[1], button[2], button[3], button[4], button[5], button[6]
					local labelText = HHText(button[7], 0.42, 0.42, 0.47, point, x, y - 22)
					local labelFont = labelText:GetFont()
					if labelFont then labelText:SetFont(labelFont, 8, "") end
					if key == "A" then
						gemApi.hintLabel = labelText -- Shows how many hints are left
						if LeaMapsLC.GemHintLabel then LeaMapsLC.GemHintLabel() end
					end
					HHDisc("ARTWORK", 0, 30, 0.18, 0.05, 0.14, 1, point, x, y - 3)
					local face = HHDisc("ARTWORK", 1, 30, 1, 1, 1, 1, point, x, y)
					face:SetGradient("VERTICAL", faceBottom, faceTop)
					local glow = borderFrame:CreateTexture(nil, "ARTWORK", nil, 2)
					glow:SetTexture(hhWhite)
					glow:SetVertexColor(1, 1, 1, 0.16)
					glow:SetAllPoints(face)
					MakeRound(glow)
					glow:Hide()
					local letter = HHText(key, 0.96, 0.86, 0.93, point, x, y)
					local function Press(down)
						local py = down and y - 2 or y
						face:ClearAllPoints(); face:SetPoint("CENTER", borderFrame, point, x, py)
						letter:ClearAllPoints(); letter:SetPoint("CENTER", borderFrame, point, x, py)
						if down then face:SetGradient("VERTICAL", heldBottom, heldTop) else face:SetGradient("VERTICAL", faceBottom, faceTop) end
					end
					HHButton(point, x, y, 30, 30, function()
						Press(true)
						gemApi.GameSound(sound) -- (muted with the game)
						action()
					end, function() Press(false) end, function() glow:Show() end, function() glow:Hide() end)
				end
				-- Big round buttons in the bottom corners of the body (each one has a darker copy below for depth and a small
				-- label, lights up a little when the pointer is over it, and presses down and darkens while it's held): power in
				-- the bottom left corner (dark red), gemfall (starts the gem game) on the right side (green) and reset in the
				-- bottom right corner (blue)
				local function HHBigButton(point, x, y, label, top, bottom, heldTop, heldBottom, action)
					HHDisc("ARTWORK", 0, 30, 0.02, 0.02, 0.03, 1, point, x, y - 3)
					local face = HHDisc("ARTWORK", 1, 30, 1, 1, 1, 1, point, x, y)
					face:SetGradient("VERTICAL", bottom, top)
					local glow = borderFrame:CreateTexture(nil, "ARTWORK", nil, 2)
					glow:SetTexture(hhWhite)
					glow:SetVertexColor(1, 1, 1, 0.16)
					glow:SetAllPoints(face)
					MakeRound(glow)
					glow:Hide()
					local labelText = HHText(label, 0.42, 0.42, 0.47, point, x, y - 22)
					local font = labelText:GetFont()
					if font then labelText:SetFont(font, 8, "") end
					local function Press(down)
						local py = down and y - 2 or y
						face:ClearAllPoints()
						face:SetPoint("CENTER", borderFrame, point, x, py)
						if down then face:SetGradient("VERTICAL", heldBottom, heldTop) else face:SetGradient("VERTICAL", bottom, top) end
					end
					HHButton(point, x, y, 30, 30, function()
						Press(true)
						action()
					end, function() Press(false) end, function() glow:Show() end, function() glow:Hide() end)
				end
				local redTop, redBottom = CreateColor(0.58, 0.15, 0.15, 1), CreateColor(0.30, 0.06, 0.06, 1)
				local redHeldTop, redHeldBottom = CreateColor(0.44, 0.10, 0.10, 1), CreateColor(0.22, 0.04, 0.04, 1)
				local greenTop, greenBottom = CreateColor(0.20, 0.52, 0.26, 1), CreateColor(0.08, 0.27, 0.12, 1)
				local greenHeldTop, greenHeldBottom = CreateColor(0.14, 0.40, 0.19, 1), CreateColor(0.05, 0.20, 0.08, 1)
				local blueTop, blueBottom = CreateColor(0.20, 0.36, 0.62, 1), CreateColor(0.08, 0.17, 0.34, 1)
				local blueHeldTop, blueHeldBottom = CreateColor(0.14, 0.27, 0.48, 1), CreateColor(0.05, 0.12, 0.26, 1)
				HHBigButton("BOTTOMLEFT", -60, 24, L["POWER"], redTop, redBottom, redHeldTop, redHeldBottom, HHTogglePower)
				HHBigButton("RIGHT", 54, 34, L["GEMFALL"], greenTop, greenBottom, greenHeldTop, greenHeldBottom, gemApi.Start)
				HHBigButton("BOTTOMRIGHT", 54, 10, L["RESET"], blueTop, blueBottom, blueHeldTop, blueHeldBottom, gemApi.Reset)
				-- Speaker holes (a grid of small holes at an angle)
				local angle = math.rad(25)
				for row = 1, 4 do
					for col = 1, 3 do
						local lx, ly = (col - 2) * 9, (row - 2.5) * -9
						local x = 64 + lx * math.cos(angle) - ly * math.sin(angle)
						local y = -118 + lx * math.sin(angle) + ly * math.cos(angle)
						HHDisc("ARTWORK", 0, 5, 0.03, 0.03, 0.04, 1, "RIGHT", x, y)
					end
				end
				-- Screen cover and gem board
				CreateHandheldScreen()
			end

			-- Function to show or hide the Handheld theme (the gem game isn't hidden when the theme changes, as it can be
			-- played with any theme, the game menu on the board is used while the console isn't shown)
			local function SetHandheld(show)
				if show and not hhParts then CreateHandheld() end
				if hhParts and hhParts.shown ~= show then -- (the parts are only shown or hidden when that changes)
					hhParts.shown = show
					if not show then HHResetPower() end
					for i = 1, #hhParts do hhParts[i]:SetShown(show) end
				end
				gemApi.SetConsole(show)
			end

			-- Function to apply the map theme (runs on startup and when the theme is changed, no reload needed)
			ApplyMapTheme = function()
				local theme = mapThemes[LeaMapsLC["MapTheme"]] or mapThemes[1]
				local ar, ag, ab, hr, hg, hb, ha, bgBottom, bgTop
				local r, g, b
				if theme.classColor then
					local color = RAID_CLASS_COLORS[select(2, UnitClass("player"))] or NORMAL_FONT_COLOR
					r, g, b = color.r, color.g, color.b
				elseif theme.color then
					r, g, b = theme.color[1], theme.color[2], theme.color[3]
				end
				if r then
					-- Base color recipe (dark wash on the title bar, the color itself for the accents)
					ar, ag, ab = r * 0.85, g * 0.85, b * 0.85
					hr, hg, hb, ha = r, g, b, 0.22
					bgBottom, bgTop = CreateColor(r * 0.10, g * 0.10, b * 0.10, 1), CreateColor(r * 0.20, g * 0.20, b * 0.20, 1)
				else
					ar, ag, ab = theme.accent[1], theme.accent[2], theme.accent[3]
					hr, hg, hb, ha = theme.hover[1], theme.hover[2], theme.hover[3], theme.hover[4]
					bgBottom = CreateColor(theme.bgBottom[1], theme.bgBottom[2], theme.bgBottom[3], theme.bgBottom[4] or 1)
					bgTop = CreateColor(theme.bgTop[1], theme.bgTop[2], theme.bgTop[3], theme.bgTop[4] or 1)
				end
				local topR, topG, topB = bgTop:GetRGB()
				-- Casing size (Retro TV and Handheld themes), then lay out the edge and shadow round it
				mapTheme.pads = theme.pads
				SetPixelEdges()
				-- Glass theme rim, reflection and see-through frame
				SetGlass(theme.glass == true)
				-- Handheld theme body, screen surround and buttons
				SetHandheld(theme.handheld == true)
				-- Retro TV theme casing, panel and screen effects
				SetTV(theme.tv == true)
				-- Black edge and shadow round the frame (the Glass theme is see-through and the Handheld theme has round corners,
				-- so it's hidden for those, and only shown or hidden when that changes)
				local showEdge = not (theme.glass or theme.handheld)
				if edgeTextures.shown ~= showEdge then
					edgeTextures.shown = showEdge
					for i = 1, #edgeTextures do edgeTextures[i]:SetShown(showEdge) end
				end
				-- Title bar and coordinates background
				mapTheme.titleTexture:SetGradient("VERTICAL", bgBottom, bgTop)
				SetRainbow(mapTheme.titleBar, theme.rainbow)
				if mapTheme.footer then
					mapTheme.footerTexture:SetGradient("VERTICAL", bgBottom, bgTop)
					SetRainbow(mapTheme.footer, theme.rainbow)
				end
				-- Title bar buttons (icon in a bright accent color, hover box in the accent color with a white icon)
				local brightest = math.max(ar, ag, ab)
				local boost = brightest > 0 and 1 / brightest or 1 -- Brighten so the strongest channel is full (keeps the hue)
				for i, entry in ipairs(mapTheme.buttons) do
					if theme.box then entry.box:SetVertexColor(theme.box[1], theme.box[2], theme.box[3], theme.box[4]) else entry.box:SetVertexColor(ar, ag, ab, 0.6) end
					entry.color = theme.icon and {theme.icon[1], theme.icon[2], theme.icon[3]} or {ar * boost, ag * boost, ab * boost}
					if not entry.box:IsShown() then entry.icon:SetVertexColor(unpack(entry.color)) end
				end
				-- Quest search box (title bar color, a little lighter while typing)
				if theme.search then
					mapTheme.searchNormal, mapTheme.searchFocused = theme.search[1], theme.search[2]
				else
					mapTheme.searchNormal = {topR + 0.04, topG + 0.04, topB + 0.04}
					mapTheme.searchFocused = {topR + 0.10, topG + 0.10, topB + 0.10}
				end
				if mapTheme.SetSearchBg then mapTheme.SetSearchBg() end
				-- Zone menu hover
				if mapTheme.menuButtons then
					for i, button in ipairs(mapTheme.menuButtons) do
						button.Hover:SetColorTexture(hr, hg, hb, ha)
					end
				end
				-- Zone menu lists (title bar color, accent border and a highlight tinted with the hover color)
				-- (Rainbow gives the list the same rainbow as the title bar and each row its own rainbow highlight color)
				if mapTheme.popup then
					if theme.list then
						-- Themes with their own list colors (Glass has a see-through list)
						local c = theme.list
						mapTheme.popup:SetColors(c[1], c[2], c[3], c[4], c[5], c[6], 1, 1, 1, nil, c[7])
					else
						mapTheme.popup:SetColors(topR, topG, topB, ar, ag, ab, hr + (1 - hr) * 0.3, hg + (1 - hg) * 0.3, hb + (1 - hb) * 0.3, theme.rainbow and RainbowRowColor or nil)
					end
					SetRainbow(mapTheme.popup.frame, theme.rainbow)
				end
			end

			-- Set theme on startup (the theme dropdown sets it when changed)
			ApplyMapTheme()

			----------------------------------------------------------------------
			-- Configuration panel
			----------------------------------------------------------------------

			-- Create configuration panel
			local simplePanel = LeaMapsLC:CreatePanel("Use simple map frame", "simplePanel")

			-- Add controls
			LeaMapsLC:MakeTx(simplePanel, "Settings", 16, -72)
			LeaMapsLC:MakeCB(simplePanel, "ShowZoneMenu", "Show zone menus", 16, -92, false, "If checked, continent and zone menus will be shown in the map title bar.|n|nThe menus cannot be used in combat.")

			-- Map theme dropdown (applies straight away)
			LeaMapsLC:CreateDropdown("MapTheme", "Map Theme", 146, "TOPLEFT", simplePanel, "TOPLEFT", 16, -152, false, {{L["Classic"], 1}, {L["Warm"], 2}, {L["Charcoal"], 3}, {L["Class Color"], 4}, {L["Alliance"], 6}, {L["Horde"], 7}, {L["Green"], 10}, {L["Teal"], 9}, {L["Purple"], 8}, {L["Pink"], 5}, {L["Rainbow"], 11}, {L["Glass"], 13}, {L["Gamer"], 14}, {L["Retro TV"], 15}}, "Choose the colors of the map frame.")

			-- Map theme preview (a small map frame in the theme's colors with Stormwind or Orgrimmar in it).  The Glass,
			-- Handheld and Retro TV themes are simpler versions of the real ones (the Handheld switches to Gemfall now and then
			-- and the Retro TV loses its vertical hold now and then).
			-- It's built the first time the panel is shown and updated when the theme is changed or the panel is shown.
			-- (in its own function as the main function is near the limit for local variables, it sets simplePanel.UpdatePreview)
			do (function()
				local UpdatePreview
				local white = "Interface\\Buttons\\WHITE8X8"
				local circleFile = "Interface\\CHARACTERFRAME\\TempPortraitAlphaMask"
				local boxW, boxH = 198, 150 -- Space for the preview
				local titleH, footerH = 12, 10 -- Title bar and coordinates bar height
				local padScale = 0.2 -- Casing size compared with the real map frame (Handheld and Retro TV)
				local built, holder, frame, screen, title, titleTex, mapArea, footer, footerTex
				local buttons, casing, casingShade, glassParts, tvParts, hhParts, scanlines = {}, nil, nil, {}, {}, {}, {}
				local tiles, shownMapID, shownW, shownH, mapArt, effects, screenTop = {}, nil, nil, nil
				local currentTheme -- Theme shown in the preview
				local gemScreen, gemTiles, holdFrame, holdParts = nil, {}, nil, nil -- Gemfall screen (Handheld) and vertical hold effect (Retro TV)
				local nextEvent, eventTime, eventKind = 2, 0, nil -- Seconds until the next effect, time into the effect playing and which one
				local StopEffects, Tick -- (set below, used when the preview is built)

				-- Function to create a plain texture
				local function Tex(parent, layer, sub)
					local t = parent:CreateTexture(nil, layer or "ARTWORK", nil, sub or 0)
					t:SetTexture(white)
					return t
				end

				-- Function to create a round texture
				local function Circle(parent, layer, sub, size)
					local t = parent:CreateTexture(nil, layer or "ARTWORK", nil, sub or 0)
					t:SetTexture(circleFile)
					t:SetSize(size, size)
					return t
				end

				-- Function to get a theme's colors (the same recipe as ApplyMapTheme)
				local function ThemeColors(theme)
					local r, g, b
					if theme.classColor then
						local color = RAID_CLASS_COLORS[select(2, UnitClass("player"))] or NORMAL_FONT_COLOR
						r, g, b = color.r, color.g, color.b
					elseif theme.color then
						r, g, b = theme.color[1], theme.color[2], theme.color[3]
					end
					if r then
						return {r * 0.85, g * 0.85, b * 0.85}, CreateColor(r * 0.10, g * 0.10, b * 0.10, 1), CreateColor(r * 0.20, g * 0.20, b * 0.20, 1)
					end
					return {theme.accent[1], theme.accent[2], theme.accent[3]}, CreateColor(theme.bgBottom[1], theme.bgBottom[2], theme.bgBottom[3], theme.bgBottom[4] or 1), CreateColor(theme.bgTop[1], theme.bgTop[2], theme.bgTop[3], theme.bgTop[4] or 1)
				end

				-- Map shown in the preview (Stormwind or Orgrimmar depending on faction, like the Enhance battlefield map preview)
				local previewMapID = UnitFactionGroup("player") == "Horde" and 85 or 84

				-- Function to draw the map (cover fit, only redrawn when the map size changes)
				local function DrawMap(w, h)
					local mapID = previewMapID
					if not mapID or (mapID == shownMapID and w == shownW and h == shownH) then return end
					local layers = C_Map.GetMapArtLayers(mapID)
					local layerInfo = layers and layers[1]
					local textures = layerInfo and C_Map.GetMapArtLayerTextures(mapID, 1)
					if not textures then return end
					shownMapID, shownW, shownH = mapID, w, h
					for i, t in ipairs(tiles) do t:Hide() end
					local layerW, layerH = layerInfo.layerWidth, layerInfo.layerHeight
					local tileW, tileH = layerInfo.tileWidth, layerInfo.tileHeight
					local scale = math.max(w / layerW, h / layerH)
					local left, top = (w - layerW * scale) / 2, -(h - layerH * scale) / 2
					local cols = math.ceil(layerW / tileW)
					for i, fileID in ipairs(textures) do
						local t = tiles[i]
						if not t then
							t = mapArt:CreateTexture(nil, "BACKGROUND", nil, 1)
							tiles[i] = t
						end
						local col, row = (i - 1) % cols, math.floor((i - 1) / cols)
						t:SetTexture(fileID, nil, nil, "TRILINEAR")
						t:SetSize(tileW * scale, tileH * scale)
						t:ClearAllPoints()
						t:SetPoint("TOPLEFT", mapArt, "TOPLEFT", left + col * tileW * scale, top - row * tileH * scale)
						t:Show()
					end
				end

				-- Function to create the preview
				local function Build()
					holder = CreateFrame("Frame", nil, simplePanel)
					holder:SetPoint("TOPLEFT", 356, -92)
					holder:SetSize(boxW, boxH)
					frame = CreateFrame("Frame", nil, holder)
					frame:SetAlpha(0.85) -- (a little faded so it reads as a picture in the panel, not a frame of its own)

					-- Recessed well behind the preview (a dark fill with a dark top and left edge and a faint light bottom and
					-- right edge, like a slot cut into the panel)
					local well = holder:CreateTexture(nil, "BACKGROUND", nil, -8)
					well:SetPoint("TOPLEFT", -5, 5)
					well:SetPoint("BOTTOMRIGHT", 5, -5)
					well:SetColorTexture(0, 0, 0, 0.35)
					for i, v in ipairs({{"TOPLEFT", "TOPRIGHT", true, 0, 0, 0, 0.6}, {"TOPLEFT", "BOTTOMLEFT", false, 0, 0, 0, 0.6}, {"BOTTOMLEFT", "BOTTOMRIGHT", true, 1, 1, 1, 0.08}, {"TOPRIGHT", "BOTTOMRIGHT", false, 1, 1, 1, 0.08}}) do
						local edge = holder:CreateTexture(nil, "BACKGROUND", nil, -7)
						edge:SetPoint(v[1], well, v[1])
						edge:SetPoint(v[2], well, v[2])
						if v[3] then edge:SetHeight(1) else edge:SetWidth(1) end
						edge:SetColorTexture(v[4], v[5], v[6], v[7])
					end

					-- Shading over the preview (a light dark tint and a soft inner shadow round the edges, on a frame above it)
					local shade = CreateFrame("Frame", nil, holder)
					shade:SetAllPoints(frame)
					shade:SetFrameLevel(frame:GetFrameLevel() + 30)
					local tint = shade:CreateTexture(nil, "OVERLAY")
					tint:SetAllPoints()
					tint:SetColorTexture(0, 0, 0, 0.12)
					local dark, clear = CreateColor(0, 0, 0, 0.45), CreateColor(0, 0, 0, 0)
					for i, v in ipairs({{"TOP", "VERTICAL", clear, dark}, {"BOTTOM", "VERTICAL", dark, clear}, {"LEFT", "HORIZONTAL", dark, clear}, {"RIGHT", "HORIZONTAL", clear, dark}}) do
						local t = shade:CreateTexture(nil, "OVERLAY")
						t:SetTexture(white)
						t:SetPoint(v[1])
						if v[1] == "TOP" or v[1] == "BOTTOM" then
							t:SetPoint("LEFT"); t:SetPoint("RIGHT"); t:SetHeight(6)
						else
							t:SetPoint("TOP"); t:SetPoint("BOTTOM"); t:SetWidth(6)
						end
						t:SetGradient(v[2], v[3], v[4])
					end

					-- Casing (Handheld and Retro TV)
					casing = Tex(frame, "BACKGROUND", -8)
					casing:SetAllPoints()
					casingShade = Tex(frame, "BACKGROUND", -7)
					casingShade:SetAllPoints()

					-- Screen (title bar, map and coordinates bar) with a black edge
					screen = CreateFrame("Frame", nil, frame)
					local edge = Tex(screen, "BACKGROUND", -8)
					edge:SetPoint("TOPLEFT", -1, 1)
					edge:SetPoint("BOTTOMRIGHT", 1, -1)
					edge:SetColorTexture(0, 0, 0, 1)
					screen.edge = edge

					-- Title bar with the zone name and the close and maximise buttons
					title = CreateFrame("Frame", nil, screen)
					title:SetPoint("TOPLEFT")
					title:SetPoint("TOPRIGHT")
					title:SetHeight(titleH)
					titleTex = Tex(title, "BACKGROUND", 0)
					titleTex:SetAllPoints()
					local name = title:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
					name:SetPoint("LEFT", 4, 0)
					name:SetFont(name:GetFont(), 8, "")
					title.name = name
					for i, coords in ipairs({{0, 0.125, 0.25, 0.5}, {0.25, 0.5, 0.5, 1}}) do -- Close cross and maximise in Leatrix_Maps.blp
						local icon = title:CreateTexture(nil, "ARTWORK")
						icon:SetTexture("Interface\\AddOns\\Leatrix_Maps\\Leatrix_Maps.blp")
						icon:SetTexCoord(coords[1], coords[2], coords[3], coords[4])
						icon:SetSize(9, 9)
						icon:SetPoint("RIGHT", -2 - (i - 1) * 10, 0)
						buttons[i] = icon
					end

					-- Map
					mapArea = CreateFrame("Frame", nil, screen)
					mapArea:SetPoint("TOPLEFT", title, "BOTTOMLEFT")
					mapArea:SetPoint("BOTTOMRIGHT", 0, footerH)
					mapArea:SetClipsChildren(true)
					local mapBg = Tex(mapArea, "BACKGROUND", 0)
					mapBg:SetAllPoints()
					mapBg:SetColorTexture(0, 0, 0, 1)
					mapArt = CreateFrame("Frame", nil, mapArea) -- Map tiles (clipped by the map area)
					mapArt:SetAllPoints()
					effects = CreateFrame("Frame", nil, mapArea) -- Retro TV scanlines and vignette (above the map)
					effects:SetAllPoints()
					effects:SetFrameLevel(mapArt:GetFrameLevel() + 2)

					-- Handheld: Gemfall screen (shown now and then, like the real game: deep indigo background with the gems on
					-- colored tiles, they drop in when it appears)
					gemScreen = CreateFrame("Frame", nil, mapArea)
					gemScreen:SetAllPoints()
					gemScreen:SetFrameLevel(mapArt:GetFrameLevel() + 1)
					gemScreen:Hide()
					local gemBack = Tex(gemScreen, "BACKGROUND", 0)
					gemBack:SetAllPoints()
					gemBack:SetGradient("VERTICAL", CreateColor(0.02, 0.02, 0.05, 1), CreateColor(0.09, 0.06, 0.17, 1))
					local gemGlow = Circle(gemScreen, "BACKGROUND", 1, 10)
					gemGlow:SetPoint("CENTER")
					gemGlow:SetVertexColor(0.45, 0.25, 0.85, 0.18)
					gemScreen.glow = gemGlow
					gemScreen.board = CreateFrame("Frame", nil, gemScreen)
					gemScreen.board:SetClipsChildren(true)
					for c = 1, 8 do
						gemTiles[c] = {}
						for r = 1, 8 do
							local tile = {}
							tile.bg = Tex(gemScreen.board, "ARTWORK", 0)
							tile.icon = gemScreen.board:CreateTexture(nil, "ARTWORK", nil, 1)
							tile.icon:SetPoint("CENTER", tile.bg)
							tile.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
							gemTiles[c][r] = tile
						end
					end

					-- Retro TV: vertical hold (the picture loses its hold for a moment like the real theme's second knob: a dark
					-- bar rolls down the screen three times, slowing down, with tearing lines and a flicker)
					holdFrame = CreateFrame("Frame", nil, screen)
					holdFrame:SetAllPoints()
					holdFrame:SetClipsChildren(true)
					holdFrame:SetFrameLevel(screen:GetFrameLevel() + 8)
					holdFrame:Hide()
					holdParts = {}
					local dark, clear = CreateColor(0, 0, 0, 0.85), CreateColor(0, 0, 0, 0)
					holdParts.barTop = Tex(holdFrame, "ARTWORK", 0)
					holdParts.barTop:SetGradient("VERTICAL", dark, clear)
					holdParts.barBottom = Tex(holdFrame, "ARTWORK", 0)
					holdParts.barBottom:SetPoint("TOPLEFT", holdParts.barTop, "BOTTOMLEFT")
					holdParts.barBottom:SetPoint("TOPRIGHT", holdParts.barTop, "BOTTOMRIGHT")
					holdParts.barBottom:SetGradient("VERTICAL", clear, dark)
					holdParts.flicker = Tex(holdFrame, "BORDER", 0)
					holdParts.flicker:SetAllPoints()
					holdParts.flicker:SetAlpha(0)
					holdParts.tears = {}
					for i = 1, 6 do
						holdParts.tears[i] = Tex(holdFrame, "OVERLAY", 0)
						holdParts.tears[i]:Hide()
					end

					-- Coordinates bar
					footer = CreateFrame("Frame", nil, screen)
					footer:SetPoint("BOTTOMLEFT")
					footer:SetPoint("BOTTOMRIGHT")
					footer:SetHeight(footerH)
					footerTex = Tex(footer, "BACKGROUND", 0)
					footerTex:SetAllPoints()
					local coords = footer:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
					coords:SetPoint("CENTER")
					coords:SetFont(coords:GetFont(), 7, "")
					coords:SetText("42.6, 65.3")

					-- Glass: bright rim (on a frame above the title bar, map and coordinates bar) and a light reflection on the
					-- top of the title bar
					screenTop = CreateFrame("Frame", nil, screen)
					screenTop:SetAllPoints()
					screenTop:SetFrameLevel(screen:GetFrameLevel() + 10)
					local function Rim(p1, p2, horizontal)
						local t = Tex(screenTop, "OVERLAY", 6)
						t:SetPoint(p1, screenTop, p1)
						t:SetPoint(p2, screenTop, p2)
						if horizontal then t:SetHeight(1) else t:SetWidth(1) end
						t:SetColorTexture(1, 1, 1, 0.55)
						glassParts[#glassParts + 1] = t
					end
					Rim("TOPLEFT", "TOPRIGHT", true); Rim("BOTTOMLEFT", "BOTTOMRIGHT", true); Rim("TOPLEFT", "BOTTOMLEFT"); Rim("TOPRIGHT", "BOTTOMRIGHT")
					local shine = Tex(title, "ARTWORK", -1)
					shine:SetPoint("TOPLEFT")
					shine:SetPoint("TOPRIGHT")
					shine:SetHeight(titleH / 2)
					shine:SetGradient("VERTICAL", CreateColor(1, 1, 1, 0), CreateColor(1, 1, 1, 0.12))
					glassParts[#glassParts + 1] = shine
					-- Glass: a see-through hole in the panel background behind the preview, so whatever is behind the panel (the
					-- game world or the map) shows through the see-through title bar and coordinates bar like the real theme.
					-- The mask is the game's own fully see-through texture (spacer) the size of the preview and everything outside
					-- it counts as solid.
					local hole = simplePanel:CreateMaskTexture()
					hole:SetTexture("Interface\\Common\\spacer", "CLAMPTOWHITE", "CLAMPTOWHITE")
					hole:SetAllPoints(frame)
					glassParts.hole = hole

					screen:SetFrameLevel(frame:GetFrameLevel() + 3)

					-- Retro TV: scanlines and a dark vignette on the screen, two knobs, a grille and a power light on the side panel
					for i = 1, 60 do
						local t = Tex(effects, "ARTWORK", 2)
						t:SetHeight(1)
						t:SetColorTexture(0, 0, 0, 0.28)
						scanlines[i] = t
						tvParts[#tvParts + 1] = t
					end
					for i, v in ipairs({{"TOP", "VERTICAL", 0, 0.55}, {"BOTTOM", "VERTICAL", 0.55, 0}, {"LEFT", "HORIZONTAL", 0.55, 0}, {"RIGHT", "HORIZONTAL", 0, 0.55}}) do
						local t = Tex(effects, "ARTWORK", 3)
						t:SetPoint(v[1])
						if v[1] == "TOP" or v[1] == "BOTTOM" then
							t:SetPoint("LEFT"); t:SetPoint("RIGHT"); t:SetHeight(14)
						else
							t:SetPoint("TOP"); t:SetPoint("BOTTOM"); t:SetWidth(18)
						end
						t:SetGradient(v[2], CreateColor(0, 0, 0, v[3]), CreateColor(0, 0, 0, v[4]))
						tvParts[#tvParts + 1] = t
					end
					tvParts.knobs = {}
					for i = 1, 2 do
						local ring = Circle(frame, "ARTWORK", 1, 9)
						ring:SetVertexColor(0.55, 0.42, 0.25)
						local knob = Circle(frame, "ARTWORK", 2, 7)
						knob:SetPoint("CENTER", ring)
						knob:SetVertexColor(0.12, 0.08, 0.05)
						tvParts.knobs[i] = ring
						tvParts[#tvParts + 1] = ring
						tvParts[#tvParts + 1] = knob
					end
					tvParts.grille = {}
					for i = 1, 5 do
						local t = Tex(frame, "ARTWORK", 1)
						t:SetSize(8, 1)
						t:SetColorTexture(0.10, 0.06, 0.03, 1)
						tvParts.grille[i] = t
						tvParts[#tvParts + 1] = t
					end
					local tvLight = Circle(frame, "ARTWORK", 3, 3)
					tvLight:SetVertexColor(1, 0.25, 0.15)
					tvParts.light = tvLight
					tvParts[#tvParts + 1] = tvLight

					-- Handheld: D-pad and a power light on the left, two round buttons and speaker holes on the right
					local padH = Tex(frame, "ARTWORK", 1); padH:SetSize(13, 4)
					local padV = Tex(frame, "ARTWORK", 1); padV:SetSize(4, 13)
					padV:SetPoint("CENTER", padH)
					for i, t in ipairs({padH, padV}) do t:SetColorTexture(0.03, 0.03, 0.04, 1); hhParts[#hhParts + 1] = t end
					hhParts.pad = padH
					hhParts.ab = {}
					for i = 1, 2 do
						local t = Circle(frame, "ARTWORK", 1, 7)
						hhParts.ab[i] = t
						hhParts[#hhParts + 1] = t
					end
					hhParts.holes = {}
					for i = 1, 6 do
						local t = Circle(frame, "ARTWORK", 1, 2)
						t:SetVertexColor(0.02, 0.02, 0.03)
						hhParts.holes[i] = t
						hhParts[#hhParts + 1] = t
					end
					local hhLight = Circle(frame, "ARTWORK", 2, 3)
					hhLight:SetVertexColor(1, 0.15, 0.15)
					hhParts.light = hhLight
					hhParts[#hhParts + 1] = hhLight

					-- Effects driver (set in UpdatePreview for the Handheld and Retro TV themes only, the holder is only shown while
					-- the panel is)
					holder:SetScript("OnHide", function() StopEffects() end)

					built = true
				end

				-- Function to deal a new Gemfall board (random gems, no three in a row so it looks like a fresh game, the gem
				-- kinds table is reused for every deal)
				local kinds = {}
				local function DealGems()
					for c = 1, 8 do
						kinds[c] = kinds[c] or {}
						for r = 1, 8 do
							local k
							repeat
								k = math.random(1, #gemApi.icons)
							until not ((c > 2 and kinds[c - 1][r] == k and kinds[c - 2][r] == k) or (r > 2 and kinds[c][r - 1] == k and kinds[c][r - 2] == k))
							kinds[c][r] = k
							local g, tile = gemApi.icons[k], gemTiles[c][r]
							tile.icon:SetTexture(g[1])
							tile.bg:SetColorTexture(g[2], g[3], g[4], 0.40)
						end
					end
				end

				-- Function to place the Gemfall gems (drop is how far each column still has to fall, 0 to 1). board.placed is the
				-- cell size the gems are resting at (nil while they're falling), so they're only placed again when needed.
				local function PlaceGems(drop)
					local board = gemScreen.board
					local cell = board.cell
					board.placed = not drop and cell or nil
					for c = 1, 8 do
						local fall = drop and drop[c] or 0
						for r = 1, 8 do
							local tile = gemTiles[c][r]
							local y = -(r - 1) * cell + fall * (8 * cell + 4)
							tile.bg:ClearAllPoints()
							tile.bg:SetPoint("TOPLEFT", board, "TOPLEFT", (c - 1) * cell + 0.5, y - 0.5)
							if not drop then
								tile.bg:SetSize(cell - 1, cell - 1)
								tile.icon:SetSize(cell - 2, cell - 2)
							end
						end
					end
				end

				-- Function to play the vertical hold animation (t is the time into it, it lasts 1.4 seconds)
				local function HoldStep(t, elapsed)
					local p, length = holdParts, 1.4
					local h = holdFrame:GetHeight()
					if t >= length or not h then holdFrame:Hide() return true end
					local k = 1 - t / length
					local rolls = 3 * (1 - k * k * k)
					local barH = h * 0.22
					local y = (rolls % 1) * (h + barH) - barH
					p.barTop:ClearAllPoints()
					p.barTop:SetPoint("TOPLEFT", holdFrame, "TOPLEFT", 0, -y)
					p.barTop:SetPoint("TOPRIGHT", holdFrame, "TOPRIGHT", 0, -y)
					p.barTop:SetHeight(barH / 2)
					p.barBottom:SetHeight(barH / 2)
					p.flicker:SetAlpha(math.random() * 0.07 * k)
					p.tear = (p.tear or 0) - elapsed
					if p.tear <= 0 then
						p.tear = 0.04
						for i, tear in ipairs(p.tears) do
							if math.random() < 0.75 * k then
								local ty = math.random() * h
								tear:ClearAllPoints()
								tear:SetPoint("TOPLEFT", holdFrame, "TOPLEFT", 0, -ty)
								tear:SetPoint("TOPRIGHT", holdFrame, "TOPRIGHT", 0, -ty)
								tear:SetHeight(math.random(1, 2))
								if math.random() < 0.5 then tear:SetVertexColor(1, 1, 1, 0.10 + math.random() * 0.15) else tear:SetVertexColor(0, 0, 0, 0.35) end
								tear:Show()
							else
								tear:Hide()
							end
						end
					end
				end

				-- Function to stop any effect that's playing (the next one plays 4 to 8 seconds after one ends, or 2 seconds after
				-- the panel is shown or the theme is changed)
				StopEffects = function(ended)
					eventKind, eventTime = nil, 0
					nextEvent = ended and 4 + math.random() * 4 or 2
					if gemScreen then gemScreen:Hide() end
					if holdFrame then holdFrame:Hide() end
				end

				-- Function to run the effects (Gemfall now and then on the Handheld, the vertical hold now and then on the
				-- Retro TV), runs every frame while the panel is shown with one of those themes
				local gemDrop = {}
				Tick = function(self, elapsed)
					local theme = currentTheme
					if not eventKind then
						nextEvent = nextEvent - elapsed
						if nextEvent > 0 then return end
						eventKind, eventTime = theme.handheld and "gems" or "hold", 0
						if eventKind == "gems" then
							DealGems()
							gemScreen:SetAlpha(0)
							gemScreen:Show()
						else
							holdParts.tear = 0
							holdFrame:Show()
						end
					end
					eventTime = eventTime + elapsed
					local t = eventTime
					if eventKind == "gems" then
						-- Fade in, the columns drop in one after another, the game shows for 2 seconds once they've landed, then
						-- it fades out
						local show = 3.4
						gemScreen:SetAlpha(math.min(1, t / 0.3, (show - t) / 0.5))
						if t < 1.4 then
							for c = 1, 8 do
								local f = math.max(0, math.min(1, (t - 0.2 - (c - 1) * 0.08) / 0.45))
								gemDrop[c] = 1 - f * f
							end
							PlaceGems(gemDrop)
						elseif t < 1.5 then
							PlaceGems()
						end
						if t >= show then StopEffects(true) end
					elseif eventKind == "hold" then
						if HoldStep(t, elapsed) then StopEffects(true) end
					end
				end

				-- Function to show the selected theme
				UpdatePreview = function()
					if not simplePanel:IsShown() then return end
					if not built then Build() end
					local theme = mapThemes[LeaMapsLC["MapTheme"]] or mapThemes[1]
					local accent, bgBottom, bgTop = ThemeColors(theme)
					if theme ~= currentTheme then StopEffects() end
					currentTheme = theme
					holder:SetScript("OnUpdate", (theme.handheld or theme.tv) and Tick or nil)

					-- Size and place the frame (the screen keeps the map's shape, the casing goes round it)
					local pads = theme.pads or {0, 0, 0, 0}
					local pl, pr, pt, pb = pads[1] * padScale, pads[2] * padScale, pads[3] * padScale, pads[4] * padScale
					if theme.handheld then pl, pr = 26, 26 end -- (room for the D-pad and buttons)
					if theme.tv then pr = 16 end -- (room for the knobs)
					local screenW = boxW - pl - pr - 2
					local screenH = titleH + footerH + screenW / 1.5
					if screenH + pt + pb + 2 > boxH then
						screenH = boxH - pt - pb - 2
						screenW = (screenH - titleH - footerH) * 1.5
					end
					local frameW, frameH = screenW + pl + pr + 2, screenH + pt + pb + 2
					frame:ClearAllPoints()
					frame:SetPoint("CENTER", holder)
					frame:SetSize(frameW, frameH)
					screen:ClearAllPoints()
					screen:SetPoint("TOPLEFT", frame, "TOPLEFT", pl + 1, -pt - 1)
					screen:SetSize(screenW, screenH)

					-- Title bar and coordinates bar
					for i, tex in ipairs({titleTex, footerTex}) do
						tex:SetGradient("VERTICAL", bgBottom, bgTop)
					end
					SetRainbow(title, theme.rainbow)
					SetRainbow(footer, theme.rainbow)
					local mapInfo = C_Map.GetMapInfo(previewMapID)
					title.name:SetText(mapInfo and mapInfo.name or "")
					title.name:SetTextColor(0.9, 0.9, 0.9)

					-- Buttons (the flat icons in a bright accent color)
					local brightest = math.max(accent[1], accent[2], accent[3])
					local boost = brightest > 0 and 1 / brightest or 1
					for i, icon in ipairs(buttons) do
						if theme.icon then
							icon:SetVertexColor(theme.icon[1], theme.icon[2], theme.icon[3])
						else
							icon:SetVertexColor(accent[1] * boost, accent[2] * boost, accent[3] * boost)
						end
					end

					-- Edge, rim and border
					screen.edge:SetShown(not theme.glass)
					for i, t in ipairs(glassParts) do t:SetShown(theme.glass == true) end
					-- See-through hole in the panel background (the panel's own textures, not the preview's)
					local wantHole = theme.glass == true
					if wantHole ~= (glassParts.holeOn or false) then
						glassParts.holeOn = wantHole
						for i, region in ipairs({simplePanel:GetRegions()}) do
							if region:GetObjectType() == "Texture" and region ~= glassParts.hole then
								if wantHole then region:AddMaskTexture(glassParts.hole) else region:RemoveMaskTexture(glassParts.hole) end
							end
						end
					end

					-- Casing
					casing:SetShown(theme.handheld or theme.tv or false)
					casingShade:SetShown(theme.handheld or theme.tv or false)
					casingShade:SetGradient("VERTICAL", CreateColor(0, 0, 0, 0.35), CreateColor(0, 0, 0, 0))
					if theme.tv then
						casing:SetColorTexture(0.36, 0.22, 0.11, 1)
					elseif theme.handheld then
						casing:SetColorTexture(0.13, 0.13, 0.15, 1)
					end

					-- Retro TV parts
					if tvParts.shown ~= (theme.tv == true) then -- (only shown or hidden when that changes)
						tvParts.shown = theme.tv == true
						for i, t in ipairs(tvParts) do t:SetShown(tvParts.shown) end
						scanlines.mapH = nil -- (the scanlines below the screen are hidden again below)
					end
					if theme.tv then
						local mapH = screenH - titleH - footerH
						if scanlines.mapH ~= mapH then -- (only laid out when the screen height changes or the parts were shown again)
							scanlines.mapH = mapH
							for i, t in ipairs(scanlines) do
								local y = i * 2
								t:ClearAllPoints()
								t:SetPoint("TOPLEFT", mapArea, "TOPLEFT", 0, -y)
								t:SetPoint("TOPRIGHT", mapArea, "TOPRIGHT", 0, -y)
								t:SetShown(y < mapH)
							end
						end
						local panelX = frameW - pr / 2
						tvParts.knobs[1]:SetPoint("CENTER", frame, "TOPLEFT", panelX, -frameH * 0.22)
						tvParts.knobs[2]:SetPoint("CENTER", frame, "TOPLEFT", panelX, -frameH * 0.40)
						for i, t in ipairs(tvParts.grille) do
							t:SetPoint("CENTER", frame, "TOPLEFT", panelX, -frameH * 0.56 - i * 3)
						end
						tvParts.light:SetPoint("CENTER", frame, "TOPLEFT", panelX, -frameH + 6)
					end

					-- Handheld parts
					if hhParts.shown ~= (theme.handheld == true) then -- (only shown or hidden when that changes)
						hhParts.shown = theme.handheld == true
						for i, t in ipairs(hhParts) do t:SetShown(hhParts.shown) end
					end
					if theme.handheld then
						hhParts.pad:SetPoint("CENTER", frame, "LEFT", pl / 2, 0)
						hhParts.ab[1]:SetPoint("CENTER", frame, "RIGHT", -pr / 2 + 4, 4)
						hhParts.ab[2]:SetPoint("CENTER", frame, "RIGHT", -pr / 2 - 4, -4)
						for i, t in ipairs(hhParts.ab) do t:SetVertexColor(accent[1], accent[2], accent[3]) end
						for i, t in ipairs(hhParts.holes) do
							local col, row = (i - 1) % 3, math.floor((i - 1) / 3)
							t:SetPoint("CENTER", frame, "BOTTOMRIGHT", -pr / 2 - 4 + col * 4, 10 + row * 4)
						end
						hhParts.light:SetPoint("CENTER", frame, "TOPLEFT", pl / 2, -10)
					end

					-- Gemfall board (a square in the middle of the screen, only laid out for the Handheld theme as the gems are
					-- only shown with that theme)
					local mapH = screenH - titleH - footerH
					if theme.handheld then
						local cell = math.floor(math.min(screenW, mapH) / 8)
						gemScreen.board.cell = cell
						gemScreen.board:ClearAllPoints()
						gemScreen.board:SetPoint("CENTER", gemScreen)
						gemScreen.board:SetSize(cell * 8, cell * 8)
						gemScreen.glow:SetSize(cell * 11, cell * 11)
						if gemScreen.board.placed ~= cell then PlaceGems() end
					end

					-- Zone map
					DrawMap(screenW, mapH)
				end

				simplePanel:HookScript("OnShow", function() UpdatePreview() end)
				LeaMapsLC:MakeTx(simplePanel, "Preview", 356, -72)
				simplePanel.UpdatePreview = UpdatePreview
			end)() end

			LeaMapsCB["MapTheme"].onChange = function() ApplyMapTheme() simplePanel.UpdatePreview() end

			-- Back to Main Menu button click
			simplePanel.b:HookScript("OnClick", function()
				simplePanel:Hide()
				LeaMapsLC["PageF"]:Show()
			end)

			-- Reset button click
			simplePanel.r:HookScript("OnClick", function()
				LeaMapsLC["ShowZoneMenu"] = "On"
				LeaMapsLC["MapTheme"] = 1
				ApplyMapTheme()
				if LeaMapsLC.SetZoneMenus then LeaMapsLC.SetZoneMenus() end
				simplePanel:Hide(); simplePanel:Show()
			end)

			-- Show configuration panel when configuration button is clicked
			LeaMapsCB["SimpleMapFrameBtn"]:HookScript("OnClick", function()
				if IsShiftKeyDown() and IsControlKeyDown() then
					-- Preset profile
					LeaMapsLC["ShowZoneMenu"] = "On"
					if LeaMapsLC.SetZoneMenus then LeaMapsLC.SetZoneMenus() end
					LeaMapsLC["MapTheme"] = 1
					ApplyMapTheme()
					if simplePanel:IsShown() then simplePanel:Hide(); simplePanel:Show(); end
				else
					simplePanel:Show()
					LeaMapsLC["PageF"]:Hide()
				end
			end)

		end

		----------------------------------------------------------------------
		-- Show zone menus (simple map frame only)
		----------------------------------------------------------------------

		if LeaMapsLC["SimpleMapFrame"] == "On" and not LeaLockList["SimpleMapFrame"] then

			-- The menus can be turned on and off at any time, including in combat (they only use frames of our own).
			-- Nothing is created until the menus are turned on for the first time.

			local zoneMenusReady, updateZoneMenus

			local function SetupZoneMenus()

				-- Maps are changed with C_Map.OpenWorldMap which fires WORLD_MAP_OPEN. Blizzard's own event handler then changes
				-- the map in secure code so the map is never tainted (calling WorldMapFrame:SetMapID from here would taint it).
				-- C_Map.OpenWorldMap cannot be used in combat so the menus are disabled during combat.

				local continents, continentByID, continentByName = {}, {}, {}
				local selectedContinent, selectedZone, listsBuilt

				-- Create menu holder (in the title bar after the quest count, the map title is hidden while the menus show)
				local titleFrame, titleText = LeaMapsCB["MapTitleFrame"], LeaMapsCB["MapTitleText"]
				local holder = CreateFrame("Frame", nil, titleFrame)
				holder:SetHeight(20)
				holder:SetPoint("LEFT", LeaMapsCB["MapQuestCount"], "RIGHT", 4, 0)
				holder:SetFrameLevel(titleFrame:GetFrameLevel() + 3)
				holder:Hide()

				-- Function to create a divider line (separates the quest count and the menus)
				local function CreateDivider()
					local divider = holder:CreateTexture(nil, "ARTWORK")
					divider:SetColorTexture(0.4, 0.4, 0.4, 1)
					divider:SetSize(1, 12)
					return divider
				end

				-- Function to create a title bar menu button (map name, highlighted on hover)
				local function CreateMenuButton()
					local button = CreateFrame("Button", nil, holder)
					button:SetHeight(20)
					button.Hover = button:CreateTexture(nil, "BACKGROUND")
					button.Hover:SetAllPoints()
					button.Hover:SetColorTexture(1, 1, 1, 0.2)
					button.Hover:Hide()
					button.Text = button:CreateFontString(nil, "OVERLAY", "GameFontNormal")
					button.Text:SetPoint("LEFT", 6, 0)
					button.Text:SetWordWrap(false)
					button.Text:SetJustifyH("LEFT")
					button:SetScript("OnEnter", function(self)
						if self:IsEnabled() then self.Hover:Show() end
					end)
					button:SetScript("OnLeave", function(self)
						self.Hover:Hide()
					end)
					button:SetScript("OnDisable", function(self)
						self.Hover:Hide()
						self.Text:SetTextColor(DISABLED_FONT_COLOR:GetRGB())
					end)
					button:SetScript("OnEnable", function(self)
						self.Text:SetTextColor(NORMAL_FONT_COLOR:GetRGB())
					end)
					return button
				end

				-- Function to set a button's text and fit the button to it (or to a fixed width if given, long names are cut short)
				local function SetButtonText(button, text, fixedWidth)
					button.Text:SetWidth(0)
					button.Text:SetText(text)
					local width = fixedWidth or math.min(button.Text:GetStringWidth(), 200)
					button.Text:SetWidth(width)
					button:SetWidth(width + 12)
				end

				-- Continent menu width (fits the longest continent name so the zone menu stays in the same place)
				local contWidth

				-- Create continent and zone menus (quest count | continent | zone)
				local contDivider = CreateDivider()
				contDivider:SetPoint("LEFT", holder, "LEFT", 4, 0)

				local contMenu = CreateMenuButton()
				contMenu:SetPoint("LEFT", contDivider, "RIGHT", 4, 0)

				local zoneDivider = CreateDivider()
				zoneDivider:SetPoint("LEFT", contMenu, "RIGHT", 4, 0)

				local zoneMenu = CreateMenuButton()
				zoneMenu:SetPoint("LEFT", zoneDivider, "RIGHT", 4, 0)

				-- Give the menu buttons the theme hover color
				mapTheme.menuButtons = {contMenu, zoneMenu}

				-- Function to sort entries by name
				local function SortByName(a, b) return a.name < b.name end

				-- Function to create a list entry (the first zone in each list is the continent itself)
				local function CreateEntry(mapID, name)
					local entry = {mapID = mapID, name = name, zoneByID = {}, zoneByName = {}}
					entry.zones = {{mapID = mapID, name = name}}
					return entry
				end

				-- Dungeon, raid, delve, scenario, battleground, garrison and class hall maps (each list is added to the end of the continent list and
				-- the zone menu lists its maps).  Each map is {map ID to open, map IDs of its other floors and versions}.  Maps marked
				-- new are only in game versions that have the new patch (LeaMapsLC.NewPatch), maps the game doesn't have are left out.
				-- The maps are listed by expansion (x is the expansion ID, the heading is the game's name for the expansion).
				-- Scenarios are the ones in the dungeon finder and use its names (lfg is the dungeon finder ID), maps for one faction
				-- are only listed for that faction.  Class halls are named by class (class is the class ID) and garrisons by faction
				-- (side).
				local mapLists = {
					{name = L["Dungeons"], byExpansion = true, maps = {
						{132, x = 2}, -- Ahn'kahet: The Old Kingdom
						{2097, 2098, 2099, x = 9}, -- Algeth'ar Academy
						{2588, 2589, 2590, x = 11}, -- Altar of Fangs
						{934, 935, x = 7}, -- Atal'Dazar
						{256, 257, x = 1}, -- Auchenai Crypts
						{593, x = 5}, -- Auchindoun
						{157, 158, 159, x = 2}, -- Azjol-Nerub
						{751, 752, 753, 754, 755, 756, x = 6}, -- Black Rook Hold
						{221, 222, 223, x = 0}, -- Blackfathom Deeps
						{283, 284, x = 3}, -- Blackrock Caverns
						{242, 243, x = 0}, -- Blackrock Depths
						{250, 251, 252, 253, 254, 255, x = 0}, -- Blackrock Spire
						{573, x = 5}, -- Bloodmaul Slag Mines
						{2096, 2106, x = 9}, -- Brackenhide Hollow
						{845, 846, 847, 848, 849, x = 6}, -- Cathedral of Eternal Night
						{2335, x = 10}, -- Cinderbrew Meadery
						{2357, 2358, x = 10}, -- City of Echoes
						{2343, 2344, x = 10}, -- City of Threads
						{761, 762, 763, x = 6}, -- Court of Stars
						{2303, x = 10}, -- Darkflame Cleft
						{1609, 1610, 1611, x = 7}, -- Darkmaul Citadel
						{2198, 2190, 2191, 2192, 2193, 2194, 2195, 2196, 2197, x = 9}, -- Dawn of the Infinite
						{1680, 1677, 1678, 1679, x = 8}, -- De Other Side
						{2564, 2513, 2514, x = 11}, -- Den of Nalorakk
						{235, 236, 237, 238, 239, 240, x = 0}, -- Dire Maul
						{160, 161, x = 2}, -- Drak'Tharon Keep
						{2449, x = 10}, -- Eco-Dome Al'dani
						{401, 402, 403, 404, 405, 406, x = 3}, -- End Time
						{936, x = 7}, -- Freehold
						{437, 438, x = 4}, -- Gate of the Setting Sun
						{226, 227, 228, 229, x = 0}, -- Gnomeregan
						{293, x = 3}, -- Grim Batol
						{606, 607, 608, 609, x = 5}, -- Grimrail Depot
						{154, x = 2}, -- Gundrak
						{1663, 1664, 1665, x = 8}, -- Halls of Atonement
						{2082, 2083, x = 9}, -- Halls Of Infusion
						{138, 139, x = 2}, -- Halls of Lightning
						{297, 298, 299, x = 3}, -- Halls of Origination
						{185, x = 2}, -- Halls of Reflection
						{140, x = 2}, -- Halls of Stone
						{703, 704, 705, x = 6}, -- Halls of Valor
						{347, x = 1}, -- Hellfire Ramparts
						{706, 707, 708, x = 6}, -- Helmouth Cliffs
						{399, 400, x = 3}, -- Hour of Twilight
						{595, x = 5}, -- Iron Docks
						{809, 810, 811, 812, 813, 814, 815, 816, 817, 818, 819, 820, 821, 822, x = 6}, -- Karazhan
						{1004, x = 7}, -- Kings' Rest
						{306, 307, 308, 309, x = 0}, -- Legacy of Scholomance
						{348, 349, 2511, 2515, 2516, 2517, 2518, 2519, 2520, x = 1}, -- Magisters' Terrace
						{2501, x = 11}, -- Maisara Caverns
						{272, x = 1}, -- Mana-Tombs
						{280, 281, x = 0}, -- Maraudon
						{1490, 1491, 1493, 1494, 1497, x = 7}, -- Mechagon
						{1669, x = 8}, -- Mists of Tirna Scithe
						{453, 454, 455, x = 4}, -- Mogu'shan Palace
						{2433, 2434, 2435, x = 11}, -- Murder Row
						{2080, 2081, x = 9}, -- Neltharus
						{2556, x = 11}, -- Nexus Point Xenas
						{2387, 2388, x = 10}, -- Operation: Floodgate
						{1674, 1697, x = 8}, -- Plaguefall
						{2308, 2309, x = 10}, -- Priory of the Sacred Flame
						{213, x = 0}, -- Ragefire Chasm
						{300, x = 0}, -- Razorfen Downs
						{301, x = 0}, -- Razorfen Kraul
						{2095, 2094, x = 9}, -- Ruby Life Pools
						{1675, 1676, x = 8}, -- Sanguine Depths
						{431, 432, x = 0}, -- Scarlet Halls
						{302, 303, 304, 305, 435, 436, x = 0}, -- Scarlet Monastery
						{476, 477, 478, 479, x = 0}, -- Scholomance
						{258, 259, x = 1}, -- Sethekk Halls
						{443, 444, 445, 446, x = 4}, -- Shado-Pan Monastery
						{260, x = 1}, -- Shadow Labyrinth
						{310, 311, 312, 313, 314, 315, 316, x = 0}, -- Shadowfang Keep
						{574, 575, 576, x = 5}, -- Shadowmoon Burial Grounds
						{1040, x = 7}, -- Shrine of the Storm
						{1162, x = 7}, -- Siege of Boralus
						{457, 458, 459, x = 4}, -- Siege of Niuzao Temple
						{601, 602, x = 5}, -- Skyreach
						{1692, 1693, 1694, 1695, x = 8}, -- Spires Of Ascension
						{439, 440, 441, 442, x = 4}, -- Stormstout Brewery
						{317, 318, x = 0}, -- Stratholme
						{1989, 1990, 1991, 1992, 1993, 1995, 1996, 1997, x = 8}, -- Tazavesh, the Veiled Market
						{1038, 1043, x = 7}, -- Temple of Sethraliss
						{429, 430, x = 4}, -- Temple of the Jade Serpent
						{269, 270, 271, x = 1}, -- The Arcatraz
						{749, x = 6}, -- The Arcway
						{2073, 2074, 2075, 2076, 2077, x = 9}, -- The Azure Vault
						{2500, x = 11}, -- The Blinding Vale
						{261, x = 1}, -- The Blood Furnace
						{266, x = 1}, -- The Botanica
						{130, 131, x = 2}, -- The Culling of Stratholme
						{2359, x = 10}, -- The Dawnbreaker
						{291, 292, x = 0}, -- The Deadmines
						{620, 621, x = 5}, -- The Everbloom
						{183, x = 2}, -- The Forge of Souls
						{267, 268, x = 1}, -- The Mechanar
						{1666, 1667, 1668, x = 8}, -- The Necrotic Wake
						{129, 370, x = 2}, -- The Nexus
						{2093, x = 9}, -- The Nokhud Offensive
						{143, 144, 145, 146, x = 2}, -- The Oculus
						{2315, 2316, 2317, 2318, 2319, 2320, x = 10}, -- The Rookery
						{246, x = 1}, -- The Shattered Halls
						{265, x = 1}, -- The Slave Pens
						{263, 264, x = 1}, -- The Steamvault
						{225, x = 0}, -- The Stockade
						{324, x = 3}, -- The Stonecore
						{2341, x = 10}, -- The Stonevault
						{220, x = 0}, -- The Temple of Atal'Hakkar
						{262, x = 1}, -- The Underbog
						{1042, x = 7}, -- The Underrot
						{168, x = 2}, -- The Violet Hold
						{325, x = 3}, -- The Vortex Pinnacle
						{1683, 1684, 1685, 1686, 1687, x = 8}, -- Theater of Pain
						{2693, 2694, x = 11, new = true}, -- Thraegar's Stand (12.2.0)
						{322, 323, x = 3}, -- Throne of the Tides
						{975, 976, 977, 978, 979, 980, x = 7}, -- Tol Dagor
						{171, x = 2}, -- Trial of the Champion
						{230, 231, x = 0}, -- Uldaman
						{2071, 2072, x = 9}, -- Uldaman: Legacy of Tyr
						{616, 617, 618, x = 5}, -- Upper Blackrock Spire
						{133, 134, 135, x = 2}, -- Utgarde Keep
						{136, 137, x = 2}, -- Utgarde Pinnacle
						{710, 711, 712, x = 6}, -- Vault of the Wardens
						{732, x = 6}, -- Violet Hold
						{2574, 2572, 2573, x = 11}, -- Voidscar Arena
						{279, x = 0}, -- Wailing Caverns
						{1016, 1015, 1017, 1018, 1029, x = 7}, -- Waycrest Manor
						{2492, 2493, 2494, 2496, 2497, 2498, 2499, x = 11}, -- Windrunner Spire
					}},
					{name = L["Raids"], byExpansion = true, maps = {
						{2166, 2167, 2168, 2169, 2170, x = 9}, -- Aberrus, the Shadowed Crucible
						{319, 320, 321, x = 0}, -- Ahn'Qiraj
						{2232, 2233, 2234, 2235, 2236, 2237, 2238, 2240, 2244, x = 9}, -- Amirdrassil
						{909, 910, 911, 912, 913, 914, 915, 916, 917, 918, 919, 920, x = 6}, -- Antorus, the Burning Throne
						{282, x = 3}, -- Baradin Hold
						{1352, 1353, 1354, 1356, 1357, 1358, 1364, 1367, x = 7}, -- Battle of Dazar'alor
						{340, 339, 341, 342, 343, 344, 345, 346, x = 1}, -- Black Temple
						{2363, 2362, x = 0}, -- Blackrock Depths
						{596, 597, 598, 599, 600, x = 5}, -- Blackrock Foundry
						{285, 286, x = 3}, -- Blackwing Descent
						{287, 288, 289, 290, x = 0}, -- Blackwing Lair
						{2720, x = 11, new = true}, -- Calibration Chamber (12.2.0)
						{1735, 1744, 1745, 1746, 1747, 1748, 1750, x = 8}, -- Castle Nathria
						{1552, 1553, 1554, 1555, 1557, x = 7}, -- Caverns of Time
						{1345, 1346, x = 7}, -- Crucible of Storms
						{409, 410, 411, 412, 413, 414, 415, x = 3}, -- Dragon Soul
						{367, 368, 369, x = 3}, -- Firelands
						{2698, x = 11, new = true}, -- Gearhold (12.2.0)
						{330, x = 1}, -- Gruul's Lair
						{474, 475, x = 4}, -- Heart of Fear
						{661, 662, 663, 664, 665, 666, 667, 668, 669, 670, x = 5}, -- Hellfire Citadel
						{610, 611, 612, 613, 614, 615, x = 5}, -- Highmaul
						{186, 187, 188, 189, 190, 191, 192, 193, x = 2}, -- Icecrown Citadel
						{350, 351, 352, 353, 354, 355, 356, 357, 358, 359, 360, 361, 362, 363, 364, 365, 366, x = 1}, -- Karazhan
						{331, x = 1}, -- Magtheridon's Lair
						{2460, 2461, 2462, 2463, 2464, 2465, 2466, 2467, 2468, 2469, 2470, 2471, x = 10}, -- Manaforge Omega
						{2533, 2534, x = 11}, -- March on Quel'Danas
						{471, 472, 473, x = 4}, -- Mogu'shan Vaults
						{232, x = 0}, -- Molten Core
						{162, 163, 164, 165, 166, 167, x = 2}, -- Naxxramas
						{2292, 2291, 2293, 2294, 2295, 2296, x = 10}, -- Nerub-ar Palace
						{1580, 1581, 1582, 1590, 1591, 1592, 1593, 1594, 1595, 1596, 1597, x = 7}, -- Ny'alotha
						{248, x = 0}, -- Onyxia's Lair
						{1998, 1999, 2000, 2001, 2002, 2003, 2004, x = 8}, -- Sanctum of Domination
						{2047, 2048, 2049, 2050, 2051, 2052, 2061, x = 8}, -- Sepulcher of the First Ones
						{332, x = 1}, -- Serpentshrine Cavern
						{556, 557, 558, 559, 560, 561, 562, 563, 564, 565, 566, 567, 568, 569, 570, x = 4}, -- Siege of Orgrimmar
						{2427, x = 11}, -- Sporefall
						{335, 336, x = 1}, -- Sunwell Plateau
						{334, x = 1}, -- Tempest Keep
						{294, 295, 296, x = 3}, -- The Bastion of Twilight
						{2531, 2532, x = 11}, -- The Dreamrift
						{777, 778, 779, 780, 781, 782, 783, 784, 785, 786, 787, 788, 789, x = 6}, -- The Emerald Nightmare
						{1512, 1513, 1514, 1515, 1516, 1517, 1518, 1519, 1520, x = 7}, -- The Eternal Palace
						{141, x = 2}, -- The Eye of Eternity
						{764, 765, 766, 767, 768, 769, 770, 771, 772, x = 6}, -- The Nighthold
						{2632, x = 11}, -- The Tidebound Grotto
						{2670, 2669, x = 11}, -- The Unbinding of Kith'ix
						{2606, 2607, 2608, 2609, 2610, x = 11}, -- The Venomous Abyss
						{2529, 2530, x = 11}, -- The Voidspire
						{2705, 2706, 2707, 2708, 2709, 2710, 2711, 2713, x = 11, new = true}, -- The Worldcore (12.2.0)
						{328, x = 3}, -- Throne of the Four Winds
						{508, 509, 510, 511, 512, 513, 514, 515, x = 4}, -- Throne of Thunder
						{850, 851, 852, 853, 854, 855, 856, x = 6}, -- Tomb of Sargeras
						{172, 173, x = 2}, -- Trial of the Crusader
						{806, 807, 808, x = 6}, -- Trial of Valor
						{1148, 1149, 1150, 1151, 1152, 1153, 1154, 1155, x = 7}, -- Uldir
						{147, 148, 149, 150, 151, 152, x = 2}, -- Ulduar
						{2406, 2407, 2408, 2409, 2411, 2428, x = 10}, -- Undermine
						{156, x = 2}, -- Vault of Archavon
						{2119, 2120, 2121, 2122, 2123, 2124, 2125, 2126, x = 9}, -- Vault of the Incarnates
					}},
					{name = L["Delves"], byExpansion = true, maps = {
						{2453, 2452, 2454, 2455, 2476, x = 10}, -- Archival Assault
						{2535, x = 11}, -- Atal'Aman
						{2547, 2577, 2578, x = 11}, -- Collegiate Calamity
						{2728, 2729, x = 11, new = true}, -- Coreway Descent (12.2.0)
						{2304, x = 10}, -- DarkFlame Cleft
						{2426, 2425, x = 10}, -- Demolition Dome
						{2269, x = 10}, -- Earthcrawl Mines
						{2396, x = 10}, -- Excavation Site 9
						{2249, x = 10}, -- Fungal Folly
						{2635, x = 11}, -- Gnarldor Isle
						{2505, 2575, x = 11}, -- Gulf of Memory
						{2250, x = 10}, -- Kriegval's Rest
						{2312, x = 10}, -- Mycomancer Cavern
						{2277, x = 10}, -- Nightfall Sanctum
						{2545, x = 11}, -- Parhelion Plaza
						{2502, x = 11}, -- Shadow Enclave
						{2506, x = 11}, -- Shadowguard Point
						{2423, 2420, 2421, 2422, x = 10}, -- Sidestreet Sluice
						{2310, x = 10}, -- Skittering Breach
						{2528, 2571, x = 11}, -- Sunkiller Sanctum
						{2259, 2314, x = 10}, -- Tak-Rethan Abyss
						{2525, x = 11}, -- The Darkway
						{2302, x = 10}, -- The Dread Pit
						{2647, 2648, x = 11}, -- The Labyrinth of Kindo'jan
						{2727, x = 11, new = true}, -- The Letting Chamber (12.2.0)
						{2300, 2301, x = 10}, -- The Sinkhole
						{2313, 2347, x = 10}, -- The Spiral Weave
						{2299, x = 10}, -- The Underkeep
						{2251, x = 10}, -- The Waterworks
						{2507, x = 11}, -- Torment's Rise
						{2503, 2504, x = 11}, -- Twilight Crypts
						{2634, x = 11}, -- Venomfall Deeps
						{2484, x = 10}, -- Voidrazor Sanctuary
						{2348, x = 10}, -- Zekvir's Lair
					}},
					{name = L["Scenarios"], byExpansion = true, maps = {
						{447, lfg = 517, x = 4}, -- A Brewing Storm
						{487, lfg = 589, x = 4}, -- A Little Patience
						{480, lfg = 511, x = 4}, -- Arena of Annihilation
						{451, lfg = 537, x = 4}, -- Assault on Zan'vess
						{524, lfg = 654, x = 4}, -- Battle on the High Seas
						{523, lfg = 646, x = 4}, -- Blood in the Snow
						{452, lfg = 539, x = 4}, -- Brewmoon Festival
						{481, 482, lfg = 504, x = 4}, -- Crypt of Forgotten Kings
						{488, 489, lfg = 586, x = 4}, -- Dagger in the Dark
						{520, 521, lfg = 647, x = 4}, -- Dark Heart of Pandaria
						{498, lfg = 595, faction = "Horde", x = 4}, -- Domination Point
						{448, lfg = 492, x = 4}, -- Greenstone Village
						{486, lfg = 590, faction = "Alliance", x = 4}, -- Lion's Landing
						{522, lfg = 649, x = 4}, -- The Secrets of Ragefire
						{483, lfg = 566, faction = "Alliance", x = 4}, -- Theramore's Fall (Alliance)
						{416, lfg = 567, faction = "Horde", x = 4}, -- Theramore's Fall (Horde)
						{450, lfg = 499, x = 4}, -- Unga Ingoo
					}},
					{name = L["Battlegrounds"], byExpansion = true, maps = {
						{91, 1537, x = 0}, -- Alterac Valley (and Korrak's Revenge)
						{1366, 93, 837, 1383, x = 0}, -- Arathi Basin (and the classic, winter and comp stomp versions)
						{1339, 92, x = 0}, -- Warsong Gulch (and the classic version)
						{112, 397, x = 1}, -- Eye of the Storm (and the rated version)
						{1334, x = 2}, -- Battle for Wintergrasp
						{169, x = 2}, -- Isle of Conquest
						{128, x = 2}, -- Strand of the Ancients
						{275, x = 3}, -- The Battle for Gilneas
						{206, x = 3}, -- Twin Peaks
						{1576, 519, x = 4}, -- Deepwind Gorge (and the legacy version)
						{423, x = 4}, -- Silvershard Mines
						{417, x = 4}, -- Temple of Kotmogu
						{1478, x = 5}, -- Ashran
						{907, x = 7}, -- Seething Shore
						{2345, x = 10}, -- Deephaul Ravine
						{2397, x = 11}, -- Slayer's Rise
					}},
					{name = L["Garrisons and class halls"], byExpansion = true, maps = {
						{582, 579, 580, 581, side = "Alliance", x = 5}, -- Lunarfall
						{590, 585, 586, 587, side = "Horde", x = 5}, -- Frostwall
						{647, 648, class = 6, x = 6}, -- Acherus: The Ebon Hold (Death Knight)
						{719, 720, 721, class = 12, x = 6}, -- Mardum, the Shattered Abyss (Demon Hunter)
						{747, class = 11, x = 6}, -- The Dreamgrove (Druid)
						{739, class = 3, x = 6}, -- Trueshot Lodge (Hunter)
						{734, 735, class = 8, x = 6}, -- Hall of the Guardian (Mage)
						{709, class = 10, x = 6}, -- The Wandering Isle (Monk)
						{24, class = 2, x = 6}, -- Light's Hope Chapel (Paladin)
						{702, class = 5, x = 6}, -- Netherlight Temple (Priest)
						{626, class = 4, x = 6}, -- The Hall of Shadows (Rogue)
						{726, class = 7, x = 6}, -- The Maelstrom (Shaman)
						{717, class = 9, x = 6}, -- Dreadscar Rift (Warlock)
						{695, class = 1, x = 6}, -- Skyhold (Warrior)
					}},
				}

				-- Lookups by map ID for the dungeon, raid, delve, scenario, battleground, garrison and class hall lists (the list and the map)
				local listByMap, listMapByMap = {}, {}

				-- Function to sort maps by expansion, then by name
				local function SortByExpansion(a, b)
					if a.x ~= b.x then return (a.x or 99) < (b.x or 99) end
					return a.name < b.name
				end

				-- Function to get the name of a map in the lists (the dungeon finder name, class name or faction name if it has one,
				-- otherwise the map name)
				local function GetListMapName(map, info)
					local name
					if map.lfg then
						name = GetLFGDungeonInfo(map.lfg)
					elseif map.class then
						local classInfo = C_CreatureInfo.GetClassInfo(map.class)
						name = classInfo and classInfo.className
					elseif map.side then
						name = map.side == "Alliance" and FACTION_ALLIANCE or FACTION_HORDE
					end
					if not name or name == "" then name = info.name end
					return name
				end

				-- Function to build the continent and zone lists (done once, the first time the map is shown)
				local extraZones = {} -- [map ID] = {continent, zone} for maps added to a continent's zone list that are not its children
				local function BuildLists()
					listsBuilt = true

					-- Continents (top-level continents in Cosmic and Azeroth, duplicate names keep the one with the most zones)
					local children = {}
					for i, rootID in ipairs({946, 947}) do
						local list = C_Map.GetMapChildrenInfo(rootID)
						if list then
							for j, info in ipairs(list) do
								if info.mapID ~= 947 and (info.mapType == Enum.UIMapType.Continent or info.mapType == Enum.UIMapType.World) then
									children[#children + 1] = info
								end
							end
						end
					end
					do
						for i, info in ipairs(children) do
							local entry = CreateEntry(info.mapID, info.name)
							local zones = C_Map.GetMapChildrenInfo(info.mapID, Enum.UIMapType.Zone)
							if zones then
								local list = {}
								for j, zoneInfo in ipairs(zones) do
									-- Duplicate zone names (such as phased versions) keep the lowest map ID
									local existing = entry.zoneByName[zoneInfo.name]
									if not existing then
										local zone = {mapID = zoneInfo.mapID, name = zoneInfo.name}
										list[#list + 1] = zone
										entry.zoneByName[zoneInfo.name] = zone
										entry.zoneByID[zoneInfo.mapID] = zone
									elseif zoneInfo.mapID < existing.mapID then
										entry.zoneByID[existing.mapID] = nil
										existing.mapID = zoneInfo.mapID
										entry.zoneByID[zoneInfo.mapID] = existing
									end
								end
								table.sort(list, SortByName)
								for j = 1, #list do
									entry.zones[#entry.zones + 1] = list[j]
								end
								-- Regions that the game files as a continent inside this one (such as Quel'Thalas in Eastern Kingdoms and
								-- Argus in Broken Isles) are listed after the zones under a heading with the region's name: the region
								-- map, then its own zones. A zone with the same name as one already listed is left out (such as the
								-- Midnight Eversong Woods, which is shown on the Quel'Thalas map, as the older Eversong Woods is still
								-- used). The zone menu shows entry.menu (the zones with the headings) and entry.zones has the zones only.
								local regions = C_Map.GetMapChildrenInfo(info.mapID, Enum.UIMapType.Continent)
								if regions then
									for j, regionInfo in ipairs(regions) do
										if regionInfo.parentMapID == info.mapID and not entry.zoneByName[regionInfo.name] then
											local regionZones = {}
											for k, zoneInfo in ipairs(C_Map.GetMapChildrenInfo(regionInfo.mapID, Enum.UIMapType.Zone) or {}) do
												if zoneInfo.parentMapID == regionInfo.mapID and not entry.zoneByName[zoneInfo.name] then
													local zone = {mapID = zoneInfo.mapID, name = zoneInfo.name}
													regionZones[#regionZones + 1] = zone
													entry.zoneByName[zoneInfo.name] = zone
													entry.zoneByID[zoneInfo.mapID] = zone
												end
											end
											table.sort(regionZones, SortByName)
											local region = {mapID = regionInfo.mapID, name = regionInfo.name}
											entry.zoneByName[regionInfo.name] = region
											entry.zoneByID[regionInfo.mapID] = region
											if not entry.menu then
												entry.menu = {}
												for k = 1, #entry.zones do entry.menu[k] = entry.zones[k] end
											end
											entry.menu[#entry.menu + 1] = {name = "", isBlank = true}
											entry.menu[#entry.menu + 1] = {name = regionInfo.name, isHeading = true}
											entry.menu[#entry.menu + 1] = region
											entry.zones[#entry.zones + 1] = region
											for k = 1, #regionZones do
												entry.menu[#entry.menu + 1] = regionZones[k]
												entry.zones[#entry.zones + 1] = regionZones[k]
											end
										end
									end
								end
							end
							if #entry.zones > 1 then
								local existing = continentByName[info.name]
								if not existing or #entry.zones > #existing.zones then
									continentByName[info.name] = entry
								end
							end
						end
					end
					for name, entry in pairs(continentByName) do
						continents[#continents + 1] = entry
						continentByID[entry.mapID] = entry
					end

					-- Continents are in the order of the expansions that added them (any other continent goes after them, by name)
					local continentOrder = {
						[13] = 1,		-- Eastern Kingdoms
						[12] = 2,		-- Kalimdor
						[101] = 3,		-- Outland
						[113] = 4,		-- Northrend
						[948] = 5,		-- The Maelstrom
						[424] = 6,		-- Pandaria
						[572] = 7,		-- Draenor
						[619] = 8,		-- Broken Isles
						[876] = 9,		-- Kul Tiras
						[875] = 10,		-- Zandalar
						[1550] = 11,	-- The Shadowlands
						[1978] = 12,	-- Dragon Isles
						[2274] = 13,	-- Khaz Algar
					}
					table.sort(continents, function(a, b)
						local orderA, orderB = continentOrder[a.mapID] or 99, continentOrder[b.mapID] or 99
						if orderA ~= orderB then return orderA < orderB end
						return a.name < b.name
					end)

					-- The Wandering Isle (the pandaren starting zone) is added to the end of the Pandaria zone list (the game puts its
					-- map under Azeroth instead of a continent so no continent list has it)
					local pandariaInfo, info = C_Map.GetMapInfo(424), C_Map.GetMapInfo(378)
					local pandaria = continentByID[424] or (pandariaInfo and continentByName[pandariaInfo.name])
					if pandaria and info then
						local zone = {mapID = 378, name = info.name}
						pandaria.zones[#pandaria.zones + 1] = zone
						extraZones[378] = {pandaria, zone}
					end

					-- Azeroth and Cosmic go at the end (they have no zones)
					for i, mapID in ipairs({947, 946}) do
						local info = C_Map.GetMapInfo(mapID)
						if info then
							local entry = CreateEntry(mapID, info.name)
							continents[#continents + 1] = entry
							continentByID[mapID] = entry
						end
					end

					-- Dungeon, raid, delve, scenario, battleground, garrison and class hall lists go after them, under a line (maps with the
					-- same name keep the first, lists with no maps are left out)
					continents[#continents + 1] = {name = "", isLine = true}
					for i, list in ipairs(mapLists) do
						local entry = {name = list.name, isMapList = true, zoneByID = {}, zoneByName = {}, zones = {}}
						for j, map in ipairs(list.maps) do
							if (not map.new or LeaMapsLC.NewPatch) and (not map.faction or map.faction == playerFaction) then
								local mapID = map[1]
								local info = C_Map.GetMapInfo(mapID)
								if info and C_Map.MapHasArt(mapID) then
									local name = GetListMapName(map, info)
									if name and name ~= "" then
										local zone = entry.zoneByName[name]
										if not zone then
											zone = {mapID = mapID, name = name, x = map.x}
											entry.zones[#entry.zones + 1] = zone
											entry.zoneByName[name] = zone
										end
										for k = 1, #map do
											if not listByMap[map[k]] then
												listByMap[map[k]], listMapByMap[map[k]] = entry, zone
											end
										end
									end
								end
							end
						end
						if #entry.zones > 0 then
							entry.firstZone = nil
							if list.byExpansion then
								-- Sorted by expansion with a heading for each expansion (and a blank line before each heading
								-- but the first, headings and blank lines can't be chosen)
								table.sort(entry.zones, SortByExpansion)
								local zones, lastX = {}, nil
								for k, zone in ipairs(entry.zones) do
									if zone.x ~= lastX then
										if k > 1 then zones[#zones + 1] = {name = "", isBlank = true} end
										zones[#zones + 1] = {name = _G["EXPANSION_NAME" .. tostring(zone.x)] or UNKNOWN, isHeading = true}
										lastX = zone.x
									end
									zones[#zones + 1] = zone
									entry.firstZone = entry.firstZone or zone
								end
								entry.zones = zones
							else
								table.sort(entry.zones, SortByName)
								entry.firstZone = entry.zones[1]
							end
							continents[#continents + 1] = entry
						end
					end
					if continents[#continents].isLine then continents[#continents] = nil end

				end

				-- Function to find the continent and zone for a map (walks up the map parents, a dungeon, raid, delve, scenario,
				-- battleground, garrison or class hall map, or a map inside one, shows its list and the map)
				local function LookupSelection(mapID)
					local extra = extraZones[mapID]
					if extra then return extra[1], extra[2] end
					local path, below = {}, nil -- (the maps walked through, the first listed one is shown, such as Harandar rather than Quel'Thalas)
					for i = 1, 20 do
						local info = mapID and C_Map.GetMapInfo(mapID)
						if not info then return end
						if listByMap[mapID] then return listByMap[mapID], listMapByMap[mapID] end
						local continent = continentByID[mapID] or ((info.mapType == Enum.UIMapType.Continent or info.mapType == Enum.UIMapType.World) and continentByName[info.name])
						if continent then
							for j = 1, #path do
								local zone = continent.zoneByID[path[j]]
								if zone then return continent, zone end
							end
							local zone = below and continent.zoneByName[below.name] or continent.zones[1]
							return continent, zone
						end
						path[#path + 1] = mapID
						below = info
						mapID = info.parentMapID
					end
				end

				-- Function to find the continent and zone for a map (the result for each map is kept as map parents don't change)
				local foundContinent, foundZone = {}, {}
				local function FindSelection(mapID)
					if not mapID then return end
					local continent = foundContinent[mapID]
					if continent == nil then
						continent, foundZone[mapID] = LookupSelection(mapID)
						continent = continent or false
						foundContinent[mapID] = continent
					end
					if continent then return continent, foundZone[mapID] end
				end

				-- Function to change the map (taint-free, not available in combat)
				local function OpenMap(mapID)
					if InCombatLockdown() then return end
					if mapID and mapID ~= WorldMapFrame:GetMapID() then
						C_Map.OpenWorldMap(mapID)
					end
				end

				-- Continent and zone lists (see LeaMapsLC:CreatePopupList, colors are set by the map theme)
				local popup = LeaMapsLC:CreatePopupList(WorldMapFrame)
				mapTheme.popup = popup
				if ApplyMapTheme then ApplyMapTheme() end
				local function IsCurrentContinent(entry) return entry == selectedContinent end
				local function IsCurrentZone(entry) return entry == selectedZone end
				-- Function to choose a list entry (a dungeon, raid, delve, scenario, battleground, garrison or class hall list shows the last map
				-- shown from it, or the first map)
				local function ChooseMap(entry)
					if entry.isMapList then
						local zone = entry.lastZone or entry.firstZone
						if zone then OpenMap(zone.mapID) end
					else
						OpenMap(entry.mapID)
					end
				end

				-- Open or close the lists when the menu buttons are clicked
				contMenu:SetScript("OnClick", function(self)
					if InCombatLockdown() then return end
					popup:Toggle(self, continents, IsCurrentContinent, ChooseMap, "TOPLEFT", "BOTTOMLEFT", 0, -2)
				end)

				zoneMenu:SetScript("OnClick", function(self)
					if InCombatLockdown() or not selectedContinent then return end
					popup:Toggle(self, selectedContinent.menu or selectedContinent.zones, IsCurrentZone, ChooseMap, "TOPLEFT", "BOTTOMLEFT", 0, -2)
				end)

				-- Function to enable or disable the menus (they are disabled in combat, the buttons are only changed when that
				-- changes)
				local menusEnabled
				local function SetMenusEnabled(inCombat)
					if inCombat then popup:Close() end
					if menusEnabled == not inCombat then return end
					menusEnabled = not inCombat
					contMenu:SetEnabled(menusEnabled)
					zoneMenu:SetEnabled(menusEnabled)
				end

				-- Function to hide the menus (the map title shows instead)
				local function HideMenus()
					popup:Close()
					holder:Hide()
					titleText:SetAlpha(1)
				end

				-- Function to update the menus to match the map that is showing
				local function UpdateMenus()
					-- Menus turned off
					if LeaMapsLC["ShowZoneMenu"] ~= "On" then
						HideMenus()
						return
					end
					-- Build lists the first time they are needed while the map is showing
					if not listsBuilt then
						if not WorldMapFrame:IsShown() then return end
						BuildLists()
					end
					selectedContinent, selectedZone = FindSelection(WorldMapFrame:GetMapID())
					if not selectedContinent then
						HideMenus()
						return
					end

					-- Continent menu, then the zone menu if the continent has zones (it says Zones while the continent map shows).
					-- Nothing more is done if the menus already show this, such as when the map is shown again (the menus are
					-- enabled and disabled by the combat events below).
					popup:Close()
					if holder:IsShown() and holder.shownContinent == selectedContinent and holder.shownZone == selectedZone
					and holder.shownWidth == contWidth then
						return
					end
					if not contWidth then
						contWidth = 0
						for i = 1, #continents do
							contMenu.Text:SetWidth(0)
							contMenu.Text:SetText(continents[i].name)
							contWidth = math.max(contWidth, contMenu.Text:GetStringWidth())
						end
						contWidth = math.min(math.ceil(contWidth), 200)
					end
					holder.shownContinent, holder.shownZone, holder.shownWidth = selectedContinent, selectedZone, contWidth
					SetButtonText(contMenu, selectedContinent.name, contWidth)
					if selectedContinent.isMapList then selectedContinent.lastZone = selectedZone end
					if #selectedContinent.zones > 1 or selectedContinent.isMapList then
						if selectedZone and (selectedContinent.isMapList or selectedZone ~= selectedContinent.zones[1]) then
							SetButtonText(zoneMenu, selectedZone.name)
						else
							SetButtonText(zoneMenu, L["Zones"])
						end
						zoneDivider:Show()
						zoneMenu:Show()
						holder:SetWidth(9 + contMenu:GetWidth() + 9 + zoneMenu:GetWidth())
					else
						zoneDivider:Hide()
						zoneMenu:Hide()
						holder:SetWidth(9 + contMenu:GetWidth())
					end

					-- Show the menus in place of the map title
					titleText:SetAlpha(0)
					holder:Show()
					SetMenusEnabled(InCombatLockdown())
				end

				-- Update menus when the map changes (runs after Blizzard's code has finished)
				hooksecurefunc(WorldMapFrame, "OnMapChanged", UpdateMenus)

				-- Update menus when the map is shown
				WorldMapFrame:HookScript("OnShow", UpdateMenus)

				-- Disable menus during combat
				holder:RegisterEvent("PLAYER_REGEN_DISABLED")
				holder:RegisterEvent("PLAYER_REGEN_ENABLED")
				holder:SetScript("OnEvent", function(self, event)
					-- (nothing to do while the menus are hidden, they're enabled or disabled when they're shown, see UpdateMenus)
					if not self:IsShown() then return end
					SetMenusEnabled(event == "PLAYER_REGEN_DISABLED")
				end)

				updateZoneMenus = UpdateMenus

			end

			-- Function to turn the menus on or off
			local function SetZoneMenus()
				if LeaMapsLC["ShowZoneMenu"] == "On" and not zoneMenusReady then
					zoneMenusReady = true
					SetupZoneMenus()
				end
				if updateZoneMenus then updateZoneMenus() end
			end

			-- Set menus when the option is clicked (and from the panel reset button) and on startup
			LeaMapsCB["ShowZoneMenu"]:HookScript("OnClick", SetZoneMenus)
			LeaMapsLC.SetZoneMenus = SetZoneMenus
			SetZoneMenus()

		end

		----------------------------------------------------------------------
		-- Hide filter reset button
		----------------------------------------------------------------------

		-- The option doesn't need a reload. The filter button's reset button, filter counter and counter banner are made
		-- invisible and stop taking the mouse. Only their alpha and mouse setting are changed (the game only shows and hides
		-- them, it never changes those), so the game's own code that shows and hides them is left alone and nothing is
		-- hooked. Turning the option off puts back the alpha and mouse settings from before the option first changed them.
		-- Keep it this way when changing this code: if the option is unchecked at login, nothing here may run at login
		-- (the filter button must not be touched), apart from the checkbox click hook. Anything new goes in
		-- SetFilterResetButton, which only runs when the option is on or has been on.
		do
			local filterSaved -- Alpha and mouse settings from before the option first changed them (region = {alpha, mouse})
			local filterPending, filterWaiting

			-- Function to set the filter reset button (if the map frame can't be changed now, it's done when it can be)
			local function SetFilterResetButton()
				if not LeaMapsLC:CanChangeMap() then
					filterPending = true
					if not filterWaiting then
						filterWaiting = true
						LeaMapsLC:AddMapLock(function(lock)
							if not lock and filterPending then SetFilterResetButton() end
						end)
					end
					return
				end
				filterPending = nil
				if LeaMapsLC["NoFilterResetBtn"] == "On" then
					if not filterSaved then
						-- Find the reset button, filter counter and counter banner on the filter button (the first time only)
						-- (the filter button is the map's WorldMapTrackingOptionsButton, the map's other overlay frames are checked too)
						filterSaved = {}
						local buttons = {WorldMapFrame.WorldMapTrackingOptionsButton}
						for void, v in ipairs(WorldMapFrame.overlayFrames or {}) do
							if v ~= buttons[1] then buttons[#buttons + 1] = v end
						end
						for void, v in ipairs(buttons) do
							-- (the filter counter and its banner are only changed if the filter button has them)
							if not v:IsForbidden() and v.ResetButton then
								for void, region in pairs({v.ResetButton, v.FilterCounter or false, v.FilterCounterBanner or false}) do
									if region then
										local isFrame = region:IsObjectType("Frame")
										filterSaved[region] = {region:GetAlpha(), isFrame and region:IsMouseEnabled()}
									end
								end
							end
						end
						if not next(filterSaved) then filterSaved = nil return end -- Not found (it's looked for again next time)
					end
					for region in pairs(filterSaved) do
						region:SetAlpha(0)
						if region:IsObjectType("Frame") then region:EnableMouse(false) end
					end
				elseif filterSaved then
					for region, s in pairs(filterSaved) do
						region:SetAlpha(s[1])
						if region:IsObjectType("Frame") then region:EnableMouse(s[2]) end
					end
				end
			end

			-- Set the filter reset button at login if the option is on and when the option is clicked
			if LeaMapsLC["NoFilterResetBtn"] == "On" then SetFilterResetButton() end
			LeaMapsCB["NoFilterResetBtn"]:HookScript("OnClick", LeaMapsLC:OutOfCombat(SetFilterResetButton, "NoFilterResetBtn"))
		end

		----------------------------------------------------------------------
		-- Scale the map
		----------------------------------------------------------------------

		-- The option doesn't need a reload. Nothing below is set up unless the option is on, either at login or when it's
		-- turned on (SetupMapScale only runs once). The game doesn't save the map scale and other addons may set it, so the
		-- scale is only changed once the option has been on. Turning it off puts the map back to the scale it had before
		-- the option first changed it.
		-- Keep it this way when changing this code: if the option is unchecked at login, nothing in this section may run
		-- at login (no frames, hooks, events, timers or changes to the map frame, the map scale must not be touched), apart
		-- from the checkbox click hook at the end. Anything new goes in SetupMapScale, not at the top level of this section.
		local SetMapScale, mapScaleBefore -- Function to set the map scale and the scale before it was first set

		local function SetupMapScale()

			-- Keep the map scale from before the option changes it (used when the option is turned off)
			mapScaleBefore = WorldMapFrame:GetScale()

			-- Create configuration panel
			local scalePanel = LeaMapsLC:CreatePanel("Scale the map", "scalePanel")

			-- Add controls
			LeaMapsLC:MakeTx(scalePanel, "Scale", 16, -72)
			LeaMapsLC:MakeSL(scalePanel, "MapScale", "Windowed", "Drag to set the scale for the windowed map.", 0.5, 2, 0.05, 36, -112, "%.1f")
			LeaMapsLC:MakeSL(scalePanel, "MaxMapScale", "Maximised", "Drag to set the scale for the maximised map.", 0.5, 2, 0.05, 36, -172, "%.1f")

			-- Function to show a scale as a percentage on its slider (the slider's own value change script sets its label too,
			-- so it's set every time)
			local function SetScaleLabel(field)
				LeaMapsCB[field].f:SetFormattedText("%.0f%%", LeaMapsLC[field] * 100)
			end
			SetScaleLabel("MapScale")
			SetScaleLabel("MaxMapScale")

			-- Function to set map frame scale (returns false if the map frame can't be changed now). Nothing is done if the
			-- map is already at the scale, such as when the map is shown or the slider for the other map size is moved.
			SetMapScale = function()
				-- Do not change scale if the map frame cannot be changed (scale controls are locked then)
				if not LeaMapsLC:CanChangeMap() then return false end
				local scale
				if LeaMapsLC["ScaleWorldMap"] ~= "On" then
					-- Option is off, put back the scale from before the option changed it
					scale = mapScaleBefore
				elseif not WorldMapFrame:IsMaximized() then
					scale = LeaMapsLC["MapScale"]
				else
					scale = LeaMapsLC["MaxMapScale"]
				end
				local current = WorldMapFrame:GetScale()
				if (issecretvalue and (issecretvalue(current) or issecretvalue(scale))) or math.abs(current - scale) >= 0.00001 then
					WorldMapFrame:SetScale(scale)
					if LeaMapsLC.RefreshMapLines then LeaMapsLC.RefreshMapLines() end
				end
				return true
			end

			-- Set scale properties when controls are changed
			local function SliderChanged(self)
				SetScaleLabel(self == LeaMapsCB["MapScale"] and "MapScale" or "MaxMapScale")
				SetMapScale()
			end
			LeaMapsCB["MapScale"]:HookScript("OnValueChanged", SliderChanged)
			LeaMapsCB["MaxMapScale"]:HookScript("OnValueChanged", SliderChanged)

			-- Set scale when map size is toggled (only while the option is on; if the map frame can't be changed then, such as
			-- in combat if another addon has made it protected, it's set when it can be changed again)
			local scaleRetry
			hooksecurefunc(WorldMapFrame, "SynchronizeDisplayState", function()
				if LeaMapsLC["ScaleWorldMap"] == "On" and not SetMapScale() then scaleRetry = true end
			end)

			-- Lock scale controls while the map frame cannot be changed (and set the scale when it can be changed again if the
			-- map size was toggled in the meantime)
			LeaMapsLC:AddMapLock(function(lock)
				LeaMapsLC:LockItem(LeaMapsCB["MapScale"], lock)
				LeaMapsLC:LockItem(LeaMapsCB["MaxMapScale"], lock)
				LeaMapsLC:LockItem(scalePanel.r, lock)
				if not lock and scaleRetry then
					scaleRetry = nil
					if LeaMapsLC["ScaleWorldMap"] == "On" then SetMapScale() end
				end
			end)

			-- Back to Main Menu button click
			scalePanel.b:HookScript("OnClick", function()
				scalePanel:Hide()
				LeaMapsLC["PageF"]:Show()
			end)

			-- Reset button click
			scalePanel.r:HookScript("OnClick", function()
				if not LeaMapsLC:CanChangeMap() then return end
				-- Reset map scale
				LeaMapsLC["MapScale"] = 1.0
				LeaMapsLC["MaxMapScale"] = 1.0
				SetMapScale()
				-- Refresh panel
				scalePanel:Hide(); scalePanel:Show()
			end)

			-- Show scale panel when configuration button is clicked
			LeaMapsCB["ScaleWorldMapBtn"]:HookScript("OnClick", function()
				if IsShiftKeyDown() and IsControlKeyDown() then
					-- Preset profile (not while the map frame cannot be changed)
					if LeaMapsLC:CanChangeMap() then
						LeaMapsLC["MapScale"] = 1.0
						LeaMapsLC["MaxMapScale"] = 0.9
						SetMapScale()
						if scalePanel:IsShown() then scalePanel:Hide(); scalePanel:Show(); end
					end
				else
					scalePanel:Show()
					LeaMapsLC["PageF"]:Hide()
				end
			end)

		end

		-- Function to set up the option if needed and apply its state. If the map frame can't be changed now (another addon
		-- made it protected and combat has started), it's done when it can be changed again.
		local scalePending, scaleWaiting
		local function UpdateMapScale()
			if LeaMapsLC["ScaleWorldMap"] == "On" and not SetMapScale then SetupMapScale() end
			scalePending = SetMapScale and not SetMapScale()
			if scalePending and not scaleWaiting then
				scaleWaiting = true
				LeaMapsLC:AddMapLock(function(lock)
					if not lock and scalePending then UpdateMapScale() end
				end)
			end
		end

		-- Set up the option at login if it's on and when the option is clicked
		if LeaMapsLC["ScaleWorldMap"] == "On" then UpdateMapScale() end
		LeaMapsCB["ScaleWorldMap"]:HookScript("OnClick", LeaMapsLC:OutOfCombat(UpdateMapScale, "ScaleWorldMap"))

		----------------------------------------------------------------------
		-- Enhance battlefield map
		----------------------------------------------------------------------

		-- The option needs a reload. The preview and its slider values in the configuration panel are set up at login whether
		-- the option is on or off (the panel's cogwheel is locked while it's off or a reload is needed, see SetDim). Nothing
		-- after them runs unless the option is on at login. The battlefield map addon is never loaded by us: if the game hasn't
		-- loaded it yet, the battlefield map is set up when the game loads it (when the battlefield map is first opened, before
		-- it's shown, or straight after combat if it's loaded in combat).
		do
			-- Preview and slider values in the configuration panel (they're only frames and textures of our own and the game's map
			-- data, nothing is read from or written to the battlefield map, so they work before the game has loaded the
			-- battlefield map)
			local function SetupBattlePreview()

				-- The settings are in the Enhance battlefield map configuration panel (created with the panel)
				local battleFrame = LeaMapsLC["BattlePanel"]

				----------------------------------------------------------------------
				-- Preview
				----------------------------------------------------------------------

				-- The preview is made only of frames and textures of our own and nothing is read from or written to
				-- the battlefield map. It shows your faction's capital city at a fixed size (Stormwind or Orgrimmar)
				-- with the player arrow, a few group icons and the map opacity.

				-- Holder for the preview
				local pvHolder = CreateFrame("Frame", nil, battleFrame)
				pvHolder:SetAllPoints()
				LeaMapsLC:MakeTx(pvHolder, "Preview", 362, -72)

				local pvWidth, pvHeight = 180, 160
				local pv = CreateFrame("Frame", nil, pvHolder)
				pv:SetPoint("TOPLEFT", battleFrame, "TOPLEFT", 362, -92)
				pv:SetSize(pvWidth, pvHeight)
				pv:SetClipsChildren(true)

				-- Checkered background so the map opacity can be seen
				do
					local square = 19
					local cols, rows = math.ceil(pvWidth / square), math.ceil(pvHeight / square)
					for row = 1, rows do
						for col = 1, cols do
							local t = pv:CreateTexture(nil, "BACKGROUND", nil, -8)
							t:SetSize(square, square)
							t:SetPoint("TOPLEFT", pv, "TOPLEFT", (col - 1) * square, -(row - 1) * square)
							if (row + col) % 2 == 0 then t:SetColorTexture(0.22, 0.22, 0.22, 1) else t:SetColorTexture(0.14, 0.14, 0.14, 1) end
						end
					end
				end

				-- Map canvas (holds the map tiles, scaled so the city fills the preview)
				local pvCanvas = CreateFrame("Frame", nil, pv)
				pvCanvas:SetPoint("TOPLEFT")
				pvCanvas:SetSize(1, 1)
				local pvTiles = {}

				-- Icons (on their own frame above the map so they keep full opacity like the real map)
				local pvIcons = CreateFrame("Frame", nil, pv)
				pvIcons:SetAllPoints()
				pvIcons:SetFrameLevel(pvCanvas:GetFrameLevel() + 2)

				local pvArrow = pvIcons:CreateTexture(nil, "OVERLAY", nil, 2)
				pvArrow:SetAtlas("UI-WorldMapArrow")

				-- Group icons (offsets are from the player arrow, colors are class colors)
				local pvGroup = {}
				local pvGroupInfo = {
					{-38,  22, 0.78, 0.61, 0.43},	-- Warrior
					{ 34,  30, 0.25, 0.78, 0.92},	-- Mage
					{ 26, -36, 0.96, 0.55, 0.73},	-- Paladin
					{-30, -30, 1.00, 1.00, 1.00},	-- Priest
				}
				for i = 1, #pvGroupInfo do
					local t = pvIcons:CreateTexture(nil, "OVERLAY", nil, 1)
					t:SetTexture("Interface\\MINIMAP\\partyraidblipsv2")
					t:SetTexCoord(0.015625, 0.3125, 0.03125, 0.59375)
					t:SetVertexColor(pvGroupInfo[i][3], pvGroupInfo[i][4], pvGroupInfo[i][5], 1)
					pvGroup[i] = t
				end

				-- Thin border around the preview
				do
					local b = CreateFrame("Frame", nil, pvHolder, "BackdropTemplate")
					b:SetPoint("TOPLEFT", pv, "TOPLEFT", -1, 1)
					b:SetPoint("BOTTOMRIGHT", pv, "BOTTOMRIGHT", 1, -1)
					b:SetBackdrop({edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 1})
					b:SetBackdropBorderColor(0.4, 0.4, 0.4, 1)
					b:HookScript("OnShow", LeaMapsLC.SetPixelBackdrop) -- (its border 1 screen pixel)
					b:SetFrameLevel(pvIcons:GetFrameLevel() + 1)
				end

				local pvArrowX, pvArrowY = pvWidth / 2, pvHeight / 2

				-- Functions to set the player arrow size and the group icon sizes (each slider only changes its own icons)
				local function SizePreviewArrow()
					local arrowSize = LeaMapsLC["BattlePlayerArrowSize"]
					pvArrow:SetSize(arrowSize, arrowSize)
				end
				local function SizePreviewGroup()
					local iconSize = LeaMapsLC["BattleGroupIconSize"]
					for i = 1, #pvGroup do pvGroup[i]:SetSize(iconSize, iconSize) end
				end

				-- Function to position the player arrow and group icons
				local function UpdatePreviewIcons()
					pvArrow:ClearAllPoints()
					pvArrow:SetPoint("CENTER", pv, "TOPLEFT", pvArrowX, -pvArrowY)
					for i = 1, #pvGroup do
						local t = pvGroup[i]
						t:ClearAllPoints()
						t:SetPoint("CENTER", pv, "TOPLEFT", pvArrowX + pvGroupInfo[i][1], -(pvArrowY - pvGroupInfo[i][2]))
					end
				end

				-- Function to set the preview map opacity
				local function UpdatePreviewOpacity()
					pvCanvas:SetAlpha(LeaMapsLC["BattleMapOpacity"])
				end

				-- Function to draw your faction's capital city in the preview (a fixed size filling the preview, with the arrow in the middle)
				local function UpdatePreviewMap()
					for i = 1, #pvTiles do pvTiles[i]:Hide() end
					pvArrowX, pvArrowY = pvWidth / 2, pvHeight / 2
					local mapID = UnitFactionGroup("player") == "Horde" and 85 or 84 -- Orgrimmar or Stormwind City
					local layers = C_Map.GetMapArtLayers(mapID)
					local layerInfo = layers and layers[1]
					local textures = layerInfo and C_Map.GetMapArtLayerTextures(mapID, 1)
					if not textures then UpdatePreviewIcons() return end

					-- Scale the city so it fills the preview
					local layerW, layerH = layerInfo.layerWidth, layerInfo.layerHeight
					local scale = math.max(pvWidth / layerW, pvHeight / layerH)
					pvCanvas:SetScale(scale)
					pvCanvas:SetSize(layerW, layerH)

					-- Draw map tiles
					local tileW, tileH = layerInfo.tileWidth, layerInfo.tileHeight
					local cols, rows = math.ceil(layerW / tileW), math.ceil(layerH / tileH)
					local index = 0
					for row = 1, rows do
						for col = 1, cols do
							local fileID = textures[(row - 1) * cols + col]
							if fileID then
								index = index + 1
								local t = pvTiles[index]
								if not t then
									t = pvCanvas:CreateTexture(nil, "BACKGROUND")
									pvTiles[index] = t
								end
								t:SetSize(tileW, tileH)
								t:ClearAllPoints()
								t:SetPoint("TOPLEFT", pvCanvas, "TOPLEFT", (col - 1) * tileW, -(row - 1) * tileH)
								t:SetTexture(fileID, nil, nil, "TRILINEAR")
								t:Show()
							end
						end
					end

					-- Center the city in the preview
					local viewW, viewH = pvWidth / scale, pvHeight / scale -- Preview size in map units
					pvCanvas:ClearAllPoints()
					pvCanvas:SetPoint("TOPLEFT", pv, "TOPLEFT", (viewW - layerW) / 2, -(viewH - layerH) / 2)
					UpdatePreviewIcons()
				end

				-- Draw the preview map the first time it's shown (it doesn't change after that)
				local pvDrawn
				pv:SetScript("OnShow", function()
					if not pvDrawn then
						UpdatePreviewMap()
						pvDrawn = true
					end
					UpdatePreviewOpacity()
				end)

				-- Slider values, and the preview follows the sliders
				local function OpacityChanged()
					LeaMapsCB["BattleMapOpacity"].f:SetFormattedText("%.0f%%", LeaMapsLC["BattleMapOpacity"] * 100)
					UpdatePreviewOpacity()
				end
				local function ArrowChanged()
					LeaMapsCB["BattlePlayerArrowSize"].f:SetFormattedText("%.0f%%", LeaMapsLC["BattlePlayerArrowSize"] / 12 * 100)
					SizePreviewArrow()
				end
				local function IconsChanged()
					LeaMapsCB["BattleGroupIconSize"].f:SetFormattedText("%.0f%%", LeaMapsLC["BattleGroupIconSize"] / 8 * 100)
					SizePreviewGroup()
				end
				LeaMapsCB["BattleMapOpacity"]:HookScript("OnValueChanged", OpacityChanged)
				LeaMapsCB["BattlePlayerArrowSize"]:HookScript("OnValueChanged", ArrowChanged)
				LeaMapsCB["BattleGroupIconSize"]:HookScript("OnValueChanged", IconsChanged)
				OpacityChanged()
				ArrowChanged()
				IconsChanged()

			end
			SetupBattlePreview()
		end

		if LeaMapsLC["EnhanceBattleMap"] == "On" then

		local function SetupBattleMap()

			-- Show teammates (only set if it's off, Blizzard's code reads this setting)
			if not BattlefieldMapOptions.showPlayers then BattlefieldMapOptions.showPlayers = true end

			-- Hide battlefield tab button (it's shown when the battlefield map addon loads, even if the map isn't, and the hook
			-- hides it from then on)
			BattlefieldMapTab:Hide()
			hooksecurefunc(BattlefieldMapTab, "Show", function() BattlefieldMapTab:Hide() end)

			-- Fix tab frame strata so it matches the battlefield map frame
			-- New patch: Blizzard's frame strata can be secret, so it's only copied when it can be read (otherwise the current strata is kept)
			do
				local bfStrata = BattlefieldMapFrame:GetFrameStrata()
				if not (issecretvalue and issecretvalue(bfStrata)) then BattlefieldMapTab:SetFrameStrata(bfStrata) end
			end

			-- Make battlefield map movable
			BattlefieldMapFrame:SetMovable(true)
			BattlefieldMapFrame:SetUserPlaced(true)
			BattlefieldMapFrame:SetDontSavePosition(true)
			BattlefieldMapFrame:SetClampedToScreen(true)

			-- Function to put the battlefield map at its saved position (used when the option is set up and by the Reset button in
			-- the Enhance battlefield map panel)
			LeaMapsLC.SetBattleMapPosition = function()
				BattlefieldMapFrame:ClearAllPoints()
				BattlefieldMapFrame:SetPoint(LeaMapsLC["BattleMapA"], UIParent, LeaMapsLC["BattleMapR"], LeaMapsLC["BattleMapX"], LeaMapsLC["BattleMapY"])
			end
			LeaMapsLC.SetBattleMapPosition() -- (set when the option is set up)

			-- Unlock battlefield map frame
			local eFrame = CreateFrame("Frame", nil, BattlefieldMapFrame.ScrollContainer)
			eFrame:SetPoint("TOPLEFT", 0, 0)
			eFrame:SetPoint("BOTTOMRIGHT", 0, 0)
			eFrame:SetFrameLevel(BattlefieldMapFrame:GetFrameLevel() - 1)
			eFrame:SetHitRectInsets(-15, -15, -15, -15)
			eFrame:SetAlpha(0)
			eFrame:EnableMouse(true)
			eFrame:RegisterForDrag("LeftButton")

			-- Function to check if the battlefield map can't be moved now (in combat if another addon has made it protected)
			local function BattleMapBlocked()
				return InCombatLockdown() and BattlefieldMapFrame:IsProtected()
			end

			-- Move the battlefield map by dragging its border (not while it can't be moved)
			local battleMoving
			eFrame:SetScript("OnMouseDown", function()
				if LeaMapsLC["UnlockBattlefield"] == "On" and not BattleMapBlocked() then
					battleMoving = true
					BattlefieldMapFrame:StartMoving()
				end
			end)
			eFrame:SetScript("OnMouseUp", function()
				if not battleMoving then return end
				battleMoving = nil
				-- Save frame positions
				BattlefieldMapFrame:StopMovingOrSizing()
				LeaMapsLC["BattleMapA"], void, LeaMapsLC["BattleMapR"], LeaMapsLC["BattleMapX"], LeaMapsLC["BattleMapY"] = BattlefieldMapFrame:GetPoint()
				if BattleMapBlocked() then return end -- (combat started while moving, the position is saved and used next time)
				BattlefieldMapFrame:ClearAllPoints()
				BattlefieldMapFrame:SetPoint(LeaMapsLC["BattleMapA"], UIParent, LeaMapsLC["BattleMapR"], LeaMapsLC["BattleMapX"], LeaMapsLC["BattleMapY"])
			end)
			eFrame:SetScript("OnHide", function(frame) frame:GetScript("OnMouseUp")(frame) end) -- (stop moving if the map is closed or unlocked while it's being moved)

			-- Enable unlock border only when unlock is enabled
			local function SetUnlockBorder()
				if LeaMapsLC["UnlockBattlefield"] == "On" then
					eFrame:Show()
				else
					eFrame:Hide()
				end
			end

			-- Set unlock border when option is clicked and when the option is set up
			LeaMapsCB["UnlockBattlefield"]:HookScript("OnClick", SetUnlockBorder)
			SetUnlockBorder()

			----------------------------------------------------------------------
			-- Map opacity
			----------------------------------------------------------------------

			local function DoMapOpacity()
				BattlefieldMapOptions.opacity = 1 - LeaMapsLC["BattleMapOpacity"]
				BattlefieldMapFrame:RefreshAlpha()
			end

			-- Set opacity when slider is changed and when the option is set up
			LeaMapsCB["BattleMapOpacity"]:HookScript("OnValueChanged", DoMapOpacity)
			DoMapOpacity()

			----------------------------------------------------------------------
			-- Player arrow and group icon sizes
			----------------------------------------------------------------------

			-- The sizes are set on the group pin straight after the map sets its own (a post-hook on the pin's
			-- SynchronizePinSizes, which runs when the map is shown, resized or zoomed), so nothing is written into the map's
			-- own size table and the map's code never reads a value from us. Sizes are set for every unit, including ones the
			-- map is hiding, so they're right if the map shows them again.
			local bfProvider = BattlefieldMapFrame.groupMembersDataProvider
			local bfPin = bfProvider and bfProvider.pin
			local function ApplyBattleSizes()
				if not bfPin then return end
				local scale = bfPin:GetMap():GetCanvasScale()
				if not scale or (issecretvalue and issecretvalue(scale)) or scale <= 0 then return end
				bfPin:SetPinSize("player", LeaMapsLC["BattlePlayerArrowSize"] / scale)
				bfPin:SetPinSize("party", LeaMapsLC["BattleGroupIconSize"] / scale)
				bfPin:SetPinSize("raid", LeaMapsLC["BattleGroupIconSize"] / scale)
			end
			if bfPin then hooksecurefunc(bfPin, "SynchronizePinSizes", ApplyBattleSizes) end

			-- Set the sizes when the sliders are changed and when the option is set up
			LeaMapsCB["BattlePlayerArrowSize"]:HookScript("OnValueChanged", ApplyBattleSizes)
			LeaMapsCB["BattleGroupIconSize"]:HookScript("OnValueChanged", ApplyBattleSizes)
			ApplyBattleSizes()

		end

		-- Set up the option (after combat if the battlefield map is loaded in combat)
		local battleSetUp, battleCombatFrame
		local function StartBattleMap()
			if battleSetUp or not BattlefieldMapFrame or not BattlefieldMapTab or not BattlefieldMapOptions then return end
			if InCombatLockdown() then
				if not battleCombatFrame then
					battleCombatFrame = CreateFrame("Frame")
					battleCombatFrame:SetScript("OnEvent", function(self)
						self:UnregisterEvent("PLAYER_REGEN_ENABLED")
						StartBattleMap()
					end)
				end
				battleCombatFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
				return
			end
			battleSetUp = true
			SetupBattleMap()
		end

		if C_AddOns.IsAddOnLoaded("Blizzard_BattlefieldMap") then
			StartBattleMap()
		else
			-- Wait for the game to load the battlefield map addon
			local battleLoadFrame = CreateFrame("Frame")
			battleLoadFrame:RegisterEvent("ADDON_LOADED")
			battleLoadFrame:SetScript("OnEvent", function(self, event, name)
				if name ~= "Blizzard_BattlefieldMap" then return end
				self:UnregisterEvent("ADDON_LOADED")
				-- The battlefield map sets its saved settings to its defaults when they don't exist yet (in its own
				-- ADDON_LOADED), so wait until the next frame if they don't exist yet
				if BattlefieldMapOptions then StartBattleMap() else C_Timer.After(0, StartBattleMap) end
			end)
		end

		end

		----------------------------------------------------------------------
		-- Hide town and city icons
		----------------------------------------------------------------------

		-- The option doesn't need a reload. Nothing below is set up unless the option is on, either at login or when it's
		-- turned on (SetupTownCity only runs once). While the option is off, the hook does nothing, and turning it off shows
		-- the icons that it hid.
		-- Keep it this way when changing this code: if the option is unchecked at login, nothing in this section may run
		-- at login (no frames, hooks, events or timers), apart from the checkbox click hook at the end. Anything new goes in
		-- SetupTownCity, not at the top level of this section.
		local townCityHidden -- Pins hidden by the option, keyed by pin (set when the option is first set up)

		-- Function to check whether a pin is a town or city icon on a world or continent map (each map's type is kept, as it
		-- doesn't change)
		local townCityMapType = {}
		local function IsTownCityPin(pin)
			local map = pin:GetMap() -- (the map the pin is on, the world map or the battlefield map)
			local wmapID = map and map:GetMapID()
			if not wmapID then return end
			local mType = townCityMapType[wmapID]
			if mType == nil then
				local minfo = C_Map.GetMapInfo(wmapID)
				mType = minfo and minfo.mapType or false
				townCityMapType[wmapID] = mType
			end
			if mType == 1 or mType == 2 then
				-- Map type is world or continent
				if pin.Texture and pin.Texture:GetTexture() == 136441 then
					local a, b, c, d, e, f, g, h = pin.Texture:GetTexCoord()
					if a == 0.35546875 and b == 0.001953125 and c == 0.35546875 and d == 0.03515625 and e == 0.421875 and f == 0.001953125 and g == 0.421875 and h == 0.03515625 then
						-- Home icons
						return true
					elseif a == 0.28515625 and b == 0.107421875 and c == 0.28515625 and d == 0.140625 and e == 0.3515625 and f == 0.107421875 and g == 0.3515625 and h == 0.140625 then
						-- Faction icons
						return true
					elseif a == 0.42578125 and b == 0.107421875 and c == 0.42578125 and d == 0.140625 and e == 0.4921875 and f == 0.107421875 and g == 0.4921875 and h == 0.140625 then
						-- City icons
						return true
					end
				end
			end
		end

		-- Function to hide a pin if it's a town or city icon (only while the option is on, protected pins are never changed)
		local function CheckTownCityPin(pin)
			if LeaMapsLC["HideTownCity"] == "On" and not pin:IsProtected() and IsTownCityPin(pin) then
				pin:Hide()
				townCityHidden[pin] = true
			else
				townCityHidden[pin] = nil
			end
		end

		local function SetupTownCity()
			townCityHidden = setmetatable({}, {__mode = "k"})
			hooksecurefunc(BaseMapPoiPinMixin, "OnAcquired", CheckTownCityPin)
		end

		-- Function to apply the option to the icons that are showing now (on: hide town and city icons, off: show the
		-- icons that the option hid)
		local function SetTownCityState()
			for void, map in ipairs({WorldMapFrame, BattlefieldMapFrame}) do
				if map.pinPools then
					for void, pool in pairs(map.pinPools) do
						for pin in pool:EnumerateActive() do
							if pin.GetPoiInfo then
								if LeaMapsLC["HideTownCity"] == "On" then
									if pin:IsShown() then CheckTownCityPin(pin) end
								elseif townCityHidden[pin] then
									townCityHidden[pin] = nil
									if not pin:IsProtected() then pin:Show() end
								end
							end
						end
					end
				end
			end
		end

		-- Set up the option at login if it's on and when the option is clicked
		local function UpdateTownCity()
			if LeaMapsLC["HideTownCity"] == "On" and not townCityHidden and InCombatLockdown() then LeaMapsLC:AfterCombat(UpdateTownCity) return end -- (set up after combat)
			if LeaMapsLC["HideTownCity"] == "On" and not townCityHidden then SetupTownCity() end
			if townCityHidden then SetTownCityState() end
		end
		if LeaMapsLC["HideTownCity"] == "On" then UpdateTownCity() end
		LeaMapsCB["HideTownCity"]:HookScript("OnClick", UpdateTownCity)

		----------------------------------------------------------------------
		-- Show coordinates
		----------------------------------------------------------------------

		-- The option doesn't need a reload. Nothing below is set up unless the option is on, either at login or when it's
		-- turned on (SetupCoords only runs once). Turning it off hides the coordinates bar, puts the game's coordinates
		-- back where they were (parent, position, frame level and font) and turns the game's coordinates off.
		-- Keep it this way when changing this code: if the option is unchecked at login, nothing in this section may run
		-- at login (no frames, hooks, events, timers, CVar changes or changes to the game's coordinates), apart from the
		-- checkbox click hook at the end. Anything new goes in SetupCoords, not at the top level of this section.
		local SetCoordsState -- Function to apply the option state (set when the option is first set up)

		local function SetupCoords()

			-- Find the game's coordinates panel (if it can't be found, such as after a game update, the option does nothing
			-- rather than stopping the rest of the addon from loading)
			local function FindCoordsPanel()
				for void, frame in ipairs(WorldMapFrame.overlayFrames or {}) do
					if frame.PlayerCoords and frame.CursorCoords then
						return frame
					end
				end
			end

			local coords = FindCoordsPanel()
			if not coords then return end
			local canvas = WorldMapFrame:GetCanvasContainer()
			local coordFrames = {coords.PlayerCoords, coords.CursorCoords}
			if coords.CrosshairCoords then coordFrames[3] = coords.CrosshairCoords end -- (it may not be there)

			-- Keep the game's coordinates settings (parent, position, frame level and font) so they can be put back when the
			-- option is turned off
			local saved = {}
			for void, frame in ipairs(coordFrames) do
				local points = {}
				for i = 1, frame:GetNumPoints() do points[i] = {frame:GetPoint(i)} end
				saved[frame] = {parent = frame:GetParent(), points = points, level = frame:GetFrameLevel(), font = {frame.Label:GetFont()}, fontObject = frame.Label:GetFontObject()}
			end

			-- Function to set a coordinate's font (its game font object's font at the time, so it follows a font changed by the
			-- user or another addon, even one changed after the option was set up, at size 14 with an outline). It's set when
			-- the coordinates are placed and again when the map is shown, and only changed when the font has changed.
			local function SetCoordFont(frame)
				local s = saved[frame]
				local path = s.fontObject and s.fontObject:GetFont() or s.font[1]
				if path and path ~= s.shownFont then
					s.shownFont = path
					frame.Label:SetFont(path, 14, "OUTLINE")
				end
			end

			-- Create background frame
			local cFrame = CreateFrame("FRAME", nil, WorldMapFrame.ScrollContainer)
			LeaMapsLC.coordsBar = cFrame -- Used by the discovery area name (placed above it)
			cFrame:SetHeight(17) -- (the width comes from its left and right anchors)
			cFrame:SetPoint("BOTTOMLEFT", 17)
			cFrame:SetPoint("BOTTOMRIGHT", 0)

			-- Background (on its own frame so the rainbow theme can add to it)
			cFrame.back = CreateFrame("Frame", nil, cFrame)
			cFrame.back:SetAllPoints()
			cFrame.t = cFrame.back:CreateTexture(nil, "BACKGROUND")
			cFrame.t:SetAllPoints()
			cFrame.t:SetTexture("Interface\\ChatFrame\\ChatFrameBackground")
			cFrame.t:SetVertexColor(0, 0, 0, 0.5)

			-- Function to place the game's coordinates on the map (Blizzard's map frame) and set their font
			local function PlaceOnCanvas()
				local function Place(frame, point, x)
					if not frame then return end
					frame:SetParent(canvas)
					frame:ClearAllPoints()
					frame:SetPoint(point, canvas, point, x, 2)
					SetCoordFont(frame)
					frame:SetFrameLevel(10)
				end
				Place(coords.PlayerCoords, "BOTTOMLEFT", 40)
				Place(coords.CursorCoords, "BOTTOMRIGHT", -80)
				Place(coords.CrosshairCoords, "BOTTOM", -32)
			end

			-- Function to put the game's coordinates back where they were
			local function RestoreCoords()
				for void, frame in ipairs(coordFrames) do
					local s = saved[frame]
					frame:SetParent(s.parent)
					frame:ClearAllPoints()
					for i = 1, #s.points do frame:SetPoint(unpack(s.points[i])) end
					frame:SetFrameLevel(s.level)
					-- (back to the game's font object, so it follows font changes again)
					if s.fontObject then frame.Label:SetFontObject(s.fontObject) else frame.Label:SetFont(unpack(s.font)) end
					s.shownFont = nil
				end
			end

			-- Set the font again when the map is shown (fonts can be changed after the coordinates were set up, such as by
			-- another addon after login), while the coordinates are shown
			WorldMapFrame:HookScript("OnShow", function()
				if not cFrame:IsShown() then return end
				for void, frame in ipairs(coordFrames) do SetCoordFont(frame) end
			end)

			local FitBar -- Blizzard's map frame only (defined below)

			-- Simple map frame: the coordinates sit in a footer under the map (so the bar does not cover anything on the
			-- map), the same width as the title bar and colored by the map theme (the footer is placed in SetPixelEdges)
			if ApplyMapTheme then
				cFrame:SetParent(WorldMapFrame)
				cFrame:ClearAllPoints()
				cFrame:SetHeight(20)
				cFrame:SetFrameStrata(mapTheme.titleBar:GetFrameStrata())
				cFrame:SetFrameLevel(mapTheme.titleBar:GetFrameLevel())
				cFrame.t:SetTexture("Interface\\Buttons\\WHITE8X8")
				cFrame.t:SetVertexColor(1, 1, 1, 1)

				-- Function to move the coordinates into the footer (same places along the map as before, in the footer which
				-- is under the map, or inside the bottom of the map when the map is maximised)
				local function MoveCoords(frame, point, relativePoint, x, y)
					if not frame then return end
					frame:SetParent(cFrame)
					frame:ClearAllPoints()
					frame:SetPoint(point, canvas, relativePoint, x, y)
					frame:SetFrameLevel(cFrame:GetFrameLevel() + 2)
				end
				mapTheme.PlaceCoords = function(inside)
					local y = inside and 16 or -4
					MoveCoords(coords.PlayerCoords, "TOPLEFT", "BOTTOMLEFT", 40, y)
					MoveCoords(coords.CursorCoords, "TOPRIGHT", "BOTTOMRIGHT", -80, y)
					MoveCoords(coords.CrosshairCoords, "TOP", "BOTTOM", -32, y)
				end
			else
				-- Blizzard's map frame: the bar stops short of the quest log toggle button in the bottom right corner of the
				-- map, so the button isn't covered and can be clicked (the button is only looked at, never changed)
				FitBar = function()
					if LeaMapsLC["ShowCoords"] ~= "On" then return end
					local toggle = WorldMapFrame.SidePanelToggle
					if not toggle then
						for void, frame in ipairs(WorldMapFrame.overlayFrames or {}) do
							if frame.OpenButton and frame.CloseButton then toggle = frame break end
						end
					end
					local gap = 0
					if toggle and toggle:IsShown() then
						local width = toggle:GetWidth()
						gap = (width and not (issecretvalue and issecretvalue(width)) and width or 32) + 4
					end
					cFrame:ClearAllPoints()
					cFrame:SetPoint("BOTTOMLEFT", 0, 0)
					cFrame:SetPoint("BOTTOMRIGHT", -gap, 0)
				end
				WorldMapFrame:HookScript("OnShow", FitBar)
				WorldMapFrame.ScrollContainer:HookScript("OnSizeChanged", FitBar)
			end

			-- Create configuration panel
			local cPanel = LeaMapsLC:CreatePanel("Show coordinates", "cPanel")

			-- Add controls
			LeaMapsLC:MakeTx(cPanel, "Settings", 16, -72)
			LeaMapsLC:MakeCB(cPanel, "CoordsBackground", "Show background", 16, -92, false, "If checked, coordinates will have a dark background texture.")

			-- Function to apply settings
			local function SetCoordFunc()
				if LeaMapsLC["CoordsBackground"] == "On" then
					cFrame.back:Show()
				else
					cFrame.back:Hide()
				end
			end

			-- Set coordinates settings when options are clicked and when the option is set up
			LeaMapsCB["CoordsBackground"]:HookScript("OnClick", SetCoordFunc)
			SetCoordFunc()

			-- Back to Main Menu button click
			cPanel.b:HookScript("OnClick", function()
				cPanel:Hide()
				LeaMapsLC["PageF"]:Show()
			end)

			-- Reset button click
			cPanel.r:HookScript("OnClick", function()
				LeaMapsLC["CoordsBackground"] = "On"
				SetCoordFunc()
				cPanel:Hide(); cPanel:Show()
			end)

			-- Show configuration panel when configuration button is clicked
			LeaMapsCB["ShowCoordsBtn"]:HookScript("OnClick", function()
				if IsShiftKeyDown() and IsControlKeyDown() then
					-- Preset profile
					LeaMapsLC["CoordsBackground"] = "On"
					SetCoordFunc()
					if cPanel:IsShown() then cPanel:Hide(); cPanel:Show(); end
				else
					cPanel:Show()
					LeaMapsLC["PageF"]:Hide()
				end
			end)

			-- Function to apply the option state (returns false if the map frame can't be changed now)
			SetCoordsState = function()
				if not LeaMapsLC:CanChangeMap() then return false end
				if LeaMapsLC["ShowCoords"] == "On" then
					-- Turn on the game's coordinates and show them in the bar
					SetCVar("worldMapShowPlayerCoords", "1")
					SetCVar("worldMapShowCursorCoords", "1")
					PlaceOnCanvas()
					if ApplyMapTheme then
						-- The footer is part of the simple map frame layout and is colored by the map theme (set before the bar is
						-- shown, the footer's show script uses it)
						mapTheme.footerFrame = cFrame
						mapTheme.footer = cFrame.back
						mapTheme.footerTexture = cFrame.t
						cFrame:Show()
						mapTheme.PlaceCoords(false)
						ApplyMapTheme()
						LeaMapsLC.RefreshMapLines()
					else
						cFrame:Show()
						FitBar()
					end
				else
					-- Hide the bar, put the game's coordinates back and turn them off
					cFrame:Hide()
					if ApplyMapTheme then
						mapTheme.footerFrame, mapTheme.footer, mapTheme.footerTexture = nil, nil, nil
						LeaMapsLC.RefreshMapLines()
					end
					RestoreCoords()
					SetCVar("worldMapShowPlayerCoords", "0")
					SetCVar("worldMapShowCursorCoords", "0")
				end
				return true
			end

		end

		-- Function to set up the option if needed and apply its state. If the map frame can't be changed now (another addon
		-- made it protected and combat has started), it's done when it can be changed again.
		local coordsPending, coordsWaiting
		local function UpdateCoords()
			if LeaMapsLC["ShowCoords"] == "On" and not SetCoordsState and LeaMapsLC:CanChangeMap() then SetupCoords() end
			if SetCoordsState then
				coordsPending = not SetCoordsState()
			else
				coordsPending = LeaMapsLC["ShowCoords"] == "On" and not LeaMapsLC:CanChangeMap() -- Couldn't be set up yet
			end
			if coordsPending and not coordsWaiting then
				coordsWaiting = true
				LeaMapsLC:AddMapLock(function(lock)
					if not lock and coordsPending then UpdateCoords() end
				end)
			end
		end

		-- Set up the option at login if it's on and when the option is clicked
		if LeaMapsLC["ShowCoords"] == "On" then UpdateCoords() end
		LeaMapsCB["ShowCoords"]:HookScript("OnClick", UpdateCoords)

		----------------------------------------------------------------------
		-- Unlock map frame
		----------------------------------------------------------------------

		-- The option doesn't need a reload. With the option on, the map can be dragged. With it off, the map stays where it
		-- was put but can't be dragged (Reset map layout at the bottom left of the panel puts it back in its default
		-- position). Nothing below is set up at login unless the option is on or the map has been moved. The map position
		-- code is set up when it's first needed and the code for dragging is set up when the option is first turned on
		-- (each only once).
		-- Keep it this way when changing this code: if the option is unchecked at login, nothing in this section may run
		-- at login (no frames, hooks, events, timers or changes to the map frame), apart from the checkbox click hook at the
		-- end and the map position code when the map has been moved (needed to put it where it was left). Anything new
		-- goes in SetupMapPosition or SetupMapDrag, not at the top level of this section.

		local SetMapPositionFunc, ClampMapPosition, AnchorMapTopLeft, IsValidMapPoint, MapHasRect -- Map position (set up below)
		local SetUnlockState -- Function to apply the option state (set when dragging is first set up)

		-- Function to check if the map has been moved (its saved position is not the one Reset map layout sets)
		local function IsMapMoved()
			return LeaMapsLC["MapPosA"] ~= "TOPLEFT" or LeaMapsLC["MapPosR"] ~= "TOPLEFT" or LeaMapsLC["MapPosX"] ~= 16 or LeaMapsLC["MapPosY"] ~= -94
				or LeaMapsLC["MaxMapPosA"] ~= "CENTER" or LeaMapsLC["MaxMapPosR"] ~= "CENTER" or LeaMapsLC["MaxMapPosX"] ~= 0 or LeaMapsLC["MaxMapPosY"] ~= 0
		end

		----------------------------------------------------------------------
		-- Map position
		----------------------------------------------------------------------

		local function SetupMapPosition()

			LeaMapsLC.MapPositionSetUp = true -- Used by Reset map layout

			-- Function to check if the map frame has a position on screen (it can be missing or secret)
			MapHasRect = function()
				local left = WorldMapFrame:GetLeft()
				if issecretvalue and issecretvalue(left) then return false end
				return left ~= nil
			end

			-- Function to check if map frame position values can be saved (they can be missing or secret)
			IsValidMapPoint = function(a, r, x, y)
				if issecretvalue and (issecretvalue(a) or issecretvalue(r) or issecretvalue(x) or issecretvalue(y)) then return false end
				return type(a) == "string" and type(r) == "string" and type(x) == "number" and type(y) == "number"
			end

			-- Function to anchor the windowed map frame by its top left corner (like the default UI). The game saves a dragged
			-- frame from its nearest point (such as the bottom or center) and the map frame gets wider when the quest panel
			-- is shown, so any other anchor makes the map move when the quest panel is toggled.
			AnchorMapTopLeft = function()
				if not LeaMapsLC:CanChangeMap() or WorldMapFrame:IsMaximized() then return end
				local left, top, scale = WorldMapFrame:GetLeft(), WorldMapFrame:GetTop(), WorldMapFrame:GetEffectiveScale()
				local screenTop, uiScale = UIParent:GetTop(), UIParent:GetEffectiveScale()
				if issecretvalue and (issecretvalue(left) or issecretvalue(top) or issecretvalue(scale) or issecretvalue(screenTop)
				or issecretvalue(uiScale)) then
					return -- Can be secret in combat
				end
				if not left or not top or not screenTop or not scale or scale <= 0 then return end
				local x, y = left, top - screenTop * uiScale / scale -- Map frame units
				WorldMapFrame:ClearAllPoints()
				WorldMapFrame:SetPoint("TOPLEFT", UIParent, "TOPLEFT", x, y)
				LeaMapsLC["MapPosA"], LeaMapsLC["MapPosR"], LeaMapsLC["MapPosX"], LeaMapsLC["MapPosY"] = "TOPLEFT", "TOPLEFT", x, y
			end

			-- Function to move the map frame back if too much of it is off the screen. The map can go off any side of the
			-- screen until about 100 screen pixels of it are left on the screen (if the map is moved off the top,
			-- the title bar can be off the screen, Reset map layout at the bottom left of the panel brings it back).
			local mapKeepPixels = 100
			ClampMapPosition = function()
				if not LeaMapsLC:CanChangeMap() then return end
				local left, right, top, bottom = WorldMapFrame:GetLeft(), WorldMapFrame:GetRight(), WorldMapFrame:GetTop(), WorldMapFrame:GetBottom()
				local scale, uiScale = WorldMapFrame:GetEffectiveScale(), UIParent:GetEffectiveScale()
				local screenW, screenH = UIParent:GetSize()
				if issecretvalue and (issecretvalue(left) or issecretvalue(right) or issecretvalue(top) or issecretvalue(bottom)
				or issecretvalue(scale) or issecretvalue(uiScale) or issecretvalue(screenW) or issecretvalue(screenH)) then
					return -- Can be secret in combat
				end
				if not left or not top or not scale or scale <= 0 then return end
				-- Screen size in map frame units
				screenW, screenH = screenW * uiScale / scale, screenH * uiScale / scale
				-- Amount to keep on the screen in map frame units (768 units at scale 1 is the screen height)
				local physHeight = GetPhysicalScreenSize and select(2, GetPhysicalScreenSize())
				local keep = 300
				if physHeight and physHeight > 0 then keep = mapKeepPixels * 768 / physHeight / scale end
				local width, height = right - left, top - bottom
				local offX, offY = math.max(0, width - keep), math.max(0, height - keep) -- How far it can go off each side
				local dx, dy = 0, 0
				if left < -offX then dx = -offX - left elseif right > screenW + offX then dx = screenW + offX - right end
				if top > screenH + offY then dy = screenH + offY - top elseif bottom < -offY then dy = -offY - bottom end
				if dx == 0 and dy == 0 then return end
				if WorldMapFrame:GetNumPoints() ~= 1 then return end
				local a, rel, r, x, y = WorldMapFrame:GetPoint()
				if not IsValidMapPoint(a, r, x, y) then return end
				WorldMapFrame:SetPoint(a, rel, r, x + dx, y + dy)
			end

			-- Function to set map position (not while the map frame cannot be changed)
			SetMapPositionFunc = function()
				if (LeaMapsLC["UnlockMap"] ~= "On" and not IsMapMoved()) or not LeaMapsLC:CanChangeMap() then return end
				WorldMapFrame:ClearAllPoints()
				if not WorldMapFrame:IsMaximized() then
					WorldMapFrame:SetPoint(LeaMapsLC["MapPosA"], UIParent, LeaMapsLC["MapPosR"], LeaMapsLC["MapPosX"], LeaMapsLC["MapPosY"])
				else
					WorldMapFrame:SetPoint(LeaMapsLC["MaxMapPosA"], UIParent, LeaMapsLC["MaxMapPosR"], LeaMapsLC["MaxMapPosX"], LeaMapsLC["MaxMapPosY"])
				end
				ClampMapPosition()
				-- Positions saved before the map was anchored by its top left corner are changed over
				if LeaMapsLC["MapPosA"] ~= "TOPLEFT" or LeaMapsLC["MapPosR"] ~= "TOPLEFT" then AnchorMapTopLeft() end
			end

			-- Fix for World Quest Tracker to set map window centralised to disabled
			EventUtil.ContinueOnAddOnLoaded("WorldQuestTracker", function()
				if WQTrackerDB and WQTrackerDB.profiles and WQTrackerDB.profiles.Default and WQTrackerDB.profiles.Default.map_frame_anchor and WQTrackerDB.profiles.Default.map_frame_anchor == "center" then
					WQTrackerDB.profiles.Default.map_frame_anchor = "left"
				end
			end)

			-- Set map position when map size is toggled, map size is changed and when it's set up
			hooksecurefunc(WorldMapFrame, "SynchronizeDisplayState", SetMapPositionFunc)
			hooksecurefunc(WorldMapFrame, "OnFrameSizeChanged", SetMapPositionFunc) -- Needed when maximising the map

		end

		----------------------------------------------------------------------
		-- Allow map frame movement
		----------------------------------------------------------------------

		local function SetupMapDrag()

			local mapMoving

			-- The map frame is moved by the addon (not with the game's StartMoving). The game's StartMoving can make the
			-- map frame jump a long way when dragging starts, so the map frame keeps its own anchor and is moved by the
			-- distance the pointer has moved since dragging started. The update script only runs while the map frame is
			-- moving.
			local StopMapMove -- Defined below
			local mapMover = CreateFrame("Frame")
			mapMover:Hide()
			local dragA, dragR, dragX, dragY, dragCX, dragCY -- Map frame anchor and pointer position when dragging started

			-- Function to get the pointer position in map frame units (nothing if a value is missing or secret)
			local function GetMapCursor()
				local x, y = GetCursorPosition()
				local scale = WorldMapFrame:GetEffectiveScale()
				if issecretvalue and (issecretvalue(x) or issecretvalue(y) or issecretvalue(scale)) then return end
				if not x or not y or not scale or scale <= 0 then return end
				return x / scale, y / scale
			end

			mapMover:SetScript("OnUpdate", function()
				-- Stop if the button was let go somewhere the drag stop was not seen or the map frame cannot be changed
				if not IsMouseButtonDown("LeftButton") or not LeaMapsLC:CanChangeMap() then
					StopMapMove()
					return
				end
				local cx, cy = GetMapCursor()
				if not cx or (cx == mapMover.cx and cy == mapMover.cy) then return end -- (nothing to do if the pointer hasn't moved)
				mapMover.cx, mapMover.cy = cx, cy
				WorldMapFrame:SetPoint(dragA, UIParent, dragR, dragX + cx - dragCX, dragY + cy - dragCY)
			end)

			-- Function to start moving the map frame (not while the map frame cannot be changed)
			local function StartMapMove()
				if mapMoving or LeaMapsLC["UnlockMap"] ~= "On" or not LeaMapsLC:CanChangeMap() then return end
				-- Another addon's frames anchored to the map frame can leave it with no position so put the map frame
				-- back at its saved position
				if not MapHasRect() or WorldMapFrame:GetNumPoints() ~= 1 then
					SetMapPositionFunc()
					return
				end
				local a, rel, r, x, y = WorldMapFrame:GetPoint()
				if not IsValidMapPoint(a, r, x, y) or (issecretvalue and issecretvalue(rel)) or rel ~= UIParent then
					SetMapPositionFunc()
					return
				end
				local cx, cy = GetMapCursor()
				if not cx then return end
				dragA, dragR, dragX, dragY, dragCX, dragCY = a, r, x, y, cx, cy
				mapMover.cx, mapMover.cy = cx, cy
				mapMoving = true
				mapMover:Show()
			end

			-- Function to stop moving the map frame and save its position
			StopMapMove = function()
				if not mapMoving then return end
				mapMoving = nil
				mapMover:Hide()
				if not LeaMapsLC:CanChangeMap() then return end
				WorldMapFrame:SetUserPlaced(false)
				ClampMapPosition()
				-- (dragging keeps the map frame's anchor, so it only needs anchoring by its top left corner if it wasn't already)
				if dragA ~= "TOPLEFT" or dragR ~= "TOPLEFT" then AnchorMapTopLeft() end
				-- Save map frame position (if it's not valid, put the map frame back at its saved position)
				local a, void, r, x, y = WorldMapFrame:GetPoint()
				if not IsValidMapPoint(a, r, x, y) then
					SetMapPositionFunc()
					return
				end
				if WorldMapFrame:IsMaximized() then
					LeaMapsLC["MaxMapPosA"], LeaMapsLC["MaxMapPosR"], LeaMapsLC["MaxMapPosX"], LeaMapsLC["MaxMapPosY"] = a, r, x, y
				else
					LeaMapsLC["MapPosA"], LeaMapsLC["MapPosR"], LeaMapsLC["MapPosX"], LeaMapsLC["MapPosY"] = a, r, x, y
				end
			end

			-- Enable movement (the map frame's movable and clamp settings are kept so they can be put back when the option is
			-- turned off, SetUnlockState sets them)
			local wasMovable, wasClamped = WorldMapFrame:IsMovable(), WorldMapFrame:IsClampedToScreen()
			WorldMapFrame:RegisterForDrag("LeftButton")
			WorldMapFrame:HookScript("OnDragStart", StartMapMove)
			WorldMapFrame:HookScript("OnDragStop", StopMapMove)

			-- Stop moving the map frame when combat starts (combat lockdown starts after this event and another addon
			-- may make the map frame protected during it, the event is only registered while the option is on)
			local moveEvents = CreateFrame("Frame")
			moveEvents:SetScript("OnEvent", StopMapMove)

			-- Allow map to be moved by the title bar (needed for simple map frame)
			if LeaMapsCB["MapTitleFrame"] then
				LeaMapsCB["MapTitleFrame"]:RegisterForDrag("LeftButton") -- (it takes the mouse while the option is on, see SetUnlockState)
				LeaMapsCB["MapTitleFrame"]:SetScript("OnDragStart", StartMapMove)
				LeaMapsCB["MapTitleFrame"]:SetScript("OnDragStop", StopMapMove)
			end

			-- The game's clamp to screen is not used while the option is on. Its single clamp area cannot let the map go far
			-- off the top and far off the bottom at the same time (when it is set up to, the map jumps when it is clicked and
			-- gets stuck), so the map can be dragged freely and is moved back on the screen when it is dropped (see
			-- ClampMapPosition). It's turned off in SetUnlockState.

			-- Function to set map movement clickable area (not while the map frame cannot be changed). With the simple map
			-- frame, the clickable area follows the visible border while the option is on or a theme with a casing is used
			-- (see SetCasingHitRect, it includes the casing and the grab area). Otherwise, with the option on, the clickable
			-- area goes 10 past the map frame on every side. With it off, it's the same as without the option.
			local function SetMapHitRect()
				if not LeaMapsLC:CanChangeMap() then return end
				if (mapTheme.pads or LeaMapsLC["UnlockMap"] == "On") and LeaMapsLC.SetCasingHitRect then LeaMapsLC.SetCasingHitRect() return end
				if LeaMapsLC["UnlockMap"] == "On" then
					WorldMapFrame:SetHitRectInsets(-10, -10, -10, -10)
				elseif LeaMapsLC["SimpleMapFrame"] == "On" then
					WorldMapFrame:SetHitRectInsets(0, 0, 44, 0)
				else
					WorldMapFrame:SetHitRectInsets(0, 0, 0, 0)
				end
			end

			-- Themes with a casing use it to put the normal clickable area back when another theme is chosen
			LeaMapsLC.RestoreMapHitRect = SetMapHitRect

			-- Function to apply the option state (returns false if the map frame can't be changed now)
			SetUnlockState = function()
				if not LeaMapsLC:CanChangeMap() then return false end
				local on = LeaMapsLC["UnlockMap"] == "On"
				if on then
					moveEvents:RegisterEvent("PLAYER_REGEN_DISABLED")
				else
					StopMapMove()
					moveEvents:UnregisterAllEvents()
				end
				WorldMapFrame:SetMovable(on or wasMovable)
				WorldMapFrame:SetClampedToScreen(not on and wasClamped)
				if LeaMapsCB["MapTitleFrame"] then LeaMapsCB["MapTitleFrame"]:EnableMouse(on) end
				SetMapHitRect() -- (the map position is set by UpdateUnlockMap straight after this)
				return true
			end

		end

		----------------------------------------------------------------------
		-- Apply the option
		----------------------------------------------------------------------

		-- Function to set up what's needed and apply the option state. If the map frame can't be changed now (another
		-- addon made it protected and combat has started), it's done when it can be changed again.
		local unlockPending, unlockWaiting
		local function UpdateUnlockMap()
			if not LeaMapsLC:CanChangeMap() then
				unlockPending = true
				if not unlockWaiting then
					unlockWaiting = true
					LeaMapsLC:AddMapLock(function(lock)
						if not lock and unlockPending then UpdateUnlockMap() end
					end)
				end
				return
			end
			unlockPending = nil
			local on = LeaMapsLC["UnlockMap"] == "On"
			if not SetMapPositionFunc and (on or IsMapMoved()) then SetupMapPosition() end
			if not SetUnlockState and on then SetupMapDrag() end
			if SetUnlockState then SetUnlockState() end
			if SetMapPositionFunc then SetMapPositionFunc() end
		end

		-- Set up at login if the option is on or the map has been moved, and when the option is clicked
		if LeaMapsLC["UnlockMap"] == "On" or IsMapMoved() then UpdateUnlockMap() end
		LeaMapsCB["UnlockMap"]:HookScript("OnClick", LeaMapsLC:OutOfCombat(UpdateUnlockMap, "UnlockMap"))

		----------------------------------------------------------------------
		-- Auto change zones
		----------------------------------------------------------------------

		-- The option doesn't need a reload. Nothing below is set up unless the option is on, either at login or when it's
		-- turned on (SetupAutoChangeZones only runs once). While the option is off, the hook does nothing and the zone
		-- events are unregistered.
		-- The map is never changed by our own code. It's changed with C_Map.OpenWorldMap, which asks the game to open the
		-- map at a map ID: the game sends its WORLD_MAP_OPEN event and the map's own code changes the map (the map is
		-- already open, so it's only changed to the new zone, see QuestLogOwnerMixin:HandleUserActionOpenSelf). Nothing
		-- is done while the map is closed (the game shows the player zone when the map is opened) or if a value is secret.
		-- C_Map.OpenWorldMap can't be used in combat, so in combat the map is changed when combat ends (if the map is
		-- still showing the zone you were in before).
		-- Keep it this way when changing this code: if the option is unchecked at login, nothing in this section may run
		-- at login (no frames, hooks, events or timers), apart from the checkbox click hook at the end. Anything new goes in
		-- SetupAutoChangeZones, not at the top level of this section.
		do

			local zoneEvent, constPlayerZone

			-- Function to get the player zone (nothing if it's missing or secret)
			local function GetPlayerZone()
				local zone = C_Map.GetBestMapForUnit("player")
				if issecretvalue and issecretvalue(zone) then return end
				return zone
			end

			-- Function to set up the option (the first time it's turned on)
			local function SetupAutoChangeZones()

				-- Store the player zone when the map changes
				hooksecurefunc(WorldMapFrame, "OnMapChanged", function()
					if LeaMapsLC["AutoChangeZones"] ~= "On" then return end
					constPlayerZone = GetPlayerZone()
				end)

				-- If the map was showing the player zone before the zone change, show the new player zone after it (only while
				-- the map is open)
				zoneEvent = CreateFrame("FRAME")
				zoneEvent:SetScript("OnEvent", function()
					if InCombatLockdown() then return end -- (the player zone from before combat is kept so the map is changed when combat ends)
					local newPlayerZone = GetPlayerZone()
					if WorldMapFrame:IsShown() then
						local newMapID = WorldMapFrame:GetMapID()
						if issecretvalue and issecretvalue(newMapID) then newMapID = nil end
						if newMapID and newMapID > 0 and newPlayerZone and newPlayerZone > 0 and constPlayerZone and constPlayerZone > 0 and newMapID == constPlayerZone and newPlayerZone ~= newMapID then
							if C_Map.MapHasArt(newPlayerZone) then -- (some maps, such as some small indoor areas, have no art to show)
								C_Map.OpenWorldMap(newPlayerZone)
							end
						end
					end
					constPlayerZone = newPlayerZone
				end)

			end

			-- Function to set the option (the zone events only run while the option is on)
			local function SetAutoChangeZonesState()
				if LeaMapsLC["AutoChangeZones"] == "On" then
					constPlayerZone = GetPlayerZone()
					zoneEvent:RegisterEvent("ZONE_CHANGED_NEW_AREA")
					zoneEvent:RegisterEvent("ZONE_CHANGED")
					zoneEvent:RegisterEvent("ZONE_CHANGED_INDOORS")
					zoneEvent:RegisterEvent("PLAYER_REGEN_ENABLED")
				else
					zoneEvent:UnregisterAllEvents()
				end
			end

			-- Set up the option at login if it's on and when the option is clicked
			local function UpdateAutoChangeZones()
				if LeaMapsLC["AutoChangeZones"] == "On" and not zoneEvent then SetupAutoChangeZones() end
				if zoneEvent then SetAutoChangeZonesState() end
			end
			if LeaMapsLC["AutoChangeZones"] == "On" then UpdateAutoChangeZones() end
			LeaMapsCB["AutoChangeZones"]:HookScript("OnClick", UpdateAutoChangeZones)

		end

		----------------------------------------------------------------------
		-- Disable map fade while moving
		----------------------------------------------------------------------

		-- Function to set map fade
		local function SetMapFade()
			if LeaMapsLC["NoMapFade"] == "On" then
				SetCVar("mapFade", "0")
			else
				SetCVar("mapFade", "1")
			end
		end

		-- Set map fade when option is clicked and at login if the option is on (if it's off at login, the game's own map
		-- fade setting is left alone)
		LeaMapsCB["NoMapFade"]:HookScript("OnClick", SetMapFade)
		if LeaMapsLC["NoMapFade"] == "On" then SetMapFade() end

		----------------------------------------------------------------------
		-- Disable map emote when opening the map
		----------------------------------------------------------------------

		-- The map performs the reading emote in its OnShow script so it is cancelled straight after (this only runs when
		-- the map is shown, unlike a hook on C_ChatInfo.PerformEmote which would run for every emote). The option doesn't
		-- need a reload. The hook is only added when the option is first turned on (at login or when it's clicked) and does
		-- nothing while the option is off.
		-- Keep it this way when changing this code: if the option is unchecked at login, nothing here may run at login,
		-- apart from the checkbox click hook.
		do
			local emoteHooked
			local function SetMapEmote()
				if LeaMapsLC["NoMapEmote"] ~= "On" or emoteHooked then return end
				emoteHooked = true
				WorldMapFrame:HookScript("OnShow", function()
					if LeaMapsLC["NoMapEmote"] == "On" then
						C_ChatInfo.CancelEmote()
					end
				end)
			end
			if LeaMapsLC["NoMapEmote"] == "On" then SetMapEmote() end
			LeaMapsCB["NoMapEmote"]:HookScript("OnClick", SetMapEmote)
		end

		----------------------------------------------------------------------
		-- Show additional icons
		----------------------------------------------------------------------

		-- The option doesn't need a reload. Nothing below is set up unless the option is on, either at login or when it's
		-- turned on (SetupIcons only runs once). While the option is off, the icons are removed and the map's data provider
		-- shows nothing.
		-- Keep it this way when changing this code: if the option is unchecked at login, nothing in this section may run
		-- at login (no frames, hooks, data providers, events or timers), apart from the checkbox click hook at the end.
		-- Anything new goes in SetupIcons, not at the top level of this section.
		local iconsProvider -- The map data provider for the icons (set when the option is first set up)

		local function SetupIcons()

			-- Get table from file
			local PinData = Leatrix_Maps["Icons"]

			-- Create table
			local LeaMix = CreateFromMixins(MapCanvasDataProviderMixin)

			function LeaMix:RefreshAllData()

				-- Remove all pins created by Leatrix Maps
				self:GetMap():RemoveAllPinsByTemplate("LeaMapsGlobalPinTemplate")

				-- Show nothing while the option is off
				if LeaMapsLC["ShowIcons"] ~= "On" then return end

				-- Show new pins if option is enabled
				do

					-- Make new pins
					local pMapID = WorldMapFrame.mapID
					if PinData[pMapID] then
						local count = #PinData[pMapID]
						for i = 1, count do

							-- Do nothing if pinInfo has no entry for zone we are looking at
							local pinInfo = PinData[pMapID][i]
							if not pinInfo then return nil end

							local atlasName, journalID -- (the pin is only made if the icon has a texture)

							-- Portal - Horde
							if pinInfo[1] == "PortalH" and playerFaction == "Horde" then
								atlasName = "TaxiNode_Continent_Horde"
								if pinInfo[7] and not C_QuestLog.IsQuestFlaggedCompleted(pinInfo[7]) then atlasName = nil end -- Do nothing if first quest not completed
								if pinInfo[8] and C_QuestLog.IsQuestFlaggedCompleted(pinInfo[8]) then atlasName = nil end -- Do nothing if second quest is completed

							-- Portal - Alliance
							elseif pinInfo[1] == "PortalA" and playerFaction == "Alliance" then
								atlasName = "TaxiNode_Continent_Alliance"
								if pinInfo[7] and not C_QuestLog.IsQuestFlaggedCompleted(pinInfo[7]) then atlasName = nil end -- Do nothing if first quest not completed
								if pinInfo[8] and C_QuestLog.IsQuestFlaggedCompleted(pinInfo[8]) then atlasName = nil end -- Do nothing if second quest is completed

							-- Portal - Neutral
							elseif pinInfo[1] == "PortalN" then
								atlasName = "TaxiNode_Continent_Neutral"
								if pinInfo[7] and not C_QuestLog.IsQuestFlaggedCompleted(pinInfo[7]) then atlasName = nil end -- Do nothing if first quest not completed
								if pinInfo[8] and C_QuestLog.IsQuestFlaggedCompleted(pinInfo[8]) then atlasName = nil end -- Do nothing if second quest is completed

							-- Chest
							elseif pinInfo[1] == "Chest" then
								atlasName = "ChallengeMode-icon-chest"

							-- Arrow
							elseif pinInfo[1] == "Arrow" then
								atlasName = "Garr_LevelUpgradeArrow"
								journalID = pinInfo[7]

							-- Taxi - Neutral (as used in Korthia for Flayedwing Transporter)
							elseif pinInfo[1] == "TaxiN" then
								atlasName = "warfront-neutralhero-gold"

							end

							-- Acquire the pin if it has a texture (the pin keeps the table, so each pin has its own)
							if atlasName then
								local myPOI = {atlasName = atlasName, journalID = journalID, position = CreateVector2D(pinInfo[2] / 100, pinInfo[3] / 100), name = pinInfo[4], description = pinInfo[5]}
								local pin = self:GetMap():AcquirePin("LeaMapsGlobalPinTemplate", myPOI)
								pin.Texture:SetRotation(0)
								pin.HighlightTexture:SetRotation(0)
								if pinInfo[1] == "Arrow" then
									pin.Texture:SetRotation(pinInfo[6])
									pin.HighlightTexture:SetRotation(pinInfo[6])
								elseif pinInfo[1] == "TaxiN" then
									pin:SetSize(28, 28)
									pin.Texture:SetSize(28, 28)
									pin.HighlightTexture:SetSize(28, 28)
								end
							end

						end
					end

				end

			end

			_G.LeaMapsGlobalPinMixin = BaseMapPoiPinMixin:CreateSubPin("PIN_FRAME_LEVEL_DUNGEON_ENTRANCE")
			_G.LeaMapsGlobalPinMixin.SetPassThroughButtons = function() end

			function LeaMapsGlobalPinMixin:OnAcquired(myInfo)
				BaseMapPoiPinMixin.OnAcquired(self, myInfo)
				self.journalID = myInfo.journalID
			end

			WorldMapFrame:AddDataProvider(LeaMix)
			iconsProvider = LeaMix

		end

		-- Set up the option at login if it's on and when the option is clicked (the icons are shown or removed straight away)
		local function UpdateIcons()
			if LeaMapsLC["ShowIcons"] == "On" and not iconsProvider and InCombatLockdown() then LeaMapsLC:AfterCombat(UpdateIcons) return end -- (set up after combat)
			if LeaMapsLC["ShowIcons"] == "On" and not iconsProvider then SetupIcons() return end -- (adding the data provider shows the icons)
			if iconsProvider then iconsProvider:RefreshAllData() end
		end
		if LeaMapsLC["ShowIcons"] == "On" then UpdateIcons() end
		LeaMapsCB["ShowIcons"]:HookScript("OnClick", UpdateIcons)

		----------------------------------------------------------------------
		-- Show unexplored areas
		----------------------------------------------------------------------

		-- The option doesn't need a reload. Nothing below is set up unless the option is on, either at login or when it's
		-- turned on (SetupRevealMap only runs once). While the option is off, the pin hooks do nothing and the overlays
		-- are hidden.
		-- Keep it this way when changing this code: if the option is unchecked at login, nothing in this section may run
		-- at login (no frames, hooks, events, timers or textures), apart from the checkbox click hook at the end. Anything
		-- new goes in SetupRevealMap, not at the top level of this section.
		local SetRevealState -- Function to show or hide the overlays now (set when the option is first set up)

		local function SetupRevealMap()

			-- Don't reveal garrisons for player faction
			if playerFaction == "Alliance" then
				-- Remove Alliance garrison texture
				Leatrix_Maps["Reveal"][556]["223:279:194:0"] = string.gsub(Leatrix_Maps["Reveal"][556]["223:279:194:0"], "1037663", "")
			elseif playerFaction == "Horde" then
				-- Remove Horde garrison texture
				Leatrix_Maps["Reveal"][542]["267:257:336:327"] = string.gsub(Leatrix_Maps["Reveal"][542]["267:257:336:327"], "1003342", "")
			end

			-- Overlays are textures of our own created on the map exploration pins (world map and battlefield map).
			-- Blizzard's texture pools, texture load groups and pin fields are never changed, so the map's own code
			-- never reads anything the addon wrote. Overlays are drawn after Blizzard's RefreshOverlays and hidden
			-- after Blizzard's RemoveAllData (both post-hooks).

			local revealState = setmetatable({}, {__mode = "k"}) -- Per pin state, keyed by pin (never stored on the pin)

			-- Function to get the state for a pin
			local function GetRevealState(pin)
				local state = revealState[pin]
				if not state then
					state = {textures = {}, numActive = 0, tinted = false}
					revealState[pin] = state
				end
				return state
			end

			-- Function to hide all overlays on a pin (textures are kept for reuse)
			local function ReleaseOverlays(pin)
				local state = revealState[pin]
				if not state then return end
				local textures = state.textures
				for i = 1, state.numActive do
					local texture = textures[i]
					texture:Hide()
					texture:SetTexture(nil) -- (its only anchor is set again when it's used)
				end
				state.numActive = 0
			end

			-- Function to get an overlay texture (created once, reused after that)
			local function AcquireOverlay(pin, state)
				local index = state.numActive + 1
				local texture = state.textures[index]
				if not texture then
					texture = pin:CreateTexture(nil, "ARTWORK", nil, -1)
					state.textures[index] = texture
				end
				state.numActive = index
				return texture
			end

			-- Function to set the tint of a pin's overlays (only zone maps are tinted)
			local function ApplyTint(state)
				local r, g, b, a = 1, 1, 1, 1
				if state.tinted and LeaMapsLC["RevTint"] == "On" then
					r, g, b, a = LeaMapsLC["RevTintR"], LeaMapsLC["RevTintG"], LeaMapsLC["RevTintB"], LeaMapsLC["RevTintA"]
				end
				local textures = state.textures
				for i = 1, state.numActive do
					textures[i]:SetVertexColor(r, g, b, a)
				end
			end

			-- Function to get the overlays of a map art from the Show unexplored areas data (read once for each map art, as the
			-- data doesn't change): {key, width, height, offsetX, offsetY, {file IDs}}
			local zoneOverlays = {}
			local function GetZoneOverlays(artID)
				local list = zoneOverlays[artID]
				if list then return list end
				list = {}
				for key, files in pairs(Leatrix_Maps["Reveal"][artID]) do
					local width, height, offsetX, offsetY = strsplit(":", key)
					local fileDataIDs = {strsplit(",", files)}
					for i = 1, #fileDataIDs do fileDataIDs[i] = tonumber(fileDataIDs[i]) end
					list[#list + 1] = {key, tonumber(width), tonumber(height), tonumber(offsetX), tonumber(offsetY), fileDataIDs}
				end
				zoneOverlays[artID] = list
				return list
			end

			-- Function to show overlays for unexplored areas (runs after Blizzard_SharedMapDataProviders\MapExplorationDataProvider RefreshOverlays)
			local tileExists, zoneMapType = {}, {} -- (explored tiles, reused, and each map's type, kept as it doesn't change)
			local artLayers = {} -- (each map art's layers, kept as they don't change)
			local function RefreshOverlays(pin)

				-- Remove existing overlays
				ReleaseOverlays(pin)
				if LeaMapsLC["RevealMap"] ~= "On" then return end -- (option is off, the overlays stay hidden)

				local map = pin:GetMap(); if not map then return end
				local mapID = map:GetMapID(); if not mapID then return end
				local artID = C_Map.GetMapArtID(mapID); if not artID or not Leatrix_Maps["Reveal"][artID] then return end

				-- Store already explored tiles in a table so they can be ignored (the table is reused)
				local TileExists = table.wipe(tileExists)
				local exploredMapTextures = C_MapExplorationInfo.GetExploredMapTextures(mapID)
				if exploredMapTextures then
					for i, exploredTextureInfo in ipairs(exploredMapTextures) do
						local key = exploredTextureInfo.textureWidth .. ":" .. exploredTextureInfo.textureHeight .. ":" .. exploredTextureInfo.offsetX .. ":" .. exploredTextureInfo.offsetY
						TileExists[key] = true
					end
				end

				-- Get the sizes (layer index is kept locally, the pin's own layerIndex is never written)
				local layerIndex = map:GetCanvasContainer():GetCurrentLayerIndex()
				local layers = artLayers[artID]
				if not layers then
					layers = C_Map.GetMapArtLayers(mapID)
					artLayers[artID] = layers -- (read once for each map art, as it doesn't change)
				end
				local layerInfo = layers and layers[layerIndex]
				if not layerInfo then return end
				local TILE_SIZE_WIDTH = layerInfo.tileWidth
				local TILE_SIZE_HEIGHT = layerInfo.tileHeight

				-- Get the map type (needed to make sure only zone maps are tinted)
				local mapType = zoneMapType[mapID]
				if mapType == nil then
					local mapInfo = C_Map.GetMapInfo(mapID)
					mapType = mapInfo and mapInfo.mapType or false
					zoneMapType[mapID] = mapType
				end
				local state = GetRevealState(pin)
				state.tinted = mapType == 3

				-- Show textures if they are in database and have not been explored
				for void, overlay in ipairs(GetZoneOverlays(artID)) do
					if not TileExists[overlay[1]] then
						local width, height, offsetX, offsetY, fileDataIDs = overlay[2], overlay[3], overlay[4], overlay[5], overlay[6]
						local numTexturesWide = math.ceil(width/TILE_SIZE_WIDTH)
						local numTexturesTall = math.ceil(height/TILE_SIZE_HEIGHT)
						local texturePixelWidth, textureFileWidth, texturePixelHeight, textureFileHeight
						for j = 1, numTexturesTall do
							if ( j < numTexturesTall ) then
								texturePixelHeight = TILE_SIZE_HEIGHT
								textureFileHeight = TILE_SIZE_HEIGHT
							else
								texturePixelHeight = math.fmod(height, TILE_SIZE_HEIGHT)
								if ( texturePixelHeight == 0 ) then
									texturePixelHeight = TILE_SIZE_HEIGHT
								end
								textureFileHeight = 16
								while(textureFileHeight < texturePixelHeight) do
									textureFileHeight = textureFileHeight * 2
								end
							end
							for k = 1, numTexturesWide do
								local texture = AcquireOverlay(pin, state)
								if ( k < numTexturesWide ) then
									texturePixelWidth = TILE_SIZE_WIDTH
									textureFileWidth = TILE_SIZE_WIDTH
								else
									texturePixelWidth = math.fmod(width, TILE_SIZE_WIDTH)
									if ( texturePixelWidth == 0 ) then
										texturePixelWidth = TILE_SIZE_WIDTH
									end
									textureFileWidth = 16
									while(textureFileWidth < texturePixelWidth) do
										textureFileWidth = textureFileWidth * 2
									end
								end
								texture:SetSize(texturePixelWidth, texturePixelHeight)
								texture:SetTexCoord(0, texturePixelWidth/textureFileWidth, 0, texturePixelHeight/textureFileHeight)
								texture:SetPoint("TOPLEFT", pin, "TOPLEFT", offsetX + (TILE_SIZE_WIDTH * (k-1)), -(offsetY + (TILE_SIZE_HEIGHT * (j - 1))))
								texture:SetTexture(fileDataIDs[((j - 1) * numTexturesWide) + k], nil, nil, "TRILINEAR")
								texture:Show()
							end
						end
					end
				end

				-- Set tint
				ApplyTint(state)

			end

			-- Function to hook a map exploration pin (post-hooks only)
			local hookedPins = {} -- Pins that are hooked (used to show or hide the overlays when the option is clicked)
			local function SetupRevealPin(pin)
				hookedPins[pin] = true
				if pin.RemoveAllData then hooksecurefunc(pin, "RemoveAllData", ReleaseOverlays) end
				hooksecurefunc(pin, "RefreshOverlays", RefreshOverlays)
				-- Draw now if the map is already showing (such as the battlefield map)
				local map = pin:GetMap()
				if map and map:IsShown() then RefreshOverlays(pin) end
			end

			-- Hook the world map and battlefield map exploration pins
			for pin in WorldMapFrame:EnumeratePinsByTemplate("MapExplorationPinTemplate") do
				SetupRevealPin(pin)
			end
			local function SetupBattlefieldPins()
				for pin in BattlefieldMapFrame:EnumeratePinsByTemplate("MapExplorationPinTemplate") do
					SetupRevealPin(pin)
				end
			end
			if BattlefieldMapFrame then
				SetupBattlefieldPins()
			else
				-- The battlefield map isn't loaded yet so hook its pins when the game loads it
				local bfLoadEvents = CreateFrame("Frame")
				bfLoadEvents:RegisterEvent("ADDON_LOADED")
				bfLoadEvents:SetScript("OnEvent", function(self, event, name)
					if name == "Blizzard_BattlefieldMap" then
						self:UnregisterEvent("ADDON_LOADED")
						SetupBattlefieldPins()
					end
				end)
			end

			-- Create tint frame
			local tintFrame = LeaMapsLC:CreatePanel("Show unexplored areas", "tintFrame")

			-- Add controls
			LeaMapsLC:MakeTx(tintFrame, "Settings", 16, -72)
			LeaMapsLC:MakeCB(tintFrame, "RevTint", "Tint unexplored areas", 16, -92, false, "If checked, unexplored areas will be tinted.")
			if LeaMapsCB["RevTint"].f:GetStringWidth() > 300 then LeaMapsCB["RevTint"].f:SetWidth(300) end -- (Keep the label clear of the color square)

			-- Tint color (see LeaMapsLC:CreateColorPicker)
			local function ApplyTintColor()
				for pin, state in pairs(revealState) do
					ApplyTint(state)
				end
			end
			LeaMapsLC:MakeTx(tintFrame, "Color", 16, -132)
			local tintPicker = LeaMapsLC:CreateColorPicker(tintFrame, 16, -152, {
				{key = "RevTint", label = "Tint color", def = {0.6, 0.6, 1, 1}},
			}, ApplyTintColor, -92)

			-- Function to set tint color (the color can only be changed while Tint unexplored areas is checked)
			local function SetTintCol()
				ApplyTintColor()
				tintPicker:SetEnabled(LeaMapsLC["RevTint"] == "On")
			end

			-- Set tint properties when the option is changed and when the option is set up
			LeaMapsCB["RevTint"]:HookScript("OnClick", SetTintCol)
			SetTintCol()

			-- Back to Main Menu button click
			tintFrame.b:HookScript("OnClick", function()
				tintFrame:Hide()
				LeaMapsLC["PageF"]:Show()
			end)

			-- Reset button click
			tintFrame.r:HookScript("OnClick", function()
				LeaMapsLC["RevTint"] = "On"
				tintPicker:Reset() -- (this sets the tint on the overlays)
				tintPicker:SetEnabled(true) -- (Tint unexplored areas is checked)
				tintFrame:Hide(); tintFrame:Show()
			end)

			-- Show tint configuration panel when configuration button is clicked
			LeaMapsCB["RevTintBtn"]:HookScript("OnClick", function()
				if IsShiftKeyDown() and IsControlKeyDown() then
					-- Preset profile
					LeaMapsLC["RevTint"] = "On"
					tintPicker:Reset() -- (this sets the tint on the overlays)
					tintPicker:SetEnabled(true) -- (Tint unexplored areas is checked)
					if tintFrame:IsShown() then tintFrame:Hide(); tintFrame:Show(); end
				else
					tintFrame:Show()
					LeaMapsLC["PageF"]:Hide()
				end
			end)

			-- Function to show or hide the overlays now on maps that are showing (RefreshOverlays hides them while the
			-- option is off)
			SetRevealState = function()
				for pin in pairs(hookedPins) do
					local map = pin:GetMap()
					if map and map:IsShown() then RefreshOverlays(pin) else ReleaseOverlays(pin) end
				end
			end

		end

		-- Set up the option at login if it's on and when the option is clicked
		local function UpdateRevealMap()
			if LeaMapsLC["RevealMap"] == "On" and not SetRevealState and InCombatLockdown() then LeaMapsLC:AfterCombat(UpdateRevealMap) return end -- (set up after combat)
			if LeaMapsLC["RevealMap"] == "On" and not SetRevealState then
				SetupRevealMap() -- (this draws the overlays on maps that are showing)
			elseif SetRevealState then
				SetRevealState()
			end
		end
		if LeaMapsLC["RevealMap"] == "On" then UpdateRevealMap() end
		LeaMapsCB["RevealMap"]:HookScript("OnClick", UpdateRevealMap)

		----------------------------------------------------------------------
		-- Show discovery button
		----------------------------------------------------------------------

		-- The option doesn't need a reload. Nothing below is set up unless the option is on, either at login or when it's
		-- turned on (SetupDiscovery only runs once). Turning it off hides the discovery button and the discovery areas, and
		-- stops the exploration event. While the option is off, the hooks do nothing.
		-- Keep it this way when changing this code: if the option is unchecked at login, nothing in this section may run
		-- at login (no frames, textures, fonts, hooks, events or timers), apart from the checkbox click hook at the end.
		-- Anything new goes in SetupDiscovery, not at the top level of this section (apart from the map button functions
		-- shared with the Gemfall map button below, which are only function definitions).
		-- (in a do block, and SetupDiscovery is its own function, so their locals don't count towards this function's limit of 200)
		do

		-- Map buttons (the discovery button and the Gemfall map button share these, they're only functions: nothing is made until
		-- a button is set up)

		-- Function to check for secret values (frame sizes, scales and positions can be secret in combat)
		local function IsSecret(a, b, c)
			if not issecretvalue then return false end
			return issecretvalue(a) or issecretvalue(b) or issecretvalue(c)
		end

		-- Private tooltip for the map buttons so we never write to the shared GameTooltip (made the first time a button needs
		-- it, the discovery button and the Gemfall map button share it)
		local mapTip, mapStyleTip
		local function GetMapTip()
			if mapTip then return mapTip, mapStyleTip end
			local tip = CreateFrame("GameTooltip", "LeaMapsDiscoveryTooltip", UIParent, "GameTooltipTemplate")
			tip:SetFrameStrata("TOOLTIP")

			-- With the simple map frame the tooltip is colored like the zone menus (the map theme's list background and
			-- border, with a border 1 screen pixel wide), otherwise it's a normal tooltip
			local tipBg = tip:CreateTexture(nil, "BACKGROUND", nil, -8)
			tipBg:SetTexture("Interface\\Buttons\\WHITE8X8")
			tipBg:SetAllPoints()
			tipBg:Hide()
			local tipLines = {}
			for i = 1, 4 do
				tipLines[i] = tip:CreateTexture(nil, "BACKGROUND", nil, -7)
				tipLines[i]:SetTexture("Interface\\Buttons\\WHITE8X8")
				tipLines[i]:Hide()
			end
			local function StyleTip()
				local c = mapTheme.popup and mapTheme.popup.colors
				local themed = c and LeaMapsLC["SimpleMapFrame"] == "On"
				if tip.NineSlice then tip.NineSlice:SetShown(not themed) end
				tipBg:SetShown(themed and true or false)
				for i = 1, 4 do tipLines[i]:SetShown(themed and true or false) end
				if not themed then return end
				tipBg:SetVertexColor(c[1], c[2], c[3], c[7])
				local scale = tip:GetEffectiveScale()
				local px = 1
				if not IsSecret(scale) and scale and PixelUtil and PixelUtil.GetNearestPixelSize then px = PixelUtil.GetNearestPixelSize(1, scale, 1) end
				local top, bottom, left, right = tipLines[1], tipLines[2], tipLines[3], tipLines[4]
				top:ClearAllPoints(); top:SetPoint("TOPLEFT"); top:SetPoint("TOPRIGHT"); top:SetHeight(px)
				bottom:ClearAllPoints(); bottom:SetPoint("BOTTOMLEFT"); bottom:SetPoint("BOTTOMRIGHT"); bottom:SetHeight(px)
				left:ClearAllPoints(); left:SetPoint("TOPLEFT"); left:SetPoint("BOTTOMLEFT"); left:SetWidth(px)
				right:ClearAllPoints(); right:SetPoint("TOPRIGHT"); right:SetPoint("BOTTOMRIGHT"); right:SetWidth(px)
				for i = 1, 4 do tipLines[i]:SetVertexColor(c[4], c[5], c[6], 1) end
			end
			mapTip, mapStyleTip = tip, StyleTip
			return tip, StyleTip
		end

		-- Function to make a map button round like a minimap button (the parts are sized to the button whenever its size
		-- changes, in the same proportions as a 31 pixel minimap button).  btn.on is a gold glow shown while it's switched on.
		local function StyleRoundButton(btn, icon)
			btn.bg = btn:CreateTexture(nil, "BACKGROUND")
			btn.bg:SetTexture("Interface\\Minimap\\UI-Minimap-Background")
			btn.icon = btn:CreateTexture(nil, "ARTWORK")
			btn.icon:SetTexture(icon)
			btn.icon:SetTexCoord(0.05, 0.95, 0.05, 0.95)
			if btn.icon.SetMask then btn.icon:SetMask("Interface\\CharacterFrame\\TempPortraitAlphaMask") end
			btn.border = btn:CreateTexture(nil, "OVERLAY")
			btn.border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
			btn.on = btn:CreateTexture(nil, "OVERLAY", nil, 1)
			btn.on:SetAllPoints()
			btn.on:SetTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
			btn.on:SetBlendMode("ADD")
			btn.on:SetVertexColor(1, 0.82, 0)
			btn.on:Hide()
			btn:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight", "ADD")
			if btn.SetMotionScriptsWhileDisabled then btn:SetMotionScriptsWhileDisabled(true) end -- Tooltip still shows when locked out
			local function Layout(self, w)
				if IsSecret(w) or not w or w <= 0 then return end
				if self.inTitle then
					-- Title bar look: a simple white symbol, like the maximise and close buttons
					if self.glyph then self.glyph:SetSize(w * 0.8, w * 0.8) end
					return
				end
				local k = w / 31
				self.border:ClearAllPoints(); self.border:SetPoint("TOPLEFT", 0, 0); self.border:SetSize(53 * k, 53 * k)
				self.bg:ClearAllPoints(); self.bg:SetPoint("TOPLEFT", 7 * k, -5 * k); self.bg:SetSize(20 * k, 20 * k)
				self.icon:ClearAllPoints(); self.icon:SetPoint("TOPLEFT", 7 * k, -6 * k); self.icon:SetSize(17 * k, 17 * k)
			end
			btn:SetScript("OnSizeChanged", Layout)
			Layout(btn, 32)
		end

		-- Function to switch a map button between the round minimap look and the title bar look (a simple symbol like the
		-- maximise and close buttons next to it, from Leatrix_Maps.blp: mountains for the discovery button, a game
		-- controller for the Gemfall map button).  With the simple map frame the symbol is colored by the map theme the same
		-- way as the maximise and close buttons (the theme's icon color, and the theme's hover box with a white symbol under
		-- the pointer), and while the button is switched on it keeps the hover box.  With Blizzard's map frame the symbol is
		-- light grey, white under the pointer and gold while switched on.
		local glyphFile = "Interface\\AddOns\\Leatrix_Maps\\Leatrix_Maps"
		local function ApplyTitleLook(btn)
			if btn.inTitle then
				btn.on:SetAlpha(0)
				local on = btn.on:IsShown() and btn.available
				local hover = btn:IsMouseOver() and btn.available
				local entry = btn.themeEntry
				if entry and not mapTheme.blizzard then -- (the Blizzard theme has no flat buttons, so the plain look is used)
					entry.box:SetShown(on or hover)
					if on or hover then btn.glyph:SetVertexColor(1, 1, 1) else btn.glyph:SetVertexColor(unpack(entry.color)) end
				elseif on then
					btn.glyph:SetVertexColor(1, 0.82, 0)
				elseif hover then
					btn.glyph:SetVertexColor(1, 1, 1)
				else
					btn.glyph:SetVertexColor(0.8, 0.8, 0.8)
				end
				if entry and mapTheme.blizzard then entry.box:Hide() end
			else
				btn.on:SetAlpha(1)
				if btn.themeEntry then btn.themeEntry.box:Hide() end
			end
		end
		local function SetTitleLook(btn, inTitle)
			inTitle = inTitle and true or nil
			if btn.glyphCoords and not btn.glyph then
				btn.glyph = btn:CreateTexture(nil, "ARTWORK")
				btn.glyph:SetTexture(glyphFile)
				btn.glyph:SetTexCoord(unpack(btn.glyphCoords))
				btn.glyph:SetPoint("CENTER")
				btn:HookScript("OnEnter", ApplyTitleLook)
				btn:HookScript("OnLeave", ApplyTitleLook)
				-- With the simple map frame, join the map theme's title bar buttons (it colors the symbol and hover box)
				if ApplyMapTheme and mapTheme.buttons then
					local box = btn:CreateTexture(nil, "BACKGROUND")
					box:SetAllPoints()
					box:SetTexture("Interface\\Buttons\\WHITE8X8")
					box:Hide()
					-- The theme colors its buttons' icons and shows or hides them (and the game's button art, art) for the
					-- Blizzard theme, so it's given a stand-in icon of our own (never seen): its color is copied to the
					-- symbol, and when it's shown or hidden the button's look is worked out again
					local standIn = btn:CreateTexture(nil, "BACKGROUND")
					standIn:SetAlpha(0)
					hooksecurefunc(standIn, "SetVertexColor", function(self, r, g, b)
						if btn.inTitle and not mapTheme.blizzard and not box:IsShown() then btn.glyph:SetVertexColor(r, g, b) end
					end)
					hooksecurefunc(standIn, "SetShown", function() ApplyTitleLook(btn) end)
					btn.themeEntry = {box = box, icon = standIn, color = {0.8, 0.8, 0.8}, art = {}}
					-- Start with the same colors as the close button (the theme isn't applied again here, as that lays out
					-- the whole frame again; later theme changes color these buttons with the others)
					local first = mapTheme.buttons[1]
					if first then
						if first.color then btn.themeEntry.color = {first.color[1], first.color[2], first.color[3]} end
						if first.box then box:SetVertexColor(first.box:GetVertexColor()) end
					end
					mapTheme.buttons[#mapTheme.buttons + 1] = btn.themeEntry
				end
			end
			if not btn.glyph then inTitle = nil end
			btn.inTitle = inTitle
			btn.border:SetShown(not inTitle)
			btn.bg:SetShown(not inTitle)
			btn.icon:SetShown(not inTitle)
			if btn.glyph then btn.glyph:SetShown(inTitle and true or false) end
			local highlight = btn:GetHighlightTexture()
			if highlight then highlight:SetAlpha(inTitle and 0 or 1) end
			local layout = btn:GetScript("OnSizeChanged")
			if layout then layout(btn, btn:GetWidth()) end
		end

		-- Function to place a map button in the title bar, to the left of the maximise button with a gap (in retail the
		-- top right corner of the map has Blizzard's filter and map pin buttons).  It's drawn just above the maximise
		-- button (same strata, one level up).  If the maximise button isn't showing, it goes in the bottom left corner of
		-- the map, above the coordinates footer when that's inside the map there.  Blizzard's buttons and the footer are
		-- only looked at, never changed.
		local function PlaceMapButton(btn)
			local container = WorldMapFrame.ScrollContainer
			btn:ClearAllPoints()
			btn.titleLevel = nil
			local maxButton = WorldMapFrame.BorderFrame and WorldMapFrame.BorderFrame.MaximizeMinimizeFrame
			if maxButton and maxButton:IsVisible() then
				local size = maxButton:GetHeight()
				if IsSecret(size) or not size or size < 12 or size > 32 then size = 22 end
				btn:SetSize(size, size) -- (the same size as the maximise button)
				SetTitleLook(btn, true)
				-- With the simple map frame and the quest log open, the quest log's search box and settings button are in
				-- the title bar next to the maximise button, so the button goes at the right end of the map's part of the
				-- title bar instead (worked out from their positions, still lined up with the maximise button)
				local dx = -14
				if LeaMapsLC["SimpleMapFrame"] == "On" and QuestMapFrame and QuestMapFrame:IsShown() then
					local right, mLeft = container:GetRight(), maxButton:GetLeft()
					local cScale, mScale, bScale = container:GetEffectiveScale(), maxButton:GetEffectiveScale(), btn:GetEffectiveScale()
					if not IsSecret(right, mLeft, cScale) and not IsSecret(mScale, bScale) and right and mLeft and cScale and mScale and bScale and bScale > 0 then
						local d = (right * cScale - mLeft * mScale) / bScale - 4
						if d < -14 then dx = d end
					end
				end
				btn:SetPoint("RIGHT", maxButton, "LEFT", dx, 0)
				-- New patch: Blizzard's frame strata can be secret, so it's only copied when it can be read (otherwise the current strata is kept)
				local strata = maxButton:GetFrameStrata()
				if not (issecretvalue and issecretvalue(strata)) then btn:SetFrameStrata(strata) end
				local level = maxButton:GetFrameLevel()
				btn.titleLevel = (not IsSecret(level) and level or 10) + 1
				return
			end
			-- New patch: Blizzard's frame strata can be secret, so it's only copied when it can be read (otherwise the current strata is kept)
			local strata = container:GetFrameStrata()
			if not (issecretvalue and issecretvalue(strata)) then btn:SetFrameStrata(strata) end
			-- Round like a minimap button and the same size (like the map buttons other addons add)
			SetTitleLook(btn, false)
			btn:SetSize(31, 31)
			local off = 4
			local footer = mapTheme.footerFrame
			local bottom, left, scale = container:GetBottom(), container:GetLeft(), container:GetEffectiveScale()
			if footer and footer:IsShown() and not IsSecret(bottom, left, scale) and bottom and left and scale and scale > 0 then
				local top, fLeft, fScale = footer:GetTop(), footer:GetLeft(), footer:GetEffectiveScale()
				if not IsSecret(top, fLeft, fScale) and top and fLeft and fScale and fLeft * fScale / scale < left + 40 then
					local height = top * fScale / scale - bottom
					if height > 0 and height < 80 then off = height + 3 end
				end
			end
			btn:SetPoint("BOTTOMLEFT", container, "BOTTOMLEFT", 4, off)
		end

		-- Function to set a map button's frame level (just above the maximise button in the title bar, otherwise above the
		-- map's pins)
		local function SetMapButtonLevel(btn)
			local level = btn.titleLevel
			if not level then
				local top = 2000
				local manager = WorldMapFrame.GetPinFrameLevelsManager and WorldMapFrame:GetPinFrameLevelsManager()
				if manager and manager.GetValidFrameLevel then top = manager:GetValidFrameLevel("PIN_FRAME_LEVEL_TOPMOST", 1000) or top end
				level = math.min(top + 150, 9500)
			end
			btn:SetFrameLevel(level)
		end

		local SetDiscoveryState -- Function to apply the option state (set when the option is first set up)

		local function SetupDiscovery()

			-- A button on the world map shows or hides the discovery areas: every area of the zone shown that uncovers part of
			-- the map when it's discovered and that you haven't explored yet, outlined on its real ground (from the terrain
			-- files, in Leatrix_Maps_Discovery.lua) and numbered.  Explored areas are shown too if Show explored areas is
			-- checked in the configuration panel.
			-- Blizzard's frames, pins and tables are only read, never changed.

			local tileSize = 1600 / 3 -- Yards per minimap tile (533.33)
			local vec = CreateVector2D(0, 0) -- Reused for position lookups
			local container = WorldMapFrame.ScrollContainer
			local floor, abs, min, max = math.floor, math.abs, math.min, math.max

			local tip, StyleTip = GetMapTip() -- Private tooltip (shared with the Gemfall map button)

			local discEvents, UpdateExplored, CountUnexplored, GetAreaNumbers, RefreshNormalDiscovery, UpdateNormalThickness
			local UpdateDiscBtn -- Function to update the discovery button (defined below)
			local discColors, RecolorDiscovery -- Area colors and the function to apply them to what's drawn (defined below)

			-- Function to tell if explored areas are hidden (unless Show explored areas is checked in the configuration panel)
			local function HideExplored()
				return LeaMapsLC["DiscoveryShowExplored"] ~= "On"
			end

			----------------------------------------------------------------------
			-- Discovery areas
			----------------------------------------------------------------------

			do

			-- Show discovery areas: every area that uncovers part of the map when it's discovered is outlined on its real ground
			-- (the 33 yard squares from the terrain files).  Areas still to discover are tinted gold, and explored areas are
			-- left out.  Only the areas of the zone being looked at are shown, as other zones' areas can't be explored there.
			-- An area counts as explored when one of the map's overlays that it uncovers has been uncovered
			-- (C_MapExplorationInfo).  They're drawn on zone and city maps, on a frame of our own on the map canvas (above the
			-- zone art, below the map icons), and only redrawn when the map or your exploration changes (the map's own zoom
			-- scales it).

			local GridData, ExploreData = Leatrix_Maps["MinimapAreaGrid"], Leatrix_Maps["MinimapExplore"]
			local canvas = WorldMapFrame:GetCanvas()
			local exploreState = {}	-- By instance: {byMap = {}, explored = {}, version = n, dirty = true or false, ...}
			local tileCache = {}	-- By instance and tile: {palette, squares} and the tile's layout
			local zoneInst = {}		-- Instance of each zone map
			discColors = {
				unexplored = {1, 1, 1, 0.55},		-- Outline of an area still to discover
				explored = {1, 1, 1, 0.3},			-- Outline between explored areas
				-- Tints over explored areas and areas still to discover (set in the configuration panel)
				exploredFill = {LeaMapsLC["DiscExpR"], LeaMapsLC["DiscExpG"], LeaMapsLC["DiscExpB"], LeaMapsLC["DiscExpA"]},
				unexploredFill = {LeaMapsLC["DiscUnexR"], LeaMapsLC["DiscUnexG"], LeaMapsLC["DiscUnexB"], LeaMapsLC["DiscUnexA"]},
			}
			local drawInfo = {}					-- By frame: what was last drawn on it (for the hover highlight)
			local hoverZone, DrawHoverHighlight	-- Zone under the pointer and the function to light it up (see below)

			-- Function to check if the discovery areas are shown (the option adds the button, the button shows them)
			local function DiscActive()
				return LeaMapsLC["DiscoveryAreasOn"] == "On" and GridData and ExploreData
			end

			-- Function to work out which areas on a continent uncover part of the normal map (worked out once, as it never
			-- changes) and which have been explored (worked out again only after your exploration may have changed, and only for
			-- the map being looked at, so opening the map does no work when nothing has changed).  exploreGen goes up when the
			-- exploration may have changed, and each map remembers the exploreGen it was last checked at.
			local exploreGen = 1
			local function UpdateExploredFor(inst, mapID)
				local st = exploreState[inst]
				-- (byMap: each map's areas and their zones; the same area can uncover overlays on more than one map, such as
				-- retail's copies of a zone for other phases, so it's kept for each map)
				if not st then
					st = {byMap = {}, explored = {}, primary = {}, zoneMap = {}, mapGen = {}, version = 0}
					exploreState[inst] = st
					for mapID, overlays in pairs(ExploreData or {}) do
						if zoneInst[mapID] == nil then
							vec:SetXY(0.5, 0.5)
							local mapInst = C_Map.GetWorldPosFromMapPos(mapID, vec)
							zoneInst[mapID] = mapInst or false
						end
						if zoneInst[mapID] == inst then
							-- Areas that uncover the same overlay are one discovery zone (exploring any of them uncovers it), so each
							-- area is given the zone of its overlay and outlines are drawn around zones rather than single areas
							local mapZones = {}
							st.byMap[mapID] = mapZones
							for key, areaList in pairs(overlays) do
								local zoneKey = mapID .. ":" .. key
								st.zoneMap[zoneKey] = mapID
								for area in string.gmatch(areaList, "%d+") do
									area = tonumber(area)
									if not mapZones[area] then mapZones[area] = zoneKey end
									if not st.primary[zoneKey] then st.primary[zoneKey] = area end -- The overlay's own area (for its name)
								end
							end
						end
					end
				end
				if not mapID or not st.byMap[mapID] or st.mapGen[mapID] == exploreGen then return st end
				st.mapGen[mapID] = exploreGen
				if not ExploreData or not C_MapExplorationInfo then return st end
				-- Explored zones are only ever added, as exploring can't be undone (so a map the game gives no explored overlays
				-- for at an odd moment keeps the zones already found).  The drawn areas are only worked out again if one was added.
				local explored, changed = st.explored, false
				do
					local overlays = ExploreData[mapID]
					local textures = C_MapExplorationInfo.GetExploredMapTextures(mapID)
					if textures then
						for j = 1, #textures do
							local t = textures[j]
							local key = t.textureWidth .. ":" .. t.textureHeight .. ":" .. t.offsetX .. ":" .. t.offsetY
							if overlays[key] then
								local zoneKey = mapID .. ":" .. key
								if not explored[zoneKey] then explored[zoneKey] = true; changed = true end
							end
						end
					end
				end
				if changed then st.version = st.version + 1 end
				return st
			end
			-- (mapID is the map being looked at, which is checked again if your exploration may have changed; without it, the
			-- explored areas are given as they were last worked out)
			local function GetExploreState(inst, mapID)
				local st = exploreState[inst]
				if st and (not mapID or st.mapGen[mapID] == exploreGen) then return st end
				return UpdateExploredFor(inst, mapID)
			end

			-- Function to mark the explored areas to be worked out again (each map is only checked when it's next looked at)
			function UpdateExplored()
				exploreGen = exploreGen + 1
			end

			-- Drawing is done in steps of a few milliseconds a frame (see RefreshNormalDiscovery), so a zone with many areas
			-- doesn't stall the game.  Budget() is called between pieces of work: inside the drawing job, it pauses the job until
			-- the next frame once the step's time is used up (anywhere else it does nothing).
			local jobCo, jobStart -- The drawing job and when its current step started
			local jobBudget = 4 -- Milliseconds of work per frame
			local function Budget()
				if jobCo and coroutine.running() == jobCo and debugprofilestop() - jobStart > jobBudget then
					coroutine.yield()
				end
			end

			-- Function to get a tile's squares: a palette of area IDs and a 256 character string of palette numbers (compact)
			local function GetTile(inst, key)
				local byInst = tileCache[inst]
				if not byInst then byInst = {}; tileCache[inst] = byInst end
				local tile = byInst[key]
				if tile ~= nil then return tile or nil end
				local grid = GridData and GridData[inst] and GridData[inst][key]
				if not grid then byInst[key] = false; return end
				local palette, index, chars = {}, {}, {}
				for area, count in string.gmatch(grid, "(%d+)%*(%d+)") do
					area = tonumber(area)
					if not index[area] then palette[#palette + 1] = area; index[area] = #palette end
					chars[#chars + 1] = string.rep(string.char(index[area]), tonumber(count))
				end
				tile = {palette = palette, squares = table.concat(chars)}
				byInst[key] = tile
				return tile
			end

			-- Function to get the area of a square (row and column can step into the next tile), nil if there's no data
			local function AreaAt(inst, tileX, tileY, row, col)
				if col > 15 then tileX, col = tileX + 1, col - 16 elseif col < 0 then tileX, col = tileX - 1, col + 16 end
				if row > 15 then tileY, row = tileY + 1, row - 16 elseif row < 0 then tileY, row = tileY - 1, row + 16 end
				local tile = GetTile(inst, tileY * 64 + tileX)
				if not tile then return end
				local b = string.byte(tile.squares, row * 16 + col + 1)
				return b and tile.palette[b] or nil
			end

			-- Function to number every discovery area of a zone or city map, explored or not, so each area always keeps its
			-- number: from the top left, reading along each row and down like a book (by the middle of each area: the square
			-- deepest inside it, the furthest from its edges, so it's in the widest part of odd shapes such as an area that
			-- wraps around another, with ties going to the square nearest the middle of its squares).  Worked out once per map.
			-- Returns zone key -> number and zone key -> {north, west} world position of its middle.
			local areaNumbers = {}
			function GetAreaNumbers(inst, mapID)
				local cached = areaNumbers[mapID]
				if cached then return cached[1], cached[2] end
				if not GridData or not GridData[inst] then return end
				vec:SetXY(0, 0)
				local i1, p1 = C_Map.GetWorldPosFromMapPos(mapID, vec)
				local north, west = p1 and p1.x, p1 and p1.y
				vec:SetXY(1, 1)
				local i2, p2 = C_Map.GetWorldPosFromMapPos(mapID, vec)
				if not north or not p2 or i1 ~= inst or i2 ~= inst then return end
				local south, east = p2.x, p2.y
				if north <= south or west <= east then return end
				local c1, c2 = max(0, floor(32 - west / tileSize)), min(63, floor(32 - east / tileSize))
				local r1, r2 = max(0, floor(32 - north / tileSize)), min(63, floor(32 - south / tileSize))
				local st = GetExploreState(inst, mapID)
				local zones = st.byMap[mapID] or {}
				local sq = tileSize / 16
				local sums = {}
				local cols = (c2 - c1 + 1) * 16 -- Squares across and down the tiles the map covers
				local rows = (r2 - r1 + 1) * 16
				local function Each(fn)
					for r = r1, r2 do
						for c = c1, c2 do
							Budget()
							if GetTile(inst, r * 64 + c) then
								for row = 0, 15 do
									for col = 0, 15 do
										local area = AreaAt(inst, c, r, row, col)
										local z = area and zones[area]
										if z then
											-- (square index in the grid: across, then down)
											local gi = ((r - r1) * 16 + row) * cols + (c - c1) * 16 + col + 1
											fn(z, (32 - r) * tileSize - (row + 0.5) * sq, (32 - c) * tileSize - (col + 0.5) * sq, gi)
										end
									end
								end
							end
						end
					end
				end
				local grid = {} -- Zone of each square (by square index)
				Each(function(z, wx, wy, gi)
					grid[gi] = z
					local t = sums[z]
					if not t then t = {0, 0, 0}; sums[z] = t end
					t[1], t[2], t[3] = t[1] + wx, t[2] + wy, t[3] + 1
				end)
				-- How deep inside its area each square is: the distance to the nearest square of another area (or none, or
				-- the edge of the grid), in two passes over the grid (2 for a step across or down, 3 for a diagonal step)
				local dist = {}
				local function Step(gi, x, y, dx, dy, w, z, d)
					local nx, ny = x + dx, y + dy
					if nx < 0 or nx >= cols or ny < 0 or ny >= rows then return min(d, w) end
					local n = gi + dy * cols + dx
					if grid[n] ~= z then return min(d, w) end
					return min(d, dist[n] + w)
				end
				for y = 0, rows - 1 do
					Budget()
					for x = 0, cols - 1 do
						local gi = y * cols + x + 1
						local z = grid[gi]
						if z then
							local d = math.huge
							d = Step(gi, x, y, -1, 0, 2, z, d)
							d = Step(gi, x, y, -1, -1, 3, z, d)
							d = Step(gi, x, y, 0, -1, 2, z, d)
							d = Step(gi, x, y, 1, -1, 3, z, d)
							dist[gi] = d
						end
					end
				end
				for y = rows - 1, 0, -1 do
					Budget()
					for x = cols - 1, 0, -1 do
						local gi = y * cols + x + 1
						local z = grid[gi]
						if z then
							local d = dist[gi]
							d = Step(gi, x, y, 1, 0, 2, z, d)
							d = Step(gi, x, y, 1, 1, 3, z, d)
							d = Step(gi, x, y, 0, 1, 2, z, d)
							d = Step(gi, x, y, -1, 1, 3, z, d)
							dist[gi] = d
						end
					end
				end
				-- The deepest square of each area (ties go to the square nearest the middle of its squares)
				for z, t in pairs(sums) do t[4], t[5], t[6], t[9] = t[1] / t[3], t[2] / t[3], math.huge, -1 end
				Each(function(z, wx, wy, gi)
					local t = sums[z]
					local depth = dist[gi] or 0
					local d = (wx - t[4]) ^ 2 + (wy - t[5]) ^ 2
					if depth > t[9] or (depth == t[9] and d < t[6]) then t[9], t[6], t[7], t[8] = depth, d, wx, wy end
				end)
				-- Reading order: rows a sixth of the map tall, top to bottom, then left to right along each row
				local band = (north - south) / 6
				local list = {}
				for z, t in pairs(sums) do
					list[#list + 1] = {z, floor((north - t[7]) / band), west - t[8]}
				end
				table.sort(list, function(a, b)
					if a[2] ~= b[2] then return a[2] < b[2] end
					if a[3] ~= b[3] then return a[3] < b[3] end
					return a[1] < b[1]
				end)
				local numbers, centres = {}, {}
				for i = 1, #list do
					local z = list[i][1]
					numbers[z] = i
					centres[z] = {sums[z][7], sums[z][8]}
				end
				areaNumbers[mapID] = {numbers, centres}
				return numbers, centres
			end

			-- Function to count the discovery areas of a zone or city map still to discover (nil if it has none), and with
			-- wantNames, also give every area as {number, name, explored} in number order
			function CountUnexplored(mapID, wantNames)
				if not mapID or not ExploreData or not GridData then return end
				vec:SetXY(0.5, 0.5)
				local inst = C_Map.GetWorldPosFromMapPos(mapID, vec)
				if IsSecret(inst) or not inst or not GridData[inst] then return end
				local st = GetExploreState(inst, mapID)
				local total, left, seen = 0, 0, {}
				local names = wantNames and {}
				for area, zone in pairs(st.byMap[mapID] or {}) do
					if not seen[zone] then
						seen[zone] = true
						total = total + 1
						if not st.explored[zone] then left = left + 1 end
						if names then
							local name = C_Map.GetAreaInfo(st.primary[zone] or area)
							if name and name ~= "" then names[#names + 1] = {zone, name, st.explored[zone] and true or false} end
						end
					end
				end
				if names then
					local numbers = GetAreaNumbers(inst, mapID)
					for i = 1, #names do names[i][1] = numbers and numbers[names[i][1]] or 0 end
					table.sort(names, function(a, b) return a[1] < b[1] end)
				end
				if total > 0 then return left, total, names end
			end

			-- Function to work out a tile's tints and outlines for the areas of one map (in squares from the tile's north west
			-- corner, kept until the explored areas or the map change)
			local function GetTileLayout(inst, tileX, tileY, showMap)
				local tile = GetTile(inst, tileY * 64 + tileX)
				if not tile then return end
				local st = GetExploreState(inst, showMap)
				local hide = HideExplored()
				if tile.version == st.version and tile.forMap == showMap and tile.hideExplored == hide then return tile end
				local zones, explored = st.byMap[showMap] or {}, st.explored
				-- Discovery zone of an area (nil if the area doesn't uncover anything on the map) and its state: 0 none, 1 still
				-- to discover, 2 explored
				local function ZoneOf(area)
					local z = area and zones[area]
					if z then return z end
				end
				local function StateOf(area)
					local z = ZoneOf(area)
					if not z then return 0 end
					return explored[z] and 2 or 1
				end
				local fills, hLines, vLines = {}, {}, {}
				-- Tints: runs of squares still to discover (or explored) along each row, joined with the same runs on the rows
				-- below
				local open, openInfo = {}, {}
				for row = 0, 16 do
					local runs, runInfo = {}, {}
					if row < 16 then
						local col = 0
						while col < 16 do
							local area = AreaAt(inst, tileX, tileY, row, col)
							local state = StateOf(area)
							if state == 1 or (state == 2 and not hide) then -- (explored areas only when they aren't hidden)
								local zone, start = state == 1 and "u" or "", col
								col = col + 1
								while col < 16 and StateOf(AreaAt(inst, tileX, tileY, row, col)) == state do col = col + 1 end
								local run = (start * 16 + (col - 1)) * 2 + (state == 1 and 1 or 0) -- (a number, so no strings are made)
								runs[#runs + 1] = run
								runInfo[run] = {start, col - 1, zone}
							else
								col = col + 1
							end
						end
					end
					local still = {}
					for i = 1, #runs do still[runs[i]] = true end
					for run, startRow in pairs(open) do
						if not still[run] then
							local info = openInfo[run]
							fills[#fills + 1] = {info[1], startRow, info[2], row - 1, info[3]}
							open[run], openInfo[run] = nil, nil
						end
					end
					for i = 1, #runs do
						local run = runs[i]
						if not open[run] then open[run] = row; openInfo[run] = runInfo[run] end
					end
				end
				-- Outlines: between squares of different areas where at least one side uncovers part of the map (each tile
				-- draws the lines along its own squares' east and south sides, and along its west and north edges when there's
				-- no tile there)
				local function AddLine(list, fixed, from, to, kind)
					local last = list[#list]
					if last and last[1] == fixed and last[3] == from and last[4] == kind then
						last[3] = to
					else
						list[#list + 1] = {fixed, from, to, kind}
					end
				end
				local function EdgeKind(a, b)
					if a == b or ZoneOf(a) == ZoneOf(b) then return end
					local sa, sb = StateOf(a), StateOf(b)
					if sa == 1 or sb == 1 then return 1 end -- Round areas still to discover
					if not hide and (sa == 2 or sb == 2) then return 1 end -- And explored ones when they aren't hidden
				end
				local hasWest, hasNorth = GetTile(inst, tileY * 64 + tileX - 1), GetTile(inst, (tileY - 1) * 64 + tileX)
				-- Vertical lines are worked out down each column and horizontal lines along each row, so neighbouring pieces join
				for col = 0, 15 do
					for row = 0, 15 do
						local kind = EdgeKind(AreaAt(inst, tileX, tileY, row, col), AreaAt(inst, tileX, tileY, row, col + 1))
						if kind then AddLine(vLines, col + 1, row, row + 1, kind) end
					end
				end
				if not hasWest then
					for row = 0, 15 do
						local kind = EdgeKind(AreaAt(inst, tileX, tileY, row, 0), nil)
						if kind then AddLine(vLines, 0, row, row + 1, kind) end
					end
				end
				for row = 0, 15 do
					for col = 0, 15 do
						local kind = EdgeKind(AreaAt(inst, tileX, tileY, row, col), AreaAt(inst, tileX, tileY, row + 1, col))
						if kind then AddLine(hLines, row + 1, col, col + 1, kind) end
					end
				end
				if not hasNorth then
					for col = 0, 15 do
						local kind = EdgeKind(AreaAt(inst, tileX, tileY, 0, col), nil)
						if kind then AddLine(hLines, 0, col, col + 1, kind) end
					end
				end
				tile.fills, tile.hLines, tile.vLines, tile.version, tile.forMap, tile.hideExplored = fills, hLines, vLines, st.version, showMap, hide
				return tile
			end

			-- Function to draw the tints and outlines of the tiles in a range.  ToPos(worldX, worldY) gives a position on the
			-- frame, unit is one square and thick is the outline thickness (both in the frame's units).  Returns the numbers
			-- of fills and lines used.
			local function DrawTiles(inst, c1, c2, r1, r2, frame, fillPool, linePool, ToPos, unit, thick, lineInfo, showMap, onTile)
				local nf, nl = 0, 0
				local info = drawInfo[frame]
				if not info then info = {}; drawInfo[frame] = info end
				info.inst, info.c1, info.c2, info.r1, info.r2, info.ToPos, info.unit = inst, c1, c2, r1, r2, ToPos, unit
				local function Tex(pool, n, layer)
					local t = pool[n]
					if not t then
						t = frame:CreateTexture(nil, layer)
						t:SetColorTexture(1, 1, 1, 1)
						pool[n] = t
					end
					return t
				end
				for r = r1, r2 do
					for c = c1, c2 do
						local tile = GetTileLayout(inst, c, r, showMap)
						if tile then
							local x0, y0 = ToPos((32 - r) * tileSize, (32 - c) * tileSize)
							for i = 1, #tile.fills do
								local f = tile.fills[i] -- {first column, first row, last column, last row, "" explored or "u" not}
								nf = nf + 1
								local t = Tex(fillPool, nf, "ARTWORK")
								local color = f[5] == "" and discColors.exploredFill or discColors.unexploredFill
								t:SetVertexColor(color[1], color[2], color[3], color[4])
								t.discExplored = f[5] == "" -- (our own texture, used when the colors are changed)
								t:ClearAllPoints()
								t:SetPoint("TOPLEFT", frame, "TOPLEFT", x0 + f[1] * unit, -(y0 + f[2] * unit))
								t:SetSize((f[3] - f[1] + 1) * unit, (f[4] - f[2] + 1) * unit)
								t:Show()
							end
							for pass = 1, 2 do
								local list = pass == 1 and tile.vLines or tile.hLines
								for i = 1, #list do
									local l = list[i] -- Vertical: {column, from row, to row, kind}; horizontal: {row, from column, to column, kind}
									nl = nl + 1
									local t = Tex(linePool, nl, "OVERLAY")
									local color = l[4] == 1 and discColors.unexplored or discColors.explored
									t:SetVertexColor(color[1], color[2], color[3], color[4])
									local x, y, w, h
									if pass == 1 then
										x, y, w, h = x0 + l[1] * unit, y0 + l[2] * unit, 0, (l[3] - l[2]) * unit
									else
										x, y, w, h = x0 + l[2] * unit, y0 + l[1] * unit, (l[3] - l[2]) * unit, 0
									end
									if lineInfo then
										-- Kept so the thickness can be changed when the normal map is zoomed
										local info = lineInfo[nl]
										if not info then info = {}; lineInfo[nl] = info end
										info[1], info[2], info[3], info[4] = x, y, w, h
									end
									t:ClearAllPoints()
									if w == 0 then
										t:SetPoint("TOPLEFT", frame, "TOPLEFT", x - thick / 2, -y)
										t:SetSize(thick, h)
									else
										t:SetPoint("TOPLEFT", frame, "TOPLEFT", x, -(y - thick / 2))
										t:SetSize(w, thick)
									end
									t:Show()
								end
							end
						end
						if onTile then onTile(nf, nl) end
					end
				end
				return nf, nl
			end

			----------------------------------------------------------------------
			-- Discovery areas on the normal map
			----------------------------------------------------------------------

			local normFrame = CreateFrame("Frame", nil, canvas)
			normFrame:SetAllPoints()
			if normFrame.SetClipsChildren then normFrame:SetClipsChildren(true) end
			normFrame:Hide()
			local normFills, normLines, normLineInfo = {}, {}, {}
			local numNormFills, numNormLines = 0, 0

			-- Function to apply the area colors to the tints already drawn (no redraw, used while a color is being changed)
			function RecolorDiscovery()
				for i = 1, numNormFills do
					local tex = normFills[i]
					local color = tex.discExplored and discColors.exploredFill or discColors.unexploredFill
					tex:SetVertexColor(color[1], color[2], color[3], color[4])
				end
			end
			local normThick, normScale = 1.5, 1 -- Outline thickness (canvas units) and the canvas scale it was set for
			local SetNormalLevel, UpdateHoverOption

			-- Numbers: each area shown gets its number in its middle (from GetAreaNumbers, the same as in the discovery button's
			-- list).  They're on a frame of our own on the outline frame, scaled against the map's zoom so they stay the same
			-- size on screen.
			local numFrame = CreateFrame("Frame", nil, normFrame)
			numFrame:SetPoint("TOPLEFT")
			numFrame:SetSize(1, 1)
			local numFont = CreateFont("LeaMapsDiscoveryNumberFont")
			numFont:SetFont((GameFontNormal:GetFont()), 16, "OUTLINE")
			numFont:SetTextColor(1, 0.82, 0)
			local numLabels, numPos, numCount = {}, {}, 0

			local function PlaceNumbers()
				local s = 1 / normScale
				numFrame:SetScale(s)
				for i = 1, numCount do
					local fs, p = numLabels[i], numPos[i]
					fs:ClearAllPoints()
					fs:SetPoint("CENTER", numFrame, "TOPLEFT", p[1] / s, -p[2] / s)
				end
			end

			local function HideNormal()
				for i = 1, numNormFills do normFills[i]:Hide() end
				for i = 1, numNormLines do normLines[i]:Hide() end
				numNormFills, numNormLines = 0, 0
				for i = 1, numCount do numLabels[i]:Hide() end
				numCount = 0
				normFrame:Hide()
			end

			-- Function to show the numbers of a map's areas still to discover (in each area's middle), and of its explored areas
			-- in grey when Show explored areas is checked
			local function NumberAreas(inst, mapID, ToCanvas)
				local numbers, centres = GetAreaNumbers(inst, mapID)
				local st = GetExploreState(inst, mapID)
				local n = 0
				local hide = HideExplored()
				if numbers then
					for z, num in pairs(numbers) do
						local explored = st.explored[z]
						if not explored or not hide then
							n = n + 1
							local fs = numLabels[n]
							if not fs then fs = numFrame:CreateFontString(nil, "OVERLAY"); fs:SetFontObject(numFont); numLabels[n] = fs end
							fs:SetText(num)
							if explored then fs:SetTextColor(0.6, 0.6, 0.6) else fs:SetTextColor(1, 0.82, 0) end -- (explored in grey)
							local x, y = ToCanvas(centres[z][1], centres[z][2])
							numPos[n] = numPos[n] or {}
							numPos[n][1], numPos[n][2] = x, y
							fs:Show()
						end
					end
				end
				for i = n + 1, numCount do numLabels[i]:Hide() end
				numCount = n
				PlaceNumbers()
			end

			-- Function to keep the outlines about 1.5 pixels thick whatever the zoom (runs when the normal map is zoomed)
			function UpdateNormalThickness()
				if numNormLines == 0 then return end
				local scale = container:GetCanvasScale()
				if IsSecret(scale) or not scale or scale <= 0 then return end
				if abs(scale - normScale) / normScale < 0.1 then return end -- Only when it has changed noticeably
				normScale = scale
				normThick = 1.5 / scale
				PlaceNumbers() -- Numbers stay the same size on screen
				for i = 1, numNormLines do
					local info, t = normLineInfo[i], normLines[i]
					t:ClearAllPoints()
					if info[3] == 0 then
						t:SetPoint("TOPLEFT", normFrame, "TOPLEFT", info[1] - normThick / 2, -info[2])
						t:SetWidth(normThick)
					else
						t:SetPoint("TOPLEFT", normFrame, "TOPLEFT", info[1], -(info[2] - normThick / 2))
						t:SetHeight(normThick)
					end
				end
			end

			-- Function to put the outlines above the zone art and the exploration overlays, below the map icons (nothing is
			-- done while they aren't shown, as it also runs whenever the map's exploration overlays are drawn)
			-- (frame levels can be secret, so a level that can't be read is left out, and nothing is done without the canvas's)
			function SetNormalLevel()
				if not normFrame:IsShown() then return end
				local level = canvas:GetFrameLevel()
				if IsSecret(level) then return end
				level = level + 2
				for pin in WorldMapFrame:EnumeratePinsByTemplate("MapExplorationPinTemplate") do
					local pinLevel = pin:GetFrameLevel()
					if not IsSecret(pinLevel) and pinLevel >= level then level = pinLevel + 1 end
				end
				if normFrame:GetFrameLevel() ~= level then normFrame:SetFrameLevel(level) end
			end

			-- The drawing job runs a step each frame while there's work to do (a child of the world map, so it stops if the map
			-- is closed, and the map being shown again draws it again)
			local jobRunner = CreateFrame("Frame", nil, WorldMapFrame)
			jobRunner:Hide()
			local function StopJob()
				jobCo = nil
				jobRunner:Hide()
			end
			local function RunJobStep()
				local co = jobCo
				if not co then jobRunner:Hide(); return end
				jobStart = debugprofilestop()
				local ok, err = coroutine.resume(co)
				if not ok then
					StopJob()
					geterrorhandler()(err)
				elseif coroutine.status(co) == "dead" then
					if jobCo == co then StopJob() end
				elseif jobCo == co then
					jobRunner:Show() -- (more to do next frame)
				end
			end
			jobRunner:SetScript("OnUpdate", RunJobStep)
			-- (the game hides and shows the map's frames again while it's showing the map, so the job is only dropped when the map
			-- has really been closed, otherwise the first drawing of the session, which takes a few frames, would be lost)
			jobRunner:SetScript("OnHide", function() if not WorldMapFrame:IsShown() then jobCo = nil end end)

			-- Function to draw the discovery areas on the normal map (zone and city maps, when the map or exploration changes).
			-- It's done in steps of a few milliseconds a frame: the tiles are drawn as they're worked out (so the areas fill in
			-- over a few frames on a zone with many areas), then the numbers, then the name under the pointer starts.
			function RefreshNormalDiscovery()
				StopJob()
				HideNormal()
				UpdateHoverOption(true) -- (started again when the drawing is done)
				if hoverZone then DrawHoverHighlight(nil) end
				hoverZone = nil -- Name and highlight are shown again (the map or exploration changed)
				if not DiscActive() or not WorldMapFrame:IsShown() then return end
				local mapID = WorldMapFrame:GetMapID()
				local info = mapID and C_Map.GetMapInfo(mapID)
				if not info or (info.mapType ~= Enum.UIMapType.Zone and info.mapType ~= Enum.UIMapType.Micro) then return end
				local layers = C_Map.GetMapArtLayers(mapID)
				local layerInfo = layers and layers[1]
				if not layerInfo or not layerInfo.layerWidth or not layerInfo.layerHeight then return end
				local lw, lh = layerInfo.layerWidth, layerInfo.layerHeight
				vec:SetXY(0, 0)
				local inst, p00 = C_Map.GetWorldPosFromMapPos(mapID, vec)
				vec:SetXY(1, 1)
				local inst11, p11 = C_Map.GetWorldPosFromMapPos(mapID, vec)
				if not inst or inst ~= inst11 or not p00 or not p11 or not GridData[inst] then return end
				local north, west, south, east = p00.x, p00.y, p11.x, p11.y
				if north <= south or west <= east then return end
				-- World position to canvas position (the canvas is the map art layer size)
				local ppx, ppy = lw / (west - east), lh / (north - south)
				local function ToCanvas(wx, wy) return (west - wy) * ppx, (north - wx) * ppy end
				local c1, c2 = floor(32 - west / tileSize), floor(32 - east / tileSize)
				local r1, r2 = floor(32 - north / tileSize), floor(32 - south / tileSize)
				if c1 < 0 then c1 = 0 end; if c2 > 63 then c2 = 63 end
				if r1 < 0 then r1 = 0 end; if r2 > 63 then r2 = 63 end
				if (c2 - c1 + 1) * (r2 - r1 + 1) > 400 then return end
				local scale = container:GetCanvasScale()
				if not IsSecret(scale) and scale and scale > 0 then normScale = scale end
				normThick = 1.5 / normScale
				local unit = tileSize / 16 * ppx -- One square in canvas units (the canvas keeps the map's proportions)
				normFrame:Show()
				SetNormalLevel()
				jobCo = coroutine.create(function()
					GetExploreState(inst, mapID)
					DrawTiles(inst, c1, c2, r1, r2, normFrame, normFills, normLines, ToCanvas, unit, normThick, normLineInfo, mapID, function(nf, nl)
						numNormFills, numNormLines = nf, nl -- (kept up to date, so a stopped job's tiles are hidden)
						Budget()
					end)
					NumberAreas(inst, mapID, ToCanvas)
					UpdateHoverOption()
				end)
				RunJobStep() -- (the first step straight away, so a zone with few areas is drawn at once)
			end

			-- The exploration pin (explored and unexplored overlays) gets its frame level from the map after the outlines
			-- are drawn, so the outlines are put back above it whenever its level is set or its overlays are drawn
			-- (post-hooks only, our own frame is the only thing changed)
			for pin in WorldMapFrame:EnumeratePinsByTemplate("MapExplorationPinTemplate") do
				if pin.ApplyFrameLevel then hooksecurefunc(pin, "ApplyFrameLevel", SetNormalLevel) end
				if pin.RefreshOverlays then hooksecurefunc(pin, "RefreshOverlays", SetNormalLevel) end
			end

			----------------------------------------------------------------------
			-- Discovery area name under the pointer
			----------------------------------------------------------------------

			-- The name of the discovery area under the pointer and whether it's been discovered are shown at the bottom middle
			-- of the map (our own frame, checked 10 times a second while the map is open and the discovery areas are shown)
			local hoverLabel = CreateFrame("Frame", nil, WorldMapFrame.ScrollContainer)
			hoverLabel:SetPoint("BOTTOM", WorldMapFrame.ScrollContainer, "BOTTOM", 0, 8)
			hoverLabel:SetSize(10, 24)
			hoverLabel:EnableMouse(false)
			hoverLabel.bg = hoverLabel:CreateTexture(nil, "BACKGROUND")
			hoverLabel.bg:SetAllPoints()
			hoverLabel.bg:SetColorTexture(0, 0, 0, 0.6)
			hoverLabel.text = hoverLabel:CreateFontString(nil, "ARTWORK", "GameFontNormal")
			hoverLabel.text:SetPoint("CENTER")
			hoverLabel:Hide()
			local hoverState -- State of the shown zone
			local hoverVec = CreateVector2D(0, 0)

			-- Hover highlight: the squares of the zone under the pointer are lit up (worked out per tile once per zone)
			local hlColor = {1, 1, 1, 0.25}
			local hlPools = {} -- By frame: {textures, number used}
			function DrawHoverHighlight(zone, onlyFrame)
				do
					local frame = normFrame
					if not onlyFrame or onlyFrame == frame then
						local pool = hlPools[frame]
						if not pool then pool = {tex = {}, n = 0}; hlPools[frame] = pool end
						local n = 0
						local info = drawInfo[frame]
						if zone and info and frame:IsShown() then
							local inst, unit = info.inst, info.unit
							local st = GetExploreState(inst)
							local zones = st.byMap[st.zoneMap[zone]] or {}
							for r = info.r1, info.r2 do
								for c = info.c1, info.c2 do
									local tile = GetTile(inst, r * 64 + c)
									if tile then
										-- Runs of the zone's squares along each row ({row, first column, last column, ...})
										if tile.hlZone ~= zone then
											local runs = {}
											for row = 0, 15 do
												local col = 0
												while col < 16 do
													if zones[AreaAt(inst, c, r, row, col)] == zone then
														local start = col
														col = col + 1
														while col < 16 and zones[AreaAt(inst, c, r, row, col)] == zone do col = col + 1 end
														runs[#runs + 1] = row; runs[#runs + 1] = start; runs[#runs + 1] = col - 1
													else
														col = col + 1
													end
												end
											end
											tile.hlZone, tile.hlRuns = zone, runs
										end
										local runs = tile.hlRuns
										if #runs > 0 then
											local x0, y0 = info.ToPos((32 - r) * tileSize, (32 - c) * tileSize)
											for j = 1, #runs, 3 do
												n = n + 1
												local t = pool.tex[n]
												if not t then
													t = frame:CreateTexture(nil, "ARTWORK", nil, 1)
													t:SetColorTexture(hlColor[1], hlColor[2], hlColor[3], hlColor[4])
													pool.tex[n] = t
												end
												t:ClearAllPoints()
												t:SetPoint("TOPLEFT", frame, "TOPLEFT", x0 + runs[j + 1] * unit, -(y0 + runs[j] * unit))
												t:SetSize((runs[j + 2] - runs[j + 1] + 1) * unit, unit)
												t:Show()
											end
										end
									end
								end
							end
						end
						for j = n + 1, pool.n do pool.tex[j]:Hide() end
						pool.n = n
					end
				end
			end

			local function HideHover()
				hoverLabel:Hide()
				if hoverZone then DrawHoverHighlight(nil) end
				hoverZone, hoverState = nil, nil
			end

			-- Function to get the instance and world position under the pointer on a zone map, nil if none
			local function GetPointerWorld()
				if not normFrame:IsShown() or not LeaMapsLC:IsPointerOnMap() then return end
				local x, y = container:GetNormalizedCursorPosition()
				if IsSecret(x, y) or not x or not y or x < 0 or x > 1 or y < 0 or y > 1 then return end
				local mapID = WorldMapFrame:GetMapID()
				if not mapID then return end
				hoverVec:SetXY(x, y)
				local inst, pos = C_Map.GetWorldPosFromMapPos(mapID, hoverVec)
				if not inst or not pos or IsSecret(pos.x, pos.y) then return end
				return inst, pos.x, pos.y, mapID
			end

			-- Function to show text in the label (placed just above the coordinates bar when it's inside the map, otherwise at
			-- the bottom of the map, and kept above the map)
			local function ShowHoverText(text)
				hoverLabel.text:SetText(text)
				hoverLabel:SetWidth(hoverLabel.text:GetStringWidth() + 16)
				hoverLabel:ClearAllPoints()
				local bar = LeaMapsLC.coordsBar
				local barBottom, mapBottom = bar and bar:IsShown() and bar:GetBottom(), WorldMapFrame.ScrollContainer:GetBottom()
				if not IsSecret(barBottom, mapBottom) and barBottom and mapBottom and barBottom >= mapBottom - 2 then
					hoverLabel:SetPoint("BOTTOM", bar, "TOP", 0, 4)
				else
					hoverLabel:SetPoint("BOTTOM", WorldMapFrame.ScrollContainer, "BOTTOM", 0, 8)
				end
				local level = WorldMapFrame.ScrollContainer:GetFrameLevel()
				if not IsSecret(level) then hoverLabel:SetFrameLevel(min(level + 30, 9900)) end -- (kept as it is if it can't be read)
				hoverLabel:Show()
			end

			local function UpdateHover()
				if not DiscActive() then HideHover(); return end
				local inst, wx, wy, showMap = GetPointerWorld()
				if not inst or not GridData[inst] then HideHover(); return end
				local fx, fy = 32 - wy / tileSize, 32 - wx / tileSize
				local tx, ty = floor(fx), floor(fy)
				local area = AreaAt(inst, tx, ty, floor((fy - ty) * 16), floor((fx - tx) * 16))
				local st = GetExploreState(inst, showMap)
				local zone = area and st.byMap[showMap] and st.byMap[showMap][area]
				if not zone then HideHover(); return end -- Only areas of the zone being looked at
				local state = st.explored[zone] and 2 or 1
				if state == 2 and HideExplored() then HideHover(); return end -- Explored areas only when they aren't hidden
				if zone == hoverZone and state == hoverState and hoverLabel:IsShown() then return end
				local name = C_Map.GetAreaInfo(st.primary[zone] or area)
				if not name or name == "" then HideHover(); return end
				-- With the area's number, the same as on the map and in the discovery button's list
				local numbers = GetAreaNumbers(inst, showMap)
				local num = numbers and numbers[zone]
				if state == 2 then name = name .. " |cff999999(" .. L["explored"] .. ")|r" end
				if num then ShowHoverText("|cffffd100" .. num .. ".|r " .. name) else ShowHoverText(name) end
				if zone ~= hoverZone then DrawHoverHighlight(zone) end
				hoverZone, hoverState = zone, state
			end

			-- Driver (a child of the world map, so it only runs while the map is open)
			local hoverDriver = CreateFrame("Frame", nil, WorldMapFrame)
			hoverDriver:Hide()
			local hoverElapsed = 0
			hoverDriver:SetScript("OnUpdate", function(self, elapsed)
				hoverElapsed = hoverElapsed + elapsed
				if hoverElapsed < 0.1 then return end
				hoverElapsed = 0
				UpdateHover()
			end)
			hoverDriver:SetScript("OnHide", HideHover)

			-- Function to start the label (only while the discovery areas are shown, and stop it with stop)
			function UpdateHoverOption(stop)
				HideHover()
				hoverDriver:SetShown(not stop and DiscActive() and true or false)
			end

			-- Exploration changes (registered only while the discovery button is selected, so nothing is done while it isn't;
			-- selecting it marks the explored areas to be worked out again, which catches up on anything discovered meanwhile)
			discEvents = CreateFrame("Frame")
			discEvents:SetScript("OnEvent", function()
				UpdateExplored()
				if WorldMapFrame:IsShown() then RefreshNormalDiscovery(); UpdateDiscBtn() end -- (the button dims when a zone is fully explored)
			end)

			end

			----------------------------------------------------------------------
			-- Discovery button (shows or hides the discovery areas)
			----------------------------------------------------------------------

			-- Function to lock out a map button and dim it when it can't be used on the map shown (it stays on the map)
			local function SetButtonAvailable(btn, available)
				btn:SetEnabled(available)
				btn.icon:SetDesaturated(not available)
				btn:SetAlpha(available and 1 or 0.5)
				if not available then btn.on:Hide() end
			end

			local screenCovered -- The Handheld theme's power screen covers the map (the button is hidden while it does)
			local discBtn = CreateFrame("Button", nil, container)
			discBtn:SetSize(32, 32)
			StyleRoundButton(discBtn, "Interface\\Icons\\Ability_Hunter_Pathfinding") -- Compass (exploring)
			discBtn.glyphCoords = {0.75, 1, 0.5, 1} -- Mountains in Leatrix_Maps.blp (title bar look)
			discBtn:Hide()

			-- Function to show the button while the option is on.  While the button isn't selected, it's only placed and shown:
			-- nothing about the map or your exploration is worked out.  While it's selected, it's dimmed on maps where it can't
			-- show anything (maps that aren't zone or city maps, a zone with no discovery areas or
			-- one you've fully explored), but it can still be clicked so the areas can be hidden from any map.
			function UpdateDiscBtn()
				if LeaMapsLC["ShowDiscoveryAreas"] ~= "On" then -- (option is off, no button)
					discBtn:Hide()
					if LeaMapsLC.OnDiscBtnMoved then LeaMapsLC.OnDiscBtnMoved() end -- (the Gemfall map button takes its place)
					return
				end
				if screenCovered then if not discBtn.fadeOut:IsPlaying() then discBtn:Hide() end return end -- (power screen)
				local on = LeaMapsLC["DiscoveryAreasOn"] == "On"
				local mapID = on and WorldMapFrame:GetMapID()
				local info = mapID and C_Map.GetMapInfo(mapID)
				local onZone = info and (info.mapType == Enum.UIMapType.Zone or info.mapType == Enum.UIMapType.Micro)
				-- Why it can't show anything (shown in its tooltip), nil when it can (and always nil while it isn't selected)
				if not on then
					discBtn.reason = nil
				elseif not onZone then
					discBtn.reason = L["Only available on zone maps."]
				else
					discBtn.reason = nil
					-- Locked when the zone has no discovery areas, or you've explored them all
					local left = CountUnexplored(mapID)
					if not left then
						discBtn.reason = L["This zone has no discovery areas."]
					elseif left == 0 and HideExplored() then
						discBtn.reason = L["You have explored every area in this zone."]
					end
				end
				discBtn.available = not discBtn.reason
				PlaceMapButton(discBtn)
				SetMapButtonLevel(discBtn)
				discBtn.on:SetShown(on)
				SetButtonAvailable(discBtn, discBtn.available)
				if on then discBtn:SetEnabled(true) end -- (while it's selected it can always be clicked to hide the areas)
				ApplyTitleLook(discBtn)
				discBtn:Show()
				-- Its tooltip follows the map and what's explored while it's shown
				if tip:IsShown() and tip:GetOwner() == discBtn then discBtn:GetScript("OnEnter")(discBtn) end
				if LeaMapsLC.OnDiscBtnMoved then LeaMapsLC.OnDiscBtnMoved() end -- (the Gemfall map button goes next to it)
			end

			-- Fade out with the Handheld theme's screen when the power is turned off, and fade in with the map when the
			-- screen shows it again (animation groups, no OnUpdate). The fades are the same length and ease as the screen's.
			-- The fade out keeps its final alpha (0) and hides the button; UpdateDiscBtn sets the alpha again (through
			-- SetButtonAvailable) before the button is shown.
			discBtn.fadeOut = discBtn:CreateAnimationGroup()
			discBtn.fadeOut:SetToFinalAlpha(true)
			local discFadeOut = discBtn.fadeOut:CreateAnimation("Alpha")
			discFadeOut:SetToAlpha(0)
			discFadeOut:SetDuration(0.35)
			discFadeOut:SetSmoothing("OUT")
			discBtn.fadeOut:SetScript("OnFinished", function() discBtn:Hide() end)
			discBtn.fadeIn = discBtn:CreateAnimationGroup()
			local discFadeIn = discBtn.fadeIn:CreateAnimation("Alpha")
			discFadeIn:SetFromAlpha(0)
			discFadeIn:SetDuration(0.5)
			LeaMapsLC.OnScreenCover = function(covered)
				if covered then
					screenCovered = true
					discBtn.fadeIn:Stop()
					if tip:GetOwner() == discBtn then tip:Hide() end
					if discBtn:IsShown() then
						discFadeOut:SetFromAlpha(discBtn:GetAlpha()) -- (0.5 while it's not available)
						discBtn.fadeOut:Play()
					end
				elseif screenCovered then -- (once, when the boot fades into the map or the screen is hidden)
					screenCovered = nil
					discBtn.fadeOut:Stop()
					if WorldMapFrame:IsShown() then UpdateDiscBtn() else discBtn:Hide() end
					if discBtn:IsShown() then
						discFadeIn:SetToAlpha(discBtn:GetAlpha())
						discBtn.fadeIn:Play()
					end
				end
			end

			discBtn:SetScript("OnClick", function(self)
				LeaMapsLC["DiscoveryAreasOn"] = LeaMapsLC["DiscoveryAreasOn"] == "On" and "Off" or "On"
				if LeaMapsLC["DiscoveryAreasOn"] == "On" then
					UpdateExplored() -- (anything discovered while it wasn't selected is worked out when the areas are drawn)
					discEvents:RegisterEvent("MAP_EXPLORATION_UPDATED")
				else
					discEvents:UnregisterEvent("MAP_EXPLORATION_UPDATED")
				end
				RefreshNormalDiscovery() -- (hides the areas when it's no longer selected)
				UpdateDiscBtn() -- (this updates the tooltip if it's shown)
				if self:IsMouseOver() and not (tip:IsShown() and tip:GetOwner() == self) then
					self:GetScript("OnEnter")(self)
				end
			end)

			-- Function to line up the names of a numbered list in the tooltip (each name goes just after the widest number; the
			-- tooltip is our own, and the lines are put back as they were when it's cleared)
			local listAnchors = {}
			local function AlignTipList(first, last)
				local numWidth = 0
				for i = first, last do
					local left = _G["LeaMapsDiscoveryTooltipTextLeft" .. i]
					if left then numWidth = max(numWidth, left:GetStringWidth()) end
				end
				for i = first, last do
					local left, right = _G["LeaMapsDiscoveryTooltipTextLeft" .. i], _G["LeaMapsDiscoveryTooltipTextRight" .. i]
					if left and right then
						if not listAnchors[i] then listAnchors[i] = {right:GetPoint(1)} end
						right:ClearAllPoints()
						right:SetPoint("LEFT", left, "LEFT", numWidth + 6, 0)
						right:SetJustifyH("LEFT")
					end
				end
			end
			tip:HookScript("OnTooltipCleared", function()
				for i, p in pairs(listAnchors) do
					local right = _G["LeaMapsDiscoveryTooltipTextRight" .. i]
					if right and p[1] then
						right:ClearAllPoints()
						right:SetPoint(p[1], p[2], p[3], p[4], p[5])
						right:SetJustifyH("RIGHT")
					end
					listAnchors[i] = nil
				end
			end)
			local listFirst, listLast

			discBtn:SetScript("OnEnter", function(self)
				local tipScale = GameTooltip:GetScale()
				if not IsSecret(tipScale) then tip:SetScale(tipScale) end -- (kept as it is if it can't be read)
				-- (below it in the title bar, with the same gap as the Gemfall map button's tooltip)
				if discBtn.titleLevel then tip:SetOwner(self, "ANCHOR_BOTTOM", 0, -8) else tip:SetOwner(self, "ANCHOR_LEFT") end
				tip:SetText(L["Discovery areas"])
				if LeaMapsLC["DiscoveryAreasOn"] ~= "On" then -- (while the areas are shown, the areas left are listed below instead)
					if HideExplored() then
						tip:AddLine(L["Click to show discovery areas you have not explored yet."] .. "  " .. L["Enter each area to fully explore a zone."], 1, 1, 1, true)
					else
						tip:AddLine(L["Click to show discovery areas."] .. "  " .. L["Enter each area to fully explore a zone."], 1, 1, 1, true)
					end
				end
				-- How many areas of the zone shown are still to discover
				if self.available and LeaMapsLC["DiscoveryAreasOn"] == "On" then -- (only while the areas are shown)
					local left, total, names = CountUnexplored(WorldMapFrame:GetMapID(), true)
					if left and (left > 0 or not HideExplored()) then
						-- Numbered list (numbers on the left, names lined up after them)
						listFirst = tip:NumLines() + 1
						for i = 1, #names do
							if names[i][3] then
								tip:AddDoubleLine(names[i][1] .. ".", names[i][2], 0.5, 0.5, 0.5, 0.5, 0.5, 0.5) -- Explored
							else
								tip:AddDoubleLine(names[i][1] .. ".", names[i][2], 1, 0.82, 0, 1, 1, 1)
							end
						end
						listLast = tip:NumLines()
					end
				end
				if self.reason then tip:AddLine(self.reason, 0.4, 0.75, 1, true) end -- Why it's locked out
				tip:Show()
				if listFirst then AlignTipList(listFirst, listLast); listFirst, listLast = nil, nil end
				StyleTip()
			end)
			discBtn:SetScript("OnLeave", function() tip:Hide() end)

			----------------------------------------------------------------------
			-- Updates
			----------------------------------------------------------------------

			-- Update when the map changes and when the map is shown (post-hooks only).  While the button isn't selected, nothing
			-- is done when the map changes, and the button is only placed when the map is shown.  Nothing is done when the map
			-- changes while it's closed either (the map being shown updates everything).
			-- (opening the map on a different map from last time changes the map before the map's OnShow hook runs, so the
			-- areas drawn then aren't drawn again by the OnShow hook in the same frame)
			local changedMapID, changedTime
			hooksecurefunc(WorldMapFrame, "OnMapChanged", function()
				if LeaMapsLC["DiscoveryAreasOn"] ~= "On" or not WorldMapFrame:IsShown() then return end
				UpdateDiscBtn()
				RefreshNormalDiscovery()
				changedMapID, changedTime = WorldMapFrame:GetMapID(), GetTime()
			end)
			-- Thickness follows the zoom
			hooksecurefunc(WorldMapFrame, "OnCanvasScaleChanged", UpdateNormalThickness)
			WorldMapFrame:HookScript("OnShow", function()
				if LeaMapsLC["DiscoveryAreasOn"] == "On" and not (changedTime == GetTime() and changedMapID == WorldMapFrame:GetMapID()) then RefreshNormalDiscovery() end
				UpdateDiscBtn()
			end)

			-- Move the button when the quest log is opened or closed (it changes what's in the title bar)
			if QuestMapFrame then
				QuestMapFrame:HookScript("OnShow", function() if WorldMapFrame:IsShown() then UpdateDiscBtn() end end)
				QuestMapFrame:HookScript("OnHide", function() if WorldMapFrame:IsShown() then UpdateDiscBtn() end end)
			end

			----------------------------------------------------------------------
			-- Configuration panel
			----------------------------------------------------------------------

			local discPanel = LeaMapsLC:CreatePanel("Show discovery button", "discPanel")
			LeaMapsLC:MakeTx(discPanel, "Colors", 16, -72)
			LeaMapsLC:MakeTx(discPanel, "Settings", 16, -210)
			LeaMapsLC:MakeCB(discPanel, "DiscoveryShowExplored", "Show explored areas", 16, -230, false, "If checked, discovery areas you have already explored will be shown too, with a green tint and their numbers in grey.|n|nIf unchecked, only areas you still need to discover will be shown.")
			LeaMapsLC:MakeCB(discPanel, "DiscoveryRemember", "Remember button state", 16, -250, false, "If checked, the discovery button on or off state will be remembered between sessions.")

			-- Function to apply the settings (only while the areas are shown, as nothing is drawn otherwise)
			local function SetDiscoveryFunc()
				if LeaMapsLC["DiscoveryAreasOn"] == "On" and WorldMapFrame:IsShown() then
					RefreshNormalDiscovery()
					UpdateDiscBtn()
				end
			end
			LeaMapsCB["DiscoveryShowExplored"]:HookScript("OnClick", SetDiscoveryFunc)
			if LeaMapsCB["DiscoveryShowExplored"].f:GetStringWidth() > 300 then LeaMapsCB["DiscoveryShowExplored"].f:SetWidth(300) end -- (Keep the label clear of the color square)
			if LeaMapsCB["DiscoveryRemember"].f:GetStringWidth() > 300 then LeaMapsCB["DiscoveryRemember"].f:SetWidth(300) end

			-- Colors (see LeaMapsLC:CreateColorPicker)
			local function ApplyDiscColors()
				local u, x = discColors.unexploredFill, discColors.exploredFill
				u[1], u[2], u[3], u[4] = LeaMapsLC["DiscUnexR"], LeaMapsLC["DiscUnexG"], LeaMapsLC["DiscUnexB"], LeaMapsLC["DiscUnexA"]
				x[1], x[2], x[3], x[4] = LeaMapsLC["DiscExpR"], LeaMapsLC["DiscExpG"], LeaMapsLC["DiscExpB"], LeaMapsLC["DiscExpA"]
				RecolorDiscovery()
			end
			local discPicker = LeaMapsLC:CreateColorPicker(discPanel, 16, -92, {
				{key = "DiscUnex", label = "Areas to discover", def = {1, 0.75, 0.1, 0.25}},
				{key = "DiscExp", label = "Explored areas", def = {0.2, 1, 0.2, 0.22}},
			}, ApplyDiscColors)
			local function ResetDiscColors() discPicker:Reset() end

			-- Back to Main Menu button click
			discPanel.b:HookScript("OnClick", function()
				discPanel:Hide()
				LeaMapsLC["PageF"]:Show()
			end)

			-- Reset button click
			discPanel.r:HookScript("OnClick", function()
				local redraw = LeaMapsLC["DiscoveryShowExplored"] ~= "Off" -- (the colors are set on what's drawn by ResetDiscColors)
				LeaMapsLC["DiscoveryShowExplored"] = "Off"
				LeaMapsLC["DiscoveryRemember"] = "Off"
				ResetDiscColors()
				if redraw then SetDiscoveryFunc() end
				discPanel:Hide(); discPanel:Show()
			end)

			-- Show the panel when the configuration button is clicked
			LeaMapsCB["ShowDiscoveryAreasBtn"]:HookScript("OnClick", function()
				if IsShiftKeyDown() and IsControlKeyDown() then
					-- Preset profile
					local redraw = LeaMapsLC["DiscoveryShowExplored"] ~= "Off" -- (see the reset button)
					LeaMapsLC["DiscoveryShowExplored"] = "Off"
					LeaMapsLC["DiscoveryRemember"] = "Off"
					ResetDiscColors()
					if redraw then SetDiscoveryFunc() end
					if discPanel:IsShown() then discPanel:Hide(); discPanel:Show(); end
				else
					discPanel:Show()
					LeaMapsLC["PageF"]:Hide()
				end
			end)

			-- Function to apply the option state (off: the areas are hidden and the button is removed)
			SetDiscoveryState = function()
				if LeaMapsLC["ShowDiscoveryAreas"] ~= "On" and LeaMapsLC["DiscoveryAreasOn"] == "On" then
					LeaMapsLC["DiscoveryAreasOn"] = "Off"
					discEvents:UnregisterEvent("MAP_EXPLORATION_UPDATED")
					RefreshNormalDiscovery() -- (hides the areas)
				end
				if tip:GetOwner() == discBtn then tip:Hide() end
				if WorldMapFrame:IsShown() then UpdateDiscBtn() else discBtn:Hide() end
			end

			LeaMapsLC.discBtn = discBtn -- (the Gemfall map button is placed next to it)

			-- Discovery areas left showing last session (Remember button state)
			if LeaMapsLC["DiscoveryAreasOn"] == "On" then discEvents:RegisterEvent("MAP_EXPLORATION_UPDATED") end

			if WorldMapFrame:IsShown() then
				if LeaMapsLC["DiscoveryAreasOn"] == "On" then RefreshNormalDiscovery() end
				UpdateDiscBtn()
			end

		end

		-- Set up the option at login if it's on and when the option is clicked
		local function UpdateDiscovery()
			if not Leatrix_Maps["MinimapAreaGrid"] or not Leatrix_Maps["MinimapExplore"] then return end
			if LeaMapsLC["ShowDiscoveryAreas"] == "On" and not SetDiscoveryState and InCombatLockdown() then LeaMapsLC:AfterCombat(UpdateDiscovery) return end -- (set up after combat)
			if LeaMapsLC["ShowDiscoveryAreas"] == "On" and not SetDiscoveryState then
				SetupDiscovery() -- (this shows the button if the map is open)
			elseif SetDiscoveryState then
				SetDiscoveryState()
			end
		end
		if LeaMapsLC["ShowDiscoveryAreas"] == "On" then UpdateDiscovery() end
		LeaMapsCB["ShowDiscoveryAreas"]:HookScript("OnClick", UpdateDiscovery)

		----------------------------------------------------------------------
		-- Show Gemfall button
		----------------------------------------------------------------------

		-- A button on the map, next to the discovery button (or in its place when that isn't shown), shows or hides
		-- Gemfall over the map.  It's the Gamer theme's gem game, so it shares its settings, progress and best score, and
		-- it can be played with any map theme or with Blizzard's map frame (see the Gemfall section).
		-- The option doesn't need a reload. Keep it this way when changing this code: if the option is unchecked at login,
		-- nothing in this section may run at login (no frames, textures, fonts, hooks, events or timers), apart from the
		-- checkbox click hook at the end. Anything new goes in SetupGames, not at the top level of this section.
		-- Blizzard's frames are only read, never changed.

		local SetGamesState -- Function to apply the option state (set when the option is first set up)

		local function SetupGames()

			local tip, StyleTip = GetMapTip()
			local gamesCovered -- The Handheld theme's power screen covers the map (the button is hidden while it does)

			local gamesBtn = CreateFrame("Button", nil, WorldMapFrame.ScrollContainer)
			gamesBtn:SetSize(32, 32)
			StyleRoundButton(gamesBtn, "Interface\\Icons\\INV_Misc_Gem_Sapphire_02") -- Gem (the gem game)
			gamesBtn.glyphCoords = {0.125, 0.25, 0.25, 0.5} -- Game controller in Leatrix_Maps.blp (title bar look)
			gamesBtn.available = true
			gamesBtn:Hide()

			-- Function to place the button: next to the discovery button with the same look and size while that's shown
			-- (to its left in the title bar, to its right in the bottom left corner of the map so it stays on the map),
			-- otherwise where the discovery button would go
			local function PlaceGamesBtn()
				local disc = LeaMapsLC.discBtn
				if disc and disc:IsShown() and not disc.fadeOut:IsPlaying() then
					gamesBtn:ClearAllPoints()
					gamesBtn.titleLevel = disc.titleLevel
					local size = disc:GetWidth()
					if IsSecret(size) or not size or size <= 0 then size = disc.inTitle and 22 or 31 end
					gamesBtn:SetSize(size, size)
					SetTitleLook(gamesBtn, disc.inTitle)
					if disc.inTitle then
						gamesBtn:SetPoint("RIGHT", disc, "LEFT", -6, 0)
					else
						gamesBtn:SetPoint("LEFT", disc, "RIGHT", 2, 0)
					end
					-- New patch: frame strata can be secret, so it's only copied when it can be read (otherwise the current strata is kept)
					local strata = disc:GetFrameStrata()
					if not (issecretvalue and issecretvalue(strata)) then gamesBtn:SetFrameStrata(strata) end
				else
					PlaceMapButton(gamesBtn)
				end
				SetMapButtonLevel(gamesBtn)
			end

			-- Function to show the button while the option is on and the map is shown (it glows while Gemfall is showing)
			local function UpdateGamesBtn()
				if LeaMapsLC["ShowGamesButton"] ~= "On" or not WorldMapFrame:IsShown() then
					gamesBtn:Hide()
					return
				end
				if gamesCovered then if not gamesBtn.fadeOut:IsPlaying() then gamesBtn:Hide() end return end -- (power screen)
				PlaceGamesBtn()
				gamesBtn:SetAlpha(1)
				gamesBtn.on:SetShown(LeaMapsLC.IsGameShown())
				ApplyTitleLook(gamesBtn)
				gamesBtn:Show()
			end

			-- Fade out with the Handheld theme's screen when the power is turned off, and fade in with the map when the
			-- screen shows it again (the same as the discovery button, animation groups, no OnUpdate)
			gamesBtn.fadeOut = gamesBtn:CreateAnimationGroup()
			gamesBtn.fadeOut:SetToFinalAlpha(true)
			local gamesFadeOut = gamesBtn.fadeOut:CreateAnimation("Alpha")
			gamesFadeOut:SetFromAlpha(1)
			gamesFadeOut:SetToAlpha(0)
			gamesFadeOut:SetDuration(0.35)
			gamesFadeOut:SetSmoothing("OUT")
			gamesBtn.fadeOut:SetScript("OnFinished", function() gamesBtn:Hide() end)
			gamesBtn.fadeIn = gamesBtn:CreateAnimationGroup()
			local gamesFadeIn = gamesBtn.fadeIn:CreateAnimation("Alpha")
			gamesFadeIn:SetFromAlpha(0)
			gamesFadeIn:SetToAlpha(1)
			gamesFadeIn:SetDuration(0.5)
			LeaMapsLC.OnGamesCover = function(covered)
				if covered then
					gamesCovered = true
					gamesBtn.fadeIn:Stop()
					if tip:GetOwner() == gamesBtn then tip:Hide() end
					if gamesBtn:IsShown() then gamesBtn.fadeOut:Play() end
				elseif gamesCovered then -- (once, when the boot fades into the map or the screen is hidden)
					gamesCovered = nil
					gamesBtn.fadeOut:Stop()
					UpdateGamesBtn()
					if gamesBtn:IsShown() then gamesBtn.fadeIn:Play() end
				end
			end

			-- Show or hide Gemfall (the same as the Gamer theme's gemfall button: the board is made the first time, and it
			-- carries on where it was left)
			gamesBtn:SetScript("OnClick", function(self)
				if tip:GetOwner() == self then tip:Hide() end
				LeaMapsLC.GemToggle()
			end)
			gamesBtn:SetScript("OnEnter", function(self)
				local tipScale = GameTooltip:GetScale()
				if not IsSecret(tipScale) then tip:SetScale(tipScale) end -- (kept as it is if it can't be read)
				-- (below it in the title bar, with the same gap as the discovery button's tooltip)
				if self.titleLevel then tip:SetOwner(self, "ANCHOR_BOTTOM", 0, -8) else tip:SetOwner(self, "ANCHOR_LEFT") end
				tip:SetText(L["Gemfall"])
				if LeaMapsLC.IsGameShown() then
					tip:AddLine(L["Click to close the game."], 1, 1, 1, true)
				else
					tip:AddLine(L["Click to play Gemfall on the map."], 1, 1, 1, true)
				end
				tip:Show()
				StyleTip()
			end)
			gamesBtn:SetScript("OnLeave", function() tip:Hide() end)

			----------------------------------------------------------------------
			-- Updates
			----------------------------------------------------------------------

			-- Show the button when the map is shown, and move it when the discovery button moves or the quest log is opened
			-- or closed (it changes what's in the title bar) (post-hooks only)
			WorldMapFrame:HookScript("OnShow", UpdateGamesBtn)
			LeaMapsLC.OnDiscBtnMoved = function() if WorldMapFrame:IsShown() then UpdateGamesBtn() end end
			if QuestMapFrame then
				QuestMapFrame:HookScript("OnShow", function() if WorldMapFrame:IsShown() then UpdateGamesBtn() end end)
				QuestMapFrame:HookScript("OnHide", function() if WorldMapFrame:IsShown() then UpdateGamesBtn() end end)
			end
			-- Glow while the game is showing
			LeaMapsLC.OnGameShown = function()
				if gamesBtn:IsShown() then
					gamesBtn.on:SetShown(LeaMapsLC.IsGameShown())
					ApplyTitleLook(gamesBtn)
					-- Its tooltip says play or close
					if tip:IsShown() and tip:GetOwner() == gamesBtn then gamesBtn:GetScript("OnEnter")(gamesBtn) end
				end
			end

			-- Function to apply the option state (off: the button is removed, a game that's showing carries on)
			SetGamesState = function()
				if tip:GetOwner() == gamesBtn then tip:Hide() end
				if WorldMapFrame:IsShown() then UpdateGamesBtn() else gamesBtn:Hide() end
			end

			if WorldMapFrame:IsShown() then UpdateGamesBtn() end

		end

		-- Set up the option at login if it's on and when the option is clicked
		local function UpdateGames()
			if LeaMapsLC["ShowGamesButton"] == "On" and not SetGamesState and InCombatLockdown() then LeaMapsLC:AfterCombat(UpdateGames) return end -- (set up after combat)
			if LeaMapsLC["ShowGamesButton"] == "On" and not SetGamesState then
				SetupGames() -- (this shows the button if the map is open)
			elseif SetGamesState then
				SetGamesState()
			end
		end
		if LeaMapsLC["ShowGamesButton"] == "On" then UpdateGames() end
		LeaMapsCB["ShowGamesButton"]:HookScript("OnClick", UpdateGames)

		end

		----------------------------------------------------------------------
		-- Set keybindings (no reload required)
		----------------------------------------------------------------------

		-- The option doesn't need a reload. Nothing below is set up unless the option is on, either at login or when it's
		-- turned on (SetupKeybindings only runs once). Turning it off removes the keys. The combat events are only
		-- registered while the option is on or while the keys are waiting for combat to end.
		-- Keep it this way when changing this code: if the option is unchecked at login, nothing in this section may run
		-- at login (no frames, buttons, hooks, events or timers), apart from the checkbox click hook at the end. Anything
		-- new goes in SetupKeybindings, not at the top level of this section.
		do

		local ApplyKeys -- Function to set or remove the keys (set when the option is first set up)

		local function SetupKeybindings()

			-- Create configuration panel
			local KeyPanel = LeaMapsLC:CreatePanel("Set keybindings", "KeyPanel")

			-- Hidden buttons that the keys click (the keys are bound to them in the addon code so the game keybindings menu is not tainted)
			local function MakeKeyButton(name, func)
				local btn = CreateFrame("Button", name, UIParent)
				btn:Hide()
				btn:RegisterForClicks("AnyDown")
				btn:SetScript("OnClick", func)
			end

			MakeKeyButton("LeaMapsGlobalKeyToggle", function() LeaMapsLC:TogglePanel() end)

			-- Keys (var is the saved setting, button is the button the key clicks)
			local actions = {
				{var = "KeyBindToggle", button = "LeaMapsGlobalKeyToggle", label = "Toggle panel", tip = "Open or close the Leatrix Maps options panel."},
			}

			-- Headings and rows
			LeaMapsLC:MakeTx(KeyPanel, "Leatrix Maps", 16, -72)
			local rowPos = {{16, -92}}

			local function KeyName(key)
				return GetBindingText and GetBindingText(key) or key
			end

			local listening -- Index of the row waiting for a key
			local applyPending = false

			-- Function to register the combat events only while they're needed (while the option is on, and while the keys
			-- are waiting for combat to end)
			local function SetKeyEvents()
				if LeaMapsLC["SetKeybindings"] == "On" or applyPending then
					KeyPanel:RegisterEvent("PLAYER_REGEN_DISABLED")
					KeyPanel:RegisterEvent("PLAYER_REGEN_ENABLED")
				else
					KeyPanel:UnregisterAllEvents()
				end
			end

			-- Apply the keys (in combat, they're set when combat ends)
			ApplyKeys = function()
				if InCombatLockdown() then
					applyPending = true
				else
					applyPending = false
					ClearOverrideBindings(KeyPanel)
					if LeaMapsLC["SetKeybindings"] == "On" then
						for i = 1, #actions do
							local key = LeaMapsLC[actions[i].var]
							if key ~= "" then
								SetOverrideBindingClick(KeyPanel, false, key, actions[i].button, "LeftButton")
							end
						end
					end
				end
				SetKeyEvents()
			end

			-- Show the keys
			local function Refresh()
				for i = 1, #actions do
					local btn = actions[i].btn
					if listening == i then
						btn:SetText(L["Press a key"])
					elseif LeaMapsLC[actions[i].var] ~= "" then
						btn:SetText("|cff00ff00" .. KeyName(LeaMapsLC[actions[i].var]) .. "|r")
					else
						btn:SetText("|cff808080" .. L["None"] .. "|r")
					end
				end
			end

			local function StopListening()
				if listening then
					actions[listening].btn:EnableKeyboard(false)
					listening = nil
				end
				Refresh()
			end

			local modifierKeys = {LSHIFT = true, RSHIFT = true, LCTRL = true, RCTRL = true, LALT = true, RALT = true, LMETA = true, RMETA = true}

			-- Create the rows
			for i = 1, #actions do
				local action = actions[i]
				local x, y = rowPos[i][1], rowPos[i][2]

				local label = LeaMapsLC:MakeWD(KeyPanel, action.label, x, y, 130)
				label:SetWordWrap(false)

				local btn = LeaMapsLC:CreateButton("KeyBind" .. i .. "Btn", KeyPanel, "None", "TOPLEFT", x + 136, y + 4, 20, action.tip)
				btn:SetWidth(120)
				btn.tiptitle = L[action.label]
				btn.tipnotes = {L["Click, then press a key (you can include Shift, Ctrl or Alt).  Press Escape to cancel or right-click to remove the key."]}
				btn:RegisterForClicks("LeftButtonUp", "RightButtonUp")
				action.btn = btn

				-- Capture the next key pressed
				btn:SetScript("OnKeyDown", function(self, key)
					if listening ~= i then return end
					if modifierKeys[key] then return end
					if key == "ESCAPE" then
						StopListening()
						return
					end
					if InCombatLockdown() then
						StopListening()
						LeaMapsLC:Print("You cannot do that in combat.")
						return
					end
					local combo = (IsAltKeyDown() and "ALT-" or "") .. (IsControlKeyDown() and "CTRL-" or "") .. (IsShiftKeyDown() and "SHIFT-" or "") .. (IsMetaKeyDown and IsMetaKeyDown() and "META-" or "") .. key
					-- Take the key from any other row that uses it
					for j = 1, #actions do
						if j ~= i and LeaMapsLC[actions[j].var] == combo then
							LeaMapsLC[actions[j].var] = ""
						end
					end
					LeaMapsLC[action.var] = combo
					ApplyKeys()
					StopListening()
				end)

				-- Setting a key script turns keyboard input on by itself, so turn it off until the button is clicked
				btn:EnableKeyboard(false)

				btn:SetScript("OnClick", function(self, mouseButton)
					if InCombatLockdown() then
						StopListening()
						LeaMapsLC:Print("You cannot do that in combat.")
						return
					end
					if mouseButton == "RightButton" then
						-- Remove the key
						StopListening()
						LeaMapsLC[action.var] = ""
						ApplyKeys()
						Refresh()
						return
					end
					if listening == i then
						StopListening()
					else
						StopListening()
						listening = i
						btn:EnableKeyboard(true)
						btn:SetPropagateKeyboardInput(false)
						Refresh()
					end
				end)
			end

			KeyPanel:HookScript("OnShow", Refresh)
			KeyPanel:HookScript("OnHide", StopListening)
			KeyPanel:SetScript("OnEvent", function(self, event)
				if event == "PLAYER_REGEN_DISABLED" then
					-- Entering combat, stop listening so key presses reach the game
					if listening then StopListening() end
				elseif event == "PLAYER_REGEN_ENABLED" then
					-- Set the keys if they could not be set during combat
					if applyPending then ApplyKeys() end
				end
			end)

			-- Back to Main Menu button click
			KeyPanel.b:HookScript("OnClick", function()
				KeyPanel:Hide()
				LeaMapsLC["PageF"]:Show()
			end)

			-- Reset button click
			KeyPanel.r:HookScript("OnClick", function()
				if InCombatLockdown() then
					LeaMapsLC:Print("You cannot do that in combat.")
					return
				end
				StopListening()
				for i = 1, #actions do
					LeaMapsLC[actions[i].var] = ""
				end
				ApplyKeys()
				Refresh()
			end)

			-- Show configuration panel when configuration button is clicked
			LeaMapsCB["SetKeybindingsBtn"]:HookScript("OnClick", function()
				if IsShiftKeyDown() and IsControlKeyDown() then
					-- Preset profile
					StopListening()
					LeaMapsLC["KeyBindToggle"] = "CTRL-D"
					ApplyKeys()
					Refresh()
				else
					KeyPanel:Show()
					LeaMapsLC["PageF"]:Hide()
				end
			end)

		end

		-- Set up the option if needed and set or remove the keys
		local function UpdateKeybindings()
			if LeaMapsLC["SetKeybindings"] == "On" and not ApplyKeys then SetupKeybindings() end
			if ApplyKeys then ApplyKeys() end
		end

		-- Set up the option at login if it's on (this runs while the game is still loading, when key bindings can be set
		-- even after a reload in combat, the combat lockdown only starts once loading has finished) and when the option is
		-- clicked
		if LeaMapsLC["SetKeybindings"] == "On" then UpdateKeybindings() end
		LeaMapsCB["SetKeybindings"]:HookScript("OnClick", UpdateKeybindings)

		end

		----------------------------------------------------------------------
		-- Show minimap icon
		----------------------------------------------------------------------

		do

			-- Minimap button click function
			local function MiniBtnClickFunc(arg1)
				-- No modifier key toggles the options panel
				if LeaMapsLC:IsMapsShowing() then
					LeaMapsLC["PageF"]:Hide()
					LeaMapsLC:HideConfigPanels()
				else
					LeaMapsLC["PageF"]:Show()
				end
			end

			-- Assign global scope for function (it's used in TOC)
			_G.LeaMapsGlobalMiniBtnClickFunc = MiniBtnClickFunc

			-- Create minimap button using LibDBIcon
			local miniButton = LibStub("LibDataBroker-1.1"):NewDataObject("Leatrix_Maps", {
				type = "data source",
				text = "Leatrix Maps",
				icon = "Interface\\HELPFRAME\\HelpIcon-Bug",
				OnClick = function(self, btn)
					MiniBtnClickFunc(btn)
				end,
				OnTooltipShow = function(tooltip)
					if not tooltip or not tooltip.AddLine then return end
					tooltip:AddLine("Leatrix Maps")
				end,
			})

			local icon = LibStub("LibDBIcon-1.0", true)
			icon:Register("Leatrix_Maps", miniButton, LeaMapsDB)

			-- Function to toggle LibDBIcon
			local function SetLibDBIconFunc()
				if LeaMapsLC["ShowMinimapIcon"] == "On" then
					LeaMapsDB["hide"] = false
					icon:Show("Leatrix_Maps")
				else
					LeaMapsDB["hide"] = true
					icon:Hide("Leatrix_Maps")
				end
			end

			-- Set LibDBIcon when option is clicked and on startup
			LeaMapsCB["ShowMinimapIcon"]:HookScript("OnClick", SetLibDBIconFunc)
			SetLibDBIconFunc()

		end

		----------------------------------------------------------------------
		-- Show memory usage
		----------------------------------------------------------------------

		do

			-- Show memory usage stat
			local function ShowMemoryUsage(frame, anchor, x, y)

				-- Create frame
				local memframe = CreateFrame("FRAME", nil, frame)
				memframe:ClearAllPoints()
				memframe:SetPoint(anchor, x, y)
				memframe:SetWidth(100)
				memframe:SetHeight(20)

				-- Create labels
				local pretext = memframe:CreateFontString(nil, 'ARTWORK', 'GameFontNormal')
				pretext:SetPoint("TOPLEFT", 0, 0)
				pretext:SetText(L["Memory Usage"])

				local memtext = memframe:CreateFontString(nil, 'ARTWORK', 'GameFontNormal')
				memtext:SetPoint("TOPLEFT", 0, 0 - 30)

				-- Create stat
				local memstat = memframe:CreateFontString(nil, 'ARTWORK', 'GameFontNormal')
				memstat:SetPoint("BOTTOMLEFT", memtext, "BOTTOMRIGHT")
				memstat:SetText("(calculating...)")

				-- Create update script
				local memtime = -1
				memframe:SetScript("OnUpdate", function(self, elapsed)
					if memtime > 2 or memtime == -1 then
						UpdateAddOnMemoryUsage()
						memtext = GetAddOnMemoryUsage("Leatrix_Maps")
						memtext = math.floor(memtext + .5) .. " KB"
						memstat:SetText(memtext)
						memtime = 0
					end
					memtime = memtime + elapsed
				end)

			end

			-- ShowMemoryUsage(LeaMapsLC["PageF"], "TOPLEFT", 16, -282)

		end

		----------------------------------------------------------------------
		-- Create panel in game options panel
		----------------------------------------------------------------------
--[[
		do

			local interPanel = CreateFrame("FRAME")
			interPanel.name = "Leatrix Maps"

			local maintitle = LeaMapsLC:MakeTx(interPanel, "Leatrix Maps", 0, 0)
			maintitle:SetFont(maintitle:GetFont(), 72)
			maintitle:ClearAllPoints()
			maintitle:SetPoint("TOP", 0, -72)

			local expTitle = LeaMapsLC:MakeTx(interPanel, "Shadowlands", 0, 0)
			expTitle:SetFont(expTitle:GetFont(), 32)
			expTitle:ClearAllPoints()
			expTitle:SetPoint("TOP", 0, -152)

			local subTitle = LeaMapsLC:MakeTx(interPanel, "curseforge.com/wow/addons/leatrix-maps", 0, 0)
			subTitle:SetFont(subTitle:GetFont(), 20)
			subTitle:ClearAllPoints()
			subTitle:SetPoint("BOTTOM", 0, 72)

			local slashTitle = LeaMapsLC:MakeTx(interPanel, "/ltm", 0, 0)
			slashTitle:SetFont(slashTitle:GetFont(), 72)
			slashTitle:ClearAllPoints()
			slashTitle:SetPoint("BOTTOM", subTitle, "TOP", 0, 40)
			slashTitle:SetScript("OnMouseUp", function(self, button)
				if button == "LeftButton" then
					LeaMapsLC:TogglePanel()
				end
			end)
			slashTitle:SetScript("OnEnter", function()
				slashTitle.r,  slashTitle.g, slashTitle.b = slashTitle:GetTextColor()
				slashTitle:SetTextColor(1, 1, 0)
			end)
			slashTitle:SetScript("OnLeave", function()
				slashTitle:SetTextColor(slashTitle.r, slashTitle.g, slashTitle.b)
			end)

			local pTex = interPanel:CreateTexture(nil, "BACKGROUND")
			pTex:SetAllPoints()
			pTex:SetTexture("Interface\\GLUES\\Models\\UI_MainMenu\\swordgradient2")
			pTex:SetAlpha(0.2)
			pTex:SetTexCoord(0, 1, 1, 0)

			expTitle:SetText(L["Midnight"])
			local category = Settings.RegisterCanvasLayoutCategory(interPanel, "Leatrix Maps")
			Settings.RegisterAddOnCategory(category)

		end
--]]
		----------------------------------------------------------------------
		-- Enhance player icons
		----------------------------------------------------------------------

		-- The option doesn't need a reload. Nothing below is set up unless the option is on, either at login or when it's
		-- turned on (SetupPlayerIcons only runs once). While the option is off, the hook does nothing, and turning it off
		-- puts the icons back to the map's own sizes.
		-- Keep it this way when changing this code: if the option is unchecked at login (or locked), nothing in this
		-- section may run at login (no frames, hooks, events, timers or icon size changes), apart from the checkbox click
		-- hook at the end. Anything new goes in SetupPlayerIcons, not at the top level of this section.
		-- (in a do block as the main function is near the limit for local variables)
		do

		local SetPlayerIconsState -- Function to apply the option state (set when the option is first set up)

		local function SetupPlayerIcons()

			-- The world map's group pin draws the player arrow and the party and raid icons. The sizes are set on the pin
			-- straight after the map sets its own (a post-hook on the pin's SynchronizePinSizes, which runs when the map is
			-- shown, resized or zoomed), as a percentage of the map's own sizes. Nothing is written into the map's size table,
			-- so the map's code never reads a value from us.
			local provider
			for dataProvider in pairs(WorldMapFrame.dataProviders or {}) do
				if dataProvider.pin and dataProvider.EnumerateUnitPinSizes and dataProvider.pin.SynchronizePinSizes then
					provider = dataProvider
					break
				end
			end

			-- Function to set the sizes (units the map is hiding have a size of 0 and are left alone, and while the option is
			-- off the sizes are the map's own, the same as the map's SynchronizePinSizes sets)
			local function ApplySizes()
				if not provider then return end
				local pin = provider.pin
				if pin:IsProtected() then return end -- (protected frames are never changed)
				local scale = pin:GetMap():GetCanvasScale()
				if not scale or (issecretvalue and issecretvalue(scale)) or scale <= 0 then return end
				local on = LeaMapsLC["EnhancePlayerIcons"] == "On"
				for unit, size in provider:EnumerateUnitPinSizes() do
					if size and size > 0 then
						local percent = not on and 100 or unit == "player" and LeaMapsLC["PlayerArrowPercent"] or LeaMapsLC["GroupIconPercent"]
						pin:SetPinSize(unit, size * percent / 100 / scale)
					end
				end
			end
			if provider then
				hooksecurefunc(provider.pin, "SynchronizePinSizes", function()
					if LeaMapsLC["EnhancePlayerIcons"] == "On" then ApplySizes() end -- (option is off, the map's own sizes stay)
				end)
			end
			SetPlayerIconsState = ApplySizes

			-- Create configuration panel
			local iconsPanel = LeaMapsLC:CreatePanel("Enhance player icons", "iconsPanel")
			LeaMapsLC:MakeTx(iconsPanel, "Player arrow", 16, -72)
			LeaMapsLC:MakeSL(iconsPanel, "PlayerArrowPercent", "Arrow Size", "Drag to set the size of your player arrow.", 50, 300, 10, 36, -112, "%.0f")
			LeaMapsLC:MakeTx(iconsPanel, "Group icons", 16, -162)
			LeaMapsLC:MakeSL(iconsPanel, "GroupIconPercent", "Icon Size", "Drag to set the size of the party and raid member icons.", 100, 300, 10, 36, -202, "%.0f")

			----------------------------------------------------------------------
			-- Preview (your faction's capital city with the player arrow and a few group icons at the size they will be
			-- on screen, frames and textures of our own only, like the Enhance battlefield map preview)
			----------------------------------------------------------------------

			-- The map's own sizes (read from the map, the game's defaults if they can't be read)
			local baseArrow, baseGroup = 27, 11
			if provider then
				for unit, size in provider:EnumerateUnitPinSizes() do
					if unit == "player" and size and size > 0 then baseArrow = size end
					if unit == "party" and size and size > 0 then baseGroup = size end
				end
			end

			LeaMapsLC:MakeTx(iconsPanel, "Preview", 356, -72)
			local pvWidth, pvHeight = 196, 150
			local pv = CreateFrame("Frame", nil, iconsPanel)
			pv:SetPoint("TOPLEFT", iconsPanel, "TOPLEFT", 356, -92)
			pv:SetSize(pvWidth, pvHeight)
			pv:SetClipsChildren(true)
			local pvBack = pv:CreateTexture(nil, "BACKGROUND", nil, -8)
			pvBack:SetAllPoints()
			pvBack:SetColorTexture(0, 0, 0, 1)

			-- Map tiles (drawn the first time the panel is shown)
			local pvCanvas = CreateFrame("Frame", nil, pv)
			pvCanvas:SetAllPoints()

			-- Icons (the arrow is drawn above the group icons, like the real map)
			local pvIcons = CreateFrame("Frame", nil, pv)
			pvIcons:SetAllPoints()
			pvIcons:SetFrameLevel(pvCanvas:GetFrameLevel() + 2)
			local pvArrow = pvIcons:CreateTexture(nil, "OVERLAY", nil, 2)
			pvArrow:SetAtlas("UI-WorldMapArrow")
			pvArrow:SetPoint("CENTER", pv, "CENTER")
			local pvGroup = {}
			local pvGroupInfo = { -- Offsets from the arrow (as a part of the preview size) and class colors
				{-0.26, 0.20, 0.78, 0.61, 0.43},	-- Warrior
				{ 0.24, 0.26, 0.25, 0.78, 0.92},	-- Mage
				{ 0.20, -0.28, 0.96, 0.55, 0.73},	-- Paladin
				{-0.22, -0.24, 1.00, 1.00, 1.00},	-- Priest
			}
			for i, info in ipairs(pvGroupInfo) do
				local t = pvIcons:CreateTexture(nil, "OVERLAY", nil, 1)
				t:SetTexture("Interface\\MINIMAP\\partyraidblipsv2")
				t:SetTexCoord(0.015625, 0.3125, 0.03125, 0.59375)
				t:SetVertexColor(info[3], info[4], info[5], 1)
				t:SetPoint("CENTER", pv, "CENTER", info[1] * pvWidth, info[2] * pvHeight)
				pvGroup[i] = t
			end

			-- Thin border round the preview
			local pvBorder = CreateFrame("Frame", nil, iconsPanel, "BackdropTemplate")
			pvBorder:SetPoint("TOPLEFT", pv, "TOPLEFT", -1, 1)
			pvBorder:SetPoint("BOTTOMRIGHT", pv, "BOTTOMRIGHT", 1, -1)
			pvBorder:SetBackdrop({edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 1})
			pvBorder:SetBackdropBorderColor(0.4, 0.4, 0.4, 1)
			pvBorder:HookScript("OnShow", LeaMapsLC.SetPixelBackdrop) -- (its border 1 screen pixel)
			pvBorder:SetFrameLevel(pvIcons:GetFrameLevel() + 1)

			-- Function to draw the map (Stormwind or Orgrimmar, cover fit)
			local pvDrawn
			local function DrawPreviewMap()
				if pvDrawn then return end
				local mapID = UnitFactionGroup("player") == "Horde" and 85 or 84
				local layers = C_Map.GetMapArtLayers(mapID)
				local layerInfo = layers and layers[1]
				local textures = layerInfo and C_Map.GetMapArtLayerTextures(mapID, 1)
				if not textures then return end
				pvDrawn = true
				local layerW, layerH = layerInfo.layerWidth, layerInfo.layerHeight
				local tileW, tileH = layerInfo.tileWidth, layerInfo.tileHeight
				local scale = math.max(pvWidth / layerW, pvHeight / layerH)
				local left, top = (pvWidth - layerW * scale) / 2, -(pvHeight - layerH * scale) / 2
				local cols = math.ceil(layerW / tileW)
				for i, fileID in ipairs(textures) do
					local col, row = (i - 1) % cols, math.floor((i - 1) / cols)
					local t = pvCanvas:CreateTexture(nil, "BACKGROUND", nil, 1)
					t:SetTexture(fileID, nil, nil, "TRILINEAR")
					t:SetSize(tileW * scale, tileH * scale)
					t:SetPoint("TOPLEFT", pvCanvas, "TOPLEFT", left + col * tileW * scale, top - row * tileH * scale)
				end
			end
			iconsPanel:HookScript("OnShow", DrawPreviewMap)

			-- Function to set the preview icon sizes
			local function UpdatePreview()
				local arrow = baseArrow * LeaMapsLC["PlayerArrowPercent"] / 100
				pvArrow:SetSize(arrow, arrow)
				local group = baseGroup * LeaMapsLC["GroupIconPercent"] / 100
				for i, t in ipairs(pvGroup) do t:SetSize(group, group) end
			end

			-- Function to show the slider values as percentages and set the sizes (the sliders send a value change for every
			-- pointer move while dragging, so the sizes are only set again when a value has changed)
			local lastArrow, lastGroup
			local function SetSizes()
				LeaMapsCB["PlayerArrowPercent"].f:SetFormattedText("%.0f%%", LeaMapsLC["PlayerArrowPercent"])
				LeaMapsCB["GroupIconPercent"].f:SetFormattedText("%.0f%%", LeaMapsLC["GroupIconPercent"])
				if LeaMapsLC["PlayerArrowPercent"] == lastArrow and LeaMapsLC["GroupIconPercent"] == lastGroup then return end
				lastArrow, lastGroup = LeaMapsLC["PlayerArrowPercent"], LeaMapsLC["GroupIconPercent"]
				ApplySizes()
				UpdatePreview()
			end
			SetSizes() -- (sets the sizes and the slider values when the option is set up)
			LeaMapsCB["PlayerArrowPercent"]:HookScript("OnValueChanged", SetSizes)
			LeaMapsCB["GroupIconPercent"]:HookScript("OnValueChanged", SetSizes)

			-- Back to Main Menu button click
			iconsPanel.b:HookScript("OnClick", function()
				iconsPanel:Hide()
				LeaMapsLC["PageF"]:Show()
			end)

			-- Reset button click
			iconsPanel.r:HookScript("OnClick", function()
				LeaMapsLC["PlayerArrowPercent"], LeaMapsLC["GroupIconPercent"] = 100, 100
				SetSizes()
				iconsPanel:Hide(); iconsPanel:Show()
			end)

			-- Show configuration panel when configuration button is clicked
			LeaMapsCB["EnhancePlayerIconsBtn"]:HookScript("OnClick", function()
				if IsShiftKeyDown() and IsControlKeyDown() then
					-- Preset profile
					LeaMapsLC["PlayerArrowPercent"], LeaMapsLC["GroupIconPercent"] = 100, 100
					SetSizes()
					if iconsPanel:IsShown() then iconsPanel:Hide(); iconsPanel:Show(); end
				else
					iconsPanel:Show()
					LeaMapsLC["PageF"]:Hide()
				end
			end)

		end

		-- Set up the option at login if it's on and when the option is clicked (not if the option is locked)
		local function UpdatePlayerIcons()
			if LeaLockList["EnhancePlayerIcons"] then return end
			if LeaMapsLC["EnhancePlayerIcons"] == "On" and not SetPlayerIconsState and InCombatLockdown() then LeaMapsLC:AfterCombat(UpdatePlayerIcons) return end -- (set up after combat)
			if LeaMapsLC["EnhancePlayerIcons"] == "On" and not SetPlayerIconsState then
				SetupPlayerIcons() -- (this sets the sizes)
			elseif SetPlayerIconsState then
				SetPlayerIconsState()
			end
		end
		if LeaMapsLC["EnhancePlayerIcons"] == "On" then UpdatePlayerIcons() end
		LeaMapsCB["EnhancePlayerIcons"]:HookScript("OnClick", UpdatePlayerIcons)

		end

		----------------------------------------------------------------------
		-- Panel transparency and scale (the configuration panels are set when they are shown)
		----------------------------------------------------------------------

		do

			-- Function to set panel transparency (the background color, the textures stay as they are)
			local function SetPanelAlpha()
				LeaMapsLC["PageF"].t:SetAlpha(1 - LeaMapsLC["MapsPanelAlpha"])
				LeaMapsCB["MapsPanelAlpha"].f:SetFormattedText("%.0f%%", LeaMapsLC["MapsPanelAlpha"] * 100)
			end

			-- Set transparency on startup and when the slider is changed
			SetPanelAlpha()
			LeaMapsCB["MapsPanelAlpha"]:HookScript("OnValueChanged", SetPanelAlpha)

			-- Function to set panel scale (the panel goes back to the middle of the screen so it stays in view)
			local function SetPanelScale()
				LeaMapsLC["MainPanelA"], LeaMapsLC["MainPanelR"], LeaMapsLC["MainPanelX"], LeaMapsLC["MainPanelY"] = "CENTER", "CENTER", 0, 0
				if LeaMapsLC["PageF"]:IsShown() then
					LeaMapsLC["PageF"]:Hide()
					LeaMapsLC["PageF"]:Show()
				end
				LeaMapsLC["PageF"]:SetScale(LeaMapsLC["MapsPanelScale"])
				if LeaMapsLC["PageF"]:IsShown() then LeaMapsLC:SnapFrameToPixels(LeaMapsLC["PageF"]) end -- (on whole screen pixels at the new scale)
			end

			-- Set scale on startup and when the slider is released or scrolled (not while dragging, the panel would move)
			LeaMapsLC["PageF"]:SetScale(LeaMapsLC["MapsPanelScale"])
			LeaMapsCB["MapsPanelScale"]:HookScript("OnMouseUp", SetPanelScale)
			LeaMapsCB["MapsPanelScale"]:HookScript("OnMouseWheel", SetPanelScale)

			-- Show the slider value as a percentage (on startup and when the slider is changed)
			local function SetScaleText()
				LeaMapsCB["MapsPanelScale"].f:SetFormattedText("%.0f%%", LeaMapsLC["MapsPanelScale"] * 100)
			end
			SetScaleText()
			LeaMapsCB["MapsPanelScale"]:HookScript("OnValueChanged", SetScaleText)

		end

		----------------------------------------------------------------------
		-- Final code
		----------------------------------------------------------------------

		-- Show first run message
		if not LeaMapsDB["FirstRunMessageSeen"] then
			C_Timer.After(1, function()
				LeaMapsLC:Print(L["Enter"] .. " |cff00ff00" .. "/ltm" .. "|r " .. L["or click the minimap button to open Leatrix Maps."])
				LeaMapsDB["FirstRunMessageSeen"] = true
			end)
		end

		-- Release memory
		LeaMapsLC.MainFunc = nil

	end

	----------------------------------------------------------------------
	-- L10: Functions
	----------------------------------------------------------------------

	-- Function to add textures to panels
	function LeaMapsLC:CreateBar(name, parent, width, height, anchor, r, g, b, alp, tex)
		local ft = parent:CreateTexture(nil, "BORDER")
		ft:SetTexture(tex)
		ft:SetSize(width, height)
		ft:SetPoint(anchor)
		ft:SetVertexColor(r ,g, b, alp)
		if name == "MainTexture" then
			ft:SetTexCoord(0.09, 1, 0, 1)
		end
	end

	-- Create a color picker of our own (Blizzard's color picker is not used).  entries is a list of colors, each
	-- {key = start of the setting names (saved as key .. "R", "G", "B" and "A", all 0 to 1), label = button text,
	-- def = {r, g, b, a}}.  Each color has a button showing it (click one to change it), a saturation and brightness
	-- square, a hue bar, an opacity bar and a hex box.  onChange is called whenever a color changes.  Returns the picker
	-- (picker:Refresh() shows the saved colors, picker:Reset() puts the defaults back and picker:SetEnabled(on) locks it).
	-- svY is optional and sets the height of the color square (in the second column) if it should not line up with the color buttons.
	function LeaMapsLC:CreateColorPicker(parent, x, y, entries, onChange, svY)
		local floor, max, min = math.floor, math.max, math.min
		local picker = {}
		local selected = 1 -- Color being changed
		local hue, sat, val = 0, 0, 0 -- Of the color being changed (kept so the hue isn't lost at grey or black)
		local svSize, opWidth = 140, 156
		local enabled = true
		local frames = {} -- Everything that's dimmed when the picker is locked

		-- Functions to change between hue, saturation and value and red, green and blue (all 0 to 1)
		local function HSVToRGB(h, s, v)
			local i = floor(h * 6)
			local f = h * 6 - i
			i = i % 6
			local p, q, r = v * (1 - s), v * (1 - f * s), v * (1 - (1 - f) * s)
			if i == 0 then return v, r, p elseif i == 1 then return q, v, p elseif i == 2 then return p, v, r
			elseif i == 3 then return p, q, v elseif i == 4 then return r, p, v else return v, p, q end
		end
		local function RGBToHSV(r, g, b)
			local high, low = max(r, g, b), min(r, g, b)
			local d = high - low
			local h = hue
			if d > 0 then
				if high == r then h = ((g - b) / d) % 6 elseif high == g then h = (b - r) / d + 2 else h = (r - g) / d + 4 end
				h = h / 6
			end
			return h, high > 0 and d / high or 0, high
		end

		-- Buttons to choose the color to change (each shows its color)
		local swatches = {}
		local Select, UpdatePicker
		for i = 1, #entries do
			local b = CreateFrame("Button", nil, parent)
			b:SetSize(170, 24)
			b:SetPoint("TOPLEFT", x, y - (i - 1) * 30)
			b.sel = b:CreateTexture(nil, "BACKGROUND")
			b.sel:SetAllPoints()
			b.sel:SetColorTexture(1, 0.82, 0, 0.15)
			b.hl = b:CreateTexture(nil, "HIGHLIGHT")
			b.hl:SetAllPoints()
			b.hl:SetColorTexture(1, 1, 1, 0.08)
			b.border = b:CreateTexture(nil, "BORDER")
			b.border:SetSize(20, 20)
			b.border:SetPoint("LEFT", 2, 0)
			b.border:SetColorTexture(0.7, 0.7, 0.7, 1)
			b.swatch = b:CreateTexture(nil, "ARTWORK")
			b.swatch:SetSize(16, 16)
			b.swatch:SetPoint("CENTER", b.border)
			b.text = b:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
			b.text:SetPoint("LEFT", b.border, "RIGHT", 8, 0)
			b.text:SetText(L[entries[i].label])
			b:SetScript("OnClick", function() Select(i) end)
			swatches[i] = b
			frames[#frames + 1] = b
		end

		-- Function to follow the pointer while the left button is held on a frame (gives 0 to 1 across and up, and nothing
		-- is done while the pointer stays still, as the colors are set again on everything that uses them)
		local function TrackPointer(frame, func)
			local lastX, lastY
			local function Update()
				local cx, cy = GetCursorPosition()
				local scale, left, bottom = frame:GetEffectiveScale(), frame:GetLeft(), frame:GetBottom()
				if not cx or not cy or not scale or not left or not bottom or scale <= 0 then return end
				local fx, fy = min(max((cx / scale - left) / frame:GetWidth(), 0), 1), min(max((cy / scale - bottom) / frame:GetHeight(), 0), 1)
				if fx == lastX and fy == lastY then return end
				lastX, lastY = fx, fy
				func(fx, fy)
			end
			frame:EnableMouse(true)
			frame:SetScript("OnMouseDown", function(self, button)
				if button ~= "LeftButton" or not enabled then return end
				lastX, lastY = nil, nil
				Update()
				self:SetScript("OnUpdate", Update) -- (only while the button is held)
			end)
			frame:SetScript("OnMouseUp", function(self) self:SetScript("OnUpdate", nil) end)
			frame:SetScript("OnHide", function(self) self:SetScript("OnUpdate", nil) end)
			frames[#frames + 1] = frame
		end

		-- Function to make a small marker (white with a dark edge, sized and placed with PlaceMarker)
		local function MakeMarker(frame, w, h)
			local edge = frame:CreateTexture(nil, "OVERLAY", nil, 1)
			edge:SetColorTexture(0, 0, 0, 1)
			local inner = frame:CreateTexture(nil, "OVERLAY", nil, 2)
			inner:SetPoint("CENTER", edge)
			inner:SetColorTexture(1, 1, 1, 1)
			return {edge = edge, inner = inner, w = w, h = h, frame = frame}
		end

		-- Function to place a marker with its centre mx, my from the bottom left of its frame. The marker is sized and placed
		-- in whole screen pixels, as a thin marker between pixels changes width and flickers while it's dragged.
		local px = 1 -- One screen pixel in the marker frame's units (set by PlaceMarker)
		local function Snap(v) return floor(v / px + 0.5) * px end
		local function PlaceMarker(mark, mx, my)
			local frame, edge, inner = mark.frame, mark.edge, mark.inner
			local scale, left, bottom = frame:GetEffectiveScale(), frame:GetLeft(), frame:GetBottom()
			px = 1
			if PixelUtil and PixelUtil.GetPixelToUIUnitFactor and scale and not (issecretvalue and issecretvalue(scale)) and scale > 0 then
				px = PixelUtil.GetPixelToUIUnitFactor() / scale
			end
			local w, h = max(Snap(mark.w), px), max(Snap(mark.h), px)
			inner:SetSize(w, h)
			edge:SetSize(w + 2 * px, h + 2 * px)
			edge:ClearAllPoints()
			if left and bottom then
				-- The bottom left corner on a screen pixel (so both edges are too)
				edge:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", Snap(left + mx - w / 2) - px - left, Snap(bottom + my - h / 2) - px - bottom)
			else
				edge:SetPoint("CENTER", frame, "BOTTOMLEFT", mx, my) -- (the frame isn't placed yet, it's placed again when it's shown)
			end
		end

		-- Saturation (across) and value (up) square, in the hue being changed
		local svFrame = CreateFrame("Frame", nil, parent)
		svFrame:SetSize(svSize, svSize)
		svFrame:SetPoint("TOPLEFT", x + 340, svY or y) -- (In the second column of the configuration panel when x is 16)
		svFrame.base = svFrame:CreateTexture(nil, "BACKGROUND")
		svFrame.base:SetAllPoints()
		svFrame.base:SetColorTexture(1, 0, 0, 1)
		local svWhite = svFrame:CreateTexture(nil, "BORDER")
		svWhite:SetAllPoints()
		svWhite:SetColorTexture(1, 1, 1, 1)
		svWhite:SetGradient("HORIZONTAL", CreateColor(1, 1, 1, 1), CreateColor(1, 1, 1, 0))
		local svBlack = svFrame:CreateTexture(nil, "ARTWORK")
		svBlack:SetAllPoints()
		svBlack:SetColorTexture(1, 1, 1, 1)
		svBlack:SetGradient("VERTICAL", CreateColor(0, 0, 0, 1), CreateColor(0, 0, 0, 0))
		local svMark = MakeMarker(svFrame, 6, 6)

		-- Hue bar (red at the top, through the rainbow, back to red at the bottom)
		local hueFrame = CreateFrame("Frame", nil, parent)
		hueFrame:SetSize(18, svSize)
		hueFrame:SetPoint("TOPLEFT", svFrame, "TOPRIGHT", 12, 0)
		for i = 0, 5 do
			local seg = hueFrame:CreateTexture(nil, "ARTWORK")
			seg:SetSize(18, svSize / 6)
			seg:SetPoint("TOP", 0, -i * svSize / 6)
			seg:SetColorTexture(1, 1, 1, 1)
			local tr, tg, tb = HSVToRGB(i / 6, 1, 1)
			local br, bg, bb = HSVToRGB((i + 1) / 6, 1, 1)
			seg:SetGradient("VERTICAL", CreateColor(br, bg, bb, 1), CreateColor(tr, tg, tb, 1))
		end
		local hueMark = MakeMarker(hueFrame, 22, 2)

		-- Opacity bar (see-through on the left, solid on the right)
		local opText = parent:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
		opText:SetPoint("TOPLEFT", svFrame, "BOTTOMLEFT", 0, -10)
		opText:SetText(L["Opacity"])
		frames[#frames + 1] = opText
		local opFrame = CreateFrame("Frame", nil, parent)
		opFrame:SetSize(opWidth, 14)
		opFrame:SetPoint("TOPLEFT", opText, "BOTTOMLEFT", 0, -4)
		opFrame.back = opFrame:CreateTexture(nil, "BACKGROUND")
		opFrame.back:SetAllPoints()
		opFrame.back:SetColorTexture(0.25, 0.25, 0.25, 1)
		local opGrad = opFrame:CreateTexture(nil, "ARTWORK")
		opGrad:SetAllPoints()
		opGrad:SetColorTexture(1, 1, 1, 1)
		local opMark = MakeMarker(opFrame, 2, 18)

		-- Hex box (such as FFBF19), below the color buttons
		local hexText = parent:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
		hexText:SetPoint("TOPLEFT", x, y - #entries * 30 - 18)
		hexText:SetText(L["Hex"])
		frames[#frames + 1] = hexText
		local hexBox = CreateFrame("EditBox", nil, parent, "InputBoxTemplate")
		hexBox:SetSize(70, 20)
		hexBox:SetPoint("LEFT", hexText, "RIGHT", 12, 0)
		hexBox:SetAutoFocus(false)
		hexBox:SetMaxLetters(6)
		frames[#frames + 1] = hexBox

		-- Function to show the color being changed
		function UpdatePicker()
			local k = entries[selected].key
			local r, g, b, a = LeaMapsLC[k .. "R"], LeaMapsLC[k .. "G"], LeaMapsLC[k .. "B"], LeaMapsLC[k .. "A"]
			svFrame.base:SetColorTexture(HSVToRGB(hue, 1, 1))
			PlaceMarker(svMark, sat * svSize, val * svSize)
			PlaceMarker(hueMark, 9, (1 - hue) * svSize)
			opGrad:SetGradient("HORIZONTAL", CreateColor(r, g, b, 0), CreateColor(r, g, b, 1))
			PlaceMarker(opMark, a * opWidth, 7)
			for i = 1, #entries do
				local ek = entries[i].key
				swatches[i].swatch:SetColorTexture(LeaMapsLC[ek .. "R"], LeaMapsLC[ek .. "G"], LeaMapsLC[ek .. "B"], 1)
				swatches[i].sel:SetShown(i == selected and #entries > 1)
			end
			if not hexBox:HasFocus() then
				hexBox:SetText(string.format("%02X%02X%02X", floor(r * 255 + 0.5), floor(g * 255 + 0.5), floor(b * 255 + 0.5)))
			end
		end

		-- Function to choose the color to change
		function Select(i)
			selected = i
			local k = entries[i].key
			hue, sat, val = RGBToHSV(LeaMapsLC[k .. "R"], LeaMapsLC[k .. "G"], LeaMapsLC[k .. "B"])
			UpdatePicker()
		end

		-- Function to save the color being changed from its hue, saturation and value
		local function StoreColor()
			local k = entries[selected].key
			LeaMapsLC[k .. "R"], LeaMapsLC[k .. "G"], LeaMapsLC[k .. "B"] = HSVToRGB(hue, sat, val)
			if onChange then onChange() end
			UpdatePicker()
		end

		TrackPointer(svFrame, function(px, py) sat, val = px, py; StoreColor() end)
		TrackPointer(hueFrame, function(px, py) hue = min(1 - py, 0.9999); StoreColor() end)
		TrackPointer(opFrame, function(px)
			LeaMapsLC[entries[selected].key .. "A"] = floor(px * 100 + 0.5) / 100
			if onChange then onChange() end
			UpdatePicker()
		end)

		-- Typing a hex color (applied with Enter)
		hexBox:SetScript("OnEnterPressed", function(self)
			local text = string.trim(self:GetText() or ""):gsub("^#", "")
			if text:match("^%x%x%x%x%x%x$") then
				local r, g, b = tonumber(text:sub(1, 2), 16) / 255, tonumber(text:sub(3, 4), 16) / 255, tonumber(text:sub(5, 6), 16) / 255
				local k = entries[selected].key
				LeaMapsLC[k .. "R"], LeaMapsLC[k .. "G"], LeaMapsLC[k .. "B"] = r, g, b
				hue, sat, val = RGBToHSV(r, g, b)
				if onChange then onChange() end
			end
			self:ClearFocus()
			UpdatePicker()
		end)
		hexBox:SetScript("OnEscapePressed", function(self) self:ClearFocus(); UpdatePicker() end)
		hexBox:SetScript("OnEditFocusLost", function() UpdatePicker() end)

		function picker:Refresh()
			Select(selected)
		end
		function picker:Reset()
			for i = 1, #entries do
				local e = entries[i]
				LeaMapsLC[e.key .. "R"], LeaMapsLC[e.key .. "G"], LeaMapsLC[e.key .. "B"], LeaMapsLC[e.key .. "A"] = e.def[1], e.def[2], e.def[3], e.def[4]
			end
			if onChange then onChange() end
			Select(selected)
		end
		function picker:SetEnabled(on)
			enabled = on and true or false
			for i = 1, #frames do
				frames[i]:SetAlpha(enabled and 1 or 0.3)
				if frames[i].SetEnabled then frames[i]:SetEnabled(enabled) end
			end
			svFrame:SetAlpha(enabled and 1 or 0.3)
			hueFrame:SetAlpha(enabled and 1 or 0.3)
			opFrame:SetAlpha(enabled and 1 or 0.3)
			if not enabled then hexBox:ClearFocus() end
		end

		parent:HookScript("OnShow", function() Select(selected) end)
		Select(1)
		return picker
	end

	-- Frame to close the configuration panels when combat starts (the event is only registered while a panel is showing,
	-- and it fires as combat starts, before the combat lockdown, so a panel is never open in combat)
	local panelCombatFrame = CreateFrame("Frame")
	panelCombatFrame:SetScript("OnEvent", function()
		local closed
		for i, panel in ipairs(LeaConfigList) do
			if panel:IsShown() then panel:Hide(); closed = true end
		end
		if closed then LeaMapsLC["PageF"]:Show() end
	end)

	-- Function to add a faint 1 pixel edge around a panel (the same as the options tooltip, used by the main panel and the
	-- configuration panels; add it after the panel's OnShow script is set, as setting a script removes its hooks)
	function LeaMapsLC:AddPanelEdge(frame)
		frame.edges = {}
		local function Edge(p1, p2, horizontal)
			local t = frame:CreateTexture(nil, "ARTWORK", nil, 1)
			t:SetColorTexture(1, 1, 1, 0.12)
			t:SetPoint(p1)
			t:SetPoint(p2)
			t.horizontal = horizontal
			table.insert(frame.edges, t)
		end
		Edge("TOPLEFT", "TOPRIGHT", true)
		Edge("BOTTOMLEFT", "BOTTOMRIGHT", true)
		Edge("TOPLEFT", "BOTTOMLEFT")
		Edge("TOPRIGHT", "BOTTOMRIGHT")
		-- Size them in whole screen pixels now, when the panel is shown and when its scale changes
		local function Size() LeaMapsLC:SizeEdges(frame) end
		Size()
		frame:HookScript("OnShow", Size)
		hooksecurefunc(frame, "SetScale", Size)
	end

	-- Function to put a frame on whole screen pixels, its size and its place (a frame's one pixel edges are only drawn sharp if the frame
	-- is on whole pixels, and panels can be dragged anywhere; the frame keeps its anchor and moves less than a pixel, and its size is
	-- worked out from its size the first time, so it doesn't creep when the scale changes)
	function LeaMapsLC:SnapFrameToPixels(frame)
		if not PixelUtil then return end
		-- (sizes and places can be secret, such as for frames on the map in combat, then it's left as it is)
		local scale = frame:GetEffectiveScale()
		if not scale or (issecretvalue and issecretvalue(scale)) or scale <= 0 then return end
		local onePixel = PixelUtil.GetPixelToUIUnitFactor() / scale
		local function ToPixel(value) return math.floor(value / onePixel + 0.5) * onePixel end
		if not frame.unsnappedWidth then
			local width, height = frame:GetWidth(), frame:GetHeight()
			if issecretvalue and (issecretvalue(width) or issecretvalue(height)) then return end
			frame.unsnappedWidth, frame.unsnappedHeight = width, height
		end
		frame:SetSize(ToPixel(frame.unsnappedWidth), ToPixel(frame.unsnappedHeight))
		local left, top = frame:GetLeft(), frame:GetTop()
		if not left or not top or (issecretvalue and (issecretvalue(left) or issecretvalue(top))) or frame:GetNumPoints() ~= 1 then return end
		local point, relativeTo, relativePoint, x, y = frame:GetPoint(1)
		frame:SetPoint(point, relativeTo, relativePoint, x + ToPixel(left) - left, y + ToPixel(top) - top)
	end

	-- Create a configuration panel
	function LeaMapsLC:CreatePanel(title, globref)

		-- Create the panel
		local Side = CreateFrame("Frame", LeaMapsLC:CreateRandomName(), UIParent)

		-- Make it a system frame
		table.insert(UISpecialFrames, Side:GetName())

		-- Store it in the configuration panel table
		table.insert(LeaConfigList, Side)

		-- Set frame parameters
		Side:Hide()
		Side:SetSize(570, 370)
		Side:SetClampedToScreen(true)
		Side:SetFrameStrata("FULLSCREEN_DIALOG")
		Side:SetFrameLevel(20)

		-- Set the background color
		Side.t = Side:CreateTexture(nil, "BACKGROUND")
		Side.t:SetAllPoints()
		Side.t:SetColorTexture(0.05, 0.05, 0.05, 0.9)

		-- Add a close Button (LeaMapsLC: Custom template)
		Side.c = LeaMapsLC:CreateCloseButton(Side, 30, 30, "TOPRIGHT", 0, 0)
		Side.c:SetScript("OnClick", function() Side:Hide() end)

		-- Add reset, help and back buttons
		Side.r = LeaMapsLC:CreateButton("ResetButton", Side, "Reset", "BOTTOMLEFT", 16, 53, 25, "Click to reset the settings on this page.")
		Side.b = LeaMapsLC:CreateButton("BackButton", Side, "Back to Main Menu", "BOTTOMRIGHT", -16, 53, 25, "Click to return to the main menu.")

		-- Add a reload button and synchronise it with the main panel reload button
		local reloadb = LeaMapsLC:CreateButton("ConfigReload", Side, "Reload", "BOTTOMRIGHT", -16, 10, 25, LeaMapsCB["ReloadUIButton"].tiptext)
		LeaMapsLC:LockItem(reloadb, true)
		reloadb:SetScript("OnClick", ReloadUI)

		reloadb.f = reloadb:CreateFontString(nil, 'ARTWORK', 'GameFontNormalSmall')
		reloadb.f:SetHeight(32)
		reloadb.f:SetPoint('RIGHT', reloadb, 'LEFT', -10, 0)
		reloadb.f:SetText(LeaMapsCB["ReloadUIButton"].f:GetText())
		reloadb.f:Hide()

		LeaMapsCB["ReloadUIButton"]:HookScript("OnEnable", function()
			LeaMapsLC:LockItem(reloadb, false)
			reloadb.f:Show()
		end)

		LeaMapsCB["ReloadUIButton"]:HookScript("OnDisable", function()
			LeaMapsLC:LockItem(reloadb, true)
			reloadb.f:Hide()
		end)

		-- Set textures
		LeaMapsLC:CreateBar("FootTexture", Side, 570, 48, "BOTTOM", 0.5, 0.5, 0.5, 1.0, "Interface\\ACHIEVEMENTFRAME\\UI-GuildAchievement-Parchment-Horizontal-Desaturated.png")
		LeaMapsLC:CreateBar("MainTexture", Side, 570, 323, "TOPRIGHT", 0.7, 0.7, 0.7, 0.7,  "Interface\\ACHIEVEMENTFRAME\\UI-GuildAchievement-Parchment-Horizontal-Desaturated.png")

		-- Allow movement
		Side:EnableMouse(true)
		Side:SetMovable(true)
		Side:RegisterForDrag("LeftButton")
		Side:SetScript("OnDragStart", Side.StartMoving)
		Side:SetScript("OnDragStop", function ()
			Side:StopMovingOrSizing()
			LeaMapsLC:SnapFrameToPixels(Side) -- (the panel on whole screen pixels, so its edges are sharp; its place is saved below)
			Side:SetUserPlaced(false)
			-- Save panel position
			LeaMapsLC["MainPanelA"], void, LeaMapsLC["MainPanelR"], LeaMapsLC["MainPanelX"], LeaMapsLC["MainPanelY"] = Side:GetPoint()
		end)

		-- Set panel attributes when shown
		Side:SetScript("OnShow", function()
			Side:ClearAllPoints()
			Side:SetPoint(LeaMapsLC["MainPanelA"], UIParent, LeaMapsLC["MainPanelR"], LeaMapsLC["MainPanelX"], LeaMapsLC["MainPanelY"])
			Side:SetScale(LeaMapsLC["MapsPanelScale"])
			Side.t:SetAlpha(1 - LeaMapsLC["MapsPanelAlpha"])
			LeaMapsLC:SnapFrameToPixels(Side) -- (the panel on whole screen pixels, so its edges are sharp)
		end)

		-- Edge
		LeaMapsLC:AddPanelEdge(Side)

		-- Watch for combat while the panel is showing (stop watching when no panel is showing)
		Side:HookScript("OnShow", function()
			panelCombatFrame:RegisterEvent("PLAYER_REGEN_DISABLED")
		end)
		Side:HookScript("OnHide", function()
			for i, panel in ipairs(LeaConfigList) do
				if panel:IsShown() then return end
			end
			panelCombatFrame:UnregisterEvent("PLAYER_REGEN_DISABLED")
		end)

		-- Add title
		Side.f = Side:CreateFontString(nil, 'ARTWORK', 'GameFontNormalLarge')
		Side.f:SetPoint('TOPLEFT', 16, -16)
		Side.f:SetText(L[title])

		-- Add description
		Side.v = Side:CreateFontString(nil, 'ARTWORK', 'GameFontHighlightSmall')
		Side.v:SetHeight(32)
		Side.v:SetPoint('TOPLEFT', Side.f, 'BOTTOMLEFT', 0, -8)
		Side.v:SetPoint('RIGHT', Side, -32, 0)
		Side.v:SetJustifyH('LEFT'); Side.v:SetJustifyV('TOP')
		Side.v:SetText(L["Configuration Panel"])

		-- Prevent options panel from showing while side panel is showing
		LeaMapsLC["PageF"]:HookScript("OnShow", function()
			if Side:IsShown() then LeaMapsLC["PageF"]:Hide(); end
		end)

		-- Return the frame
		return Side

	end

	-- Hide configuration panels
	function LeaMapsLC:HideConfigPanels()
		for k, v in pairs(LeaConfigList) do
			v:Hide()
		end
	end

	-- Create a close button without using a template
	function LeaMapsLC:CreateCloseButton(parent, w, h, anchor, x, y)
		local btn = CreateFrame("BUTTON", nil, parent)
		btn:SetSize(w, h)
		btn:SetPoint(anchor, x, y)
		btn:SetNormalTexture("Interface\\Buttons\\UI-Panel-MinimizeButton-Up")
		btn:SetHighlightTexture("Interface\\Buttons\\UI-Panel-MinimizeButton-Highlight")
		btn:SetPushedTexture("Interface\\Buttons\\UI-Panel-MinimizeButton-Down")
		btn:SetDisabledTexture("Interface\\Buttons\\UI-Panel-MinimizeButton-Disabled")
		return btn
	end

	-- Find out if Leatrix Maps is showing (main panel or config panel)
	function LeaMapsLC:IsMapsShowing()
		if LeaMapsLC["PageF"]:IsShown() then return true end
		for k, v in pairs(LeaConfigList) do
			if v:IsShown() then
				return true
			end
		end
	end

	-- Load a string variable or set it to default if it's not set to "On" or "Off"
	function LeaMapsLC:LoadVarChk(var, def)
		if LeaMapsDB[var] and type(LeaMapsDB[var]) == "string" and LeaMapsDB[var] == "On" or LeaMapsDB[var] == "Off" then
			LeaMapsLC[var] = LeaMapsDB[var]
		else
			LeaMapsLC[var] = def
			LeaMapsDB[var] = def
		end
	end

	-- Load a numeric variable and set it to default if it's not within a given range
	function LeaMapsLC:LoadVarNum(var, def, valmin, valmax)
		if LeaMapsDB[var] and type(LeaMapsDB[var]) == "number" and LeaMapsDB[var] >= valmin and LeaMapsDB[var] <= valmax then
			LeaMapsLC[var] = LeaMapsDB[var]
		else
			LeaMapsLC[var] = def
			LeaMapsDB[var] = def
		end
	end

	-- Load an anchor point variable and set it to default if the anchor point is invalid
	function LeaMapsLC:LoadVarAnc(var, def)
		if LeaMapsDB[var] and type(LeaMapsDB[var]) == "string" and LeaMapsDB[var] == "CENTER" or LeaMapsDB[var] == "TOP" or LeaMapsDB[var] == "BOTTOM" or LeaMapsDB[var] == "LEFT" or LeaMapsDB[var] == "RIGHT" or LeaMapsDB[var] == "TOPLEFT" or LeaMapsDB[var] == "TOPRIGHT" or LeaMapsDB[var] == "BOTTOMLEFT" or LeaMapsDB[var] == "BOTTOMRIGHT" then
			LeaMapsLC[var] = LeaMapsDB[var]
		else
			LeaMapsLC[var] = def
			LeaMapsDB[var] = def
		end
	end

	-- Options tooltip, styled to match the Leatrix Maps panel (the addon's own frame, so the game's tooltip is never
	-- changed): a dark panel with a faint edge, the option name in gold, a faint line, the description,
	-- and any notes (such as Requires UI reload) underneath in grey. Its scale isn't set here, so the tooltip scale setting
	-- in Leatrix Plus can set it. A control sets tiptitle (the name), tiptext (the description) and tipnotes (a list of
	-- notes, a note can have its own colour code). While a control is locked, the reason (tiplock) is the last note. A
	-- control can set tipsource to show another control's tooltip instead.
	local optTip = CreateFrame("Frame", "LeaMapsOptionsTooltip", UIParent) -- (named so Leatrix Plus can scale it with its tooltip scale)
	optTip:SetFrameStrata("TOOLTIP")
	optTip:SetClampedToScreen(true)
	optTip:Hide()
	LeaMapsLC.OptionsTooltip = optTip

	do
		-- Background and border (1 pixel lines around the edge)
		local bg = optTip:CreateTexture(nil, "BACKGROUND")
		bg:SetAllPoints()
		bg:SetColorTexture(0.05, 0.05, 0.05, 0.95)

		-- Faint parchment over the background (the same texture as the panel, cropped to the tooltip's size in
		-- ShowOptionsTip so the grain is the same size as on the panel)
		optTip.parchment = optTip:CreateTexture(nil, "BACKGROUND", nil, 1)
		optTip.parchment:SetTexture("Interface\\ACHIEVEMENTFRAME\\UI-GuildAchievement-Parchment-Horizontal-Desaturated.png")
		optTip.parchment:SetPoint("TOPLEFT", 1, -1)
		optTip.parchment:SetPoint("BOTTOMRIGHT", -1, 1)
		optTip.parchment:SetVertexColor(0.7, 0.7, 0.7, 0.5)
		optTip.edges = {}
		local function Edge(p1, p2, horizontal)
			local t = optTip:CreateTexture(nil, "BORDER")
			t:SetColorTexture(1, 1, 1, 0.12)
			t:SetPoint(p1)
			t:SetPoint(p2)
			t.horizontal = horizontal
			table.insert(optTip.edges, t)
		end
		Edge("TOPLEFT", "TOPRIGHT", true)
		Edge("BOTTOMLEFT", "BOTTOMRIGHT", true)
		Edge("TOPLEFT", "BOTTOMLEFT")
		Edge("TOPRIGHT", "BOTTOMRIGHT")

		-- Text and dividing lines
		optTip.title = optTip:CreateFontString(nil, "ARTWORK", "GameFontNormal")
		optTip.titleLine = optTip:CreateTexture(nil, "ARTWORK")
		optTip.titleLine:SetColorTexture(1, 0.82, 0, 0.2)
		optTip.titleLine:SetHeight(1)
		optTip.body = optTip:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
		optTip.body:SetTextColor(0.9, 0.9, 0.9)
		optTip.notesLine = optTip:CreateTexture(nil, "ARTWORK")
		optTip.notesLine:SetColorTexture(1, 1, 1, 0.08)
		optTip.notesLine:SetHeight(1)
		optTip.notes = optTip:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
		optTip.notes:SetTextColor(0.6, 0.6, 0.6)
		for void, fs in ipairs({optTip.title, optTip.body, optTip.notes}) do
			fs:SetJustifyH("LEFT")
			fs:SetJustifyV("TOP")
			fs:SetSpacing(2)
		end
	end

	-- Function to check whether the options tooltip is showing for a control
	function optTip:IsOwned(owner)
		return self:IsShown() and self.owner == owner
	end

	-- Function to hide the options tooltip (used when the pointer leaves a control)
	function LeaMapsLC.HideTip()
		optTip.owner = nil
		optTip:Hide()
	end

	-- Function to hide the options tooltip when the control it's showing for is hidden (such as when a panel is closed
	-- with Escape while the pointer is over a control); added to each control the first time it shows the tooltip
	local tipHooked = {}
	local function TipOwnerHidden(self)
		if optTip.owner == self then LeaMapsLC.HideTip() end
	end

	-- Functions to lay out the tooltip from the top down (y is the next free position, width is the text width)
	local tipY, tipWidth = 0, 0
	local function TipText(fs, text)
		fs:ClearAllPoints()
		if not text then fs:Hide() return end
		fs:SetWidth(tipWidth)
		fs:SetPoint("TOPLEFT", 10, tipY)
		fs:Show()
		tipY = tipY - fs:GetStringHeight()
	end
	local function TipLine(tex, show, gapAbove, gapBelow)
		tex:ClearAllPoints()
		if not show then tex:Hide() return end
		tipY = tipY - gapAbove
		tex:SetPoint("TOPLEFT", 10, tipY)
		tex:SetPoint("TOPRIGHT", -10, tipY)
		tex:Show()
		tipY = tipY - 1 - gapBelow
	end

	-- Function to measure the unwrapped width of a text (0 if there's no text)
	local function TipMeasure(fs, text)
		fs:SetWidth(0)
		fs:SetText(text or "")
		return text and fs:GetUnboundedStringWidth() or 0
	end

	-- Function to size a frame's 1 pixel edges in whole screen pixels, so they look the same on the panels and the tooltip
	-- whatever their scale (used by the tooltip and the panels, see AddPanelEdge)
	-- Function to set a frame's backdrop border to 1 screen pixel (for thin borders made with a backdrop of our own; the
	-- frame's scale can be secret, then it's left as it is and done the next time)
	function LeaMapsLC.SetPixelBackdrop(frame)
		local info = frame.backdropInfo
		if not info or not PixelUtil then return end
		local scale = frame:GetEffectiveScale()
		if not scale or (issecretvalue and issecretvalue(scale)) or scale <= 0 then return end
		local px = PixelUtil.GetPixelToUIUnitFactor() / scale -- (exactly 1 screen pixel)
		if info.edgeSize == px then return end
		-- (the backdrop is set again with the new edge size and its colors are put back)
		local r, g, b, a = frame:GetBackdropColor()
		local br, bg, bb, ba = frame:GetBackdropBorderColor()
		local newInfo = {}
		for k, v in pairs(info) do newInfo[k] = v end
		newInfo.edgeSize = px
		frame:SetBackdrop(newInfo)
		if r then frame:SetBackdropColor(r, g, b, a) end
		if br then frame:SetBackdropBorderColor(br, bg, bb, ba) end
	end

	function LeaMapsLC:SizeEdges(frame)
		local px = 1
		local scale = frame:GetEffectiveScale()
		if PixelUtil and PixelUtil.GetPixelToUIUnitFactor and scale and scale > 0 then
			px = PixelUtil.GetPixelToUIUnitFactor() / scale -- (one screen pixel in the frame's units)
		end
		for i, t in ipairs(frame.edges) do
			if t.horizontal then t:SetHeight(px) else t:SetWidth(px) end
		end
		return px
	end

	-- Function to show the options tooltip for a control next to a frame
	local function ShowOptionsTip(owner, parent)
		local src = owner.tipsource or owner -- (a search result shows the tooltip of the setting it points to)
		local title = src.tiptitle ~= "" and src.tiptitle or nil
		local body = src.tiptext ~= "" and src.tiptext or nil
		if body then body = body:gsub("|c[fF][fF][fF][fF][fF][fF][fF][fF]", "|cffffd100") end -- (white highlights in gold, so they stand out)
		local notes = src.tipnotes and #src.tipnotes > 0 and table.concat(src.tipnotes, "|n") or nil -- (one block)
		if src.tiplock then
			-- Why the item is locked (in orange, last)
			local lockNote = "|cffff9933" .. src.tiplock .. "|r"
			notes = notes and (notes .. "|n" .. lockNote) or lockNote
		end
		if not (title or body or notes) then LeaMapsLC.HideTip() return end

		-- Width (as wide as the longest unwrapped text, up to 270)
		tipWidth = math.min(math.ceil(math.max(TipMeasure(optTip.title, title), TipMeasure(optTip.body, body), TipMeasure(optTip.notes, notes))), 270)

		-- Layout (10 padding)
		tipY = -10
		TipText(optTip.title, title)
		TipLine(optTip.titleLine, title and (body or notes), 6, 6)
		TipText(optTip.body, body)
		TipLine(optTip.notesLine, notes and (title or body), 8, 7)
		TipText(optTip.notes, notes)
		optTip:SetSize(tipWidth + 20, -tipY + 10)
		optTip.parchment:SetTexCoord(0, math.min((tipWidth + 18) / 440, 1), 0, math.min((-tipY + 8) / 323, 1)) -- (440 by 323 is the panel's)

		-- Position beside the panel (left if there isn't room on the right for the widest tooltip, so every tooltip for the
		-- panel shows on the same side whatever its width)
		optTip:ClearAllPoints()
		local gap = (UIParent:GetRight() * UIParent:GetEffectiveScale()) - (parent:GetRight() * parent:GetEffectiveScale())
		if gap < (270 + 24) * optTip:GetEffectiveScale() then
			optTip:SetPoint("TOPRIGHT", parent, "TOPLEFT", -4, 0)
		else
			optTip:SetPoint("TOPLEFT", parent, "TOPRIGHT", 4, 0)
		end

		-- Show it
		if not tipHooked[owner] then
			tipHooked[owner] = true
			owner:HookScript("OnHide", TipOwnerHidden)
		end
		local px = LeaMapsLC:SizeEdges(optTip) -- (its scale can change with the tooltip scale setting in Leatrix Plus)
		optTip.titleLine:SetHeight(px) -- (the dividing lines are 1 screen pixel too)
		optTip.notesLine:SetHeight(px)
		optTip.owner = owner
		optTip:Show()
	end

	-- Show tooltips for checkboxes and other controls (panel is optional, the tooltip is placed next to it)
	function LeaMapsLC:TipSee(panel)
		ShowOptionsTip(self, type(panel) == "table" and panel or self:GetParent())
	end

	-- Show tooltips for configuration buttons and dropdown menus
	function LeaMapsLC:ShowTooltip()
		ShowOptionsTip(self, LeaMapsLC["PageF"])
	end

	-- Print text
	function LeaMapsLC:Print(text)
		DEFAULT_CHAT_FRAME:AddMessage(L[text], 1.0, 0.85, 0.0)
	end

	-- Lock and unlock an item
	-- (reason is optional, it's shown at the bottom of the item's tooltip while the item is locked)
	function LeaMapsLC:LockItem(item, lock, reason)
		item.tiplock = lock and reason or nil
		if item.SetMotionScriptsWhileDisabled then item:SetMotionScriptsWhileDisabled(true) end -- (so the tooltip still shows while it's locked)
		if lock then
			item:Disable()
			item:SetAlpha(0.3)
		else
			item:Enable()
			item:SetAlpha(1.0)
		end
	end

	----------------------------------------------------------------------
	-- Map frame protection
	----------------------------------------------------------------------

	-- Another addon can make the map frame protected (such as by giving it a secure child frame) and protected frames
	-- cannot be moved or scaled during combat. Actions that move or scale the map frame are not done while it cannot be
	-- changed and the controls for them are locked until it can be changed again.

	local mapLockFuncs = {}

	-- Function to check if the map frame can be moved or scaled
	function LeaMapsLC:CanChangeMap()
		return not InCombatLockdown() or not WorldMapFrame:IsProtected()
	end

	-- Function to lock or unlock controls that move or scale the map frame
	local function SetMapLocks(lock)
		for i = 1, #mapLockFuncs do
			mapLockFuncs[i](lock)
		end
	end

	-- Function to add a function that locks or unlocks controls (it's run now and when combat starts or ends)
	function LeaMapsLC:AddMapLock(func)
		table.insert(mapLockFuncs, func)
		func(not LeaMapsLC:CanChangeMap())
	end

	-- Function to run a function when combat ends (used when an option that doesn't need a reload is first turned on in
	-- combat, as its setup hooks and creates frames on the map, and another addon can make map frames protected; the
	-- event frame is only created the first time it's needed, and each function is run once however often it's added,
	-- in the order the functions were first added)
	local afterCombatFuncs, afterCombatList, afterCombatFrame = {}, {}
	function LeaMapsLC:AfterCombat(func)
		if afterCombatFuncs[func] then return end
		afterCombatFuncs[func] = true
		table.insert(afterCombatList, func)
		if not afterCombatFrame then
			afterCombatFrame = CreateFrame("Frame")
			afterCombatFrame:SetScript("OnEvent", function(self)
				self:UnregisterEvent("PLAYER_REGEN_ENABLED")
				local list = afterCombatList
				afterCombatFuncs, afterCombatList = {}, {}
				for i = 1, #list do list[i]() end
			end)
		end
		afterCombatFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
	end

	-- Changes held back until combat ends (used by the options on the main panel that change a map straight away). The
	-- setting is saved as normal and the change to the map is made when combat ends. Like the reload check, each option's
	-- setting is compared with the setting the map was last changed to, so a change that's put back before combat ends is
	-- dropped. A message shows in the bottom-left corner of the panel while a change is held back, and another briefly
	-- when the changes are made. The event frame is only created the first time it's needed.
	local heldFuncs, heldOrder, appliedValue, combatNoted = {}, {}, {}, {}
	local heldFrame

	-- Function to make the held back changes when combat ends (in the order they were first made)
	local function RunHeldChanges()
		heldFrame:UnregisterEvent("PLAYER_REGEN_ENABLED")
		local order, funcs = heldOrder, heldFuncs
		heldOrder, heldFuncs = {}, {}
		local applied
		for i = 1, #order do
			local field = order[i]
			local list = funcs[field]
			if list then
				funcs[field] = nil -- (a field can be in the order more than once if it was put back and changed again)
				for j = 1, #list do list[j]() end
				appliedValue[field] = LeaMapsLC[field]
				applied = true
			end
		end
		if LeaMapsLC.HidePanelMessage then LeaMapsLC.HidePanelMessage(L["Changes will be applied when combat ends."]) end
		if applied and LeaMapsLC.ShowPanelMessage then LeaMapsLC.ShowPanelMessage(L["Changes applied."], 2) end
	end

	-- Function to make a function that changes a map for an option wait for combat to end when it's run in combat (field
	-- is the option's setting)
	function LeaMapsLC:OutOfCombat(func, field)
		-- Add a note to the option's tooltip (once)
		if not combatNoted[field] then
			combatNoted[field] = true
			local control = LeaMapsCB[field]
			if control then
				control.tipnotes = control.tipnotes or {}
				table.insert(control.tipnotes, L["Changes made in combat are applied when combat ends."])
			end
		end
		if appliedValue[field] == nil then
			appliedValue[field] = LeaMapsLC[field] -- (the setting the map has when the option is set up)
		end
		return function(...)
			if not InCombatLockdown() then
				func(...)
				appliedValue[field] = LeaMapsLC[field]
				return
			end
			if LeaMapsLC[field] == appliedValue[field] then
				-- The setting is back to what the map has, so drop the held back change (and the message if nothing else is held)
				if heldFuncs[field] then
					heldFuncs[field] = nil
					if not next(heldFuncs) then
						heldOrder = {}
						heldFrame:UnregisterEvent("PLAYER_REGEN_ENABLED")
						if LeaMapsLC.HidePanelMessage then LeaMapsLC.HidePanelMessage(L["Changes will be applied when combat ends."]) end
					end
				end
				return
			end
			-- Hold back the change
			local list = heldFuncs[field]
			if not list then
				list = {}
				heldFuncs[field] = list
				table.insert(heldOrder, field)
			end
			local found
			for i = 1, #list do
				if list[i] == func then found = true break end
			end
			if not found then table.insert(list, func) end
			if not heldFrame then
				heldFrame = CreateFrame("Frame")
				heldFrame:SetScript("OnEvent", RunHeldChanges)
			end
			heldFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
			if LeaMapsLC.ShowPanelMessage then LeaMapsLC.ShowPanelMessage(L["Changes will be applied when combat ends."]) end
		end
	end

	-- Set control locks when combat starts and ends
	local mapLockEvents = CreateFrame("Frame")
	mapLockEvents:RegisterEvent("PLAYER_REGEN_DISABLED")
	mapLockEvents:RegisterEvent("PLAYER_REGEN_ENABLED")
	mapLockEvents:SetScript("OnEvent", function(self, event)
		if #mapLockFuncs == 0 then return end
		if event == "PLAYER_REGEN_DISABLED" then
			-- Combat lockdown starts after this event so lock now if the map frame is protected and check again on the
			-- next frame (another addon may make the map frame protected during this event)
			if WorldMapFrame:IsProtected() then SetMapLocks(true) end
			C_Timer.After(0, function() SetMapLocks(not LeaMapsLC:CanChangeMap()) end)
		else
			SetMapLocks(not LeaMapsLC:CanChangeMap())
		end
	end)

	-- Function to set lock state for configuration buttons
	function LeaMapsLC:LockOption(option, item, reloadreq)
		if reloadreq then
			-- Option requires UI reload
			if LeaMapsLC[option] == "Off" then
				LeaMapsLC:LockItem(LeaMapsCB[item], true, L["Turn this option on to change its settings."])
			elseif LeaMapsLC[option] ~= LeaMapsDB[option] then
				LeaMapsLC:LockItem(LeaMapsCB[item], true, L["Reload the UI to change the settings for this option."])
			else
				LeaMapsLC:LockItem(LeaMapsCB[item], false)
			end

		else
			-- Option does not require UI reload
			if LeaMapsLC[option] == "Off" then
				LeaMapsLC:LockItem(LeaMapsCB[item], true, L["Turn this option on to change its settings."])
			else
				LeaMapsLC:LockItem(LeaMapsCB[item], false)
			end
		end
	end

	-- Set lock state for configuration buttons
	function LeaMapsLC:SetDim()
		LeaMapsLC:LockOption("SimpleMapFrame", "SimpleMapFrameBtn", true)		-- Use simple map frame
		LeaMapsLC:LockOption("ScaleWorldMap", "ScaleWorldMapBtn", false) 		-- Scale the map
		LeaMapsLC:LockOption("RevealMap", "RevTintBtn", false)					-- Show unexplored areas
		LeaMapsLC:LockOption("ShowCoords", "ShowCoordsBtn", false)				-- Show coordinates
		LeaMapsLC:LockOption("SetKeybindings", "SetKeybindingsBtn", false) -- Set keybindings
		LeaMapsLC:LockOption("ShowDiscoveryAreas", "ShowDiscoveryAreasBtn", false) 		-- Show discovery button
		LeaMapsLC:LockOption("EnhancePlayerIcons", "EnhancePlayerIconsBtn", false) 		-- Enhance player icons

		LeaMapsLC:LockOption("EnhanceBattleMap", "EnhanceBattleMapBtn", true)	-- Enhance battlefield map (needs a reload)
	end

	-- Create a standard button
	function LeaMapsLC:CreateButton(name, frame, label, anchor, x, y, height, tip)
		local mbtn = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
		LeaMapsCB[name] = mbtn
		mbtn:SetHeight(height)
		mbtn:SetPoint(anchor, x, y)
		mbtn:SetHitRectInsets(0, 0, 0, 0)
		mbtn:SetText(L[label])

		-- Create fontstring and set button width based on it
		mbtn.f = mbtn:CreateFontString(nil, 'ARTWORK', 'GameFontNormal')
		mbtn.f:SetText(L[label])
		mbtn:SetWidth(mbtn.f:GetStringWidth() + 20)

		-- Set maximum button width (no wider than the right column of the panel, 340 to 554, so long translations
		-- don't run into other controls; a longer label is cut short like the checkbox labels)
		local maxWidth = 214
		if mbtn:GetWidth() > maxWidth then
			mbtn:SetWidth(maxWidth)
			local fs = mbtn:GetFontString()
			fs:SetWidth(maxWidth - 20)
			fs:SetWordWrap(false)
		end

		-- Tooltip handler
		mbtn.tiptitle = L[label]
		mbtn.tiptext = L[tip]
		mbtn:SetScript("OnEnter", LeaMapsLC.TipSee)
		mbtn:SetScript("OnLeave", LeaMapsLC.HideTip)

		-- Set skinned button textures
		mbtn:SetNormalTexture("Interface\\AddOns\\Leatrix_Maps\\Leatrix_Maps.blp")
		mbtn:GetNormalTexture():SetTexCoord(0.5, 1, 0, 0.25)
		mbtn:SetHighlightTexture("Interface\\AddOns\\Leatrix_Maps\\Leatrix_Maps.blp")
		mbtn:GetHighlightTexture():SetTexCoord(0, 0.5, 0, 0.25)

		-- Hide the default textures
		mbtn:HookScript("OnShow", function() mbtn.Left:Hide(); mbtn.Middle:Hide(); mbtn.Right:Hide() end)
		mbtn:HookScript("OnEnable", function() mbtn.Left:Hide(); mbtn.Middle:Hide(); mbtn.Right:Hide() end)
		mbtn:HookScript("OnDisable", function() mbtn.Left:Hide(); mbtn.Middle:Hide(); mbtn.Right:Hide() end)
		mbtn:HookScript("OnMouseDown", function() mbtn.Left:Hide(); mbtn.Middle:Hide(); mbtn.Right:Hide() end)
		mbtn:HookScript("OnMouseUp", function() mbtn.Left:Hide(); mbtn.Middle:Hide(); mbtn.Right:Hide() end)

		return mbtn
	end

	-- Set reload button status
	function LeaMapsLC:ReloadCheck()
		if	(LeaMapsLC["SimpleMapFrame"] ~= LeaMapsDB["SimpleMapFrame"])			-- Simple map frame
		or	(LeaMapsLC["AddonLanguage"] ~= LeaMapsDB["AddonLanguage"])					-- Addon language
		or	(LeaMapsLC["EnhanceBattleMap"] ~= LeaMapsDB["EnhanceBattleMap"])		-- Enhance battlefield map
		then
			-- Enable the reload button
			LeaMapsLC:LockItem(LeaMapsCB["ReloadUIButton"], false)
			LeaMapsCB["ReloadUIButton"].f:Show()
		else
			-- Disable the reload button
			LeaMapsLC:LockItem(LeaMapsCB["ReloadUIButton"], true)
			LeaMapsCB["ReloadUIButton"].f:Hide()
		end
	end

	-- Create a subheading
	function LeaMapsLC:MakeTx(frame, title, x, y)
		local text = frame:CreateFontString(nil, 'ARTWORK', 'GameFontNormal')
		text:SetPoint("TOPLEFT", x, y)
		text:SetText(L[title])
		return text
	end

	-- Create text
	function LeaMapsLC:MakeWD(frame, title, x, y, width)
		local text = frame:CreateFontString(nil, 'ARTWORK', 'GameFontHighlight')
		text:SetPoint("TOPLEFT", x, y)
		text:SetJustifyH("LEFT")
		text:SetText(L[title])
		if width then text:SetWidth(width) end
		return text
	end

	-- Create a checkbox control
	function LeaMapsLC:MakeCB(parent, field, caption, x, y, reload, tip)

		-- Create the checkbox
		local Cbox = CreateFrame('CheckButton', nil, parent, "ChatConfigCheckButtonTemplate")
		LeaMapsCB[field] = Cbox
		Cbox:SetPoint("TOPLEFT",x, y)
		Cbox:SetScript("OnEnter", LeaMapsLC.TipSee)
		Cbox:SetScript("OnLeave", LeaMapsLC.HideTip)

		-- Add label and tooltip
		Cbox.tiptitle = L[caption]
		Cbox.f = Cbox:CreateFontString(nil, 'ARTWORK', 'GameFontHighlight')
		Cbox.f:SetPoint('LEFT', 24, 0)
		if reload then
			-- Checkbox requires UI reload
			Cbox.f:SetText(L[caption] .. "*")
			Cbox.tiptext = L[tip]
			Cbox.tipnotes = {L["Requires UI reload."]}
		else
			-- Checkbox does not require UI reload
			Cbox.f:SetText(L[caption])
			Cbox.tiptext = L[tip]
		end

		-- Set label parameters
		Cbox.f:SetJustifyH("LEFT")
		Cbox.f:SetWordWrap(false)

		-- Set maximum label width
		if parent:GetParent() == LeaMapsLC["PageF"] then
			-- Main panel checkbox labels (on the options pages, the same width as configuration panels as the pages have a single column, except
			-- the Settings page which has two columns)
			local maxWidth = (parent == LeaMapsLC["Page3"] and 170) or 322
			if Cbox.f:GetWidth() > maxWidth then
				Cbox.f:SetWidth(maxWidth)
			end
			-- Set checkbox click width
			if Cbox.f:GetStringWidth() > maxWidth then
				Cbox:SetHitRectInsets(0, -(maxWidth - 10), 0, 0)
			else
				Cbox:SetHitRectInsets(0, -Cbox.f:GetStringWidth() + 4, 0, 0)
			end
		else
			-- Configuration panel checkbox labels (other checkboxes either have custom functions or blank labels)
			if Cbox.f:GetWidth() > 322 then
				Cbox.f:SetWidth(322)
			end
			-- Set checkbox click width
			if Cbox.f:GetStringWidth() > 322 then
				Cbox:SetHitRectInsets(0, -312, 0, 0)
			else
				Cbox:SetHitRectInsets(0, -Cbox.f:GetStringWidth() + 4, 0, 0)
			end
		end

		-- Set default checkbox state and click area
		Cbox:SetScript('OnShow', function(self)
			if LeaMapsLC[field] == "On" then
				self:SetChecked(true)
			else
				self:SetChecked(false)
			end
		end)

		-- Process clicks
		Cbox:SetScript('OnClick', function()
			if Cbox:GetChecked() then
				LeaMapsLC[field] = "On"
			else
				LeaMapsLC[field] = "Off"
			end
			LeaMapsLC:SetDim() -- Lock invalid options
			LeaMapsLC:ReloadCheck()
		end)
	end

	-- Create configuration button
	function LeaMapsLC:CfgBtn(name, parent)
		local CfgBtn = CreateFrame("BUTTON", nil, parent)
		LeaMapsCB[name] = CfgBtn
		CfgBtn.isConfigButton = true -- (so a locked option can find its configuration button)
		CfgBtn:SetWidth(20)
		CfgBtn:SetHeight(20)
		CfgBtn:SetPoint("LEFT", parent.f, "RIGHT", 0, 0)

		-- On the Settings page the label is shortened if needed so the cogwheel stays clear of the right column (the label's
		-- maximum width there leaves no room for it)
		local page = parent:GetParent()
		if parent.f and page == LeaMapsLC["Page3"] then
			local maxWidth = 170 - 34 -- (room for the cogwheel and a gap after it)
			if parent.f:GetStringWidth() > maxWidth then
				parent.f:SetWidth(maxWidth)
				parent:SetHitRectInsets(0, -(maxWidth - 10), 0, 0)
			end
		end

		CfgBtn.t = CfgBtn:CreateTexture(nil, "BORDER")
		CfgBtn.t:SetAllPoints()
		CfgBtn.t:SetTexture("Interface\\WorldMap\\Gear_64.png")
		CfgBtn.t:SetTexCoord(0, 0.50, 0, 0.50)
		CfgBtn.t:SetVertexColor(1.0, 0.82, 0, 1.0)

		CfgBtn:SetHighlightTexture("Interface\\WorldMap\\Gear_64.png")
		CfgBtn:GetHighlightTexture():SetTexCoord(0, 0.50, 0, 0.50)

		CfgBtn.tiptitle = parent.tiptitle -- (the option's name)
		CfgBtn.tiptext = L["Click to configure the settings for this option."]
		CfgBtn:SetScript("OnEnter", LeaMapsLC.ShowTooltip)
		CfgBtn:SetScript("OnLeave", LeaMapsLC.HideTip)

		-- The cogwheel doesn't work in combat. The click functions each option adds with HookScript are kept in a list and
		-- only run out of combat (a hooked function can't stop the ones after it, so the cogwheel's own HookScript is
		-- replaced with one that adds click functions to the list; this is the addon's own button)
		local clickFuncs = {}
		CfgBtn:SetScript("OnClick", function(self, ...)
			if InCombatLockdown() then
				if LeaMapsLC.ShowPanelMessage then LeaMapsLC.ShowPanelMessage(L["You cannot do that in combat."], 2) end
				return
			end
			for i = 1, #clickFuncs do clickFuncs[i](self, ...) end
		end)
		local HookScript = CfgBtn.HookScript
		CfgBtn.HookScript = function(self, script, func, ...)
			if script == "OnClick" then
				table.insert(clickFuncs, func)
			else
				return HookScript(self, script, func, ...)
			end
		end
	end

	-- Create a slider control
	function LeaMapsLC:MakeSL(frame, field, label, caption, low, high, step, x, y, form)

		-- Create slider control
		local Slider = CreateFrame("Slider", nil, frame, "LeaMapsConfigurationPanelSliderTemplate") -- Old is UISliderTemplate
		LeaMapsCB[field] = Slider
		Slider:SetMinMaxValues(low, high)
		Slider:SetValueStep(step)
		Slider:EnableMouseWheel(true)
		Slider:SetPoint('TOPLEFT', x,y)
		Slider:SetWidth(100)
		Slider:SetHeight(20)
		Slider:SetHitRectInsets(0, 0, 0, 0)
		Slider.tiptitle = L[label]
		Slider.tiptext = L[caption]
		Slider:SetScript("OnEnter", LeaMapsLC.TipSee)
		Slider:SetScript("OnLeave", LeaMapsLC.HideTip)

		-- Set label
		Slider.label = Slider:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
		Slider.label:SetPoint("TOP", Slider, "TOP", 0, 12)
		Slider.label:SetText(L[label])

		-- Create slider label
		Slider.f = Slider:CreateFontString(nil, 'BACKGROUND')
		Slider.f:SetFontObject('GameFontHighlight')
		Slider.f:SetPoint('LEFT', Slider, 'RIGHT', 12, 0)
		Slider.f:SetFormattedText(form, Slider:GetValue()) -- (stays if the saved value is the lowest, setting the same value fires no change)

		-- Process mousewheel scrolling
		Slider:SetScript("OnMouseWheel", function(self, arg1)
			if Slider:IsEnabled() then
				local step = step * arg1
				local value = self:GetValue()
				if step > 0 then
					self:SetValue(math.min(value + step, high))
				else
					self:SetValue(math.max(value + step, low))
				end
			end
		end)

		-- Process value changed
		Slider:SetScript("OnValueChanged", function(self, value)
			local value = math.floor((value - low) / step + 0.5) * step + low
			Slider.f:SetFormattedText(form, value)
			LeaMapsLC[field] = value
		end)

		-- Set slider value when shown
		Slider:SetScript("OnShow", function(self)
			self:SetValue(LeaMapsLC[field])
		end)

	end

	----------------------------------------------------------------------
	-- L20: Commands
	----------------------------------------------------------------------

	-- Open or close the options panel (used by /ltm, the key binding and the title in the game options panel)
	function LeaMapsLC:TogglePanel()
		-- Prevent options panel from showing if Blizzard Store is showing
		if StoreFrame and StoreFrame:GetAttribute("isshown") then return end
		-- Toggle the options panel if game options panel is not showing
		if LeaMapsLC:IsMapsShowing() then
			LeaMapsLC["PageF"]:Hide()
			LeaMapsLC:HideConfigPanels()
		else
			LeaMapsLC["PageF"]:Show()
		end
	end

	-- Slash command function
	local function SlashFunc(str)
		local str, arg1, arg2, arg3 = strsplit(" ", string.lower(str:gsub("%s+", " ")))
		if str and str ~= "" then
			-- Traverse parameters
			if str == "reset" then
				-- Reset the configuration panel position
				LeaMapsLC["MainPanelA"], LeaMapsLC["MainPanelR"], LeaMapsLC["MainPanelX"], LeaMapsLC["MainPanelY"] = "CENTER", "CENTER", 0, 0
				LeaMapsLC["MapsPanelScale"], LeaMapsLC["MapsPanelAlpha"] = 1, 0
				LeaMapsLC["PageF"]:SetScale(1)
				if LeaMapsLC["PageF"]:IsShown() then LeaMapsLC:SnapFrameToPixels(LeaMapsLC["PageF"]) end -- (on whole screen pixels at the new scale)
				LeaMapsLC["PageF"].t:SetAlpha(1)
				for k, v in pairs(LeaConfigList) do
					if v:IsShown() then v:Hide() v:Show() end
				end
				if LeaMapsLC["PageF"]:IsShown() then LeaMapsLC["PageF"]:Hide() LeaMapsLC["PageF"]:Show() end
				-- Refresh the sliders if the Settings page is showing
				if LeaMapsLC["Page3"]:IsShown() then LeaMapsLC["Page3"]:Hide() LeaMapsLC["Page3"]:Show() end
				return
			elseif str == "wipe" then
				-- Keep Set keybindings (enabled status and key) unless wipe all is used
				local keepOn, keepToggle
				if arg1 ~= "all" then
					keepOn, keepToggle = LeaMapsLC["SetKeybindings"], LeaMapsLC["KeyBindToggle"]
				end
				-- Wipe all settings
				SetCVar("mapFade", "1")
				table.wipe(LeaMapsDB)
				-- Keep the gem game (best score, the game in progress with its score and level, and mute) unless wipe all is used
				if arg1 ~= "all" then
					LeaMapsDB["GemBest"] = LeaMapsLC["GemBest"]
					LeaMapsDB["GemGame"] = LeaMapsLC.GemSaveText and LeaMapsLC.GemSaveText() or LeaMapsLC["GemGame"]
					LeaMapsDB["GemMute"] = LeaMapsLC["GemMute"]
				end
				-- Put back Set keybindings
				if keepOn then
					LeaMapsDB["SetKeybindings"] = keepOn
					LeaMapsDB["KeyBindToggle"] = keepToggle
				end
				LeaMapsLC["NoSaveSettings"] = true
				ReloadUI()
			elseif str == "nosave" then
				-- Prevent Leatrix Maps from overwriting LeaMapsDB at next logout
				LeaMapsLC.EventFrame:UnregisterEvent("PLAYER_LOGOUT")
				LeaMapsLC:Print("Leatrix Maps will not overwrite LeaMapsDB at next logout.")
				return
			elseif str == "setmap" then
				-- Set map to map ID (with C_Map.OpenWorldMap so the game changes the map in its own code, calling
				-- WorldMapFrame:SetMapID from here would taint the map, it can't be used in combat)
				arg1 = tonumber(arg1)
				if arg1 and arg1 > 0 and arg1 < 99999 and C_Map.GetMapArtLayers(arg1) then
					if InCombatLockdown() then LeaMapsLC:Print("You cannot do that in combat.") return end
					C_Map.OpenWorldMap(arg1)
				else
					LeaMapsLC:Print("Invalid map ID.")
				end
				return
			elseif str == "hadmin" then
				-- Show admin commands
				LeaMapsLC:Print("reset - Reset panel position, scale and transparency")
				LeaMapsLC:Print("wipe - Wipe addon settings except Set keybindings")
				LeaMapsLC:Print("wipe all - Wipe all addon settings")
				LeaMapsLC:Print("setmap <id> - Show map ID <id>")
				LeaMapsLC:Print("admin - Load admin profile")
				return
			elseif str == "map" then
				-- Set map by ID, print currently showing map ID or print character map ID
				if not arg1 then
					-- Print the map ID of the world map if it's showing or the map the character is in if not
					local mapID, where
					if WorldMapFrame:IsShown() then
						mapID, where = WorldMapFrame:GetMapID(), "map"
					else
						mapID, where = C_Map.GetBestMapForUnit("player"), "player"
					end
					local info = mapID and C_Map.GetMapInfo(mapID)
					local artID = mapID and C_Map.GetMapArtID(mapID)
					if info and info.name and artID then
						LeaMapsLC:Print(mapID .. " (" .. artID .. "): " .. info.name .. " (" .. where .. ")")
					else
						LeaMapsLC:Print("No map ID found.")
					end
					return
				end
				arg1 = tonumber(arg1)
				if not arg1 or not C_Map.GetMapInfo(arg1) then
					-- Invalid map ID
					LeaMapsLC:Print("Invalid map ID.")
				elseif InCombatLockdown() then
					LeaMapsLC:Print("You cannot do that in combat.")
				else
					-- Set map by ID (see setmap)
					C_Map.OpenWorldMap(arg1)
				end
				return
			elseif str == "arrow" then
				-- Zone crossing arrow tool for Leatrix Maps
				-- /ltm arrow toggles the tool, /ltm arrow x y [rotation] places it (for example, to check an existing line)
				if not WorldMapFrame or not WorldMapFrame.GetCanvas or not WorldMapFrame.ScrollContainer then
					LeaMapsLC:Print("The world map is not available.")
					return
				end
				local tool = LeaMapsLC.ArrowTool
				if not tool then
					local canvas = WorldMapFrame:GetCanvas()
					local container = WorldMapFrame.ScrollContainer
					local floor, sin, cos, abs, format = math.floor, math.sin, math.cos, math.abs, string.format

					tool = {x = 50, y = 50, rot = 0, line = ""}
					LeaMapsLC.ArrowTool = tool

					-- Values are rounded as they change, so the arrow on the map is always exactly where the printed line puts it
					local function Round(v, places) local m = 10 ^ places return floor(v * m + 0.5) / m end
					local function Clamp(v) if v < 0 then return 0 elseif v > 100 then return 100 end return v end
					local function FormatRot(r)
						if r == 0 then return "0" end
						if abs(r * 10 - floor(r * 10 + 0.5)) < 0.0001 then return format("%.1f", r) end
						return format("%.2f", r)
					end

					-- Guess the zone the arrow points into by stepping out from the arrow in the direction it points
					local function GuessDestination(mapID, x, y, rot)
						if not mapID or not C_Map.GetWorldPosFromMapPos or not C_Map.GetMapPosFromWorldPos or not C_Map.GetMapInfoAtPosition or not MapUtil or not MapUtil.GetMapParentInfo then return end
						local parent = MapUtil.GetMapParentInfo(mapID, Enum.UIMapType.Continent, true)
						if not parent then return end
						local instanceID, worldPos = C_Map.GetWorldPosFromMapPos(mapID, CreateVector2D(x / 100, y / 100))
						if not instanceID or not worldPos then return end
						-- World x is north and world y is west, and the rotation is anticlockwise from north
						local wx, wy = worldPos:GetXY()
						local dx, dy = cos(rot), sin(rot)
						for d = 20, 400, 20 do
							local _, contPos = C_Map.GetMapPosFromWorldPos(instanceID, CreateVector2D(wx + dx * d, wy + dy * d), parent.mapID)
							if contPos then
								local cx, cy = contPos:GetXY()
								local info = C_Map.GetMapInfoAtPosition(parent.mapID, cx, cy)
								if info and info.mapID ~= mapID and info.mapType == Enum.UIMapType.Zone then
									return info.name, info.mapID
								end
							end
						end
					end

					----------------------------------------------------------------------
					-- Icon types (same artwork and sizes as Leatrix Maps points of interest, and the line each one makes)
					----------------------------------------------------------------------

					-- Retail points of interest are zone crossings, chests, neutral flight points and portals, so only those are listed.
					-- Retail pins use the atlas size (sizes are read from the atlas when the type is chosen), apart from neutral flight
					-- points which are 28.
					local Icons = {
						Arrow = {atlas = "Garr_LevelUpgradeArrow"},
						Chest = {atlas = "ChallengeMode-icon-chest"},
						TaxiN = {atlas = "warfront-neutralhero-gold", size = 28},
						PortalA = {atlas = "TaxiNode_Continent_Alliance"},
						PortalH = {atlas = "TaxiNode_Continent_Horde"},
						PortalN = {atlas = "TaxiNode_Continent_Neutral"},
					}

					-- Each type builds its line in the format of Leatrix_Maps_Icons.lua from x, y, rotation and destination name
					-- ({kind, x, y, name, description}, and zone crossings have the rotation after the description)
					local function Portal(kind)
						return function(x, y) return format('{"%s", %s, %s, L["Destination"], L["Portal"]},', kind, x, y) end
					end
					local Types = {
						{name = "Zone crossing", kind = "Arrow", rotate = true, build = function(x, y, r, dn) return format('{"Arrow", %s, %s, L["%s"], nil, %s},', x, y, dn or "Destination", r) end},
						{name = "Chest", kind = "Chest", build = function(x, y) return format('{"Chest", %s, %s, L["Chest name"], L["Chest"]},', x, y) end},
						{name = "Flight point (Neutral)", kind = "TaxiN", build = function(x, y) return format('{"TaxiN", %s, %s, L["Place name"], L["Taxi to"] .. " " .. L["Destination"]},', x, y) end},
						{name = "Portal (Alliance)", kind = "PortalA", build = Portal("PortalA")},
						{name = "Portal (Horde)", kind = "PortalH", build = Portal("PortalH")},
						{name = "Portal (Neutral)", kind = "PortalN", build = Portal("PortalN")},
					}
					tool.type = 1

					-- Put an icon's artwork on a texture
					local function SetIconTexture(tex, icon)
						tex:SetTexture(nil)
						tex:SetTexCoord(0, 1, 0, 1)
						if icon.atlas then
							tex:SetAtlas(icon.atlas)
						else
							tex:SetTexture(icon.texture)
							if icon.left then tex:SetTexCoord(icon.left, icon.right, icon.top, icon.bottom) end
						end
					end

					----------------------------------------------------------------------
					-- Marker (same artwork, size, scale and anchor as Leatrix Maps pins)
					----------------------------------------------------------------------

					local f = CreateFrame("Frame", nil, canvas)
					f:SetSize(48, 54)
					-- Drawn above every other map icon so it can never get stuck underneath one
					f:SetFrameStrata("FULLSCREEN_DIALOG")
					f:SetFrameLevel(5000)
					f:SetToplevel(true)
					f:EnableMouse(true)
					f:EnableMouseWheel(true)
					f:Hide()

					f.t = f:CreateTexture(nil, "ARTWORK")
					f.t:SetAllPoints()
					f.t:SetAtlas("Garr_LevelUpgradeArrow")

					f.h = f:CreateTexture(nil, "OVERLAY")
					f.h:SetAllPoints()
					f.h:SetAtlas("Garr_LevelUpgradeArrow")
					f.h:SetBlendMode("ADD")
					f.h:SetAlpha(0.6)
					f.h:Hide()

					-- Dot marking the exact point that goes into the line
					f.dot = f:CreateTexture(nil, "OVERLAY", nil, 7)
					f.dot:SetSize(5, 5)
					f.dot:SetPoint("CENTER")
					f.dot:SetColorTexture(1, 0.15, 0.15, 1)

					----------------------------------------------------------------------
					-- Panel (shows the line to copy and how to use the arrow)
					-- It sits just below the map, outside it
					----------------------------------------------------------------------

					local p = CreateFrame("Frame", nil, UIParent, "BackdropTemplate")
					p:SetSize(660, 118)
					p:SetClampedToScreen(true) -- If there is no room below the map, it stays on screen
					p:SetBackdrop({bgFile = "Interface\\Tooltips\\UI-Tooltip-Background", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", tile = true, tileSize = 16, edgeSize = 14, insets = {left = 3, right = 3, top = 3, bottom = 3}})
					p:SetBackdropColor(0, 0, 0, 0.85)
					p:SetBackdropBorderColor(0.6, 0.6, 0.6, 1)
					p:EnableMouse(true)
					p:Hide()

					p.title = p:CreateFontString(nil, "ARTWORK", "GameFontNormal")
					p.title:SetPoint("TOPLEFT", 10, -9)
					p.title:SetJustifyH("LEFT")

					p.info = p:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
					p.reset = CreateFrame("Button", nil, p, "UIPanelButtonTemplate")
					p.reset:SetSize(60, 20)
					p.reset:SetPoint("TOPRIGHT", -28, -5)
					p.reset:SetText("Reset")

					p.info:SetPoint("RIGHT", p.reset, "LEFT", -8, 0)
					p.info:SetJustifyH("RIGHT")

					p.close = CreateFrame("Button", nil, p, "UIPanelCloseButton")
					p.close:SetSize(24, 24)
					p.close:SetPoint("TOPRIGHT", -2, -2)

					p.edit = CreateFrame("EditBox", nil, p, "InputBoxTemplate")
					p.edit:SetSize(636, 20)
					p.edit:SetPoint("TOPLEFT", 14, -30)
					p.edit:SetAutoFocus(false)
					p.edit:SetFontObject("GameFontHighlightSmall")
					p.edit:SetMaxLetters(0)

					p.help = p:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
					p.help:SetPoint("BOTTOMLEFT", 10, 10)
					p.help:SetPoint("BOTTOMRIGHT", -10, 10)
					p.help:SetJustifyH("LEFT")
					local helpText = "Drag: move   Wheel: rotate arrow (Shift: fine)   Ctrl+wheel: up/down   Alt+wheel: left/right   Right-click: copy   /ltm arrow: close"
					p.help:SetText(helpText)

					-- Row of icon buttons to choose the type (pointing at one shows its name)
					p.iconButtons = {}
					for i, t in ipairs(Types) do
						local b = CreateFrame("Button", nil, p)
						b:SetSize(28, 28)
						b:SetPoint("TOPLEFT", 12 + (i - 1) * 32, -56)
						b.sel = b:CreateTexture(nil, "BACKGROUND")
						b.sel:SetAllPoints()
						b.sel:SetColorTexture(1, 0.82, 0, 0.45)
						b.sel:Hide()
						b.icon = b:CreateTexture(nil, "ARTWORK")
						b.icon:SetPoint("TOPLEFT", 2, -2)
						b.icon:SetPoint("BOTTOMRIGHT", -2, 2)
						SetIconTexture(b.icon, Icons[t.kind])
						b:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")
						b:SetScript("OnEnter", function() p.help:SetText("|cffffffff" .. t.name) end)
						b:SetScript("OnLeave", function() p.help:SetText(helpText) end)
						b:SetScript("OnClick", function() tool.SetType(i) end)
						p.iconButtons[i] = b
					end

					----------------------------------------------------------------------
					-- Update
					----------------------------------------------------------------------

					local lastKey
					local function Update()
						if not tool.active then return end
						local mapID = WorldMapFrame:GetMapID()

						-- Position and size exactly as Leatrix Maps does for its pins
						local canvasScale = WorldMapFrame:GetCanvasScale()
						if not canvasScale or canvasScale <= 0 then return end
						-- (Retail pins grow from 1 to 1.2 as the map zooms in and follow the map's pin scale)
						local zoom = WorldMapFrame.GetCanvasZoomPercent and WorldMapFrame:GetCanvasZoomPercent() or 0
						local pinScale = WorldMapFrame.GetGlobalPinScale and WorldMapFrame:GetGlobalPinScale() or 1
						local scale = Lerp(1, 1.2, Saturate(zoom)) * pinScale / canvasScale
						f:SetScale(scale)
						f:ClearAllPoints()
						f:SetPoint("CENTER", canvas, "TOPLEFT", (canvas:GetWidth() * tool.x / 100) / scale, -(canvas:GetHeight() * tool.y / 100) / scale)
						local t = Types[tool.type]
						local rot = t.rotate and tool.rot or 0
						f.t:SetRotation(rot)
						f.h:SetRotation(rot)

						-- Only rebuild the text when something changed
						local key = (mapID or 0) .. ":" .. tool.x .. ":" .. tool.y .. ":" .. rot .. ":" .. tool.type
						if key == lastKey then return end
						lastKey = key

						local mapInfo = mapID and C_Map.GetMapInfo(mapID)
						local zoneName = mapInfo and mapInfo.name
						p.title:SetText("Arrow tool: |cffffffff" .. (zoneName or "Unknown map") .. " (" .. (mapID or "?") .. ")|r   " .. t.name)

						local xs, ys = format("%.1f", tool.x), format("%.1f", tool.y)
						local destName, destID
						if t.rotate then
							-- Only zone crossings point into a neighbouring zone
							destName, destID = GuessDestination(mapID, tool.x, tool.y, rot)
							p.info:SetText(format("%s, %s   Rotation %s   Points to %s", xs, ys, FormatRot(rot), destName and ("|cff00ff00" .. destName .. "|r") or "|cffff8080?|r"))
						else
							p.info:SetText(format("%s, %s", xs, ys))
						end

						tool.line = t.build(xs, ys, FormatRot(rot), destName, destID, zoneName)
						p.edit:SetText(tool.line)
						p.edit:SetCursorPosition(0)
						if p.edit:HasFocus() then p.edit:HighlightText() end
					end
					tool.Update = Update

					-- Keep the arrow in place when the map is zoomed, resized or changed
					if WorldMapFrame.OnCanvasScaleChanged then hooksecurefunc(WorldMapFrame, "OnCanvasScaleChanged", Update) end
					if WorldMapFrame.OnMapChanged then hooksecurefunc(WorldMapFrame, "OnMapChanged", function() lastKey = nil Update() end) end
					WorldMapFrame:HookScript("OnSizeChanged", Update)
					-- The panel shows and hides with the map
					WorldMapFrame:HookScript("OnShow", function()
						if tool.active then tool.ShowPanel() end
						Update()
					end)
					WorldMapFrame:HookScript("OnHide", function()
						p:Hide()
						p.edit:ClearFocus()
					end)

					----------------------------------------------------------------------
					-- Copy
					----------------------------------------------------------------------

					local function Copy()
						p.edit:SetFocus()
						p.edit:HighlightText()
						DEFAULT_CHAT_FRAME:AddMessage(tool.line)
						LeaMapsLC:Print("Line selected in the arrow panel. Press Ctrl+C to copy it.")
					end

					-- The text box is read only: typing puts the line back
					p.edit:SetScript("OnTextChanged", function(self, userInput)
						if userInput then
							self:SetText(tool.line)
							self:HighlightText()
						end
					end)
					p.edit:SetScript("OnEditFocusGained", function(self) self:HighlightText() end)
					p.edit:SetScript("OnEditFocusLost", function(self) self:HighlightText(0, 0) end)
					p.edit:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
					p.edit:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)

					----------------------------------------------------------------------
					-- Mouse
					----------------------------------------------------------------------

					local function StopDrag()
						f:SetScript("OnUpdate", nil)
						tool.dragging = nil
					end

					-- Runs only while dragging
					local function DragUpdate()
						if not IsMouseButtonDown("LeftButton") then StopDrag() return end
						local cx, cy = container:GetNormalizedCursorPosition()
						if not cx or not cy then return end
						local nx, ny = Round(Clamp(cx * 100 + tool.offX), 1), Round(Clamp(cy * 100 + tool.offY), 1)
						if nx ~= tool.x or ny ~= tool.y then
							tool.x, tool.y = nx, ny
							Update()
						end
					end

					f:SetScript("OnMouseDown", function(self, button)
						if button ~= "LeftButton" then return end
						local cx, cy = container:GetNormalizedCursorPosition()
						if not cx or not cy then return end
						-- Keep the grab point under the pointer so the arrow does not jump
						tool.offX, tool.offY = tool.x - cx * 100, tool.y - cy * 100
						tool.dragging = true
						self:SetScript("OnUpdate", DragUpdate)
					end)

					f:SetScript("OnMouseUp", function(self, button)
						if button == "LeftButton" then
							StopDrag()
						elseif button == "RightButton" then
							Copy()
						end
					end)

					f:SetScript("OnMouseWheel", function(self, delta)
						if IsControlKeyDown() then
							tool.y = Round(Clamp(tool.y - delta * 0.1), 1)
						elseif IsAltKeyDown() then
							tool.x = Round(Clamp(tool.x + delta * 0.1), 1)
						elseif Types[tool.type].rotate then
							-- Wheel up turns the arrow anticlockwise (rotation goes up), the same as the rotation value in the line
							-- One turn is 6.3 so plain wheel steps stay on tenths (6.3 is within a degree of a full turn)
							local step = IsShiftKeyDown() and 0.01 or 0.1
							local r = Round(tool.rot + delta * step, 2)
							if r >= 6.3 then r = Round(r - 6.3, 2) elseif r < 0 then r = Round(r + 6.3, 2) end
							tool.rot = r
						end
						Update()
					end)

					f:SetScript("OnEnter", function(self) self.h:Show() end)
					f:SetScript("OnLeave", function(self) self.h:Hide() end)
					f:SetScript("OnHide", StopDrag)

					----------------------------------------------------------------------
					-- Show and hide
					----------------------------------------------------------------------

					-- The panel always sits just below the map frame, on the same strata and level as the map
					-- (checked each time the map opens, as the map can change strata when it is maximised)
					local function PositionPanel()
						-- New patch: Blizzard's frame strata can be secret, so it's only copied when it can be read (otherwise the current strata is kept)
						local strata = WorldMapFrame:GetFrameStrata()
						if not (issecretvalue and issecretvalue(strata)) then p:SetFrameStrata(strata) end
						-- New patch: the map's frame level and toplevel setting can be secret too, so they're only copied when they can be read
						local level, top = WorldMapFrame:GetFrameLevel(), WorldMapFrame:IsToplevel()
						if not (issecretvalue and issecretvalue(level)) then p:SetFrameLevel(level) end
						if not (issecretvalue and issecretvalue(top)) then p:SetToplevel(top) end
						p:ClearAllPoints()
						p:SetPoint("TOP", WorldMapFrame, "BOTTOM", 0, -12)
					end

					-- Change the icon type (size and artwork follow Leatrix Maps)
					function tool.SetType(i)
						if not Types[i] then return end
						tool.type = i
						local icon = Icons[Types[i].kind]
						local w, h = icon.width or icon.size, icon.height or icon.size
						if not w then
							local info = C_Texture.GetAtlasInfo(icon.atlas)
							w, h = info and info.width or 32, info and info.height or 32
						end
						f:SetSize(w, h)
						SetIconTexture(f.t, icon)
						SetIconTexture(f.h, icon)
						for n, b in ipairs(p.iconButtons) do b.sel:SetShown(n == i) end
						lastKey = nil
						Update()
					end
					tool.SetType(1)

					function tool.ShowPanel()
						PositionPanel()
						p:Show()
					end

					function tool.Show()
						tool.active = true
						lastKey = nil
						f:Show()
						if WorldMapFrame:IsShown() then tool.ShowPanel() end
						Update()
					end

					function tool.Hide()
						tool.active = nil
						StopDrag()
						f:Hide()
						p:Hide()
						p.edit:ClearFocus()
					end

					p.close:SetScript("OnClick", tool.Hide)

					-- Reset puts the arrow back in the middle of the map (rotation is kept)
					p.reset:SetScript("OnClick", function()
						StopDrag()
						tool.x, tool.y = 50, 50
						Update()
					end)
					tool.frame, tool.panel = f, p
				end

				-- Place the arrow at given coordinates (rotation is optional)
				local function Num(v) return v and tonumber((v:gsub(",", ""))) end
				local ax, ay, ar = Num(arg1), Num(arg2), Num(arg3)
				if ax and ay then
					tool.x = math.floor(math.max(0, math.min(100, ax)) * 10 + 0.5) / 10
					tool.y = math.floor(math.max(0, math.min(100, ay)) * 10 + 0.5) / 10
					if ar then tool.rot = math.floor((ar % 6.3) * 100 + 0.5) / 100 end
					tool.Show()
				elseif tool.active then
					tool.Hide()
					return
				else
					-- Start where the arrow was last time (the middle of the map the first time)
					tool.Show()
				end
				if not WorldMapFrame:IsShown() then
					LeaMapsLC:Print("Arrow tool is on. Open the world map to see it.")
				end
				return
			elseif str == "admin" then
				-- Preset profile (reload required)
				LeaMapsLC["NoSaveSettings"] = true
				table.wipe(LeaMapsDB)
				-- Keep the gem game (best score, the game in progress with its score and level, and mute)
				LeaMapsDB["GemBest"] = LeaMapsLC["GemBest"]
				LeaMapsDB["GemGame"] = LeaMapsLC.GemSaveText and LeaMapsLC.GemSaveText() or LeaMapsLC["GemGame"]
				LeaMapsDB["GemMute"] = LeaMapsLC["GemMute"]

				-- Mechanics
				LeaMapsDB["SimpleMapFrame"] = "On"
				LeaMapsDB["UnlockMap"] = "On"
				LeaMapsDB["ScaleWorldMap"] = "Off"
				LeaMapsDB["MapScale"] = 1.0
				LeaMapsDB["MaxMapScale"] = 0.9
				LeaMapsDB["HideBlackoutFrame"] = "On"
				LeaMapsDB["ShowZoneMenu"] = "On"
				LeaMapsDB["MapTheme"] = 1
				LeaMapsDB["AddonLanguage"] = 1
				LeaMapsDB["NoMapFade"] = "On"
				LeaMapsDB["NoMapEmote"] = "On"
				LeaMapsDB["AutoChangeZones"] = "Off"
				LeaMapsDB["NoFilterResetBtn"] = "On"

				LeaMapsDB["MapPosA"] = "TOPLEFT"
				LeaMapsDB["MapPosR"] = "TOPLEFT"
				LeaMapsDB["MapPosX"] = 16
				LeaMapsDB["MapPosY"] = -94
				LeaMapsDB["MaxMapPosA"] = "CENTER"
				LeaMapsDB["MaxMapPosR"] = "CENTER"
				LeaMapsDB["MaxMapPosX"] = 0
				LeaMapsDB["MaxMapPosY"] = 0

				-- Elements
				LeaMapsDB["RevealMap"] = "On"
				LeaMapsDB["RevTint"] = "On"
				LeaMapsDB["RevTintR"] = 0.6
				LeaMapsDB["RevTintG"] = 0.6
				LeaMapsDB["RevTintB"] = 1.0
				LeaMapsDB["RevTintA"] = 1.0
				LeaMapsDB["ShowIcons"] = "On"
				LeaMapsDB["ShowCoords"] = "On"
				LeaMapsDB["ShowDiscoveryAreas"] = "On"
				LeaMapsDB["ShowGamesButton"] = "On"
				LeaMapsDB["DiscoveryShowExplored"] = "Off"
				LeaMapsDB["DiscoveryRemember"] = "Off"
				LeaMapsDB["DiscUnexR"], LeaMapsDB["DiscUnexG"], LeaMapsDB["DiscUnexB"], LeaMapsDB["DiscUnexA"] = 1, 0.75, 0.1, 0.25
				LeaMapsDB["DiscExpR"], LeaMapsDB["DiscExpG"], LeaMapsDB["DiscExpB"], LeaMapsDB["DiscExpA"] = 0.2, 1, 0.2, 0.22
				LeaMapsDB["EnhancePlayerIcons"] = "Off"
				LeaMapsDB["PlayerArrowPercent"] = 100
				LeaMapsDB["GroupIconPercent"] = 100
				LeaMapsDB["CoordsBackground"] = "On"
				LeaMapsDB["HideTownCity"] = "On"

				-- More
				LeaMapsDB["EnhanceBattleMap"] = "On"
				LeaMapsDB["UnlockBattlefield"] = "On"
				LeaMapsDB["BattleGroupIconSize"] = 8
				LeaMapsDB["BattlePlayerArrowSize"] = 12
				LeaMapsDB["BattleMapOpacity"] = 1
				LeaMapsDB["BattleMapA"] = "BOTTOMRIGHT"
				LeaMapsDB["BattleMapR"] = "BOTTOMRIGHT"
				LeaMapsDB["BattleMapX"] = -47
				LeaMapsDB["BattleMapY"] = 83

				LeaMapsDB["ShowMinimapIcon"] = "On"
				LeaMapsDB["SetKeybindings"] = "On"
				LeaMapsDB["KeyBindToggle"] = "CTRL-D"
				LeaMapsDB["minimapPos"] = 204 -- LeaMapsDB

				ReloadUI()
			elseif str == "help" then
				-- Show available commands
				LeaMapsLC:Print("Leatrix Maps" .. "|n")
				LeaMapsLC:Print(L["Version"] .. " " .. LeaMapsLC["AddonVer"] .. "|n|n")
				LeaMapsLC:Print("/ltm reset - Reset the panel position.")
				LeaMapsLC:Print("/ltm wipe - Wipe all settings except Set keybindings and reload.")
				LeaMapsLC:Print("/ltm wipe all - Wipe all settings including Set keybindings and reload.")
				LeaMapsLC:Print("/ltm help - Show this information.")
				return
			else
				-- Invalid command entered
				LeaMapsLC:Print("Invalid command.  Enter /ltm help for help.")
				return
			end
		else
			LeaMapsLC:TogglePanel()
		end
	end

	-- Add slash commands
	_G.SLASH_Leatrix_Maps1 = "/ltm"
	_G.SLASH_Leatrix_Maps2 = "/leamaps"

	SlashCmdList["Leatrix_Maps"] = function(self)
		-- Run slash command function
		SlashFunc(self)
	end

	----------------------------------------------------------------------
	-- L30: Events
	----------------------------------------------------------------------

	-- Create event frame
	local eFrame = CreateFrame("FRAME")
	LeaMapsLC.EventFrame = eFrame -- Used with nosave command
	eFrame:RegisterEvent("ADDON_LOADED")
	eFrame:RegisterEvent("PLAYER_LOGIN")
	eFrame:RegisterEvent("PLAYER_LOGOUT")
	eFrame:SetScript("OnEvent", function(self, event, arg1)

		if event == "ADDON_LOADED" and arg1 == "Leatrix_Maps" then
			self:UnregisterEvent("ADDON_LOADED") -- (only needed for this addon)
			-- Load settings or set defaults
			LeaMapsLC:LoadVarChk("SimpleMapFrame", "On")				-- Simple map frame
			-- Allow frame movement (in the Unlock map frame settings) was removed, unchecking Unlock map frame now keeps the map
			-- where it is. Old settings are changed over once: with frame movement off the map was locked in place so the
			-- option is turned off (the position is kept), and with the option off the map was in its default position so the
			-- saved position is cleared.
			if LeaMapsDB["EnableMovement"] ~= nil then
				if LeaMapsDB["UnlockMap"] == "On" and LeaMapsDB["EnableMovement"] == "Off" then
					LeaMapsDB["UnlockMap"] = "Off"
				elseif LeaMapsDB["UnlockMap"] == "Off" then
					for void, key in ipairs({"MapPosA", "MapPosR", "MapPosX", "MapPosY", "MaxMapPosA", "MaxMapPosR", "MaxMapPosX", "MaxMapPosY"}) do
						LeaMapsDB[key] = nil
					end
				end
				LeaMapsDB["EnableMovement"] = nil
			end
			LeaMapsLC:LoadVarChk("UnlockMap", "On")					-- Unlock map frame
			LeaMapsLC:LoadVarChk("ScaleWorldMap", "Off")				-- Scale the map
			LeaMapsLC:LoadVarNum("MapScale", 1.2, 0.5, 2)				-- Map scale
			LeaMapsLC:LoadVarNum("MaxMapScale", 1.0, 0.5, 2)			-- Maximised map scale
			LeaMapsLC:LoadVarChk("HideBlackoutFrame", "On")				-- Hide blackout frame
			LeaMapsLC:LoadVarChk("ShowZoneMenu", "On")					-- Show zone menus
			LeaMapsLC:LoadVarNum("MapTheme", 1, 1, 15)					-- Map theme
			LeaMapsLC:LoadVarNum("GemBest", 0, 0, 999999999)			-- Gemfall best score
			LeaMapsLC:LoadVarChk("GemMute", "Off")						-- Gemfall sounds muted
			LeaMapsLC["GemGame"] = type(LeaMapsDB["GemGame"]) == "string" and LeaMapsDB["GemGame"] or ""	-- Gemfall game in progress
			LeaMapsLC:LoadVarNum("AddonLanguage", 1, 1, 12)				-- Addon language
			LeaMapsLC:LoadVarChk("NoMapFade", "On")						-- Disable map fade
			LeaMapsLC:LoadVarChk("NoMapEmote", "On")					-- Disable map emote
			LeaMapsLC:LoadVarChk("AutoChangeZones", "Off")				-- Auto change zones
			LeaMapsLC:LoadVarChk("NoFilterResetBtn", "On")				-- Hide filter reset button

			LeaMapsLC:LoadVarAnc("MapPosA", "TOPLEFT")					-- Windowed map anchor
			LeaMapsLC:LoadVarAnc("MapPosR", "TOPLEFT")					-- Windowed map relative
			LeaMapsLC:LoadVarNum("MapPosX", 16, -50000, 50000)			-- Windowed map X
			LeaMapsLC:LoadVarNum("MapPosY", -94, -50000, 50000)			-- Windowed map Y
			LeaMapsLC:LoadVarAnc("MaxMapPosA", "CENTER")				-- Maximised map anchor
			LeaMapsLC:LoadVarAnc("MaxMapPosR", "CENTER")				-- Maximised map relative
			LeaMapsLC:LoadVarNum("MaxMapPosX", 0, -50000, 50000)			-- Maximised map X
			LeaMapsLC:LoadVarNum("MaxMapPosY", 0, -50000, 50000)			-- Maximised map Y

			-- Elements
			LeaMapsLC:LoadVarChk("RevealMap", "On")						-- Show unexplored areas
			LeaMapsLC:LoadVarChk("RevTint", "On")						-- Tint revealed unexplored areas
			-- One-time update: the tint color used to be saved as tintRed, tintGreen, tintBlue and tintAlpha, so a color saved
			-- like that is moved to the new settings and the old ones are removed (so nothing is done on later reloads)
			for old, new in pairs({tintRed = "RevTintR", tintGreen = "RevTintG", tintBlue = "RevTintB", tintAlpha = "RevTintA"}) do
				if LeaMapsDB[old] ~= nil then
					if type(LeaMapsDB[old]) == "number" then LeaMapsDB[new] = LeaMapsDB[old] end
					LeaMapsDB[old] = nil
				end
			end
			LeaMapsLC:LoadVarNum("RevTintR", 0.6, 0, 1)					-- Tint color
			LeaMapsLC:LoadVarNum("RevTintG", 0.6, 0, 1)
			LeaMapsLC:LoadVarNum("RevTintB", 1, 0, 1)
			LeaMapsLC:LoadVarNum("RevTintA", 1, 0, 1)
			LeaMapsLC:LoadVarChk("ShowIcons", "On")						-- Show additional icons
			LeaMapsLC:LoadVarChk("ShowCoords", "On")					-- Show coordinates
			LeaMapsLC:LoadVarChk("ShowDiscoveryAreas", "On")			-- Show discovery button
			LeaMapsLC:LoadVarChk("ShowGamesButton", "Off")				-- Show Gemfall button
			LeaMapsLC:LoadVarChk("DiscoveryShowExplored", "Off")			-- Show explored areas
			LeaMapsLC:LoadVarChk("EnhancePlayerIcons", "Off")			-- Enhance player icons
			LeaMapsLC:LoadVarNum("PlayerArrowPercent", 100, 50, 300)	-- Player arrow size (percent of the map's own size)
			LeaMapsLC:LoadVarNum("GroupIconPercent", 100, 100, 300)		-- Group icon size (percent of the map's own size)
			LeaMapsLC:LoadVarNum("DiscUnexR", 1, 0, 1)					-- Areas to discover color
			LeaMapsLC:LoadVarNum("DiscUnexG", 0.75, 0, 1)
			LeaMapsLC:LoadVarNum("DiscUnexB", 0.1, 0, 1)
			LeaMapsLC:LoadVarNum("DiscUnexA", 0.25, 0, 1)
			LeaMapsLC:LoadVarNum("DiscExpR", 0.2, 0, 1)					-- Explored areas color
			LeaMapsLC:LoadVarNum("DiscExpG", 1, 0, 1)
			LeaMapsLC:LoadVarNum("DiscExpB", 0.2, 0, 1)
			LeaMapsLC:LoadVarNum("DiscExpA", 0.22, 0, 1)
			LeaMapsLC:LoadVarChk("DiscoveryRemember", "Off")				-- Remember button state
			-- Discovery areas shown (set by the discovery button, and only kept between sessions while Remember button state is checked)
			if LeaMapsLC["DiscoveryRemember"] == "On" and LeaMapsLC["ShowDiscoveryAreas"] == "On" and LeaMapsDB["DiscoveryAreasOn"] == "On" then
				LeaMapsLC["DiscoveryAreasOn"] = "On"
			else
				LeaMapsLC["DiscoveryAreasOn"] = "Off"
			end
			LeaMapsLC:LoadVarChk("CoordsBackground", "On")				-- Coordinates background
			LeaMapsLC:LoadVarChk("HideTownCity", "On")					-- Hide town and city icons

			-- More
			LeaMapsLC:LoadVarChk("EnhanceBattleMap", "Off")				-- Enhance battlefield map
			LeaMapsLC:LoadVarChk("UnlockBattlefield", "On")				-- Unlock battlefield map
			LeaMapsLC:LoadVarNum("BattleGroupIconSize", 8, 8, 32)		-- Battlefield group icon size
			LeaMapsLC:LoadVarNum("BattlePlayerArrowSize", 12, 12, 48)	-- Battlefield player arrow size
			LeaMapsLC:LoadVarNum("BattleMapOpacity", 1, 0.1, 1)			-- Battlefield map opacity
			LeaMapsLC:LoadVarAnc("BattleMapA", "BOTTOMRIGHT")			-- Battlefield map anchor
			LeaMapsLC:LoadVarAnc("BattleMapR", "BOTTOMRIGHT")			-- Battlefield map relative
			LeaMapsLC:LoadVarNum("BattleMapX", -47, -5000, 5000)		-- Battlefield map X axis
			LeaMapsLC:LoadVarNum("BattleMapY", 83, -5000, 5000)			-- Battlefield map Y axis

			LeaMapsLC:LoadVarChk("ShowMinimapIcon", "Off")				-- Show minimap button
			LeaMapsLC:LoadVarChk("SetKeybindings", "Off")				-- Set keybindings
			if type(LeaMapsDB["KeyBindToggle"]) == "string" then		-- Set keybindings toggle panel
				LeaMapsLC["KeyBindToggle"] = LeaMapsDB["KeyBindToggle"]
			else
				LeaMapsLC["KeyBindToggle"] = ""
				LeaMapsDB["KeyBindToggle"] = ""
			end

			-- Panel
			LeaMapsLC:LoadVarAnc("MainPanelA", "CENTER")				-- Panel anchor
			LeaMapsLC:LoadVarAnc("MainPanelR", "CENTER")				-- Panel relative
			LeaMapsLC:LoadVarNum("MainPanelX", 0, -5000, 5000)			-- Panel X axis
			LeaMapsLC:LoadVarNum("MainPanelY", 0, -5000, 5000)			-- Panel Y axis
			LeaMapsLC:LoadVarNum("LeaStartPage", 0, 0, 3)				-- Options page shown when the panel opens
			LeaMapsLC:LoadVarNum("MapsPanelScale", 1, 1, 2)				-- Panel scale
			LeaMapsLC:LoadVarNum("MapsPanelAlpha", 0, 0, 1)				-- Panel transparency

			LeaMapsLC:SetDim()

			-- Set initial minimap button position (and again if it's not a number from 0 to 360, such as damaged saved data)
			local minimapPos = LeaMapsDB["minimapPos"]
			if type(minimapPos) ~= "number" or minimapPos ~= minimapPos or minimapPos < 0 or minimapPos > 360 then
				LeaMapsDB["minimapPos"] = 204
			end

			-- Lock conflicting options
			do

				-- Function to disable and lock an option and add a note to the tooltip
				local function Lock(option, reason, optmodule)
					LeaLockList[option] = LeaMapsLC[option]
					LeaMapsLC:LockItem(LeaMapsCB[option], true)
					local note = L[reason]
					if optmodule then
						note = note .. " " .. L[optmodule] .. " " .. L["module"]
					end
					LeaMapsCB[option].tipnotes = LeaMapsCB[option].tipnotes or {}
					table.insert(LeaMapsCB[option].tipnotes, "|cff00aaff" .. note .. ".|r") -- (in blue, like before)
					-- Remove hover from configuration button if there is one
					-- (found by a mark of our own, not its texture, which the game can give as a file ID instead of the path, and
					-- any child is checked in case the checkbox template has children of its own)
					for void, child in ipairs({LeaMapsCB[option]:GetChildren()}) do
						if child.isConfigButton then
							child:SetHighlightTexture(0)
							child:SetScript("OnEnter", nil)
						end
					end
				end

				-- Disable items that conflict with ElvUI
				if LeaMapsLC.ElvUI then
					local E = LeaMapsLC.ElvUI
					local reason = L["Cannot be used with ElvUI"]
					if E.private.skins.blizzard.enable and E.private.skins.blizzard.worldmap then
						Lock("SimpleMapFrame", reason, "Skins: World Map") -- Use simple map frame
					end
					C_AddOns.EnableAddOn("Leatrix_Maps")
				end
			end

		elseif event == "PLAYER_LOGIN" then
			-- Run main function
			LeaMapsLC:MainFunc()

		elseif event == "PLAYER_LOGOUT" and not LeaMapsLC["NoSaveSettings"] then
			-- Mechanics
			LeaMapsDB["SimpleMapFrame"] = LeaMapsLC["SimpleMapFrame"]
			LeaMapsDB["UnlockMap"] = LeaMapsLC["UnlockMap"]
			LeaMapsDB["ScaleWorldMap"] = LeaMapsLC["ScaleWorldMap"]
			LeaMapsDB["MapScale"] = LeaMapsLC["MapScale"]
			LeaMapsDB["MaxMapScale"] = LeaMapsLC["MaxMapScale"]
			LeaMapsDB["HideBlackoutFrame"] = LeaMapsLC["HideBlackoutFrame"]
			LeaMapsDB["ShowZoneMenu"] = LeaMapsLC["ShowZoneMenu"]
			LeaMapsDB["AddonLanguage"] = LeaMapsLC["AddonLanguage"]
			LeaMapsDB["MapTheme"] = LeaMapsLC["MapTheme"]
			LeaMapsDB["GemBest"] = LeaMapsLC["GemBest"]
			LeaMapsDB["GemGame"] = LeaMapsLC.GemSaveText and LeaMapsLC.GemSaveText() or LeaMapsLC["GemGame"] or ""
			LeaMapsDB["GemMute"] = LeaMapsLC["GemMute"]
			LeaMapsDB["NoMapFade"] = LeaMapsLC["NoMapFade"]
			LeaMapsDB["NoMapEmote"] = LeaMapsLC["NoMapEmote"]
			LeaMapsDB["AutoChangeZones"] = LeaMapsLC["AutoChangeZones"]
			LeaMapsDB["NoFilterResetBtn"] = LeaMapsLC["NoFilterResetBtn"]

			LeaMapsDB["MapPosA"] = LeaMapsLC["MapPosA"]
			LeaMapsDB["MapPosR"] = LeaMapsLC["MapPosR"]
			LeaMapsDB["MapPosX"] = LeaMapsLC["MapPosX"]
			LeaMapsDB["MapPosY"] = LeaMapsLC["MapPosY"]
			LeaMapsDB["MaxMapPosA"] = LeaMapsLC["MaxMapPosA"]
			LeaMapsDB["MaxMapPosR"] = LeaMapsLC["MaxMapPosR"]
			LeaMapsDB["MaxMapPosX"] = LeaMapsLC["MaxMapPosX"]
			LeaMapsDB["MaxMapPosY"] = LeaMapsLC["MaxMapPosY"]

			-- Elements
			LeaMapsDB["RevealMap"] = LeaMapsLC["RevealMap"]
			LeaMapsDB["RevTint"] = LeaMapsLC["RevTint"]
			LeaMapsDB["RevTintR"] = LeaMapsLC["RevTintR"]
			LeaMapsDB["RevTintG"] = LeaMapsLC["RevTintG"]
			LeaMapsDB["RevTintB"] = LeaMapsLC["RevTintB"]
			LeaMapsDB["RevTintA"] = LeaMapsLC["RevTintA"]
			LeaMapsDB["ShowIcons"] = LeaMapsLC["ShowIcons"]
			LeaMapsDB["ShowCoords"] = LeaMapsLC["ShowCoords"]
			LeaMapsDB["ShowDiscoveryAreas"] = LeaMapsLC["ShowDiscoveryAreas"]
			LeaMapsDB["ShowGamesButton"] = LeaMapsLC["ShowGamesButton"]
			LeaMapsDB["DiscoveryShowExplored"] = LeaMapsLC["DiscoveryShowExplored"]
			LeaMapsDB["DiscoveryRemember"] = LeaMapsLC["DiscoveryRemember"]
			LeaMapsDB["DiscoveryAreasOn"] = LeaMapsLC["DiscoveryRemember"] == "On" and LeaMapsLC["DiscoveryAreasOn"] or nil
			LeaMapsDB["EnhancePlayerIcons"] = LeaMapsLC["EnhancePlayerIcons"]
			LeaMapsDB["PlayerArrowPercent"] = LeaMapsLC["PlayerArrowPercent"]
			LeaMapsDB["GroupIconPercent"] = LeaMapsLC["GroupIconPercent"]
			for _, k in ipairs({"DiscUnexR", "DiscUnexG", "DiscUnexB", "DiscUnexA", "DiscExpR", "DiscExpG", "DiscExpB", "DiscExpA"}) do
				LeaMapsDB[k] = LeaMapsLC[k]
			end
			LeaMapsDB["CoordsBackground"] = LeaMapsLC["CoordsBackground"]
			LeaMapsDB["HideTownCity"] = LeaMapsLC["HideTownCity"]

			-- More
			LeaMapsDB["EnhanceBattleMap"] = LeaMapsLC["EnhanceBattleMap"]
			LeaMapsDB["UnlockBattlefield"] = LeaMapsLC["UnlockBattlefield"]
			LeaMapsDB["BattleGroupIconSize"] = LeaMapsLC["BattleGroupIconSize"]
			LeaMapsDB["BattlePlayerArrowSize"] = LeaMapsLC["BattlePlayerArrowSize"]
			LeaMapsDB["BattleMapOpacity"] = LeaMapsLC["BattleMapOpacity"]
			LeaMapsDB["BattleMapA"] = LeaMapsLC["BattleMapA"]
			LeaMapsDB["BattleMapR"] = LeaMapsLC["BattleMapR"]
			LeaMapsDB["BattleMapX"] = LeaMapsLC["BattleMapX"]
			LeaMapsDB["BattleMapY"] = LeaMapsLC["BattleMapY"]

			LeaMapsDB["ShowMinimapIcon"] = LeaMapsLC["ShowMinimapIcon"]
			LeaMapsDB["SetKeybindings"] = LeaMapsLC["SetKeybindings"]
			LeaMapsDB["KeyBindToggle"] = LeaMapsLC["KeyBindToggle"]

			-- Panel
			LeaMapsDB["MainPanelA"] = LeaMapsLC["MainPanelA"]
			LeaMapsDB["MainPanelR"] = LeaMapsLC["MainPanelR"]
			LeaMapsDB["MainPanelX"] = LeaMapsLC["MainPanelX"]
			LeaMapsDB["MainPanelY"] = LeaMapsLC["MainPanelY"]
			LeaMapsDB["LeaStartPage"] = LeaMapsLC["LeaStartPage"]
			LeaMapsDB["MapsPanelScale"] = LeaMapsLC["MapsPanelScale"]
			LeaMapsDB["MapsPanelAlpha"] = LeaMapsLC["MapsPanelAlpha"]

		end
	end)

	----------------------------------------------------------------------
	-- L40: Panel
	----------------------------------------------------------------------

	-- Create the panel
	local PageF = CreateFrame("Frame", LeaMapsLC:CreateRandomName(), UIParent)

	-- Make it a system frame
	table.insert(UISpecialFrames, PageF:GetName())

	-- Set frame parameters (same size as the Leatrix Plus panel)
	LeaMapsLC["PageF"] = PageF
	PageF:SetSize(570, 370)
	PageF:Hide()
	PageF:SetFrameStrata("FULLSCREEN_DIALOG")
	PageF:SetFrameLevel(20)
	PageF:SetClampedToScreen(true)
	PageF:EnableMouse(true)
	PageF:SetMovable(true)
	PageF:RegisterForDrag("LeftButton")
	PageF:SetScript("OnDragStart", PageF.StartMoving)
	PageF:SetScript("OnDragStop", function()
		PageF:StopMovingOrSizing()
		LeaMapsLC:SnapFrameToPixels(PageF) -- (the panel on whole screen pixels, so its edges are sharp; its place is saved below)
		PageF:SetUserPlaced(false)
		-- Save panel position
		LeaMapsLC["MainPanelA"], void, LeaMapsLC["MainPanelR"], LeaMapsLC["MainPanelX"], LeaMapsLC["MainPanelY"] = PageF:GetPoint()
	end)

	-- Add background color
	PageF.t = PageF:CreateTexture(nil, "BACKGROUND")
	PageF.t:SetAllPoints()
	PageF.t:SetColorTexture(0.05, 0.05, 0.05, 0.9)

	-- Add textures (footer, options area and menu area, as in Leatrix Plus)
	LeaMapsLC:CreateBar("FootTexture", PageF, 570, 48, "BOTTOM", 0.5, 0.5, 0.5, 1.0, "Interface\\ACHIEVEMENTFRAME\\UI-GuildAchievement-Parchment-Horizontal-Desaturated.png")
	LeaMapsLC:CreateBar("MainTexture", PageF, 440, 323, "TOPRIGHT", 0.7, 0.7, 0.7, 0.7, "Interface\\ACHIEVEMENTFRAME\\UI-GuildAchievement-Parchment-Horizontal-Desaturated.png")
	LeaMapsLC:CreateBar("MenuTexture", PageF, 130, 323, "TOPLEFT", 0.7, 0.7, 0.7, 0.7, "Interface\\ACHIEVEMENTFRAME\\UI-GuildAchievement-Parchment-Horizontal-Desaturated.png")

	-- Set panel position when shown and show the last options page if no page is showing
	PageF:SetScript("OnShow", function()
		PageF:ClearAllPoints()
		PageF:SetPoint(LeaMapsLC["MainPanelA"], UIParent, LeaMapsLC["MainPanelR"], LeaMapsLC["MainPanelX"], LeaMapsLC["MainPanelY"])
		LeaMapsLC:SnapFrameToPixels(PageF) -- (the panel on whole screen pixels, so its edges are sharp)
		for i = 0, LeaMapsLC["NumberOfPages"] do
			if LeaMapsLC["Page" .. i]:IsShown() then return end
		end
		LeaMapsLC["Page" .. (LeaMapsLC["LeaStartPage"] or 0)]:Show()
	end)

	-- Edge
	LeaMapsLC:AddPanelEdge(PageF)

	-- Add main title (shown above the menu in the corner)
	PageF.mt = PageF:CreateFontString(nil, 'ARTWORK', 'GameFontNormalLarge')
	PageF.mt:SetPoint('TOPLEFT', 16, -16)
	PageF.mt:SetText("Leatrix Maps")

	-- Add version text (shown underneath the main title)
	PageF.v = PageF:CreateFontString(nil, 'ARTWORK', 'GameFontHighlightSmall')
	PageF.v:SetHeight(32)
	PageF.v:SetPoint('TOPLEFT', PageF.mt, 'BOTTOMLEFT', 0, -8)
	PageF.v:SetPoint('RIGHT', PageF, -32, 0)
	PageF.v:SetJustifyH('LEFT'); PageF.v:SetJustifyV('TOP')
	PageF.v:SetNonSpaceWrap(true); PageF.v:SetText(L["Version"] .. " " .. LeaMapsLC["AddonVer"])

	-- Add reload UI Button
	local reloadb = LeaMapsLC:CreateButton("ReloadUIButton", PageF, "Reload", "BOTTOMRIGHT", -16, 10, 25, "Your UI needs to be reloaded for some of the changes to take effect.|n|nYou don't have to click the reload button immediately but you do need to click it when you are done making changes and you want the changes to take effect.")
	LeaMapsLC:LockItem(reloadb, true)
	reloadb:SetScript("OnClick", ReloadUI)

	reloadb.f = reloadb:CreateFontString(nil, 'ARTWORK', 'GameFontNormalSmall')
	reloadb.f:SetHeight(32)
	reloadb.f:SetPoint('RIGHT', reloadb, 'LEFT', -10, 0)
	reloadb.f:SetText(L["Your UI needs to be reloaded."])
	reloadb.f:Hide()

	-- Add close Button (LeaMapsLC: Custom template)
	local CloseB = LeaMapsLC:CreateCloseButton(PageF, 30, 30, "TOPRIGHT", 0, 0)
	CloseB:SetScript("OnClick", function() PageF:Hide() end)

	----------------------------------------------------------------------
	-- Menu and options pages (as in Leatrix Plus)
	----------------------------------------------------------------------

	-- Function to add a menu button
	function LeaMapsLC:MakeMN(name, text, parent, anchor, x, y, width, height)

		local mbtn = CreateFrame("Button", nil, parent)
		LeaMapsLC[name] = mbtn
		mbtn:Show()
		mbtn:SetSize(width, height)
		mbtn:SetAlpha(1.0)
		mbtn:SetPoint(anchor, x, y)

		mbtn.t = mbtn:CreateTexture(nil, "BACKGROUND")
		mbtn.t:SetAllPoints()
		mbtn.t:SetColorTexture(0.3, 0.3, 0.00, 0.8)
		mbtn.t:SetAlpha(0.7)
		mbtn.t:Hide()

		mbtn.s = mbtn:CreateTexture(nil, "BACKGROUND")
		mbtn.s:SetAllPoints()
		mbtn.s:SetColorTexture(0.3, 0.3, 0.00, 0.8)
		mbtn.s:Hide()

		mbtn.f = mbtn:CreateFontString(nil, 'ARTWORK', 'GameFontNormal')
		mbtn.f:SetPoint('LEFT', 16, 0)
		mbtn.f:SetText(L[text])

		mbtn:SetScript("OnEnter", function()
			mbtn.t:Show()
		end)

		mbtn:SetScript("OnLeave", function()
			mbtn.t:Hide()
		end)

		return mbtn, mbtn.s

	end

	-- Function to create an options page
	function LeaMapsLC:MakePage(name, title, menu, menuname, menuparent, menuanchor, menux, menuy, menuwidth, menuheight)

		-- Create frame
		local oPage = CreateFrame("Frame", nil, LeaMapsLC["PageF"])
		LeaMapsLC[name] = oPage
		oPage:SetAllPoints(LeaMapsLC["PageF"])
		oPage:Hide()

		-- Add page title
		oPage.s = oPage:CreateFontString(nil, 'ARTWORK', 'GameFontNormalLarge')
		oPage.s:SetPoint('TOPLEFT', 146, -16)
		oPage.s:SetText(L[title])

		-- Add menu item and highlight it while the page is showing
		if menu then
			LeaMapsLC[menu], LeaMapsLC[menu .. ".s"] = LeaMapsLC:MakeMN(menu, menuname, menuparent, menuanchor, menux, menuy, menuwidth, menuheight)
			oPage:SetScript("OnShow", function() LeaMapsLC[menu .. ".s"]:Show() end)
			oPage:SetScript("OnHide", function() LeaMapsLC[menu .. ".s"]:Hide() end)
		end

		return oPage

	end

	-- Create options pages
	LeaMapsLC["NumberOfPages"] = 3
	LeaMapsLC:MakePage("Page0", "Home"		, "LeaMapsNav0", "Home"		, PageF, "TOPLEFT", 16, -72, 112, 20)
	LeaMapsLC:MakePage("Page1", "Map"		, "LeaMapsNav1", "Map"		, PageF, "TOPLEFT", 16, -112, 112, 20)
	LeaMapsLC:MakePage("Page2", "Elements"	, "LeaMapsNav2", "Elements"	, PageF, "TOPLEFT", 16, -132, 112, 20)
	LeaMapsLC:MakePage("Page3", "Settings"	, "LeaMapsNav3", "Settings"	, PageF, "TOPLEFT", 16, -172, 112, 20)

	-- Page navigation (the page is remembered and shown the next time the panel is opened)
	for i = 0, LeaMapsLC["NumberOfPages"] do
		LeaMapsLC["LeaMapsNav" .. i]:SetScript("OnClick", function()
			for j = 0, LeaMapsLC["NumberOfPages"] do
				LeaMapsLC["Page" .. j]:Hide()
			end
			LeaMapsLC["Page" .. i]:Show()
			LeaMapsLC["LeaStartPage"] = i
		end)
	end

	-- Home
	LeaMapsLC:MakeTx(LeaMapsLC["Page0"], "Welcome to Leatrix Maps.", 146, -72)
	LeaMapsLC:MakeWD(LeaMapsLC["Page0"], "To begin, choose an options page.", 146, -92)
	LeaMapsLC:MakeTx(LeaMapsLC["Page0"], "Support", 146, -132)
	LeaMapsLC:MakeWD(LeaMapsLC["Page0"], "curseforge.com/wow/addons/leatrix-maps", 146, -152)

	-- Map
	LeaMapsLC:MakeTx(LeaMapsLC["Page1"], "Frame", 146, -72)
	LeaMapsLC:MakeCB(LeaMapsLC["Page1"], "SimpleMapFrame", "Use simple map frame", 146, -92, true, "If checked, the map will use a simple frame with a compact title bar.")
	LeaMapsLC:MakeCB(LeaMapsLC["Page1"], "UnlockMap", "Unlock map frame", 146, -112, false, "If checked, you will be able to move the map.|n|nThe map position will be saved separately for the maximised and windowed maps.|n|nIf unchecked, the map will stay where you put it but cannot be moved.  To put the map back in its default position, click Reset map layout at the bottom left of the panel (this also resets the map scale).")
	LeaMapsLC:MakeCB(LeaMapsLC["Page1"], "ScaleWorldMap", "Scale the map", 146, -132, false, "If checked, you will be able to scale the map.")
	LeaMapsLC:MakeCB(LeaMapsLC["Page1"], "HideBlackoutFrame", "Hide blackout frame", 146, -152, false, "If checked, the blackout frame will be hidden.")

	LeaMapsLC:MakeTx(LeaMapsLC["Page1"], "More", 146, -192)
	LeaMapsLC:MakeCB(LeaMapsLC["Page1"], "AutoChangeZones", "Auto change zones", 146, -212, false, "If checked, when your character changes zones while the map is showing your zone, the map will change to the new zone.")
	LeaMapsLC:MakeCB(LeaMapsLC["Page1"], "NoMapFade", "Disable map fade", 146, -232, false, "If checked, the map will not fade while your character is moving.")
	LeaMapsLC:MakeCB(LeaMapsLC["Page1"], "NoMapEmote", "Disable reading emote", 146, -252, false, "If checked, your character will not perform the reading emote when you open the map.")
	LeaMapsLC:MakeCB(LeaMapsLC["Page1"], "NoFilterResetBtn", "Hide filter reset button", 146, -272, false, "If checked, the world map filter reset button will be hidden.")

	-- Elements
	LeaMapsLC:MakeTx(LeaMapsLC["Page2"], "Overlays", 146, -72)
	LeaMapsLC:MakeCB(LeaMapsLC["Page2"], "RevealMap", "Show unexplored areas", 146, -92, false, "If checked, unexplored areas of the map will be shown on the world map and the battlefield map.")
	LeaMapsLC:MakeCB(LeaMapsLC["Page2"], "ShowCoords", "Show coordinates", 146, -112, false, "If checked, coordinates will be shown.")
	LeaMapsLC:MakeCB(LeaMapsLC["Page2"], "ShowIcons", "Show additional icons", 146, -132, false, "If checked, additional icons (such as portals) will be shown.")
	LeaMapsLC:MakeCB(LeaMapsLC["Page2"], "HideTownCity", "Hide town and city icons", 146, -152, false, "If checked, town and city icons will not be shown on the continent maps.")

	LeaMapsLC:MakeTx(LeaMapsLC["Page2"], "Extras", 146, -192)
	LeaMapsLC:MakeCB(LeaMapsLC["Page2"], "ShowDiscoveryAreas", "Show discovery button", 146, -212, false, "If checked, a button will be added to the map which lets you show discovery areas.|n|nStepping inside a discovery area will discover that area and remove the fog of war from that part of the map.  So if you want to fully explore a zone, just go to each of the discovery areas.|n|nBy default, only areas you still need to discover are shown.  You can change this in the configuration panel.")
	LeaMapsLC:MakeCB(LeaMapsLC["Page2"], "ShowGamesButton", "Show Gemfall button", 146, -232, false, "If checked, a button will be added to the map which lets you play Gemfall on the map, with any map theme or the default map.|n|nGemfall is the gem game from the Gamer map theme, which you can choose when using the simple map frame.|n|nGreat for passing the time in a queue, on a long flight path or a slow boat, or while the tank says 'brb' and vanishes for ten minutes.")
	LeaMapsLC:MakeCB(LeaMapsLC["Page2"], "EnhancePlayerIcons", "Enhance player icons", 146, -252, false, "If checked, you will be able to change the size of your player arrow and the group member icons on the world map.")

	-- Etched drawings on the right side of the Map and Elements pages (gold lines added to the background, the strength is
	-- set with SetAlpha).  Each drawing is 300 by 300 and runs off the right edge of the panel and the top of the footer,
	-- so only the part inside the panel is shown.  The drawings are in the bottom left quarter of Leatrix_Maps_Etchings.blp
	-- (2048x2048, the Settings page gears are in the bottom right quarter): the compass rings, the lighthouse, the Home page
	-- frame and the compass rose (drawn smaller with a clear margin round it so it can be turned with SetTexCoord without
	-- showing its neighbours), with the lighthouse's beam and ship under the Home page frame.  Positions below are worked out
	-- in the drawings' own 0 to 1 square and moved into that quarter.  The rose sways slowly like a compass card, and the
	-- lighthouse's light turns while a ship sails past.  They only move while their page is showing.
	do
		local size, x, y = 300, 345, -75 -- Drawing size and its top left corner on the page
		local showW, showH = 570 - x, 322 + y -- Part inside the panel (the panel is 570 wide and the footer starts at 322)
		local u, v = showW / size, showH / size
		local strength = 0.35 -- How bright the lines are
		local file = "Interface\\AddOns\\Leatrix_Maps\\Leatrix_Maps_Etchings.blp"
		local sin, cos, sqrt, pi = math.sin, math.cos, math.sqrt, math.pi

		-- Still parts (cropped with SetTexCoord, the page frames don't clip)
		for page, left in pairs({Page1 = 0, Page2 = 0.5}) do
			local etch = LeaMapsLC[page]:CreateTexture(nil, "BACKGROUND")
			etch:SetTexture(file)
			etch:SetTexCoord(left / 2, (left + 0.5 * u) / 2, 0.5, 0.5 + 0.25 * v)
			etch:SetBlendMode("ADD")
			etch:SetAlpha(strength)
			etch:SetSize(showW, showH)
			etch:SetPoint("TOPLEFT", x, y)
		end

		-- Compass rose (turned with SetTexCoord, inside a frame that clips it to the part inside the panel)
		do
			local page = LeaMapsLC["Page1"]
			local clip = CreateFrame("Frame", nil, page)
			clip:SetPoint("TOPLEFT", x, y)
			clip:SetSize(showW, showH)
			clip:SetClipsChildren(true)
			clip:SetFrameLevel(page:GetFrameLevel())
			local holder = CreateFrame("Frame", nil, clip)
			holder:SetPoint("TOPLEFT")
			holder:SetSize(size, size)
			local rose = holder:CreateTexture(nil, "BACKGROUND")
			rose:SetTexture(file)
			rose:SetBlendMode("ADD")
			rose:SetAlpha(strength)
			rose:SetAllPoints()
			local swing, period, t = math.rad(25), 30, 0 -- How far it sways each way and seconds for one sway there and back
			local roseX, roseY, roseHalf = 0.375, 0.875, 362 / 4096 -- Middle of the rose and half its width in the texture
			-- Function to turn the rose (the corners of the picture are turned round the middle of the rose)
			local function SetRoseAngle(a)
				local c, s = cos(a) * roseHalf, sin(a) * roseHalf
				rose:SetTexCoord(roseX - c + s, roseY - s - c, roseX - c - s, roseY - s + c, roseX + c + s, roseY + s - c, roseX + c - s, roseY + s + c)
			end
			SetRoseAngle(0)
			page:HookScript("OnUpdate", function(self, elapsed)
				t = (t + elapsed) % period
				SetRoseAngle(swing * sin(t / period * 2 * pi))
			end)
		end

		-- Lighthouse light turning and a ship sailing past (Elements page).  The beam and the ship are in the drawings'
		-- texture under the Home page drawing.  The beam is seen from the side, so it sweeps out to one side, shrinks as it
		-- turns towards you (the lamp flares) and sweeps out to the other side.  The ship bobs and rocks as it sails along
		-- the horizon and fades in and out with the drawing.
		do
			local page = LeaMapsLC["Page2"]
			local atlasSize, atlasTop = 2048, 1024 -- Size of the texture and where the drawings start in it (pixels)
			local function Coords(px, py, pw, ph) -- Texture coordinates of a part of the drawings (in pixels of the drawings)
				return px / atlasSize, (px + pw) / atlasSize, (atlasTop + py) / atlasSize, (atlasTop + py + ph) / atlasSize
			end

			-- Frame that clips the moving parts to the part of the drawing inside the panel
			local clip = CreateFrame("Frame", nil, page)
			clip:SetPoint("TOPLEFT", x, y)
			clip:SetSize(showW, showH)
			clip:SetClipsChildren(true)
			clip:SetFrameLevel(page:GetFrameLevel())

			-- Function to get how strongly the drawing shows at a point (it fades out from the middle)
			local function DrawingFade(dx, dy)
				local du, dv = dx / size - 0.40, -dy / size - 0.40
				return math.min(math.max((0.50 - sqrt(du * du + dv * dv)) / 0.20, 0), 1) ^ 1.5
			end

			-- Lamp, beam and glow
			local lampX, lampY = 0.282 * size, -0.183 * size -- Lamp on the drawing (from the top left corner)
			local beamLen, beamHeight, turn = 150, 30, 10 -- Longest beam, beam height and seconds for one turn
			local beamL, beamR, beamT, beamB = Coords(128, 944, 320, 64)
			local beam = clip:CreateTexture(nil, "BACKGROUND", nil, 2)
			beam:SetTexture(file)
			beam:SetBlendMode("ADD")
			beam:SetHeight(beamHeight)
			local glow = clip:CreateTexture(nil, "BACKGROUND", nil, 3)
			glow:SetTexture("Interface\\CHARACTERFRAME\\TempPortraitAlphaMask")
			glow:SetVertexColor(1, 0.82, 0)
			glow:SetBlendMode("ADD")
			glow:SetPoint("CENTER", clip, "TOPLEFT", lampX, lampY)

			-- Ship (turned with SetTexCoord to rock it, like the compass rose)
			local shipSize, sail, waterY = 46, 80, -0.548 * size -- Ship size, seconds to sail across and the waterline
			local shipX0, shipX1 = 0.50 * size, 0.86 * size -- Where the ship starts and ends (its middle)
			local shipCX, shipCY, shipHalf = (16 + 42) / atlasSize, (atlasTop + 936 + 42) / atlasSize, 42 / atlasSize
			local ship = clip:CreateTexture(nil, "BACKGROUND", nil, 2)
			ship:SetTexture(file)
			ship:SetBlendMode("ADD")
			ship:SetSize(shipSize, shipSize)

			-- Function to rock the ship (the corners of the picture are turned round its middle)
			local function SetShipAngle(a)
				local c, s = cos(a) * shipHalf, sin(a) * shipHalf
				ship:SetTexCoord(shipCX - c + s, shipCY - s - c, shipCX - c - s, shipCY - s + c, shipCX + c + s, shipCY + s - c, shipCX + c - s, shipCY + s + c)
			end

			-- Function to move the light and the ship
			local beamTime, shipTime = 0, 0
			local function Animate()
				-- Beam (sweeps out to the right, back through the lamp and out to the left)
				local a = beamTime / turn * 2 * pi
				local across, towards = cos(a), sin(a)
				local length = beamLen * math.abs(across)
				local facing = math.max(towards, 0)
				if length < 2 then
					beam:Hide()
				else
					beam:ClearAllPoints()
					if across > 0 then
						beam:SetPoint("LEFT", clip, "TOPLEFT", lampX, lampY)
						beam:SetTexCoord(beamL, beamR, beamT, beamB)
					else
						beam:SetPoint("RIGHT", clip, "TOPLEFT", lampX, lampY)
						beam:SetTexCoord(beamR, beamL, beamT, beamB)
					end
					beam:SetWidth(length)
					beam:SetAlpha(strength * (0.35 + 0.65 * facing))
					beam:Show()
				end
				-- Lamp (flares as the light turns towards you)
				local flare = facing ^ 6
				glow:SetSize(8 + 10 * flare, 8 + 10 * flare)
				glow:SetAlpha(math.min(strength * (0.8 + 1.6 * flare), 1))
				-- Ship (bobs, rocks and fades in and out at the ends)
				local f = shipTime / sail
				local sx = shipX0 + (shipX1 - shipX0) * f
				local sy = waterY + 1.2 * sin(shipTime * 1.7)
				ship:ClearAllPoints()
				ship:SetPoint("TOPLEFT", clip, "TOPLEFT", sx - shipSize / 2, sy + shipSize * (392 / 512))
				SetShipAngle(math.rad(3) * sin(shipTime * 1.1))
				ship:SetAlpha(strength * DrawingFade(sx, sy) * math.min(f / 0.08, (1 - f) / 0.08, 1))
			end
			Animate()

			-- Move them while the Elements page is showing (OnUpdate only runs while the page is shown)
			page:HookScript("OnUpdate", function(self, elapsed)
				beamTime = (beamTime + elapsed) % turn
				shipTime = (shipTime + elapsed) % sail
				Animate()
			end)
		end
	end

	-- Etched drawing on the Home page (an armillary globe and stars).  The rings, band and stars are one texture and the
	-- globe itself is 384 pictures of it turning (less than one degree apart, 20 across and 20 down), shown in turn and faded
	-- smoothly between so it spins slowly.  The drawing runs off the right edge of the panel and the top of the footer
	-- and fades out towards the welcome text.
	do
		local page = LeaMapsLC["Page0"]
		local strength = 0.35 -- How bright the lines are
		local floor = math.floor

		-- Rings, band and stars (the globe's space is left empty)
		local home = page:CreateTexture(nil, "BACKGROUND")
		home:SetTexture("Interface\\AddOns\\Leatrix_Maps\\Leatrix_Maps_Etchings.blp")
		home:SetTexCoord(0, 0.25, 0.75, 0.75 + 414 / 2048) -- (the drawing is 512 by 414, below the compass in the drawings' quarter)
		home:SetBlendMode("ADD")
		home:SetAlpha(strength)
		home:SetSize(330, 267)
		home:SetPoint("TOPLEFT", 240, -55)

		-- Turning globe (two textures so each picture can fade into the next)
		local frames, period = 384, 120 -- Pictures and seconds for one turn
		local perRow, cell = 20, 204 / 4096 -- Pictures per row and the size of one picture in the texture
		local globeA, globeB = page:CreateTexture(nil, "BACKGROUND", nil, 1), page:CreateTexture(nil, "BACKGROUND", nil, 1)
		for i, t in ipairs({globeA, globeB}) do
			t:SetTexture("Interface\\AddOns\\Leatrix_Maps\\Leatrix_Maps_Globe.blp")
			t:SetBlendMode("ADD")
			t:SetSize(208, 208)
			t:SetPoint("TOPLEFT", 351, -111)
		end

		-- Function to show a picture on a texture
		local function SetPicture(t, n)
			local col, row = n % perRow, floor(n / perRow)
			t:SetTexCoord(col * cell, (col + 1) * cell, row * cell, (row + 1) * cell)
		end

		-- Turn the globe while the Home page is showing (OnUpdate only runs while the page is shown)
		local spin, shown = 0, -1
		page:HookScript("OnUpdate", function(self, elapsed)
			spin = (spin + elapsed) % period
			local pos = spin / period * frames
			local n = floor(pos)
			if n ~= shown then
				shown = n
				SetPicture(globeA, n)
				SetPicture(globeB, (n + 1) % frames)
			end
			local blend = pos - n
			globeA:SetAlpha(strength * (1 - blend))
			globeB:SetAlpha(strength * blend)
		end)
	end

	-- Etched drawing on the Settings page: three big gears turning together (each one is turned with SetTexCoord like
	-- the compass rose, at a speed that suits its number of teeth, and they start with their teeth meshed).  The gears are in
	-- the quarter of the texture next to the drawings.  They only move while the Settings page is showing.
	do
		local file = "Interface\\AddOns\\Leatrix_Maps\\Leatrix_Maps_Etchings.blp"
		local atlasSize, atlasTop = 2048, 1024 -- Size of the texture and where the drawings start in it (pixels)
		local strength = 0.35 -- How bright the lines are
		local sin, cos, pi, atan2 = math.sin, math.cos, math.pi, math.atan2
		local function Coords(px, py, pw, ph) -- Texture coordinates of a part of the drawings (in pixels of the drawings)
			return px / atlasSize, (px + pw) / atlasSize, (atlasTop + py) / atlasSize, (atlasTop + py + ph) / atlasSize
		end

		-- Gears (Settings page, big enough to run off the right edge and the bottom of the panel like the Map page compass, so
		-- parts of them are under the settings, they're in the bottom right quarter of the drawings' texture)
		do
			local page = LeaMapsLC["Page3"]
			local gearLeft = 1024 -- Where the gears start in the texture (pixels, they're drawn one texture pixel for each page pixel)
			local turn = 60 -- Seconds for one turn of the big gear

			-- Frame that clips the gears to the panel (above the footer)
			local clip = CreateFrame("Frame", nil, page)
			clip:SetPoint("TOPLEFT", 300, -60)
			clip:SetSize(270, 262)
			clip:SetClipsChildren(true)
			clip:SetFrameLevel(page:GetFrameLevel())

			-- Middle of each gear in the texture, half the square that's turned (pixels), teeth and its middle on the page
			local gears = {
				{tx = 124, ty = 124, half = 87, teeth = 24, x = 522, y = -292},
				{tx = 340, ty = 84, half = 58, teeth = 16, x = 392.6, y = -301, parent = 1},
				{tx = 310, ty = 230, half = 38, teeth = 10, x = 555.5, y = -185.8, parent = 1},
			}

			-- Each tooth is in the middle of its slot at 0.29 of the slot, so a gap is in the middle at 0.79
			for i, gear in ipairs(gears) do
				local t = clip:CreateTexture(nil, "BACKGROUND")
				t:SetTexture(file)
				t:SetBlendMode("ADD")
				t:SetAlpha(strength * 0.8) -- (a little fainter as the gears are under the settings)
				t:SetSize(gear.half * 2, gear.half * 2)
				t:SetPoint("CENTER", page, "TOPLEFT", gear.x, gear.y)
				gear.tex, gear.cx, gear.cy, gear.h = t, (gearLeft + gear.tx) / atlasSize, (atlasTop + gear.ty) / atlasSize, gear.half / atlasSize
				local parent = gears[gear.parent]
				if parent then
					-- Turns the other way, faster for fewer teeth, and starts with a gap where the parent's tooth is
					gear.speed = -parent.speed * parent.teeth / gear.teeth
					local toward = atan2(gear.x - parent.x, gear.y - parent.y) -- Direction from the parent (clockwise from up)
					local slot, childSlot = 2 * pi / parent.teeth, 2 * pi / gear.teeth
					local along = ((toward - parent.start) / slot - 0.29) % 1
					gear.start = toward + pi - (0.79 - along) * childSlot
				else
					gear.speed, gear.start = 2 * pi / turn, 0
				end
			end

			-- Function to turn a gear clockwise by an angle (the corners of its square are turned round its middle)
			local function SetGearAngle(gear, angle)
				local c, s = cos(-angle) * gear.h, sin(-angle) * gear.h
				local cx, cy = gear.cx, gear.cy
				gear.tex:SetTexCoord(cx - c + s, cy - s - c, cx - c - s, cy - s + c, cx + c + s, cy + s - c, cx + c - s, cy + s + c)
			end

			-- Function to turn the gears
			local time = 0
			local function Turn()
				for i, gear in ipairs(gears) do
					SetGearAngle(gear, gear.start + gear.speed * time)
				end
			end
			Turn()
			page:HookScript("OnUpdate", function(self, elapsed)
				time = (time + elapsed) % (turn * 10) -- (all three gears are back where they started after ten turns of the big one: 15 and 24 turns of the others)
				Turn()
			end)
		end
	end

	-- Enhance battlefield map (an option on the Map page with its settings in a configuration panel opened with its
	-- cogwheel, the option needs a reload so the cogwheel is locked until then; the preview is added to the panel with the
	-- option)
	LeaMapsLC:MakeCB(LeaMapsLC["Page1"], "EnhanceBattleMap", "Enhance battlefield map", 146, -292, true, "If checked, you will be able to customise the battlefield map.")

	do
		local battlePanel = LeaMapsLC:CreatePanel("Enhance battlefield map", "battlePanel")
		LeaMapsLC["BattlePanel"] = battlePanel

		-- Settings (the preview on the right shows the player arrow, group icons and map opacity)
		LeaMapsLC:MakeTx(battlePanel, "Settings", 16, -72)
		LeaMapsLC:MakeCB(battlePanel, "UnlockBattlefield", "Unlock battlefield map", 16, -92, false, "If checked, you can move the battlefield map by dragging any of its borders.|n|nYou can reset the position of the battlefield map with the reset button in the configuration panel.")
		LeaMapsLC:MakeSL(battlePanel, "BattlePlayerArrowSize", "Player Arrow", "Drag to set the player arrow size.", 12, 48, 1, 30, -142, "%.0f")
		LeaMapsLC:MakeSL(battlePanel, "BattleGroupIconSize", "Group Icons", "Drag to set the group icon size.", 8, 32, 1, 30, -192, "%.0f")
		LeaMapsLC:MakeSL(battlePanel, "BattleMapOpacity", "Map Opacity", "Drag to set the battlefield map opacity.", 0.1, 1, 0.1, 30, -242, "%.0f")

		-- Cogwheel
		LeaMapsLC:CfgBtn("EnhanceBattleMapBtn", LeaMapsCB["EnhanceBattleMap"])

		-- Back to Main Menu button click
		battlePanel.b:HookScript("OnClick", function()
			battlePanel:Hide()
			LeaMapsLC["PageF"]:Show()
		end)

		-- Reset button tooltip (it also resets the battlefield map position)
		battlePanel.r.tiptext = L["Click to reset the settings on this page."] .. "|n|n" .. L["This also puts the battlefield map back in its default position."]

		-- Reset button click (the sliders go back to their defaults, and the battlefield map goes back to its default position)
		battlePanel.r:HookScript("OnClick", function()
			LeaMapsCB["BattlePlayerArrowSize"]:SetValue(12)
			LeaMapsCB["BattleGroupIconSize"]:SetValue(8)
			LeaMapsCB["BattleMapOpacity"]:SetValue(1)
			LeaMapsLC["BattleMapA"], LeaMapsLC["BattleMapR"], LeaMapsLC["BattleMapX"], LeaMapsLC["BattleMapY"] = "BOTTOMRIGHT", "BOTTOMRIGHT", -47, 83
			if LeaMapsLC.SetBattleMapPosition then LeaMapsLC.SetBattleMapPosition() end -- (the battlefield map is moved now if it has been set up)
		end)

		-- Show the panel when the cogwheel is clicked
		LeaMapsCB["EnhanceBattleMapBtn"]:HookScript("OnClick", function()
			battlePanel:Show()
			LeaMapsLC["PageF"]:Hide()
		end)
	end

	-- Settings (same layout as Leatrix Plus)
	LeaMapsLC:MakeTx(LeaMapsLC["Page3"], "Addon", 146, -72)
	LeaMapsLC:MakeCB(LeaMapsLC["Page3"], "ShowMinimapIcon", "Show minimap button", 146, -92, false, "If checked, the minimap button will be shown.")

	LeaMapsLC:MakeTx(LeaMapsLC["Page3"], "Miscellaneous", 146, -132)
	LeaMapsLC:MakeCB(LeaMapsLC["Page3"], "SetKeybindings", "Set keybindings", 146, -152, false, "If checked, you can set a key to toggle the Leatrix Maps options panel.")

	LeaMapsLC:CreateDropdown("AddonLanguage", "Language", 146, "TOPLEFT", LeaMapsLC["Page3"], "TOPLEFT", 340, -92, true, {{L["Automatic"], 1}, {L["English"], 2}, {L["Deutsch"], 3}, {L["Español (EU)"], 4}, {L["Español (AL)"], 5}, {L["Français"], 6}, {L["Italiano"], 7}, {L["Português"], 8}, {L["Русский"], 9}, {L["한국어"], 10}, {L["简体中文"], 11}, {L["繁體中文"], 12}}, "Choose the language for Leatrix Maps.|n|nIf you choose Automatic, the language of the game will be used.")

	LeaMapsLC:MakeTx(LeaMapsLC["Page3"], "Scale", 340, -142)
	LeaMapsLC:MakeSL(LeaMapsLC["Page3"], "MapsPanelScale", "", "Drag to set the scale of the Leatrix Maps panel.", 1, 2, 0.1, 340, -162, "%.1f")
	LeaMapsCB["MapsPanelScale"].tiptitle = L["Scale"] -- (the slider has no label of its own, the heading above it names it)

	LeaMapsLC:MakeTx(LeaMapsLC["Page3"], "Transparency", 340, -202)
	LeaMapsLC:MakeSL(LeaMapsLC["Page3"], "MapsPanelAlpha", "", "Drag to set the transparency of the Leatrix Maps panel.", 0, 1, 0.1, 340, -222, "%.1f")
	LeaMapsCB["MapsPanelAlpha"].tiptitle = L["Transparency"]

	LeaMapsLC:CfgBtn("SimpleMapFrameBtn", LeaMapsCB["SimpleMapFrame"])
	LeaMapsLC:CfgBtn("ScaleWorldMapBtn", LeaMapsCB["ScaleWorldMap"])
	LeaMapsLC:CfgBtn("RevTintBtn", LeaMapsCB["RevealMap"])
	LeaMapsLC:CfgBtn("ShowCoordsBtn", LeaMapsCB["ShowCoords"])
	LeaMapsLC:CfgBtn("SetKeybindingsBtn", LeaMapsCB["SetKeybindings"])
	LeaMapsLC:CfgBtn("ShowDiscoveryAreasBtn", LeaMapsCB["ShowDiscoveryAreas"])
	LeaMapsLC:CfgBtn("EnhancePlayerIconsBtn", LeaMapsCB["EnhancePlayerIcons"])

	-- Function to reset the map position and scale (used by the Reset map layout button in the main panel, nothing is
	-- done if the map frame can't be changed)
	LeaMapsLC.ResetMapLayout = function()
		if not LeaMapsLC:CanChangeMap() then return end
		-- Reset saved map position and scale
		LeaMapsLC["MapPosA"], LeaMapsLC["MapPosR"], LeaMapsLC["MapPosX"], LeaMapsLC["MapPosY"] = "TOPLEFT", "TOPLEFT", 16, -94
		LeaMapsLC["MaxMapPosA"], LeaMapsLC["MaxMapPosR"], LeaMapsLC["MaxMapPosX"], LeaMapsLC["MaxMapPosY"] = "CENTER", "CENTER", 0, 0
		LeaMapsLC["MapScale"] = 1.0
		LeaMapsLC["MaxMapScale"] = 1.0
		-- Apply them now
		WorldMapFrame:SetScale(1)
		if LeaMapsLC["UnlockMap"] == "On" or LeaMapsLC.MapPositionSetUp then
			WorldMapFrame:ClearAllPoints()
			if WorldMapFrame:IsMaximized() then
				WorldMapFrame:SetPoint(LeaMapsLC["MaxMapPosA"], UIParent, LeaMapsLC["MaxMapPosR"], LeaMapsLC["MaxMapPosX"], LeaMapsLC["MaxMapPosY"])
			else
				WorldMapFrame:SetPoint(LeaMapsLC["MapPosA"], UIParent, LeaMapsLC["MapPosR"], LeaMapsLC["MapPosX"], LeaMapsLC["MapPosY"])
			end
		end
		-- (the simple map frame's edge and clickable area are sized for the scale and follow the map)
		if LeaMapsLC.RefreshMapLines then LeaMapsLC.RefreshMapLines() end
	end

	-- Reset map layout button (a quiet text button in the bottom-left corner of the main panel which puts the world map back
	-- in its default position and scale, the battlefield map has its own Reset button in its configuration panel)
	do
		local btn = CreateFrame("Button", nil, LeaMapsLC["PageF"])
		btn:SetPoint("BOTTOMLEFT", 16, 10)
		btn:SetHeight(25)
		btn.tiptitle = L["Reset map layout"]
		btn.tiptext = L["Click to reset the position and scale of the world map."]

		-- Function to add a faint background to a button which fades in on hover (returns the function that fades it)
		local function AddHoverBackground(button)
			local bg = button:CreateTexture(nil, "BACKGROUND")
			bg:SetAllPoints()
			bg:SetColorTexture(1, 1, 1, 0.07)
			bg:SetAlpha(0)
			local fade = bg:CreateAnimationGroup()
			local fadeAnim = fade:CreateAnimation("Alpha")
			fadeAnim:SetDuration(0.15)
			return function(alpha)
				fade:Stop()
				fadeAnim:SetFromAlpha(bg:GetAlpha())
				fadeAnim:SetToAlpha(alpha)
				bg:SetAlpha(alpha) -- (the animation shows the fade, the texture keeps the alpha it ends on)
				fade:Play()
			end
		end
		local FadeTo = AddHoverBackground(btn)

		-- Label (grey, lighter on hover; a long translation is cut short)
		btn.f = btn:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
		btn.f:SetPoint("CENTER")
		btn.f:SetWordWrap(false)
		btn.f:SetTextColor(0.6, 0.6, 0.6)
		local function SetLabel(text, maxWidth)
			btn.f:SetWidth(0)
			btn.f:SetText(text)
			local width = math.min(btn.f:GetStringWidth(), maxWidth or 180)
			btn.f:SetWidth(width)
			btn:SetWidth(width + 16)
		end
		SetLabel(L["Reset map layout"])

		-- Quick fade when the label changes (the label fades out, the text changes and it fades back in; the animations
		-- are on the addon's own label)
		local labelText, labelWidth = L["Reset map layout"]
		local fadeOut, fadeIn = btn.f:CreateAnimationGroup(), btn.f:CreateAnimationGroup()
		local fadeOutAnim, fadeInAnim = fadeOut:CreateAnimation("Alpha"), fadeIn:CreateAnimation("Alpha")
		fadeOutAnim:SetToAlpha(0); fadeOutAnim:SetDuration(0.08)
		fadeInAnim:SetFromAlpha(0); fadeInAnim:SetToAlpha(1); fadeInAnim:SetDuration(0.08)
		fadeOut:SetScript("OnFinished", function()
			SetLabel(labelText, labelWidth)
			btn.f:SetAlpha(0)
			fadeIn:Play()
		end)
		fadeIn:SetScript("OnFinished", function()
			btn.f:SetAlpha(1)
		end)

		-- Function to change the label with the fade (a change during the fade uses the latest text)
		local function ChangeLabel(text, maxWidth)
			if text == labelText and not fadeOut:IsPlaying() then return end
			labelText, labelWidth = text, maxWidth
			if not btn:IsVisible() then
				-- Panel is closed so change the label straight away (there's nothing to see)
				fadeOut:Stop(); fadeIn:Stop()
				SetLabel(labelText, labelWidth)
				btn.f:SetAlpha(1)
				return
			end
			if fadeOut:IsPlaying() then return end
			fadeIn:Stop()
			fadeOutAnim:SetFromAlpha(btn.f:GetAlpha())
			fadeOut:Play()
		end

		-- Finish a fade straight away if the panel is closed during it
		btn:SetScript("OnHide", function()
			if fadeOut:IsPlaying() or fadeIn:IsPlaying() then
				fadeOut:Stop(); fadeIn:Stop()
				SetLabel(labelText, labelWidth)
				btn.f:SetAlpha(1)
			end
		end)

		-- Hover look (only while the label shows the button, a message isn't a button so it has no hover look or tooltip)
		local messageShowing = false -- (true while a message is showing)
		local function SetHover(on)
			if on then
				FadeTo(1)
				btn.f:SetTextColor(0.9, 0.9, 0.9)
				LeaMapsLC.TipSee(btn)
			else
				FadeTo(0)
				btn.f:SetTextColor(0.6, 0.6, 0.6)
				if LeaMapsLC.OptionsTooltip:IsOwned(btn) then LeaMapsLC.HideTip() end
			end
		end
		btn:SetScript("OnEnter", function()
			if not messageShowing then SetHover(true) end
		end)
		btn:SetScript("OnLeave", function()
			SetHover(false)
		end)

		-- Confirmation shown next to the button when it's clicked (Sure? Yes No, the reset is cancelled after a few seconds,
		-- or if a message takes the place of the button or the panel is closed)
		local confirm = CreateFrame("Frame", nil, btn)
		confirm:SetPoint("LEFT", btn, "RIGHT", 2, 0)
		confirm:SetHeight(25)
		confirm:Hide()

		-- Cancel the reset after 5 seconds (the time doesn't run out while the pointer is over the confirmation, and starts
		-- again from 5 seconds when the pointer leaves it)
		local confirmCount = 0
		local function StartConfirmTimer()
			confirmCount = confirmCount + 1
			local thisConfirm = confirmCount
			C_Timer.After(5, function()
				if thisConfirm ~= confirmCount or not confirm:IsShown() or confirm:IsMouseOver() then return end
				confirm:Hide()
			end)
		end
		confirm:SetScript("OnShow", StartConfirmTimer)
		confirm:EnableMouse(true) -- (so leaving the Sure? text starts the time again too)
		confirm:SetScript("OnLeave", function()
			if confirm:IsShown() and not confirm:IsMouseOver() then StartConfirmTimer() end
		end)
		confirm.q = confirm:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
		confirm.q:SetPoint("LEFT", 6, 0)
		confirm.q:SetTextColor(0.6, 0.6, 0.6)
		confirm.q:SetText(L["Sure?"])

		-- Function to add a choice (a small text button with the same hover look as the Reset map layout button)
		local function AddChoice(text, anchor, x)
			local choice = CreateFrame("Button", nil, confirm)
			choice:SetHeight(25)
			choice:SetPoint("LEFT", anchor, "RIGHT", x, 0)
			local ChoiceFade = AddHoverBackground(choice)
			choice.f = choice:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
			choice.f:SetPoint("CENTER")
			choice.f:SetTextColor(0.6, 0.6, 0.6)
			choice.f:SetWordWrap(false)
			choice.f:SetText(text)
			local width = math.min(choice.f:GetStringWidth(), 80) -- (a long translation is cut short)
			choice.f:SetWidth(width)
			choice:SetWidth(width + 12)
			choice:SetScript("OnEnter", function() ChoiceFade(1); choice.f:SetTextColor(0.9, 0.9, 0.9) end)
			choice:SetScript("OnLeave", function()
				ChoiceFade(0); choice.f:SetTextColor(0.6, 0.6, 0.6)
				if confirm:IsShown() and not confirm:IsMouseOver() then StartConfirmTimer() end -- (5 seconds from when the pointer leaves)
			end)
			return choice
		end
		local yesBtn = AddChoice(L["Yes"], confirm.q, 4)
		local noBtn = AddChoice(L["No"], yesBtn, 0)
		confirm:SetWidth(6 + confirm.q:GetStringWidth() + 4 + yesBtn:GetWidth() + noBtn:GetWidth())

		-- Cancel the reset when the panel is closed
		btn:HookScript("OnHide", function() confirm:Hide() end)

		-- Messages shown in place of the label (also used by the cogwheels, the options search and the options that wait for
		-- combat to end). A message with a duration shows for a moment; one without stays until it's hidden, and shows
		-- again after a brief message ends. The button can't be clicked while a message is showing.
		local messageCount, briefText, stayText = 0

		-- Function to show the message that should be showing now (or the label), and the hover look if the pointer is over
		-- the button when the label comes back (none while a message is showing)
		local function RefreshLabel()
			local text = briefText or stayText
			local wasShowing = messageShowing
			messageShowing = text ~= nil
			if text then ChangeLabel(text, 280) else ChangeLabel(L["Reset map layout"]) end
			if messageShowing then confirm:Hide() end -- (a message takes the place of the button, so the reset is cancelled)
			if messageShowing ~= wasShowing and btn:IsVisible() and btn:IsMouseOver() then SetHover(not messageShowing) end
		end

		-- Function to show a message
		local function ShowMessage(text, duration)
			if duration then
				messageCount = messageCount + 1
				local thisMessage = messageCount
				briefText = text
				C_Timer.After(duration, function()
					if thisMessage == messageCount then
						briefText = nil
						RefreshLabel()
					end
				end)
			else
				stayText = text
			end
			RefreshLabel()
		end
		LeaMapsLC.ShowPanelMessage = ShowMessage

		-- Function to hide a message that stays (if it's the one given)
		LeaMapsLC.HidePanelMessage = function(text)
			if stayText == text then
				stayText = nil
				RefreshLabel()
			end
		end

		-- Click asks for confirmation (clicking again cancels it), Yes resets the world map and the label says Done for a moment
		-- (nothing is reset in combat, as another addon may have put secure frames on a map)
		btn:SetScript("OnClick", function()
			if messageShowing then return end
			if InCombatLockdown() then
				ShowMessage(L["You cannot do that in combat."], 2)
				return
			end
			confirm:SetShown(not confirm:IsShown())
		end)
		yesBtn:SetScript("OnClick", function()
			confirm:Hide()
			if InCombatLockdown() then
				ShowMessage(L["You cannot do that in combat."], 2)
				return
			end
			LeaMapsLC.ResetMapLayout()
			ShowMessage(L["Done"], 1.5)
		end)
		noBtn:SetScript("OnClick", function()
			confirm:Hide()
		end)
	end

	----------------------------------------------------------------------
	-- Options search (same as Leatrix Plus)
	----------------------------------------------------------------------

	do

		local PageF = LeaMapsLC["PageF"]
		local numPages = LeaMapsLC["NumberOfPages"]
		local rowHeight = 20

		----------------------------------------------------------------------
		-- Results page
		----------------------------------------------------------------------

		local results = CreateFrame("Frame", nil, PageF)
		results:SetAllPoints(PageF)
		results:Hide()

		-- Page title and result count
		results.s = results:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
		results.s:SetPoint("TOPLEFT", 146, -16)
		results.s:SetText(L["Search results"])

		results.c = results:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
		results.c:SetPoint("TOPLEFT", PageF.v, "TOPLEFT", 130, 0)
		results.c:SetJustifyH("LEFT")

		-- Hide results when any options page is shown
		for i = 0, numPages do
			LeaMapsLC["Page" .. i]:HookScript("OnShow", function() results:Hide() end)
		end

		-- Scrolling list
		local backFrame = CreateFrame("Frame", nil, results, "BackdropTemplate")
		backFrame:SetPoint("TOPLEFT", 146, -68)
		backFrame:SetPoint("BOTTOMRIGHT", -16, 58)
		backFrame:SetBackdrop({bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background"})
		backFrame:SetBackdropColor(0, 0, 1, 0.5)

		-- Scroll frame is inset so the rows and their highlight stay inside the darker box
		local scrollFrame = CreateFrame("ScrollFrame", nil, backFrame, "LeaMapsConfigurationPanelScrollFrameTemplate")
		local scrollChild = CreateFrame("Frame", nil, scrollFrame)
		scrollChild:SetSize(1, 1)
		scrollFrame:SetScrollChild(scrollChild)
		scrollFrame:SetPoint("TOPLEFT", 6, -6)
		scrollFrame:SetPoint("BOTTOMRIGHT", -29, 6)
		scrollFrame:SetPanExtent(rowHeight)

		-- Scroll for more message (only shown when the list is longer than the panel)
		local moreMessage = LeaMapsLC:MakeTx(results, "(scroll the list for more)", 16, 0)
		moreMessage:ClearAllPoints()
		moreMessage:SetPoint("TOPRIGHT", scrollFrame, "TOPRIGHT", 28, 24)
		moreMessage:Hide()

		----------------------------------------------------------------------
		-- Search index (options on the pages and settings in the configuration panels, built at the first search)
		----------------------------------------------------------------------

		local index, otherPanels
		local indexPanels = 0 -- Number of configuration panels when the index was built (options set up later add panels)

		-- Remove color codes, line breaks and reload asterisks, and make lower case
		local function Clean(text)
			text = (text or ""):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("|n", " "):gsub("%*", "")
			return string.trim(string.lower(text))
		end

		-- Find the configuration button (cogwheel) for an option (created by CfgBtn as a child of the checkbox)
		local function FindCog(cb)
			for i, child in ipairs({cb:GetChildren()}) do
				if child.isConfigButton then
					return child
				end
			end
		end

		-- Find the label above a dropdown (created by CreateDropdown 20 pixels above it)
		local function DropdownLabel(dd)
			for i, region in ipairs({dd:GetRegions()}) do
				if region:GetObjectType() == "FontString" then
					local _, relativeTo, _, _, y = region:GetPoint(1)
					if relativeTo == dd and y == 20 then return region:GetText() end
				end
			end
		end

		-- Find the name of a slider (its own label if it has one, otherwise the heading just above it)
		local function SliderLabel(slider)
			local own = slider.label and slider.label:GetText()
			if own and string.trim(own) ~= "" then return own end
			local _, _, _, sx, sy = slider:GetPoint()
			if not sx or not sy then return end
			local best, bestGap
			for i, region in ipairs({slider:GetParent():GetRegions()}) do
				if region:GetObjectType() == "FontString" then
					local _, _, _, x, y = region:GetPoint(1)
					if x == sx and y and y > sy and y - sy <= 30 and (not bestGap or y - sy < bestGap) then
						best, bestGap = region:GetText(), y - sy
					end
				end
			end
			return best
		end

		-- Name of a control (checkbox label, slider name or dropdown label)
		local function ControlLabel(w, objType)
			if objType == "CheckButton" and w.f then
				return w.f:GetText()
			elseif objType == "Slider" then
				return SliderLabel(w) or w.tiptext
			elseif objType == "DropdownButton" then
				return DropdownLabel(w)
			end
		end

		local function BuildIndex()
			index, otherPanels = {}, {}
			indexPanels = #LeaConfigList

			local pageOf, isPanel = {}, {}
			for i = 1, numPages do
				pageOf[LeaMapsLC["Page" .. i]] = i
			end
			for i, panel in ipairs(LeaConfigList) do isPanel[panel] = true end

			-- Find the configuration panel a control is in (controls can be inside other frames)
			local function PanelOf(frame)
				local p = frame:GetParent()
				while p do
					if isPanel[p] then return p end
					p = p:GetParent()
				end
			end

			local byTitle, subsByPanel = {}, {}

			for field, w in pairs(LeaMapsCB) do
				if type(w) == "table" and w.GetObjectType then
					local objType = w:GetObjectType()
					local page = pageOf[w:GetParent()]
					local label = ControlLabel(w, objType)
					local isCheck = objType == "CheckButton" and w.f
					if label and string.trim(label) ~= "" then
						local _, _, _, x, y = w:GetPoint()
						if page then
							-- Option on a page (the On or Off status is shown for checkboxes)
							local entry = {cb = w, cog = isCheck and FindCog(w) or nil, field = isCheck and field or nil, page = page, x = x or 0, y = y or 0, label = label, pageName = LeaMapsLC["Page" .. page].s:GetText(), text = Clean(label .. " " .. (w.tiptext or "")), subs = {}}
							index[#index + 1] = entry
							if isCheck then byTitle[Clean(label)] = entry end
						else
							-- Setting in a configuration panel
							local panel = PanelOf(w)
							if panel then
								subsByPanel[panel] = subsByPanel[panel] or {}
								table.insert(subsByPanel[panel], {target = w, panel = panel, field = isCheck and field or nil, label = label, x = x or 0, y = y or 0, text = Clean(label .. " " .. (w.tiptext or ""))})
							end
						end
					end
				end
			end

			-- Sort options in the same order as the menu (page, then column, then top to bottom)
			local menuOrder = {}
			for i = 0, numPages do
				local _, _, _, _, y = LeaMapsLC["LeaMapsNav" .. i]:GetPoint()
				menuOrder[i] = -(y or 0)
			end
			table.sort(index, function(a, b)
				if a.page ~= b.page then return menuOrder[a.page] < menuOrder[b.page] end
				if a.x ~= b.x then return a.x < b.x end
				return a.y > b.y
			end)

			-- Link each configuration panel to the option with the same name (others go under Other settings)
			for panel, subs in pairs(subsByPanel) do
				table.sort(subs, function(a, b)
					if a.y ~= b.y then return a.y > b.y end
					return a.x < b.x
				end)
				local title = panel.f and panel.f:GetText() or ""
				local parent = byTitle[Clean(title)]
				for i, sub in ipairs(subs) do sub.parent = parent end
				if parent then
					for i, sub in ipairs(subs) do table.insert(parent.subs, sub) end
				else
					otherPanels[#otherPanels + 1] = {panel = panel, label = title, subs = subs}
				end
			end
			table.sort(otherPanels, function(a, b) return a.label < b.label end)
		end

		----------------------------------------------------------------------
		-- Highlight an option or setting after jumping to it
		----------------------------------------------------------------------

		local flash = CreateFrame("Frame", nil, PageF)
		flash:Hide()
		flash.t = flash:CreateTexture(nil, "OVERLAY")
		flash.t:SetAllPoints()
		flash.t:SetColorTexture(1, 0.82, 0, 0.35)
		flash.t:SetBlendMode("ADD")

		local flashAnim = flash:CreateAnimationGroup()
		for i, v in ipairs({{0, 1, 0.2}, {1, 0, 0.4}, {0, 1, 0.2}, {1, 0, 0.8}}) do
			local a = flashAnim:CreateAnimation("Alpha")
			a:SetFromAlpha(v[1])
			a:SetToAlpha(v[2])
			a:SetDuration(v[3])
			a:SetOrder(i)
		end
		flashAnim:SetScript("OnFinished", function() flash:Hide() end)

		-- Flash a control (holder is the panel it's shown on)
		local function Flash(target, holder)
			flash:SetParent(holder)
			flash:SetFrameStrata(holder:GetFrameStrata())
			flash:ClearAllPoints()
			local objType = target:GetObjectType()
			if objType == "CheckButton" and target.f then
				-- Checkbox and its label
				flash:SetPoint("TOPLEFT", target, "TOPLEFT", -2, 0)
				flash:SetPoint("BOTTOMLEFT", target, "BOTTOMLEFT", -2, 0)
				-- (ends just after the label, which is placed further along when there is an icon between it and the checkbox)
				flash:SetPoint("RIGHT", target.f, "LEFT", math.min(target.f:GetStringWidth(), target.f:GetWidth()) + 2, 0)
			elseif objType == "Slider" then
				-- Slider and its value
				flash:SetPoint("TOPLEFT", target, "TOPLEFT", -4, 4)
				flash:SetPoint("BOTTOMLEFT", target, "BOTTOMLEFT", -4, -4)
				flash:SetWidth(target:GetWidth() + 8 + (target.f and target.f:GetStringWidth() + 12 or 0))
			else
				-- Dropdown and its label above
				flash:SetPoint("TOPLEFT", target, "TOPLEFT", -4, 22)
				flash:SetPoint("BOTTOMRIGHT", target, "BOTTOMRIGHT", 4, -4)
			end
			flash:SetFrameLevel(target:GetFrameLevel() + 5)
			flash:Show()
			flashAnim:Stop()
			flashAnim:Play()
		end

		-- Open an options page (the page is remembered so the panel shows it when it opens)
		local function ShowPage(page)
			LeaMapsLC:HideConfigPanels()
			for i = 0, numPages do LeaMapsLC["Page" .. i]:Hide() end
			LeaMapsLC["LeaStartPage"] = page
			PageF:Show()
			LeaMapsLC["Page" .. page]:Show()
		end

		-- Open the page an option is on and highlight it
		local function ShowOption(entry)
			ShowPage(entry.page)
			Flash(entry.cb, PageF)
		end

		-- Open a configuration panel directly (used when a panel has no matching option)
		local function ShowPanel(panel)
			if InCombatLockdown() then LeaMapsLC.ShowPanelMessage(L["You cannot do that in combat."], 2) return end -- (configuration panels don't open in combat)
			PageF:Hide()
			LeaMapsLC:HideConfigPanels()
			panel:Show()
		end

		-- Open the configuration panel a setting is in and highlight it
		local function ShowSub(sub)
			local parent = sub.parent
			local cog = parent and parent.cog
			if cog then
				if cog:IsEnabled() and parent.cb:IsEnabled() then
					if InCombatLockdown() then LeaMapsLC.ShowPanelMessage(L["You cannot do that in combat."], 2) return end -- (configuration panels don't open in combat)
					-- Use the real cogwheel so the panel is set up as normal
					LeaMapsLC.HideTip()
					cog:Click()
					if not sub.panel:IsShown() then
						LeaMapsLC:HideConfigPanels()
						sub.panel:Show()
					end
				else
					-- Cogwheel is locked (option is off or needs a reload) so show the option instead
					ShowOption(parent)
					return
				end
			else
				ShowPanel(sub.panel)
			end
			if sub.panel:IsShown() then Flash(sub.target, sub.panel) end
		end

		----------------------------------------------------------------------
		-- Result list (page headings, options, and configuration panel settings underneath)
		----------------------------------------------------------------------

		local rows = {}

		local function GetRow(n)
			if rows[n] then return rows[n] end

			local row = CreateFrame("Button", nil, scrollChild)
			row:SetHeight(rowHeight)
			row:SetPoint("TOPLEFT", scrollChild, "TOPLEFT", 0, -(n - 1) * rowHeight)
			row:SetPoint("TOPRIGHT", scrollChild, "TOPRIGHT", 0, -(n - 1) * rowHeight)

			row.hl = row:CreateTexture(nil, "BACKGROUND")
			row.hl:SetAllPoints()
			row.hl:SetColorTexture(0.3, 0.3, 0.00, 0.5)
			row.hl:Hide()

			-- Page heading
			row.h = row:CreateFontString(nil, "ARTWORK", "GameFontNormal")
			row.h:SetPoint("LEFT", 8, 0)
			row.h:SetJustifyH("LEFT")

			-- Enabled status (fixed width column on the right)
			row.e = row:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
			row.e:SetPoint("RIGHT", -8, 0)
			row.e:SetWidth(28)
			row.e:SetJustifyH("CENTER")

			-- Option or setting name (indent is set when the row is used)
			row.f = row:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
			row.f:SetJustifyH("LEFT")
			row.f:SetWordWrap(false)

			row:SetScript("OnEnter", function(self)
				self.hl:Show()
				if self.tipsource then LeaMapsLC.TipSee(self, results) end -- (placed next to the results page, not the scroll child which moves when scrolled)
			end)
			row:SetScript("OnLeave", function(self)
				self.hl:Hide()
				LeaMapsLC.HideTip()
			end)
			row:SetScript("OnClick", function(self)
				-- Ignore clicks with shift or control held (a setting is opened with its cogwheel, which would use the preset profile)
				if IsShiftKeyDown() or IsControlKeyDown() then return end
				if self.kind == "option" then
					ShowOption(self.data)
				elseif self.kind == "sub" then
					ShowSub(self.data)
				elseif self.kind == "panel" then
					ShowPanel(self.data.panel)
				elseif self.kind == "heading" and self.page then
					ShowPage(self.page)
				end
			end)

			rows[n] = row
			return row
		end

		-- Set the indent of a row's name
		local function SetIndent(row, indent)
			row.f:ClearAllPoints()
			row.f:SetPoint("LEFT", indent, 0)
			row.f:SetPoint("RIGHT", row.e, "LEFT", -8, 0)
		end

		-- Show the On or Off status for a checkbox
		local function SetStatus(row, field)
			if not field then row.e:Hide() return end
			if LeaMapsLC[field] == "On" then
				row.e:SetText(L["On"])
				row.e:SetTextColor(0.2, 1, 0.2)
			else
				row.e:SetText(L["Off"])
				row.e:SetTextColor(0.5, 0.5, 0.5)
			end
			row.e:Show()
		end

		----------------------------------------------------------------------
		-- Show search results
		----------------------------------------------------------------------

		local function ShowResults(query)

			if not index or indexPanels ~= #LeaConfigList then BuildIndex() end

			-- Every word typed must appear in the name or tooltip
			local words = {}
			for word in string.lower(query):gmatch("%S+") do words[#words + 1] = word end

			local function Matches(text)
				for i, word in ipairs(words) do
					if not text:find(word, 1, true) then return false end
				end
				return true
			end

			-- Build the list
			local items, count, lastHeading = {}, 0, nil
			local function AddHeading(key, name, page)
				if key ~= lastHeading then
					items[#items + 1] = {kind = "heading", name = name, page = page}
					lastHeading = key
				end
			end

			-- Options and their configuration panel settings
			for i, entry in ipairs(index) do
				local optionMatch = Matches(entry.text)
				local subs = {}
				for j, sub in ipairs(entry.subs) do
					if Matches(sub.text) then subs[#subs + 1] = sub end
				end
				if optionMatch or #subs > 0 then
					AddHeading(entry.page, entry.pageName, entry.page)
					items[#items + 1] = {kind = "option", data = entry}
					if optionMatch then count = count + 1 end
					for j, sub in ipairs(subs) do
						items[#items + 1] = {kind = "sub", data = sub}
						count = count + 1
					end
				end
			end

			-- Configuration panels without a matching option
			for i, group in ipairs(otherPanels) do
				local subs = {}
				for j, sub in ipairs(group.subs) do
					if Matches(sub.text) then subs[#subs + 1] = sub end
				end
				if #subs > 0 then
					AddHeading("other", L["Other settings"])
					items[#items + 1] = {kind = "panel", data = group}
					for j, sub in ipairs(subs) do
						items[#items + 1] = {kind = "sub", data = sub}
						count = count + 1
					end
				end
			end

			-- Show the list
			for i, item in ipairs(items) do
				local row = GetRow(i)
				row.kind, row.data, row.page, row.tipsource = item.kind, item.data, nil, nil
				row.h:Hide()
				row.f:Hide()
				row.e:Hide()
				if item.kind == "heading" then
					row.page = item.page
					row.h:SetText(item.name)
					row.h:Show()
				elseif item.kind == "option" then
					SetIndent(row, 20)
					row.f:SetText(item.data.label)
					row.f:SetTextColor(1, 1, 1)
					row.f:Show()
					row.tipsource = item.data.cb
					SetStatus(row, item.data.field)
				elseif item.kind == "panel" then
					SetIndent(row, 20)
					row.f:SetText(item.data.label)
					row.f:SetTextColor(1, 1, 1)
					row.f:Show()
				elseif item.kind == "sub" then
					SetIndent(row, 36)
					row.f:SetText(item.data.label)
					row.f:SetTextColor(0.6, 0.6, 0.6)
					row.f:Show()
					row.tipsource = item.data.target
					SetStatus(row, item.data.field)
				end
				row:Show()
			end
			for i = #items + 1, #rows do
				rows[i]:Hide()
				rows[i].kind, rows[i].data, rows[i].page, rows[i].tipsource = nil, nil, nil, nil
			end

			-- Size the list and scroll to the top
			scrollChild:SetWidth(scrollFrame:GetWidth())
			scrollChild:SetHeight(math.max(#items * rowHeight, 1))
			scrollFrame:SetVerticalScroll(0)
			moreMessage:SetShown(#items * rowHeight > scrollFrame:GetHeight())

			-- Result count (options and settings that matched, not context rows)
			if count == 0 then
				results.c:SetText(L["No options found."])
			elseif count == 1 then
				results.c:SetText(L["1 option found."])
			else
				results.c:SetFormattedText(L["%d options found."], count)
			end

		end

		----------------------------------------------------------------------
		-- Search box (top right of the panel)
		----------------------------------------------------------------------

		local eb = CreateFrame("EditBox", nil, PageF)
		eb:SetSize(180, 25)
		eb:SetPoint("TOPRIGHT", -36, -12)
		eb:SetAutoFocus(false)
		eb:SetMaxLetters(40)
		eb:SetFontObject("GameFontHighlight")
		eb:SetTextInsets(8, 22, 0, 0)

		-- Translucent inset that blends with the panel (dark fill and a faint outline)
		eb.bg = eb:CreateTexture(nil, "BACKGROUND")
		eb.bg:SetAllPoints()
		eb.bg:SetColorTexture(0, 0, 0, 0.35)

		-- Outline (1 pixel lines around the box)
		eb.edges = {}
		local function MakeEdge(p1, p2, horizontal)
			local edge = eb:CreateTexture(nil, "BORDER")
			edge:SetPoint(p1, eb, p1)
			edge:SetPoint(p2, eb, p2)
			if PixelUtil then
				if horizontal then PixelUtil.SetHeight(edge, 1) else PixelUtil.SetWidth(edge, 1) end
			else
				if horizontal then edge:SetHeight(1) else edge:SetWidth(1) end
			end
			eb.edges[#eb.edges + 1] = edge
		end
		MakeEdge("TOPLEFT", "TOPRIGHT", true)
		MakeEdge("BOTTOMLEFT", "BOTTOMRIGHT", true)
		MakeEdge("TOPLEFT", "BOTTOMLEFT", false)
		MakeEdge("TOPRIGHT", "BOTTOMRIGHT", false)

		-- Set outline color
		local function SetEdgeColor(r, g, b, a)
			for i, edge in pairs(eb.edges) do edge:SetColorTexture(r, g, b, a) end
		end

		-- Placeholder text
		eb.ph = eb:CreateFontString(nil, "ARTWORK", "GameFontDisable")
		eb.ph:SetPoint("LEFT", 8, 0)
		eb.ph:SetText(L["Search options"])

		-- Clear button (cross on the right, shown when there is text)
		eb.clear = CreateFrame("Button", nil, eb)
		eb.clear:SetSize(14, 14)
		eb.clear:SetPoint("RIGHT", -6, 0)
		eb.clear.t = eb.clear:CreateTexture(nil, "ARTWORK")
		eb.clear.t:SetAllPoints()
		eb.clear.t:SetTexture("Interface\\FriendsFrame\\ClearBroadcastIcon")
		eb.clear.t:SetAlpha(0.5)
		eb.clear:SetScript("OnEnter", function(self) self.t:SetAlpha(1) end)
		eb.clear:SetScript("OnLeave", function(self) self.t:SetAlpha(0.5) end)
		eb.clear:Hide()

		-- Update placeholder, clear button and outline (gold while typing, lighter on hover)
		local function UpdateBox()
			local empty = eb:GetText() == ""
			eb.ph:SetShown(empty and not eb:HasFocus())
			eb.clear:SetShown(not empty)
			if eb:HasFocus() then
				SetEdgeColor(1, 0.82, 0, 0.5)
			elseif eb:IsMouseOver() then
				SetEdgeColor(1, 1, 1, 0.3)
			else
				SetEdgeColor(1, 1, 1, 0.15)
			end
		end
		eb:SetScript("OnEditFocusGained", UpdateBox)
		eb:SetScript("OnEditFocusLost", UpdateBox)
		eb:SetScript("OnEnter", UpdateBox)
		eb:SetScript("OnLeave", UpdateBox)

		-- Remember where the results were scrolled to when they're hidden (pressing enter shows them there again)
		local savedScroll = 0
		results:HookScript("OnHide", function() savedScroll = scrollFrame:GetVerticalScroll() end)

		-- Return to the last options page
		local function ShowLastPage()
			results:Hide()
			LeaMapsLC["Page" .. (LeaMapsLC["LeaStartPage"] or 0)]:Show()
		end

		-- Show the results page for a search
		local function OpenResults(query)
			for i = 0, numPages do LeaMapsLC["Page" .. i]:Hide() end
			results:Show()
			ShowResults(query)
		end

		-- Clear the search and return to the last page
		local function ClearSearch()
			eb:SetText("")
			eb:ClearFocus()
			ShowLastPage()
			UpdateBox()
		end
		eb.clear:SetScript("OnClick", ClearSearch)

		-- Search as you type
		eb:SetScript("OnTextChanged", function(self, userInput)
			UpdateBox()
			if not userInput then return end
			local query = string.trim(self:GetText())
			if query == "" then
				ShowLastPage()
			else
				OpenResults(query)
			end
		end)

		-- Show the results for the search text again, scrolled to where they were (used when enter is pressed)
		local function ShowResultsAgain()
			local query = string.trim(eb:GetText())
			if query == "" or results:IsShown() then return end
			local scroll = savedScroll
			OpenResults(query)
			-- Keep the position inside the list (it can be shorter if settings have changed) and set it again on the next
			-- frame in case the scroll range hasn't updated yet
			scroll = math.min(scroll, math.max(scrollChild:GetHeight() - scrollFrame:GetHeight(), 0))
			scrollFrame:SetVerticalScroll(scroll)
			C_Timer.After(0, function()
				if results:IsShown() then scrollFrame:SetVerticalScroll(scroll) end
			end)
		end

		-- Escape clears the search, enter takes focus off the editbox and shows the results again if they're hidden
		eb:SetScript("OnEscapePressed", ClearSearch)
		eb:SetScript("OnEnterPressed", function(self)
			self:ClearFocus()
			ShowResultsAgain()
		end)

		-- Hide the results when the panel is hidden (the search text is kept until it's cleared, and the index is built
		-- again next time, it uses the panels that exist then)
		PageF:HookScript("OnHide", function()
			results:Hide()
			eb:ClearFocus()
			UpdateBox()
			index = nil
		end)

		UpdateBox()

	end

