VUHDO_MENU_RETURN_TARGET = nil;
VUHDO_MENU_RETURN_TARGET_MAIN = nil;
VUHDO_MENU_RETURN_TARGET_SAVED = nil;
VUHDO_MENU_RETURN_TARGET_MAIN_SAVED = nil;

local _;

local VUHDO_B_CONFIG = nil;
local VUHDO_B_INDICATOR_CONFIG = nil;
local VUHDO_B_PANEL_SETUP = nil;
local VUHDO_B_SPELL_ASSIGNMENTS = nil;
local VUHDO_B_BUFF_SETTINGS = nil;
local VUHDO_B_SPELL_CONFIG = nil;
local VUHDO_B_SPELLS_KEYBOARD = nil;
local VUHDO_B_BOUQUETS = nil;
local VUHDO_B_POWER_TYPE_COLORS = nil;
local VUHDO_B_BUFF_ORDER = nil;
local VUHDO_B_HOSTILE_SPELL_ASSIGNMENTS = nil;
local VUHDO_B_USER_CLASS_COLORS = nil;
local VUHDO_B_USER_CLASS_GRADIENT_COLORS = nil;
local VUHDO_B_AURA_IGNORE_LIST = nil;

VUHDO_OPTIONS_SETTINGS = nil;

VUHDO_IS_CONFIG = false;

local sMainTabs = {
	{ "VuhDoNewOptionsGeneral", "General" },
	{ "VuhDoNewOptionsSpell", "Spell" },
	{ "VuhDoNewOptionsPanelPanel", "Panels" },
	{ "VuhDoNewOptionsColors", "Colors" },
	{ "VuhDoNewOptionsMove", "Move" },
	{ "VuhDoNewOptionsBuffs", "Buffs" },
	{ "VuhDoNewOptionsAura", "Auras" },
	{ "VuhDoNewOptionsTools", "Tools" },
};



--
function VUHDO_tabbedFrameOnMouseDown(aPanel)
	aPanel:StartMoving();
end



--
function VUHDO_tabbedFrameOnMouseUp(aPanel)
	aPanel:StopMovingOrSizing();
end



--
local function VUHDO_countTableDiffs(aTable, anotherTable)
	local tCount = 0;

	if (aTable == nil or anotherTable == nil) then
		return 0;
	end

	aTable = VUHDO_decompressIfCompressed(aTable);
	anotherTable = VUHDO_decompressIfCompressed(anotherTable);

	for tKey, tValue in pairs(aTable) do
		local tType = type(tValue);

		if ("table" == tType) then
			tCount = tCount + VUHDO_countTableDiffs(tValue, anotherTable[tKey]);
		elseif ("number" == tType) then
			if (format("%0.4f", aTable[tKey]) ~= (anotherTable[tKey] and format("%0.4f", anotherTable[tKey]) or nil)) then
				tCount = tCount + 1;
			end
		else
			if (aTable[tKey] ~= anotherTable[tKey]) then
				tCount = tCount + 1;
			end
		end
	end

	for tKey, tValue in pairs(anotherTable) do
		if ("table" == type(tValue)) then
		else
			if (aTable[tKey] == nil and tValue ~= aTable[tKey]) then
				tCount = tCount + 1;
			end
		end
	end

	return tCount;
end



