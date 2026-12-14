local _;

local ipairs = ipairs;
local pairs = pairs;
local type = type;
local tonumber = tonumber;
local strsplit = strsplit;
local strupper = string.upper;
local strfind = string.find;
local strsub = string.sub;
local twipe = table.wipe;
local tinsert = table.insert;
local floor = math.floor;
local ceil = math.ceil;
local max = math.max;
local min = math.min;
local format = string.format;

local GetSpellName = C_Spell.GetSpellName;
local GetSpellIDForSpellIdentifier = C_Spell.GetSpellIDForSpellIdentifier;

VUHDO_AURA_NAME_TO_SPELL_IDS = { };
local VUHDO_AURA_NAME_TO_SPELL_IDS = VUHDO_AURA_NAME_TO_SPELL_IDS;

VUHDO_AURA_NAME_PREFERRED_SPELL_ID = { };
local VUHDO_AURA_NAME_PREFERRED_SPELL_ID = VUHDO_AURA_NAME_PREFERRED_SPELL_ID;

VUHDO_AURA_NAME_MATCH_SPELL_NAMES = { };
local VUHDO_AURA_NAME_MATCH_SPELL_NAMES = VUHDO_AURA_NAME_MATCH_SPELL_NAMES;

VUHDO_AURA_CONTAINER_MAPPED_SPELL_IDS = {
	-- [200025] = { 53563 }, -- Beacon of Virtue to Beacon of Light
};
local VUHDO_AURA_CONTAINER_MAPPED_SPELL_IDS = VUHDO_AURA_CONTAINER_MAPPED_SPELL_IDS;

local VUHDO_AURA_NATIVE_FILTER_TOKENS = {
	["HELPFUL"] = true,
	["HARMFUL"] = true,
	["PLAYER"] = true,
	["RAID"] = true,
	["CANCELABLE"] = true,
	["INCLUDE_NAME_PLATE_ONLY"] = true,
	["MAW"] = true,
	["EXTERNAL_DEFENSIVE"] = true,
	["CROWD_CONTROL"] = true,
	["RAID_IN_COMBAT"] = true,
	["RAID_PLAYER_DISPELLABLE"] = true,
	["BIG_DEFENSIVE"] = true,
	["IMPORTANT"] = true,
	["DISPELLABLE"] = true,
};

local VUHDO_AURA_IGNORE_LIST;
local VUHDO_AURA_GROUP_TYPE_FILTER;
local VUHDO_AURA_GROUP_TYPE_LIST;
local VUHDO_AURA_LIST_ENTRY_SPELL;
local VUHDO_AURA_LIST_ENTRY_BOUQUET;
local VUHDO_AURA_LIST_ENTRY_EMPTY;
local VUHDO_BOUQUET_RESTRICTED_AURA_CONTAINER;
local VUHDO_BOUQUET_RESTRICTED_NON_AURA;
local VUHDO_BOUQUET_RESTRICTED_MIXED;
local VUHDO_SPELL_DURATION_MODE_THRESHOLD;
local VUHDO_SPELL_NAME_TO_ID;
local VUHDO_DEFAULT_AURA_GROUPS;
local VUHDO_BUFF_WATCH_AURA_SPELL_IDS;
local VUHDO_AURA_SPELL_VARIANTS;
local VUHDO_AURA_RANK_GROUPS;
local VUHDO_CONFIG;
local VUHDO_AURA_RADIOVALUE_POSITIONS;
local VUHDO_AURA_FIXED_STRAIGHT_POSITIONS;
local VUHDO_AURA_FIXED_DIAGONAL_POSITIONS;
local VUHDO_PANEL_SETUP;
local VUHDO_BUTTON_CACHE;
local VUHDO_AURA_CONTAINER_TEMPLATE_CACHE;
local VUHDO_AURA_GROWTH_OFFSETS;
local VUHDO_AURA_BUTTON_ICON_TEMPLATE;
local VUHDO_AURA_BUTTON_BAR_TEMPLATE;
local VUHDO_DEBUFF_TYPES;
local VUHDO_PLAYER_DISPEL_ABILITIES;
local VUHDO_PLAYER_PURGE_ABILITIES;
local VUHDO_DEFAULT_AURA_GLOW_STYLE;
local VUHDO_AURA_MAX_MATCH_ANY;
local VUHDO_AURA_CONDITION_BOOLEAN_KEYS;
local VUHDO_AURA_MATCH_ANY_FILTER_TOKEN_ORDER;
local VUHDO_AURA_LIST_LAYOUT_INDEX_STRIDE;

local VUHDO_getAuraGroup;
local VUHDO_applyAuraGroupScopeFlags;
local VUHDO_classifyBouquetRestrictedMode;
local VUHDO_buildListEntryContainerGroupTemplate;
local VUHDO_buildMixedBouquetListSlotTemplates;
local VUHDO_buildBouquetAuraFilterPieces;
local VUHDO_isBouquetContainerGroupExpressible;
local VUHDO_applyBarButtonSetupFields;
local VUHDO_getAuraDurationTextOptions;
local VUHDO_getAuraBarDispelOverlayOptions;
local VUHDO_getTriStateBool;
local VUHDO_resolveAuraTriState;
local VUHDO_buildAnchorButtonSetup;
local VUHDO_getHealthBarWidth;
local VUHDO_getHealthBarHeight;
local VUHDO_getAuraIconSizePixels;
local VUHDO_getAuraBarWidthPixels;
local VUHDO_getAuraBarHeightPixels;
local VUHDO_getAuraBarWidthPixelsVertical;
local VUHDO_getAuraBarHeightPixelsVertical;
local VUHDO_deepCopyTable;

local sEmpty = { };

local sSpellIdToAuraRankGroup = { };

local sNonNegatableFilterTokens = {
	["INCLUDE_NAME_PLATE_ONLY"] = true,
	["MAW"] = true,
};

local sAllDispelTypeNames = { };
local sPlayerDispelTypeNames = { };
local sPlayerPurgeDispelTypeNames = { };
local sAllDispelBarColorTypeNames = { };
local sPlayerDispelBarColorTypeNames = { };
local sPlayerPurgeBarColorTypeNames = { };
local sAllDispelGlowTypeNames = { };
local sPlayerDispelGlowTypeNames = { };
local sPlayerPurgeGlowTypeNames = { };
local sGroupResolvedFilterCache = { };
local sGlobalIgnoreSpellIds;

local sAuraBarFallbackColor = {
	["R"] = 0.2,
	["G"] = 0.6,
	["B"] = 0.2,
	["O"] = 1,
};

local sSortRuleToMethod = {
	[0] = AuraContainerSortMethod.Default,
	[1] = AuraContainerSortMethod.Default,
	[2] = AuraContainerSortMethod.BigDefensive,
	[3] = AuraContainerSortMethod.Expiration,
	[4] = AuraContainerSortMethod.ExpirationOnly,
	[5] = AuraContainerSortMethod.Name,
	[6] = AuraContainerSortMethod.NameOnly,
};

local sFlowHorizontal = {
	["LEFT"] = AnchorUtil.FlowDirection.Left,
	["RIGHT"] = AnchorUtil.FlowDirection.Right,
};

local sFlowVertical = {
	["UP"] = AnchorUtil.FlowDirection.Up,
	["DOWN"] = AnchorUtil.FlowDirection.Down,
};

local sGrowthAxis = {
	["LEFT"] = AnchorUtil.FlowLayoutAxis.Horizontal,
	["RIGHT"] = AnchorUtil.FlowLayoutAxis.Horizontal,
	["UP"] = AnchorUtil.FlowLayoutAxis.Vertical,
	["DOWN"] = AnchorUtil.FlowLayoutAxis.Vertical,
};



--
local tLayoutAxis;
local tHorizontalDir;
local tVerticalDir;
local tGrowthAxis;
local tWrapAxis;
local function VUHDO_resolveAnchorFlowDirections(aGrowthDir, aWrapDir, aMaxColumns)

	if (aMaxColumns or 5) <= 1 then
		tWrapAxis = sGrowthAxis[aWrapDir] or AnchorUtil.FlowLayoutAxis.Horizontal;

		if AnchorUtil.FlowLayoutAxis.Vertical == tWrapAxis then
			tLayoutAxis = AnchorUtil.FlowLayoutAxis.Vertical;
			tVerticalDir = sFlowVertical[aWrapDir] or AnchorUtil.FlowDirection.Down;
			tHorizontalDir = AnchorUtil.FlowDirection.Right;
		else
			tLayoutAxis = AnchorUtil.FlowLayoutAxis.Horizontal;
			tHorizontalDir = sFlowHorizontal[aWrapDir] or AnchorUtil.FlowDirection.Right;
			tVerticalDir = AnchorUtil.FlowDirection.Down;
		end

		return tLayoutAxis, tHorizontalDir, tVerticalDir;
	end

	tGrowthAxis = sGrowthAxis[aGrowthDir] or AnchorUtil.FlowLayoutAxis.Horizontal;

	if AnchorUtil.FlowLayoutAxis.Horizontal == tGrowthAxis then
		tLayoutAxis = AnchorUtil.FlowLayoutAxis.Horizontal;
		tHorizontalDir = sFlowHorizontal[aGrowthDir] or AnchorUtil.FlowDirection.Right;
		tVerticalDir = sFlowVertical[aWrapDir] or AnchorUtil.FlowDirection.Down;

		if AnchorUtil.FlowLayoutAxis.Horizontal == sGrowthAxis[aWrapDir] then
			tVerticalDir = AnchorUtil.FlowDirection.Down;
		end
	else
		tLayoutAxis = AnchorUtil.FlowLayoutAxis.Vertical;
		tVerticalDir = sFlowVertical[aGrowthDir] or AnchorUtil.FlowDirection.Down;
		tHorizontalDir = sFlowHorizontal[aWrapDir] or AnchorUtil.FlowDirection.Right;

		if AnchorUtil.FlowLayoutAxis.Vertical == sGrowthAxis[aWrapDir] then
			tHorizontalDir = AnchorUtil.FlowDirection.Right;
		end
	end

	return tLayoutAxis, tHorizontalDir, tVerticalDir;

end



--
function VUHDO_auraContainerFiltersInitLocalOverrides()

	VUHDO_AURA_IGNORE_LIST = _G["VUHDO_AURA_IGNORE_LIST"];
	VUHDO_AURA_GROUP_TYPE_FILTER = _G["VUHDO_AURA_GROUP_TYPE_FILTER"];
	VUHDO_AURA_GROUP_TYPE_LIST = _G["VUHDO_AURA_GROUP_TYPE_LIST"];
	VUHDO_AURA_LIST_ENTRY_SPELL = _G["VUHDO_AURA_LIST_ENTRY_SPELL"];
	VUHDO_AURA_LIST_ENTRY_BOUQUET = _G["VUHDO_AURA_LIST_ENTRY_BOUQUET"];
	VUHDO_AURA_LIST_ENTRY_EMPTY = _G["VUHDO_AURA_LIST_ENTRY_EMPTY"];
	VUHDO_AURA_LIST_LAYOUT_INDEX_STRIDE = _G["VUHDO_AURA_LIST_LAYOUT_INDEX_STRIDE"];
	VUHDO_BOUQUET_RESTRICTED_AURA_CONTAINER = _G["VUHDO_BOUQUET_RESTRICTED_AURA_CONTAINER"];
	VUHDO_BOUQUET_RESTRICTED_NON_AURA = _G["VUHDO_BOUQUET_RESTRICTED_NON_AURA"];
	VUHDO_BOUQUET_RESTRICTED_MIXED = _G["VUHDO_BOUQUET_RESTRICTED_MIXED"];
	VUHDO_SPELL_DURATION_MODE_THRESHOLD = _G["VUHDO_SPELL_DURATION_MODE_THRESHOLD"];
	VUHDO_SPELL_NAME_TO_ID = _G["VUHDO_SPELL_NAME_TO_ID"];
	VUHDO_DEFAULT_AURA_GROUPS = _G["VUHDO_DEFAULT_AURA_GROUPS"];
	VUHDO_BUFF_WATCH_AURA_SPELL_IDS = _G["VUHDO_BUFF_WATCH_AURA_SPELL_IDS"];
	VUHDO_AURA_SPELL_VARIANTS = _G["VUHDO_AURA_SPELL_VARIANTS"];
	VUHDO_AURA_RANK_GROUPS = _G["VUHDO_AURA_RANK_GROUPS"];
	VUHDO_CONFIG = _G["VUHDO_CONFIG"];
	VUHDO_AURA_RADIOVALUE_POSITIONS = _G["VUHDO_AURA_RADIOVALUE_POSITIONS"];
	VUHDO_AURA_FIXED_STRAIGHT_POSITIONS = _G["VUHDO_AURA_FIXED_STRAIGHT_POSITIONS"];
	VUHDO_AURA_FIXED_DIAGONAL_POSITIONS = _G["VUHDO_AURA_FIXED_DIAGONAL_POSITIONS"];
	VUHDO_PANEL_SETUP = _G["VUHDO_PANEL_SETUP"];
	VUHDO_BUTTON_CACHE = _G["VUHDO_BUTTON_CACHE"];
	VUHDO_AURA_CONTAINER_TEMPLATE_CACHE = _G["VUHDO_AURA_CONTAINER_TEMPLATE_CACHE"];
	VUHDO_AURA_GROWTH_OFFSETS = _G["VUHDO_AURA_GROWTH_OFFSETS"];
	VUHDO_AURA_BUTTON_ICON_TEMPLATE = _G["VUHDO_AURA_BUTTON_ICON_TEMPLATE"];
	VUHDO_AURA_BUTTON_BAR_TEMPLATE = _G["VUHDO_AURA_BUTTON_BAR_TEMPLATE"];
	VUHDO_DEBUFF_TYPES = _G["VUHDO_DEBUFF_TYPES"];
	VUHDO_PLAYER_DISPEL_ABILITIES = _G["VUHDO_PLAYER_DISPEL_ABILITIES"];
	VUHDO_PLAYER_PURGE_ABILITIES = _G["VUHDO_PLAYER_PURGE_ABILITIES"];
	VUHDO_DEFAULT_AURA_GLOW_STYLE = _G["VUHDO_DEFAULT_AURA_GLOW_STYLE"];
	VUHDO_AURA_MAX_MATCH_ANY = _G["VUHDO_AURA_MAX_MATCH_ANY"];
	VUHDO_AURA_CONDITION_BOOLEAN_KEYS = _G["VUHDO_AURA_CONDITION_BOOLEAN_KEYS"];
	VUHDO_AURA_MATCH_ANY_FILTER_TOKEN_ORDER = _G["VUHDO_AURA_MATCH_ANY_FILTER_TOKEN_ORDER"];

	VUHDO_getAuraGroup = _G["VUHDO_getAuraGroup"];
	VUHDO_applyAuraGroupScopeFlags = _G["VUHDO_applyAuraGroupScopeFlags"];
	VUHDO_classifyBouquetRestrictedMode = _G["VUHDO_classifyBouquetRestrictedMode"];
	VUHDO_buildListEntryContainerGroupTemplate = _G["VUHDO_buildListEntryContainerGroupTemplate"];
	VUHDO_buildMixedBouquetListSlotTemplates = _G["VUHDO_buildMixedBouquetListSlotTemplates"];
	VUHDO_buildBouquetAuraFilterPieces = _G["VUHDO_buildBouquetAuraFilterPieces"];
	VUHDO_isBouquetContainerGroupExpressible = _G["VUHDO_isBouquetContainerGroupExpressible"];
	VUHDO_applyBarButtonSetupFields = _G["VUHDO_applyBarButtonSetupFields"];
	VUHDO_getAuraDurationTextOptions = _G["VUHDO_getAuraDurationTextOptions"];
	VUHDO_getAuraBarDispelOverlayOptions = _G["VUHDO_getAuraBarDispelOverlayOptions"];
	VUHDO_getTriStateBool = _G["VUHDO_getTriStateBool"];
	VUHDO_resolveAuraTriState = _G["VUHDO_resolveAuraTriState"];
	VUHDO_buildAnchorButtonSetup = _G["VUHDO_buildAnchorButtonSetup"];
	VUHDO_getHealthBarWidth = _G["VUHDO_getHealthBarWidth"];
	VUHDO_getHealthBarHeight = _G["VUHDO_getHealthBarHeight"];
	VUHDO_getAuraIconSizePixels = _G["VUHDO_getAuraIconSizePixels"];
	VUHDO_getAuraBarWidthPixels = _G["VUHDO_getAuraBarWidthPixels"];
	VUHDO_getAuraBarHeightPixels = _G["VUHDO_getAuraBarHeightPixels"];
	VUHDO_getAuraBarWidthPixelsVertical = _G["VUHDO_getAuraBarWidthPixelsVertical"];
	VUHDO_getAuraBarHeightPixelsVertical = _G["VUHDO_getAuraBarHeightPixelsVertical"];
	VUHDO_deepCopyTable = _G["VUHDO_deepCopyTable"];

	VUHDO_rebuildDispelTypeNameMaps();
	VUHDO_rebuildAuraRankGroupIndex();
	VUHDO_rebuildDefaultAuraNameSpellIds();

	return;

