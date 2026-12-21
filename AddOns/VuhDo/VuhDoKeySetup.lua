local _;

local VUHDO_RAID;
local VUHDO_BUFF_REMOVAL_SPELLS;
local VUHDO_SPELL_ASSIGNMENTS;
local VUHDO_MODIFIER_KEYS;
local VUHDO_CONFIG;

local VUHDO_buildMacroText;
local VUHDO_buildTargetButtonMacroText;
local VUHDO_buildTargetMacroText;
local VUHDO_buildFocusMacroText;
local VUHDO_buildAssistMacroText;
local VUHDO_buildExtraActionButtonMacroText;
local VUHDO_buildMouseLookMacroText;
local VUHDO_buildPingMacroText;
local VUHDO_replaceMacroTemplates;
local VUHDO_isActionValid;
local VUHDO_isSpellKnown;
local VUHDO_findButtonFromChild;
local VUHDO_buildSecureMacroTemplate;
local VUHDO_buildTargetSecureMacroTemplate;
local VUHDO_buildFocusSecureMacroTemplate;
local VUHDO_buildAssistSecureMacroTemplate;
local VUHDO_buildPingSecureMacroTemplate;
local VUHDO_buildExtraActionButtonSecureMacroTemplate;
local VUHDO_buildRezSecureMacroTemplate;
local VUHDO_buildPurgeSecureMacroTemplate;
local VUHDO_buildCustomMacroSecureTemplate;
local VUHDO_generateSetupClicksCode;
local VUHDO_generateRemoveClicksCode;
local VUHDO_getBindingAttributeRequirements;
local VUHDO_isBossUnit;
local VUHDO_syncAuraContainersForButton;
local VUHDO_getDispelAbilities;
local VUHDO_getPurgeAbilities;
local VUHDO_initSpellbookSpellCache;
local VUHDO_getSpellbookSpellId;
local VUHDO_getSpellInfo;
local VUHDO_getMouseFocus;
local VUHDO_getUnitButtonsSafe;

local GetMacroIndexByName = GetMacroIndexByName;
local GetMacroInfo = GetMacroInfo;
local UnitIsDeadOrGhost = UnitIsDeadOrGhost;
local GetCursorInfo = GetCursorInfo;
local GetShapeshiftForm = GetShapeshiftForm;
local InCombatLockdown = InCombatLockdown;
local IsUsableItem = IsUsableItem or C_Item.IsUsableItem;
local pairs = pairs;
local ipairs = ipairs;
local strlower = strlower;
local strfind = string.find;
local strmatch = string.match;
local strupper = string.upper;
local strtrim = strtrim;
local gsub = string.gsub;
local format = format;
local tinsert = table.insert;
local tconcat = table.concat;
local twipe = table.wipe;
local issecretvalue = issecretvalue;
local HasPetSpells = C_SpellBook.HasPetSpells;
local GetSpellBookItemInfo = C_SpellBook.GetSpellBookItemInfo;
local SpellBookSpellBank = Enum.SpellBookSpellBank;
local IsPossessBarVisible = IsPossessBarVisible or C_ActionBar.IsPossessBarVisible;
local UnitIsCharmed = UnitIsCharmed;
local UnitExists = UnitExists;
local GetItemInfo = C_Item.GetItemInfo;
local GetItemSpell = C_Item.GetItemSpell;
local GetInventoryItemID = GetInventoryItemID;
local GetBindingKey = GetBindingKey;
local GetCVarBool = GetCVarBool;
local GetModifiedClick = GetModifiedClick;
local GetClickBindingProfileInfo = C_ClickBindings.GetProfileInfo;
local GetStringFromModifiers = GetStringFromModifiers;
local GetSpellName = C_Spell.GetSpellName;
local ClickBindingType = Enum.ClickBindingType;
local ClickBindingInteraction = Enum.ClickBindingInteraction;

local sIsCliqueCompat;
local sSecretsEnabled = VUHDO_SECRETS_ENABLED;
local sEmpty = { };
local sKeyDumpActions = { };
local sKeyDumpActionList = { };
local sKeyDumpPetSpellNames = { };
local sKeyDumpBlizzBindings = { };

local sKeyDumpModifierOrder = {
	"",
	"alt",
	"ctrl",
	"shift",
	"altctrl",
	"altshift",
	"ctrlshift",
	"altctrlshift",
};

local sClickBindingTypeNames = {
	[ClickBindingType.None] = "None",
	[ClickBindingType.Spell] = "Spell",
	[ClickBindingType.Macro] = "Macro",
	[ClickBindingType.Interaction] = "Interaction",
	[ClickBindingType.PetAction] = "PetAction",
};

local sKeyDumpLineEntries = { };
local sKeyDumpLinePrefix = "";
local sKeyDumpLineWidth = 0;
local sKeyDumpMaxLineWidth = 90;
local sKeyDumpNotes = { };

local sKeyDumpBuiltInCommands = {
	[VUHDO_SPELL_KEY_ASSIST] = true,
	[VUHDO_SPELL_KEY_FOCUS] = true,
	[VUHDO_SPELL_KEY_TARGET] = true,
	[VUHDO_SPELL_KEY_EXTRAACTIONBUTTON] = true,
	[VUHDO_SPELL_KEY_MENU] = true,
	[VUHDO_SPELL_KEY_TELL] = true,
	[VUHDO_SPELL_KEY_DROPDOWN] = true,
	[VUHDO_SPELL_KEY_MOUSELOOK] = true,
	[VUHDO_SPELL_KEY_PING] = true,
};

local sHealButtonAttributeChangedSnippet = [[
	if name == "vuhdo-unit-exists" and value == "false" and sHealButton then
		local tX, tY = sHealButton:GetMousePosition();

		local tXInBounds;
		local tYInBounds;

		if not tX or type(tX) ~= "number" then
			tXInBounds = false;
		else
			tXInBounds = tX >= 0 and tX <= 1;
		end

		if not tY or type(tY) ~= "number" then
			tYInBounds = false;
		else
			tYInBounds = tY >= 0 and tY <= 1;
		end

		if not sHealButton:IsVisible() or not tXInBounds or not tYInBounds then
			sHealButton:ClearBindings();

			sHealButton = nil;
		end
	end
]];
local sOnEnterSnippet = [[
	if sHealButton then
		sHealButton:ClearBindings();
	end

	sHealButton = self;
]]
local sOnLeaveSnippet = [[
	self:ClearBindings();

	sHealButton = nil;
]]
local sClearBindsSnippet = [[
	self:ClearBindings();
]]
local sOnShowSnippetPrefix = [[
	if sHealButton and sHealButton ~= self then
		sHealButton:ClearBindings();
	end

	self:ClearBindings();

	if self:IsUnderMouse() then
		sHealButton = self;

]]
local sOnShowSnippetSuffix = [[
	end
]]
local sOnHideSnippet = [[
	self:ClearBindings();

	sHealButton = nil;
]]



--
function VUHDO_keySetupInitLocalOverrides()

	VUHDO_RAID = _G["VUHDO_RAID"];
	VUHDO_BUFF_REMOVAL_SPELLS = _G["VUHDO_BUFF_REMOVAL_SPELLS"];
	VUHDO_SPELL_ASSIGNMENTS = _G["VUHDO_SPELL_ASSIGNMENTS"];
	VUHDO_CONFIG = _G["VUHDO_CONFIG"];
	VUHDO_MODIFIER_KEYS = _G["VUHDO_MODIFIER_KEYS"];

	VUHDO_buildMacroText = _G["VUHDO_buildMacroText"];
	VUHDO_buildTargetButtonMacroText = _G["VUHDO_buildTargetButtonMacroText"];
	VUHDO_buildTargetMacroText = _G["VUHDO_buildTargetMacroText"];
	VUHDO_buildFocusMacroText = _G["VUHDO_buildFocusMacroText"];
	VUHDO_buildAssistMacroText = _G["VUHDO_buildAssistMacroText"];
	VUHDO_buildExtraActionButtonMacroText = _G["VUHDO_buildExtraActionButtonMacroText"];
	VUHDO_buildMouseLookMacroText = _G["VUHDO_buildMouseLookMacroText"];
	VUHDO_buildPingMacroText = _G["VUHDO_buildPingMacroText"];
	VUHDO_replaceMacroTemplates = _G["VUHDO_replaceMacroTemplates"];
	VUHDO_isActionValid = _G["VUHDO_isActionValid"];
	VUHDO_isSpellKnown = _G["VUHDO_isSpellKnown"];
	VUHDO_findButtonFromChild = _G["VUHDO_findButtonFromChild"];
	VUHDO_buildSecureMacroTemplate = _G["VUHDO_buildSecureMacroTemplate"];
	VUHDO_buildTargetSecureMacroTemplate = _G["VUHDO_buildTargetSecureMacroTemplate"];
	VUHDO_buildFocusSecureMacroTemplate = _G["VUHDO_buildFocusSecureMacroTemplate"];
	VUHDO_buildAssistSecureMacroTemplate = _G["VUHDO_buildAssistSecureMacroTemplate"];
	VUHDO_buildPingSecureMacroTemplate = _G["VUHDO_buildPingSecureMacroTemplate"];
	VUHDO_buildExtraActionButtonSecureMacroTemplate = _G["VUHDO_buildExtraActionButtonSecureMacroTemplate"];
	VUHDO_buildRezSecureMacroTemplate = _G["VUHDO_buildRezSecureMacroTemplate"];
	VUHDO_buildPurgeSecureMacroTemplate = _G["VUHDO_buildPurgeSecureMacroTemplate"];
	VUHDO_buildCustomMacroSecureTemplate = _G["VUHDO_buildCustomMacroSecureTemplate"];
	VUHDO_generateSetupClicksCode = _G["VUHDO_generateSetupClicksCode"];
	VUHDO_generateRemoveClicksCode = _G["VUHDO_generateRemoveClicksCode"];
	VUHDO_getBindingAttributeRequirements = _G["VUHDO_getBindingAttributeRequirements"];
	VUHDO_isBossUnit = _G["VUHDO_isBossUnit"];
	VUHDO_syncAuraContainersForButton = _G["VUHDO_syncAuraContainersForButton"];
	VUHDO_getDispelAbilities = _G["VUHDO_getDispelAbilities"];
	VUHDO_getPurgeAbilities = _G["VUHDO_getPurgeAbilities"];
	VUHDO_initSpellbookSpellCache = _G["VUHDO_initSpellbookSpellCache"];
	VUHDO_getSpellbookSpellId = _G["VUHDO_getSpellbookSpellId"];
	VUHDO_getSpellInfo = _G["VUHDO_getSpellInfo"];
	VUHDO_getMouseFocus = _G["VUHDO_getMouseFocus"];
	VUHDO_getUnitButtonsSafe = _G["VUHDO_getUnitButtonsSafe"];

	sIsCliqueCompat = VUHDO_CONFIG["IS_CLIQUE_COMPAT_MODE"];