do
	--
	local function VUHDO_areValuesEqual(aValue, anotherValue)

		if type(aValue) ~= "table" or type(anotherValue) ~= "table" then
			if type(aValue) == "number" and type(anotherValue) == "number" then
				return format("%0.4f", aValue) == format("%0.4f", anotherValue);
			end

			return aValue == anotherValue;
		end

		for tKey, tValue in pairs(aValue) do
			if not VUHDO_areValuesEqual(tValue, anotherValue[tKey]) then
				return false;
			end
		end

		for tKey in pairs(anotherValue) do
			if aValue[tKey] == nil then
				return false;
			end
		end

		return true;

	end



	--
	local tBackupPanelSetup;
	local tBackupConfig;
	local tBackupAnchors;
	local function VUHDO_isAuraConfigChanged()

		if not VUHDO_SPELL_CONFIG["IS_LOAD_AURAS"] or not VUHDO_B_PANEL_SETUP or not VUHDO_B_CONFIG then
			return false;
		end

		tBackupPanelSetup = VUHDO_decompressIfCompressed(VUHDO_B_PANEL_SETUP);
		tBackupConfig = VUHDO_decompressIfCompressed(VUHDO_B_CONFIG);

		for tPanelNum = 1, VUHDO_MAX_PANELS do
			tBackupAnchors = tBackupPanelSetup[tPanelNum] and tBackupPanelSetup[tPanelNum]["AURA_ANCHORS"];

			if not VUHDO_areValuesEqual(VUHDO_PANEL_SETUP[tPanelNum]["AURA_ANCHORS"], tBackupAnchors) then
				return true;
			end
		end

		return not VUHDO_areValuesEqual(VUHDO_CONFIG["AURA_GROUPS"], tBackupConfig["AURA_GROUPS"])
			or not VUHDO_areValuesEqual(VUHDO_CONFIG["AURA_GROUP_DISABLED"], tBackupConfig["AURA_GROUP_DISABLED"]);

	end



	--
	local tIsAuraConfigChanged;
	local tProfile;
	local tSkinsPanel;
	function VUHDO_tabbedPanelOkayClicked(aButton)
		if InCombatLockdown() then
			VUHDO_Msg(VUHDO_I18N_OPTIONS_CANNOT_SAVE_IN_COMBAT, 1, 0.4, 0.4);

			return;
		end

		VUHDO_trimSpellAssignments(VUHDO_SPELL_ASSIGNMENTS);
		VUHDO_trimSpellAssignments(VUHDO_HOSTILE_SPELL_ASSIGNMENTS);

		tIsAuraConfigChanged = VUHDO_isAuraConfigChanged();

		VUHDO_B_CONFIG = nil;
		VUHDO_B_INDICATOR_CONFIG = nil;
		VUHDO_B_PANEL_SETUP = nil;
		VUHDO_B_SPELL_ASSIGNMENTS = nil;
		VUHDO_B_BUFF_SETTINGS = nil;
		VUHDO_B_SPELL_CONFIG = nil;
		VUHDO_B_SPELLS_KEYBOARD = nil;
		VUHDO_B_BOUQUETS = nil;
		VUHDO_B_POWER_TYPE_COLORS = nil;
		VUHDO_B_BUFF_ORDER = nil;
		VUHDO_B_HOSTILE_SPELL_ASSIGNMENTS = nil;
		VUHDO_B_USER_CLASS_COLORS = nil;
		VUHDO_B_USER_CLASS_GRADIENT_COLORS = nil;
		VUHDO_B_AURA_IGNORE_LIST = nil;

		VUHDO_initKeyboardMacros();
		VUHDO_fixHotSettings();
		VUHDO_initFromSpellbook();
		VUHDO_registerAllBouquets(false);

		VUHDO_clearUndefinedModelEntries();
		VUHDO_rewritePanelModels();

		_, tProfile = VUHDO_getProfileNamedCompressed(VUHDO_CONFIG["CURRENT_PROFILE"]);
		if (VUHDO_CURRENT_PROFILE == "") then
			VUHDO_CONFIG["CURRENT_PROFILE"] = "";
		elseif (tProfile ~= nil and tProfile["LOCKED"]) then
			VUHDO_Msg(format(VUHDO_I18N_PROFILE_LOCKED_NOT_SAVED, tProfile["NAME"]));
		else
			tSkinsPanel = _G["VuhDoNewOptionsToolsSkins"];

			if tSkinsPanel and VUHDO_isAutoProfilesModified() then
				VUHDO_skinsSaveAutoProfileButtonEnablement(tSkinsPanel, VUHDO_CONFIG["CURRENT_PROFILE"]);
				VUHDO_resetAutoProfilesModified();
			end

			VUHDO_saveCurrentProfile();
			VUHDO_CURRENT_PROFILE = VUHDO_CONFIG["CURRENT_PROFILE"];
		end

		VUHDO_saveOptionsToSelectedKeyLayout(tIsAuraConfigChanged);

		VUHDO_invalidateBindingCodeCache();
		VUHDO_initAllBurstCaches();
		VUHDO_reloadUI(true);

		VUHDO_MAY_DEBUFF_ANIM = true;
		VuhDoNewOptionsTabbedFrame:Hide();

		VUHDO_timeReloadUI(3);
	end