end



do
	--
	local tRankGroup;
	function VUHDO_rebuildAuraRankGroupIndex()

		twipe(sSpellIdToAuraRankGroup);

		for tGroupCnt = 1, #VUHDO_AURA_RANK_GROUPS do
			tRankGroup = VUHDO_AURA_RANK_GROUPS[tGroupCnt];

			for tSpellCnt = 1, #tRankGroup do
				sSpellIdToAuraRankGroup[tRankGroup[tSpellCnt]] = tRankGroup;
			end
		end

		return;

	end



	--
	function VUHDO_addAuraSpellIdWithRanks(aDest, aSpellId)

		if not aDest or not aSpellId then
			return;
		end

		aDest[aSpellId] = true;

		tRankGroup = sSpellIdToAuraRankGroup[aSpellId];

		if not tRankGroup then
			return;
		end

		for tSpellCnt = 1, #tRankGroup do
			aDest[tRankGroup[tSpellCnt]] = true;
		end

		return;

	end



	--
	local tMappedIds;
	function VUHDO_addExpandedAuraContainerSpellId(aDest, aSpellId)

		if not aDest or not aSpellId then
			return;
		end

		VUHDO_addAuraSpellIdWithRanks(aDest, aSpellId);

		tMappedIds = VUHDO_AURA_CONTAINER_MAPPED_SPELL_IDS[aSpellId];

		if tMappedIds then
			for tMappedCnt = 1, #tMappedIds do
				aDest[tMappedIds[tMappedCnt]] = true;
			end
		end

		return;

	end
end



do
	--
	local tSpellId;
	local tResolvedSpellId;
	local tNameIds;
	function VUHDO_addResolvedAuraContainerSpellIds(aDest, aValue)

		if not aDest or aValue == nil then
			return;
		end

		if type(aValue) == "number" then
			aDest[aValue] = true;

			return;
		end

		if type(aValue) ~= "string" then
			return;
		end

		tSpellId = tonumber(aValue);

		if tSpellId then
			aDest[tSpellId] = true;

			return;
		end

		tNameIds = VUHDO_AURA_NAME_TO_SPELL_IDS[aValue];

		if tNameIds then
			for tNameSpellId, _ in pairs(tNameIds) do
				VUHDO_addExpandedAuraContainerSpellId(aDest, tNameSpellId);
			end
		else
			tResolvedSpellId = VUHDO_SPELL_NAME_TO_ID[aValue];

			if not tResolvedSpellId then
				tResolvedSpellId = GetSpellIDForSpellIdentifier(aValue);
			end

			if tResolvedSpellId then
				VUHDO_addExpandedAuraContainerSpellId(aDest, tResolvedSpellId);
			end
		end

		return;

	end
end



--
local tValue;
local tSpellId;
local tSpellName;
local tNameIds;
function VUHDO_rebuildDefaultAuraNameSpellIds()

	twipe(VUHDO_AURA_NAME_TO_SPELL_IDS);
	twipe(VUHDO_AURA_NAME_PREFERRED_SPELL_ID);
	twipe(VUHDO_AURA_NAME_MATCH_SPELL_NAMES);

	for tCanonicalId, tVariantList in pairs(VUHDO_AURA_SPELL_VARIANTS or sEmpty) do
		tSpellName = GetSpellName(tCanonicalId);

		if tSpellName then
			tNameIds = VUHDO_AURA_NAME_TO_SPELL_IDS[tSpellName];

			if not tNameIds then
				tNameIds = { };

				VUHDO_AURA_NAME_TO_SPELL_IDS[tSpellName] = tNameIds;
			end

			VUHDO_AURA_NAME_PREFERRED_SPELL_ID[tSpellName] = VUHDO_AURA_NAME_PREFERRED_SPELL_ID[tSpellName] or tCanonicalId;

			for tVariantCnt = 1, #tVariantList do
				tSpellId = tVariantList[tVariantCnt];

				VUHDO_addAuraSpellIdWithRanks(tNameIds, tSpellId);
			end
		end
	end

	for _, tGroup in pairs(VUHDO_DEFAULT_AURA_GROUPS or sEmpty) do
		if tGroup["type"] == VUHDO_AURA_GROUP_TYPE_LIST and not tGroup["isHarmful"] then
			for _, tEntry in ipairs(tGroup["entries"] or sEmpty) do
				if tEntry["entryType"] == VUHDO_AURA_LIST_ENTRY_SPELL then
					tValue = tEntry["value"];

					if type(tValue) == "number" then
						tSpellId = tValue;
						tSpellName = GetSpellName(tSpellId);

						if tSpellName then
							if tEntry["isNameMatch"] then
								VUHDO_AURA_NAME_MATCH_SPELL_NAMES[tValue] = tSpellName;
							end

							tNameIds = VUHDO_AURA_NAME_TO_SPELL_IDS[tSpellName];

							if not tNameIds then
								tNameIds = { };

								VUHDO_AURA_NAME_TO_SPELL_IDS[tSpellName] = tNameIds;
							end

							VUHDO_addAuraSpellIdWithRanks(tNameIds, tSpellId);

							VUHDO_AURA_NAME_PREFERRED_SPELL_ID[tSpellName] = VUHDO_AURA_NAME_PREFERRED_SPELL_ID[tSpellName] or tSpellId;
						end
					end
				end
			end
		end
	end

	for _, tGroup in pairs((VUHDO_CONFIG and VUHDO_CONFIG["AURA_GROUPS"]) or sEmpty) do
		if tGroup["type"] == VUHDO_AURA_GROUP_TYPE_LIST then
			for _, tEntry in ipairs(tGroup["entries"] or sEmpty) do
				if tEntry["entryType"] == VUHDO_AURA_LIST_ENTRY_SPELL then
					tValue = tEntry["value"];

					if tEntry["isNameMatch"] and type(tValue) == "number" then
						tSpellId = tValue;
						tSpellName = GetSpellName(tSpellId);

						if tSpellName then
							VUHDO_AURA_NAME_MATCH_SPELL_NAMES[tValue] = tSpellName;

							tNameIds = VUHDO_AURA_NAME_TO_SPELL_IDS[tSpellName];

							if not tNameIds then
								tNameIds = { };

								VUHDO_AURA_NAME_TO_SPELL_IDS[tSpellName] = tNameIds;
							end

							VUHDO_addAuraSpellIdWithRanks(tNameIds, tSpellId);

							VUHDO_AURA_NAME_PREFERRED_SPELL_ID[tSpellName] = VUHDO_AURA_NAME_PREFERRED_SPELL_ID[tSpellName] or tSpellId;
						end
					end
				end
			end
		end
	end

	for tCastSpellId, tAuraSpellIds in pairs(VUHDO_BUFF_WATCH_AURA_SPELL_IDS or sEmpty) do
		tSpellName = GetSpellName(tCastSpellId);

		if tSpellName then
			tNameIds = VUHDO_AURA_NAME_TO_SPELL_IDS[tSpellName];

			if not tNameIds then
				tNameIds = { };

				VUHDO_AURA_NAME_TO_SPELL_IDS[tSpellName] = tNameIds;
			end

			for _, tAuraSpellId in ipairs(tAuraSpellIds) do
				VUHDO_addAuraSpellIdWithRanks(tNameIds, tAuraSpellId);

				VUHDO_AURA_NAME_PREFERRED_SPELL_ID[tSpellName] = VUHDO_AURA_NAME_PREFERRED_SPELL_ID[tSpellName] or tAuraSpellId;
			end
		end
	end

	return;

end



do
	--
	local tType;
	local tFilter;
	local tExcludeFilter;
	local tTokens;
	local tNative;
	local tUpper;
	local tEmit;
	local tHasCategory;
	local tSeen = { };
	local tSlotIsMine;
	local tSlotIsOthers;
	local tEntryIsMine;
	local tEntryIsOthers;
	local tHasMixedSource;
	local tHasRaidPlayerDispellable;
	local tIsNegated;
	local tBase;
	function VUHDO_buildAuraGroupNativeFilterString(aGroup)

		if not aGroup then
			return "HELPFUL";
		end

		tType = aGroup["type"] or VUHDO_AURA_GROUP_TYPE_FILTER;
		tFilter = aGroup["resolvedFilter"] or aGroup["filter"];

		if tType == VUHDO_AURA_GROUP_TYPE_LIST then
			tNative = aGroup["isHarmful"] and "HARMFUL" or "HELPFUL";

			tSlotIsMine = nil;
			tSlotIsOthers = nil;
			tHasMixedSource = false;

			for _, tEntry in ipairs(aGroup["entries"] or sEmpty) do
				if tEntry["entryType"] == VUHDO_AURA_LIST_ENTRY_SPELL then
					if tSlotIsMine == nil then
						tSlotIsMine = tEntry["mine"] ~= false;
						tSlotIsOthers = tEntry["others"] == true;
					else
						tEntryIsMine = tEntry["mine"] ~= false;
						tEntryIsOthers = tEntry["others"] == true;

						if tEntryIsMine ~= tSlotIsMine or tEntryIsOthers ~= tSlotIsOthers then
							tHasMixedSource = true;

							break;
						end
					end
				end
			end

			if not tHasMixedSource and tSlotIsMine ~= nil then
				if tSlotIsMine and not tSlotIsOthers then
					return tNative .. "|PLAYER";
				elseif tSlotIsOthers and not tSlotIsMine then
					return tNative .. "|!PLAYER";
				end
			end

			return tNative;
		end

		if not tFilter then
			return aGroup["isHarmful"] and "HARMFUL" or "HELPFUL";
		end

		tHasRaidPlayerDispellable = aGroup["filter"] and strfind(aGroup["filter"], "RAID_PLAYER_DISPELLABLE", 1, true) ~= nil;

		twipe(tSeen);
		tTokens = { strsplit("|", tFilter) };
		tNative = "";
		tHasCategory = false;

		for _, tToken in ipairs(tTokens) do
			tUpper = strupper(tToken);
			tIsNegated = strfind(tUpper, "!", 1, true) == 1;
			tBase = tIsNegated and strsub(tUpper, 2) or tUpper;

			if tBase == "NOT_CANCELABLE" then
				tEmit = "!CANCELABLE";
			elseif tHasRaidPlayerDispellable and tBase == "PLAYER" then
				tEmit = nil;
			elseif tBase == "RAID_PLAYER_DISPELLABLE" and aGroup["isHarmful"] then
				tEmit = "DISPELLABLE";
			elseif VUHDO_AURA_NATIVE_FILTER_TOKENS[tBase] then
				if tIsNegated and sNonNegatableFilterTokens[tBase] then
					tEmit = tBase;
				elseif tIsNegated then
					tEmit = "!" .. tBase;
				else
					tEmit = tBase;
				end
			else
				tEmit = nil;
			end

			if tEmit and not tSeen[tEmit] then
				tSeen[tEmit] = true;

				tNative = tNative == "" and tEmit or (tNative .. "|" .. tEmit);

				if tEmit == "HELPFUL" or tEmit == "HARMFUL" then
					tHasCategory = true;
				end
			end
		end

		if not tHasCategory then
			tNative = (aGroup["isHarmful"] and "HARMFUL" or "HELPFUL") .. (tNative == "" and "" or ("|" .. tNative));
		end

		tExcludeFilter = aGroup["excludeFilter"];

		if tExcludeFilter then
			tTokens = { strsplit("|", tExcludeFilter) };

			for _, tToken in ipairs(tTokens) do
				tUpper = strupper(tToken);
				tIsNegated = strfind(tUpper, "!", 1, true) == 1;
				tBase = tIsNegated and strsub(tUpper, 2) or tUpper;

				if tBase == "NOT_CANCELABLE" then
					tEmit = "CANCELABLE";
				elseif VUHDO_AURA_NATIVE_FILTER_TOKENS[tBase] then
					if tIsNegated then
						tEmit = tBase;
					else
						tEmit = "!" .. tBase;
					end
				else
					tEmit = nil;
				end

				if tEmit and not tSeen[tEmit] then
					tSeen[tEmit] = true;

					tNative = tNative .. "|" .. tEmit;
				end
			end
		end

		return tNative;

	end



	--
	local tBranchEntry;
	local tBranchFilterString;
	local tBranchSeen = { };
	local tBranchTokens;
	local tBranchUpper;
	local tBranchBase;
	local tBranchIsNegated;
	local tBranchEmit;
	function VUHDO_buildAuraGroupBranchFilterString(aBaseFilterString, aMatchAnyShows, aBranchIndex)

		if not aBaseFilterString or not aMatchAnyShows or not aBranchIndex then
			return aBaseFilterString;
		end

		tBranchEntry = aMatchAnyShows[aBranchIndex];

		if not tBranchEntry or tBranchEntry["entryType"] ~= VUHDO_AURA_MATCH_ANY_ENTRY_FILTER_TOKEN then
			tBranchFilterString = aBaseFilterString;

			for tNegCnt = 1, aBranchIndex - 1 do
				if aMatchAnyShows[tNegCnt]["entryType"] == VUHDO_AURA_MATCH_ANY_ENTRY_FILTER_TOKEN then
					tBranchBase = aMatchAnyShows[tNegCnt]["value"];

					if tBranchBase ~= "RAID_PLAYER_DISPELLABLE" and not sNonNegatableFilterTokens[tBranchBase] then
						tBranchFilterString = tBranchFilterString .. "|!" .. tBranchBase;
					end
				end
			end

			return tBranchFilterString;
		end

		twipe(tBranchSeen);
		tBranchTokens = { strsplit("|", aBaseFilterString) };
		tBranchFilterString = "";

		for _, tToken in ipairs(tBranchTokens) do
			tBranchUpper = strupper(tToken);
			tBranchIsNegated = strfind(tBranchUpper, "!", 1, true) == 1;
			tBranchBase = tBranchIsNegated and strsub(tBranchUpper, 2) or tBranchUpper;

			if VUHDO_AURA_NATIVE_FILTER_TOKENS[tBranchBase] or tBranchBase == "HELPFUL" or tBranchBase == "HARMFUL" then
				tBranchEmit = tBranchIsNegated and ("!" .. tBranchBase) or tBranchBase;

				if not tBranchSeen[tBranchEmit] then
					tBranchSeen[tBranchEmit] = true;

					tBranchFilterString = tBranchFilterString == "" and tBranchEmit or (tBranchFilterString .. "|" .. tBranchEmit);
				end
			end
		end

		for tNegCnt = 1, aBranchIndex - 1 do
			if aMatchAnyShows[tNegCnt]["entryType"] == VUHDO_AURA_MATCH_ANY_ENTRY_FILTER_TOKEN then
				tBranchBase = aMatchAnyShows[tNegCnt]["value"];

				if tBranchBase ~= "RAID_PLAYER_DISPELLABLE" and not sNonNegatableFilterTokens[tBranchBase] and not tBranchSeen["!" .. tBranchBase] then
					tBranchSeen["!" .. tBranchBase] = true;

					tBranchFilterString = tBranchFilterString .. "|!" .. tBranchBase;
				end
			end
		end

		tBranchBase = tBranchEntry["value"];

		if tBranchBase ~= "RAID_PLAYER_DISPELLABLE" and not tBranchSeen[tBranchBase] then
			tBranchSeen[tBranchBase] = true;

			tBranchFilterString = tBranchFilterString .. "|" .. tBranchBase;
		end

		return tBranchFilterString;

	end
end