end



--
function VUHDO_setupHealButtonSecureHeader(aFrame)

	aFrame:SetAttribute("_onattributechanged", sHealButtonAttributeChangedSnippet);

	RegisterAttributeDriver(aFrame, "vuhdo-unit-exists", "[@mouseover, exists] true; false");

	return;

end



--
local tClickButton;
function VUHDO_getDropdownClickButton(aButton, anIsCreate)

	tClickButton = aButton["vuhdo_dropdown_click_button"];

	if tClickButton then
		return tClickButton;
	end

	if not anIsCreate or InCombatLockdown() then
		return tClickButton;
	end

	tClickButton = CreateFrame("Button", format("VuhDoDropdownClick%s", aButton:GetName()), aButton, "SecureActionButtonTemplate");

	tClickButton:EnableMouse(false);
	tClickButton:RegisterForClicks("AnyUp");

	VUHDO_PixelUtil.SetPoint(tClickButton, "TOPLEFT", aButton, "TOPLEFT", 0, 0);
	VUHDO_PixelUtil.SetPoint(tClickButton, "BOTTOMRIGHT", aButton, "BOTTOMRIGHT", 0, 0);

	VUHDO_safeSetAttribute(tClickButton, "useparent-unit", true);
	VUHDO_safeSetAttribute(tClickButton, "useOnKeyDown", false);
	VUHDO_safeSetAttribute(tClickButton, "type", "cancelaura");

	aButton["vuhdo_dropdown_click_button"] = tClickButton;

	return tClickButton;

end



--
local function VUHDO_setupDropdownButtonAttributes(aButton, aModiKey, aButtonId)

	tClickButton = VUHDO_getDropdownClickButton(aButton, true);

	if not tClickButton then
		VUHDO_safeSetAttribute(aButton, aModiKey .. "type" .. aButtonId, "togglemenu");

		return;
	end

	VUHDO_safeSetAttribute(aButton, aModiKey .. "type" .. aButtonId, "click");
	VUHDO_safeSetAttribute(aButton, aModiKey .. "clickbutton" .. aButtonId, tClickButton);
	VUHDO_safeSetAttribute(tClickButton, aModiKey .. "type" .. aButtonId, "togglemenu");

	return;

end



--
local tBinding;
local tHasDropdown;
local function VUHDO_setupDropdownClickButtonAttributes(aButton)

	tHasDropdown = false;

	for tNoMinus, tWithMinus in pairs(VUHDO_MODIFIER_KEYS) do
		for tCnt = 1, VUHDO_NUM_MOUSE_BUTTONS do
			tBinding = VUHDO_SPELL_ASSIGNMENTS[tNoMinus .. tCnt];

			if tBinding and tBinding[3] and strlower(tBinding[3]) == "dropdown" then
				tHasDropdown = true;

				break;
			end
		end

		if tHasDropdown then
			break;
		end
	end

	tClickButton = VUHDO_getDropdownClickButton(aButton, tHasDropdown);

	if not tClickButton then
		return;
	end

	for tNoMinus, tWithMinus in pairs(VUHDO_MODIFIER_KEYS) do
		for tCnt = 1, VUHDO_NUM_MOUSE_BUTTONS do
			VUHDO_safeSetAttribute(tClickButton, tWithMinus .. "type" .. tCnt, nil);
			VUHDO_safeSetAttribute(aButton, tWithMinus .. "clickbutton" .. tCnt, nil);
		end
	end

	for tNoMinus, tWithMinus in pairs(VUHDO_MODIFIER_KEYS) do
		for tCnt = 1, VUHDO_NUM_MOUSE_BUTTONS do
			tBinding = VUHDO_SPELL_ASSIGNMENTS[tNoMinus .. tCnt];

			if tBinding and tBinding[3] and strlower(tBinding[3]) == "dropdown" then
				VUHDO_setupDropdownButtonAttributes(aButton, tWithMinus, tCnt);
			end
		end
	end

	return;

end



local VUHDO_REZ_SPELLS_NAMES = {
	[VUHDO_SPELL_ID.REDEMPTION] = true,
	[VUHDO_SPELL_ID.ABSOLUTION] = true,
	[VUHDO_SPELL_ID.INTERCESSION] = true,
	[VUHDO_SPELL_ID.ANCESTRAL_SPIRIT] = true,
	[VUHDO_SPELL_ID.ANCESTRAL_VISION] = true,
	[VUHDO_SPELL_ID.REVIVE] = true,
	[VUHDO_SPELL_ID.REBIRTH] = true,
	[VUHDO_SPELL_ID.REVITALIZE] = true,
	[VUHDO_SPELL_ID.RESURRECTION] = true,
	[VUHDO_SPELL_ID.MASS_RESURRECTION] = true,
	[VUHDO_SPELL_ID.RESUSCITATE] = true,
	[VUHDO_SPELL_ID.REAWAKEN] = true,
	[VUHDO_SPELL_ID.RAISE_ALLY] = true,
	[VUHDO_SPELL_ID.RETURN] = true,
	[VUHDO_SPELL_ID.MASS_RETURN] = true,
};



--
local tUnit, tInfo;
local tMacroId, tMacroText;
local tActionLow;
local function _VUHDO_setupHealButtonAttributes(aModiKey, aButtonId, anAction, aButton, anIsTgButton, anIndex)

	tUnit = aButton["raidid"];

	if not anAction then
		return;
	end

	tActionLow = strlower(anAction);

	if tActionLow then
		if "assist" == tActionLow then
			VUHDO_safeSetAttribute(aButton, aModiKey .. "type" .. aButtonId, "macro");
			VUHDO_safeSetAttribute(aButton, aModiKey .. "macrotext" .. aButtonId, VUHDO_buildAssistMacroText(tUnit));
		elseif "focus" == tActionLow then
			VUHDO_safeSetAttribute(aButton, aModiKey .. "type" .. aButtonId, "macro");
			VUHDO_safeSetAttribute(aButton, aModiKey .. "macrotext" .. aButtonId, VUHDO_buildFocusMacroText(tUnit));
		elseif "target" == tActionLow then
			VUHDO_safeSetAttribute(aButton, aModiKey .. "type" .. aButtonId, "macro");
			VUHDO_safeSetAttribute(aButton, aModiKey .. "macrotext" .. aButtonId, VUHDO_buildTargetMacroText(tUnit));
		elseif "extraactionbutton" == tActionLow then
			VUHDO_safeSetAttribute(aButton, aModiKey .. "type" .. aButtonId, "macro");
			VUHDO_safeSetAttribute(aButton, aModiKey .. "macrotext" .. aButtonId, VUHDO_buildExtraActionButtonMacroText(tUnit));
		elseif "mouselook" == tActionLow then
			VUHDO_safeSetAttribute(aButton, aModiKey .. "type" .. aButtonId, "macro");
			VUHDO_safeSetAttribute(aButton, aModiKey .. "macrotext" .. aButtonId, VUHDO_buildMouseLookMacroText());
		elseif "ping" == tActionLow then
			VUHDO_safeSetAttribute(aButton, aModiKey .. "type" .. aButtonId, "macro");
			VUHDO_safeSetAttribute(aButton, aModiKey .. "macrotext" .. aButtonId, VUHDO_buildPingMacroText(tUnit));
		elseif "menu" == tActionLow or "tell" == tActionLow then
			VUHDO_safeSetAttribute(aButton, aModiKey .. "type" .. aButtonId, nil);
		elseif "dropdown" == tActionLow then
			VUHDO_setupDropdownButtonAttributes(aButton, aModiKey, aButtonId);
		else
			anAction = VUHDO_REPLACE_SPELL_NAME[anAction] or anAction;

			if VUHDO_isItemIdAction(anAction) then
				VUHDO_safeSetAttribute(aButton, aModiKey .. "type" .. aButtonId, "item");
				VUHDO_safeSetAttribute(aButton, aModiKey .. "item" .. aButtonId, anAction);
			elseif VUHDO_NATIVE_ASSIGN_SPELLS[anAction] then
				VUHDO_safeSetAttribute(aButton, aModiKey .. "type" .. aButtonId, "spell");
				VUHDO_safeSetAttribute(aButton, aModiKey .. "spell" .. aButtonId, anAction);
			elseif VUHDO_isSpellKnown(anAction) or VUHDO_IN_COMBAT_RELOG or anAction == "13" or anAction == "14" then -- Spells may not be initialized yet
				-- Dead players do not trigger "help/noharm" conditionals
				if VUHDO_REZ_SPELLS_NAMES[anAction] then
					VUHDO_safeSetAttribute(aButton, aModiKey .. "type" .. aButtonId, "macro");
					VUHDO_safeSetAttribute(aButton, aModiKey .. "macrotext" .. aButtonId, VUHDO_buildRezMacroText(anAction, tUnit));

					return;
				-- Cleansing charmed players is an offensive thing to do
				elseif VUHDO_BUFF_REMOVAL_SPELLS[anAction] then
					VUHDO_safeSetAttribute(aButton, aModiKey .. "type" .. aButtonId, "macro");
					VUHDO_safeSetAttribute(aButton, aModiKey .. "macrotext" .. aButtonId, VUHDO_buildPurgeMacroText(anAction, tUnit));

					return;
				else
					-- build a spell macro
					VUHDO_safeSetAttribute(aButton, aModiKey .. "type" .. aButtonId, "macro");
					VUHDO_safeSetAttribute(aButton, aModiKey .. "macrotext" .. aButtonId, VUHDO_buildMacroText(anAction, false, tUnit));
				end
			else
				tMacroId = GetMacroIndexByName(anAction);

				if tMacroId ~= 0 then -- Macro?
					_, _, tMacroText = GetMacroInfo(tMacroId);

					tMacroText = VUHDO_replaceMacroTemplates(tMacroText, tUnit);

					VUHDO_safeSetAttribute(aButton, aModiKey .. "type" .. aButtonId, "macro");
					VUHDO_safeSetAttribute(aButton, aModiKey .. "macrotext" .. aButtonId, tMacroText);
				elseif IsUsableItem(anAction) then -- Item?
					VUHDO_safeSetAttribute(aButton, aModiKey .. "type" .. aButtonId, "item");
					VUHDO_safeSetAttribute(aButton, aModiKey .. "item" .. aButtonId, anAction);
				else -- we don't know, assume it's a spell
					VUHDO_safeSetAttribute(aButton, aModiKey .. "type" .. aButtonId, "spell");
					VUHDO_safeSetAttribute(aButton, aModiKey .. "spell" .. aButtonId, anAction);
				end
			end
		end
	end