end



--
function VUHDO_tabbedPanelCancelClicked()
	if InCombatLockdown() then
		VuhDoNewOptionsTabbedFrame:Hide();
	else
		VUHDO_newOptionsRestoreVars();
		VUHDO_initKeyboardMacros();
	end

	VUHDO_MAY_DEBUFF_ANIM = true;
end



do
	--
	local tRadioName;
	local tSelectedTabName;
	function VUHDO_newOptionsTabbedClickedClicked(aTabRadio)

		tRadioName = aTabRadio:GetName();
		tSelectedTabName = nil;

		for _, tTabInfo in ipairs(sMainTabs) do
			if strfind(tRadioName, tTabInfo[2]) then
				tSelectedTabName = tTabInfo[1];
			else
				_G[tTabInfo[1]]:Hide();
			end
		end

		if tSelectedTabName then
			_G[tSelectedTabName]:Show();

			_G["VuhDoNewOptionsTabbedFrame"]["selectedTab"] = tSelectedTabName;
		end

		return;

	end
end



--
function VUHDO_newOptionsBufferVars()
	if (VUHDO_B_CONFIG == nil) then
		VUHDO_B_CONFIG = VUHDO_compressTable(VUHDO_CONFIG);
		VUHDO_B_INDICATOR_CONFIG = VUHDO_compressTable(VUHDO_INDICATOR_CONFIG);
		VUHDO_B_PANEL_SETUP = VUHDO_compressTable(VUHDO_PANEL_SETUP);
		VUHDO_B_SPELL_ASSIGNMENTS = VUHDO_compressTable(VUHDO_SPELL_ASSIGNMENTS);
		VUHDO_B_BUFF_SETTINGS = VUHDO_compressTable(VUHDO_BUFF_SETTINGS);
		VUHDO_B_SPELL_CONFIG = VUHDO_compressTable(VUHDO_SPELL_CONFIG);
		VUHDO_B_SPELLS_KEYBOARD = VUHDO_compressTable(VUHDO_SPELLS_KEYBOARD);
		VUHDO_B_BOUQUETS = VUHDO_compressTable(VUHDO_BOUQUETS);
		VUHDO_B_POWER_TYPE_COLORS = VUHDO_compressTable(VUHDO_POWER_TYPE_COLORS);
		VUHDO_B_BUFF_ORDER = VUHDO_compressTable(VUHDO_BUFF_ORDER);
		VUHDO_B_HOSTILE_SPELL_ASSIGNMENTS = VUHDO_compressTable(VUHDO_HOSTILE_SPELL_ASSIGNMENTS);
		VUHDO_B_USER_CLASS_COLORS = VUHDO_compressTable(VUHDO_USER_CLASS_COLORS);
		VUHDO_B_USER_CLASS_GRADIENT_COLORS = VUHDO_compressTable(VUHDO_USER_CLASS_GRADIENT_COLORS);
		VUHDO_B_AURA_IGNORE_LIST = VUHDO_compressTable(VUHDO_AURA_IGNORE_LIST);
	end

	return;

end