do
	--
	local tType;
	local tBouquetClass;
	local tSpellId;
	local tValue;
	function VUHDO_isAuraGroupContainerExpressible(aGroup)

		if not aGroup or aGroup["enabled"] == false or aGroup["isInferred"] then
			return false;
		end

		tType = aGroup["type"] or VUHDO_AURA_GROUP_TYPE_FILTER;

		if tType == VUHDO_AURA_GROUP_TYPE_FILTER then
			return (aGroup["resolvedFilter"] or aGroup["filter"]) ~= nil;
		end

		if aGroup["isHarmful"] then
			return false;
		end

		for _, tEntry in ipairs(aGroup["entries"] or sEmpty) do
			if tEntry["entryType"] == VUHDO_AURA_LIST_ENTRY_SPELL and tEntry["value"] then
				tValue = VUHDO_getAuraListEntryMatchValue(tEntry);

				if type(tValue) == "number" then
					return true;
				end

				tSpellId = VUHDO_resolveAuraContainerSpellId(tValue);

				if tSpellId then
					return true;
				end
			elseif tEntry["entryType"] == VUHDO_AURA_LIST_ENTRY_BOUQUET then
				tBouquetClass = VUHDO_classifyBouquetRestrictedMode(tEntry["value"]);

				if tBouquetClass == VUHDO_BOUQUET_RESTRICTED_AURA_CONTAINER or tBouquetClass == VUHDO_BOUQUET_RESTRICTED_NON_AURA
					or tBouquetClass == VUHDO_BOUQUET_RESTRICTED_MIXED then
					return true;
				end
			end
		end

		return false;

	end
end



do
	--
	local tCached;
	local tFilterString;
	local tCandidateFilters;
	local tCandidateBranches;
	local tDroppedBranchKeys;
	local tBranchFilterStrings;
	local tDroppedBranchTokens;
	local tExpressible;
	local tSpellIds;
	local tType;
	local tBouquetTemplate;
	local tBouquetBranch;
	local tHasBouquetBranch;
	local tGroupBaseCandidate;
	local tTemplateFilters;
	local tBouquetPiecesByEntry;
	local tPieces;
	local tPiece;
	local tPieceFilters;
	local function VUHDO_collectListGroupBouquetPieces(aGroup, aPiecesByEntry)

		if (aGroup["type"] or VUHDO_AURA_GROUP_TYPE_FILTER) ~= VUHDO_AURA_GROUP_TYPE_LIST then
			return aPiecesByEntry;
		end

		for tEntryIdx, tEntry in ipairs(aGroup["entries"] or sEmpty) do
			if tEntry["entryType"] == VUHDO_AURA_LIST_ENTRY_BOUQUET and tEntry["value"]
				and VUHDO_classifyBouquetRestrictedMode(tEntry["value"]) == VUHDO_BOUQUET_RESTRICTED_AURA_CONTAINER
				and not VUHDO_isBouquetContainerGroupExpressible(tEntry["value"]) then
				aPiecesByEntry[tEntryIdx] = VUHDO_buildBouquetAuraFilterPieces(tEntry["value"]);
			end
		end

		return aPiecesByEntry;

	end



	--
	function VUHDO_getAuraGroupResolvedFilters(aGroup)

		if not aGroup then
			return nil;
		end

		tCached = sGroupResolvedFilterCache[aGroup];

		if tCached then
			return tCached;
		end

		tBouquetPiecesByEntry = VUHDO_collectListGroupBouquetPieces(aGroup, { });

		tFilterString = VUHDO_buildAuraGroupNativeFilterString(aGroup);
		tCandidateBranches, tDroppedBranchKeys, tBranchFilterStrings, tDroppedBranchTokens = VUHDO_buildAuraGroupCandidateBranches(aGroup, nil);
		tCandidateFilters = tCandidateBranches and tCandidateBranches[1];
		tExpressible = VUHDO_isAuraGroupContainerExpressible(aGroup);

		tType = aGroup["type"] or VUHDO_AURA_GROUP_TYPE_FILTER;

		tSpellIds = nil;
		tHasBouquetBranch = false;
		tGroupBaseCandidate = nil;
		tBouquetTemplate = nil;
		tBouquetBranch = nil;
		tTemplateFilters = nil;

		if tType == VUHDO_AURA_GROUP_TYPE_LIST then
			for _, tEntry in ipairs(aGroup["entries"] or sEmpty) do
				if tEntry["entryType"] == VUHDO_AURA_LIST_ENTRY_SPELL and tEntry["value"] then
					tSpellIds = tSpellIds or { };

					VUHDO_addResolvedAuraContainerSpellIds(tSpellIds, VUHDO_getAuraListEntryMatchValue(tEntry));
				end
			end

			if tSpellIds and not next(tSpellIds) then
				tSpellIds = nil;
			end

			tGroupBaseCandidate = VUHDO_copyCandidateFilterTable(tCandidateBranches and tCandidateBranches[1]);

			if tGroupBaseCandidate then
				tGroupBaseCandidate["includeSpellIDs"] = nil;
			end

			if not tCandidateFilters or not tCandidateFilters["includeSpellIDs"] then
				if tSpellIds then
					for tBranchCnt = 1, #(tCandidateBranches or sEmpty) do
						tCandidateBranches[tBranchCnt] = tCandidateBranches[tBranchCnt] or { };

						tCandidateBranches[tBranchCnt]["includeSpellIDs"] = tSpellIds;
					end

					tCandidateFilters = tCandidateBranches[1];
				else
					tCandidateBranches = { };
					tBranchFilterStrings = { };
					tCandidateFilters = nil;
				end
			elseif tSpellIds then
				for tBranchCnt = 1, #(tCandidateBranches or sEmpty) do
					tCandidateBranches[tBranchCnt] = tCandidateBranches[tBranchCnt] or { };

					tCandidateBranches[tBranchCnt]["includeSpellIDs"] = tSpellIds;
				end

				tCandidateFilters = tCandidateBranches[1];
			end

			for tEntryIdx, tEntry in ipairs(aGroup["entries"] or sEmpty) do
				if tEntry["entryType"] == VUHDO_AURA_LIST_ENTRY_BOUQUET and tEntry["value"]
					and VUHDO_classifyBouquetRestrictedMode(tEntry["value"]) == VUHDO_BOUQUET_RESTRICTED_AURA_CONTAINER
					and VUHDO_isBouquetContainerGroupExpressible(tEntry["value"]) then
					tBouquetTemplate = VUHDO_buildListEntryContainerGroupTemplate(tEntry["value"]);

					if tBouquetTemplate then
						tBouquetBranch = VUHDO_copyCandidateFilterTable(tGroupBaseCandidate) or { };

						tTemplateFilters = tBouquetTemplate["candidateFilters"];

						if tTemplateFilters then
							for tMergeKey, tMergeValue in pairs(tTemplateFilters) do
								tBouquetBranch[tMergeKey] = tMergeValue;
							end
						end

						if not tCandidateBranches then
							tCandidateBranches = { };
						end

						if not tBranchFilterStrings then
							tBranchFilterStrings = { };
						end

						tinsert(tCandidateBranches, tBouquetBranch);
						tinsert(tBranchFilterStrings, tBouquetTemplate["filterString"] or tFilterString);

						tHasBouquetBranch = true;
					end
				elseif tBouquetPiecesByEntry[tEntryIdx] then
					tPieces = tBouquetPiecesByEntry[tEntryIdx];

					for tPieceIdx = 1, #tPieces do
						tPiece = tPieces[tPieceIdx];

						if not tPiece["isStatic"] then
							tBouquetBranch = VUHDO_copyCandidateFilterTable(tGroupBaseCandidate) or { };

							tPieceFilters = tPiece["candidateFilters"];

							if tPieceFilters then
								for tMergeKey, tMergeValue in pairs(tPieceFilters) do
									tBouquetBranch[tMergeKey] = tMergeValue;
								end
							end

							if not tCandidateBranches then
								tCandidateBranches = { };
							end

							if not tBranchFilterStrings then
								tBranchFilterStrings = { };
							end

							tinsert(tCandidateBranches, tBouquetBranch);
							tinsert(tBranchFilterStrings, tPiece["filterString"] or tFilterString);

							tHasBouquetBranch = true;
						end
					end
				end
			end

			if tCandidateBranches and tCandidateBranches[1] then
				tCandidateFilters = tCandidateBranches[1];
			else
				tCandidateFilters = nil;
			end

			tExpressible = tHasBouquetBranch or tSpellIds ~= nil;
		end

		tCached = {
			["filterString"] = tFilterString,
			["candidateFilters"] = tCandidateFilters,
			["candidateBranches"] = tCandidateBranches,
			["candidateBranchFilterStrings"] = tBranchFilterStrings,
			["candidateBranchDroppedKeys"] = tDroppedBranchKeys,
			["candidateBranchDroppedTokens"] = tDroppedBranchTokens,
			["expressible"] = tExpressible,
		};

		sGroupResolvedFilterCache[aGroup] = tCached;

		return tCached;

	end
end



do
	--
	local tDispelTypes;
	local tDispelSnapshot;
	local tGroup;
	function VUHDO_invalidateAuraGroupFilterCache()

		twipe(sGroupResolvedFilterCache);

		sGlobalIgnoreSpellIds = nil;

		return;

	end



	--
	function VUHDO_invalidateAuraGroupFilterCacheForGroup(aGroupId)

		if not aGroupId then
			return;
		end

		tGroup = VUHDO_CONFIG and VUHDO_CONFIG["AURA_GROUPS"] and VUHDO_CONFIG["AURA_GROUPS"][aGroupId];

		if not tGroup then
			tGroup = VUHDO_DEFAULT_AURA_GROUPS and VUHDO_DEFAULT_AURA_GROUPS[aGroupId];
		end

		if tGroup then
			sGroupResolvedFilterCache[tGroup] = nil;
		end

		return;

	end



	--
	function VUHDO_intersectCandidateIncludeDispelTypes(aCandidate, aSnapshot)

		if not aSnapshot then
			return;
		end

		if aCandidate["includeDispelTypes"] then
			for tDispelName, _ in pairs(aCandidate["includeDispelTypes"]) do
				if not aSnapshot[tDispelName] then
					aCandidate["includeDispelTypes"][tDispelName] = nil;
				end
			end
		else
			aCandidate["includeDispelTypes"] = { };

			for tDispelName, _ in pairs(aSnapshot) do
				aCandidate["includeDispelTypes"][tDispelName] = true;
			end
		end

		return;

	end



	--
	function VUHDO_unionCandidateExcludeDispelTypes(aCandidate, aSnapshot)

		if not aSnapshot then
			return;
		end

		aCandidate["excludeDispelTypes"] = aCandidate["excludeDispelTypes"] or { };

		for tDispelName, _ in pairs(aSnapshot) do
			aCandidate["excludeDispelTypes"][tDispelName] = true;
		end

		return;

	end



	--
	function VUHDO_buildPlayerDispelCandidateSnapshot(aGroup)

		if aGroup["isHarmful"] then
			tDispelTypes = VUHDO_getPlayerDispelTypeNames();
			tDispelSnapshot = { };

			for tDispelName, tIsIncluded in pairs(tDispelTypes) do
				if tIsIncluded then
					tDispelSnapshot[tDispelName] = true;
				end
			end

			return tDispelSnapshot;
		end

		tDispelTypes = VUHDO_getPlayerPurgeDispelTypeNames();

		if next(tDispelTypes) == nil then
			return nil;
		end

		tDispelSnapshot = { };

		for tDispelName, tIsIncluded in pairs(tDispelTypes) do
			if tIsIncluded then
				tDispelSnapshot[tDispelName] = true;
			end
		end

		return tDispelSnapshot;

	end



	--
	local tMatchAnyShowEntry;
	function VUHDO_applyMatchAnyBranchCandidateDispelTypes(aGroup, aBranch, aMatchAnyShows, aBranchIndex)

		if not aMatchAnyShows or not aBranchIndex then
			return aBranch;
		end

		tMatchAnyShowEntry = aMatchAnyShows[aBranchIndex];

		if tMatchAnyShowEntry and tMatchAnyShowEntry["entryType"] == VUHDO_AURA_MATCH_ANY_ENTRY_FILTER_TOKEN
			and tMatchAnyShowEntry["value"] == "RAID_PLAYER_DISPELLABLE" then
			aBranch = aBranch or { };

			tDispelSnapshot = VUHDO_buildPlayerDispelCandidateSnapshot(aGroup);

			VUHDO_intersectCandidateIncludeDispelTypes(aBranch, tDispelSnapshot);
		end

		for tNegCnt = 1, aBranchIndex - 1 do
			tMatchAnyShowEntry = aMatchAnyShows[tNegCnt];

			if tMatchAnyShowEntry and tMatchAnyShowEntry["entryType"] == VUHDO_AURA_MATCH_ANY_ENTRY_FILTER_TOKEN
				and tMatchAnyShowEntry["value"] == "RAID_PLAYER_DISPELLABLE" then
				aBranch = aBranch or { };

				tDispelSnapshot = VUHDO_buildPlayerDispelCandidateSnapshot(aGroup);

				VUHDO_unionCandidateExcludeDispelTypes(aBranch, tDispelSnapshot);
			end
		end

		return aBranch;

	end



	--
	function VUHDO_applyGroupCandidateDispelTypes(aGroup, aCandidate)

		if not aGroup then
			return aCandidate;
		end

		if aGroup["allDispel"] then
			aCandidate = aCandidate or { };

			VUHDO_intersectCandidateIncludeDispelTypes(aCandidate, VUHDO_getAllDispelTypeNames());
		end

		if aGroup["dispellableOnly"] == "harmful" then
			aCandidate = aCandidate or { };

			tDispelSnapshot = VUHDO_buildPlayerDispelCandidateSnapshot(aGroup);

			VUHDO_intersectCandidateIncludeDispelTypes(aCandidate, tDispelSnapshot);
		elseif aGroup["dispellableOnly"] == "helpful" then
			tDispelSnapshot = VUHDO_buildPlayerDispelCandidateSnapshot(aGroup);

			if tDispelSnapshot then
				aCandidate = aCandidate or { };

				VUHDO_intersectCandidateIncludeDispelTypes(aCandidate, tDispelSnapshot);
			end
		end

		return aCandidate;

	end



	--
	function VUHDO_resolveAuraGroupCandidateFilters(aGroup)

		if not aGroup then
			return nil;
		end

		return VUHDO_applyGroupCandidateDispelTypes(aGroup, VUHDO_resolveGroupCandidateFilters(aGroup, nil));

	end
end



--
function VUHDO_rebuildDispelTypeNameMaps()

	twipe(sAllDispelTypeNames);
	twipe(sPlayerDispelTypeNames);
	twipe(sPlayerPurgeDispelTypeNames);

	for tDispelName, _ in pairs(VUHDO_DEBUFF_TYPES or sEmpty) do
		sAllDispelTypeNames[tDispelName] = true;
	end

	for tDebuffType, _ in pairs(VUHDO_PLAYER_DISPEL_ABILITIES or sEmpty) do
		for tDispelName, tTypeNum in pairs(VUHDO_DEBUFF_TYPES or sEmpty) do
			if tTypeNum == tDebuffType then
				sPlayerDispelTypeNames[tDispelName] = true;
			end
		end
	end

	for tDebuffType, _ in pairs(VUHDO_PLAYER_PURGE_ABILITIES or sEmpty) do
		for tDispelName, tTypeNum in pairs(VUHDO_DEBUFF_TYPES or sEmpty) do
			if tTypeNum == tDebuffType then
				sPlayerPurgeDispelTypeNames[tDispelName] = true;
			end
		end
	end

	VUHDO_rebuildDerivedDispelTypeNameMaps();

	VUHDO_invalidateAuraGroupFilterCache();

	return;

end



--
local tBackgroundDispelTypeNames;
local tGlowDispelTypeNames;
function VUHDO_rebuildDerivedDispelTypeNameMaps()

	twipe(sAllDispelBarColorTypeNames);
	twipe(sPlayerDispelBarColorTypeNames);
	twipe(sPlayerPurgeBarColorTypeNames);
	twipe(sAllDispelGlowTypeNames);
	twipe(sPlayerDispelGlowTypeNames);
	twipe(sPlayerPurgeGlowTypeNames);

	tBackgroundDispelTypeNames = VUHDO_getBackgroundDispelTypeNames();
	tGlowDispelTypeNames = VUHDO_getGlowDispelTypeNames();

	for tDispelName, _ in pairs(sAllDispelTypeNames) do
		if tBackgroundDispelTypeNames[tDispelName] then
			sAllDispelBarColorTypeNames[tDispelName] = true;
		end

		if tGlowDispelTypeNames[tDispelName] then
			sAllDispelGlowTypeNames[tDispelName] = true;
		end
	end

	for tDispelName, _ in pairs(sPlayerDispelTypeNames) do
		if tBackgroundDispelTypeNames[tDispelName] then
			sPlayerDispelBarColorTypeNames[tDispelName] = true;
		end

		if tGlowDispelTypeNames[tDispelName] then
			sPlayerDispelGlowTypeNames[tDispelName] = true;
		end
	end

	for tDispelName, _ in pairs(sPlayerPurgeDispelTypeNames) do
		if tBackgroundDispelTypeNames[tDispelName] then
			sPlayerPurgeBarColorTypeNames[tDispelName] = true;
		end

		if tGlowDispelTypeNames[tDispelName] then
			sPlayerPurgeGlowTypeNames[tDispelName] = true;
		end
	end

	return;

