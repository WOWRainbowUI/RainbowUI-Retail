local _;

local pairs = pairs;
local ipairs = ipairs;
local tostring = tostring;
local min = math.min;
local max = math.max;
local twipe = table.wipe;
local tinsert = table.insert;
local format = string.format;

local GetTime = GetTime;
local InCombatLockdown = InCombatLockdown;
local issecretvalue = issecretvalue;

local AddAuraSound = C_UnitAuras and C_UnitAuras.AddAuraSound;
local RemoveAuraSound = C_UnitAuras and C_UnitAuras.RemoveAuraSound;
local GetUnitAuras = C_UnitAuras and C_UnitAuras.GetUnitAuras;
local IsAddOnRestrictionActive = C_RestrictedActions and C_RestrictedActions.IsAddOnRestrictionActive;
local AddOnRestrictionType = Enum and Enum.AddOnRestrictionType;
local UnitAuraSoundTrigger = Enum and Enum.UnitAuraSoundTrigger;

local VUHDO_AURA_SOUND_TRIGGER_LABELS = { "aura added", "stacks changed", "aura removed" };

local VUHDO_CONFIG;
local VUHDO_RAID;
local VUHDO_AURA_GROUPS;
local VUHDO_DEFAULT_AURA_GROUPS;
local VUHDO_AURA_GROUP_TYPE_FILTER;
local VUHDO_AURA_GROUP_TYPE_LIST;
local VUHDO_AURA_LIST_ENTRY_SPELL;
local VUHDO_AURA_LIST_ENTRY_BOUQUET;
local VUHDO_AURA_NAME_MATCH_SPELL_NAMES;
local VUHDO_AURA_SOUND_TRIGGER_KEYS;
local VUHDO_DEFAULT_AURA_SOUND_THROTTLE;
local VUHDO_DEFAULT_SOUND_CHANNEL;

local VUHDO_isConfigDemoUsers;
local VUHDO_getAuraGroupDisplayName;
local VUHDO_auraDiagEmitSection;
local VUHDO_auraDiagEmitItem;
local VUHDO_appendAuraSoundMatcherFromListGroup;
local VUHDO_getAuraGroup;
local VUHDO_getAuraGroupForUnit;
local VUHDO_getAllAuraGroups;
local VUHDO_isAuraMatchingGroupFilters;
local VUHDO_auraSourceMatchesFilter;
local VUHDO_playSoundFile;
local VUHDO_addResolvedAuraContainerSpellIds;
local VUHDO_isAuraModeContainers;

local sNativeTriggerEnums = {
	UnitAuraSoundTrigger and UnitAuraSoundTrigger["Added"],
	UnitAuraSoundTrigger and UnitAuraSoundTrigger["ApplicationsIncreased"],
	UnitAuraSoundTrigger and UnitAuraSoundTrigger["Removed"],
};

local sNextSoundTimes = { { }, { }, { } };
local sAuraSoundTracking = { };
local sAuraSoundTrackingPool;
local sNeedsAuraSoundTracking = false;
local sAuraFilters = { "HELPFUL", "HARMFUL" };
local sNativeAuraSoundIds = { };
local sNativeAuraSoundRecordPool;
local sLastClearedNativeAuraSoundCount = 0;
local sNativeClaimedSpellIds = { { }, { }, { } };
local sSoundInfoScratch = { };
local sNativeAuraSoundUnits = { };
local sPendingNativeAuraSoundUnits = { };
local sPendingNativeAuraSoundRetry = { };
local sPendingNativeAuraSoundClear = false;
local sSoundEnabledAuraGroups = { };
local sHasNativeAuraSoundsToRegister = nil;
local sNativeResolvedSpellIds = { };
local sSoundSkipListSpellEntries = { };
local sSoundListBouquetMatchers = { };
local sSoundMatcherVisitedGroupIds = { };

local sEmpty = { };