end



--
local tActionLow;
local tMacroId;
local tMacroText;
local tType;
local tTemplate;
function VUHDO_getSecureActionForBinding(anAction, anUsesPet)

	if not anAction or anAction == "" then
		return nil, nil;
	end

	tActionLow = strlower(anAction);

	if "assist" == tActionLow then
		tType = "macro";

		tTemplate = VUHDO_buildAssistSecureMacroTemplate(anUsesPet);
	elseif "focus" == tActionLow then
		tType = "macro";

		tTemplate = VUHDO_buildFocusSecureMacroTemplate(anUsesPet);
	elseif "target" == tActionLow then
		tType = "macro";

		tTemplate = VUHDO_buildTargetSecureMacroTemplate(anUsesPet);
	elseif "extraactionbutton" == tActionLow then
		tType = "macro";

		tTemplate = VUHDO_buildExtraActionButtonSecureMacroTemplate();
	elseif "mouselook" == tActionLow then
		tType = "macro";

		tTemplate = VUHDO_buildMouseLookMacroText();
	elseif "ping" == tActionLow then
		tType = "macro";

		tTemplate = VUHDO_buildPingSecureMacroTemplate();
	elseif "menu" == tActionLow or "tell" == tActionLow then
		return nil, nil;
	elseif "dropdown" == tActionLow then
		return "togglemenu", nil;
	else
		anAction = VUHDO_REPLACE_SPELL_NAME[anAction] or anAction;

		if VUHDO_isItemIdAction(anAction) then
			return "item", anAction;
		elseif VUHDO_NATIVE_ASSIGN_SPELLS[anAction] then
			return "spell", anAction;
		elseif VUHDO_isSpellKnown(anAction) or VUHDO_IN_COMBAT_RELOG or anAction == "13" or anAction == "14" then
			if VUHDO_REZ_SPELLS_NAMES[anAction] then
				tType = "macro";

				tTemplate = VUHDO_buildRezSecureMacroTemplate(anAction);
			elseif VUHDO_BUFF_REMOVAL_SPELLS[anAction] then
				tType = "macro";

				tTemplate = VUHDO_buildPurgeSecureMacroTemplate(anAction);
			else
				tType = "macro";

				tTemplate = VUHDO_buildSecureMacroTemplate(anAction, false);
			end
		else
			tMacroId = GetMacroIndexByName(anAction);

			if tMacroId ~= 0 then
				_, _, tMacroText = GetMacroInfo(tMacroId);

				tType = "macro";

				tTemplate = VUHDO_buildCustomMacroSecureTemplate(tMacroText);
			elseif IsUsableItem(anAction) then
				return "item", anAction;
			else
				return "spell", anAction, true;
			end
		end
	end

	return tType, tTemplate;

end



--
local tMacroId;
local tMacroText;
local tActionLow;
function VUHDO_getMacroTemplateForAction(anAction)

	if not anAction or anAction == "" then
		return "";
	end

	tActionLow = strlower(anAction);

	if "assist" == tActionLow then
		return VUHDO_buildAssistSecureMacroTemplate(true);
	elseif "focus" == tActionLow then
		return VUHDO_buildFocusSecureMacroTemplate(true);
	elseif "target" == tActionLow then
		return VUHDO_buildTargetSecureMacroTemplate(true);
	elseif "ping" == tActionLow then
		return VUHDO_buildPingSecureMacroTemplate();
	elseif "extraactionbutton" == tActionLow then
		return VUHDO_buildExtraActionButtonSecureMacroTemplate();
	elseif "mouselook" == tActionLow then
		return "";
	elseif "menu" == tActionLow or "tell" == tActionLow or "dropdown" == tActionLow then
		return "";
	end

	if VUHDO_isItemIdAction(anAction) then
		return "";
	end

	tMacroId = GetMacroIndexByName(anAction);

	if tMacroId ~= 0 then
		_, _, tMacroText = GetMacroInfo(tMacroId);

		return VUHDO_buildCustomMacroSecureTemplate(tMacroText);
	end

	if VUHDO_REZ_SPELLS_NAMES[anAction] then
		return VUHDO_buildRezSecureMacroTemplate(anAction);
	end

	if VUHDO_BUFF_REMOVAL_SPELLS[anAction] then
		return VUHDO_buildPurgeSecureMacroTemplate(anAction);
	end

	return VUHDO_buildSecureMacroTemplate(anAction, false);

end



--
local tUnit;
local tHostSpell;
local tSpellInfo;
local tActionLow;
local function VUHDO_setupHealButtonAttributes(aModiKey, aButtonId, anAction, aButton, anIsTgButton, anIndex)

	tUnit = aButton["raidid"];
	tActionLow = strlower(anAction);

	if anIsTgButton or tUnit == "focus" or (tUnit == "target" and "dropdown" ~= tActionLow) or VUHDO_isBossUnit(tUnit) then
		if not anIndex then
			tSpellInfo = VUHDO_HOSTILE_SPELL_ASSIGNMENTS[VUHDO_KEYS_MODIFIER[aModiKey] .. aButtonId];
			tHostSpell = tSpellInfo ~= nil and tSpellInfo[3] or "";
		else
			tHostSpell = VUHDO_SPELLS_KEYBOARD["HOSTILE_WHEEL"][anIndex][3];
		end

		VUHDO_safeSetAttribute(aButton, aModiKey .. "type" .. aButtonId, "macro");

		if (tHostSpell or "") ~= "" or (tActionLow or "") ~= "" then
			VUHDO_safeSetAttribute(aButton, aModiKey .. "macrotext" .. aButtonId,
				VUHDO_buildTargetButtonMacroText(tUnit, tActionLow, tHostSpell));
		else
			VUHDO_safeSetAttribute(aButton, aModiKey .. "macrotext" .. aButtonId, nil);
		end

		return;
	end

	if (tActionLow or "") == "" then
		VUHDO_safeSetAttribute(aButton, aModiKey .. "type" .. aButtonId, nil);
		VUHDO_safeSetAttribute(aButton, aModiKey .. "clickbutton" .. aButtonId, nil);

		if aButton["vuhdo_dropdown_click_button"] then
			VUHDO_safeSetAttribute(aButton["vuhdo_dropdown_click_button"], aModiKey .. "type" .. aButtonId, nil);
		end

		return;
	else
		_VUHDO_setupHealButtonAttributes(aModiKey, aButtonId, anAction, aButton, anIsTgButton, anIndex);
	end

end



--
local tString, tAssignIdx, tFriendSpell, tHostSpell;
local function VUHDO_getWheelDefString()
	tString = "";
	for tIndex, tValue in pairs(VUHDO_WHEEL_BINDINGS) do
		tAssignIdx = VUHDO_WHEEL_INDEX_BINDING[tIndex];
		tFriendSpell = VUHDO_SPELLS_KEYBOARD["HOSTILE_WHEEL"][tAssignIdx][3];
		tHostSpell = VUHDO_SPELLS_KEYBOARD["WHEEL"][tAssignIdx][3];

		if #tFriendSpell > 0 or #tHostSpell > 0 then
			tString = format("%sself:SetBindingClick(0, \"%s\", self:GetName(), \"w%d\");", tString, tValue, tIndex);
		end
	end
	return tString;
end



--
local tString;
local function VUHDO_getInternalKeyString()
	tString = "";
	for tIndex, tEntries in pairs(VUHDO_SPELLS_KEYBOARD["INTERNAL"]) do
		if (tEntries[2] or "") ~= "" then
			tString = format("%sself:SetBindingClick(0, [=[%s]=], self:GetName(), \"ik%d\");", tString, tEntries[2], tIndex);
		end
	end
	return tString;
end



--
function VUHDO_generateOnEnterCode()

	return sClearBindsSnippet .. VUHDO_getWheelDefString() .. VUHDO_getInternalKeyString();

end



--
function VUHDO_generateOnLeaveCode()

	return sClearBindsSnippet;

end



--
local function VUHDO_generateOnShowCode(anOnEnterCode)

	return sOnShowSnippetPrefix .. anOnEnterCode .. sOnShowSnippetSuffix;

end