end



--
function VUHDO_getAllDispelTypeNames()

	return sAllDispelTypeNames;

end



--
function VUHDO_getPlayerPurgeDispelTypeNames()

	return sPlayerPurgeDispelTypeNames;

end



--
function VUHDO_getPlayerDispelTypeNames()

	return sPlayerDispelTypeNames;

end



--
function VUHDO_getAllDispelBarColorTypeNames()

	return sAllDispelBarColorTypeNames;

end



--
function VUHDO_getPlayerDispelBarColorTypeNames()

	return sPlayerDispelBarColorTypeNames;

end



--
function VUHDO_getPlayerPurgeBarColorTypeNames()

	return sPlayerPurgeBarColorTypeNames;

end



--
function VUHDO_getAllDispelGlowTypeNames()

	return sAllDispelGlowTypeNames;

end



--
function VUHDO_getPlayerDispelGlowTypeNames()

	return sPlayerDispelGlowTypeNames;

end



--
function VUHDO_getPlayerPurgeGlowTypeNames()

	return sPlayerPurgeGlowTypeNames;

end



--
local tResult;
function VUHDO_copyOverlayCandidateFilters(aCandidateFilters, anIncludeDispelTypes)

	tResult = nil;

	if aCandidateFilters then
		tResult = { };

		for tKey, tValue in pairs(aCandidateFilters) do
			tResult[tKey] = tValue;
		end
	end

	if anIncludeDispelTypes then
		tResult = tResult or { };

		tResult["includeDispelTypes"] = anIncludeDispelTypes;
	end

	return tResult;

end



--
local tGroup;
function VUHDO_resolveAuraContainerFilter(anAnchorConfig)

	if not anAnchorConfig then
		return nil;
	end

	tGroup = VUHDO_getAuraGroup(anAnchorConfig["groupId"]);

	if not tGroup then
		return nil;
	end

	return VUHDO_buildAuraGroupNativeFilterString(tGroup);

end



--
local tNative;
local tSlotIsMine;
local tSlotIsOthers;
function VUHDO_resolveListEntrySlotFilter(aGroup, anEntry)

	if not aGroup then
		return "HELPFUL";
	end

	tNative = aGroup["isHarmful"] and "HARMFUL" or "HELPFUL";

	if not anEntry or anEntry["entryType"] ~= VUHDO_AURA_LIST_ENTRY_SPELL then
		return tNative;
	end

	tSlotIsMine = anEntry["mine"] ~= false;
	tSlotIsOthers = anEntry["others"] == true;

	if tSlotIsMine and not tSlotIsOthers then
		return tNative .. "|PLAYER";
	elseif tSlotIsOthers and not tSlotIsMine then
		return tNative .. "|!PLAYER";
	end

	return tNative;

end



--
local tResolvedSpellId;
function VUHDO_resolveAuraContainerSpellId(aValue)

	if type(aValue) == "number" then
		return aValue;
	end

	if type(aValue) ~= "string" then
		return nil;
	end

	tResolvedSpellId = tonumber(aValue) or VUHDO_AURA_NAME_PREFERRED_SPELL_ID[aValue] or VUHDO_SPELL_NAME_TO_ID[aValue] or GetSpellIDForSpellIdentifier(aValue);

	return tResolvedSpellId;

end



--
local tPreferredNumVal;
function VUHDO_resolveAuraContainerPreferredSpellId(aValue)

	if type(aValue) == "number" then
		return aValue;
	end

	if type(aValue) ~= "string" then
		return nil;
	end

	tPreferredNumVal = tonumber(aValue);

	if tPreferredNumVal then
		return tPreferredNumVal;
	end

	if VUHDO_AURA_NAME_PREFERRED_SPELL_ID[aValue] then
		return VUHDO_AURA_NAME_PREFERRED_SPELL_ID[aValue];
	end

	return VUHDO_resolveAuraContainerSpellId(aValue);

end



--
local tMatchName;
function VUHDO_getAuraListEntryMatchValue(anEntry)

	if not anEntry then
		return nil;
	end

	if anEntry["isNameMatch"] and type(anEntry["value"]) == "number" then
		tMatchName = VUHDO_AURA_NAME_MATCH_SPELL_NAMES[anEntry["value"]];

		if tMatchName then
			return tMatchName;
		end
	end

	return anEntry["value"];

end



--
local tResult;
function VUHDO_resolveGroupExcludeSpellIDs(aGroup)

	if not aGroup then
		return nil;
	end

	if not sGlobalIgnoreSpellIds then
		sGlobalIgnoreSpellIds = { };

		-- FIXME: 12.1 only supports spell ID ignore list entries
		for tKey, _ in pairs(VUHDO_AURA_IGNORE_LIST or sEmpty) do
			VUHDO_addResolvedAuraContainerSpellIds(sGlobalIgnoreSpellIds, tKey);
		end
	end

	tResult = nil;

	for tNum, _ in pairs(sGlobalIgnoreSpellIds) do
		tResult = tResult or { };

		tResult[tNum] = true;
	end

	for tKey, _ in pairs(aGroup["ignoreList"] or sEmpty) do
		tResult = tResult or { };

		VUHDO_addResolvedAuraContainerSpellIds(tResult, tKey);
	end

	return tResult;

end



do
	--
	local tPositionTable;
	local tSlotPos;
	local tLayerIndex;
	local tBaseAnchor;
	local tGrowthDir;
	local tWrapDir;
	local tSpacing;
	local tMaxCols;
	local tMaxRows;
	local tAnchorCapacity;
	local tSize;
	local tCol;
	local tRow;
	local tGrowX;
	local tGrowY;
	local tWrapX;
	local tWrapY;
	local tGrowthXOff;
	local tGrowthYOff;
	local tXOff;
	local tYOff;
	local tNumBasePositions;
	function VUHDO_resolveFixedAuraSlotPlacement(aRadioValue, aSlotIndex, aBarWidth, aBarHeight, anAnchorConfig, anIconSize)

		tNumBasePositions = 9;

		tPositionTable = (30 == aRadioValue) and VUHDO_AURA_FIXED_STRAIGHT_POSITIONS or VUHDO_AURA_FIXED_DIAGONAL_POSITIONS;
		tBaseAnchor = ((aSlotIndex - 1) % tNumBasePositions) + 1;
		tLayerIndex = floor((aSlotIndex - 1) / tNumBasePositions);

		tMaxCols = anAnchorConfig["maxColumns"] or 5;
		tMaxRows = anAnchorConfig["maxRows"] or 1;
		tAnchorCapacity = tMaxCols * tMaxRows;

		if tLayerIndex >= tAnchorCapacity then
			return nil;
		end

		tSlotPos = tPositionTable[tBaseAnchor];

		if not tSlotPos then
			return nil;
		end

		tXOff = (tSlotPos["xPercent"] or 0) * aBarWidth;
		tYOff = (tSlotPos["yPercent"] or 0) * aBarHeight;

		tSize = anIconSize or aBarWidth;

		if tLayerIndex > 0 then
			tGrowthDir = VUHDO_AURA_GROWTH_OFFSETS[anAnchorConfig["growthDir"]] or VUHDO_AURA_GROWTH_OFFSETS["RIGHT"];
			tWrapDir = VUHDO_AURA_GROWTH_OFFSETS[anAnchorConfig["wrapDir"]] or VUHDO_AURA_GROWTH_OFFSETS["DOWN"];

			tSpacing = anAnchorConfig["spacing"] or 2;
			tMaxCols = anAnchorConfig["maxColumns"] or 5;

			tCol = tLayerIndex % tMaxCols;
			tRow = floor(tLayerIndex / tMaxCols);

			tGrowX = tGrowthDir[1];
			tGrowY = tGrowthDir[2];
			tWrapX = tWrapDir[1];
			tWrapY = tWrapDir[2];

			tGrowthXOff = (tCol * (tSize + tSpacing) * tGrowX) + (tRow * (tSize + tSpacing) * tWrapX);
			tGrowthYOff = (tCol * (tSize + tSpacing) * tGrowY) + (tRow * (tSize + tSpacing) * tWrapY);

			tXOff = tXOff + tGrowthXOff;
			tYOff = tYOff + tGrowthYOff;
		end

		return tSlotPos["anchor"], tSlotPos["relPoint"], tXOff, tYOff;

	end
end



--
local tBouquetMode;
function VUHDO_isListCollapseEligible(aGroup, aUseFixedSlots, anIsFixedLayout)

	if not aGroup or aUseFixedSlots or anIsFixedLayout then
		return false;
	end

	for _, tEntry in ipairs(aGroup["entries"] or sEmpty) do
		if tEntry["entryType"] == VUHDO_AURA_LIST_ENTRY_SPELL or tEntry["entryType"] == VUHDO_AURA_LIST_ENTRY_EMPTY then
		elseif tEntry["entryType"] == VUHDO_AURA_LIST_ENTRY_BOUQUET then
			tBouquetMode = VUHDO_classifyBouquetRestrictedMode(tEntry["value"]);

			if tBouquetMode ~= VUHDO_BOUQUET_RESTRICTED_AURA_CONTAINER then
				return false;
			end
		else
			return false;
		end
	end

	return true;

end



do
	--
	local tIncludeSpellIds;
	local tSlotCandidateFilters;
	local tSlotButtonSetup;
	local tSlotEntryDurationMode;
	local tSlotEntryTimerThreshold;
	local tSlotEntryShowTimer;
	local tSlotEntryShowStacks;
	local tSlotEntryShowClock;
	local tAnchorDurationMode;
	local tAnchorTimerThreshold;
	local tAnchorShowTimer;
	local tNeedsSlotButtonCopy;
	local tResolvedShowTimer;
	local tResolvedShowStacks;
	local tResolvedShowClock;
	local tEffectiveDurationMode;
	local tEffectiveTimerThreshold;
	local tColorCopy;
	local tPandemicColor;
	local tIsEntryColor;
	local tIsEntryFlash;
	local tIsColorPandemic;
	local tIsFlashPandemic;
	function VUHDO_buildListEntrySlotButtonSetup(aGroup, anEntry, aAnchorButtonSetup, anIsBar, anExcludeSpellIds)

		if anEntry["mine"] == false and anEntry["others"] ~= true then
			return nil, nil;
		end

		tIncludeSpellIds = { };

		VUHDO_addResolvedAuraContainerSpellIds(tIncludeSpellIds, VUHDO_getAuraListEntryMatchValue(anEntry));

		if not next(tIncludeSpellIds) then
			return nil, nil;
		end

		tSlotCandidateFilters = {
			["includeSpellIDs"] = tIncludeSpellIds,
		};

		if anExcludeSpellIds then
			tSlotCandidateFilters["excludeSpellIDs"] = anExcludeSpellIds;
		end

		tAnchorDurationMode = aAnchorButtonSetup["durationMode"] or VUHDO_SPELL_DURATION_MODE_THRESHOLD;
		tAnchorTimerThreshold = aAnchorButtonSetup["timerThreshold"] or 9.99;
		tAnchorShowTimer = aAnchorButtonSetup["durationText"];

		tSlotEntryDurationMode = anEntry["durationMode"] or VUHDO_SPELL_DURATION_MODE_THRESHOLD;
		tSlotEntryTimerThreshold = anEntry["timerThreshold"] or 9.99;

		tSlotEntryShowTimer = VUHDO_getTriStateBool(anEntry, "showTimer", nil);
		tSlotEntryShowStacks = VUHDO_getTriStateBool(anEntry, "showStacks", nil);
		tSlotEntryShowClock = VUHDO_getTriStateBool(anEntry, "showClock", nil);

		tIsEntryColor = VUHDO_getTriStateBool(anEntry, "colorOnPandemic", nil);
		tIsEntryFlash = VUHDO_getTriStateBool(anEntry, "flashOnPandemic", nil);

		tNeedsSlotButtonCopy = tSlotEntryDurationMode ~= tAnchorDurationMode
			or tSlotEntryTimerThreshold ~= tAnchorTimerThreshold
			or (tSlotEntryShowTimer ~= nil and tSlotEntryShowTimer ~= tAnchorShowTimer)
			or (tSlotEntryShowStacks ~= nil and tSlotEntryShowStacks ~= aAnchorButtonSetup["applicationCount"])
			or (tSlotEntryShowClock ~= nil and tSlotEntryShowClock ~= aAnchorButtonSetup["durationCooldown"])
			or (anEntry["colorIcon"] and anEntry["colorIconColor"])
			or anEntry["glowIcon"] == true
			or (tIsEntryColor ~= nil and tIsEntryColor ~= aAnchorButtonSetup["colorOnPandemic"])
			or (tIsEntryFlash ~= nil and tIsEntryFlash ~= aAnchorButtonSetup["flashOnPandemic"])
			or (anEntry["colorOnPandemic"] == 1 and anEntry["pandemicColor"] ~= nil);

		if tNeedsSlotButtonCopy then
			tSlotButtonSetup = { };

			for tKey, tValue in pairs(aAnchorButtonSetup) do
				if "volatileSignature" ~= tKey and "buildSignature" ~= tKey then
					tSlotButtonSetup[tKey] = tValue;
				end
			end

			tSlotButtonSetup["durationMode"] = tSlotEntryDurationMode;
			tSlotButtonSetup["timerThreshold"] = tSlotEntryTimerThreshold;

			if tSlotEntryShowTimer ~= nil then
				tResolvedShowTimer = tSlotEntryShowTimer;
			else
				tResolvedShowTimer = tAnchorShowTimer;
			end

			tSlotButtonSetup["durationText"] = tResolvedShowTimer;

			if tSlotEntryShowStacks ~= nil then
				tResolvedShowStacks = tSlotEntryShowStacks;
			else
				tResolvedShowStacks = aAnchorButtonSetup["applicationCount"];
			end

			tSlotButtonSetup["applicationCount"] = tResolvedShowStacks;

			if tSlotEntryShowClock ~= nil then
				tResolvedShowClock = tSlotEntryShowClock;
			else
				tResolvedShowClock = aAnchorButtonSetup["durationCooldown"];
			end

			tSlotButtonSetup["durationCooldown"] = tResolvedShowClock;

			if tResolvedShowTimer then
				tEffectiveDurationMode = tSlotEntryDurationMode;
				tEffectiveTimerThreshold = tSlotEntryTimerThreshold;

				tSlotButtonSetup["durationTextOptions"] = VUHDO_getAuraDurationTextOptions(tEffectiveDurationMode, tEffectiveTimerThreshold);
			else
				tSlotButtonSetup["durationTextOptions"] = nil;
			end
		else
			tSlotButtonSetup = aAnchorButtonSetup;
		end

		if anEntry["colorIcon"] and anEntry["colorIconColor"] then
			tColorCopy = VUHDO_deepCopyTable(anEntry["colorIconColor"]);

			if anIsBar then
				tSlotButtonSetup["barColor"] = tColorCopy;

				if tSlotButtonSetup["staticIcon"] then
					tSlotButtonSetup["staticColor"] = tColorCopy;
				elseif not tSlotButtonSetup["hideIcon"] then
					tSlotButtonSetup["iconColor"] = tColorCopy;
				end
			elseif tSlotButtonSetup["staticIcon"] then
				tSlotButtonSetup["staticColor"] = tColorCopy;
			else
				tSlotButtonSetup["iconColor"] = tColorCopy;
			end
		end

		if anEntry["glowIcon"] == true then
			tSlotButtonSetup["glowIcon"] = true;

			tSlotButtonSetup["glowColor"] = anEntry["glowIconColor"];
			tSlotButtonSetup["glowStyle"] = anEntry["glowIconStyle"] or VUHDO_DEFAULT_AURA_GLOW_STYLE;

			if anIsBar and tSlotButtonSetup["iconTextSize"] then
				tSlotButtonSetup["glowWidth"] = tSlotButtonSetup["iconTextSize"];
				tSlotButtonSetup["glowHeight"] = tSlotButtonSetup["iconTextSize"];
			end
		end

		if tNeedsSlotButtonCopy then
			if tIsEntryColor ~= nil then
				tIsColorPandemic = tIsEntryColor;
			else
				tIsColorPandemic = aAnchorButtonSetup["colorOnPandemic"];
			end

			if tIsEntryFlash ~= nil then
				tIsFlashPandemic = tIsEntryFlash;
			else
				tIsFlashPandemic = aAnchorButtonSetup["flashOnPandemic"];
			end

			if tIsColorPandemic or tIsFlashPandemic then
				tSlotButtonSetup["hasPandemic"] = true;
				tSlotButtonSetup["colorOnPandemic"] = tIsColorPandemic;
				tSlotButtonSetup["flashOnPandemic"] = tIsFlashPandemic;
				tSlotButtonSetup["pandemicOnBarFill"] = anIsBar;
				tSlotButtonSetup["pandemicOnIcon"] = (not anIsBar) or ((tSlotButtonSetup["iconType"] or 1) <= 3 and (tSlotButtonSetup["iconTextSize"] or 0) > 0);

				if tIsColorPandemic then
					if anEntry["colorOnPandemic"] == 1 and anEntry["pandemicColor"] then
						tSlotButtonSetup["pandemicColor"] = VUHDO_deepCopyTable(anEntry["pandemicColor"]);
					elseif aAnchorButtonSetup["pandemicColor"] then
						tSlotButtonSetup["pandemicColor"] = VUHDO_deepCopyTable(aAnchorButtonSetup["pandemicColor"]);
					else
						tPandemicColor = VUHDO_PANEL_SETUP and VUHDO_PANEL_SETUP["BAR_COLORS"] and VUHDO_PANEL_SETUP["BAR_COLORS"]["AURA_PANDEMIC"];

						tSlotButtonSetup["pandemicColor"] = tPandemicColor and VUHDO_deepCopyTable(tPandemicColor) or nil;
					end
				else
					tSlotButtonSetup["pandemicColor"] = nil;
				end
			else
				tSlotButtonSetup["hasPandemic"] = nil;
				tSlotButtonSetup["colorOnPandemic"] = nil;
				tSlotButtonSetup["flashOnPandemic"] = nil;
				tSlotButtonSetup["pandemicColor"] = nil;
				tSlotButtonSetup["pandemicOnIcon"] = nil;
				tSlotButtonSetup["pandemicOnBarFill"] = nil;
			end
		end

		if anIsBar and "debuff" == tSlotButtonSetup["barColorMode"] then
			tSlotButtonSetup["dispelBarOverlayOptions"] = VUHDO_getAuraBarDispelOverlayOptions();
		end

		return tSlotButtonSetup, tSlotCandidateFilters;

	end



	--
	function VUHDO_applyBouquetSlotButtonSetup(aBouquetSlotTemplate, anAnchorConfig, aPixelWidth, aPixelHeight, aAnchorButtonSetup, anIsBar)

		aBouquetSlotTemplate["buttonSetup"]["width"] = aPixelWidth;
		aBouquetSlotTemplate["buttonSetup"]["height"] = aPixelHeight;
		aBouquetSlotTemplate["buttonSetup"]["textSize"] = aAnchorButtonSetup["textSize"];
		aBouquetSlotTemplate["buttonSetup"]["textConfig"] = aAnchorButtonSetup["textConfig"];
		aBouquetSlotTemplate["buttonSetup"]["durationText"] = aAnchorButtonSetup["durationText"];
		aBouquetSlotTemplate["buttonSetup"]["durationCooldown"] = aAnchorButtonSetup["durationCooldown"];
		aBouquetSlotTemplate["buttonSetup"]["applicationCount"] = aAnchorButtonSetup["applicationCount"];
		aBouquetSlotTemplate["buttonSetup"]["mouseMotion"] = aAnchorButtonSetup["mouseMotion"];
		aBouquetSlotTemplate["buttonSetup"]["disableMouse"] = aAnchorButtonSetup["disableMouse"];
		aBouquetSlotTemplate["buttonSetup"]["durationTextOptions"] = aAnchorButtonSetup["durationTextOptions"];

		if anIsBar then
			VUHDO_applyBarButtonSetupFields(aBouquetSlotTemplate["buttonSetup"], anAnchorConfig);

			aBouquetSlotTemplate["buttonSetup"]["barVertical"] = aAnchorButtonSetup["barVertical"];
			aBouquetSlotTemplate["buttonSetup"]["barTurnAxis"] = aAnchorButtonSetup["barTurnAxis"];
			aBouquetSlotTemplate["buttonSetup"]["iconType"] = aAnchorButtonSetup["iconType"];
			aBouquetSlotTemplate["buttonSetup"]["barSegmentWidth"] = aAnchorButtonSetup["barSegmentWidth"];
			aBouquetSlotTemplate["buttonSetup"]["barSegmentHeight"] = aAnchorButtonSetup["barSegmentHeight"];
			aBouquetSlotTemplate["buttonSetup"]["iconTextSize"] = aAnchorButtonSetup["iconTextSize"];
			aBouquetSlotTemplate["buttonSetup"]["barColorMode"] = aAnchorButtonSetup["barColorMode"];
			aBouquetSlotTemplate["buttonSetup"]["barTexture"] = aAnchorButtonSetup["barTexture"];

			if aBouquetSlotTemplate["buttonSetup"]["staticColor"] then
				aBouquetSlotTemplate["buttonSetup"]["barColor"] = aBouquetSlotTemplate["buttonSetup"]["staticColor"];
			else
				aBouquetSlotTemplate["buttonSetup"]["barColor"] = aAnchorButtonSetup["barColor"];
			end
		end

		return;

	end