--
function VUHDO_newOptionsRebufferVars()

	VUHDO_B_CONFIG = nil;
	VUHDO_B_INDICATOR_CONFIG = nil;
	VUHDO_B_PANEL_SETUP = nil;
	VUHDO_B_SPELL_ASSIGNMENTS = nil;
	VUHDO_B_BUFF_SETTINGS = nil;
	VUHDO_B_SPELL_CONFIG = nil;
	VUHDO_B_SPELLS_KEYBOARD = nil;
	VUHDO_B_BOUQUETS = nil;
	VUHDO_B_POWER_TYPE_COLORS = nil;
	VUHDO_B_BUFF_ORDER = nil;
	VUHDO_B_HOSTILE_SPELL_ASSIGNMENTS = nil;
	VUHDO_B_USER_CLASS_COLORS = nil;
	VUHDO_B_USER_CLASS_GRADIENT_COLORS = nil;
	VUHDO_B_AURA_IGNORE_LIST = nil;

	VUHDO_newOptionsBufferVars();

	return;

end



--
function VUHDO_yesNoDiscardChangesCallback(aDecision)
	if (VUHDO_YES == aDecision) then

		if (VUHDO_B_CONFIG ~= nil) then
			VUHDO_CONFIG = VUHDO_decompressIfCompressed(VUHDO_B_CONFIG);
		end

		if (VUHDO_B_INDICATOR_CONFIG ~= nil) then
			VUHDO_INDICATOR_CONFIG = VUHDO_decompressIfCompressed(VUHDO_B_INDICATOR_CONFIG);
		end

		if (VUHDO_B_PANEL_SETUP ~= nil) then
			VUHDO_PANEL_SETUP = VUHDO_decompressIfCompressed(VUHDO_B_PANEL_SETUP);
		end

		if (VUHDO_B_SPELL_ASSIGNMENTS ~= nil) then
			VUHDO_SPELL_ASSIGNMENTS = VUHDO_decompressIfCompressed(VUHDO_B_SPELL_ASSIGNMENTS);
		end

		if (VUHDO_B_BUFF_SETTINGS ~= nil) then
			VUHDO_BUFF_SETTINGS = VUHDO_decompressIfCompressed(VUHDO_B_BUFF_SETTINGS);
		end

		if (VUHDO_B_SPELL_CONFIG ~= nil) then
			VUHDO_SPELL_CONFIG = VUHDO_decompressIfCompressed(VUHDO_B_SPELL_CONFIG);
		end

		if (VUHDO_B_SPELLS_KEYBOARD ~= nil) then
			VUHDO_SPELLS_KEYBOARD = VUHDO_decompressIfCompressed(VUHDO_B_SPELLS_KEYBOARD);
		end

		if (VUHDO_B_BOUQUETS ~= nil) then
			VUHDO_BOUQUETS = VUHDO_decompressIfCompressed(VUHDO_B_BOUQUETS);
		end

		if (VUHDO_B_POWER_TYPE_COLORS ~= nil) then
			VUHDO_POWER_TYPE_COLORS = VUHDO_decompressIfCompressed(VUHDO_B_POWER_TYPE_COLORS);
		end

		if (VUHDO_B_BUFF_ORDER ~= nil) then
			VUHDO_BUFF_ORDER = VUHDO_decompressIfCompressed(VUHDO_B_BUFF_ORDER);
		end

		if (VUHDO_B_HOSTILE_SPELL_ASSIGNMENTS ~= nil) then
			VUHDO_HOSTILE_SPELL_ASSIGNMENTS = VUHDO_decompressIfCompressed(VUHDO_B_HOSTILE_SPELL_ASSIGNMENTS);
		end

		if (VUHDO_B_USER_CLASS_COLORS ~= nil) then
			VUHDO_USER_CLASS_COLORS = VUHDO_decompressIfCompressed(VUHDO_B_USER_CLASS_COLORS);
		end

		if (VUHDO_B_USER_CLASS_GRADIENT_COLORS ~= nil) then
			VUHDO_USER_CLASS_GRADIENT_COLORS = VUHDO_decompressIfCompressed(VUHDO_B_USER_CLASS_GRADIENT_COLORS);
		end

		if (VUHDO_B_AURA_IGNORE_LIST ~= nil) then
			VUHDO_AURA_IGNORE_LIST = VUHDO_decompressIfCompressed(VUHDO_B_AURA_IGNORE_LIST);
		end

		VUHDO_incrementAuraAnchorConfigVersion();
		VUHDO_clearBackdropCache();
		VUHDO_loadVariables(true);
		VUHDO_initAllBurstCaches();
		VUHDO_invalidateAuraGroupFilterCache();
		VUHDO_resolveAllAuraGroupFilters();
		VUHDO_initPanelModels();
		VUHDO_initDynamicPanelModels();
		VUHDO_initDebuffs();
		VUHDO_bouqetsChanged(not InCombatLockdown());
		VUHDO_initBouquetComboModel();
		VUHDO_newOptionsIndicatorsInvalidate();
		VUHDO_invalidateBindingCodeCache();
		VUHDO_reloadUI(true);
		VUHDO_B_CONFIG = nil;
		VUHDO_B_INDICATOR_CONFIG = nil;
		VUHDO_B_PANEL_SETUP = nil;
		VUHDO_B_SPELL_ASSIGNMENTS = nil;
		VUHDO_B_BUFF_SETTINGS = nil;
		VUHDO_B_SPELL_CONFIG = nil;
		VUHDO_B_SPELLS_KEYBOARD = nil;
		VUHDO_B_BOUQUETS = nil;
		VUHDO_B_POWER_TYPE_COLORS = nil;
		VUHDO_B_BUFF_ORDER = nil;
		VUHDO_B_HOSTILE_SPELL_ASSIGNMENTS = nil;
		VUHDO_B_USER_CLASS_COLORS = nil;
		VUHDO_B_USER_CLASS_GRADIENT_COLORS = nil;
		VUHDO_B_AURA_IGNORE_LIST = nil;

		VuhDoNewOptionsTabbedFrame:Hide();
	end

	return;

