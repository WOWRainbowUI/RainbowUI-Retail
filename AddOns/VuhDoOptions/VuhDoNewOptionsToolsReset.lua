local _;

local pairs = pairs;
local tinsert = table.insert;
local format = string.format;

-- Returns a "deep" copy of a table, not deleting existent elements in aDestTable
-- which means containing tables will be copies value-wise, not by reference
local function VUHDO_deepCopyTableTo(aTable, aDestTable)
	if (aDestTable == nil) then
		aDestTable = { };
	end

	for tKey, tValue in pairs(aTable) do
		if ("table" == type(tValue)) then
			aDestTable[tKey] = VUHDO_deepCopyTableTo(tValue, aDestTable[tKey]);
		else
			aDestTable[tKey] = tValue;
		end
	end

	for tKey, tValue in pairs(aDestTable) do
		local tIsBool = "boolean" == type(tValue) or ("number" == type(tValue) and (tValue == 0 or tValue == 1));

		if (tIsBool and not aTable[tKey]) then
			aDestTable[tKey] = aTable[tKey];
		end
	end

	return aDestTable;
end



--
function VUHDO_newOptionsToolsResetClassColorsClicked()

	VuhDoYesNoFrameText:SetText(VUHDO_I18N_RESET_CLASS_COLORS);

	VuhDoYesNoFrame:SetAttribute("callback",
		function(aDecision)
			if (VUHDO_YES == aDecision) then
				VUHDO_USER_CLASS_COLORS = nil;
				VUHDO_USER_CLASS_GRADIENT_COLORS = nil;

				ReloadUI();
			end
		end
	);

	VuhDoYesNoFrame:Show();

end



--
function VUHDO_newOptionsToolsResetDebuffColorsClicked()
	VuhDoYesNoFrameText:SetText(VUHDO_I18N_RESET_DEBUFF_COLORS);
	VuhDoYesNoFrame:SetAttribute("callback",
		function(aDecision)
			if (VUHDO_YES == aDecision) then
				VUHDO_PANEL_SETUP["BAR_COLORS"]["DEBUFF0"] = nil;
				VUHDO_PANEL_SETUP["BAR_COLORS"]["DEBUFF1"] = nil;
				VUHDO_PANEL_SETUP["BAR_COLORS"]["DEBUFF2"] = nil;
				VUHDO_PANEL_SETUP["BAR_COLORS"]["DEBUFF3"] = nil;
				VUHDO_PANEL_SETUP["BAR_COLORS"]["DEBUFF4"] = nil;
				VUHDO_PANEL_SETUP["BAR_COLORS"]["DEBUFF6"] = nil;
				VUHDO_PANEL_SETUP["BAR_COLORS"]["DEBUFF8"] = nil;
				VUHDO_PANEL_SETUP["BAR_COLORS"]["DEBUFF9"] = nil;
				VUHDO_PANEL_SETUP["BAR_COLORS"]["DEBUFF_BAR_GLOW"] = nil;
				VUHDO_PANEL_SETUP["BAR_COLORS"]["DEBUFF_ICON_GLOW"] = nil;
				ReloadUI();
			end
		end
	);
	VuhDoYesNoFrame:Show();
end



--
function VUHDO_newOptionsToolsResetRaidIconColorsColorsClicked()
	VuhDoYesNoFrameText:SetText(VUHDO_I18N_RESET_RAID_ICON_COLORS);
	VuhDoYesNoFrame:SetAttribute("callback",
		function(aDecision)
			if (VUHDO_YES == aDecision) then
				VUHDO_PANEL_SETUP["BAR_COLORS"]["RAID_ICONS"] = nil;
				ReloadUI();
			end
		end
	);
	VuhDoYesNoFrame:Show();
end



--
function VUHDO_newOptionsToolsResetBuffWatchClicked()
	VuhDoYesNoFrameText:SetText(VUHDO_I18N_RESET_BUFF_WATCH);
	VuhDoYesNoFrame:SetAttribute("callback",
		function(aDecision)
			if (VUHDO_YES == aDecision) then
				VUHDO_BUFF_SETTINGS = nil;
				VUHDO_BUFF_ORDER = nil;
				ReloadUI();
			end
		end
	);
	VuhDoYesNoFrame:Show();
end



--
function VUHDO_newOptionsToolsResetIgnoreListClicked()

	VuhDoYesNoFrameText:SetText(VUHDO_I18N_RESET_IGNORE_LIST);

	VuhDoYesNoFrame:SetAttribute("callback",
		function(aDecision)
			if (VUHDO_YES == aDecision) then
				VUHDO_initAuraIgnoreList();

				VUHDO_initAuraIgnoreComboModel();

				VUHDO_invalidateAuraGroupFilterCache();

				VUHDO_Msg(VUHDO_I18N_IGNORE_LIST_RESET);
			end
		end
	);

	VuhDoYesNoFrame:Show();

	return;