--
local tHeader;
local tSetupCode;
local tRemoveCode;
local tEnterCode;
local tLeaveCode;
function VUHDO_updateBindingCodeAttributes()

	tHeader = _G["VuhDoHealButtonSecureHeaderFrame"];

	if not tHeader then
		return;
	end

	tSetupCode = VUHDO_generateSetupClicksCode();
	tRemoveCode = VUHDO_generateRemoveClicksCode();
	tEnterCode = VUHDO_generateOnEnterCode();
	tLeaveCode = VUHDO_generateOnLeaveCode();

	tHeader:SetAttribute("vuhdo_setup_clicks", tSetupCode);
	tHeader:SetAttribute("vuhdo_remove_clicks", tRemoveCode);
	tHeader:SetAttribute("vuhdo_setup_onenter", tEnterCode);
	tHeader:SetAttribute("vuhdo_setup_onleave", tLeaveCode);

	return;

end



--
local tDebuffFrame;
local tPreAction;
local tIsWheel;
local tIsHostileButton;
local tHostSpell;
local tOnEnterCode;
local tBinding;
local tHeaderFrame;
local tRequiresPet;
local tRequiresName;
local tRequiresTarget;
local tInfo;
function VUHDO_setupAllHealButtonAttributes(aButton, aUnit, anIsDisable, aForceTarget, anIsTgButton, anIsIcButton)

	if anIsTgButton then
		VUHDO_safeSetAttribute(aButton, "type", "cancelaura");
	end

	if aUnit and not anIsIcButton then
		if VUHDO_safeSetAttribute(aButton, "unit", aUnit) then
			aButton["raidid"] = aUnit;

			VUHDO_syncAuraContainersForButton(aButton, aUnit);

			if not anIsTgButton then
				for tCnt = 40, VUHDO_CONFIG["CUSTOM_DEBUFF"]["max_num"] + 39 do
					tDebuffFrame = VUHDO_getBarIconFrame(aButton, tCnt);

					if tDebuffFrame then
						if VUHDO_safeSetAttribute(tDebuffFrame, "unit", aUnit) then
							tDebuffFrame["raidid"] = aUnit;
						end
					end
				end
			end
		end
	end

	if not aButton:GetAttribute("vd_tt_hook") then
		if anIsIcButton then
			aButton:HookScript("OnEnter", function(self) VUHDO_showDebuffTooltip(self); VuhDoActionOnEnter(VUHDO_findButtonFromChild(self)) end);
			aButton:HookScript("OnLeave", function(self) VUHDO_hideDebuffTooltip(); VuhDoActionOnLeave(VUHDO_findButtonFromChild(self)) end);
		else
			aButton:HookScript("OnEnter",	function(self) VuhDoActionOnEnter(self); end);
			aButton:HookScript("OnLeave",	function(self) VuhDoActionOnLeave(self); end);
		end

		VUHDO_safeSetAttribute(aButton, "vd_tt_hook", true);
	end

	if sIsCliqueCompat then
		VUHDO_PixelUtil.EnableMouseWheel(aButton, 1);

		return;
	end

	tPreAction = anIsDisable and "" or aForceTarget and "target" or nil;

	tIsHostileButton = anIsTgButton or (aUnit and (aUnit == "focus" or aUnit == "target" or VUHDO_isBossUnit(aUnit)));

	if tIsHostileButton then
		for tNoMinus, tWithMinus in pairs(VUHDO_MODIFIER_KEYS) do
			for tCnt = 1, 16 do
				tBinding = VUHDO_SPELL_ASSIGNMENTS[format("%s%d", tNoMinus, tCnt)];

				VUHDO_setupHealButtonAttributes(tWithMinus, tCnt,
					tPreAction or tBinding ~= nil and tBinding[3] or "",
					aButton, anIsTgButton);
			end
		end
	else
		if not InCombatLockdown() and not tPreAction then
			VUHDO_updateBindingCodeAttributes();

			tRequiresPet, tRequiresName, tRequiresTarget = VUHDO_getBindingAttributeRequirements();

			tInfo = VUHDO_RAID[aUnit];

			if tRequiresPet and tInfo and tInfo["petUnit"] then
				VUHDO_safeSetAttribute(aButton, "vuhdo-pet", tInfo["petUnit"]);
			end

			if tRequiresName and tInfo and tInfo["name"] and not tInfo["hasSecretName"] then
				VUHDO_safeSetAttribute(aButton, "vuhdo-name", VUHDO_getUnitExternalName(aUnit) or tInfo["name"]);
			end

			if tRequiresTarget and tInfo and tInfo["targetUnit"] then
				VUHDO_safeSetAttribute(aButton, "vuhdo-target", tInfo["targetUnit"]);
			end

			tHeaderFrame = _G["VuhDoHealButtonSecureHeaderFrame"];

			if tHeaderFrame then
				VUHDO_setupDropdownClickButtonAttributes(aButton);

				tHeaderFrame:SetFrameRef("vuhdo_setup_button", aButton);

				tHeaderFrame:Execute([[
					local button = self:GetFrameRef("vuhdo_setup_button")
					self:RunFor(button, self:GetAttribute("vuhdo_setup_clicks"))
				]]);

				VUHDO_safeSetAttribute(aButton, "_onenter", tHeaderFrame:GetAttribute("vuhdo_setup_onenter"));
				VUHDO_safeSetAttribute(aButton, "_onleave", tHeaderFrame:GetAttribute("vuhdo_setup_onleave"));
			end
		else
			for tNoMinus, tWithMinus in pairs(VUHDO_MODIFIER_KEYS) do
				for tCnt = 1, 16 do
					tBinding = VUHDO_SPELL_ASSIGNMENTS[format("%s%d", tNoMinus, tCnt)];

					VUHDO_setupHealButtonAttributes(tWithMinus, tCnt,
						tPreAction or tBinding ~= nil and tBinding[3] or "",
						aButton, anIsTgButton);
				end
			end
		end
	end

	tIsWheel = false;

	for tIndex, tSpellDescr in pairs(VUHDO_SPELLS_KEYBOARD["WHEEL"]) do
		tHostSpell = VUHDO_SPELLS_KEYBOARD["HOSTILE_WHEEL"][tIndex][3];

		if #tSpellDescr[3] > 0 or #tHostSpell > 0 then
			tIsWheel = true;

			VUHDO_setupHealButtonAttributes("", tSpellDescr[2], tSpellDescr[3], aButton, anIsTgButton, tIndex);
		end
	end

	for tIndex, tEntries in pairs(VUHDO_SPELLS_KEYBOARD["INTERNAL"]) do
		if VUHDO_isActionValid(tEntries[1], false) then
			_VUHDO_setupHealButtonAttributes("",  "-ik" .. tIndex, tEntries[1], aButton, anIsTgButton, tIndex);
		else
			VUHDO_safeSetAttribute(aButton, "type-ik" .. tIndex, "macro");
			VUHDO_safeSetAttribute(aButton, "macrotext-ik" .. tIndex, VUHDO_replaceMacroTemplates(tEntries[3] or "", aUnit));
		end
	end

	if VUHDO_BUTTON_CACHE[aButton] or VUHDO_BUTTON_CACHE[VUHDO_findButtonFromChild(aButton)] then
		tOnEnterCode = sClearBindsSnippet;

		if tIsWheel then
			tOnEnterCode = tOnEnterCode .. VUHDO_getWheelDefString();
		end

		tOnEnterCode = tOnEnterCode .. VUHDO_getInternalKeyString();

		VUHDO_safeSetAttribute(aButton, "_onenter", tOnEnterCode);
		VUHDO_safeSetAttribute(aButton, "_onleave", sClearBindsSnippet);
		VUHDO_safeSetAttribute(aButton, "_onshow", VUHDO_generateOnShowCode(tOnEnterCode));
		VUHDO_safeSetAttribute(aButton, "_onhide", sOnHideSnippet);

		VUHDO_safeSetAttribute(aButton, "vuhdo_onenter", tOnEnterCode);
		VUHDO_safeSetAttribute(aButton, "vuhdo_onleave", sClearBindsSnippet);

		tHeaderFrame = _G["VuhDoHealButtonSecureHeaderFrame"];

		if tHeaderFrame then
			if not aButton:GetAttribute("vuhdo_secureheader_wrap") then
				VUHDO_safeWrapScript(tHeaderFrame, aButton, "OnEnter", sOnEnterSnippet);
				VUHDO_safeWrapScript(tHeaderFrame, aButton, "OnLeave", sOnLeaveSnippet);

				VUHDO_safeSetAttribute(aButton, "vuhdo_secureheader_wrap", true);
			end
		end
	end

end
local VUHDO_setupAllHealButtonAttributes = VUHDO_setupAllHealButtonAttributes;



--
local tProhibitSmartCastOn = {
	["target"] = true,
	["assist"] = true,
	["focus"] = true,
	["menu"] = true,
	["dropdown"] = true,
	["tell"] = true,
	["boss1"] = true,
	["boss2"] = true,
	["boss3"] = true,
	["boss4"] = true,
	["boss5"] = true,
	["boss6"] = true,
	["boss7"] = true,
	["boss8"] = true,
};
-- Setup for smart cast
local tKey;
local function VUHDO_setupAllButtonsTo(aButton, aSpellName)
	for tNoMinus, tWithMinus in pairs(VUHDO_MODIFIER_KEYS) do
		for tCnt = 1, VUHDO_NUM_MOUSE_BUTTONS do
			tKey = tNoMinus .. tCnt;
			if not VUHDO_SPELL_ASSIGNMENTS[tKey] or not tProhibitSmartCastOn[VUHDO_SPELL_ASSIGNMENTS[tKey][3]] then
				VUHDO_setupHealButtonAttributes(tWithMinus, tCnt, aSpellName, aButton, false);
			end
		end
	end
end



--
function VUHDO_setupAllTargetButtonAttributes(aButton, aUnit)
	VUHDO_setupAllHealButtonAttributes(aButton, aUnit .. "target", false, false, true, false);
end



--
function VUHDO_setupAllTotButtonAttributes(aButton, aUnit)
	VUHDO_setupAllHealButtonAttributes(aButton, aUnit .. "targettarget", false, false, true, false);
end



--
function VUHDO_disableActions(aButton)
	VUHDO_setupAllHealButtonAttributes(aButton, nil, true, false, false, false);

	aButton:Hide(); -- For clearing mouse-wheel click bindings
	aButton:Show();
