local _;

local pairs = pairs;
local next = next;
local type = type;
local tostring = tostring;
local format = string.format;
local twipe = table.wipe;

local UnitClass = UnitClass;
local UnitFactionGroup = UnitFactionGroup;
local InCombatLockdown = InCombatLockdown;
local GetSpecialization = C_SpecializationInfo.GetSpecialization;
local GetSpecializationInfo = C_SpecializationInfo.GetSpecializationInfo;
local GetSpecializationInfoByID = GetSpecializationInfoByID;

local VUHDO_DEFAULT_KEY_LAYOUT_NAME_PREFIX = "VuhDo: ";
local VUHDO_KEYBOARD_WHEEL_NAMES = { "WHEEL", "HOSTILE_WHEEL" };

local sEmpty = { };
local sOwnFactionSpellNames = { };



--
local function VUHDO_getPlayerClass()

	if not VUHDO_PLAYER_CLASS then
		_, VUHDO_PLAYER_CLASS = UnitClass("player");
	end

	return VUHDO_PLAYER_CLASS;

end



--
local tSpecIndex;
local function VUHDO_getPlayerSpecKey()

	if VUHDO_FLAVOR_SPEC_TALENT_GROUPS == VUHDO_getFlavorSpecModel() then
		return (VUHDO_LibSpec.MySpecialization());
	end

	tSpecIndex = GetSpecialization();

	return tSpecIndex and (GetSpecializationInfo(tSpecIndex)) or nil;

end



--
local function VUHDO_getDefaultKeyLayoutById(aDefaultId)

	for _, tEntry in pairs(VUHDO_DEFAULT_KEY_LAYOUTS) do
		if tEntry["id"] == aDefaultId then
			return tEntry;
		end
	end

	return;

end



--
local function VUHDO_getKeyLayoutNameByDefaultId(aDefaultId)

	for tName, tLayout in pairs(VUHDO_SPELL_LAYOUTS) do
		if tLayout["DEFAULT_ID"] == aDefaultId then
			return tName;
		end
	end

	return;

end



--
local tSpecName;
local function VUHDO_getDefaultKeyLayoutName(aSpecKey, anEntry)

	if "string" == type(aSpecKey) then
		return VUHDO_DEFAULT_KEY_LAYOUT_NAME_PREFIX .. format(VUHDO_I18N_KEY_LAYOUT_STARTER, LOCALIZED_CLASS_NAMES_MALE[anEntry["class"]]);
	end

	if anEntry["i18n"] then
		tSpecName = _G[anEntry["i18n"]];
	else
		_, tSpecName = GetSpecializationInfoByID(aSpecKey);
	end

	return VUHDO_DEFAULT_KEY_LAYOUT_NAME_PREFIX
		.. format(VUHDO_I18N_KEY_LAYOUT_SPEC_CLASS, tSpecName or anEntry["id"], LOCALIZED_CLASS_NAMES_MALE[anEntry["class"]]);

end



--
local tKeyboard;
local function VUHDO_buildDefaultKeyLayoutKeys(someKeys)

	tKeyboard = VUHDO_createDefaultSpellsKeyboard();

	for _, tWheelName in pairs(VUHDO_KEYBOARD_WHEEL_NAMES) do
		for tKey, tBinding in pairs(someKeys[tWheelName] or sEmpty) do
			tKeyboard[tWheelName][tKey] = VUHDO_deepCopyTable(tBinding);
		end
	end

	return tKeyboard;

end



--
local function VUHDO_buildDefaultKeyLayout(aName, anEntry)

	return {
		["NAME"] = aName,
		["MOUSE"] = VUHDO_compressTable(VUHDO_deepCopyTable(anEntry["MOUSE"])),
		["HOSTILE_MOUSE"] = VUHDO_compressTable(VUHDO_deepCopyTable(anEntry["HOSTILE_MOUSE"])),
		["KEYS"] = VUHDO_compressTable(VUHDO_buildDefaultKeyLayoutKeys(anEntry["KEYS"])),
		["FIRE"] = VUHDO_deepCopyTable(anEntry["FIRE"]),
		["ANCHORS"] = VUHDO_compressTable(VUHDO_deepCopyTable(anEntry["ANCHORS"])),
		["DEFAULT_ID"] = anEntry["id"],
		["DEFAULT_VERSION"] = anEntry["version"],
		["DEFAULT_ANCHORS_VERSION"] = anEntry["anchorsVersion"],
	};