end



--
local function VUHDO_resetDefaultBouquets()

	VUHDO_DEFAULT_BOUQUETS = VUHDO_decompressIfCompressed(VUHDO_DEFAULT_BOUQUETS);

	if not VUHDO_BOUQUETS then
		VUHDO_BOUQUETS = { };
	end

	if not VUHDO_BOUQUETS["STORED"] then
		VUHDO_BOUQUETS["STORED"] = { };
	end

	for tName, _ in pairs(VUHDO_DEFAULT_BOUQUETS["STORED"]) do
		VUHDO_BOUQUETS["STORED"][tName] = nil;
	end

	VUHDO_BOUQUETS["STORED"] = VUHDO_deepCopyTableTo(VUHDO_DEFAULT_BOUQUETS["STORED"], VUHDO_BOUQUETS["STORED"]);
	VUHDO_BOUQUETS["VERSION"] = 1;

	return;

end



--
function VUHDO_newOptionsToolsResetDefaultBouquetsClicked()
	VuhDoYesNoFrameText:SetText(VUHDO_I18N_RESET_DEFAULT_BOUQUETS);
	VuhDoYesNoFrame:SetAttribute("callback",
		function(aDecision)
			if (VUHDO_YES == aDecision) then
				VUHDO_resetDefaultBouquets();
				ReloadUI();
			end
		end
	);
	VuhDoYesNoFrame:Show();
end



--
local function VUHDO_resetDefaultKeyLayoutsCallback(aDecision)

	if VUHDO_YES == aDecision then
		VUHDO_resetDefaultKeyLayouts();
	end

	return;

end



--
function VUHDO_newOptionsToolsResetDefaultKeyLayoutsClicked()

	VuhDoYesNoFrameText:SetText(VUHDO_I18N_RESET_DEFAULT_KEY_LAYOUTS_QUESTION);
	VuhDoYesNoFrame:SetAttribute("callback", VUHDO_resetDefaultKeyLayoutsCallback);
	VuhDoYesNoFrame:Show();

	return;

end



--
local tRestoredCount;
function VUHDO_newOptionsToolsResetRestoreDefaultKeyLayoutsClicked()

	tRestoredCount = VUHDO_restoreDefaultKeyLayouts();

	if 0 == tRestoredCount then
		VUHDO_Msg(VUHDO_I18N_NO_DEFAULT_KEY_LAYOUTS_TO_RESTORE);
	else
		VUHDO_Msg(format(VUHDO_I18N_RESTORED_DEFAULT_KEY_LAYOUTS, tRestoredCount));
	end

	VUHDO_initKeyLayoutComboModel();

	return;

end



--
function VUHDO_newOptionsToolsResetIndicatorsClicked()
	VuhDoYesNoFrameText:SetText(VUHDO_I18N_RESET_INDICATORS);
	VuhDoYesNoFrame:SetAttribute("callback",
		function(aDecision)
			if (VUHDO_YES == aDecision) then
				VUHDO_INDICATOR_CONFIG = nil;
				ReloadUI();
			end
		end
	);
	VuhDoYesNoFrame:Show();
end



--
function VUHDO_newOptionsToolsResetEverythingClicked()

	VuhDoYesNoFrameText:SetText(VUHDO_I18N_RESET_ALL);

	VuhDoYesNoFrame:SetAttribute("callback",
		function(aDecision)
			if (VUHDO_YES == aDecision) then
				VUHDO_restoreTankAssignmentsAfterDemo();

				VUHDO_initAuraIgnoreList();

				VUHDO_DEFAULT_PROFILE = nil;
				VUHDO_DEFAULT_LAYOUT = nil;
				VUHDO_CONFIG = nil;
				VUHDO_PANEL_SETUP = nil;
				VUHDO_SPELL_ASSIGNMENTS = nil;
				VUHDO_HOSTILE_SPELL_ASSIGNMENTS = nil;
				VUHDO_MM_SETTINGS = nil;
				VUHDO_PLAYER_TARGETS = nil;
				VUHDO_MAINTANK_NAMES = nil;
				VUHDO_BUFF_SETTINGS = nil;
				VUHDO_POWER_TYPE_COLORS = nil;
				VUHDO_SPELLS_KEYBOARD = nil;
				VUHDO_SPELL_CONFIG = nil;
				VUHDO_BUFF_ORDER = nil;
				VUHDO_SPEC_LAYOUTS = nil;
				VUHDO_LAST_AUTO_ARRANG = nil;
				VUHDO_RAID = nil;
				VUHDO_INDICATOR_CONFIG = nil;
				VUHDO_EVENT_TIMES = nil;
				VUHDO_SKINS = nil;
				VUHDO_ARRANGEMENTS = nil;
				VUHDO_PROFILES = nil;
				VUHDO_MANUAL_ROLES = nil;
				VUHDO_SPELL_LAYOUTS = nil;
				VUHDO_USER_CLASS_COLORS = nil;
				VUHDO_USER_CLASS_GRADIENT_COLORS = nil;
				VUHDO_DEBUFF_BLACKLIST = nil;
				VUHDO_BOUQUETS = nil;
				VUHDO_GLOBAL_CONFIG = nil;
				ReloadUI();
			end
		end
	);

	VuhDoYesNoFrame:Show();

