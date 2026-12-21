local _;

local pairs = pairs;
local ipairs = ipairs;
local next = next;
local select = select;
local type = type;
local unpack = unpack;
local tostring = tostring;
local format = string.format;
local strrep = string.rep;
local strsub = string.sub;
local strupper = string.upper;
local gsub = string.gsub;
local tinsert = table.insert;
local tconcat = table.concat;
local tsort = table.sort;
local twipe = table.wipe;

local InCombatLockdown = InCombatLockdown;
local issecretvalue = issecretvalue;
local UnitExists = UnitExists;
local UnitCanAssist = UnitCanAssist;
local UnitCanAttack = UnitCanAttack;
local UnitIsPlayerControlledOrGroupMember = UnitIsPlayerControlledOrGroupMember;

local VUHDO_AURA_DIAG_COLOR_SECTION = "|cffFFA500";
local VUHDO_AURA_DIAG_COLOR_ITEM = "|cffB0E0E6";
local VUHDO_AURA_DIAG_COLOR_FIELD = "|cff98FB98";

local sEmpty = { };

local sAuraDiagVerbose = false;
local sAuraDiagIndicator = nil;
local sAuraDiagUnit = nil;
local sAuraDiagCanApplyHelpfulIdentity = false;
local sAuraDiagCanApplyHarmfulIdentity = false;
local sAuraDiagAuraFilterRestricted = false;
local sAuraDiagDisconnected = false;
local sAuraDiagSectionTitle = "";
local sAuraDiagParentLabel = "";
local sAuraDiagHasResolvedSecret = false;



--
function VUHDO_auraDiagFormatValue(aValue)

	if aValue == nil then
		return nil;
	end

	if issecretvalue(aValue) then
		return { ["format"] = type(aValue) == "number" and "%.3g" or "%s", ["valueCount"] = 1, aValue };
	end

	if aValue == true then
		return "yes";
	end

	if aValue == false then
		return "no";
	end

	if type(aValue) == "number" and aValue % 1 ~= 0 then
		return format("%.3g", aValue);
	end

	return tostring(aValue);

end



--
function VUHDO_auraDiagDefaultToUnset(aValue)

	if aValue == nil then
		return "unset";
	end

	return aValue;

end



--
function VUHDO_auraDiagGetIdentityGateName(aGate)

	if aGate == nil then
		return nil;
	end

	if aGate == VUHDO_AURA_IDENTITY_GATE_HELPFUL then
		return "helpful";
	end

	if aGate == VUHDO_AURA_IDENTITY_GATE_HARMFUL then
		return "harmful";
	end

	return tostring(aGate);

end



--
function VUHDO_auraDiagEmitHeader(aTitle)

	sAuraDiagSectionTitle = "";
	sAuraDiagParentLabel = "";

	VUHDO_MsgC(format("|cffFFD100--- %s ---|r", aTitle));

	return;

end



--
function VUHDO_auraDiagEmitSection(aTitle)

	sAuraDiagSectionTitle = aTitle;
	sAuraDiagParentLabel = "";

	VUHDO_MsgC(format("%s** %s:|r", VUHDO_AURA_DIAG_COLOR_SECTION, aTitle));

	return;

end



do
	--
	local function VUHDO_auraDiagBuildItemName(aLabel)

		if aLabel == nil then
			return "";
		end

		if sAuraDiagParentLabel ~= "" and aLabel ~= sAuraDiagParentLabel then
			return format("%s > %s", sAuraDiagParentLabel, aLabel);
		end

		return aLabel;

	end



	--
	function VUHDO_auraDiagResolveText(aFormattedValue, aLabel, aPairLabel)

		if type(aFormattedValue) ~= "table" then
			return aFormattedValue;
		end

		sAuraDiagHasResolvedSecret = true;

		return VUHDO_registerDebugOutputSecret(sAuraDiagSectionTitle, VUHDO_auraDiagBuildItemName(aLabel), aPairLabel or "", aFormattedValue["format"], unpack(aFormattedValue, 1, aFormattedValue["valueCount"]));

	end



	--
	local tParts = { };
	local tPairLabel;
	local tPairValue;
	local tPairText;
	local tFlagPrefix;
	local tFlagName;
	local tLinePrefix;
	function VUHDO_auraDiagEmitItem(aDepth, aLabel, ...)

		if aDepth == 1 then
			sAuraDiagParentLabel = aLabel or "";
		end

		twipe(tParts);

		for tIdx = 1, select("#", ...), 2 do
			tPairLabel = select(tIdx, ...);
			tPairValue = select(tIdx + 1, ...);

			if tPairLabel then
				tFlagPrefix = strsub(tPairLabel, 1, 1);

				if tFlagPrefix == "!" or tFlagPrefix == "+" then
					tFlagName = strsub(tPairLabel, 2);

					if issecretvalue(tPairValue) then
						tinsert(tParts, format("%s%s:|r %s", VUHDO_AURA_DIAG_COLOR_FIELD, tFlagName, VUHDO_registerDebugOutputSecret(sAuraDiagSectionTitle, VUHDO_auraDiagBuildItemName(aLabel), tFlagName, "%s", tPairValue)));
					elseif tFlagPrefix == "+" then
						if tPairValue then
							tinsert(tParts, format("%s%s|r", VUHDO_AURA_DIAG_COLOR_FIELD, tFlagName));
						end
					elseif tPairValue ~= nil then
						tinsert(tParts, format("%s%s:|r %s", VUHDO_AURA_DIAG_COLOR_FIELD, tFlagName, tPairValue and "yes" or "no"));
					end
				else
					if type(tPairValue) == "table" then
						tPairText = tPairValue;
					else
						tPairText = VUHDO_auraDiagFormatValue(tPairValue);
					end

					tPairText = VUHDO_auraDiagResolveText(tPairText, aLabel, tPairLabel);

					if tPairText ~= nil then
						if tPairLabel == "" then
							tinsert(tParts, tPairText);
						else
							tinsert(tParts, format("%s%s:|r %s", VUHDO_AURA_DIAG_COLOR_FIELD, tPairLabel, tPairText));
						end
					end
				end
			end
		end

		tLinePrefix = strrep("  ", aDepth) .. (aDepth >= 2 and "- " or "");

		if aLabel and aLabel ~= "" then
			if #tParts > 0 then
				VUHDO_MsgC(format("%s%s%s:|r %s", tLinePrefix, VUHDO_AURA_DIAG_COLOR_ITEM, VUHDO_escapeAuraDiagFilterString(aLabel), tconcat(tParts, ", ")));
			else
				VUHDO_MsgC(format("%s%s%s|r", tLinePrefix, VUHDO_AURA_DIAG_COLOR_ITEM, VUHDO_escapeAuraDiagFilterString(aLabel)));
			end
		elseif #tParts > 0 then
			VUHDO_MsgC(format("%s%s", tLinePrefix, tconcat(tParts, ", ")));
		end

		return;

	end
end



--
function VUHDO_auraDiagCompactRgba(aR, aG, aB, aA)

	if aR == nil and aG == nil and aB == nil and aA == nil then
		return nil;
	end

	if issecretvalue(aR) or issecretvalue(aG) or issecretvalue(aB) or issecretvalue(aA) then
		if aR == nil then
			aR = 0;
		end

		if aG == nil then
			aG = 0;
		end

		if aB == nil then
			aB = 0;
		end

		if aA == nil then
			aA = 1;
		end

		return { ["format"] = "%.3g/%.3g/%.3g/%.3g", ["valueCount"] = 4, aR, aG, aB, aA };
	end

	return format("%.3g/%.3g/%.3g/%.3g", aR or 0, aG or 0, aB or 0, aA or 1);

end



--
function VUHDO_auraDiagCompactColorTable(aColor)

	if not aColor then
		return nil;
	end

	return VUHDO_auraDiagCompactRgba(aColor["R"], aColor["G"], aColor["B"], aColor["O"]);

end



--
function VUHDO_auraDiagIsObjectReadable(anObject)

	return anObject ~= nil and anObject:CanBeAccessedInContext();

end



do
	--
	local tR;
	local tG;
	local tB;
	local tA;
	function VUHDO_auraDiagCompactTextureRgba(aTexture)

		if not aTexture then
			return nil;
		end

		if not VUHDO_auraDiagIsObjectReadable(aTexture) then
			return "unreadable";
		end

		tR, tG, tB, tA = aTexture:GetVertexColor();

		return VUHDO_auraDiagCompactRgba(tR, tG, tB, tA);

	end
end



--
function VUHDO_auraDiagCompactSize(aWidth, aHeight)

	if aWidth == nil and aHeight == nil then
		return nil;
	end

	if issecretvalue(aWidth) or issecretvalue(aHeight) then
		if aWidth == nil then
			aWidth = 0;
		end

		if aHeight == nil then
			aHeight = 0;
		end

		return { ["format"] = "%.3gx%.3g", ["valueCount"] = 2, aWidth, aHeight };
	end

	return format("%.3gx%.3g", aWidth or 0, aHeight or 0);

end



--
function VUHDO_escapeAuraDiagFilterString(aFilterString)

	if not aFilterString then
		return aFilterString;
	end

	return (gsub(aFilterString, "|", "||"));

end