end



do
	--
	local function VUHDO_getListEntryRunKey(aGroup, anEntry)

		if aGroup["strictOrder"] or anEntry["glowIcon"] == true or (anEntry["colorIcon"] and anEntry["colorIconColor"])
			or (anEntry["colorOnPandemic"] == 1 and anEntry["pandemicColor"]) then

			return nil;
		end

		return format("%s|%s|%s|%s|%s|%s|%s|%s",
			VUHDO_resolveListEntrySlotFilter(aGroup, anEntry),
			tostring(anEntry["durationMode"] or VUHDO_SPELL_DURATION_MODE_THRESHOLD),
			tostring(anEntry["timerThreshold"] or 9.99),
			tostring(VUHDO_getTriStateBool(anEntry, "showTimer", nil)),
			tostring(VUHDO_getTriStateBool(anEntry, "showStacks", nil)),
			tostring(VUHDO_getTriStateBool(anEntry, "showClock", nil)),
			tostring(VUHDO_getTriStateBool(anEntry, "colorOnPandemic", nil)),
			tostring(VUHDO_getTriStateBool(anEntry, "flashOnPandemic", nil)));

	end



	--
	local function VUHDO_hasSharedSpellId(aSpellIds, anOtherSpellIds)

		for tCandidateSpellId, _ in pairs(anOtherSpellIds) do
			if aSpellIds[tCandidateSpellId] then
				return true;
			end
		end

		return false;

	end



	--
	local tGroups;
	local tGroupTemplate;
	local tGroupLayout;
	local tExcludeIds;
	local tSlotButtonSetup;
	local tSlotCandidateFilters;
	local tBouquetSlotTemplate;
	local tMixedSlotTemplates;
	local tMixedSlotTemplate;
	local tEntryLayoutIndex;
	local tEntryGroupCnt;
	local tEntryRunKey;
	local tOpenRunKey;
	local tOpenRunGroupTemplate;
	local tOpenRunLength;
	function VUHDO_buildListAnchorEntryGroups(aGroup, anAnchorConfig, aPixelWidth, aPixelHeight, aSpacing, aTemplateName, aAnchorButtonSetup, anIsBar, aMaxDisplay, aSortMethod, aSortDir)

		tGroups = { };
		tOpenRunKey = nil;

		if not aGroup then
			return tGroups;
		end

		tExcludeIds = VUHDO_resolveGroupExcludeSpellIDs(aGroup);

		for tEntryIndex, tEntry in ipairs(aGroup["entries"] or sEmpty) do
			if tEntry["entryType"] == VUHDO_AURA_LIST_ENTRY_SPELL then
				tSlotButtonSetup, tSlotCandidateFilters = VUHDO_buildListEntrySlotButtonSetup(aGroup, tEntry, aAnchorButtonSetup, anIsBar, tExcludeIds);

				if tSlotButtonSetup then
					tEntryRunKey = VUHDO_getListEntryRunKey(aGroup, tEntry);

					if tEntryRunKey and tEntryRunKey == tOpenRunKey
						and not VUHDO_hasSharedSpellId(tOpenRunGroupTemplate["candidateFilters"]["includeSpellIDs"], tSlotCandidateFilters["includeSpellIDs"]) then

						tOpenRunLength = tOpenRunLength + 1;

						for tRunSpellId, _ in pairs(tSlotCandidateFilters["includeSpellIDs"]) do
							tOpenRunGroupTemplate["candidateFilters"]["includeSpellIDs"][tRunSpellId] = true;
						end

						tOpenRunGroupTemplate["maxFrameCount"] = min(tOpenRunLength, aMaxDisplay);
						tOpenRunGroupTemplate["sortMethod"] = aSortMethod;
						tOpenRunGroupTemplate["sortDir"] = aSortDir;
					else
						tGroupLayout = {
							["elementWidth"] = aPixelWidth,
							["elementHeight"] = aPixelHeight,
							["elementSpacing"] = aSpacing,
							["lineSpacing"] = aSpacing,
							["layoutIndex"] = tEntryIndex * VUHDO_AURA_LIST_LAYOUT_INDEX_STRIDE,
						};

						tGroupTemplate = {
							["key"] = "entry" .. tEntryIndex,
							["filterString"] = VUHDO_resolveListEntrySlotFilter(aGroup, tEntry),
							["candidateFilters"] = tSlotCandidateFilters,
							["isHarmful"] = aGroup["isHarmful"] == true,
							["isListRun"] = true,
							["maxFrameCount"] = 1,
							["templateName"] = aTemplateName,
							["layout"] = tGroupLayout,
							["buttonSetup"] = tSlotButtonSetup,
						};

						VUHDO_applyAuraGroupScopeFlags(tGroupTemplate, aGroup);

						tinsert(tGroups, tGroupTemplate);

						tOpenRunKey = tEntryRunKey;
						tOpenRunGroupTemplate = tGroupTemplate;
						tOpenRunLength = 1;
					end
				end
			elseif tEntry["entryType"] == VUHDO_AURA_LIST_ENTRY_EMPTY then
				tOpenRunKey = nil;
			elseif tEntry["entryType"] == VUHDO_AURA_LIST_ENTRY_BOUQUET and VUHDO_classifyBouquetRestrictedMode(tEntry["value"]) == VUHDO_BOUQUET_RESTRICTED_AURA_CONTAINER
				and not VUHDO_isBouquetContainerGroupExpressible(tEntry["value"]) then

				tOpenRunKey = nil;

				tMixedSlotTemplates = VUHDO_buildMixedBouquetListSlotTemplates(tEntry["value"], tEntryIndex, 0, 0, aPixelWidth, aPixelHeight, aTemplateName, aAnchorButtonSetup, aGroup, anIsBar);

				tEntryLayoutIndex = tEntryIndex * VUHDO_AURA_LIST_LAYOUT_INDEX_STRIDE;
				tEntryGroupCnt = 0;

				for tMixedSlotCnt = 1, #tMixedSlotTemplates do
					tMixedSlotTemplate = tMixedSlotTemplates[tMixedSlotCnt];

					if tMixedSlotTemplate and not tMixedSlotTemplate["isStaticBouquetSlot"] then
						tEntryGroupCnt = tEntryGroupCnt + 1;

						tGroupLayout = {
							["elementWidth"] = aPixelWidth,
							["elementHeight"] = aPixelHeight,
							["elementSpacing"] = aSpacing,
							["lineSpacing"] = aSpacing,
							["layoutIndex"] = tEntryLayoutIndex + tEntryGroupCnt,
						};

						tGroupTemplate = {
							["key"] = format("entry%d:%d", tEntryIndex, tEntryGroupCnt),
							["filterString"] = tMixedSlotTemplate["filterString"],
							["candidateFilters"] = tMixedSlotTemplate["candidateFilters"],
							["isHarmful"] = tMixedSlotTemplate["isHarmful"] == true,
							["maxFrameCount"] = 1,
							["templateName"] = tMixedSlotTemplate["templateName"],
							["layout"] = tGroupLayout,
							["buttonSetup"] = tMixedSlotTemplate["buttonSetup"],
						};

						if tMixedSlotTemplate["friendlyOnly"] then
							tGroupTemplate["friendlyOnly"] = true;
						end

						if tMixedSlotTemplate["hostileOnly"] then
							tGroupTemplate["hostileOnly"] = true;
						end

						if not tMixedSlotTemplate["auraGroupScopeApplied"] then
							VUHDO_applyAuraGroupScopeFlags(tGroupTemplate, aGroup);
						end

						tinsert(tGroups, tGroupTemplate);
					end
				end
			elseif tEntry["entryType"] == VUHDO_AURA_LIST_ENTRY_BOUQUET and VUHDO_classifyBouquetRestrictedMode(tEntry["value"]) == VUHDO_BOUQUET_RESTRICTED_AURA_CONTAINER then
				tOpenRunKey = nil;

				tBouquetSlotTemplate = VUHDO_buildListEntryContainerGroupTemplate(tEntry["value"]);

				if tBouquetSlotTemplate then
					VUHDO_applyBouquetSlotButtonSetup(tBouquetSlotTemplate, anAnchorConfig, aPixelWidth, aPixelHeight, aAnchorButtonSetup, anIsBar);

					tGroupLayout = {
						["elementWidth"] = aPixelWidth,
						["elementHeight"] = aPixelHeight,
						["elementSpacing"] = aSpacing,
						["lineSpacing"] = aSpacing,
						["layoutIndex"] = tEntryIndex * VUHDO_AURA_LIST_LAYOUT_INDEX_STRIDE,
					};

					tGroupTemplate = {
						["key"] = "entry" .. tEntryIndex,
						["filterString"] = tBouquetSlotTemplate["filterString"],
						["candidateFilters"] = tBouquetSlotTemplate["candidateFilters"],
						["isHarmful"] = tBouquetSlotTemplate["isHarmful"] == true,
						["maxFrameCount"] = 1,
						["templateName"] = aTemplateName,
						["layout"] = tGroupLayout,
						["buttonSetup"] = tBouquetSlotTemplate["buttonSetup"],
					};

					VUHDO_applyAuraGroupScopeFlags(tGroupTemplate, aGroup);

					tinsert(tGroups, tGroupTemplate);
				end
			end
		end

		return tGroups;

	end
end



do
	--
	local tHorizontalSign;
	local tVerticalSign;
	local tStartX;
	local tEndX;
	local tStartY;
	local tEndY;
	local tStartMarginX;
	local tEndMarginX;
	local tStartMarginY;
	local tEndMarginY;
	local tAnchorPoint;
	local tElementLeft;
	local tElementBottom;
	local tLeft;
	local tRight;
	local tBottom;
	local tTop;
	function VUHDO_buildAnchorClipRect(aContainerLayout, aPixelWidth, aPixelHeight, aPrimaryStart, aPrimaryEnd, aCrossStart, aCrossEnd, aPrimaryStartMargin, aPrimaryEndMargin, aCrossStartMargin, aCrossEndMargin)

		tHorizontalSign = AnchorUtil.FlowDirection.Left == aContainerLayout["horizontalDir"] and -1 or 1;
		tVerticalSign = AnchorUtil.FlowDirection.Up == aContainerLayout["verticalDir"] and 1 or -1;

		if AnchorUtil.FlowLayoutAxis.Vertical == aContainerLayout["layoutAxis"] then
			tStartX, tEndX = tHorizontalSign * aCrossStart, tHorizontalSign * aCrossEnd;
			tStartY, tEndY = tVerticalSign * aPrimaryStart, tVerticalSign * aPrimaryEnd;

			tStartMarginX, tEndMarginX = aCrossStartMargin, aCrossEndMargin;
			tStartMarginY, tEndMarginY = aPrimaryStartMargin, aPrimaryEndMargin;
		else
			tStartX, tEndX = tHorizontalSign * aPrimaryStart, tHorizontalSign * aPrimaryEnd;
			tStartY, tEndY = tVerticalSign * aCrossStart, tVerticalSign * aCrossEnd;

			tStartMarginX, tEndMarginX = aPrimaryStartMargin, aPrimaryEndMargin;
			tStartMarginY, tEndMarginY = aCrossStartMargin, aCrossEndMargin;
		end

		tAnchorPoint = aContainerLayout["anchorPoint"] or "TOPLEFT";

		if strfind(tAnchorPoint, "LEFT", 1, true) then
			tElementLeft = 0;
		elseif strfind(tAnchorPoint, "RIGHT", 1, true) then
			tElementLeft = -aPixelWidth;
		else
			tElementLeft = -aPixelWidth * 0.5;
		end

		if strfind(tAnchorPoint, "TOP", 1, true) then
			tElementBottom = -aPixelHeight;
		elseif strfind(tAnchorPoint, "BOTTOM", 1, true) then
			tElementBottom = 0;
		else
			tElementBottom = -aPixelHeight * 0.5;
		end

		tLeft = tElementLeft + min(tStartX, tEndX) - (tHorizontalSign > 0 and tStartMarginX or tEndMarginX);
		tRight = tElementLeft + aPixelWidth + max(tStartX, tEndX) + (tHorizontalSign > 0 and tEndMarginX or tStartMarginX);
		tBottom = tElementBottom + min(tStartY, tEndY) - (tVerticalSign > 0 and tStartMarginY or tEndMarginY);
		tTop = tElementBottom + aPixelHeight + max(tStartY, tEndY) + (tVerticalSign > 0 and tEndMarginY or tStartMarginY);

		return {
			["x"] = tLeft,
			["y"] = tTop,
			["width"] = tRight - tLeft,
			["height"] = tTop - tBottom,
		};

	end