end



--
local tKey;
local tKeysToRemove;
local function VUHDO_resetLocalizedAuraIgnoreEntries()

	if not VUHDO_AURA_IGNORE_LIST then
		VUHDO_AURA_IGNORE_LIST = { };
	end

	tKeysToRemove = { };

	for tKey, _ in pairs(VUHDO_AURA_IGNORE_LIST) do
		if "string" == type(tKey) and not tonumber(tKey) then
			tinsert(tKeysToRemove, tKey);
		end
	end

	for _, tKey in ipairs(tKeysToRemove) do
		VUHDO_AURA_IGNORE_LIST[tKey] = nil;
	end

	for tKey, _ in pairs(VUHDO_AURA_IGNORE_LIST_DEFAULTS) do
		VUHDO_AURA_IGNORE_LIST[tKey] = true;
	end

	return;

end



--
function VUHDO_newOptionsToolsResetLanguageClicked()

	VuhDoYesNoFrameText:SetText(VUHDO_I18N_RESET_LANGUAGE);

	VuhDoYesNoFrame:SetAttribute("callback",
		function(aDecision)
			if (VUHDO_YES == aDecision) then
				VUHDO_resetDefaultBouquets();

				VUHDO_INDICATOR_CONFIG = nil;

				VUHDO_CONFIG["RANGE_SPELL"] = {
					["HELPFUL"] = "",
					["HARMFUL"] = "",
				};
				VUHDO_SPELL_ASSIGNMENTS = nil;
				VUHDO_HOSTILE_SPELL_ASSIGNMENTS = nil;
				VUHDO_SPELL_CONFIG = nil;
				VUHDO_SPELLS_KEYBOARD = nil;
				VUHDO_BUFF_SETTINGS = nil;
				VUHDO_BUFF_ORDER = nil;
				VUHDO_GLOBAL_CONFIG = nil;

				VUHDO_resetLocalizedAuraIgnoreEntries();

				VUHDO_CONFIG["RES_ANNOUNCE_TEXT"] = nil;
				VUHDO_CONFIG["RES_ANNOUNCE_MASS_TEXT"] = nil;

				VUHDO_CONFIG["CURRENT_PROFILE"] = "";
				VUHDO_CONFIG["AUTO_PROFILES"] = nil;
				VUHDO_SPEC_LAYOUTS = nil;
				VUHDO_DEFAULT_PROFILE = nil;
				VUHDO_DEFAULT_LAYOUT = nil;

				ReloadUI();
			end
		end
	);

	VuhDoYesNoFrame:Show();

	return;

end



--
function VUHDO_newOptionsToolsResetPanelPositionsClicked()
	VuhDoYesNoFrameText:SetText(VUHDO_I18N_RESET_PANEL_POSITIONS);
	VuhDoYesNoFrame:SetAttribute("callback",
		function(aDecision)
			if (VUHDO_YES == aDecision) then
				VUHDO_slashCmd("res");
			end
		end
	);
	VuhDoYesNoFrame:Show();
end



--
function VUHDO_newOptionsToolsResetPerPanelClicked()
	VuhDoYesNoFrameText:SetText(VUHDO_I18N_RESET_PER_PANEL_SETTINGS);
	VuhDoYesNoFrame:SetAttribute("callback",
		function(aDecision)
			if (VUHDO_YES == aDecision) then
				for tPanelNum = 1, VUHDO_MAX_PANELS do
					VUHDO_PANEL_SETUP[tPanelNum] = nil;
				end

				ReloadUI();
			end
		end
	);
	VuhDoYesNoFrame:Show();
end



--
function VUHDO_newOptionsToolsResetSpellsClicked()

	VuhDoYesNoFrameText:SetText(VUHDO_I18N_RESET_PER_KEY_LAYOUTS);

	VuhDoYesNoFrame:SetAttribute("callback",
		function(aDecision)
			if (VUHDO_YES == aDecision) then
				VUHDO_SPELL_ASSIGNMENTS = nil;
				VUHDO_HOSTILE_SPELL_ASSIGNMENTS = nil;
				VUHDO_SPELLS_KEYBOARD = nil;
				VUHDO_SPEC_LAYOUTS = nil;
				VUHDO_SPELL_LAYOUTS = nil;
				VUHDO_SPELL_CONFIG = nil;
				VUHDO_DEFAULT_LAYOUT = nil;

				ReloadUI();
			end
		end
	);

	VuhDoYesNoFrame:Show();

	return;

end