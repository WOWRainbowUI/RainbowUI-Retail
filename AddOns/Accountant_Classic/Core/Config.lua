-----------------------------------------------------------------------
-- Accountant Classic configuration logic
-----------------------------------------------------------------------
local _G = getfenv(0)
local pairs = _G.pairs
local wipe = _G.wipe
local string = _G.string
local format = string.format

---@class ACNamespace
local private = select(2, ...)
local LibStub = _G.LibStub
---@class ACAddon
local addon = LibStub("AceAddon-3.0"):GetAddon(private.addon_name) --[[@as ACAddon]]
local L = LibStub("AceLocale-3.0"):GetLocale(private.addon_name)

local OpenSettingsPanel = C_SettingsUtil and C_SettingsUtil.OpenSettingsPanel

local AceConfigReg = LibStub("AceConfigRegistry-3.0")
local AceConfigDialog = LibStub("AceConfigDialog-3.0")
local AceDBOptions = LibStub("AceDBOptions-3.0")

local optGetter, optSetter
do
	function optGetter(info)
		local key = info[#info]
		return addon.db.profile[key]
	end

	function optSetter(info, value)
		local key = info[#info]
		addon.db.profile[key] = value
		addon:Refresh()
	end
end

---@type ACCharacterRef[] Characters listed in the removal dropdown
local character_data_list = {}
---Fills character_data_list and returns the matching display names.
---@return string[] names Colored "server - character" entries, same index as character_data_list
local function getCharacterDataListMenu()
	local list = {}
	wipe(character_data_list)
	local factionstr, faction_icon, colorCode
	local i = 1
	
	for serverkey in pairs(Accountant_ClassicSaveData) do
		for charkey in pairs(Accountant_ClassicSaveData[serverkey]) do
			local charOptions = Accountant_ClassicSaveData[serverkey][charkey]["options"] or {}
			factionstr = charOptions.faction
			faction_icon = factionstr and "|TInterface\\PVPFrame\\PVP-Currency-"..factionstr..":0:0|t%s - %s" or "%s - %s"
			colorCode = private.GetClassColorPrefix(charOptions.class)

			list[i] = format(colorCode..faction_icon.."|r", private.Realm.DisplayName(serverkey, L["Unknown Realm"]), charkey)
			character_data_list[i] = { serverkey, charkey }
			
			i = i + 1
		end
	end
	return list
end

---@param value integer Index into character_data_list
local function confirmCharacterRemoval(value)
	local entry = character_data_list[value]
	if not entry then return end
	local selected_srv, selected_char = entry[1], entry[2]
	local charData = Accountant_ClassicSaveData[selected_srv] and Accountant_ClassicSaveData[selected_srv][selected_char]
	if not charData then return end

	local options = charData["options"] or {}
	local factionstr = options.faction
	local faction_icon = factionstr and "|TInterface\\PVPFrame\\PVP-Currency-"..factionstr..":0:0|t" or ""
	local class_color = private.GetClassColorPrefix(options.class)

	-- Using native StaticPopupDialogs to show the confirm box.
	StaticPopupDialogs["ACCOUNTANT_CLASSIC_CONFIRM_REMOVE"] = {
		text = L["The selected character is about to be removed.\nAre you sure you want to remove the following character from Accountant Classic?"].."\n|r"..faction_icon..class_color..selected_srv.." - "..selected_char,
		-- button1 keeps the history ledger (marked as a deleted character),
		-- button3 also deletes it, button2 cancels.
		button1 = L["Remove, keep history"],
		button3 = L["Remove with history"],
		button2 = CANCEL,
		OnAccept = function()
			addon:CharacterRemovalProceed(selected_srv, selected_char, false)
		end,
		OnAlt = function()
			addon:CharacterRemovalProceed(selected_srv, selected_char, true)
		end,
		timeout = 0,
		whileDead = true,
		hideOnEscape = true,
		preferredIndex = 3,
	}

	StaticPopup_Show("ACCOUNTANT_CLASSIC_CONFIRM_REMOVE")
end

local aboutPanel, options, moduleOptions = nil, nil, {}
---@return AceConfig.OptionsTable
local function getAboutPanel()
	if not aboutPanel then
		aboutPanel = {
			type = "group",
			name = addon.LocName,
			args = {
				general = {
					order = 1,
					type = "group",
					name = L["About"],
					args = {
						description = {
							order = 10,
							type = "description",
							name = addon.Notes,
							width = "full",
						},
						info = {
							order = 20,
							type = "group",
							name = L["Addon Info"],
							inline = true,
							args = {
								version = {
									order = 21,
									type = "description",
									name = GAME_VERSION_LABEL..HEADER_COLON.." "..addon.Version,
									width = "full",
								},
								update = {
									order = 22, 
									type = "description",
									name = UPDATE..HEADER_COLON.." "..addon.UpdateDate,
									width = "full",
								},
								author = {
									order = 23, 
									type = "description",
									name = L["Author"]..HEADER_COLON.." "..addon.Author,
									width = "full",
								},
							},
						},
					},
				},
			},
		}
	end
	-- merge modular option tables (e.g. "Options", "Profiles") registered via RegisterModuleOptions
	for k,v in pairs(moduleOptions) do
		aboutPanel.args[k] = (type(v) == "function") and v() or v
	end
	return aboutPanel
end


---@return AceConfig.OptionsTable
local function getOptions()
	if not options then
		options = {
			type = "group",
			name = L["Options"],
			args = {
				general = {
					order = 1,
					type = "group",
					name = L["Options"],
					get = optGetter,
					set = optSetter,
					args = {
						group1 = {
							order = 10,
							type = "group",
							name = L["General and Data Display Format Settings"],
							inline = false,
							args = {
								showmoneyinfo = {
									order = 12,
									type = "toggle",
									name = L["Show money on screen"],
									width = "full",
								},
								resetButtonPos = {
									order = 12.1,
									type = "execute",
									name = L["Reset position"],
									desc = L["Reset money frame's position"],
									--width = "full",
									func = function()
										-- Persist the default position too, otherwise the frame jumps back on reload
										addon.db.profile.MnyFramePoint = { "TOPLEFT", "UIParent", "TOPLEFT", 10, -80 }
										local moneyFrame = addon:GetModule("MoneyFrame", true) --[[@as ACMoneyFrameModule?]]
										if moneyFrame then
											moneyFrame:ArrangeMoneyInfoFrame()
										end
									end,
									disabled = function() return not addon.db.profile.showmoneyinfo end,
								},
								showintrotip = {
									order = 13,
									type = "toggle",
									name = L["Display Instruction Tips"],
									desc = L["Toggle whether to display minimap button or floating money frame's operation tips."],
									width = "full",
								},
								breakupnumbers = {
									order = 14,
									type = "toggle",
									name = L["Converts a number into a localized string, grouping digits as required."],
									width = "full",
								},
								rememberSelectedCharacter = {
									order = 15,
									type = "toggle",
									name = L["Remember character selected"],
									desc = L["Remember the latest character selection in dropdown menu."],
									width = "full",
									set = function(info, value)
										addon.db.profile.rememberSelectedCharacter = value
									end,
								},
								cross_server = {
									order = 16,
									type = "toggle",
									name = L["Show all realms' characters info"],
									desc = L["Enable to show all characters' money info from all realms. Disable to only show current realm's character info."],
									width = "full",
									set = function(info, value)
										addon.db.profile.cross_server = value
										addon:PopulateCharacterList()
										addon:Refresh()
									end,
								},
								show_allFactions = {
									order = 17,
									type = "toggle",
									name = L["Show all factions' characters info"],
									desc = L["Enable to show all characters' money info from all factions. Disable to only show all characters' info from current faction."],
									width = "full",
									set = function(info, value)
										addon.db.profile.show_allFactions = value
										addon:PopulateCharacterList()
										addon:Refresh()
									end,
								},
								group_tracking = {
									order = 18, 
									type = "group",
									name = L["Enhanced Tracking Options"],
									inline = true,
									args = {
										trackzone = {
											order = 18,
											type = "toggle",
											name = L["Track location of incoming / outgoing money"],
											desc = L["Enable to track the location of each incoming / outgoing money and also show the breakdown info while mouse hover each of the expenditure."],
											width = "full",
										},
										tracksubzone = {
											order = 18.1,
											type = "toggle",
											name = L["Also track subzone info"],
											desc = L["Enable to also track on the subzone info. For example: Suramar - Sanctum of Order"],
											width = "full",
											disabled = function() return not addon.db.profile.trackzone end,
										},
									},
								},
								group_session = {
									order = 18.5,
									type = "group",
									name = L["Session Recovery"],
									inline = true,
									args = {
										sessionRecovery = {
											order = 1,
											type = "select",
											name = L["Recover previous session"],
											desc = L["Choose whether Session data is preserved across UI reloads (/reload) or offered for recovery after a brief disconnect."],
											width = "double",
											sorting = { "reload", "ask", "off" },
											values = function()
												return {
													reload = L["Keep on UI reload (/reload)"],
													ask = L["Keep on reload, ask after disconnect"],
													off = L["Disabled"],
												}
											end,
										},
										sessionRecoveryWindow = {
											order = 2,
											type = "range",
											name = L["Recovery time window (minutes)"],
											desc = L["Offer to recover the previous Session when logging back in within this many minutes."],
											min = 15, max = 120, step = 15,
											width = "full",
											disabled = function() return addon.db.profile.sessionRecovery ~= "ask" end,
										},
									},
								},
								weekstart = {
									order = 19,
									type = "select",
									name = L["Start of Week"],
									values = function()
										local ACC_WEEKDAYS = { WEEKDAY_SUNDAY, WEEKDAY_MONDAY, WEEKDAY_TUESDAY, WEEKDAY_WEDNESDAY, WEEKDAY_THURSDAY, WEEKDAY_FRIDAY, WEEKDAY_SATURDAY };

										return ACC_WEEKDAYS
									end,
								},
								dateformat = {
									order = 20,
									type = "select",
									name = L["Select the date format:"],
									desc = L["Date format showing in \"All Chars\" and \"Week\" tabs"],
									values = function()
										return addon.constants.dateformats
									end,
								},
							},
						},
						group2 = {
							order = 20,
							type = "group",
							name = L["Minimap Button Settings"],
							inline = false,
							args = {
								minimapButton = {
									order = 22,
									type = "toggle",
									name = L["Show minimap button"],
									get = function()
										return not addon.db.profile.minimap.hide
									end,
									set = function() addon:Toggle() end,
								},
								showmoneyonbutton = {
									order = 23,
									type = "toggle",
									name = L["Show money"],
									desc = L["Show money on minimap button's tooltip"],
									disabled = function() return addon.db.profile.minimap.hide end,
								},
								showsessiononbutton = {
									order = 24,
									type = "toggle",
									name = L["Show income / expense"],
									desc = L["Show the income / expense of the selected period on minimap button's tooltip"],
									disabled = function() return addon.db.profile.minimap.hide end,
								},
								tooltipDisplayType = {
									order = 25,
									type = "select",
									name = L["Income / expense period"],
									desc = L["Period of the income / expense shown on minimap button's tooltip"],
									values = function()
										return {
											L["This Session"],
											L["Today"],
											L["This Week"],
											L["This Month"],
										}
									end,
									disabled = function()
										return addon.db.profile.minimap.hide or not addon.db.profile.showsessiononbutton
									end,
								},
							},
						},
						group3 = {
							order = 30,
							type = "group",
							name = L["LDB Display Settings"],
							inline = false,
							args = {
								ldbDisplayType = {
									order = 32,
									type = "select",
									name = L["LDB Display Type"],
									desc = L["Data type to be displayed on LDB"],
									values = function()
										local menu = { 
											L["Total"],
											L["This Session"],
											L["Today"],
											L["This Week"],
											L["This Month"],
										}
										return menu
									end,
								},
							},
						},
						group4 = {
							order = 40,
							type = "group",
							name = L["Scale and Transparency"],
							inline = false,
							args = {
								group41 = {
									order = 41,
									type = "group",
									name = L["Main Frame's Scale and Alpha Settings"],
									inline = true,
									args = {
										scale = {
											order = 42,
											type = "range",
											name = L["Accountant Classic Frame's Scale"],
											min = 0.5, max = 1.75, bigStep = 0.02,
											isPercent = true,
											width = "full",
										},
										alpha = {
											order = 43,
											type = "range",
											name = L["Accountant Classic Frame's Transparency"],
											min = 0.1, max = 1, bigStep = 0.1,
											isPercent = true,
											width = "full",
										},
									},
								},
								group42 = {
									order = 51,
									type = "group",
									name = L["Onscreen Actionbar's Scale and Alpha Settings"],
									inline = true,
									disabled = function() return not addon.db.profile.showmoneyinfo end,
									args = {
										infoscale = {
											order = 52,
											type = "range",
											name = L["Accountant Classic Floating Info's Scale"],
											min = 0.5, max = 3, bigStep = 0.1,
											isPercent = true,
											width = "full",
										},
										infoalpha = {
											order = 53,
											type = "range",
											name = L["Accountant Classic Floating Info's Transparency"],
											min = 0.1, max = 1, bigStep = 0.1,
											isPercent = true,
											width = "full",
										},
									},
								},
							},
						},
						group5 = {
							order = 50,
							type = "group",
							name = L["Character Data's Removal"],
							inline = false,
							args = {
								deleteData = {
									order = 52,
									type = "select",
									name = L["Select the character to be removed:"],
									desc = L["The selected character's Accountant Classic data will be removed."],
									width = "double",
									values = function()
										local menu = getCharacterDataListMenu()
										return menu
									end,
									set = function(info, value)
										confirmCharacterRemoval(value)
										-- InterfaceOptionsFrame no longer exists on clients using the new Settings UI
										if InterfaceOptionsFrame then
											InterfaceOptionsFrame:Hide()
										end
									end,
								},
							},
						},
					},
				},
			},
		}
	end

	return options
end

---Opens the addon options in the Blizzard settings.
function addon:OpenOptions()
	local frames = addon.optionsFrames or {}
	local frameRefs = addon.optionsFrameRefs or {}

	-- open the profiles tab before, so the menu expands
	if OpenSettingsPanel then
		if frames.Profiles then
			OpenSettingsPanel(frames.Profiles)
		end
		if frames.General then
			OpenSettingsPanel(frames.General)
		end
	elseif InterfaceOptionsFrame_OpenToCategory then
		if frameRefs.Profiles then
			InterfaceOptionsFrame_OpenToCategory(frameRefs.Profiles)
		end
		if frameRefs.General then
			InterfaceOptionsFrame_OpenToCategory(frameRefs.General)
		end
	end

	if InterfaceOptionsFrame then
		InterfaceOptionsFrame:Raise()
	end
end

---@return AceConfig.OptionsTable
local function giveProfiles()
	return AceDBOptions:GetOptionsTable(addon.db)
end

---Registers the options tables with AceConfig.
function addon:SetupOptions()
	self.optionsFrames = {}
	self.optionsFrameRefs = {}

	-- setup options table
	AceConfigReg:RegisterOptionsTable(addon.LocName, getAboutPanel)
	--AceConfigReg:RegisterOptionsTable(addon.LocName, getOptions)
	local generalFrame, generalCategoryID = AceConfigDialog:AddToBlizOptions(addon.LocName, nil, nil, "general")
	self.optionsFrames.General = generalCategoryID
	self.optionsFrameRefs.General = generalFrame
	self.optionsCategoryId = generalCategoryID -- 將 ID 存起來供之後使用
	self:RegisterModuleOptions("Options", getOptions, L["Options"])

	self:RegisterModuleOptions("Profiles", giveProfiles, L["Profile Options"])
end

-- Description: Function which extends our options table in a modular way
-- Expected result: add a new modular options table to the modularOptions upvalue as well as the Blizzard config
-- Input:
--		name		: index of the options table in our main options table
--		optionsTable	: the sub-table to insert
--		displayName	: the name to display in the config interface for this set of options
-- Output: None.
---Adds an options sub-category.
---@param name string Key in optionsFrames / optionsFrameRefs
---@param optionTbl AceConfig.OptionsTable|fun(): AceConfig.OptionsTable
---@param displayName string Category title
function addon:RegisterModuleOptions(name, optionTbl, displayName)
	moduleOptions[name] = optionTbl
	local frame, categoryID = AceConfigDialog:AddToBlizOptions(addon.LocName, displayName, addon.LocName, name)
	self.optionsFrames[name] = categoryID
	self.optionsFrameRefs[name] = frame
end