--
function VUHDO_auraSoundsInitLocalOverrides()

	VUHDO_CONFIG = _G["VUHDO_CONFIG"];
	VUHDO_RAID = _G["VUHDO_RAID"];
	VUHDO_AURA_GROUPS = VUHDO_CONFIG and VUHDO_CONFIG["AURA_GROUPS"];

	VUHDO_DEFAULT_AURA_GROUPS = _G["VUHDO_DEFAULT_AURA_GROUPS"];
	VUHDO_AURA_GROUP_TYPE_FILTER = _G["VUHDO_AURA_GROUP_TYPE_FILTER"];
	VUHDO_AURA_GROUP_TYPE_LIST = _G["VUHDO_AURA_GROUP_TYPE_LIST"];
	VUHDO_AURA_LIST_ENTRY_SPELL = _G["VUHDO_AURA_LIST_ENTRY_SPELL"];
	VUHDO_AURA_LIST_ENTRY_BOUQUET = _G["VUHDO_AURA_LIST_ENTRY_BOUQUET"];
	VUHDO_AURA_NAME_MATCH_SPELL_NAMES = _G["VUHDO_AURA_NAME_MATCH_SPELL_NAMES"];
	VUHDO_AURA_SOUND_TRIGGER_KEYS = _G["VUHDO_AURA_SOUND_TRIGGER_KEYS"];
	VUHDO_DEFAULT_AURA_SOUND_THROTTLE = _G["VUHDO_DEFAULT_AURA_SOUND_THROTTLE"];
	VUHDO_DEFAULT_SOUND_CHANNEL = _G["VUHDO_DEFAULT_SOUND_CHANNEL"];

	VUHDO_isConfigDemoUsers = _G["VUHDO_isConfigDemoUsers"];
	VUHDO_getAuraGroupDisplayName = _G["VUHDO_getAuraGroupDisplayName"];
	VUHDO_auraDiagEmitSection = _G["VUHDO_auraDiagEmitSection"];
	VUHDO_auraDiagEmitItem = _G["VUHDO_auraDiagEmitItem"];
	VUHDO_appendAuraSoundMatcherFromListGroup = _G["VUHDO_appendAuraSoundMatcherFromListGroup"];
	VUHDO_getAuraGroup = _G["VUHDO_getAuraGroup"];
	VUHDO_getAuraGroupForUnit = _G["VUHDO_getAuraGroupForUnit"];
	VUHDO_getAllAuraGroups = _G["VUHDO_getAllAuraGroups"];
	VUHDO_isAuraMatchingGroupFilters = _G["VUHDO_isAuraMatchingGroupFilters"];
	VUHDO_auraSourceMatchesFilter = _G["VUHDO_auraSourceMatchesFilter"];
	VUHDO_playSoundFile = _G["VUHDO_playSoundFile"];
	VUHDO_addResolvedAuraContainerSpellIds = _G["VUHDO_addResolvedAuraContainerSpellIds"];
	VUHDO_isAuraModeContainers = _G["VUHDO_isAuraModeContainers"];

	sAuraSoundTrackingPool = VUHDO_createTablePool("AuraSoundTracking", 200);
	sNativeAuraSoundRecordPool = VUHDO_createTablePool("NativeAuraSound", 50);

	return;

end



--
function VUHDO_isNativeAuraSoundRestricted()

	if IsAddOnRestrictionActive then
		if IsAddOnRestrictionActive(AddOnRestrictionType and AddOnRestrictionType["Encounter"] or 1) then
			return true;
		end

		if IsAddOnRestrictionActive(AddOnRestrictionType and AddOnRestrictionType["Combat"] or 0)
			and IsAddOnRestrictionActive(AddOnRestrictionType and AddOnRestrictionType["ChallengeMode"] or 2) then
			return true;
		end
	end

	return false;

end



do
	--
	function VUHDO_hasAuraSound(aGroupOrEntry)

		if not aGroupOrEntry then
			return false;
		end

		for tCnt = 1, #VUHDO_AURA_SOUND_TRIGGER_KEYS do
			if (aGroupOrEntry[VUHDO_AURA_SOUND_TRIGGER_KEYS[tCnt]] or "") ~= "" then
				return true;
			end
		end

		return false;

	end



	--
	local tEntries;
	local tEntry;
	function VUHDO_auraGroupHasAnySound(aGroup)

		if VUHDO_hasAuraSound(aGroup) then
			return true;
		end

		if not aGroup or (aGroup["type"] or VUHDO_AURA_GROUP_TYPE_FILTER) ~= VUHDO_AURA_GROUP_TYPE_LIST then
			return false;
		end

		tEntries = aGroup["entries"];

		if not tEntries then
			return false;
		end

		for tCnt = 1, #tEntries do
			tEntry = tEntries[tCnt];

			if tEntry["entryType"] == VUHDO_AURA_LIST_ENTRY_SPELL and VUHDO_hasAuraSound(tEntry) then
				return true;
			end
		end

		return false;

	end