end



--
local tChanges;
function VUHDO_newOptionsRestoreVars()
	tChanges =
		VUHDO_countTableDiffs(VUHDO_CONFIG, VUHDO_B_CONFIG)
		+ VUHDO_countTableDiffs(VUHDO_INDICATOR_CONFIG, VUHDO_B_INDICATOR_CONFIG)
		+ VUHDO_countTableDiffs(VUHDO_PANEL_SETUP, VUHDO_B_PANEL_SETUP)
		+ VUHDO_countTableDiffs(VUHDO_SPELL_ASSIGNMENTS, VUHDO_B_SPELL_ASSIGNMENTS)
		+ VUHDO_countTableDiffs(VUHDO_BUFF_SETTINGS, VUHDO_B_BUFF_SETTINGS)
		+ VUHDO_countTableDiffs(VUHDO_SPELL_CONFIG, VUHDO_B_SPELL_CONFIG)
		+ VUHDO_countTableDiffs(VUHDO_SPELLS_KEYBOARD, VUHDO_B_SPELLS_KEYBOARD)
		+ VUHDO_countTableDiffs(VUHDO_POWER_TYPE_COLORS, VUHDO_B_POWER_TYPE_COLORS)
		+ VUHDO_countTableDiffs(VUHDO_BUFF_ORDER, VUHDO_B_BUFF_ORDER)
		+ VUHDO_countTableDiffs(VUHDO_HOSTILE_SPELL_ASSIGNMENTS, VUHDO_B_HOSTILE_SPELL_ASSIGNMENTS)
		+ VUHDO_countTableDiffs(VUHDO_USER_CLASS_COLORS, VUHDO_B_USER_CLASS_COLORS)
		+ VUHDO_countTableDiffs(VUHDO_USER_CLASS_GRADIENT_COLORS, VUHDO_B_USER_CLASS_GRADIENT_COLORS)
		+ VUHDO_countTableDiffs(VUHDO_AURA_IGNORE_LIST, VUHDO_B_AURA_IGNORE_LIST);

	if (tChanges > 0) then
		VuhDoYesNoFrameText:SetText(format(VUHDO_I18N_DISCARD_CHANGES_CONFIRM, tChanges));
		VuhDoYesNoFrame:SetAttribute("callback", VUHDO_yesNoDiscardChangesCallback);
		VuhDoYesNoFrame:Show();
	else
		VUHDO_yesNoDiscardChangesCallback(VUHDO_YES);
	end
end