end



--
local tCursorItemType;
local tAbilities;
local tAbility;
local tUnit;
local tInfo;
local tBuff;
function VUHDO_setupSmartCast(aButton)

	if InCombatLockdown() or UnitIsDeadOrGhost("player")
		or (VUHDO_PLAYER_CLASS == "PRIEST" and GetShapeshiftForm() == 4) then -- Priest Spirit of Redemption?
		return false;
	end

	tUnit = aButton["raidid"];
	tInfo = VUHDO_RAID[tUnit];

	if not tInfo then return false; end

	-- Resurrect?
	if VUHDO_CONFIG["SMARTCAST_RESURRECT"] and tInfo["dead"] then
		local tMainRes = VUHDO_getResurrectionSpells();
		if tMainRes then
			VUHDO_setupAllButtonsTo(aButton, tMainRes);
			return true;
		end
	end

	if not (tInfo["hasSecretRange"] or (issecretvalue and issecretvalue(tInfo["baseRange"]))) and not tInfo["baseRange"] then
		return false;
	end

	-- Trade?
	tCursorItemType = GetCursorInfo();
	if "item" == tCursorItemType or "money" == tCursorItemType then
		DropItemOnUnit(tUnit);
		VUHDO_disableActions(aButton);
		return true;
	end

	-- Cleanse?
	if VUHDO_CONFIG["SMARTCAST_CLEANSE"] and not tInfo["dead"] then
		if tInfo["debuff"] and VUHDO_DEBUFF_TYPE_NONE ~= tInfo["debuff"] then
			if tInfo["canAttack"] then
				tAbilities = VUHDO_getPurgeAbilities();
			else
				tAbilities = VUHDO_getDispelAbilities();
			end

			tAbility = tAbilities[tInfo["debuff"]];

			-- never smart cast cleanse a tank with BoP to avoid aggro loss
			if tAbility and
				(tInfo["role"] ~= VUHDO_ID_MELEE_TANK or tAbility ~= VUHDO_SPELL_ID.BLESSING_OF_PROTECTION) then
				VUHDO_setupAllButtonsTo(aButton, tAbility);

				return true;
			end
		end
	end

	-- Buff?
	if VUHDO_CONFIG["SMARTCAST_BUFF"] and tInfo["missbuff"] and not tInfo["dead"] then
		tBuff = tInfo["mibuvariants"];

		if VUHDO_isBuffOfTargetType(tBuff[1], VUHDO_BUFF_TARGET_HOSTILE) and not UnitIsEnemy("player", tUnit) then
			return false;
		else
			VUHDO_setupAllButtonsTo(aButton, tBuff[1]);
			VUHDO_setupHealButtonAttributes("", "2", tBuff[1], aButton, false);

			return true;
		end
	end

	return false;
end



--
local function VUHDO_keyDumpFormatYesNo(anIsYes)

	if anIsYes then
		return "|cff00ff00yes|r";
	end

	return "|cffff0000no|r";

end



--
local function VUHDO_keyDumpFormatValue(aValue)

	if aValue == nil or aValue == "" then
		return "-";
	end

	return tostring(aValue);

end



--
local function VUHDO_keyDumpFormatMacroText(aMacroText)

	if not aMacroText or aMacroText == "" then
		return "-";
	end

	return (gsub((gsub(tostring(aMacroText), "\r", "")), "\n", " | "));

end



--
local function VUHDO_keyDumpMatchesFilter(anAction, aFilter)

	if not aFilter or aFilter == "" then
		return true;
	end

	return strlower(anAction) == strlower(aFilter);

end



--
local function VUHDO_keyDumpStripColorCodes(aText)

	return (gsub((gsub(aText, "|c%x%x%x%x%x%x%x%x", "")), "|r", ""));

end



--
local function VUHDO_keyDumpFlushEntries()

	if #sKeyDumpLineEntries == 0 then
		return;
	end

	VUHDO_Msg(sKeyDumpLinePrefix .. tconcat(sKeyDumpLineEntries, "  "));
	twipe(sKeyDumpLineEntries);
	sKeyDumpLineWidth = 0;

	return;

end



--
local function VUHDO_keyDumpBeginEntries(aPrefix)

	VUHDO_keyDumpFlushEntries();
	sKeyDumpLinePrefix = aPrefix;

	return;

end



do
	--
	local tVisibleWidth;
	function VUHDO_keyDumpAddEntry(anEntry)

		tVisibleWidth = #VUHDO_keyDumpStripColorCodes(anEntry);

		if tVisibleWidth > sKeyDumpMaxLineWidth then
			VUHDO_keyDumpFlushEntries();
			tinsert(sKeyDumpLineEntries, anEntry);
			VUHDO_keyDumpFlushEntries();

			return;
		end

		if sKeyDumpLineWidth > 0 and (sKeyDumpLineWidth + 2 + tVisibleWidth) > sKeyDumpMaxLineWidth then
			VUHDO_keyDumpFlushEntries();
		end

		if sKeyDumpLineWidth > 0 then
			sKeyDumpLineWidth = sKeyDumpLineWidth + 2;
		end

		tinsert(sKeyDumpLineEntries, anEntry);
		sKeyDumpLineWidth = sKeyDumpLineWidth + tVisibleWidth;

		return;

	end
end



do
	--
	local tUpperModifierText;
	function VUHDO_keyDumpGetModifierKey(aModifierText)

		if not aModifierText or aModifierText == "" then
			return "";
		end

		tUpperModifierText = strupper(aModifierText);

		return (strfind(tUpperModifierText, "ALT") and "alt" or "")
			.. ((strfind(tUpperModifierText, "CTRL") or strfind(tUpperModifierText, "CONTROL")) and "ctrl" or "")
			.. (strfind(tUpperModifierText, "SHIFT") and "shift" or "");

	end
end



--
local function VUHDO_keyDumpGetButtonId(aButtonName)

	if aButtonName == "LeftButton" then
		return "1";
	elseif aButtonName == "RightButton" then
		return "2";
	elseif aButtonName == "MiddleButton" then
		return "3";
	end

	return (strmatch(aButtonName, "^Button(%d+)$"));

end



--
local function VUHDO_keyDumpGetModifierLabel(aModifierKey)

	if aModifierKey == "" then
		return "";
	end

	return aModifierKey .. "-";

end



--
local function VUHDO_keyDumpFormatBindingKeys(aKey1, aKey2, anUnboundText)

	if aKey1 and aKey2 then
		return aKey1 .. "/" .. aKey2;
	elseif aKey1 or aKey2 then
		return aKey1 or aKey2;
	end

	return anUnboundText;

end



do
	--
	local tBlizzType;
	function VUHDO_keyDumpGetBlizzConflictText(aModifierKey, aButtonId)

		tBlizzType = sKeyDumpBlizzBindings[aModifierKey .. aButtonId];

		if tBlizzType == ClickBindingType.Spell
			or tBlizzType == ClickBindingType.Macro
			or tBlizzType == ClickBindingType.PetAction then
			return " |cffFF0000CONFLICT|r Blizzard click binding overrides";
		end

		return "";

	end
end



--
local function VUHDO_keyDumpQueueAction(anAction)

	if sKeyDumpActions[anAction] then
		return;
	end

	sKeyDumpActions[anAction] = true;
	tinsert(sKeyDumpActionList, anAction);

	return;

end



do
	--
	local tIsKnown;
	local tBookSpellId;
	local tNameSpellId;
	local tPetSpellId;
	local tItemId;
	local tItemName;
	local tMacroId;
	local tIsSpellIdMismatch;
	local tEntry;
	local tLabelLength;
	function VUHDO_keyDumpAddNameResolutionEntry(anAction)

		tEntry = "|cffB0E0E6" .. anAction .. ":|r";
		tLabelLength = #tEntry;

		if sKeyDumpBuiltInCommands[strlower(anAction)] then
			tEntry = tEntry .. " command";
			tMacroId = GetMacroIndexByName(anAction);

			if tMacroId ~= 0 then
				tEntry = tEntry .. " macro |cffFF0000AMBIGUOUS|r";
			end

			VUHDO_keyDumpAddEntry(tEntry);

			return;
		end

		tIsKnown = VUHDO_isSpellKnown(anAction);
		tBookSpellId = VUHDO_getSpellbookSpellId(anAction);
		_, _, _, _, _, _, tNameSpellId = VUHDO_getSpellInfo(anAction);
		tPetSpellId = sKeyDumpPetSpellNames[anAction];
		tMacroId = GetMacroIndexByName(anAction);

		tIsSpellIdMismatch = tNameSpellId ~= nil and tBookSpellId ~= nil and tNameSpellId ~= tBookSpellId;

		if tIsSpellIdMismatch then
			tEntry = tEntry .. " book " .. tBookSpellId .. " name " .. tNameSpellId .. " |cffFF0000MISMATCH|r";
		elseif tBookSpellId then
			tEntry = tEntry .. " book " .. tBookSpellId;
		elseif tNameSpellId then
			tEntry = tEntry .. " spell " .. tNameSpellId;
		elseif tIsKnown then
			tEntry = tEntry .. " known";
		end

		if tPetSpellId then
			tEntry = tEntry .. " pet " .. tPetSpellId .. " |cffFF0000MISMATCH|r";
		end

		if VUHDO_isItemIdAction(anAction) then
			tItemId = strmatch(anAction, "^item:(%d+)$");
			tEntry = tEntry .. " item " .. tItemId;
			tItemName = GetItemInfo(anAction);

			if tItemName then
				tEntry = tEntry .. " [" .. tItemName .. "]";
			end
		elseif anAction == "13" or anAction == "14" then
			tEntry = tEntry .. " slot " .. anAction;
		elseif IsUsableItem(anAction) then
			tEntry = tEntry .. " item";
		end

		if tMacroId ~= 0 then
			tEntry = tEntry .. " macro";
		end

		if #tEntry == tLabelLength then
			tEntry = tEntry .. " none";
		end

		VUHDO_keyDumpAddEntry(tEntry);

		return;

	end