end



do
	--
	local tIsVertical;
	local tCellStep;
	local tCrossCellStep;
	local tCellsPerLine;
	local tIsWrapping;
	local tLineCount;
	local tFirstLineCellCount;
	local tOpenEdgeMargin;
	local tNeighborEdgeMargin;
	function VUHDO_buildAnchorMaxDisplayClip(aContainerLayout, aPixelWidth, aPixelHeight, aSpacing, aMaxDisplay, aFrameCapacity)

		if aMaxDisplay >= aFrameCapacity then
			return nil;
		end

		tIsVertical = AnchorUtil.FlowLayoutAxis.Vertical == aContainerLayout["layoutAxis"];
		tCellStep = (tIsVertical and aPixelHeight or aPixelWidth) + aSpacing;
		tCrossCellStep = (tIsVertical and aPixelWidth or aPixelHeight) + aSpacing;

		tCellsPerLine = aContainerLayout["maxColumns"] or 1;
		tIsWrapping = tCellsPerLine > 1;

		if tIsWrapping then
			tLineCount = ceil(aMaxDisplay / tCellsPerLine);
			tFirstLineCellCount = min(aMaxDisplay, tCellsPerLine);
		else
			tLineCount = 1;
			tFirstLineCellCount = aMaxDisplay;
		end

		tOpenEdgeMargin = max(aPixelWidth, aPixelHeight);
		tNeighborEdgeMargin = max(aSpacing - 1, 0);

		return VUHDO_buildAnchorClipRect(aContainerLayout, aPixelWidth, aPixelHeight,
			0, (tFirstLineCellCount - 1) * tCellStep,
			0, (tLineCount - 1) * tCrossCellStep,
			tOpenEdgeMargin, (not tIsWrapping or tFirstLineCellCount < tCellsPerLine) and tNeighborEdgeMargin or tOpenEdgeMargin,
			tOpenEdgeMargin, (tIsWrapping and aFrameCapacity > tLineCount * tCellsPerLine) and tNeighborEdgeMargin or tOpenEdgeMargin);

	end
end



do
	--
	local tEntries;
	local tHasEmptyCell;
	local tWindowClips;
	local tWindowClip;
	local tIsVertical;
	local tCellStep;
	local tCrossCellStep;
	local tCellsPerLine;
	local tPlacedFrameCount;
	local tCellRunLength;
	local tCellRunStart;
	local tIsEmptyCell;
	local tCellRunLinePosition;
	local tCrossOffset;
	local tOpenEdgeMargin;
	local tNeighborEdgeMargin;
	local tPrimaryShift;
	local tPrimarySign;
	local tCrossSign;
	function VUHDO_buildAnchorWindowClips(aContainerLayout, aGroup, aPixelWidth, aPixelHeight, aSpacing, aMaxDisplay, aFrameCapacity)

		tEntries = aGroup["entries"] or sEmpty;
		tHasEmptyCell = false;

		for tCellIdx = 1, aMaxDisplay do
			if (tEntries[tCellIdx] or sEmpty)["entryType"] == VUHDO_AURA_LIST_ENTRY_EMPTY then
				tHasEmptyCell = true;

				break;
			end
		end

		if not tHasEmptyCell then
			return nil;
		end

		tIsVertical = AnchorUtil.FlowLayoutAxis.Vertical == aContainerLayout["layoutAxis"];
		tCellStep = (tIsVertical and aPixelHeight or aPixelWidth) + aSpacing;
		tCrossCellStep = (tIsVertical and aPixelWidth or aPixelHeight) + aSpacing;

		tCellsPerLine = (aContainerLayout["maxColumns"] or 1) > 1 and aContainerLayout["maxColumns"] or aMaxDisplay;

		tOpenEdgeMargin = max(aPixelWidth, aPixelHeight);
		tNeighborEdgeMargin = max(aSpacing - 1, 0);

		if tIsVertical then
			tPrimarySign = AnchorUtil.FlowDirection.Up == aContainerLayout["verticalDir"] and 1 or -1;
			tCrossSign = AnchorUtil.FlowDirection.Left == aContainerLayout["horizontalDir"] and -1 or 1;
		else
			tPrimarySign = AnchorUtil.FlowDirection.Left == aContainerLayout["horizontalDir"] and -1 or 1;
			tCrossSign = AnchorUtil.FlowDirection.Up == aContainerLayout["verticalDir"] and 1 or -1;
		end

		tWindowClips = { };
		tPlacedFrameCount = 0;
		tCellRunLength = 0;

		for tCellIdx = 1, aMaxDisplay do
			if tPlacedFrameCount >= aFrameCapacity then
				break;
			end

			tIsEmptyCell = (tEntries[tCellIdx] or sEmpty)["entryType"] == VUHDO_AURA_LIST_ENTRY_EMPTY;

			if not tIsEmptyCell then
				if tCellRunLength == 0 then
					tCellRunStart = tCellIdx - 1;
				end

				tCellRunLength = tCellRunLength + 1;
			end

			if tCellRunLength > 0 and (tIsEmptyCell or tCellIdx % tCellsPerLine == 0 or tCellIdx == aMaxDisplay or tPlacedFrameCount + tCellRunLength >= aFrameCapacity) then
				tCellRunLinePosition = tCellRunStart % tCellsPerLine;
				tCrossOffset = floor(tCellRunStart / tCellsPerLine) * tCrossCellStep;

				tWindowClip = VUHDO_buildAnchorClipRect(aContainerLayout, aPixelWidth, aPixelHeight,
					tCellRunLinePosition * tCellStep, (tCellRunLinePosition + tCellRunLength - 1) * tCellStep,
					tCrossOffset, tCrossOffset,
					tPlacedFrameCount > 0 and tNeighborEdgeMargin or tOpenEdgeMargin,
					tPlacedFrameCount + tCellRunLength < aFrameCapacity and tNeighborEdgeMargin or tOpenEdgeMargin,
					tOpenEdgeMargin, tOpenEdgeMargin);

				tPrimaryShift = (tCellRunLinePosition - tPlacedFrameCount) * tCellStep;

				if tIsVertical then
					tWindowClip["shiftX"] = tCrossSign * tCrossOffset;
					tWindowClip["shiftY"] = tPrimarySign * tPrimaryShift;
				else
					tWindowClip["shiftX"] = tPrimarySign * tPrimaryShift;
					tWindowClip["shiftY"] = tCrossSign * tCrossOffset;
				end

				tinsert(tWindowClips, tWindowClip);

				tPlacedFrameCount = tPlacedFrameCount + tCellRunLength;
				tCellRunLength = 0;
			end
		end

		return tWindowClips;

	end
end



do
	--
	local tFrameCapacity;
	local tWindowClips;
	function VUHDO_applyAnchorClipLayout(aContainerLayout, aGroup, aPixelWidth, aPixelHeight, aSpacing, aMaxDisplay, aGroupTemplates)

		tFrameCapacity = 0;

		for tGroupCnt = 1, #aGroupTemplates do
			tFrameCapacity = tFrameCapacity + aGroupTemplates[tGroupCnt]["maxFrameCount"];
		end

		tWindowClips = VUHDO_buildAnchorWindowClips(aContainerLayout, aGroup, aPixelWidth, aPixelHeight, aSpacing, aMaxDisplay, tFrameCapacity);

		if not tWindowClips then
			aContainerLayout["clip"] = VUHDO_buildAnchorMaxDisplayClip(aContainerLayout, aPixelWidth, aPixelHeight, aSpacing, aMaxDisplay, tFrameCapacity);
		elseif #tWindowClips == 0 then
			twipe(aGroupTemplates);
		else
			aContainerLayout["isSingleLine"] = true;
			aContainerLayout["windowClips"] = tWindowClips;
			aContainerLayout["clip"] = tWindowClips[1];
		end

		return;

	end
end



do
	--
	local tExtraWindowTemplates;
	local tWindowTemplate;
	local tWindowAnchor;
	function VUHDO_buildAnchorExtraWindowTemplates(aTemplate, aWindowClips)

		if not aWindowClips or #aWindowClips < 2 then
			return nil;
		end

		tExtraWindowTemplates = { };

		for tWindowCnt = 2, #aWindowClips do
			tWindowAnchor = { };

			for tAnchorField, tAnchorFieldValue in pairs(aTemplate["anchor"]) do
				tWindowAnchor[tAnchorField] = tAnchorFieldValue;
			end

			tWindowAnchor["clip"] = aWindowClips[tWindowCnt];

			tWindowTemplate = {
				["anchor"] = tWindowAnchor,
				["containerLayout"] = aTemplate["containerLayout"],
				["groups"] = aTemplate["groups"],
				["slots"] = aTemplate["slots"],
				["rangeFade"] = aTemplate["rangeFade"],
			};

			VUHDO_finalizeCachedAuraContainerTemplate(tWindowTemplate);

			tinsert(tExtraWindowTemplates, tWindowTemplate);
		end

		return tExtraWindowTemplates;

	end
end



do
	--
	local function VUHDO_copyAnchorTemplateForButton(aTemplate, aButton, aPanelNum, anAnchorIndex)

		return {
			["parent"] = aButton,
			["anchor"] = aTemplate["anchor"],
			["containerLayout"] = aTemplate["containerLayout"],
			["groups"] = aTemplate["groups"],
			["slots"] = aTemplate["slots"],
			["buildSignature"] = aTemplate["buildSignature"],
			["staticSlots"] = aTemplate["staticSlots"],
			["usesDispelTextures"] = aTemplate["usesDispelTextures"],
			["rangeFade"] = aTemplate["rangeFade"],
			["panelNum"] = aPanelNum,
			["anchorIndex"] = anAnchorIndex,
		};

	end



	--
	local tInstanceTemplate;
	function VUHDO_buildAnchorInstanceTemplate(aTemplate, aButton, aPanelNum, anAnchorIndex)

		tInstanceTemplate = VUHDO_copyAnchorTemplateForButton(aTemplate, aButton, aPanelNum, anAnchorIndex);

		if aTemplate["extraWindowTemplates"] then
			tInstanceTemplate["extraWindowTemplates"] = { };

			for tWindowCnt = 1, #aTemplate["extraWindowTemplates"] do
				tInstanceTemplate["extraWindowTemplates"][tWindowCnt] = VUHDO_copyAnchorTemplateForButton(aTemplate["extraWindowTemplates"][tWindowCnt], aButton, aPanelNum, anAnchorIndex);
			end
		end

		return tInstanceTemplate;

	end
end



do
	--
	local function VUHDO_applyListSlotLayoutFlags(aSlotTemplate, anEntryIndex)

		aSlotTemplate["entryIndex"] = anEntryIndex;

		return aSlotTemplate;

	end



	--
	local tSlots;
	local tExcludeIds;
	local tSlotButtonSetup;
	local tSlotCandidateFilters;
	local tSlotX;
	local tSlotY;
	local tSlotTemplate;
	local tBouquetSlotTemplate;
	local tMixedSlotTemplates;
	local tFixedSlotAnchor;
	local tFixedSlotRelPoint;
	local tCol;
	local tRow;
	local tIsSlotDropped;
	function VUHDO_buildListAnchorSlots(aGroup, anAnchorConfig, aPixelWidth, aPixelHeight, aSpacing, aMaxCols, aMaxFrameCount, aTemplateName, aAnchorButtonSetup, anIsBar, aGrowthDir, aWrapDir, anIsFixedLayout, aFixedRadioValue, aBarWidth, aBarHeight)

		tSlots = { };

		if not aGroup then
			return tSlots;
		end

		tExcludeIds = VUHDO_resolveGroupExcludeSpellIDs(aGroup);

		for tEntryIndex, tEntry in ipairs(aGroup["entries"] or sEmpty) do
			if tEntryIndex > aMaxFrameCount then
				break;
			end

			tIsSlotDropped = false;

			if anIsFixedLayout then
				tFixedSlotAnchor, tFixedSlotRelPoint, tSlotX, tSlotY = VUHDO_resolveFixedAuraSlotPlacement(aFixedRadioValue, tEntryIndex, aBarWidth, aBarHeight, anAnchorConfig, aPixelWidth);

				if not tFixedSlotAnchor then
					tIsSlotDropped = true;
				end
			else
				tCol = (tEntryIndex - 1) % aMaxCols;
				tRow = floor((tEntryIndex - 1) / aMaxCols);
				tSlotX = tCol * (aPixelWidth + aSpacing) * aGrowthDir[1] + tRow * (aPixelWidth + aSpacing) * aWrapDir[1];
				tSlotY = tCol * (aPixelHeight + aSpacing) * aGrowthDir[2] + tRow * (aPixelHeight + aSpacing) * aWrapDir[2];
			end

			if not tIsSlotDropped then
				if tEntry["entryType"] == VUHDO_AURA_LIST_ENTRY_SPELL then
					tSlotButtonSetup, tSlotCandidateFilters = VUHDO_buildListEntrySlotButtonSetup(aGroup, tEntry, aAnchorButtonSetup, anIsBar, tExcludeIds);

					if tSlotButtonSetup then
						tSlotTemplate = {
							["key"] = "slot" .. tEntryIndex,
							["filterString"] = VUHDO_resolveListEntrySlotFilter(aGroup, tEntry),
							["candidateFilters"] = tSlotCandidateFilters,
							["isHarmful"] = aGroup["isHarmful"] == true,
							["templateName"] = aTemplateName,
							["buttonSetup"] = tSlotButtonSetup,
							["x"] = tSlotX,
							["y"] = tSlotY,
							["width"] = aPixelWidth,
							["height"] = aPixelHeight,
						};

						if anIsFixedLayout and tFixedSlotAnchor then
							tSlotTemplate["anchor"] = tFixedSlotAnchor;
							tSlotTemplate["relPoint"] = tFixedSlotRelPoint;
						end

						VUHDO_applyAuraGroupScopeFlags(tSlotTemplate, aGroup);

						VUHDO_applyListSlotLayoutFlags(tSlotTemplate, tEntryIndex);

						tinsert(tSlots, tSlotTemplate);
					end
				elseif tEntry["entryType"] == VUHDO_AURA_LIST_ENTRY_BOUQUET and VUHDO_classifyBouquetRestrictedMode(tEntry["value"]) == VUHDO_BOUQUET_RESTRICTED_MIXED then
					tMixedSlotTemplates = VUHDO_buildMixedBouquetListSlotTemplates(tEntry["value"], tEntryIndex, tSlotX, tSlotY, aPixelWidth, aPixelHeight, aTemplateName, aAnchorButtonSetup, aGroup, anIsBar);

					if anIsFixedLayout and tFixedSlotAnchor then
						for tMixedSlotCnt = 1, #tMixedSlotTemplates do
							tMixedSlotTemplates[tMixedSlotCnt]["anchor"] = tFixedSlotAnchor;
							tMixedSlotTemplates[tMixedSlotCnt]["relPoint"] = tFixedSlotRelPoint;
						end
					end

					for tMixedSlotCnt = 1, #tMixedSlotTemplates do
						VUHDO_applyListSlotLayoutFlags(tMixedSlotTemplates[tMixedSlotCnt], tEntryIndex);

						tinsert(tSlots, tMixedSlotTemplates[tMixedSlotCnt]);
					end
				elseif tEntry["entryType"] == VUHDO_AURA_LIST_ENTRY_BOUQUET and VUHDO_classifyBouquetRestrictedMode(tEntry["value"]) == VUHDO_BOUQUET_RESTRICTED_NON_AURA then
					tSlotTemplate = {
						["key"] = "slot" .. tEntryIndex,
						["isStaticBouquetSlot"] = true,
						["bouquetName"] = tEntry["value"],
						["entryIndex"] = tEntryIndex,
						["x"] = tSlotX,
						["y"] = tSlotY,
						["width"] = aPixelWidth,
						["height"] = aPixelHeight,
						["buttonSetup"] = aAnchorButtonSetup,
					};

					if anIsFixedLayout and tFixedSlotAnchor then
						tSlotTemplate["anchor"] = tFixedSlotAnchor;
						tSlotTemplate["relPoint"] = tFixedSlotRelPoint;
					end

					VUHDO_applyListSlotLayoutFlags(tSlotTemplate, tEntryIndex);

					tinsert(tSlots, tSlotTemplate);
				elseif tEntry["entryType"] == VUHDO_AURA_LIST_ENTRY_BOUQUET and VUHDO_classifyBouquetRestrictedMode(tEntry["value"]) == VUHDO_BOUQUET_RESTRICTED_AURA_CONTAINER
					and not VUHDO_isBouquetContainerGroupExpressible(tEntry["value"]) then
					tMixedSlotTemplates = VUHDO_buildMixedBouquetListSlotTemplates(tEntry["value"], tEntryIndex, tSlotX, tSlotY, aPixelWidth, aPixelHeight, aTemplateName, aAnchorButtonSetup, aGroup, anIsBar);

					if anIsFixedLayout and tFixedSlotAnchor then
						for tMixedSlotCnt = 1, #tMixedSlotTemplates do
							tMixedSlotTemplates[tMixedSlotCnt]["anchor"] = tFixedSlotAnchor;
							tMixedSlotTemplates[tMixedSlotCnt]["relPoint"] = tFixedSlotRelPoint;
						end
					end

					for tMixedSlotCnt = 1, #tMixedSlotTemplates do
						VUHDO_applyListSlotLayoutFlags(tMixedSlotTemplates[tMixedSlotCnt], tEntryIndex);

						tinsert(tSlots, tMixedSlotTemplates[tMixedSlotCnt]);
					end
				elseif tEntry["entryType"] == VUHDO_AURA_LIST_ENTRY_BOUQUET and VUHDO_classifyBouquetRestrictedMode(tEntry["value"]) == VUHDO_BOUQUET_RESTRICTED_AURA_CONTAINER then
					tBouquetSlotTemplate = VUHDO_buildListEntryContainerGroupTemplate(tEntry["value"]);

					if tBouquetSlotTemplate then
						VUHDO_applyBouquetSlotButtonSetup(tBouquetSlotTemplate, anAnchorConfig, aPixelWidth, aPixelHeight, aAnchorButtonSetup, anIsBar);

						tSlotTemplate = {
							["key"] = "slot" .. tEntryIndex,
							["filterString"] = tBouquetSlotTemplate["filterString"],
							["candidateFilters"] = tBouquetSlotTemplate["candidateFilters"],
							["isHarmful"] = tBouquetSlotTemplate["isHarmful"] == true,
							["templateName"] = aTemplateName,
							["buttonSetup"] = tBouquetSlotTemplate["buttonSetup"],
							["x"] = tSlotX,
							["y"] = tSlotY,
							["width"] = aPixelWidth,
							["height"] = aPixelHeight,
						};

						if anIsFixedLayout and tFixedSlotAnchor then
							tSlotTemplate["anchor"] = tFixedSlotAnchor;
							tSlotTemplate["relPoint"] = tFixedSlotRelPoint;
						end

						VUHDO_applyAuraGroupScopeFlags(tSlotTemplate, aGroup);

						VUHDO_applyListSlotLayoutFlags(tSlotTemplate, tEntryIndex);

						tinsert(tSlots, tSlotTemplate);
					end
				end
			end
		end

		return tSlots;

	end