--
function VUHDO_initOptionsSettings()

	if (VUHDO_OPTIONS_SETTINGS == nil) then
		VUHDO_OPTIONS_SETTINGS = {
			["scale"] = 1;
			["SKIN"] = "Classic";
			["SKIN_TINTS"] = { };
		};
	end

	if (VUHDO_OPTIONS_SETTINGS["SKIN"] == nil) then
		VUHDO_OPTIONS_SETTINGS["SKIN"] = "Classic";
	elseif (VUHDO_OPTIONS_SETTINGS["SKIN"] == "Default") then
		VUHDO_OPTIONS_SETTINGS["SKIN"] = "Classic";
	end

	if (VUHDO_OPTIONS_SETTINGS["SKIN_TINTS"] == nil) then
		VUHDO_OPTIONS_SETTINGS["SKIN_TINTS"] = { };
	end

	VUHDO_lnfStartSearchIndexBuild();

end



--
function VUHDO_yesNoSkinPromptCallback(aDecision)

	if (VUHDO_YES == aDecision) then
		VUHDO_lnfSkinSetActive("Classic");
	else
		VUHDO_lnfSkinSetActive("Dark");
	end

	VUHDO_OPTIONS_SETTINGS["SKIN_PROMPT_DONE"] = true;

	return;

end



--
local tSkin;
local tText;
function VUHDO_showOptionsSkinPrompt()

	if not VUHDO_OPTIONS_SETTINGS then
		return;
	end

	if (VUHDO_OPTIONS_SETTINGS["SKIN_PROMPT_DONE"]) then
		return;
	end

	tSkin = VUHDO_OPTIONS_SETTINGS["SKIN"];

	if (tSkin and tSkin ~= "Classic") then
		VUHDO_OPTIONS_SETTINGS["SKIN_PROMPT_DONE"] = true;

		return;
	end

	VuhDoYesNoFrameRootPaneTitleLabelLabel:SetText(VUHDO_I18N_SKIN);
	VuhDoYesNoFrameText:SetText(VUHDO_I18N_SKIN_PROMPT);
	VuhDoYesNoFrameYesButton:SetText(VUHDO_I18N_SKIN_CLASSIC);
	VuhDoYesNoFrameNoButton:SetText(VUHDO_I18N_SKIN_DARK);

	VuhDoYesNoFrameYesButtonIcon:Hide();
	VuhDoYesNoFrameNoButtonIcon:Hide();

	VuhDoYesNoFrame:SetAttribute("callback", VUHDO_yesNoSkinPromptCallback);

	VuhDoYesNoFrame:Show();

	VUHDO_PixelUtil.SetSize(VuhDoYesNoFrameYesButton, 100, 32);
	VUHDO_PixelUtil.SetSize(VuhDoYesNoFrameNoButton, 100, 32);

	tText = VuhDoYesNoFrameYesButton:GetFontString();
	tText:ClearAllPoints();
	tText:SetAllPoints(VuhDoYesNoFrameYesButton);
	tText:SetJustifyH("CENTER");
	tText:SetJustifyV("MIDDLE");

	tText = VuhDoYesNoFrameNoButton:GetFontString();
	tText:ClearAllPoints();
	tText:SetAllPoints(VuhDoYesNoFrameNoButton);
	tText:SetJustifyH("CENTER");
	tText:SetJustifyV("MIDDLE");

	return;

end



do
	--
	local function VUHDO_yesNoMessageDialogCallback(aDecision)

		return;

	end



	--
	function VUHDO_showMessageDialog(aTitle, aMessage)

		VuhDoYesNoFrameRootPaneTitleLabelLabel:SetText(aTitle);
		VuhDoYesNoFrameText:SetText(aMessage);
		VuhDoYesNoFrameYesButton:SetText(VUHDO_I18N_OKAY);

		VuhDoYesNoFrameNoButton:Hide();

		VuhDoYesNoFrame:SetAttribute("callback", VUHDO_yesNoMessageDialogCallback);

		VuhDoYesNoFrame:Show();

		return;

	end
end