end



do
	--
	local tKey;
	local tValue;
	function VUHDO_getEntrySound(aGroup, anEntry, aTriggerIdx)

		tKey = VUHDO_AURA_SOUND_TRIGGER_KEYS[aTriggerIdx];
		tValue = anEntry[tKey];

		if tValue ~= nil then
			return tValue;
		end

		return aGroup[tKey];

	end
end



--
function VUHDO_needsAuraSoundTracking()

	return sNeedsAuraSoundTracking;

end



--
function VUHDO_invalidateNativeAuraSoundScanCache()

	sHasNativeAuraSoundsToRegister = nil;

	return;

end



--
function VUHDO_clearNativeAuraSounds()

	if InCombatLockdown() or VUHDO_isNativeAuraSoundRestricted() then
		sPendingNativeAuraSoundClear = true;

		return;
	end

	sLastClearedNativeAuraSoundCount = 0;

	for tSoundId, tRecord in pairs(sNativeAuraSoundIds) do
		RemoveAuraSound(tSoundId);
		sNativeAuraSoundRecordPool:release(tRecord);

		sLastClearedNativeAuraSoundCount = sLastClearedNativeAuraSoundCount + 1;
	end

	twipe(sNativeAuraSoundIds);
	twipe(sNativeAuraSoundUnits);
	twipe(sPendingNativeAuraSoundUnits);

	sPendingNativeAuraSoundClear = false;

	return;

end



do
	--
	local tEntries;
	local tEntry;
	local tValue;
	local function VUHDO_listGroupHasNativeAuraSoundSpellIds(aGroup)

		if not aGroup then
			return false;
		end

		twipe(sNativeResolvedSpellIds);
		tEntries = aGroup["entries"];

		if not tEntries then
			return false;
		end

		for tCnt = 1, #tEntries do
			tEntry = tEntries[tCnt];

			if tEntry["entryType"] == VUHDO_AURA_LIST_ENTRY_SPELL then
				tValue = tEntry["value"];

				if tEntry["isNameMatch"] and type(tValue) == "number" then
					tValue = VUHDO_AURA_NAME_MATCH_SPELL_NAMES[tValue] or tValue;
				end

				VUHDO_addResolvedAuraContainerSpellIds(sNativeResolvedSpellIds, tValue);
			end
		end

		return next(sNativeResolvedSpellIds) ~= nil;

	end



	--
	local function VUHDO_listGroupHasBouquetEntry(aGroup)

		if not aGroup then
			return false;
		end

		for _, tEntry in ipairs(aGroup["entries"] or sEmpty) do
			if tEntry["entryType"] == VUHDO_AURA_LIST_ENTRY_BOUQUET then
				return true;
			end
		end

		return false;

	end



	--
	local tAllGroups;
	local tGroupType;
	function VUHDO_computeHasNativeAuraSoundsToRegister()

		tAllGroups = VUHDO_getAllAuraGroups();

		if not tAllGroups then
			return false;
		end

		for tGroupId, tGroup in pairs(tAllGroups) do
			if VUHDO_getAuraGroup(tGroupId) then
				if VUHDO_auraGroupHasAnySound(tGroup) then
					tGroupType = tGroup["type"] or VUHDO_AURA_GROUP_TYPE_FILTER;

					if tGroupType == VUHDO_AURA_GROUP_TYPE_LIST and VUHDO_listGroupHasNativeAuraSoundSpellIds(tGroup) then
						return true;
					end
				end
			end
		end

		return false;

	end



	--
	local tAllGroups;
	local tGroupType;
	local tHasNativeSoundSpellIds;
	local tHasBouquetEntry;
	local tMatcher;
	local tHasMatcherContent;
	function VUHDO_rebuildSoundEnabledAuraGroups()

		twipe(sSoundEnabledAuraGroups);
		twipe(sSoundSkipListSpellEntries);
		twipe(sSoundListBouquetMatchers);

		sNeedsAuraSoundTracking = false;

		tAllGroups = VUHDO_getAllAuraGroups();

		if not tAllGroups then
			return;
		end

		for tGroupId, tGroup in pairs(tAllGroups) do
			if VUHDO_getAuraGroup(tGroupId) then
				if VUHDO_auraGroupHasAnySound(tGroup) then
					if (tGroup["soundStacks"] or "") ~= "" or (tGroup["soundRemoved"] or "") ~= "" then
						sNeedsAuraSoundTracking = true;
					end

					tGroupType = tGroup["type"] or VUHDO_AURA_GROUP_TYPE_FILTER;

					if tGroupType == VUHDO_AURA_GROUP_TYPE_FILTER then
						tinsert(sSoundEnabledAuraGroups, tGroupId);
					elseif tGroupType == VUHDO_AURA_GROUP_TYPE_LIST then
						tHasNativeSoundSpellIds = VUHDO_listGroupHasNativeAuraSoundSpellIds(tGroup);
						tHasBouquetEntry = VUHDO_listGroupHasBouquetEntry(tGroup);

						if tHasBouquetEntry or not tHasNativeSoundSpellIds then
							tinsert(sSoundEnabledAuraGroups, tGroupId);
						end

						if tHasNativeSoundSpellIds and tHasBouquetEntry then
							sSoundSkipListSpellEntries[tGroupId] = true;
						end

						if tHasBouquetEntry then
							twipe(sSoundMatcherVisitedGroupIds);

							tMatcher = {
								["spells"] = { },
								["dispels"] = { },
								["groupIds"] = { },
							};

							VUHDO_appendAuraSoundMatcherFromListGroup(tGroup, tGroupId, tMatcher, sSoundMatcherVisitedGroupIds, tHasNativeSoundSpellIds);

							tHasMatcherContent = next(tMatcher["spells"]) ~= nil or next(tMatcher["dispels"]) ~= nil or #tMatcher["groupIds"] > 0;

							if tHasMatcherContent then
								sSoundListBouquetMatchers[tGroupId] = tMatcher;
							end
						end
					end
				end
			end
		end

		return;

	end