end



do
	--
	local tLayoutName;
	local function VUHDO_addDefaultKeyLayout(aSpecKey, anEntry)

		tLayoutName = VUHDO_getDefaultKeyLayoutName(aSpecKey, anEntry);

		if VUHDO_SPELL_LAYOUTS[tLayoutName] then
			tLayoutName = VUHDO_createNewLayoutName(tLayoutName, "VuhDo");
		end

		VUHDO_SPELL_LAYOUTS[tLayoutName] = VUHDO_buildDefaultKeyLayout(tLayoutName, anEntry);

		return;

	end



	--
	local tAddedIds;
	local tPlayerClass;
	function VUHDO_initDefaultKeyLayouts()

		VUHDO_SPELL_LAYOUTS = VUHDO_SPELL_LAYOUTS or { };
		VUHDO_GLOBAL_CONFIG["DEFAULT_KEY_LAYOUTS"] = VUHDO_GLOBAL_CONFIG["DEFAULT_KEY_LAYOUTS"] or { };

		tAddedIds = VUHDO_GLOBAL_CONFIG["DEFAULT_KEY_LAYOUTS"];
		tPlayerClass = VUHDO_getPlayerClass();

		for tSpecKey, tEntry in pairs(VUHDO_DEFAULT_KEY_LAYOUTS) do
			if tEntry["class"] == tPlayerClass and not tAddedIds[tEntry["id"]] then
				if not VUHDO_getKeyLayoutNameByDefaultId(tEntry["id"]) then
					VUHDO_addDefaultKeyLayout(tSpecKey, tEntry);
				end

				tAddedIds[tEntry["id"]] = true;
			end
		end

		return;

	end



	--
	local tExistingName;
	local tSelectedName;
	function VUHDO_resetDefaultKeyLayouts()

		tPlayerClass = VUHDO_getPlayerClass();

		for tSpecKey, tEntry in pairs(VUHDO_DEFAULT_KEY_LAYOUTS) do
			if tEntry["class"] == tPlayerClass then
				tExistingName = VUHDO_getKeyLayoutNameByDefaultId(tEntry["id"]);

				if tExistingName then
					VUHDO_SPELL_LAYOUTS[tExistingName] = VUHDO_buildDefaultKeyLayout(tExistingName, tEntry);
				else
					VUHDO_addDefaultKeyLayout(tSpecKey, tEntry);
				end
			end
		end

		tSelectedName = VUHDO_SPEC_LAYOUTS["selected"];

		if (VUHDO_SPELL_LAYOUTS[tSelectedName] or sEmpty)["DEFAULT_ID"] then
			VUHDO_activateLayout(tSelectedName);
		end

		return;

	end



	--
	local tRestoredCount;
	function VUHDO_restoreDefaultKeyLayouts()

		VUHDO_GLOBAL_CONFIG["DEFAULT_KEY_LAYOUTS"] = VUHDO_GLOBAL_CONFIG["DEFAULT_KEY_LAYOUTS"] or { };

		tAddedIds = VUHDO_GLOBAL_CONFIG["DEFAULT_KEY_LAYOUTS"];
		tPlayerClass = VUHDO_getPlayerClass();
		tRestoredCount = 0;

		for tSpecKey, tEntry in pairs(VUHDO_DEFAULT_KEY_LAYOUTS) do
			if tEntry["class"] == tPlayerClass and not VUHDO_getKeyLayoutNameByDefaultId(tEntry["id"]) then
				VUHDO_addDefaultKeyLayout(tSpecKey, tEntry);

				tAddedIds[tEntry["id"]] = true;
				tRestoredCount = tRestoredCount + 1;
			end
		end

		return tRestoredCount;

	end
end



do
	--
	local tEntry;
	function VUHDO_autoUpdateDefaultKeyLayoutAnchors()

		for _, tLayout in pairs(VUHDO_SPELL_LAYOUTS) do
			if tLayout["DEFAULT_ID"] and tLayout["ANCHORS"] then
				tEntry = VUHDO_getDefaultKeyLayoutById(tLayout["DEFAULT_ID"]);

				if tEntry and tEntry["anchorsVersion"] > (tLayout["DEFAULT_ANCHORS_VERSION"] or 0) then
					tLayout["ANCHORS"] = VUHDO_compressTable(VUHDO_deepCopyTable(tEntry["ANCHORS"]));
					tLayout["DEFAULT_ANCHORS_VERSION"] = tEntry["anchorsVersion"];
				end
			end
		end

		return;

	end