end



do
	--
	local tUpperModifierKey;
	function VUHDO_keyDumpQueueCastKeyOverlapNote(aCastKey, aCastLabel, aModifierKey, aButtonId, anAction)

		if not aCastKey or aCastKey == "" or aCastKey == "NONE" then
			return;
		end

		tUpperModifierKey = strupper(aModifierKey);

		if strfind(tUpperModifierKey, strupper(aCastKey)) then
			tinsert(sKeyDumpNotes, format("  |cffFFA500** Note:|r %s key %s overlaps mouse binding %s%s: %s",
				aCastLabel,
				aCastKey,
				VUHDO_keyDumpGetModifierLabel(aModifierKey),
				aButtonId,
				anAction));
		end

		return;

	end
end



do
	--
	local tBlizzProfileInfo;
	local tBindingCount;
	local tBlizzModifierText;
	local tModifierKey;
	local tButtonId;
	local tBlizzActionText;
	local tBlizzTypeName;
	function VUHDO_keyDumpPrintBlizzBindings()

		twipe(sKeyDumpBlizzBindings);
		tBlizzProfileInfo = GetClickBindingProfileInfo();
		tBindingCount = 0;

		VUHDO_Msg("|cffFFA500** Blizzard Click Bindings:|r");

		if not tBlizzProfileInfo then
			VUHDO_Msg("  None");

			return;
		end

		VUHDO_keyDumpBeginEntries("  ");

		for _, tBlizzEntry in ipairs(tBlizzProfileInfo) do
			if tBlizzEntry["button"] then
				tBlizzModifierText = GetStringFromModifiers(tBlizzEntry["modifiers"]);
				tModifierKey = VUHDO_keyDumpGetModifierKey(tBlizzModifierText);
				tButtonId = VUHDO_keyDumpGetButtonId(tBlizzEntry["button"]);

				if tButtonId then
					sKeyDumpBlizzBindings[tModifierKey .. tButtonId] = tBlizzEntry["type"];
				end

				if tBlizzEntry["type"] == ClickBindingType.Spell or tBlizzEntry["type"] == ClickBindingType.PetAction then
					tBlizzActionText = GetSpellName(tBlizzEntry["actionID"]) or tostring(tBlizzEntry["actionID"]);
				elseif tBlizzEntry["type"] == ClickBindingType.Macro then
					tBlizzActionText = GetMacroInfo(tBlizzEntry["actionID"]) or tostring(tBlizzEntry["actionID"]);
				elseif tBlizzEntry["type"] == ClickBindingType.Interaction then
					if tBlizzEntry["actionID"] == ClickBindingInteraction.Target then
						tBlizzActionText = "Target";
					else
						tBlizzActionText = "Menu";
					end
				else
					tBlizzActionText = "-";
				end

				tBlizzTypeName = sClickBindingTypeNames[tBlizzEntry["type"]] or "Unknown";

				tBindingCount = tBindingCount + 1;

				VUHDO_keyDumpAddEntry(format("%s-%s: %s %s",
					tBlizzModifierText ~= "" and tBlizzModifierText or "none",
					tBlizzEntry["button"],
					tBlizzTypeName,
					tBlizzActionText));
			end
		end

		VUHDO_keyDumpFlushEntries();

		if tBindingCount == 0 then
			VUHDO_Msg("  None");
		end

		return;

	end
end



--
local tIsCharmed;
function VUHDO_keyDumpPrintState(aNumPetSpells)

	tIsCharmed = UnitIsCharmed("player");

	VUHDO_Msg("|cffFFA500** State:|r");
	VUHDO_Msg(format("  |cffB0E0E6Pet:|r %s |cffB0E0E6Charmed:|r %s |cffB0E0E6Possess Bar:|r %s |cffB0E0E6Pet Spells:|r %s |cffB0E0E6Combat:|r %s",
		VUHDO_keyDumpFormatYesNo(UnitExists("pet")),
		(sSecretsEnabled and issecretvalue(tIsCharmed)) and VUHDO_registerDebugOutputSecret("State", "Player", "charmed", "%s", tIsCharmed) or VUHDO_keyDumpFormatYesNo(tIsCharmed),
		VUHDO_keyDumpFormatYesNo(IsPossessBarVisible()),
		VUHDO_keyDumpFormatValue(aNumPetSpells or 0),
		VUHDO_keyDumpFormatYesNo(InCombatLockdown())));

	return;

end



--
function VUHDO_keyDumpPrintCastSettings(aSelfCastKey, aFocusCastKey, aMouseoverCastKey)

	VUHDO_Msg("|cffFFA500** Game Cast Settings:|r");
	VUHDO_Msg(format("  |cffB0E0E6Auto Self Cast:|r %s |cffB0E0E6Self Cast Key:|r %s |cffB0E0E6Focus Cast Key:|r %s",
		VUHDO_keyDumpFormatYesNo(GetCVarBool("autoSelfCast")),
		VUHDO_keyDumpFormatValue(aSelfCastKey),
		VUHDO_keyDumpFormatValue(aFocusCastKey)));
	VUHDO_Msg(format("  |cffB0E0E6Mouseover Cast:|r %s |cffB0E0E6Mouseover Cast Key:|r %s |cffB0E0E6Key Down:|r %s |cffB0E0E6VuhDo Mouse Up:|r %s",
		VUHDO_keyDumpFormatYesNo(GetCVarBool("enableMouseoverCast")),
		VUHDO_keyDumpFormatValue(aMouseoverCastKey),
		VUHDO_keyDumpFormatYesNo(GetCVarBool("ActionButtonUseKeyDown")),
		VUHDO_keyDumpFormatYesNo(VUHDO_CONFIG["ON_MOUSE_UP"])));

	return;

end



do
	--
	local tSpellBookItemInfo;
	local tIsPetSpellListed;
	function VUHDO_keyDumpPrintPetSpellbook(aNumPetSpells)

		VUHDO_Msg("|cffFFA500** Pet Spellbook:|r");

		tIsPetSpellListed = false;

		if aNumPetSpells and aNumPetSpells > 0 then
			VUHDO_keyDumpBeginEntries("  ");

			for tSlot = 1, aNumPetSpells do
				tSpellBookItemInfo = GetSpellBookItemInfo(tSlot, SpellBookSpellBank.Pet);

				if tSpellBookItemInfo and tSpellBookItemInfo["name"] then
					tIsPetSpellListed = true;
					sKeyDumpPetSpellNames[tSpellBookItemInfo["name"]] = tSpellBookItemInfo["spellID"];

					VUHDO_keyDumpAddEntry(format("%s (%s)", tSpellBookItemInfo["name"], tostring(tSpellBookItemInfo["spellID"])));
				end
			end

			VUHDO_keyDumpFlushEntries();
		end

		if not tIsPetSpellListed then
			VUHDO_Msg("  None");
		end

		return;

	end
end



do
	--
	local tSpellAssignments;
	local tHostileAssignments;
	local tBindingCount;
	local tBinding;
	local tAction;
	local tModifierLabel;
	local tConflictText;
	local tMacroId;
	local tMacroBody;
	function VUHDO_keyDumpPrintBindings(anActionFilter, aSelfCastKey, aFocusCastKey, aMouseoverCastKey)

		tSpellAssignments = _G["VUHDO_SPELL_ASSIGNMENTS"] or sEmpty;
		tHostileAssignments = _G["VUHDO_HOSTILE_SPELL_ASSIGNMENTS"] or sEmpty;

		VUHDO_Msg("|cffFFA500** Bindings:|r");

		tBindingCount = 0;

		VUHDO_keyDumpBeginEntries("  |cffB0E0E6Mouse:|r ");

		for _, tModifierKey in ipairs(sKeyDumpModifierOrder) do
			for tCnt = 1, VUHDO_NUM_MOUSE_BUTTONS do
				tBinding = tSpellAssignments[tModifierKey .. tCnt];

				if tBinding then
					tAction = tBinding[3];

					if (tAction or "") ~= "" and VUHDO_keyDumpMatchesFilter(tAction, anActionFilter) then
						tBindingCount = tBindingCount + 1;
						tModifierLabel = VUHDO_keyDumpGetModifierLabel(tModifierKey);
						tConflictText = VUHDO_keyDumpGetBlizzConflictText(tModifierKey, tCnt);

						VUHDO_keyDumpAddEntry(format("|cffB0E0E6%s%s:|r %s%s", tModifierLabel, tCnt, tAction, tConflictText));

						VUHDO_keyDumpQueueAction(tAction);

						VUHDO_keyDumpQueueCastKeyOverlapNote(aSelfCastKey, "Self cast", tModifierKey, tCnt, tAction);
						VUHDO_keyDumpQueueCastKeyOverlapNote(aFocusCastKey, "Focus cast", tModifierKey, tCnt, tAction);
						VUHDO_keyDumpQueueCastKeyOverlapNote(aMouseoverCastKey, "Mouseover cast", tModifierKey, tCnt, tAction);
					end
				end
			end
		end

		VUHDO_keyDumpBeginEntries("  |cffB0E0E6Hostile:|r ");

		for _, tModifierKey in ipairs(sKeyDumpModifierOrder) do
			for tCnt = 1, VUHDO_NUM_MOUSE_BUTTONS do
				tBinding = tHostileAssignments[tModifierKey .. tCnt];

				if tBinding then
					tAction = tBinding[3];

					if (tAction or "") ~= "" and VUHDO_keyDumpMatchesFilter(tAction, anActionFilter) then
						tBindingCount = tBindingCount + 1;
						tModifierLabel = VUHDO_keyDumpGetModifierLabel(tModifierKey);
						tConflictText = VUHDO_keyDumpGetBlizzConflictText(tModifierKey, tCnt);

						VUHDO_keyDumpAddEntry(format("|cffB0E0E6%s%s:|r %s%s", tModifierLabel, tCnt, tAction, tConflictText));

						VUHDO_keyDumpQueueAction(tAction);
					end
				end
			end
		end

		VUHDO_keyDumpFlushEntries();

		for tNoteIdx = 1, #sKeyDumpNotes do
			VUHDO_Msg(sKeyDumpNotes[tNoteIdx]);
		end

		if tBindingCount == 0 then
			VUHDO_Msg("  None");
		end

		return;

	end