end



--
local tBarWidth;
local tBarHeight;
local tIconSize;
local tPixelWidth;
local tPixelHeight;
local tIsBar;
local tTemplateName;
function VUHDO_resolveAnchorAuraPixelDimensions(aButton, anAnchorConfig)

	tIsBar = anAnchorConfig["style"] == "bars";
	tTemplateName = tIsBar and VUHDO_AURA_BUTTON_BAR_TEMPLATE or VUHDO_AURA_BUTTON_ICON_TEMPLATE;

	if tIsBar then
		if anAnchorConfig["barVertical"] then
			tBarWidth = VUHDO_getAuraBarWidthPixelsVertical(aButton, anAnchorConfig);
			tBarHeight = VUHDO_getAuraBarHeightPixelsVertical(aButton, anAnchorConfig);
		else
			tBarWidth = VUHDO_getAuraBarWidthPixels(aButton, anAnchorConfig);
			tBarHeight = VUHDO_getAuraBarHeightPixels(aButton, anAnchorConfig);
		end

		if (anAnchorConfig["iconType"] or 1) ~= 5 then
			if anAnchorConfig["barVertical"] then
				tIconSize = tBarWidth;

				tPixelWidth = tBarWidth;
				tPixelHeight = tIconSize + tBarHeight;
			else
				tIconSize = tBarHeight;
				tPixelWidth = tIconSize + tBarWidth;
				tPixelHeight = tBarHeight;
			end
		else
			tPixelWidth = tBarWidth;
			tPixelHeight = tBarHeight;
		end
	else
		tPixelWidth = VUHDO_getAuraIconSizePixels(aButton, anAnchorConfig);
		tPixelHeight = tPixelWidth;

		tBarWidth = nil;
		tBarHeight = nil;
	end

	return tPixelWidth, tPixelHeight, tBarWidth, tBarHeight, tIsBar, tTemplateName;

end



do
	local tGroup;
	local tType;
	local tFilterString;
	local tSortMethod;
	local tSortDir;
	local tContainerLayout;
	local tGroupLayout;
	local tAnchorPoint;
	local tGroupTemplate;
	local tGroups;
	local tSlots;
	local tMaxFrameCount;
	local tPanelNum;
	local tHealthBarWidthPx;
	local tHealthBarHeightPx;
	local tOffsetX;
	local tOffsetY;
	local tCachedEntry;
	local tCachedTemplate;
	local tAnchorButtonSetup;
	local tRelativePoint;
	local tStaticOffsetX;
	local tStaticOffsetY;
	local tSpacing;
	local tMaxCols;
	local tGrowthDir;
	local tWrapDir;
	local tColorMode;
	local tBarColors;
	local tPixelWidth;
	local tPixelHeight;
	local tBarWidth;
	local tBarHeight;
	local tIsBar;
	local tTemplateName;
	local tIsFixedLayout;
	local tFixedRadioValue;
	local tUseFixedSlots;
	local tResolvedFilters;
	local tCandidateBranches;
	local tBranchFilterStrings;
	local tBranchCandidate;
	local tGroupKey;
	function VUHDO_buildAnchorContainerTemplate(aButton, anAnchorIndex, anAnchorConfig)

		tGroup = VUHDO_getAuraGroup(anAnchorConfig["groupId"]);

		if not tGroup then
			return nil;
		end

		tPanelNum = VUHDO_BUTTON_CACHE[aButton];

		if tPanelNum then
			tCachedEntry = VUHDO_AURA_CONTAINER_TEMPLATE_CACHE[tPanelNum] and VUHDO_AURA_CONTAINER_TEMPLATE_CACHE[tPanelNum][anAnchorIndex];

			if tCachedEntry and tCachedEntry["version"] == VUHDO_AURA_CONTAINER_TEMPLATE_CACHE_VERSION then
				tCachedTemplate = tCachedEntry["template"];

				if not tCachedEntry["instanceTemplate"] then
					tCachedEntry["instanceTemplate"] = VUHDO_buildAnchorInstanceTemplate(tCachedTemplate, aButton, tPanelNum, anAnchorIndex);
				end

				tCachedEntry["instanceTemplate"]["parent"] = aButton;
				tCachedEntry["instanceTemplate"]["rangeFade"] = tCachedTemplate["rangeFade"];

				for _, tWindowInstanceTemplate in ipairs(tCachedEntry["instanceTemplate"]["extraWindowTemplates"] or sEmpty) do
					tWindowInstanceTemplate["parent"] = aButton;
					tWindowInstanceTemplate["rangeFade"] = tCachedTemplate["rangeFade"];
				end

				return tCachedEntry["instanceTemplate"];
			end
		end

		tFilterString = VUHDO_resolveAuraContainerFilter(anAnchorConfig);
		tResolvedFilters = VUHDO_getAuraGroupResolvedFilters(tGroup);
		tCandidateBranches = tResolvedFilters and tResolvedFilters["candidateBranches"];
		tBranchFilterStrings = tResolvedFilters and tResolvedFilters["candidateBranchFilterStrings"];

		tType = tGroup and tGroup["type"];

		tPixelWidth, tPixelHeight, tBarWidth, tBarHeight, tIsBar, tTemplateName = VUHDO_resolveAnchorAuraPixelDimensions(aButton, anAnchorConfig);

		tSortMethod, tSortDir = VUHDO_resolveAnchorSort(anAnchorConfig);
		tContainerLayout, tGroupLayout = VUHDO_resolveAnchorLayout(anAnchorConfig);

		tContainerLayout = tContainerLayout or { };
		tContainerLayout["elementWidth"] = tPixelWidth;
		tContainerLayout["elementHeight"] = tPixelHeight;

		tIsFixedLayout = tContainerLayout["isFixedLayout"];
		tFixedRadioValue = tContainerLayout["fixedRadioValue"];
		tUseFixedSlots = anAnchorConfig["fixedSlots"] == true;

		tContainerLayout["useFixedSlots"] = tUseFixedSlots;

		tMaxFrameCount = anAnchorConfig["maxDisplay"] or 5;

		if not tIsFixedLayout and (anAnchorConfig["maxFlowRows"] or 0) > 0 then
			tContainerLayout["maxFlowRows"] = anAnchorConfig["maxFlowRows"];
			tMaxFrameCount = min(tMaxFrameCount, (tContainerLayout["maxColumns"] or 5) * anAnchorConfig["maxFlowRows"]);
		end

		tHealthBarWidthPx = tPanelNum and VUHDO_getHealthBarWidth(tPanelNum) or 80;
		tHealthBarHeightPx = tPanelNum and VUHDO_getHealthBarHeight(tPanelNum) or 40;

		tOffsetX = (anAnchorConfig["offsetX"] or 0) * tHealthBarWidthPx * 0.01;
		tOffsetY = -(anAnchorConfig["offsetY"] or 0) * tHealthBarHeightPx * 0.01;

		if tIsFixedLayout then
			tOffsetX = 0;
			tOffsetY = 0;
		end

		tAnchorPoint = tContainerLayout["anchorPoint"] or "TOPLEFT";
		tRelativePoint = tContainerLayout["relativePoint"] or tAnchorPoint;
		tStaticOffsetX = tContainerLayout["staticOffsetX"] or 0;
		tStaticOffsetY = tContainerLayout["staticOffsetY"] or 0;

		tAnchorButtonSetup = VUHDO_buildAnchorButtonSetup(anAnchorConfig, tPixelWidth, tPixelHeight, tIsBar, tGroup, tBarWidth, tBarHeight);

		if tIsBar and tPanelNum and ((VUHDO_PANEL_SETUP[tPanelNum] or sEmpty)["PANEL_COLOR"] or sEmpty)["barTexture"] then
			tAnchorButtonSetup["barTexture"] = VUHDO_PANEL_SETUP[tPanelNum]["PANEL_COLOR"]["barTexture"];
		end

		if tIsBar then
			tColorMode = anAnchorConfig["colorMode"] or "default";
			tAnchorButtonSetup["barColorMode"] = tColorMode;

			if "default" == tColorMode then
				tBarColors = VUHDO_PANEL_SETUP and VUHDO_PANEL_SETUP["BAR_COLORS"];

				tAnchorButtonSetup["barColor"] = (tBarColors and tBarColors["AURA_BAR_DEFAULT"]) or sAuraBarFallbackColor;
			else
				tAnchorButtonSetup["barColor"] = sAuraBarFallbackColor;
			end

			if "debuff" == tColorMode then
				tAnchorButtonSetup["dispelBarOverlayOptions"] = VUHDO_getAuraBarDispelOverlayOptions();
			end
		end

		tGroups = { };
		tSlots = { };
		tSpacing = (tGroupLayout or sEmpty)["spacing"] or 2;
		tMaxCols = tContainerLayout["maxColumns"] or 5;
		tGrowthDir = VUHDO_AURA_GROWTH_OFFSETS[anAnchorConfig["growthDir"]] or VUHDO_AURA_GROWTH_OFFSETS["RIGHT"];
		tWrapDir = VUHDO_AURA_GROWTH_OFFSETS[anAnchorConfig["wrapDir"]] or VUHDO_AURA_GROWTH_OFFSETS["DOWN"];

		if tType ~= VUHDO_AURA_GROUP_TYPE_LIST then
			if tGroup["resolvedFilter"] or tGroup["filter"] then
				if tCandidateBranches then
					for tBranchIdx = 1, #tCandidateBranches do
						tBranchCandidate = tCandidateBranches[tBranchIdx];
						tGroupKey = tBranchIdx == 1 and "aura" or ("aura" .. tBranchIdx);

						tGroupTemplate = {
							["key"] = tGroupKey,
							["filterString"] = (tBranchFilterStrings and tBranchFilterStrings[tBranchIdx]) or tFilterString,
							["candidateFilters"] = tBranchCandidate,
							["isHarmful"] = tGroup["isHarmful"] == true,
							["maxFrameCount"] = tMaxFrameCount,
							["sortMethod"] = tSortMethod,
							["sortDir"] = tSortDir,
							["templateName"] = tTemplateName,
							["layout"] = {
								["elementWidth"] = tPixelWidth,
								["elementHeight"] = tPixelHeight,
								["elementSpacing"] = tSpacing,
								["lineSpacing"] = tSpacing,
								["layoutIndex"] = tBranchIdx,
							},
							["buttonSetup"] = tAnchorButtonSetup,
						};

						VUHDO_applyAuraGroupScopeFlags(tGroupTemplate, tGroup);

						tinsert(tGroups, tGroupTemplate);
					end

					if tContainerLayout["maxFlowRows"] and #tGroups > 1 then
						VUHDO_applyAnchorClipLayout(tContainerLayout, sEmpty, tPixelWidth, tPixelHeight, tSpacing, tMaxFrameCount, tGroups);
					end
				end
			end
		elseif tGroup then
			if VUHDO_isListCollapseEligible(tGroup, tUseFixedSlots, tIsFixedLayout) then
				tGroups = VUHDO_buildListAnchorEntryGroups(tGroup, anAnchorConfig, tPixelWidth, tPixelHeight, tSpacing, tTemplateName, tAnchorButtonSetup, tIsBar, tMaxFrameCount, tSortMethod, tSortDir);

				VUHDO_applyAnchorClipLayout(tContainerLayout, tGroup, tPixelWidth, tPixelHeight, tSpacing, tMaxFrameCount, tGroups);
			else
				tSlots = VUHDO_buildListAnchorSlots(tGroup, anAnchorConfig, tPixelWidth, tPixelHeight, tSpacing, tMaxCols, tMaxFrameCount, tTemplateName, tAnchorButtonSetup, tIsBar, tGrowthDir, tWrapDir, tIsFixedLayout, tFixedRadioValue, tHealthBarWidthPx, tHealthBarHeightPx);
			end
		end

		if #tGroups == 0 and #tSlots == 0 then
			return nil;
		end

		tCachedTemplate = {
			["anchor"] = tIsFixedLayout and {
				["mode"] = "healthBarCover",
				["frameLevelOffset"] = 10,
				["offsetX"] = tStaticOffsetX + tOffsetX,
				["offsetY"] = tStaticOffsetY + tOffsetY,
			} or {
				["mode"] = "anchorpos",
				["frameLevelOffset"] = 10,
				["clip"] = tContainerLayout["clip"],
				["points"] = {
					{
						["point"] = tAnchorPoint,
						["relativePoint"] = tRelativePoint,
						["relFrame"] = tContainerLayout["relFrame"],
						["x"] = tStaticOffsetX + tOffsetX,
						["y"] = tStaticOffsetY + tOffsetY,
					},
				},
			},
			["containerLayout"] = tContainerLayout,
			["groups"] = tGroups,
			["slots"] = tSlots,
			["rangeFade"] = VUHDO_resolveAuraTriState(anAnchorConfig["rangeFade"], "rangeFade"),
		};

		VUHDO_finalizeCachedAuraContainerTemplate(tCachedTemplate);

		tCachedTemplate["extraWindowTemplates"] = VUHDO_buildAnchorExtraWindowTemplates(tCachedTemplate, tContainerLayout["windowClips"]);

		if tPanelNum then
			if not VUHDO_AURA_CONTAINER_TEMPLATE_CACHE[tPanelNum] then
				VUHDO_AURA_CONTAINER_TEMPLATE_CACHE[tPanelNum] = { };
			end

			VUHDO_AURA_CONTAINER_TEMPLATE_CACHE[tPanelNum][anAnchorIndex] = {
				["version"] = VUHDO_AURA_CONTAINER_TEMPLATE_CACHE_VERSION,
				["template"] = tCachedTemplate,
				["instanceTemplate"] = VUHDO_buildAnchorInstanceTemplate(tCachedTemplate, aButton, tPanelNum, anAnchorIndex),
			};
		end

		return VUHDO_buildAnchorInstanceTemplate(tCachedTemplate, aButton, tPanelNum, anAnchorIndex);

	end