end



do
	--
	local tLayout;
	local tEntry;
	function VUHDO_getDefaultKeyLayoutUpdates(aName)

		tLayout = VUHDO_SPELL_LAYOUTS[aName];

		if not tLayout or not tLayout["DEFAULT_ID"] then
			return false, false;
		end

		tEntry = VUHDO_getDefaultKeyLayoutById(tLayout["DEFAULT_ID"]);

		if not tEntry then
			return false, false;
		end

		return tEntry["version"] > (tLayout["DEFAULT_VERSION"] or 0),
			tEntry["anchorsVersion"] > (tLayout["DEFAULT_ANCHORS_VERSION"] or 0);

	end
end



do
	--
	local tHasBindingsUpdate;
	local tHasAnchorsUpdate;
	function VUHDO_isDefaultKeyLayoutUpdateAvailable(aName)

		tHasBindingsUpdate, tHasAnchorsUpdate = VUHDO_getDefaultKeyLayoutUpdates(aName);

		return tHasBindingsUpdate or tHasAnchorsUpdate;

	end
end



do
	--
	local tLayout;
	local tEntry;
	local tHasBindingsUpdate;
	local tHasAnchorsUpdate;
	function VUHDO_updateDefaultKeyLayout(aName)

		tHasBindingsUpdate, tHasAnchorsUpdate = VUHDO_getDefaultKeyLayoutUpdates(aName);

		if not tHasBindingsUpdate and not tHasAnchorsUpdate then
			return;
		end

		tLayout = VUHDO_SPELL_LAYOUTS[aName];
		tEntry = VUHDO_getDefaultKeyLayoutById(tLayout["DEFAULT_ID"]);

		if tHasBindingsUpdate then
			VUHDO_SPELL_LAYOUTS[aName] = VUHDO_buildDefaultKeyLayout(aName, tEntry);
		else
			tLayout["ANCHORS"] = VUHDO_compressTable(VUHDO_deepCopyTable(tEntry["ANCHORS"]));
			tLayout["AURAS"] = nil;
			tLayout["AURA_GROUPS"] = nil;
			tLayout["AURA_GROUP_DISABLED"] = nil;
			tLayout["DEFAULT_ANCHORS_VERSION"] = tEntry["anchorsVersion"];
		end

		if VUHDO_SPEC_LAYOUTS["selected"] == aName then
			VUHDO_activateLayout(aName);
		end

		return;

	end
end



--
function VUHDO_getKeyLayoutLabel(aName)

	return VUHDO_isDefaultKeyLayoutUpdateAvailable(aName) and format(VUHDO_I18N_KEY_LAYOUT_UPDATE_AVAILABLE, aName) or aName;

end



do
	--
	local tFactionGroup;
	local tOwnSpellName;
	local function VUHDO_buildOwnFactionSpellNames()

		twipe(sOwnFactionSpellNames);

		tFactionGroup = UnitFactionGroup("player");

		if not tFactionGroup then
			return;
		end

		for _, tPair in pairs(VUHDO_FACTION_SPELL_PAIRS) do
			tOwnSpellName = tPair[tFactionGroup];

			if tOwnSpellName then
				for _, tSpellName in pairs(tPair) do
					sOwnFactionSpellNames[tSpellName] = tOwnSpellName;
				end
			end
		end

		return;

	end



	--
	local function VUHDO_swapFactionSpellsInBindings(someBindings)

		for _, tBinding in pairs(someBindings or sEmpty) do
			tBinding[3] = sOwnFactionSpellNames[tBinding[3]] or tBinding[3];
		end

		return;

	end



	--
	local tKeyboardKey;
	function VUHDO_applyFactionSpellsToBindings()

		VUHDO_buildOwnFactionSpellNames();

		if not next(sOwnFactionSpellNames) then
			return;
		end

		VUHDO_swapFactionSpellsInBindings(VUHDO_SPELL_ASSIGNMENTS);
		VUHDO_swapFactionSpellsInBindings(VUHDO_HOSTILE_SPELL_ASSIGNMENTS);
		VUHDO_swapFactionSpellsInBindings(VUHDO_SPELLS_KEYBOARD["WHEEL"]);
		VUHDO_swapFactionSpellsInBindings(VUHDO_SPELLS_KEYBOARD["HOSTILE_WHEEL"]);

		for tCnt = 1, VUHDO_NUM_KEYBOARD_KEYS do
			tKeyboardKey = "SPELL" .. tCnt;
			VUHDO_SPELLS_KEYBOARD[tKeyboardKey] = sOwnFactionSpellNames[VUHDO_SPELLS_KEYBOARD[tKeyboardKey]] or VUHDO_SPELLS_KEYBOARD[tKeyboardKey];
		end

		return;

	end