end



do
	--
	local tKeyboardSpells;
	local tBindingCount;
	local tAction;
	local tMacroId;
	local tMacroBody;
	local tKey1;
	local tKey2;
	local tKeyLabel;
	function VUHDO_keyDumpPrintGlobalKeys(anActionFilter)

		tKeyboardSpells = _G["VUHDO_SPELLS_KEYBOARD"] or sEmpty;

		VUHDO_Msg("|cffFFA500** Keys Global:|r");

		tBindingCount = 0;

		VUHDO_keyDumpBeginEntries("  ");

		for tCnt = 1, VUHDO_NUM_KEYBOARD_KEYS do
			tAction = tKeyboardSpells[format("SPELL%d", tCnt)];

			if (tAction or "") ~= "" and VUHDO_keyDumpMatchesFilter(tAction, anActionFilter) then
				tBindingCount = tBindingCount + 1;
				tKey1, tKey2 = GetBindingKey(format("VUHDO_KEY_ASSIGN_%d", tCnt));
				tKeyLabel = VUHDO_keyDumpFormatBindingKeys(tKey1, tKey2, "|cffFF0000UNBOUND|r");

				tMacroId = GetMacroIndexByName(format("VuhDoAuto%d", tCnt));

				if tMacroId ~= 0 then
					_, _, tMacroBody = GetMacroInfo(tMacroId);

					VUHDO_keyDumpAddEntry(format("%d %s: %s [%s]", tCnt, tKeyLabel, tAction, VUHDO_keyDumpFormatMacroText(tMacroBody)));
				else
					VUHDO_keyDumpAddEntry(format("%d %s: %s", tCnt, tKeyLabel, tAction));
				end

				VUHDO_keyDumpQueueAction(tAction);
			end
		end

		VUHDO_keyDumpFlushEntries();

		tKey1, tKey2 = GetBindingKey("VUHDO_KEY_ASSIGN_SMART_BUFF");
		tKeyLabel = VUHDO_keyDumpFormatBindingKeys(tKey1, tKey2, "none");

		VUHDO_Msg(format("  |cffB0E0E6Smart Buff:|r %s", tKeyLabel));

		if tBindingCount == 0 then
			VUHDO_Msg("  None");
		end

		return;

	end
end



do
	--
	local tKeyboardSpells;
	local tBindingCount;
	local tAction;
	local tKey;
	local tCustomMacro;
	local tEntry;
	function VUHDO_keyDumpPrintLocalKeys(anActionFilter)

		tKeyboardSpells = _G["VUHDO_SPELLS_KEYBOARD"] or sEmpty;

		VUHDO_Msg("|cffFFA500** Keys Local:|r");

		tBindingCount = 0;

		VUHDO_keyDumpBeginEntries("  ");

		for tIndex, tEntries in ipairs(tKeyboardSpells["INTERNAL"] or sEmpty) do
			tAction = tEntries[1];
			tKey = tEntries[2];
			tCustomMacro = tEntries[3];

			if (tAction or "") ~= "" and VUHDO_keyDumpMatchesFilter(tAction, anActionFilter) then
				tBindingCount = tBindingCount + 1;

				if (tKey or "") == "" then
					tEntry = format("|cffFF0000UNBOUND|r: %s", tAction);
				else
					tEntry = format("%s: %s", tKey, tAction);
				end

				if (tCustomMacro or "") ~= "" and not VUHDO_isActionValid(tAction, false) then
					tEntry = tEntry .. " custom=[" .. VUHDO_keyDumpFormatMacroText(tCustomMacro) .. "]";
				else
					VUHDO_keyDumpQueueAction(tAction);
				end

				VUHDO_keyDumpAddEntry(tEntry);
			end
		end

		VUHDO_keyDumpFlushEntries();

		if tBindingCount == 0 then
			VUHDO_Msg("  None");
		end

		return;

	end
end



do
	--
	local tKeyboardSpells;
	local tBindingCount;
	local tAssignIdx;
	local tWheelEntry;
	local tHostileEntry;
	local tFriendlyAction;
	local tHostileAction;
	function VUHDO_keyDumpPrintWheel(anActionFilter)

		tKeyboardSpells = _G["VUHDO_SPELLS_KEYBOARD"] or sEmpty;

		VUHDO_Msg("|cffFFA500** Mouse Wheel:|r");

		tBindingCount = 0;

		VUHDO_keyDumpBeginEntries("  ");

		for tIndex, tWheelLabel in ipairs(VUHDO_WHEEL_BINDINGS) do
			tAssignIdx = VUHDO_WHEEL_INDEX_BINDING[tIndex];
			tWheelEntry = (tKeyboardSpells["WHEEL"] or sEmpty)[tAssignIdx] or sEmpty;
			tHostileEntry = (tKeyboardSpells["HOSTILE_WHEEL"] or sEmpty)[tAssignIdx] or sEmpty;
			tFriendlyAction = tWheelEntry[3] or "";
			tHostileAction = tHostileEntry[3] or "";

			if (tFriendlyAction ~= "" or tHostileAction ~= "")
				and (VUHDO_keyDumpMatchesFilter(tFriendlyAction, anActionFilter)
					or VUHDO_keyDumpMatchesFilter(tHostileAction, anActionFilter)) then
				tBindingCount = tBindingCount + 1;

				if tFriendlyAction ~= "" then
					VUHDO_keyDumpQueueAction(tFriendlyAction);
				end

				if tHostileAction ~= "" then
					VUHDO_keyDumpQueueAction(tHostileAction);
				end

				if tFriendlyAction == "" then
					tFriendlyAction = "-";
				end

				if tHostileAction == "" then
					tHostileAction = "-";
				end

				VUHDO_keyDumpAddEntry(format("%s: %s / %s", tWheelLabel, tFriendlyAction, tHostileAction));
			end
		end

		VUHDO_keyDumpFlushEntries();

		if tBindingCount == 0 then
			VUHDO_Msg("  None");
		end

		return;

	end
end



do
	--
	local tItemId;
	local tItemName;
	local tUseSpellName;
	local tEntry;
	function VUHDO_keyDumpAddAutoFireSlotEntry(aLabel, aSlotNum, anIsEnabled)

		tEntry = format("|cffB0E0E6%s %d:|r %s", aLabel, aSlotNum, VUHDO_keyDumpFormatYesNo(anIsEnabled));

		if anIsEnabled then
			tItemId = GetInventoryItemID("player", aSlotNum);

			if tItemId then
				tItemName = GetItemInfo(tItemId);
				_, tUseSpellName = GetItemSpell(tItemId);
				tEntry = tEntry .. " " .. tostring(tItemId);

				if tItemName then
					tEntry = tEntry .. " [" .. tItemName .. "]";
				end

				if tUseSpellName then
					tEntry = tEntry .. " use=" .. tUseSpellName;
				else
					tEntry = tEntry .. " |cffFF0000NO USE|r";
				end
			else
				tEntry = tEntry .. " |cffFF0000NO USE|r";
			end
		end

		VUHDO_keyDumpAddEntry(tEntry);

		return;

	end
end



do
	--
	local tSpellConfig;
	local tIsMasterOn;
	local tIsAnyFireOptionOn;
	local tEntry;
	local tCustomSpell;
	local tCustomUnit;
	local tIsCustomOn;
	function VUHDO_keyDumpPrintAutoFire()

		tSpellConfig = _G["VUHDO_SPELL_CONFIG"] or sEmpty;

		VUHDO_Msg("|cffFFA500** Auto-Fire:|r");

		tIsMasterOn = tSpellConfig["IS_AUTO_FIRE"];

		VUHDO_Msg(format("  |cffB0E0E6Auto Fire:|r %s |cffB0E0E6Out Of Combat:|r %s |cffB0E0E6HoTs:|r %s",
			VUHDO_keyDumpFormatYesNo(tIsMasterOn),
			VUHDO_keyDumpFormatYesNo(tSpellConfig["IS_FIRE_OUT_FIGHT"]),
			VUHDO_keyDumpFormatYesNo(tSpellConfig["IS_FIRE_HOT"])));

		tIsAnyFireOptionOn = tSpellConfig["IS_FIRE_GLOVES"]
			or tSpellConfig["IS_FIRE_TRINKET_1"]
			or tSpellConfig["IS_FIRE_TRINKET_2"]
			or (tSpellConfig["IS_FIRE_CUSTOM_1"] and not VUHDO_strempty(tSpellConfig["FIRE_CUSTOM_1_SPELL"]))
			or (tSpellConfig["IS_FIRE_CUSTOM_2"] and not VUHDO_strempty(tSpellConfig["FIRE_CUSTOM_2_SPELL"]));

		if not tIsMasterOn and tIsAnyFireOptionOn then
			VUHDO_Msg("  |cffFF0000MASTER OFF|r sub-options enabled but will not fire");
		end

		VUHDO_keyDumpBeginEntries("  ");

		VUHDO_keyDumpAddAutoFireSlotEntry("Gloves", 10, tSpellConfig["IS_FIRE_GLOVES"]);
		VUHDO_keyDumpAddAutoFireSlotEntry("Trinket 1", 13, tSpellConfig["IS_FIRE_TRINKET_1"]);
		VUHDO_keyDumpAddAutoFireSlotEntry("Trinket 2", 14, tSpellConfig["IS_FIRE_TRINKET_2"]);

		for tCustomIdx = 1, 2 do
			tIsCustomOn = tSpellConfig["IS_FIRE_CUSTOM_" .. tCustomIdx];
			tCustomSpell = tSpellConfig["FIRE_CUSTOM_" .. tCustomIdx .. "_SPELL"];
			tCustomUnit = tSpellConfig["custom" .. tCustomIdx .. "Unit"] or "";
			tEntry = format("|cffB0E0E6Custom %d:|r %s", tCustomIdx, VUHDO_keyDumpFormatYesNo(tIsCustomOn));

			if tIsCustomOn and not VUHDO_strempty(tCustomSpell) then
				tEntry = tEntry .. " " .. tCustomSpell;

				if tCustomUnit ~= "" then
					tEntry = tEntry .. " unit=" .. tCustomUnit;
				end

				VUHDO_keyDumpQueueAction(tCustomSpell);
			end

			VUHDO_keyDumpAddEntry(tEntry);
		end

		VUHDO_keyDumpFlushEntries();

		return;

	end