do
	--
	local tCandidateSpellIds;
	local tCandidateSpellIdList;
	local tCandidateDispelTypes;
	local tCandidateDispelTypeList;
	local tSpellIdSummary;
	function VUHDO_auraDiagFormatCandidateSummary(aCandidateFilters, aGroupButtonSetup)

		if aGroupButtonSetup and (aGroupButtonSetup["dispelFill"] or aGroupButtonSetup["dispelIcon"]) then
			return "dispel (automatic)", nil;
		end

		if not aCandidateFilters then
			return "none", nil;
		end

		tCandidateSpellIds = aCandidateFilters["includeSpellIDs"];

		if tCandidateSpellIds then
			tCandidateSpellIdList = { };

			for tSpellId, _ in pairs(tCandidateSpellIds) do
				tinsert(tCandidateSpellIdList, tSpellId);
			end

			tsort(tCandidateSpellIdList);

			if #tCandidateSpellIdList <= 5 then
				tSpellIdSummary = { };

				for tCnt = 1, #tCandidateSpellIdList do
					tinsert(tSpellIdSummary, tostring(tCandidateSpellIdList[tCnt]));
				end

				return format("spells %s", tconcat(tSpellIdSummary, ",")), #tCandidateSpellIdList;
			end

			return format("%d spells", #tCandidateSpellIdList), #tCandidateSpellIdList;
		end

		tCandidateDispelTypes = aCandidateFilters["includeDispelTypes"];

		if tCandidateDispelTypes then
			tCandidateDispelTypeList = { };

			for tDispelType, _ in pairs(tCandidateDispelTypes) do
				tinsert(tCandidateDispelTypeList, tDispelType);
			end

			tsort(tCandidateDispelTypeList);

			return format("dispel types %s", tconcat(tCandidateDispelTypeList, ",")), nil;
		end

		return "none", nil;

	end



	--
	local tBranchSummaryParts;
	local tBranchCandidateSummary;
	local tBranchFilterString;
	local tBranchFilterStrings;
	local tDroppedKeyList;
	local tDroppedTokenList;
	local tDroppedSummary;
	local tCandidateBranches;
	function VUHDO_auraDiagFormatCandidateBranchSummary(aResolvedFilters)

		if not aResolvedFilters then
			return "none", 0, nil;
		end

		tCandidateBranches = aResolvedFilters["candidateBranches"];
		tBranchFilterStrings = aResolvedFilters["candidateBranchFilterStrings"];

		if not tCandidateBranches or #tCandidateBranches == 0 then
			tBranchCandidateSummary = VUHDO_auraDiagFormatCandidateSummary(aResolvedFilters["candidateFilters"], nil);
			tBranchFilterString = aResolvedFilters["filterString"] or "none";

			return format("%s, filter %s", tBranchCandidateSummary, tBranchFilterString), 1, nil;
		end

		tBranchSummaryParts = { };
		tDroppedKeyList = aResolvedFilters["candidateBranchDroppedKeys"];
		tDroppedTokenList = aResolvedFilters["candidateBranchDroppedTokens"];

		for tBranchCnt = 1, #tCandidateBranches do
			tBranchCandidateSummary = VUHDO_auraDiagFormatCandidateSummary(tCandidateBranches[tBranchCnt], nil);
			tBranchFilterString = (tBranchFilterStrings and tBranchFilterStrings[tBranchCnt]) or aResolvedFilters["filterString"] or "none";

			tinsert(tBranchSummaryParts, format("(%d) %s, filter %s", tBranchCnt, tBranchCandidateSummary, tBranchFilterString));
		end

		tDroppedSummary = nil;

		if tDroppedKeyList and #tDroppedKeyList > 0 then
			tDroppedSummary = format("keys %s", tconcat(tDroppedKeyList, ","));
		end

		if tDroppedTokenList and #tDroppedTokenList > 0 then
			if tDroppedSummary then
				tDroppedSummary = format("%s; tokens %s", tDroppedSummary, tconcat(tDroppedTokenList, ","));
			else
				tDroppedSummary = format("tokens %s", tconcat(tDroppedTokenList, ","));
			end
		end

		return tconcat(tBranchSummaryParts, "; "), #tCandidateBranches, tDroppedSummary;

	end
end



--
function VUHDO_auraDiagMatchesIndicator(aIndicatorKey)

	if not sAuraDiagIndicator or sAuraDiagIndicator == "" then
		return true;
	end

	return strupper(aIndicatorKey) == strupper(sAuraDiagIndicator);

end



do
	--
	local tMixedPriorityCutoffs;
	local tSlotTemplateRefs;
	local tSlotKeys;
	local tEngineSlotCnt;
	local tTemplateRef;
	local tRecordedKey;
	local tSlotTemplate;
	local tShouldSuppress;
	local tCanAttack;
	local tShouldShowSlot;
	local tMixedEntryIndex;
	local tMixedItemIndex;
	local tPriorityCutoff;
	local tIsPrioritySuppressed;
	local tCandidateFilters;
	local tTemplateKey;
	local tSlotFrames;
	local tSlotFrame;
	local tHasFrame;
	local tAppliedCandidateSuppress;
	local tStaticSlots;
	local tStaticSlotIndex;
	local tStaticEntryIndex;
	local tStaticItemIndex;
	local tStaticFrame;
	local tStaticAlpha;
	local tStaticShown;
	local tListSlots;
	local tListSlotData;
	local tPanelNum;
	local tKeyDriftText;
	function VUHDO_dumpAuraContainerSlotDiagnostics(aButtonName, anAnchorIndex, aContainerData, aSlots, aUnit)

		tMixedPriorityCutoffs = aContainerData["mixedPriorityCutoffs"];

		if tMixedPriorityCutoffs and next(tMixedPriorityCutoffs) then
			for tCutoffEntryIndex, tCutoffItemIndex in pairs(tMixedPriorityCutoffs) do
				VUHDO_auraDiagEmitItem(2, "Mixed priority cutoff",
					"entry", tCutoffEntryIndex,
					"item", tCutoffItemIndex);
			end
		end

		tSlotTemplateRefs = aContainerData["slotTemplateRefs"];
		tSlotKeys = aContainerData["slotKeys"];
		tSlotFrames = aContainerData["slotFrames"];

		if tSlotTemplateRefs and aSlots then
			tEngineSlotCnt = 0;

			for _, tSlot in ipairs(aSlots) do
				if tSlot and not tSlot["isStaticBouquetSlot"] then
					tEngineSlotCnt = tEngineSlotCnt + 1;
					tTemplateRef = tSlotTemplateRefs[tEngineSlotCnt];
					tRecordedKey = tSlotKeys and tSlotKeys[tEngineSlotCnt];

					if tTemplateRef and tRecordedKey then
						tSlotTemplate = tTemplateRef["template"];
						tTemplateKey = tSlotTemplate and tSlotTemplate["key"];
						tShouldSuppress = VUHDO_isAuraDisplaySuppressed(tTemplateRef);
						tCanAttack = VUHDO_AURA_CONTAINER_GATE_STATE["canAttack"];
						tShouldShowSlot = not tShouldSuppress;

						if tSlotTemplate and tSlotTemplate["friendlyOnly"] and tCanAttack then
							tShouldShowSlot = false;
						end

						tMixedEntryIndex = tSlotTemplate and tSlotTemplate["mixedEntryIndex"];
						tMixedItemIndex = tSlotTemplate and tSlotTemplate["mixedItemIndex"];
						tPriorityCutoff = tMixedPriorityCutoffs and tMixedEntryIndex and tMixedPriorityCutoffs[tMixedEntryIndex];
						tIsPrioritySuppressed = tMixedItemIndex and tPriorityCutoff and tMixedItemIndex > tPriorityCutoff;

						if tIsPrioritySuppressed then
							tShouldShowSlot = false;
						end

						tSlotFrame = tSlotFrames and tRecordedKey and tSlotFrames[tRecordedKey];
						tHasFrame = tSlotFrame ~= nil;
						tAppliedCandidateSuppress = aContainerData["appliedSlotCandidateSuppress"] and aContainerData["appliedSlotCandidateSuppress"][tRecordedKey];
						tKeyDriftText = nil;

						if tTemplateKey and tTemplateKey ~= tRecordedKey then
							tKeyDriftText = format("engine %s vs template %s", tostring(tRecordedKey), tostring(tTemplateKey));
						end

						VUHDO_auraDiagEmitItem(2, format("Slot %d [%s]", tEngineSlotCnt, tostring(tRecordedKey)),
							"!hidden", not tShouldShowSlot,
							"!has frame", tHasFrame,
							"key drift", tKeyDriftText,
							"filter", VUHDO_escapeAuraDiagFilterString(tSlotTemplate and tSlotTemplate["filterString"]),
							"candidates", VUHDO_auraDiagFormatCandidateSummary(tSlotTemplate and tSlotTemplate["candidateFilters"], nil),
							"identity gate", VUHDO_auraDiagGetIdentityGateName(tTemplateRef["identityGate"]),
							"+compound filter", tTemplateRef["isCompoundFilterString"],
							"+suppressed", tShouldSuppress,
							"+slot suppressed", aContainerData["lastSlotSuppress"] and aContainerData["lastSlotSuppress"][tRecordedKey],
							"+candidate suppress applied", tAppliedCandidateSuppress,
							"mixed entry", tMixedEntryIndex,
							"mixed item", tMixedItemIndex,
							"priority cutoff", tPriorityCutoff,
							"+priority suppressed", tIsPrioritySuppressed);
					end
				end
			end
		elseif aSlots then
			for tSlotIndex, tSlot in ipairs(aSlots) do
				tCandidateFilters = tSlot["candidateFilters"];

				VUHDO_auraDiagEmitItem(2, format("Slot %d", tSlotIndex),
					"filter", VUHDO_escapeAuraDiagFilterString(tSlot["filterString"]),
					"candidates", VUHDO_auraDiagFormatCandidateSummary(tCandidateFilters, nil));
			end
		end

		tStaticSlots = aContainerData["staticSlots"];
		tPanelNum = aContainerData["panelNum"];

		if tStaticSlots and next(tStaticSlots) and tPanelNum and aUnit then
			tListSlots = VUHDO_UNIT_AURA_LIST_SLOTS[aUnit]
				and VUHDO_UNIT_AURA_LIST_SLOTS[aUnit][tPanelNum]
				and VUHDO_UNIT_AURA_LIST_SLOTS[aUnit][tPanelNum][anAnchorIndex];

			for tStaticSlotKey, tStaticSlot in pairs(tStaticSlots) do
				tStaticSlotIndex = tStaticSlot["slotIndex"];
				tStaticEntryIndex = tStaticSlot["entryIndex"];
				tStaticItemIndex = tStaticSlot["itemIndex"];
				tListSlotData = tListSlots and tStaticEntryIndex and tListSlots[tStaticEntryIndex];
				tStaticFrame = tStaticSlotIndex
					and VUHDO_AURA_FRAMES[aButtonName]
					and VUHDO_AURA_FRAMES[aButtonName][anAnchorIndex]
					and VUHDO_AURA_FRAMES[aButtonName][anAnchorIndex][tStaticSlotIndex];
				tStaticShown = nil;
				tStaticAlpha = nil;

				if tStaticFrame then
					tStaticShown = tStaticFrame:IsShown();
					tStaticAlpha = tStaticFrame:GetAlpha();
				end

				VUHDO_auraDiagEmitItem(2, format("Static slot [%s]", tostring(tStaticSlotKey)),
					"slot index", tStaticSlotIndex,
					"entry index", tStaticEntryIndex,
					"item index", tStaticItemIndex,
					"bouquet", tStaticSlot["bouquetName"] and format("\"%s\"", tStaticSlot["bouquetName"]) or nil,
					"+mixed bouquet item", tStaticSlot["isMixedBouquetItem"],
					"!list active", (tListSlotData and tListSlotData["isActive"]) and true or false,
					"!shown", tStaticShown,
					"alpha", tStaticAlpha);
			end
		end

		return;

	end
end



do
	--
	local tSignatureFields;
	local function VUHDO_auraDiagBuildFrameRunSignature(aFrameRunState)

		tSignatureFields = {
			aFrameRunState["shown"],
			aFrameRunState["size"],
			aFrameRunState["points"],
			aFrameRunState["color"],
			aFrameRunState["fillShown"],
			aFrameRunState["fillAlpha"],
			aFrameRunState["fillLayer"],
			aFrameRunState["maskPoints"],
			aFrameRunState["alpha"],
			aFrameRunState["hasSecret"] and tostring(aFrameRunState["index"]) or "",
		};

		return tconcat(tSignatureFields, "|");

	end



	--
	local function VUHDO_auraDiagSetFrameRunState(aFrameRunState, aText)

		aFrameRunState["shown"] = aText;
		aFrameRunState["size"] = aText;
		aFrameRunState["points"] = aText;
		aFrameRunState["color"] = aText;
		aFrameRunState["alpha"] = aText;
		aFrameRunState["fillShown"] = aText;
		aFrameRunState["fillAlpha"] = aText;
		aFrameRunState["fillLayer"] = aText;
		aFrameRunState["maskPoints"] = aText;

		return;

	end



	--
	local function VUHDO_auraDiagEmitFrameRunLine(aLabel, aFrameRunState)

		VUHDO_auraDiagEmitItem(3, aLabel,
			"shown", aFrameRunState["shown"],
			"size", aFrameRunState["size"],
			"points", aFrameRunState["points"],
			"colour", aFrameRunState["color"],
			"alpha", aFrameRunState["alpha"],
			"fill shown", aFrameRunState["fillShown"],
			"fill alpha", aFrameRunState["fillAlpha"],
			"fill layer", aFrameRunState["fillLayer"],
			"mask points", aFrameRunState["maskPoints"]);

		return;

	end



	--
	local tFrameRunStates;
	local tFrameRunState;
	local tFrameRunStart;
	local tFrameRunEnd;
	local tFrameRunSignature;
	local tNextFrameRunSignature;
	local tFrameRunRange;
	local tGroupFrameCount;
	local tAuraFrame;
	local tCanAccess;
	local tAuraFrameWidth;
	local tAuraFrameHeight;
	local tFillTexture;
	local tFillMask;
	local tIsFillReadable;
	local tIsMaskReadable;
	local tFillLayer;
	local tFillSublevel;
	local tFrameContext;
	function VUHDO_auraDiagEmitChainFrameRuns(aGroupIndex, aGroupKey, aContainer)

		tGroupFrameCount = aContainer:GetAuraGroupFrameCount(aGroupKey);

		if tGroupFrameCount <= 0 then
			return;
		end

		tFrameRunStates = { };

		for tGroupFrameIndex = 1, tGroupFrameCount do
			tAuraFrame = aContainer:GetAuraGroupFrame(aGroupKey, tGroupFrameIndex);
			tFrameRunState = { };
			tFrameContext = format("Group %d frame %d", aGroupIndex, tGroupFrameIndex);
			sAuraDiagHasResolvedSecret = false;

			if tAuraFrame then
				tCanAccess = tAuraFrame:CanBeAccessedInContext();

				if tCanAccess then
					tAuraFrameWidth, tAuraFrameHeight = tAuraFrame:GetSize();
					tFillTexture = tAuraFrame["FillTexture"];
					tFillMask = tAuraFrame["VuhDoFillMask"];
					tIsFillReadable = VUHDO_auraDiagIsObjectReadable(tFillTexture);
					tIsMaskReadable = VUHDO_auraDiagIsObjectReadable(tFillMask);

					tFrameRunState["shown"] = VUHDO_auraDiagResolveText(VUHDO_auraDiagFormatValue(tAuraFrame:IsShown()), tFrameContext, "shown") or "unknown";
					tFrameRunState["size"] = VUHDO_auraDiagResolveText(VUHDO_auraDiagCompactSize(tAuraFrameWidth, tAuraFrameHeight), tFrameContext, "size") or "unknown";
					tFrameRunState["points"] = VUHDO_auraDiagResolveText(VUHDO_auraDiagFormatValue(tAuraFrame:GetNumPoints()), tFrameContext, "points") or "unknown";
					tFrameRunState["color"] = VUHDO_auraDiagResolveText(VUHDO_auraDiagCompactTextureRgba(tFillTexture), tFrameContext, "colour") or "none";
					tFrameRunState["alpha"] = VUHDO_auraDiagResolveText(VUHDO_auraDiagFormatValue(tAuraFrame:GetAlpha()), tFrameContext, "alpha") or "unknown";

					if tIsFillReadable then
						tFillLayer, tFillSublevel = tFillTexture:GetDrawLayer();
						tFrameRunState["fillShown"] = VUHDO_auraDiagResolveText(VUHDO_auraDiagFormatValue(tFillTexture:IsShown()), tFrameContext, "fill shown") or "unknown";
						tFrameRunState["fillAlpha"] = VUHDO_auraDiagResolveText(VUHDO_auraDiagFormatValue(tFillTexture:GetAlpha()), tFrameContext, "fill alpha") or "unknown";
						tFrameRunState["fillLayer"] = format("%s/%s", VUHDO_auraDiagResolveText(VUHDO_auraDiagFormatValue(tFillLayer), tFrameContext, "fill layer") or "unknown", VUHDO_auraDiagResolveText(VUHDO_auraDiagFormatValue(tFillSublevel), tFrameContext, "fill sublevel") or "unknown");
					elseif tFillTexture then
						tFrameRunState["fillShown"] = "unreadable";
						tFrameRunState["fillAlpha"] = "unreadable";
						tFrameRunState["fillLayer"] = "unreadable";
					else
						tFrameRunState["fillShown"] = "none";
						tFrameRunState["fillAlpha"] = "none";
						tFrameRunState["fillLayer"] = "none";
					end

					if tIsMaskReadable then
						tFrameRunState["maskPoints"] = VUHDO_auraDiagResolveText(VUHDO_auraDiagFormatValue(tFillMask:GetNumPoints()), tFrameContext, "mask points") or "unknown";
					elseif tFillMask then
						tFrameRunState["maskPoints"] = "unreadable";
					else
						tFrameRunState["maskPoints"] = "none";
					end
				else
					VUHDO_auraDiagSetFrameRunState(tFrameRunState, "unreadable");
					tFrameRunState["color"] = "none";
				end
			else
				VUHDO_auraDiagSetFrameRunState(tFrameRunState, "missing");
			end

			tFrameRunState["hasSecret"] = sAuraDiagHasResolvedSecret;
			tFrameRunState["index"] = tGroupFrameIndex;
			tFrameRunStates[tGroupFrameIndex] = tFrameRunState;

			if sAuraDiagVerbose then
				VUHDO_auraDiagEmitFrameRunLine(format("Group %d frame %d", aGroupIndex, tGroupFrameIndex), tFrameRunState);

				if tAuraFrame and tCanAccess and tAuraFrame["ShadowBar"] then
					VUHDO_auraDiagEmitOverlayShadowBar(4, format("Group %d frame %d shadow bar", aGroupIndex, tGroupFrameIndex), tAuraFrame["ShadowBar"], nil);
				end
			end
		end

		if sAuraDiagVerbose then
			return;
		end

		tFrameRunStart = 1;
		tFrameRunState = tFrameRunStates[1];
		tFrameRunSignature = VUHDO_auraDiagBuildFrameRunSignature(tFrameRunState);

		for tGroupFrameIndex = 2, tGroupFrameCount + 1 do
			if tGroupFrameIndex <= tGroupFrameCount then
				tFrameRunState = tFrameRunStates[tGroupFrameIndex];
				tNextFrameRunSignature = VUHDO_auraDiagBuildFrameRunSignature(tFrameRunState);
			else
				tNextFrameRunSignature = nil;
			end

			if tNextFrameRunSignature ~= tFrameRunSignature then
				tFrameRunEnd = tGroupFrameIndex - 1;
				tFrameRunState = tFrameRunStates[tFrameRunStart];

				if tFrameRunStart == tFrameRunEnd then
					tFrameRunRange = format("frame %d", tFrameRunStart);
				else
					tFrameRunRange = format("frames %d-%d", tFrameRunStart, tFrameRunEnd);
				end

				VUHDO_auraDiagEmitFrameRunLine(format("Group %d %s", aGroupIndex, tFrameRunRange), tFrameRunState);

				tFrameRunStart = tGroupFrameIndex;
				tFrameRunSignature = tNextFrameRunSignature;
			end
		end

		return;

	end
end



do
	--
	local tGroupKeys;
	local tGroups;
	local tGroupKey;
	local tGroupButtonSetup;
	local tDispelBright;
	local tDispelOpacity;
	local tFillColorMap;
	local tBackingColorMap;
	local tMagicFillColor;
	local tMagicBackingColor;
	local tMagicFillRgba;
	local tMagicBackingRgba;
	local tChainBaselineFrame;
	local tChainBaselineTexture;
	local tChainBaselineMask;
	local tTargetBar;
	local tTargetTexture;
	local tTargetAlpha;
	local tContainer;
	local tContainerWidth;
	local tContainerHeight;
	local tLastSyncedGroupEnabled;
	local tLiveBarWidth;
	local tLiveBarHeight;
	local tGroupLayout;
	local tStaticColor;
	local tStoredBaselineColor;
	local tChainGroupMeta;
	local tChainGroupMetaEntry;
	local tButtonName;
	local tOverlayHostFrame;
	local tOverlayHostWidth;
	local tOverlayHostHeight;
	local tGroupFilterString;
	local tGroupCandidateFilters;
	local tCandidateSummary;
	local tElementSize;
	local tLiveSize;
	local tMetaGroupKey;
	local tChainBaselineRgba;
	local tStoredBaselineRgba;
	local tGroupDiagTemplate;
	local tIdentityGate;
	local tIsCompoundFilter;
	local tShouldSuppress;
	local tR;
	local tG;
	local tB;
	local tA;
	function VUHDO_dumpFillChainDiagnostics(aContainerData, aContainerTemplate)

		tContainer = aContainerData["container"];

		if tContainer then
			tContainerWidth, tContainerHeight = tContainer:GetSize();

			VUHDO_auraDiagEmitItem(2, "Fill chain container",
				"!shown", tContainer:IsShown(),
				"!enabled", tContainer:IsEnabled(),
				"!visible", tContainer:IsVisible(),
				"alpha", tContainer:GetAlpha(),
				"strata", tContainer:GetFrameStrata(),
				"size", VUHDO_auraDiagCompactSize(tContainerWidth, tContainerHeight),
				"frame level", tContainer:GetFrameLevel(),
				"+suppressed", aContainerData["groupsSuppressed"]);
		end

		tOverlayHostFrame = aContainerTemplate["overlayHostFrame"];

		if tOverlayHostFrame then
			tOverlayHostWidth, tOverlayHostHeight = tOverlayHostFrame:GetSize();

			VUHDO_auraDiagEmitItem(2, "Fill chain host",
				"!clips children", tOverlayHostFrame:DoesClipChildren(),
				"size", VUHDO_auraDiagCompactSize(tOverlayHostWidth, tOverlayHostHeight));
		end

		tGroupKeys = aContainerData["groupKeys"];
		tGroups = aContainerTemplate["groups"];
		tLastSyncedGroupEnabled = aContainerData["lastSyncedGroupEnabled"];
		tTargetBar = aContainerTemplate["overlayTargetBar"];
		tLiveBarWidth = tTargetBar and tTargetBar:GetWidth();
		tLiveBarHeight = tTargetBar and tTargetBar:GetHeight();
		tChainGroupMeta = aContainerData["chainGroupMeta"];

		if tGroupKeys and tGroups then
			for tGroupIndex = 1, #tGroupKeys do
				tGroupKey = tGroupKeys[tGroupIndex];
				tGroupButtonSetup = nil;
				tGroupLayout = nil;
				tGroupFilterString = nil;
				tGroupCandidateFilters = nil;

				for _, tGroupTemplate in ipairs(tGroups) do
					if tGroupTemplate["key"] == tGroupKey then
						tGroupButtonSetup = tGroupTemplate["buttonSetup"];
						tGroupLayout = tGroupTemplate["layout"];
						tGroupFilterString = tGroupTemplate["filterString"];
						tGroupCandidateFilters = tGroupTemplate["candidateFilters"];

						break;
					end
				end

				tChainGroupMetaEntry = tChainGroupMeta and tChainGroupMeta[tGroupIndex];
				tGroupFilterString = tGroupFilterString or (tChainGroupMetaEntry and tChainGroupMetaEntry["filterString"]);
				tGroupCandidateFilters = tGroupCandidateFilters or (tChainGroupMetaEntry and tChainGroupMetaEntry["candidateFilters"]);
				tMetaGroupKey = tChainGroupMetaEntry and tChainGroupMetaEntry["groupKey"];
				tCandidateSummary = VUHDO_auraDiagFormatCandidateSummary(tGroupCandidateFilters, tGroupButtonSetup);
				tStaticColor = tGroupButtonSetup and tGroupButtonSetup["staticColor"];
				tMagicFillRgba = nil;
				tMagicBackingRgba = nil;

				if tGroupButtonSetup and (tGroupButtonSetup["dispelFill"] or tGroupButtonSetup["dispelIcon"]) then
					tDispelBright = tGroupButtonSetup["dispelBright"];
					tDispelOpacity = tGroupButtonSetup["dispelOpacity"];

					tFillColorMap = VUHDO_getDispelTypeBackgroundFillColorMap(tDispelBright, tDispelOpacity);
					tBackingColorMap = VUHDO_getDispelTypeBackgroundBackingColorMap(tDispelBright, tDispelOpacity);

					tMagicFillColor = tFillColorMap and tFillColorMap["Magic"];
					tMagicBackingColor = tBackingColorMap and tBackingColorMap["Magic"];

					if tMagicFillColor then
						tR, tG, tB, tA = tMagicFillColor:GetRGBA();
						tMagicFillRgba = VUHDO_auraDiagCompactRgba(tR, tG, tB, tA);
					end

					if tMagicBackingColor then
						tR, tG, tB, tA = tMagicBackingColor:GetRGBA();
						tMagicBackingRgba = VUHDO_auraDiagCompactRgba(tR, tG, tB, tA);
					end
				end

				tElementSize = VUHDO_auraDiagCompactSize(tGroupLayout and tGroupLayout["elementWidth"], tGroupLayout and tGroupLayout["elementHeight"]);
				tLiveSize = VUHDO_auraDiagCompactSize(tLiveBarWidth, tLiveBarHeight);
				tGroupDiagTemplate = {
					["filterString"] = tGroupFilterString,
					["candidateFilters"] = tGroupCandidateFilters,
				};

				tIdentityGate = tChainGroupMetaEntry and tChainGroupMetaEntry["identityGate"] or VUHDO_getTemplateIdentityGate(tGroupDiagTemplate);
				tIsCompoundFilter = tChainGroupMetaEntry and tChainGroupMetaEntry["isCompoundFilterString"] or VUHDO_isCompoundFilterStringTemplate(tGroupDiagTemplate);
				tShouldSuppress = VUHDO_isAuraDisplaySuppressed(tGroupDiagTemplate, {
					["isDisconnected"] = sAuraDiagDisconnected,
					["canApplyHelpfulIdentity"] = sAuraDiagCanApplyHelpfulIdentity,
					["canApplyHarmfulIdentity"] = sAuraDiagCanApplyHarmfulIdentity,
					["isAuraFilterRestricted"] = sAuraDiagAuraFilterRestricted,
				});

				VUHDO_auraDiagEmitItem(2, format("Chain group %d [%s]", tGroupIndex, tostring(tGroupKey)),
					"group key", tMetaGroupKey ~= tGroupKey and tMetaGroupKey or nil,
					"filter", VUHDO_escapeAuraDiagFilterString(tGroupFilterString),
					"candidates", tCandidateSummary,
					"identity gate", VUHDO_auraDiagGetIdentityGateName(tIdentityGate),
					"+compound filter", tIsCompoundFilter,
					"!suppressed", tShouldSuppress and true or false,
					"!enabled", tLastSyncedGroupEnabled and tLastSyncedGroupEnabled[tGroupKey],
					"element size", tElementSize,
					"live size", tLiveSize ~= tElementSize and tLiveSize or nil,
					"+dispel fill", tGroupButtonSetup and tGroupButtonSetup["dispelFill"],
					"+dispel icon", tGroupButtonSetup and tGroupButtonSetup["dispelIcon"],
					"shadow value mode", tGroupButtonSetup and tGroupButtonSetup["shadowValueMode"],
					"colour", VUHDO_auraDiagCompactColorTable(tStaticColor),
					"magic fill colour", tMagicFillRgba,
					"magic backing colour", tMagicBackingRgba ~= tMagicFillRgba and tMagicBackingRgba or nil);

				if tContainer and tGroupKey then
					VUHDO_auraDiagEmitChainFrameRuns(tGroupIndex, tGroupKey, tContainer);
				end
			end
		end

		tChainBaselineFrame = aContainerData["chainBaselineFrame"];
		tChainBaselineTexture = aContainerData["chainBaselineTexture"];
		tChainBaselineMask = tChainBaselineFrame and tChainBaselineFrame["ChainBaselineMask"];

		if tTargetBar and tTargetBar:GetObjectType() == "StatusBar" then
			tTargetTexture = tTargetBar:GetStatusBarTexture();
			tTargetAlpha = tTargetTexture and tTargetTexture:GetAlpha();
		else
			tTargetTexture = nil;
			tTargetAlpha = nil;
		end

		tButtonName = tTargetBar and tTargetBar:GetParent() and tTargetBar:GetParent():GetName();
		tStoredBaselineColor = tButtonName and VUHDO_getOverlayChainBaselineStoredColor(tButtonName);
		tChainBaselineRgba = VUHDO_auraDiagCompactTextureRgba(tChainBaselineTexture);
		tStoredBaselineRgba = VUHDO_auraDiagCompactColorTable(tStoredBaselineColor);

		VUHDO_auraDiagEmitItem(2, "Chain baseline",
			"owns background fill", VUHDO_auraDiagDefaultToUnset(aContainerData["ownsBackgroundFill"]),
			"background fill hidden", VUHDO_auraDiagDefaultToUnset(aContainerData["backgroundFillHidden"]),
			"last synced enabled", VUHDO_auraDiagDefaultToUnset(aContainerData["lastSyncedEnabled"]),
			"frame shown", tChainBaselineFrame and tChainBaselineFrame:IsShown(),
			"texture shown", tChainBaselineTexture and tChainBaselineTexture:IsShown(),
			"mask points", tChainBaselineMask and tChainBaselineMask:GetNumPoints(),
			"target bar texture alpha", tTargetAlpha,
			"baseline colour", tChainBaselineRgba,
			"stored colour", tStoredBaselineRgba);

		return;

	end
end



do
	--
	local tShadowBarWidth;
	local tShadowBarHeight;
	local tShadowBarValue;
	local tShadowBarMin;
	local tShadowBarMax;
	local tShadowTexture;
	local tShadowTexLayer;
	local tShadowTexSublevel;
	local tShadowTexR;
	local tShadowTexG;
	local tShadowTexB;
	local tShadowTexA;
	local tShadowBackground;
	local tSublevelSlot;
	local tStaticColor;
	function VUHDO_auraDiagEmitOverlayShadowBar(aDepth, aLabel, aShadowBar, aButtonSetup)

		if not aShadowBar then
			return;
		end

		if not VUHDO_auraDiagIsObjectReadable(aShadowBar) then
			VUHDO_auraDiagEmitItem(aDepth, aLabel, "", "unreadable");

			return;
		end

		tShadowBarWidth, tShadowBarHeight = aShadowBar:GetSize();
		tShadowBarValue = aShadowBar:GetValue();
		tShadowBarMin, tShadowBarMax = aShadowBar:GetMinMaxValues();
		tShadowTexture = aShadowBar:GetStatusBarTexture();
		tShadowBackground = aShadowBar["ShadowBackground"];

		if not VUHDO_auraDiagIsObjectReadable(tShadowTexture) then
			tShadowTexture = nil;
		end

		if not VUHDO_auraDiagIsObjectReadable(tShadowBackground) then
			tShadowBackground = nil;
		end

		tShadowTexLayer = nil;
		tShadowTexSublevel = nil;
		tShadowTexR = nil;
		tShadowTexG = nil;
		tShadowTexB = nil;
		tShadowTexA = nil;

		if tShadowTexture then
			tShadowTexLayer, tShadowTexSublevel = tShadowTexture:GetDrawLayer();
			tShadowTexR, tShadowTexG, tShadowTexB, tShadowTexA = tShadowTexture:GetVertexColor();
		end

		tSublevelSlot = aButtonSetup and aButtonSetup["sublevelSlots"] and aButtonSetup["sublevelSlots"][2];
		tStaticColor = aButtonSetup and aButtonSetup["staticColor"];

		VUHDO_auraDiagEmitItem(aDepth, aLabel,
			"+duration", aShadowBar["isDuration"],
			"!shown", aShadowBar:IsShown(),
			"frame level", aShadowBar:GetFrameLevel(),
			"size", VUHDO_auraDiagCompactSize(tShadowBarWidth, tShadowBarHeight),
			"points", aShadowBar:GetNumPoints(),
			"value", tShadowBarValue,
			"min", tShadowBarMin,
			"max", tShadowBarMax,
			"texture layer", tShadowTexture and format("%s/%s", tostring(tShadowTexLayer), tostring(tShadowTexSublevel)) or nil,
			"texture colour", VUHDO_auraDiagCompactRgba(tShadowTexR, tShadowTexG, tShadowTexB, tShadowTexA),
			"!texture shown", tShadowTexture and tShadowTexture:IsShown(),
			"!background shown", tShadowBackground and tShadowBackground:IsShown(),
			"shadow value mode", aButtonSetup and aButtonSetup["shadowValueMode"],
			"static colour", VUHDO_auraDiagCompactColorTable(tStaticColor),
			"bar texture", aButtonSetup and aButtonSetup["barTexture"],
			"!bar inverted", aButtonSetup and aButtonSetup["barInverted"],
			"sublevel", tSublevelSlot and format("%s/%s", tostring(tSublevelSlot["layer"]), tostring(tSublevelSlot["sublevel"])) or nil);

		return;

	end
end



do
	--
	local tBarColors;
	local function VUHDO_auraDiagEmitDispelOverlaySetup(aFilterString)

		tBarColors = VUHDO_PANEL_SETUP and VUHDO_PANEL_SETUP["BAR_COLORS"];

		VUHDO_auraDiagEmitItem(2, "Dispel overlay setup",
			"show dispel overlay", tBarColors and tBarColors["showDispelOverlay"],
			"indicator type", tBarColors and tBarColors["dispelIndicatorType"],
			"filter", VUHDO_escapeAuraDiagFilterString(aFilterString));

		return;

	end



	--
	local tOverlayContainers;
	local tSlotHostData;
	local tSlotHostContainer;
	local tSlotFrame;
	local tIsSlotFrameReadable;
	local tFillTexture;
	local tFillLayer;
	local tFillSublevel;
	local tContainer;
	local tContainerWidth;
	local tContainerHeight;
	local tGroups;
	local tTargetBar;
	local tGroupKey;
	local tGroupFrameCount;
	local tAuraFrame;
	local tShouldSuppress;
	local tIsShown;
	local tIsEnabled;
	local tIsVisible;
	local tContainerAlpha;
	local tEffectiveAlpha;
	local tContainerUnit;
	local tParentFrame;
	local tParentName;
	local tParentShown;
	local tParentAlpha;
	local tParentClips;
	local tContainerTemplate;
	local tFilterString;
	local tCandidateFilters;
	local tHasStaticColor;
	local tSlots;
	local tContainerButtonSetup;
	local tTargetBarTexture;
	local tTargetBarAlpha;
	local tWarnings;
	local tSlotButtonSetup;
	local tSlotStaticColor;
	local tSlotSublevelSlot;
	local tContainerSublevelSlot;
	function VUHDO_dumpAuraOverlayDiagnostics(aButtonName)

		tSlotHostData = VUHDO_OVERLAY_SLOT_HOSTS and VUHDO_OVERLAY_SLOT_HOSTS[aButtonName];
		tSlotHostContainer = tSlotHostData and tSlotHostData["container"];

		if tSlotHostContainer then
			VUHDO_auraDiagEmitItem(1, "Overlay slot host",
				"slots", tSlotHostData["slotOrder"] and #tSlotHostData["slotOrder"] or 0,
				"!shown", tSlotHostContainer:IsShown(),
				"!enabled", tSlotHostContainer:IsEnabled(),
				"unit", tSlotHostContainer:GetUnit(),
				"frame level", tSlotHostContainer:GetFrameLevel(),
				"+host gated", tSlotHostData["lastHostGated"]);

			for tSlotKey, tSlotRecord in pairs(tSlotHostData["slotRecords"] or sEmpty) do
				if VUHDO_auraDiagMatchesIndicator(tSlotRecord["indicatorKey"]) then
					tSlotFrame = tSlotRecord["slotFrame"];
					tIsSlotFrameReadable = VUHDO_auraDiagIsObjectReadable(tSlotFrame);
					tShouldSuppress = VUHDO_isAuraDisplaySuppressed(tSlotRecord, {
						["isDisconnected"] = sAuraDiagDisconnected,
						["canApplyHelpfulIdentity"] = sAuraDiagCanApplyHelpfulIdentity,
						["canApplyHarmfulIdentity"] = sAuraDiagCanApplyHarmfulIdentity,
						["isAuraFilterRestricted"] = sAuraDiagAuraFilterRestricted,
					});

					tFillLayer = nil;
					tFillSublevel = nil;

					if tIsSlotFrameReadable and tSlotFrame["FillTexture"] then
						tFillTexture = tSlotFrame["FillTexture"];

						if VUHDO_auraDiagIsObjectReadable(tFillTexture) then
							tFillLayer, tFillSublevel = tFillTexture:GetDrawLayer();
						else
							tFillLayer = "unreadable";
						end
					end

					tSlotButtonSetup = tSlotRecord["buttonSetup"];
					tSlotStaticColor = tSlotButtonSetup and tSlotButtonSetup["staticColor"];
					tSlotSublevelSlot = tSlotButtonSetup and tSlotButtonSetup["sublevelSlots"] and tSlotButtonSetup["sublevelSlots"][2];

					VUHDO_auraDiagEmitItem(1, format("Overlay slot %s / %s [%s]", tostring(tSlotRecord["indicatorKey"]), tostring(tSlotRecord["entryKey"]), tostring(tSlotKey)),
						"!shown", tIsSlotFrameReadable and tSlotFrame:IsShown(),
						"+forbidden", tSlotFrame and not tIsSlotFrameReadable,
						"frame level", tIsSlotFrameReadable and tSlotFrame:GetFrameLevel(),
						"fill layer", tFillLayer and (tFillSublevel and format("%s/%s", tostring(tFillLayer), tostring(tFillSublevel)) or tFillLayer),
						"!suppressed", tShouldSuppress and true or false,
						"+suppress applied", tSlotRecord["appliedSuppress"],
						"last synced enabled", VUHDO_auraDiagDefaultToUnset(tSlotHostData["lastSyncedSlotEnabled"] and tSlotHostData["lastSyncedSlotEnabled"][tSlotKey]),
						"+friendly only", tSlotRecord["friendlyOnly"],
						"+hostile only", tSlotRecord["hostileOnly"],
						"+bar glow", tSlotRecord["auraGroupBarGlow"]);

					VUHDO_auraDiagEmitItem(2, "Filter",
						"filter", VUHDO_escapeAuraDiagFilterString(tSlotRecord["filterString"]),
						"applied filter", VUHDO_escapeAuraDiagFilterString(tSlotRecord["appliedFilterString"]),
						"candidates", VUHDO_auraDiagFormatCandidateSummary(tSlotRecord["candidateFilters"], nil),
						"identity gate", VUHDO_auraDiagGetIdentityGateName(tSlotRecord["identityGate"]),
						"+compound filter", tSlotRecord["isCompoundFilterString"]);

					VUHDO_auraDiagEmitItem(2, "Look",
						"shadow value mode", tSlotButtonSetup and tSlotButtonSetup["shadowValueMode"],
						"colour", VUHDO_auraDiagCompactColorTable(tSlotStaticColor),
						"bar texture", tSlotButtonSetup and tSlotButtonSetup["barTexture"],
						"!bar inverted", tSlotButtonSetup and tSlotButtonSetup["barInverted"],
						"sublevel", tSlotSublevelSlot and format("%s/%s", tostring(tSlotSublevelSlot["layer"]), tostring(tSlotSublevelSlot["sublevel"])) or nil);

					if tIsSlotFrameReadable and tSlotFrame["ShadowBar"] then
						VUHDO_auraDiagEmitOverlayShadowBar(2, "Shadow bar", tSlotFrame["ShadowBar"], tSlotButtonSetup);
					end

					if tSlotRecord["indicatorKey"] == "DISPEL_OVERLAY" then
						VUHDO_auraDiagEmitDispelOverlaySetup(tSlotRecord["filterString"]);
					end
				end
			end
		end

		tOverlayContainers = VUHDO_OVERLAY_CONTAINERS[aButtonName];

		if not tOverlayContainers and not tSlotHostContainer then
			VUHDO_auraDiagEmitItem(1, "Overlays", "", "none");

			return;
		end

		if not tOverlayContainers then
			return;
		end

		for tIndicatorKey, _ in pairs(tOverlayContainers) do
			if VUHDO_auraDiagMatchesIndicator(tIndicatorKey) then
				for tEntryKey, tContainerData in pairs(tOverlayContainers[tIndicatorKey]) do
					tContainer = tContainerData and tContainerData["container"];

					if tContainer then
						tIsShown = tContainer:IsShown();
						tIsEnabled = tContainer:IsEnabled();
						tIsVisible = tContainer:IsVisible();
						tContainerAlpha = tContainer:GetAlpha();
						tEffectiveAlpha = tContainer:GetEffectiveAlpha();
						tContainerWidth, tContainerHeight = tContainer:GetSize();
						tContainerUnit = tContainer:GetUnit();

						tParentFrame = tContainer:GetParent();
						tParentName = tParentFrame and tParentFrame:GetName();
						tParentShown = tParentFrame and tParentFrame:IsShown();
						tParentAlpha = tParentFrame and tParentFrame:GetAlpha();
						tParentClips = tParentFrame and tParentFrame:DoesClipChildren();

						tContainerTemplate = tContainerData["containerTemplate"];
						tGroups = tContainerTemplate and tContainerTemplate["groups"];

						tFilterString = tGroups and tGroups[1] and tGroups[1]["filterString"];
						tFilterString = tContainerData["overlayFilterString"] or tFilterString;
						tCandidateFilters = tContainerData["overlayCandidateFilters"];
						tHasStaticColor = tContainerData["overlayStaticColor"] ~= nil;

						tSlots = tContainerTemplate and tContainerTemplate["slots"];
						tContainerButtonSetup = tSlots and tSlots[1] and tSlots[1]["buttonSetup"];
						tContainerSublevelSlot = tContainerButtonSetup and tContainerButtonSetup["sublevelSlots"] and tContainerButtonSetup["sublevelSlots"][1];

						tTargetBar = tContainerData["overlayTargetBar"];

						if tTargetBar and tTargetBar:GetObjectType() == "StatusBar" then
							tTargetBarTexture = tTargetBar:GetStatusBarTexture();
							tTargetBarAlpha = tTargetBarTexture and tTargetBarTexture:GetAlpha();
						else
							tTargetBarTexture = nil;
							tTargetBarAlpha = nil;
						end

						tWarnings = { };

						if tContainerAlpha ~= nil and not issecretvalue(tContainerAlpha) and tContainerAlpha ~= 1 then
							tinsert(tWarnings, format("alpha %s", VUHDO_auraDiagFormatValue(tContainerAlpha)));
						end

						if tEffectiveAlpha ~= nil and not issecretvalue(tEffectiveAlpha) and tEffectiveAlpha ~= 1 then
							tinsert(tWarnings, format("effective alpha %s", VUHDO_auraDiagFormatValue(tEffectiveAlpha)));
						end

						if tParentShown == false then
							tinsert(tWarnings, "parent hidden");
						end

						if tParentAlpha ~= nil and not issecretvalue(tParentAlpha) and tParentAlpha ~= 1 then
							tinsert(tWarnings, format("parent alpha %s", VUHDO_auraDiagFormatValue(tParentAlpha)));
						end

						if tParentClips then
							tinsert(tWarnings, "parent clips children");
						end

						if tContainerUnit and sAuraDiagUnit and tContainerUnit ~= sAuraDiagUnit then
							tinsert(tWarnings, format("container unit %s differs from dumped unit", tostring(tContainerUnit)));
						end

						if tIsVisible == false and tIsShown then
							tinsert(tWarnings, "shown but not visible");
						end

						tShouldSuppress = VUHDO_isAuraDisplaySuppressed(tContainerData, {
							["isDisconnected"] = sAuraDiagDisconnected,
							["canApplyHelpfulIdentity"] = sAuraDiagCanApplyHelpfulIdentity,
							["canApplyHarmfulIdentity"] = sAuraDiagCanApplyHarmfulIdentity,
							["isAuraFilterRestricted"] = sAuraDiagAuraFilterRestricted,
						});

						VUHDO_auraDiagEmitItem(1, format("Overlay %s / %s", tostring(tIndicatorKey), tostring(tEntryKey)),
							"!shown", tIsShown,
							"!enabled", tIsEnabled,
							"!visible", tIsVisible,
							"alpha", tContainerAlpha,
							"strata", tContainer:GetFrameStrata(),
							"size", VUHDO_auraDiagCompactSize(tContainerWidth, tContainerHeight),
							"frame level", tContainer:GetFrameLevel(),
							"parent", tParentName);

						if #tWarnings > 0 then
							VUHDO_auraDiagEmitItem(2, "Warnings", "", tconcat(tWarnings, ", "));
						end

						VUHDO_auraDiagEmitItem(2, "Filter",
							"filter", VUHDO_escapeAuraDiagFilterString(tFilterString),
							"candidates", VUHDO_auraDiagFormatCandidateSummary(tCandidateFilters, tContainerButtonSetup),
							"identity gate", VUHDO_auraDiagGetIdentityGateName(tContainerData["identityGate"]),
							"+friendly only", tContainerData["friendlyOnly"],
							"+hostile only", tContainerData["hostileOnly"]);

						VUHDO_auraDiagEmitItem(2, "State",
							"!suppressed", tShouldSuppress and true or false,
							"+groups suppressed", tContainerData["groupsSuppressed"],
							"last synced enabled", VUHDO_auraDiagDefaultToUnset(tContainerData["lastSyncedEnabled"]),
							"owns background fill", VUHDO_auraDiagDefaultToUnset(tContainerData["ownsBackgroundFill"]),
							"background fill hidden", VUHDO_auraDiagDefaultToUnset(tContainerData["backgroundFillHidden"]),
							"target bar texture alpha", tTargetBarAlpha);

						VUHDO_auraDiagEmitItem(2, "Look",
							"+static colour", tHasStaticColor,
							"shadow value mode", tContainerButtonSetup and tContainerButtonSetup["shadowValueMode"],
							"sublevel layer", tContainerSublevelSlot and tContainerSublevelSlot["layer"],
							"sublevel", tContainerSublevelSlot and tContainerSublevelSlot["sublevel"]);

						VUHDO_auraDiagEmitItem(2, "Signatures",
							"build", tContainerData["buildSignature"],
							"filter", tContainerData["filterSignature"]);

						if tContainerTemplate and tContainerTemplate["isFillChain"] then
							VUHDO_dumpFillChainDiagnostics(tContainerData, tContainerTemplate);
						end

						if tIndicatorKey == "DISPEL_OVERLAY" then
							VUHDO_auraDiagEmitDispelOverlaySetup(tFilterString);

							tGroupKey = tContainerData["groupKeys"] and tContainerData["groupKeys"][1];

							if tGroupKey then
								tGroupFrameCount = tContainer:GetAuraGroupFrameCount(tGroupKey);

								VUHDO_auraDiagEmitItem(2, "Dispel overlay frames",
									"group key", tGroupKey,
									"frame count", tGroupFrameCount);

								if sAuraDiagVerbose then
									for tGroupFrameIndex = 1, tGroupFrameCount do
										tAuraFrame = tContainer:GetAuraGroupFrame(tGroupKey, tGroupFrameIndex);

										if tAuraFrame and tAuraFrame:CanBeAccessedInContext() then
											VUHDO_auraDiagEmitItem(3, format("Dispel frame %d", tGroupFrameIndex),
												"fill colour", VUHDO_auraDiagCompactTextureRgba(tAuraFrame["FillTexture"]),
												"gradient colour", VUHDO_auraDiagCompactTextureRgba(tAuraFrame["GradientTexture"]),
												"border colour", VUHDO_auraDiagCompactTextureRgba(tAuraFrame["BorderTexture"]),
												"icon colour", VUHDO_auraDiagCompactTextureRgba(tAuraFrame["DispelIconTexture"]));
										end
									end
								end
							end
						end
					else
						VUHDO_auraDiagEmitItem(1, format("Overlay %s / %s", tostring(tIndicatorKey), tostring(tEntryKey)), "", "no container");
					end
				end
			end
		end

		return;

	end
end



do
	--
	local tBackgroundBar;
	local tBackgroundBarShown;
	local tBackgroundBarAlpha;
	local tBackgroundBarEffectiveAlpha;
	local tBackgroundBarR;
	local tBackgroundBarG;
	local tBackgroundBarB;
	local tBackgroundBarA;
	local tBackgroundBarValue;
	local tBackgroundBarTexture;
	local tBackgroundBarTextureAlpha;
	function VUHDO_dumpBackgroundBarDiagnostics(aButton)

		if not aButton then
			return;
		end

		tBackgroundBar = VUHDO_getHealthBar(aButton, 3);

		if not tBackgroundBar then
			VUHDO_auraDiagEmitItem(1, "Background bar", "", "none");

			return;
		end

		tBackgroundBarShown = tBackgroundBar:IsShown();
		tBackgroundBarAlpha = tBackgroundBar:GetAlpha();
		tBackgroundBarEffectiveAlpha = tBackgroundBar:GetEffectiveAlpha();
		tBackgroundBarR, tBackgroundBarG, tBackgroundBarB, tBackgroundBarA = tBackgroundBar:GetStatusBarColor();
		tBackgroundBarValue = tBackgroundBar:GetValue();
		tBackgroundBarTexture = tBackgroundBar:GetStatusBarTexture();
		tBackgroundBarTextureAlpha = tBackgroundBarTexture and tBackgroundBarTexture:GetAlpha();

		if tBackgroundBarAlpha ~= nil and not issecretvalue(tBackgroundBarAlpha) and tBackgroundBarAlpha == 1 then
			tBackgroundBarAlpha = nil;
		end

		if tBackgroundBarEffectiveAlpha ~= nil and not issecretvalue(tBackgroundBarEffectiveAlpha) and tBackgroundBarEffectiveAlpha == 1 then
			tBackgroundBarEffectiveAlpha = nil;
		end

		VUHDO_auraDiagEmitItem(1, "Background bar",
			"!shown", tBackgroundBarShown,
			"colour", VUHDO_auraDiagCompactRgba(tBackgroundBarR, tBackgroundBarG, tBackgroundBarB, tBackgroundBarA),
			"value", tBackgroundBarValue,
			"alpha", tBackgroundBarAlpha,
			"effective alpha", tBackgroundBarEffectiveAlpha,
			"texture alpha", tBackgroundBarTextureAlpha);

		return;

	end
end



do
	--
	local function VUHDO_auraDiagCompareAnchorEntries(anEntryA, anEntryB)

		if anEntryA["panels"][1] ~= anEntryB["panels"][1] then
			return anEntryA["panels"][1] < anEntryB["panels"][1];
		end

		return anEntryA["anchor"] < anEntryB["anchor"];

	end



	--
	local tPanelAnchors;
	local tPanelAnchorSignatureMap;
	local tPanelAnchorEntry;
	local tPanelAnchorEntries;
	local tPanelList;
	local tPanelListStr;
	local tSignature;
	local tFilterString;
	local tResolvedLayout;
	local tPanelsWithoutAnchors;
	local tGroupId;
	function VUHDO_dumpAuraPanelAnchors()

		tPanelAnchorSignatureMap = { };
		tPanelAnchorEntries = { };
		tPanelsWithoutAnchors = { };

		for tPanelNum = 1, VUHDO_MAX_PANELS do
			if VUHDO_isPanelVisible(tPanelNum) then
				tPanelAnchors = VUHDO_PANEL_SETUP[tPanelNum] and VUHDO_PANEL_SETUP[tPanelNum]["AURA_ANCHORS"];

				if tPanelAnchors then
					for tAnchorIndex, tAnchorConfig in pairs(tPanelAnchors) do
						if tAnchorConfig and tAnchorConfig["enabled"] ~= false then
							tFilterString = VUHDO_escapeAuraDiagFilterString(VUHDO_resolveAuraContainerFilter(tAnchorConfig) or "none");
							tResolvedLayout, _ = VUHDO_resolveAnchorLayout(tAnchorConfig);

							tSignature = format("%s|%s|%s|%s|%s|%s|%s|%s",
								tostring(tAnchorIndex),
								tostring(tAnchorConfig["groupId"]),
								tFilterString,
								tostring(tAnchorConfig["maxDisplay"] or 5),
								tResolvedLayout and tResolvedLayout["isFixedLayout"] and "1" or "0",
								tostring(tResolvedLayout and tResolvedLayout["layoutAxis"] or "n/a"),
								tostring(tResolvedLayout and tResolvedLayout["horizontalDir"] or "n/a"),
								tostring(tResolvedLayout and tResolvedLayout["verticalDir"] or "n/a"));

							tPanelAnchorEntry = tPanelAnchorSignatureMap[tSignature];

							if not tPanelAnchorEntry then
								tPanelAnchorEntry = {
									["panels"] = { },
									["anchor"] = tAnchorIndex,
									["groupId"] = tAnchorConfig["groupId"],
									["filter"] = tFilterString,
									["maxDisplay"] = tAnchorConfig["maxDisplay"] or 5,
									["isFixedLayout"] = (tResolvedLayout and tResolvedLayout["isFixedLayout"]) and true or false,
									["layoutAxis"] = tResolvedLayout and tResolvedLayout["layoutAxis"] or "n/a",
									["horizontalDir"] = tResolvedLayout and tResolvedLayout["horizontalDir"] or "n/a",
									["verticalDir"] = tResolvedLayout and tResolvedLayout["verticalDir"] or "n/a",
								};

								tPanelAnchorSignatureMap[tSignature] = tPanelAnchorEntry;
								tinsert(tPanelAnchorEntries, tPanelAnchorEntry);
							end

							tPanelList = tPanelAnchorEntry["panels"];
							tPanelList[#tPanelList + 1] = tPanelNum;
						end
					end
				else
					tinsert(tPanelsWithoutAnchors, tPanelNum);
				end
			end
		end

		if #tPanelsWithoutAnchors > 0 then
			VUHDO_auraDiagEmitItem(1, format("Panels %s", tconcat(tPanelsWithoutAnchors, ",")), "", "no aura anchors");
		end

		for tCnt = 1, #tPanelAnchorEntries do
			tsort(tPanelAnchorEntries[tCnt]["panels"]);
		end

		tsort(tPanelAnchorEntries, VUHDO_auraDiagCompareAnchorEntries);

		for tCnt = 1, #tPanelAnchorEntries do
			tPanelAnchorEntry = tPanelAnchorEntries[tCnt];
			tPanelListStr = tconcat(tPanelAnchorEntry["panels"], ",");
			tGroupId = tPanelAnchorEntry["groupId"];

			VUHDO_auraDiagEmitItem(1, format("Panels %s / anchor %s", tPanelListStr, tostring(tPanelAnchorEntry["anchor"])),
				"group", tGroupId and format("%s \"%s\"", tostring(tGroupId), tostring(VUHDO_getAuraGroupDisplayName(tGroupId))) or nil,
				"filter", tPanelAnchorEntry["filter"],
				"max display", tPanelAnchorEntry["maxDisplay"],
				"!fixed layout", tPanelAnchorEntry["isFixedLayout"],
				"axis", tPanelAnchorEntry["layoutAxis"],
				"horizontal", tPanelAnchorEntry["horizontalDir"],
				"vertical", tPanelAnchorEntry["verticalDir"]);
		end

		return;

	end
end



do
	--
	local tOverlayZeroPlanCount;
	local tOverlayZeroPlanLastReason;
	local tHasAnyOverlays;
	local tIsAuraModeContainers;
	local tIsAuraDataRestricted;
	local tIsBarColorsDispelOverlayConfigured;
	local tUnitInfo;
	local tIsAuraFilterRestricted;
	local tIsDisconnected;
	local tPhaseReason;
	local tCanColorBarGroups;
	local tCanColorGroup;
	local tGroupId;
	local tGroup;
	local tResolvedFilters;
	local tButtons;
	local tButtonName;
	local tButtonAnchors;
	local tContainer;
	local tContainerWidth;
	local tContainerHeight;
	local tContainerUnit;
	local tContainerTemplate;
	local tGroups;
	local tSlots;
	local tGroupTemplateRefs;
	local tGroupKeys;
	local tTemplateRef;
	local tShouldSuppress;
	local tPanelNum;
	local tBackgroundBouquetName;
	local tBouquetActiveEntry;
	local tOverlayBuildKey;
	local tOverlayConfigGeneration;
	local tIndicatorBouquetName;
	local tPrototypeGeneration;
	local tPrototypeCount;
	local tBranchCandidateSummary;
	local tBranchCount;
	local tDroppedBranchSummary;
	local tCanApplyHelpfulIdentity;
	local tCanApplyHarmfulIdentity;
	function VUHDO_dumpAuraDiagnostics(aUnit, anIndicatorKey, anIsVerbose)

		aUnit = aUnit or "player";
		sAuraDiagVerbose = anIsVerbose and true or false;
		sAuraDiagIndicator = anIndicatorKey;
		sAuraDiagUnit = aUnit;

		VUHDO_auraDiagEmitHeader(format("Aura Diagnostics: %s%s%s", aUnit,
			anIndicatorKey and format(", indicator %s", anIndicatorKey) or "",
			sAuraDiagVerbose and ", verbose" or ""));

		VUHDO_auraDiagEmitSection("Mode");

		VUHDO_auraDiagEmitItem(1, "State",
			"containers mode", VUHDO_isAuraModeContainers(),
			"aura data restricted", VUHDO_isAuraDataRestricted(),
			"in combat", InCombatLockdown(),
			"secrets enabled", VUHDO_SECRETS_ENABLED);

		VUHDO_auraDiagEmitItem(1, "Forced",
			"aura mode", VUHDO_FORCE_AURA_MODE == nil and "auto" or VUHDO_FORCE_AURA_MODE,
			"aura data restricted", VUHDO_FORCE_AURA_DATA_RESTRICTED);

		tOverlayZeroPlanCount, tOverlayZeroPlanLastReason = VUHDO_getOverlayZeroPlanDiagnostics();
		tHasAnyOverlays, tIsAuraModeContainers, tIsAuraDataRestricted, tIsBarColorsDispelOverlayConfigured = VUHDO_getOverlayBuildGateState();

		VUHDO_auraDiagEmitItem(1, "Overlay gate",
			"has overlays", tHasAnyOverlays,
			"containers mode", tIsAuraModeContainers,
			"aura data restricted", tIsAuraDataRestricted,
			"dispel overlay configured", tIsBarColorsDispelOverlayConfigured);

		VUHDO_auraDiagEmitItem(1, "Overlay builds",
			"rebuild pending", VUHDO_OVERLAYS_REBUILD_PENDING and true or false,
			"config generation", VUHDO_getOverlayConfigGeneration(),
			"pending containers", VUHDO_getPendingContainerBuildCount(),
			"pending overlays", VUHDO_getPendingOverlayBuildCount(),
			"zero-plan count", tOverlayZeroPlanCount or 0,
			"last zero-plan reason", tOverlayZeroPlanLastReason);

		VUHDO_auraDiagEmitItem(1, "Build counts",
			"containers", VUHDO_AURA_CONTAINER_METRICS["builds"]["container"] or 0,
			"container releases", VUHDO_AURA_CONTAINER_METRICS["releases"]["container"] or 0,
			"slot hosts", VUHDO_AURA_CONTAINER_METRICS["builds"]["slotHost"] or 0,
			"overlay slots", VUHDO_AURA_CONTAINER_METRICS["builds"]["overlaySlot"] or 0);

		VUHDO_rewriteAuraContainerGateState(aUnit);

		tUnitInfo = VUHDO_RAID[aUnit];
		tCanApplyHelpfulIdentity = VUHDO_AURA_CONTAINER_GATE_STATE["canApplyHelpfulIdentity"];
		tCanApplyHarmfulIdentity = VUHDO_AURA_CONTAINER_GATE_STATE["canApplyHarmfulIdentity"];
		tIsAuraFilterRestricted = VUHDO_AURA_CONTAINER_GATE_STATE["isAuraFilterRestricted"];
		tIsDisconnected = VUHDO_AURA_CONTAINER_GATE_STATE["isDisconnected"];
		tPhaseReason = VUHDO_unitPhaseReason(aUnit);

		sAuraDiagCanApplyHelpfulIdentity = tCanApplyHelpfulIdentity;
		sAuraDiagCanApplyHarmfulIdentity = tCanApplyHarmfulIdentity;
		sAuraDiagAuraFilterRestricted = tIsAuraFilterRestricted;
		sAuraDiagDisconnected = tIsDisconnected and true or false;

		VUHDO_auraDiagEmitSection(format("Unit gates: %s", aUnit));

		VUHDO_auraDiagEmitItem(1, "Unit",
			"exists", UnitExists(aUnit),
			"connected", tUnitInfo and tUnitInfo["connected"],
			"disconnected", tIsDisconnected and true or false,
			"visible", tUnitInfo and tUnitInfo["visible"],
			"phase reason", tPhaseReason);

		VUHDO_auraDiagEmitItem(1, "Relation",
			"can assist", UnitCanAssist("player", aUnit, true, true),
			"group member", UnitIsPlayerControlledOrGroupMember(aUnit),
			"can attack", UnitCanAttack("player", aUnit));

		VUHDO_auraDiagEmitItem(1, "Aura gates",
			"can apply helpful identity", tCanApplyHelpfulIdentity,
			"can apply harmful identity", tCanApplyHarmfulIdentity,
			"aura filter restricted", tIsAuraFilterRestricted);

		tCanColorBarGroups = VUHDO_getCanColorBarGroups();

		VUHDO_auraDiagEmitSection(format("Bar colour groups (%d)", #tCanColorBarGroups));

		for tGroupCnt = 1, #tCanColorBarGroups do
			tCanColorGroup = tCanColorBarGroups[tGroupCnt];
			tGroupId = tCanColorGroup["groupId"];
			tGroup = VUHDO_getAuraGroup(tGroupId);
			tResolvedFilters = tGroup and VUHDO_getAuraGroupResolvedFilters(tGroup);
			tBranchCandidateSummary, tBranchCount, tDroppedBranchSummary = VUHDO_auraDiagFormatCandidateBranchSummary(tResolvedFilters);

			VUHDO_auraDiagEmitItem(1, format("%d. \"%s\" [group %s]", tGroupCnt, tostring(VUHDO_getAuraGroupDisplayName(tGroupId)), tostring(tGroupId)),
				"type", tGroup and (tGroup["type"] or VUHDO_AURA_GROUP_TYPE_FILTER),
				"colour type", tCanColorGroup["colorType"],
				"unit scope", tCanColorGroup["unitScope"] or VUHDO_AURA_GROUP_UNIT_SCOPE_BOTH,
				"!in scope for unit", (tGroup and VUHDO_isAuraGroupInScopeForUnit(tCanColorGroup, aUnit)) and true or false,
				"!can colour bar", tCanColorGroup["canColorBar"],
				"!can glow bar", tCanColorGroup["canGlowBar"],
				"!group resolves", tGroup ~= nil,
				"!expressible", tResolvedFilters and tResolvedFilters["expressible"]);

			VUHDO_auraDiagEmitItem(2, format("Candidates (%d branches)", tBranchCount), "", tBranchCandidateSummary);
			VUHDO_auraDiagEmitItem(2, "Dropped", "", tDroppedBranchSummary);
		end

		VUHDO_auraDiagEmitSection("Panel anchors");

		VUHDO_dumpAuraPanelAnchors();

		if not sAuraDiagIndicator then
			VUHDO_dumpAuraSoundDiagnostics(aUnit);
		end

		tButtons = VUHDO_getUnitButtonsSafe(aUnit);

		if not tButtons or not next(tButtons) then
			VUHDO_auraDiagEmitSection("Buttons");
			VUHDO_auraDiagEmitItem(1, "No unit buttons found for this unit");
			VUHDO_auraDiagEmitHeader("End of Aura Diagnostics");

			return;
		end

		for _, tButton in pairs(tButtons) do
			tButtonName = tButton:GetName();

			if tButtonName then
				tPanelNum = VUHDO_BUTTON_CACHE[tButton];
				tOverlayBuildKey = VUHDO_getOverlayBuildKeyForButton(tButtonName);
				tOverlayConfigGeneration = VUHDO_getOverlayConfigGeneration();

				VUHDO_auraDiagEmitSection(format("Button %s (panel %s)", tButtonName, tostring(tPanelNum)));

				VUHDO_auraDiagEmitItem(1, "Overlay build",
					"key", tOverlayBuildKey,
					"config generation", tOverlayConfigGeneration,
					"+stale", tOverlayBuildKey ~= tOverlayConfigGeneration);

				VUHDO_auraDiagEmitItem(1, "Indicator config", "", (tPanelNum and VUHDO_INDICATOR_CONFIG[tPanelNum] ~= nil) and "present" or "missing");

				if tPanelNum and VUHDO_INDICATOR_CONFIG[tPanelNum] then
					for tIndicatorKey, _ in pairs(VUHDO_INDICATOR_OVERLAY_TARGETS) do
						if VUHDO_auraDiagMatchesIndicator(tIndicatorKey) then
							tIndicatorBouquetName = VUHDO_INDICATOR_CONFIG[tPanelNum]["BOUQUETS"][tIndicatorKey];

							if tIndicatorBouquetName and tIndicatorBouquetName ~= "" then
								tPrototypeGeneration, tPrototypeCount = VUHDO_getOverlayPrototypeCacheDiagnostics(tPanelNum, tIndicatorKey, tIndicatorBouquetName);

								VUHDO_auraDiagEmitItem(1, format("Overlay bouquet %s", tIndicatorKey),
									"bouquet", format("\"%s\"", tIndicatorBouquetName),
									"prototype generation", tPrototypeGeneration,
									"prototype count", tPrototypeCount);
							end
						end
					end

					tBackgroundBouquetName = VUHDO_INDICATOR_CONFIG[tPanelNum]["BOUQUETS"]["BACKGROUND_BAR"];

					if tBackgroundBouquetName and tBackgroundBouquetName ~= "" then
						tBouquetActiveEntry = VUHDO_UNIT_AURA_BOUQUET_ACTIVE[aUnit] and VUHDO_UNIT_AURA_BOUQUET_ACTIVE[aUnit][tBackgroundBouquetName];

						VUHDO_auraDiagEmitItem(1, "Background bouquet",
							"bouquet", format("\"%s\"", tBackgroundBouquetName),
							"!active", tBouquetActiveEntry == true);
					end
				end

				tButtonAnchors = VUHDO_AURA_CONTAINERS[tButtonName];

				if not tButtonAnchors then
					VUHDO_auraDiagEmitItem(1, "Anchors", "", "none");
				else
					for tAnchorIndex, tContainerData in pairs(tButtonAnchors) do
						tContainer = tContainerData and tContainerData["container"];

						if tContainer then
							tContainerWidth, tContainerHeight = tContainer:GetSize();
							tContainerUnit = tContainer:GetUnit();
							tContainerTemplate = tContainerData["containerTemplate"];
							tGroups = tContainerTemplate and tContainerTemplate["groups"];
							tSlots = tContainerTemplate and tContainerTemplate["slots"];

							VUHDO_auraDiagEmitItem(1, format("Anchor %s", tostring(tAnchorIndex)),
								"!shown", tContainer:IsShown(),
								"!enabled", tContainer:IsEnabled(),
								"unit", tContainerUnit,
								"size", VUHDO_auraDiagCompactSize(tContainerWidth, tContainerHeight),
								"last synced unit", tContainerData["lastSyncedUnit"],
								"last synced restricted", tContainerData["lastSyncedRestricted"],
								"+container suppressed", tContainerData["lastContainerSuppressed"],
								"+groups suppressed", tContainerData["groupsSuppressed"]);

							tGroupTemplateRefs = tContainerData["groupTemplateRefs"];
							tGroupKeys = tContainerData["groupKeys"];

							if tGroupTemplateRefs then
								for tGroupCnt = 1, #tGroupTemplateRefs do
									tTemplateRef = tGroupTemplateRefs[tGroupCnt];

									if tTemplateRef then
										tShouldSuppress = VUHDO_isAuraDisplaySuppressed(tTemplateRef);

										VUHDO_auraDiagEmitItem(2, format("Group %d [%s]", tGroupCnt, tostring(tGroupKeys and tGroupKeys[tGroupCnt])),
											"filter", VUHDO_escapeAuraDiagFilterString(tTemplateRef["template"] and tTemplateRef["template"]["filterString"]),
											"candidates", VUHDO_auraDiagFormatCandidateSummary(tTemplateRef["template"] and tTemplateRef["template"]["candidateFilters"], nil),
											"identity gate", VUHDO_auraDiagGetIdentityGateName(tTemplateRef["identityGate"]),
											"+compound filter", tTemplateRef["isCompoundFilterString"],
											"!suppressed", tShouldSuppress and true or false);
									end
								end
							elseif tGroups then
								for tGroupIndex, tContainerGroup in ipairs(tGroups) do
									VUHDO_auraDiagEmitItem(2, format("Group %d [%s]", tGroupIndex, tostring(tContainerGroup["key"])),
										"layout index", tContainerGroup["layout"] and tContainerGroup["layout"]["layoutIndex"],
										"filter", VUHDO_escapeAuraDiagFilterString(tContainerGroup["filterString"]),
										"candidates", VUHDO_auraDiagFormatCandidateSummary(tContainerGroup["candidateFilters"], nil),
										"max frames", tContainerGroup["maxFrameCount"]);
								end
							end

							VUHDO_dumpAuraContainerSlotDiagnostics(tButtonName, tAnchorIndex, tContainerData, tSlots, aUnit);
						else
							VUHDO_auraDiagEmitItem(1, format("Anchor %s", tostring(tAnchorIndex)), "", "no container");
						end
					end
				end

				VUHDO_dumpAuraOverlayDiagnostics(tButtonName);
				VUHDO_dumpBackgroundBarDiagnostics(tButton);
			end
		end

		VUHDO_auraDiagEmitHeader("End of Aura Diagnostics");

		return;

	end
end