end



do
	--
	local tSpecEntry;
	local tPlayerClass;
	local function VUHDO_getDefaultKeyLayoutForSpec(aSpecKey)

		tPlayerClass = VUHDO_getPlayerClass();
		tSpecEntry = aSpecKey and VUHDO_DEFAULT_KEY_LAYOUTS[aSpecKey];

		if tSpecEntry and tSpecEntry["class"] == tPlayerClass then
			return tSpecEntry;
		end

		return VUHDO_DEFAULT_KEY_LAYOUTS[tPlayerClass];

	end



	--
	local tDefaultEntry;
	local tLayoutName;
	local tAssignedName;
	local tAutoAssignedName;
	local function VUHDO_assignDefaultKeyLayoutToSlot(aSpecSlot, aSpecKey)

		tDefaultEntry = VUHDO_getDefaultKeyLayoutForSpec(aSpecKey);
		tLayoutName = tDefaultEntry and VUHDO_getKeyLayoutNameByDefaultId(tDefaultEntry["id"]);

		if not tLayoutName then
			return false;
		end

		VUHDO_SPEC_LAYOUTS["autoAssigned"] = VUHDO_SPEC_LAYOUTS["autoAssigned"] or { };

		tAssignedName = VUHDO_SPEC_LAYOUTS[aSpecSlot] or "";
		tAutoAssignedName = VUHDO_SPEC_LAYOUTS["autoAssigned"][aSpecSlot];

		if tAssignedName ~= (tAutoAssignedName or "") or tAssignedName == tLayoutName then
			return false;
		end

		if not aSpecKey and tAssignedName ~= "" then
			return false;
		end

		VUHDO_SPEC_LAYOUTS[aSpecSlot] = tLayoutName;
		VUHDO_SPEC_LAYOUTS["autoAssigned"][aSpecSlot] = tLayoutName;

		return true;

	end



	--
	local tSpecSlot;
	local function VUHDO_assignDefaultKeyLayoutToActiveSlot()

		if not VUHDO_SPEC_LAYOUTS["isAutoAssign"] then
			return false;
		end

		tSpecSlot = VUHDO_getActiveSpecSlot();

		if not tSpecSlot then
			return false;
		end

		return VUHDO_assignDefaultKeyLayoutToSlot(tostring(tSpecSlot), VUHDO_getPlayerSpecKey());

	end



	--
	local function VUHDO_applyPendingLoadAuras()

		if VUHDO_SPEC_LAYOUTS["isLoadAurasPending"] then
			VUHDO_SPEC_LAYOUTS["isLoadAurasPending"] = nil;

			VUHDO_SPELL_CONFIG["IS_LOAD_AURAS"] = true;
			VUHDO_SPELL_CONFIG["IS_LOAD_AURAS_ONLY_ANCHORS"] = false;
		end

		return;

	end



	--
	local tActiveSlotLayoutName;
	local function VUHDO_activateAssignedKeyLayout()

		tActiveSlotLayoutName = VUHDO_SPEC_LAYOUTS[tostring(VUHDO_getActiveSpecSlot())];

		if VUHDO_strempty(tActiveSlotLayoutName) or tActiveSlotLayoutName == VUHDO_SPEC_LAYOUTS["selected"] then
			return;
		end

		VUHDO_applyPendingLoadAuras();
		VUHDO_activateLayout(tActiveSlotLayoutName);

		return;

	end



	--
	function VUHDO_applyDefaultKeyLayoutForActiveSpec()

		if InCombatLockdown() or not VUHDO_assignDefaultKeyLayoutToActiveSlot() then
			return;
		end

		VUHDO_activateAssignedKeyLayout();

		return;

	end



	--
	function VUHDO_assignDefaultKeyLayoutForSpecChange()

		VUHDO_assignDefaultKeyLayoutToActiveSlot();

		return;

	end



	--
	function VUHDO_selectDefaultKeyLayoutForLogin()

		if not VUHDO_SPEC_LAYOUTS or not VUHDO_SPELL_CONFIG or not VUHDO_assignDefaultKeyLayoutToActiveSlot() then
			return;
		end

		VUHDO_applyPendingLoadAuras();
		VUHDO_SPEC_LAYOUTS["selected"] = VUHDO_SPEC_LAYOUTS[tostring(VUHDO_getActiveSpecSlot())];

		return;

	end



	--
	local tSpecId;
	function VUHDO_initNewCharacterKeyLayouts()

		if not VUHDO_strempty(VUHDO_DEFAULT_LAYOUT) then
			return;
		end

		VUHDO_SPEC_LAYOUTS["isAutoAssign"] = true;
		VUHDO_SPEC_LAYOUTS["isLoadAurasPending"] = VUHDO_strempty(VUHDO_DEFAULT_PROFILE) or nil;

		if VUHDO_FLAVOR_SPEC_SPECIALIZATIONS == VUHDO_getFlavorSpecModel() then
			for tSpecCnt = 1, 4 do
				tSpecId = GetSpecializationInfo(tSpecCnt);

				if (VUHDO_DEFAULT_KEY_LAYOUTS[tSpecId] or sEmpty)["class"] then
					VUHDO_assignDefaultKeyLayoutToSlot(tostring(tSpecCnt), tSpecId);
				end
			end
		end

		VUHDO_assignDefaultKeyLayoutToActiveSlot();
		VUHDO_activateAssignedKeyLayout();

		return;

	end