end



do
	--
	local tAttrType;
	local tAttrSpell;
	local tAttrItem;
	local tAttrMacro;
	local tLowerAttrType;
	local tConflictText;
	local tEntry;
	function VUHDO_keyDumpAddButtonAttributeEntry(aButton, aLabel, anAttrPrefix, anAttrSuffix, aModifierKey, aButtonId)

		tAttrType = aButton:GetAttribute(anAttrPrefix .. "type" .. anAttrSuffix);
		tAttrSpell = aButton:GetAttribute(anAttrPrefix .. "spell" .. anAttrSuffix);
		tAttrItem = aButton:GetAttribute(anAttrPrefix .. "item" .. anAttrSuffix);
		tAttrMacro = aButton:GetAttribute(anAttrPrefix .. "macrotext" .. anAttrSuffix);

		tLowerAttrType = tAttrType and strlower(tostring(tAttrType)) or "";
		tConflictText = "";

		if aModifierKey and aButtonId
			and ("target" == tLowerAttrType or "menu" == tLowerAttrType or "togglemenu" == tLowerAttrType)
			and not sKeyDumpBlizzBindings[aModifierKey .. aButtonId] then
			tConflictText = " |cffFF0000CONFLICT|r no Blizzard interaction binding, click ignored";
		end

		tEntry = format("|cffB0E0E6%s:|r %s", aLabel, VUHDO_keyDumpFormatValue(tAttrType));

		if tAttrSpell and tAttrSpell ~= "" then
			tEntry = tEntry .. " spell=" .. tostring(tAttrSpell);
		end

		if tAttrItem and tAttrItem ~= "" then
			tEntry = tEntry .. " item=" .. tostring(tAttrItem);
		end

		if tAttrMacro and tAttrMacro ~= "" then
			tEntry = tEntry .. " macro=[" .. VUHDO_keyDumpFormatMacroText(tAttrMacro) .. "]";
		end

		tEntry = tEntry .. tConflictText;

		VUHDO_keyDumpAddEntry(tEntry);

		return;

	end
end



--
function VUHDO_keyDumpPrintAllNameResolutions()

	VUHDO_Msg("|cffFFA500** Name Resolution:|r");

	if #sKeyDumpActionList == 0 then
		VUHDO_Msg("  None");
	else
		VUHDO_keyDumpBeginEntries("  ");

		for tActionIdx = 1, #sKeyDumpActionList do
			VUHDO_keyDumpAddNameResolutionEntry(sKeyDumpActionList[tActionIdx]);
		end

		VUHDO_keyDumpFlushEntries();
	end

	return;

end



do
	--
	local tSpellAssignments;
	local tKeyboardSpells;
	local tFocusFrame;
	local tButton;
	local tButtons;
	local tBinding;
	local tAction;
	local tModifierLabel;
	local tAttrPrefix;
	local tKey;
	local tAssignIdx;
	local tWheelEntry;
	local tAttrSuffix;
	local tLabel;
	function VUHDO_keyDumpPrintButtonAttributes(anActionFilter)

		tSpellAssignments = _G["VUHDO_SPELL_ASSIGNMENTS"] or sEmpty;
		tKeyboardSpells = _G["VUHDO_SPELLS_KEYBOARD"] or sEmpty;

		tFocusFrame = VUHDO_getMouseFocus();
		tButton = tFocusFrame and VUHDO_findButtonFromChild(tFocusFrame);

		if tButton and not VUHDO_BUTTON_CACHE[tButton] then
			tButton = nil;
		end

		if not tButton then
			tButtons = VUHDO_getUnitButtonsSafe("player");

			for _, tUnitButton in pairs(tButtons) do
				tButton = tUnitButton;

				break;
			end
		end

		if tButton then
			VUHDO_Msg(format("|cffFFA500** Button Attributes:|r %s (%s)",
				tostring(tButton:GetName()),
				VUHDO_keyDumpFormatValue(tButton:GetAttribute("unit") or tButton["raidid"])));

			VUHDO_keyDumpBeginEntries("  |cffB0E0E6Mouse:|r ");

			for _, tModifierKey in ipairs(sKeyDumpModifierOrder) do
				for tCnt = 1, VUHDO_NUM_MOUSE_BUTTONS do
					tBinding = tSpellAssignments[tModifierKey .. tCnt];

					if tBinding then
						tAction = tBinding[3];

						if (tAction or "") ~= "" and VUHDO_keyDumpMatchesFilter(tAction, anActionFilter) then
							tAttrPrefix = VUHDO_MODIFIER_KEYS[tModifierKey];
							tModifierLabel = VUHDO_keyDumpGetModifierLabel(tModifierKey);
							tLabel = tModifierLabel .. tCnt;

							VUHDO_keyDumpAddButtonAttributeEntry(tButton, tLabel, tAttrPrefix, tCnt, tModifierKey, tCnt);
						end
					end
				end
			end

			VUHDO_keyDumpFlushEntries();

			VUHDO_keyDumpBeginEntries("  |cffB0E0E6Key:|r ");

			for tIndex, tEntries in ipairs(tKeyboardSpells["INTERNAL"] or sEmpty) do
				tAction = tEntries[1];
				tKey = tEntries[2];
				tAttrSuffix = "-ik" .. tIndex;

				if (tAction or "") ~= "" and VUHDO_keyDumpMatchesFilter(tAction, anActionFilter) then
					if (tKey or "") == "" then
						tLabel = format("ik%d", tIndex);
					else
						tLabel = tKey;
					end

					VUHDO_keyDumpAddButtonAttributeEntry(tButton, tLabel, "", tAttrSuffix);
				end
			end

			VUHDO_keyDumpFlushEntries();

			VUHDO_keyDumpBeginEntries("  |cffB0E0E6Wheel:|r ");

			for tIndex, tWheelLabel in ipairs(VUHDO_WHEEL_BINDINGS) do
				tAssignIdx = VUHDO_WHEEL_INDEX_BINDING[tIndex];
				tWheelEntry = (tKeyboardSpells["WHEEL"] or sEmpty)[tAssignIdx];

				if tWheelEntry then
					tAction = tWheelEntry[3];
					tAttrSuffix = tWheelEntry[2];

					if (tAction or "") ~= "" and tAttrSuffix and VUHDO_keyDumpMatchesFilter(tAction, anActionFilter) then
						VUHDO_keyDumpAddButtonAttributeEntry(tButton, tWheelLabel, "", tAttrSuffix);
					end
				end
			end

			VUHDO_keyDumpFlushEntries();
		else
			VUHDO_Msg("|cffFFA500** Button Attributes:|r");
			VUHDO_Msg("  None");
		end

		return;

	end
end



do
	--
	local tActionFilter;
	local tNumPetSpells;
	local tSelfCastKey;
	local tFocusCastKey;
	local tMouseoverCastKey;
	function VUHDO_dumpKeyDiagnostics(anActionFilter)

		twipe(sKeyDumpActions);
		twipe(sKeyDumpActionList);
		twipe(sKeyDumpPetSpellNames);
		twipe(sKeyDumpNotes);
		twipe(sKeyDumpLineEntries);
		sKeyDumpLineWidth = 0;
		sKeyDumpLinePrefix = "";

		tActionFilter = anActionFilter and strtrim(anActionFilter) or nil;

		VUHDO_initSpellbookSpellCache();

		tNumPetSpells = HasPetSpells();

		VUHDO_Msg("|cffFFD100--- Key Binding Diagnostics ---|r");

		if tActionFilter and tActionFilter ~= "" then
			VUHDO_Msg(format("|cffFFA500** Filter:|r %s", tActionFilter));
		end

		tSelfCastKey = GetModifiedClick("SELFCAST");
		tFocusCastKey = GetModifiedClick("FOCUSCAST");
		tMouseoverCastKey = GetModifiedClick("MOUSEOVERCAST");

		VUHDO_keyDumpPrintState(tNumPetSpells);
		VUHDO_keyDumpPrintCastSettings(tSelfCastKey, tFocusCastKey, tMouseoverCastKey);
		VUHDO_keyDumpPrintPetSpellbook(tNumPetSpells);
		VUHDO_keyDumpPrintBlizzBindings();
		VUHDO_keyDumpPrintBindings(tActionFilter, tSelfCastKey, tFocusCastKey, tMouseoverCastKey);
		VUHDO_keyDumpPrintGlobalKeys(tActionFilter);
		VUHDO_keyDumpPrintLocalKeys(tActionFilter);
		VUHDO_keyDumpPrintWheel(tActionFilter);
		VUHDO_keyDumpPrintAutoFire();
		VUHDO_keyDumpPrintAllNameResolutions();
		VUHDO_keyDumpPrintButtonAttributes(tActionFilter);

		VUHDO_Msg("|cffFFD100--- End of Key Binding Diagnostics ---|r");

		return;

	end
end



--
function VUHDO_keyHelp()

	VUHDO_Msg("|cffFFD100--- Key Commands ---|r");
	VUHDO_Msg("  |cffB0E0E6/vd key dump [action]|r - Dump mouse, keys global/local, wheel, auto-fire, conflicts, name resolution, and button attributes");
	VUHDO_Msg("  |cffB0E0E6/vd key|r - Show this help");
	VUHDO_Msg("|cffFFD100--- End of Key Commands ---|r");

	return;

end