end



--
local tResolvedProcessedType;
function VUHDO_resolveProcessedAuraType(aTypeName)

	if not aTypeName then
		return nil;
	end

	tResolvedProcessedType = AuraUtil.AuraUpdateChangedType[aTypeName];

	if not tResolvedProcessedType or tResolvedProcessedType == AuraUtil.AuraUpdateChangedType.None then
		return nil;
	end

	return tResolvedProcessedType;

end



do
	--
	local tCopy;
	function VUHDO_copyCandidateFilterTable(aSource)

		if not aSource then
			return nil;
		end

		tCopy = { };

		for tKey, tValue in pairs(aSource) do
			tCopy[tKey] = tValue;
		end

		return tCopy;

	end



	--
	local tType;
	local tCandidate;
	local tSpellIds;
	local tExcludeIds;
	local tCandidateBooleans;
	local tBoolKey;
	local tResolvedBool;
	local tMaxDuration;
	local tExcludeDispel;
	local function VUHDO_buildGroupCandidateFilterBase(aGroup, anAnchorConfig)

		if not aGroup then
			return nil;
		end

		tCandidate = nil;
		tType = aGroup["type"] or VUHDO_AURA_GROUP_TYPE_FILTER;

		if tType == VUHDO_AURA_GROUP_TYPE_LIST and aGroup["entries"] then
			tSpellIds = nil;

			for _, tEntry in ipairs(aGroup["entries"]) do
				if tEntry["entryType"] == VUHDO_AURA_LIST_ENTRY_SPELL then
					tSpellIds = tSpellIds or { };

					VUHDO_addResolvedAuraContainerSpellIds(tSpellIds, VUHDO_getAuraListEntryMatchValue(tEntry));
				end
			end

			if tSpellIds and next(tSpellIds) then
				tCandidate = tCandidate or { };

				tCandidate["includeSpellIDs"] = tSpellIds;
			end
		end

		tExcludeIds = VUHDO_resolveGroupExcludeSpellIDs(aGroup);

		if tExcludeIds then
			tCandidate = tCandidate or { };

			tCandidate["excludeSpellIDs"] = tExcludeIds;
		end

		tCandidateBooleans = aGroup["candidateBooleans"];

		if tCandidateBooleans then
			for tCnt = 1, #VUHDO_AURA_CONDITION_BOOLEAN_KEYS do
				tBoolKey = VUHDO_AURA_CONDITION_BOOLEAN_KEYS[tCnt];
				tResolvedBool = VUHDO_getTriStateBool(tCandidateBooleans, tBoolKey, nil);

				if tResolvedBool ~= nil then
					tCandidate = tCandidate or { };

					tCandidate[tBoolKey] = tResolvedBool;
				end
			end
		end

		if aGroup["processedAuraType"] then
			tResolvedProcessedType = VUHDO_resolveProcessedAuraType(aGroup["processedAuraType"]);

			if tResolvedProcessedType then
				tCandidate = tCandidate or { };

				tCandidate["processedAuraType"] = tResolvedProcessedType;
			end
		end

		tMaxDuration = aGroup["maxDurationSeconds"];

		if tMaxDuration ~= nil then
			tCandidate = tCandidate or { };

			if tMaxDuration <= 0 then
				tCandidate["maxDuration"] = math.huge;
			else
				tCandidate["maxDuration"] = tMaxDuration;
			end
		elseif aGroup["hasDuration"] then
			tCandidate = tCandidate or { };

			tCandidate["maxDuration"] = math.huge;
		end

		tExcludeDispel = aGroup["excludeDispelTypes"];

		if tExcludeDispel and next(tExcludeDispel) then
			tCandidate = tCandidate or { };

			tCandidate["excludeDispelTypes"] = tExcludeDispel;
		end

		return tCandidate;

	end



	--
	local tMatchAnyShows;
	local tDroppedKeys;
	local tDroppedTokens;
	local tBranchFilterStrings;
	local tCandidate;
	local tMatchAnyBooleans;
	local tMatchAnyFilters;
	local tBoolKey;
	local tBranches;
	local tBranch;
	local tMaxBranches;
	local tBaseFilterString;
	local tShowEntry;
	local tTokenKey;
	function VUHDO_buildAuraGroupCandidateBranches(aGroup, anAnchorConfig)

		tMatchAnyShows = { };
		tDroppedKeys = { };
		tDroppedTokens = { };
		tBranchFilterStrings = { };

		tCandidate = VUHDO_buildGroupCandidateFilterBase(aGroup, anAnchorConfig);
		tBaseFilterString = VUHDO_buildAuraGroupNativeFilterString(aGroup);

		tMatchAnyBooleans = aGroup and aGroup["matchAnyBooleans"];
		tMatchAnyFilters = aGroup and aGroup["matchAnyFilters"];

		if tMatchAnyBooleans then
			for tCnt = 1, #VUHDO_AURA_CONDITION_BOOLEAN_KEYS do
				tBoolKey = VUHDO_AURA_CONDITION_BOOLEAN_KEYS[tCnt];

				if tMatchAnyBooleans[tBoolKey] == 1 then
					tShowEntry = {
						["entryType"] = VUHDO_AURA_MATCH_ANY_ENTRY_BOOLEAN,
						["value"] = tBoolKey,
					};

					tinsert(tMatchAnyShows, tShowEntry);
				end
			end
		end

		if tMatchAnyFilters then
			for tFilterTokenCnt = 1, #VUHDO_AURA_MATCH_ANY_FILTER_TOKEN_ORDER do
				tTokenKey = VUHDO_AURA_MATCH_ANY_FILTER_TOKEN_ORDER[tFilterTokenCnt];

				if tMatchAnyFilters[tTokenKey] == 1 then
					tShowEntry = {
						["entryType"] = VUHDO_AURA_MATCH_ANY_ENTRY_FILTER_TOKEN,
						["value"] = tTokenKey,
					};

					tinsert(tMatchAnyShows, tShowEntry);
				end
			end
		end

		tBranches = { };

		if #tMatchAnyShows <= 1 then
			tBranch = VUHDO_copyCandidateFilterTable(tCandidate);

			if tMatchAnyShows[1] then
				tShowEntry = tMatchAnyShows[1];

				if tShowEntry["entryType"] == VUHDO_AURA_MATCH_ANY_ENTRY_BOOLEAN then
					tBranch = tBranch or { };

					tBranch[tShowEntry["value"]] = true;
				end
			end

			tBranch = VUHDO_applyMatchAnyBranchCandidateDispelTypes(aGroup, tBranch, tMatchAnyShows, 1);
			tBranch = VUHDO_applyGroupCandidateDispelTypes(aGroup, tBranch);

			tinsert(tBranches, tBranch or { });
			tinsert(tBranchFilterStrings, VUHDO_buildAuraGroupBranchFilterString(tBaseFilterString, tMatchAnyShows, 1));

			return tBranches, tDroppedKeys, tBranchFilterStrings, tDroppedTokens;
		end

		tMaxBranches = VUHDO_AURA_MAX_MATCH_ANY;

		for tBranchCnt = tMaxBranches + 1, #tMatchAnyShows do
			tShowEntry = tMatchAnyShows[tBranchCnt];

			if tShowEntry["entryType"] == VUHDO_AURA_MATCH_ANY_ENTRY_BOOLEAN then
				tinsert(tDroppedKeys, tShowEntry["value"]);
			else
				tinsert(tDroppedTokens, tShowEntry["value"]);
			end
		end

		for tBranchCnt = 1, tMaxBranches do
			if tBranchCnt > #tMatchAnyShows then
				break;
			end

			tShowEntry = tMatchAnyShows[tBranchCnt];
			tBranch = VUHDO_copyCandidateFilterTable(tCandidate) or { };

			if tShowEntry["entryType"] == VUHDO_AURA_MATCH_ANY_ENTRY_BOOLEAN then
				tBranch[tShowEntry["value"]] = true;

				for tNegCnt = 1, tBranchCnt - 1 do
					if tMatchAnyShows[tNegCnt]["entryType"] == VUHDO_AURA_MATCH_ANY_ENTRY_BOOLEAN then
						tBranch[tMatchAnyShows[tNegCnt]["value"]] = false;
					end
				end
			else
				for tNegCnt = 1, tBranchCnt - 1 do
					if tMatchAnyShows[tNegCnt]["entryType"] == VUHDO_AURA_MATCH_ANY_ENTRY_BOOLEAN then
						tBranch[tMatchAnyShows[tNegCnt]["value"]] = false;
					end
				end
			end

			tBranch = VUHDO_applyMatchAnyBranchCandidateDispelTypes(aGroup, tBranch, tMatchAnyShows, tBranchCnt);

			tinsert(tBranches, VUHDO_applyGroupCandidateDispelTypes(aGroup, tBranch));
			tinsert(tBranchFilterStrings, VUHDO_buildAuraGroupBranchFilterString(tBaseFilterString, tMatchAnyShows, tBranchCnt));
		end

		return tBranches, tDroppedKeys, tBranchFilterStrings, tDroppedTokens;

	end



	--
	local tBranches;
	function VUHDO_resolveGroupCandidateFilters(aGroup, anAnchorConfig)

		tBranches = VUHDO_buildAuraGroupCandidateBranches(aGroup, anAnchorConfig);

		if not tBranches or #tBranches == 0 then
			return nil;
		end

		return tBranches[1];

	end
end



--
local tSortRule;
local tSortDir;
function VUHDO_resolveAnchorSort(anAnchorConfig)

	if not anAnchorConfig then
		return AuraContainerSortMethod.Default, AuraContainerSortDirection.Normal;
	end

	tSortRule = anAnchorConfig["sortRule"] or 0;
	tSortDir = anAnchorConfig["sortDir"] or 0;

	return sSortRuleToMethod[tSortRule] or AuraContainerSortMethod.Default, tSortDir == 1 and AuraContainerSortDirection.Reverse or AuraContainerSortDirection.Normal;

end



--
local tFixedAnchorGroup;
local function VUHDO_isFixedAnchorLayoutSupported(anAnchorConfig)

	tFixedAnchorGroup = VUHDO_getAuraGroup(anAnchorConfig["groupId"]);

	if not tFixedAnchorGroup then
		return false;
	end

	return VUHDO_AURA_GROUP_TYPE_LIST == tFixedAnchorGroup["type"];

end



--
local tContainerLayout;
local tGroupLayout;
local tGrowthDir;
local tWrapDir;
local tRadioValue;
local tPos;
local tPosition;
local tMaxCols;
function VUHDO_resolveAnchorLayout(anAnchorConfig)

	if not anAnchorConfig then
		return nil, nil;
	end

	tRadioValue = anAnchorConfig["radioValue"];

	if tRadioValue and tRadioValue <= 17 then
		tPos = VUHDO_AURA_RADIOVALUE_POSITIONS and VUHDO_AURA_RADIOVALUE_POSITIONS[tRadioValue];

		tGrowthDir = anAnchorConfig["growthDir"] or "RIGHT";
		tWrapDir = anAnchorConfig["wrapDir"] or "DOWN";
		tMaxCols = anAnchorConfig["maxColumns"] or 5;

		tLayoutAxis, tHorizontalDir, tVerticalDir = VUHDO_resolveAnchorFlowDirections(tGrowthDir, tWrapDir, tMaxCols);

		if tPos then
			tContainerLayout = {
				["anchorPoint"] = tPos["anchor"],
				["relativePoint"] = tPos["relPoint"],
				["relFrame"] = tPos["relFrame"],
				["staticOffsetX"] = tPos["xOffset"] or 0,
				["staticOffsetY"] = tPos["yOffset"] or 0,
				["layoutAxis"] = tLayoutAxis,
				["horizontalDir"] = tHorizontalDir,
				["verticalDir"] = tVerticalDir,
				["maxColumns"] = tMaxCols,
				["maxRows"] = anAnchorConfig["maxRows"] or 1,
				["spacing"] = anAnchorConfig["spacing"] or 2,
			};
		else
			tContainerLayout = {
				["anchorPoint"] = "TOPRIGHT",
				["relativePoint"] = "TOPRIGHT",
				["relFrame"] = "Button",
				["staticOffsetX"] = 0,
				["staticOffsetY"] = 0,
				["layoutAxis"] = tLayoutAxis,
				["horizontalDir"] = tHorizontalDir,
				["verticalDir"] = tVerticalDir,
				["maxColumns"] = tMaxCols,
				["maxRows"] = anAnchorConfig["maxRows"] or 1,
				["spacing"] = anAnchorConfig["spacing"] or 2,
			};
		end
	elseif tRadioValue and (30 == tRadioValue or 31 == tRadioValue) and VUHDO_isFixedAnchorLayoutSupported(anAnchorConfig) then
		tContainerLayout = {
			["isFixedLayout"] = true,
			["fixedRadioValue"] = tRadioValue,
			["relFrame"] = "HealthBar",
			["maxColumns"] = anAnchorConfig["maxColumns"] or 5,
			["maxRows"] = anAnchorConfig["maxRows"] or 1,
			["spacing"] = anAnchorConfig["spacing"] or 2,
		};
	else
		tGrowthDir = anAnchorConfig["growthDir"] or "LEFT";
		tWrapDir = anAnchorConfig["wrapDir"] or "DOWN";
		tPosition = anAnchorConfig["position"] or "TOPRIGHT";
		tMaxCols = anAnchorConfig["maxColumns"] or 5;

		tLayoutAxis, tHorizontalDir, tVerticalDir = VUHDO_resolveAnchorFlowDirections(tGrowthDir, tWrapDir, tMaxCols);

		tContainerLayout = {
			["anchorPoint"] = tPosition,
			["relativePoint"] = tPosition,
			["relFrame"] = "Button",
			["staticOffsetX"] = 0,
			["staticOffsetY"] = 0,
			["layoutAxis"] = tLayoutAxis,
			["horizontalDir"] = tHorizontalDir,
			["verticalDir"] = tVerticalDir,
			["maxColumns"] = tMaxCols,
			["maxRows"] = anAnchorConfig["maxRows"] or 1,
			["spacing"] = anAnchorConfig["spacing"] or 2,
		};
	end

	tGroupLayout = {
		["spacing"] = anAnchorConfig["spacing"] or 2,
	};

	return tContainerLayout, tGroupLayout;

end



--
local tDurationMode;
local tTimerThreshold;
local tEntryDurationMode;
local tEntryTimerThreshold;
function VUHDO_resolveGroupTimerSettings(aGroup)

	if not aGroup or (aGroup["type"] or VUHDO_AURA_GROUP_TYPE_FILTER) ~= VUHDO_AURA_GROUP_TYPE_LIST then
		return VUHDO_SPELL_DURATION_MODE_THRESHOLD, 9.99;
	end

	tDurationMode = nil;
	tTimerThreshold = nil;

	for _, tEntry in ipairs(aGroup["entries"] or sEmpty) do
		if tEntry["entryType"] == VUHDO_AURA_LIST_ENTRY_SPELL then
			tEntryDurationMode = tEntry["durationMode"];
			tEntryTimerThreshold = tEntry["timerThreshold"];

			if tDurationMode == nil then
				tDurationMode = tEntryDurationMode;
				tTimerThreshold = tEntryTimerThreshold;
			elseif tDurationMode ~= tEntryDurationMode or tTimerThreshold ~= tEntryTimerThreshold then
				return VUHDO_SPELL_DURATION_MODE_THRESHOLD, 9.99;
			end
		end
	end

	return tDurationMode or VUHDO_SPELL_DURATION_MODE_THRESHOLD, tTimerThreshold or 9.99;

end