end



do
	--
	local function VUHDO_getAnchorKeyByDefaultKey(someAnchors, aDefaultKey)

		for tAnchorKey, tAnchor in pairs(someAnchors) do
			if tAnchor["defaultKey"] == aDefaultKey then
				return tAnchorKey;
			end
		end

		return;

	end



	--
	local tIndex;
	local function VUHDO_getNextAnchorKey(someAnchors)

		tIndex = 1;

		while someAnchors[tostring(tIndex)] do
			tIndex = tIndex + 1;
		end

		return tostring(tIndex);

	end



	--
	local tAnchors;
	local tOverlayAdds;
	local tAddKey;
	function VUHDO_applyKeyLayoutAnchorOverlay(anOverlay, aPanelNum, anIsOnlyAnchors)

		tAnchors = (VUHDO_PANEL_SETUP[aPanelNum] or sEmpty)["AURA_ANCHORS"];

		if not tAnchors then
			return;
		end

		for tAnchorKey, tOverrides in pairs(anOverlay["set"] or sEmpty) do
			if tAnchors[tAnchorKey] then
				if anIsOnlyAnchors then
					tAnchors[tAnchorKey]["groupId"] = tOverrides["groupId"] or tAnchors[tAnchorKey]["groupId"];
				else
					for tField, tValue in pairs(tOverrides) do
						tAnchors[tAnchorKey][tField] = tValue;
					end
				end
			end
		end

		if anIsOnlyAnchors then
			return;
		end

		tOverlayAdds = anOverlay["add"] or sEmpty;

		for tAnchorKey, tAnchor in pairs(tAnchors) do
			if tAnchor["defaultKey"] and not tOverlayAdds[tAnchor["defaultKey"]] then
				tAnchors[tAnchorKey] = nil;
			end
		end

		for tDefaultKey, tFields in pairs(tOverlayAdds) do
			tAddKey = VUHDO_getAnchorKeyByDefaultKey(tAnchors, tDefaultKey);

			if not tAddKey then
				tAddKey = VUHDO_getNextAnchorKey(tAnchors);

				tAnchors[tAddKey] = VUHDO_deepCopyTable(VUHDO_DEFAULT_AURA_ANCHORS["1"]);
				tAnchors[tAddKey]["defaultKey"] = tDefaultKey;
			end

			for tField, tValue in pairs(tFields) do
				tAnchors[tAddKey][tField] = tValue;
			end
		end

		return;

	end
end