end



do
	--
	local tPendingUnitCount;
	local tRegisteredUnitCount;
	local tRegistrationCount;
	local tGroupId;
	local tGroup;
	local tSoundCount;
	function VUHDO_dumpAuraSoundDiagnostics(aUnit)

		tPendingUnitCount = 0;
		tRegisteredUnitCount = 0;
		tRegistrationCount = 0;

		for _ in pairs(sPendingNativeAuraSoundUnits) do
			tPendingUnitCount = tPendingUnitCount + 1;
		end

		for _ in pairs(sNativeAuraSoundUnits) do
			tRegisteredUnitCount = tRegisteredUnitCount + 1;
		end

		for _ in pairs(sNativeAuraSoundIds) do
			tRegistrationCount = tRegistrationCount + 1;
		end

		VUHDO_auraDiagEmitSection("Aura sounds");

		VUHDO_auraDiagEmitItem(1, "State",
			"containers mode", VUHDO_isAuraModeContainers(),
			"native sounds restricted", VUHDO_isNativeAuraSoundRestricted(),
			"in combat", InCombatLockdown(),
			"needs tracking", sNeedsAuraSoundTracking,
			"has native sounds to register", sHasNativeAuraSoundsToRegister);

		VUHDO_auraDiagEmitItem(1, "Native registrations",
			"pending clear", sPendingNativeAuraSoundClear,
			"pending units", tPendingUnitCount,
			"registered units", tRegisteredUnitCount,
			"live registrations", tRegistrationCount,
			"removed by last clear", sLastClearedNativeAuraSoundCount);

		VUHDO_auraDiagEmitItem(1, format("Groups using the addon's own sound path (%d)", #sSoundEnabledAuraGroups));

		for tCnt = 1, #sSoundEnabledAuraGroups do
			tGroupId = sSoundEnabledAuraGroups[tCnt];
			tGroup = VUHDO_getAuraGroup(tGroupId);

			VUHDO_auraDiagEmitItem(2, format("\"%s\" [group %s]", tostring(VUHDO_getAuraGroupDisplayName(tGroupId)), tostring(tGroupId)),
				"type", tGroup and (tGroup["type"] or VUHDO_AURA_GROUP_TYPE_FILTER));
		end

		tSoundCount = 0;

		for tSoundId, tRecord in pairs(sNativeAuraSoundIds) do
			if tRecord["unit"] == aUnit then
				if tSoundCount == 0 then
					VUHDO_auraDiagEmitItem(1, format("Native sounds registered for %s", aUnit));
				end

				tSoundCount = tSoundCount + 1;

				VUHDO_auraDiagEmitItem(2, format("Spell %s %s", tostring(tRecord["spellId"]), VUHDO_AURA_SOUND_TRIGGER_LABELS[tRecord["triggerIdx"]] or tostring(VUHDO_AURA_SOUND_TRIGGER_KEYS[tRecord["triggerIdx"]])),
					"sound", tRecord["sound"],
					"from group", format("\"%s\" [group %s]", tostring(VUHDO_getAuraGroupDisplayName(tRecord["groupId"])), tostring(tRecord["groupId"])),
					"registration id", tSoundId);
			end
		end

		if tSoundCount == 0 then
			VUHDO_auraDiagEmitItem(1, format("No native sounds registered for %s", aUnit));
		end

		return;

	end
end



do
	--
	local tSoundId;
	local tRecord;
	function VUHDO_registerNativeAuraSoundForUnit(aUnit, aSpellId, aTriggerIdx, aSound, aThrottle, aChannel, aGroupId)

		if not aUnit or not aSpellId or aSound == nil or aSound == "" then
			return true;
		end

		if InCombatLockdown() or VUHDO_isNativeAuraSoundRestricted() then
			sPendingNativeAuraSoundUnits[aUnit] = true;

			return false;
		end

		if not sNativeTriggerEnums[aTriggerIdx] then
			return true;
		end

		if type(aSound) == "number" then
			sSoundInfoScratch["soundFileID"] = aSound;
			sSoundInfoScratch["soundFileName"] = nil;
		elseif type(aSound) == "string" then
			sSoundInfoScratch["soundFileID"] = nil;
			sSoundInfoScratch["soundFileName"] = aSound;
		else
			return true;
		end

		sSoundInfoScratch["unitToken"] = aUnit;
		sSoundInfoScratch["spellID"] = aSpellId;
		sSoundInfoScratch["throttleSeconds"] = max(0, min(5, aThrottle or VUHDO_DEFAULT_AURA_SOUND_THROTTLE));
		sSoundInfoScratch["outputChannel"] = aChannel or VUHDO_DEFAULT_SOUND_CHANNEL;

		tSoundId = AddAuraSound(sNativeTriggerEnums[aTriggerIdx], sSoundInfoScratch);

		if tSoundId then
			tRecord = sNativeAuraSoundRecordPool:get();
			tRecord["unit"] = aUnit;
			tRecord["spellId"] = aSpellId;
			tRecord["triggerIdx"] = aTriggerIdx;
			tRecord["sound"] = aSound;
			tRecord["groupId"] = aGroupId;

			sNativeAuraSoundIds[tSoundId] = tRecord;
		end

		return true;

	end
end



do
	--
	local tAllGroups;
	local tGroupType;
	local tEntries;
	local tEntry;
	local tValue;
	local tSound;
	local tRegistrationFailed;
	local tClaimedSpellIds;
	function VUHDO_syncNativeAuraSoundsForUnit(aUnit)

		if not VUHDO_isAuraModeContainers() or not aUnit then
			return true;
		end

		if VUHDO_isConfigDemoUsers() then
			return true;
		end

		if sNativeAuraSoundUnits[aUnit] then
			return true;
		end

		if sHasNativeAuraSoundsToRegister == nil then
			sHasNativeAuraSoundsToRegister = VUHDO_computeHasNativeAuraSoundsToRegister();
		end

		if not sHasNativeAuraSoundsToRegister then
			sNativeAuraSoundUnits[aUnit] = true;

			return true;
		end

		if InCombatLockdown() or VUHDO_isNativeAuraSoundRestricted() then
			sPendingNativeAuraSoundUnits[aUnit] = true;

			return false;
		end

		tAllGroups = VUHDO_getAllAuraGroups();
		tRegistrationFailed = false;

		if tAllGroups then
			for tGroupId, tGroup in pairs(tAllGroups) do
				if VUHDO_getAuraGroupForUnit(tGroupId, aUnit) then
					if VUHDO_auraGroupHasAnySound(tGroup) then
						tGroupType = tGroup["type"] or VUHDO_AURA_GROUP_TYPE_FILTER;

						if tGroupType == VUHDO_AURA_GROUP_TYPE_LIST then
							tEntries = tGroup["entries"];

							if tEntries then
								for tTriggerIdx = 1, #sNativeClaimedSpellIds do
									twipe(sNativeClaimedSpellIds[tTriggerIdx]);
								end

								for tCnt = 1, #tEntries do
									tEntry = tEntries[tCnt];

									if tEntry["entryType"] == VUHDO_AURA_LIST_ENTRY_SPELL then
										tValue = tEntry["value"];

										if tEntry["isNameMatch"] and type(tValue) == "number" then
											tValue = VUHDO_AURA_NAME_MATCH_SPELL_NAMES[tValue] or tValue;
										end

										twipe(sNativeResolvedSpellIds);
										VUHDO_addResolvedAuraContainerSpellIds(sNativeResolvedSpellIds, tValue);

										for tTriggerIdx = 1, #sNativeClaimedSpellIds do
											tSound = VUHDO_getEntrySound(tGroup, tEntry, tTriggerIdx);
											tClaimedSpellIds = sNativeClaimedSpellIds[tTriggerIdx];

											for tSpellId, _ in pairs(sNativeResolvedSpellIds) do
												if not tClaimedSpellIds[tSpellId] then
													tClaimedSpellIds[tSpellId] = true;

													if (tSound or "") ~= "" and sNativeTriggerEnums[tTriggerIdx] then
														if not VUHDO_registerNativeAuraSoundForUnit(aUnit, tSpellId, tTriggerIdx, tSound, tGroup["soundThrottle"], tGroup["soundChannel"], tGroupId) then
															tRegistrationFailed = true;
														end
													end
												end
											end
										end
									end
								end
							end
						end
					end
				end
			end
		end

		if tRegistrationFailed then
			sPendingNativeAuraSoundUnits[aUnit] = true;

			return false;
		end

		sNativeAuraSoundUnits[aUnit] = true;

		return true;

	end
end



--
function VUHDO_processPendingNativeAuraSounds()

	if InCombatLockdown() or VUHDO_isNativeAuraSoundRestricted() then
		return;
	end

	if sPendingNativeAuraSoundClear then
		VUHDO_clearNativeAuraSounds();

		if VUHDO_isAuraModeContainers() then
			VUHDO_initNativeAuraSounds();
		end

		return;
	end

	twipe(sPendingNativeAuraSoundRetry);

	for tUnit, _ in pairs(sPendingNativeAuraSoundUnits) do
		if not VUHDO_syncNativeAuraSoundsForUnit(tUnit) then
			sPendingNativeAuraSoundRetry[tUnit] = true;
		end
	end

	twipe(sPendingNativeAuraSoundUnits);

	for tUnit, _ in pairs(sPendingNativeAuraSoundRetry) do
		sPendingNativeAuraSoundUnits[tUnit] = true;
	end

	twipe(sPendingNativeAuraSoundRetry);

	return;

end



--
function VUHDO_initNativeAuraSounds()

	if not VUHDO_isAuraModeContainers() then
		return;
	end

	if not VUHDO_RAID then
		return;
	end

	for tUnit, _ in pairs(VUHDO_RAID) do
		VUHDO_syncNativeAuraSoundsForUnit(tUnit);
	end

	return;

end



do
	--
	local tGroup;
	local tSound;
	local tSuccess;
	local tNextTimes;
	function VUHDO_playAuraGroupSound(aGroupId, aTriggerIdx)

		if not aGroupId then
			return;
		end

		if _G["VUHDO_IS_CONFIG"] then
			return;
		end

		tGroup = VUHDO_AURA_GROUPS and VUHDO_AURA_GROUPS[aGroupId];

		if not tGroup then
			tGroup = VUHDO_DEFAULT_AURA_GROUPS and VUHDO_DEFAULT_AURA_GROUPS[aGroupId];
		end

		if not tGroup then
			return;
		end

		tSound = tGroup[VUHDO_AURA_SOUND_TRIGGER_KEYS[aTriggerIdx]];

		if (tSound or "") == "" then
			return;
		end

		tNextTimes = sNextSoundTimes[aTriggerIdx];

		if GetTime() < (tNextTimes[aGroupId] or 0) then
			return;
		end

		tSuccess = VUHDO_playSoundFile(tSound, tGroup["soundChannel"]);

		if tSuccess then
			tNextTimes[aGroupId] = GetTime() + (tGroup["soundThrottle"] or VUHDO_DEFAULT_AURA_SOUND_THROTTLE);
		end

		return;

	end
end



do
	--
	local tSpellId;
	local tName;
	local tDispelName;
	local tMatcher;
	local tSourceFilter;
	local tNestedGroupId;
	local tNestedGroup;
	local tEntries;
	local tValue;
	local function VUHDO_auraMatchesListGroup(aUnit, anAuraData, aGroupId, aGroup)

		if not anAuraData or not aGroup then
			return false;
		end

		tSpellId = anAuraData["spellId"];
		tName = anAuraData["name"];

		if tName and issecretvalue(tName) then
			tName = nil;
		end

		tDispelName = anAuraData["dispelName"];

		if tDispelName and issecretvalue(tDispelName) then
			tDispelName = nil;
		end

		tMatcher = sSoundListBouquetMatchers[aGroupId];

		if tMatcher then
			tSourceFilter = tMatcher["spells"][tSpellId];

			if not tSourceFilter and tName then
				tSourceFilter = tMatcher["spells"][tName];
			end

			if tSourceFilter and VUHDO_auraSourceMatchesFilter(anAuraData, tSourceFilter) then
				return true;
			end

			if tDispelName and tMatcher["dispels"][tDispelName] then
				return true;
			end

			for tGroupIdCnt = 1, #tMatcher["groupIds"] do
				tNestedGroupId = tMatcher["groupIds"][tGroupIdCnt];
				tNestedGroup = VUHDO_getAuraGroupForUnit(tNestedGroupId, aUnit);

				if tNestedGroup and VUHDO_isAuraMatchingGroupFilters(aUnit, tNestedGroupId, tNestedGroup, anAuraData) then
					return true;
				end
			end

			return false;
		end

		tEntries = aGroup["entries"];

		if not tEntries then
			return false;
		end

		if sSoundSkipListSpellEntries[aGroupId] then
			return false;
		end

		for _, tEntry in ipairs(tEntries) do
			if tEntry["entryType"] == VUHDO_AURA_LIST_ENTRY_SPELL then
				tValue = tEntry["value"];

				if tEntry["isNameMatch"] and type(tValue) == "number" then
					tValue = VUHDO_AURA_NAME_MATCH_SPELL_NAMES[tValue] or tValue;
				end

				if tValue == tSpellId or tValue == tName then
					if VUHDO_auraSourceMatchesFilter(anAuraData, tEntry) then
						return true;
					end
				end
			end
		end

		return false;

	end



	--
	local tInstanceId;
	local tApplications;
	local tUnitTracking;
	local tAuraTracking;
	local function VUHDO_addAuraSoundTracking(aUnit, anAuraData, aGroupId)

		tInstanceId = anAuraData["auraInstanceID"];

		if not tInstanceId then
			return;
		end

		tUnitTracking = sAuraSoundTracking[aUnit];

		if not tUnitTracking then
			tUnitTracking = { };
			sAuraSoundTracking[aUnit] = tUnitTracking;
		end

		tAuraTracking = tUnitTracking[tInstanceId];

		if not tAuraTracking then
			tAuraTracking = sAuraSoundTrackingPool:get();
			tUnitTracking[tInstanceId] = tAuraTracking;
		end

		for tCnt = 1, #tAuraTracking do
			if tAuraTracking[tCnt] == aGroupId then
				return;
			end
		end

		tAuraTracking[#tAuraTracking + 1] = aGroupId;

		tApplications = anAuraData["applications"];

		if tApplications ~= nil and issecretvalue(tApplications) then
			tApplications = nil;
		end

		tAuraTracking["applications"] = tApplications;

		return;

	end



	--
	local tGroupId;
	local tGroup;
	local tGroupType;
	local tIsMatch;
	function VUHDO_checkAuraGroupSoundsAdded(aUnit, anAuraData, anIsSilent)

		if not aUnit or not anAuraData then
			return;
		end

		if _G["VUHDO_IS_CONFIG"] then
			return;
		end

		for tCnt = 1, #sSoundEnabledAuraGroups do
			tGroupId = sSoundEnabledAuraGroups[tCnt];
			tGroup = VUHDO_getAuraGroupForUnit(tGroupId, aUnit);

			if tGroup and VUHDO_hasAuraSound(tGroup) then
				tGroupType = tGroup["type"] or VUHDO_AURA_GROUP_TYPE_FILTER;
				tIsMatch = false;

				if tGroupType == VUHDO_AURA_GROUP_TYPE_FILTER then
					tIsMatch = tGroup["filter"] and VUHDO_isAuraMatchingGroupFilters(aUnit, tGroupId, tGroup, anAuraData);
				elseif tGroupType == VUHDO_AURA_GROUP_TYPE_LIST then
					tIsMatch = VUHDO_auraMatchesListGroup(aUnit, anAuraData, tGroupId, tGroup);
				end

				if tIsMatch then
					if not anIsSilent then
						VUHDO_playAuraGroupSound(tGroupId, VUHDO_AURA_SOUND_TRIGGER_ADDED);
					end

					if ((tGroup["soundStacks"] or "") ~= "" or (tGroup["soundRemoved"] or "") ~= "") and VUHDO_isAuraModeContainers() then
						VUHDO_addAuraSoundTracking(aUnit, anAuraData, tGroupId);
					end
				end
			end
		end

		return;

	end
end



do
	--
	local tUnitTracking;
	local tAuraTracking;
	local tApplications;
	local tOldApplications;
	function VUHDO_checkAuraGroupSoundsUpdated(aUnit, anAuraData)

		tUnitTracking = sAuraSoundTracking[aUnit];

		if not tUnitTracking or not anAuraData then
			return;
		end

		tAuraTracking = tUnitTracking[anAuraData["auraInstanceID"]];

		if not tAuraTracking then
			return;
		end

		tApplications = anAuraData["applications"];

		if tApplications ~= nil and issecretvalue(tApplications) then
			tAuraTracking["applications"] = nil;

			return;
		end

		tOldApplications = tAuraTracking["applications"];
		tAuraTracking["applications"] = tApplications;

		if tOldApplications and tApplications and tApplications > tOldApplications and not _G["VUHDO_IS_CONFIG"] then
			for tCnt = 1, #tAuraTracking do
				VUHDO_playAuraGroupSound(tAuraTracking[tCnt], VUHDO_AURA_SOUND_TRIGGER_STACKS);
			end
		end

		return;

	end
end



do
	--
	local tUnitTracking;
	local tAuraTracking;
	function VUHDO_checkAuraGroupSoundsRemoved(aUnit, anAuraInstanceId)

		tUnitTracking = sAuraSoundTracking[aUnit];

		if not tUnitTracking or not anAuraInstanceId then
			return;
		end

		tAuraTracking = tUnitTracking[anAuraInstanceId];

		if not tAuraTracking then
			return;
		end

		tUnitTracking[anAuraInstanceId] = nil;

		if not _G["VUHDO_IS_CONFIG"] then
			for tCnt = 1, #tAuraTracking do
				VUHDO_playAuraGroupSound(tAuraTracking[tCnt], VUHDO_AURA_SOUND_TRIGGER_REMOVED);
			end
		end

		sAuraSoundTrackingPool:release(tAuraTracking);

		return;

	end
end



do
	--
	local tUnitTracking;
	local function VUHDO_clearUnitAuraSoundTracking(aUnit)

		tUnitTracking = sAuraSoundTracking[aUnit];

		if not tUnitTracking then
			return;
		end

		for tAuraInstanceId, tAuraTracking in pairs(tUnitTracking) do
			sAuraSoundTrackingPool:release(tAuraTracking);
			tUnitTracking[tAuraInstanceId] = nil;
		end

		return;

	end



	--
	local tAuras;
	function VUHDO_rebuildAuraSoundTracking(aUnit)

		VUHDO_clearUnitAuraSoundTracking(aUnit);

		if not sNeedsAuraSoundTracking then
			return;
		end

		for tFilterCnt = 1, #sAuraFilters do
			tAuras = GetUnitAuras(aUnit, sAuraFilters[tFilterCnt], 40, 0, 0);

			if tAuras then
				for _, tAura in pairs(tAuras) do
					VUHDO_checkAuraGroupSoundsAdded(aUnit, tAura, true);
				end
			end
		end

		return;

	end
end
