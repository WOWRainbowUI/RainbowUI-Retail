local sIsRestoredAfterDc = false;
local sPreDemoMainTankNames;
local sPreDemoPlayerTargets;

VUHDO_IN_COMBAT_RELOG = false;

VUHDO_DEBUG = { };


VUHDO_RAID = { };
local VUHDO_RAID;



--
local tUnitInfo;
function VUHDO_getOrCreateUnitInfo(aUnit)

	if not aUnit then
		return nil;
	end

	tUnitInfo = VUHDO_RAID[aUnit];

	if not tUnitInfo then
		tUnitInfo = { };
		VUHDO_RAID[aUnit] = tUnitInfo;

		VUHDO_initUnitAuraSlots(aUnit);

		VUHDO_registerUnitForEvents(aUnit);
	end

	return tUnitInfo;

end



do
	--
	local tSavedRaid;
	function VUHDO_clearAllUnitInfoSecrets()

		tSavedRaid = _G["VUHDO_RAID"];

		if not tSavedRaid then
			return;
		end

		for _, tInfo in pairs(tSavedRaid) do
			tInfo["blizzardClassColor"] = nil;
			tInfo["hasSecretClass"] = nil;
			tInfo["hasSecretHealth"] = nil;
			tInfo["hasSecretHealthMax"] = nil;
			tInfo["hasSecretPower"] = nil;
			tInfo["hasSecretName"] = nil;
			tInfo["hasSecretIdentity"] = nil;
			tInfo["hasSecretCharmed"] = nil;
			tInfo["hasSecretRaidIcon"] = nil;
			tInfo["hasSecretRange"] = nil;
			tInfo["hasSecretThreat"] = nil;

			-- secret values are written to SavedVariables as nil
			if type(tInfo["health"]) ~= "number" then
				tInfo["health"] = 0;
			end

			if type(tInfo["healthmax"]) ~= "number" then
				tInfo["healthmax"] = 0;
			end

			if type(tInfo["power"]) ~= "number" then
				tInfo["power"] = 0;
			end

			if type(tInfo["powermax"]) ~= "number" then
				tInfo["powermax"] = 0;
			end

			if not tInfo["name"] then
				tInfo["hasSecretIdentity"] = true;
				tInfo["fullName"] = nil;
			end
		end

		return;

	end
end



VUHDO_RAID_NAMES = { };
local VUHDO_RAID_NAMES = VUHDO_RAID_NAMES;

VUHDO_RAID_FULL_NAMES = { };
local VUHDO_RAID_FULL_NAMES = VUHDO_RAID_FULL_NAMES;

VUHDO_RAID_NAME_COUNTS = { };
local VUHDO_RAID_NAME_COUNTS = VUHDO_RAID_NAME_COUNTS;

VUHDO_GROUPS = { };
local VUHDO_GROUPS = VUHDO_GROUPS;

VUHDO_RAID_GUIDS = { };
local VUHDO_RAID_GUIDS = VUHDO_RAID_GUIDS;

VUHDO_EMERGENCIES = { };
local VUHDO_EMERGENCIES = VUHDO_EMERGENCIES;

VUHDO_CLUSTER_BASE_RAID = { };
local VUHDO_CLUSTER_BASE_RAID = VUHDO_CLUSTER_BASE_RAID;

VUHDO_PLAYER_TARGETS = { };

local VUHDO_IS_SUSPICIOUS_ROSTER = false;

local VUHDO_RAID_SORTED = { };
local VUHDO_MAINTANKS = { };
local VUHDO_INTERNAL_TOGGLES = { };
local VUHDO_PANEL_UNITS = { };
setmetatable(VUHDO_PANEL_UNITS, VUHDO_META_NEW_ARRAY);

-- TODO: make local
VUHDO_BOSS_UNITS = { };

for i = 1, VUHDO_MAX_BOSS_FRAMES do -- FIXME: Blizzard forgot to update the MAX_BOSS_FRAMES constant for 9.2
	local tBossUnitId = format("boss%d", i);

	VUHDO_BOSS_UNITS[tBossUnitId] = true;
end

VUHDO_PLAYER_CLASS = nil;
VUHDO_PLAYER_NAME = nil;
VUHDO_PLAYER_FULL_NAME = nil;
VUHDO_PLAYER_RAID_ID = nil;
VUHDO_PLAYER_GROUP = nil;

-- Backdrops
BACKDROP_VUHDO_TOOLTIP = {
	bgFile = "Interface\\Tooltips\\UI-Tooltip-Background", 
	edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
	tile = true,
	tileSize = 8,
	edgeSize = 8,
	insets = { left = 3, right = 3, top = 3, bottom = 3 },
};

-- BURST CACHE ---------------------------------------------------
local VUHDO_CONFIG;
local VUHDO_PET_2_OWNER;
local VUHDO_OWNER_2_PET;

local VUHDO_getUnitIds;
local VUHDO_getUnitNo;
local VUHDO_isInRange;
local VUHDO_isUnitRangeCheckable;
local VUHDO_isUnitRangeEventDriven;
local VUHDO_getBlizzardClassColorMixin;
local VUHDO_determineAura;
local VUHDO_getUnitGroup;
local VUHDO_tableUniqueAdd;
local VUHDO_getTargetUnit;
local VUHDO_updateHealthBarsFor;
local VUHDO_initHealthBarsFor;
local VUHDO_getUnitButtons;
local VUHDO_invalidateUnitBouquetChangeStates;
local VUHDO_trimInspected;

local VUHDO_getPlayerRaidUnit;
local VUHDO_isConfigDemoUsers;
local VUHDO_updateBouquetsForEvent;
local VUHDO_resetClusterCoordDeltas;
local VUHDO_getUnitZoneName;
local VUHDO_isModelInPanel;
local VUHDO_isAltPowerActive;
local VUHDO_isUnitDead;
local VUHDO_isModelConfigured;
local VUHDO_determineRole;
local VUHDO_getUnitHealthPercent;
local VUHDO_isUnitInModelIterative;
local VUHDO_isUnitInPanel;
local VUHDO_initDynamicPanelModels;
local VUHDO_updateBuffRaidGroup;
local VUHDO_cleanupSpellTraceForUnit;
local VUHDO_syncAuraContainersForUnit;

local VUHDO_unregisterUnitForEvents;
local VUHDO_unregisterAllUnitEventFrames;

local GetRaidTargetIndex = GetRaidTargetIndex;
local UnitExists = UnitExists;
local UnitHealth = UnitHealth;
local GetUnitTotalModifiedMaxHealthPercent = GetUnitTotalModifiedMaxHealthPercent;
-- Disable local alias so function can be overloaded by Velhari Health Fix addon
--local UnitHealthMax = UnitHealthMax; 
local UnitIsAFK = UnitIsAFK;
local UnitIsConnected = UnitIsConnected;
local InChatMessagingLockdown = C_ChatInfo and C_ChatInfo.InChatMessagingLockdown;
local UnitIsCharmed = UnitIsCharmed;
local UnitInRaid = UnitInRaid;
local UnitHasVehicleUI = UnitHasVehicleUI;
local UnitTargetsVehicleInRaidUI = UnitTargetsVehicleInRaidUI;
local UnitCanAttack = UnitCanAttack;
local UnitInRange = UnitInRange;
local GetNumGroupMembers = GetNumGroupMembers;
local UnitName = UnitName;
local GetUnitName = GetUnitName;
local UnitPower = UnitPower;
local gsub = string.gsub;
local UnitPowerMax = UnitPowerMax;
local UnitThreatSituation = UnitThreatSituation;
local UnitClass = UnitClass;
local UnitPowerType = UnitPowerType;
local UnitHasVehicleUI = UnitHasVehicleUI;
local UnitGroupRolesAssigned = UnitGroupRolesAssigned;
local GetRaidRosterInfo = GetRaidRosterInfo;
local InCombatLockdown = InCombatLockdown;
local IsInRaid = IsInRaid;
local table = table;
local UnitGUID = UnitGUID;
local UnitIsUnit = UnitIsUnit;
local tinsert = tinsert;
local tremove = tremove;
local strfind = strfind;
--local VUHDO_PANEL_MODELS;
local GetTime = GetTime;
local pairs = pairs;
local ipairs = ipairs;
local twipe = table.wipe;
local tsort = table.sort;
local _;

local sTrigger;
local sCurrentMode;
local sSecretsEnabled = VUHDO_SECRETS_ENABLED;
local sPrivateTankKeyMigrations = { };
local sPrivateTankNameMatches = { };



--
function VUHDO_getEffectiveMode()

	-- FIXME: operation modes other than neutral are not working post Midnight restrictions
	return VUHDO_MODE_NEUTRAL;

end



--
function VUHDO_vuhdoInitLocalOverrides()

	VUHDO_CONFIG = _G["VUHDO_CONFIG"];
	VUHDO_RAID = _G["VUHDO_RAID"];
	VUHDO_PET_2_OWNER = _G["VUHDO_PET_2_OWNER"];
	VUHDO_OWNER_2_PET = _G["VUHDO_OWNER_2_PET"];
	VUHDO_getUnitIds = _G["VUHDO_getUnitIds"];
	VUHDO_getUnitNo = _G["VUHDO_getUnitNo"];
	VUHDO_isInRange = _G["VUHDO_isInRange"];
	VUHDO_isUnitRangeCheckable = _G["VUHDO_isUnitRangeCheckable"];
	VUHDO_isUnitRangeEventDriven = _G["VUHDO_isUnitRangeEventDriven"];
	VUHDO_getBlizzardClassColorMixin = _G["VUHDO_getBlizzardClassColorMixin"];
	VUHDO_determineAura = _G["VUHDO_determineAura"];
	VUHDO_getUnitGroup = _G["VUHDO_getUnitGroup"];
	VUHDO_updateHealthBarsFor = _G["VUHDO_updateHealthBarsFor"];
	VUHDO_initHealthBarsFor = _G["VUHDO_initHealthBarsFor"];
	VUHDO_getUnitButtons = _G["VUHDO_getUnitButtons"];
	VUHDO_invalidateUnitBouquetChangeStates = _G["VUHDO_invalidateUnitBouquetChangeStates"];
	VUHDO_tableUniqueAdd = _G["VUHDO_tableUniqueAdd"];
	VUHDO_trimInspected = _G["VUHDO_trimInspected"];
	VUHDO_getTargetUnit = _G["VUHDO_getTargetUnit"];
	VUHDO_isModelInPanel = _G["VUHDO_isModelInPanel"];
	VUHDO_isAltPowerActive = _G["VUHDO_isAltPowerActive"];
	VUHDO_isUnitDead = _G["VUHDO_isUnitDead"];
	VUHDO_getPlayerRaidUnit = _G["VUHDO_getPlayerRaidUnit"];
	VUHDO_isModelConfigured = _G["VUHDO_isModelConfigured"];
	VUHDO_isUnitInModelIterative = _G["VUHDO_isUnitInModelIterative"];
	VUHDO_isUnitInPanel = _G["VUHDO_isUnitInPanel"];
	VUHDO_initDynamicPanelModels = _G["VUHDO_initDynamicPanelModels"];
	VUHDO_updateBuffRaidGroup = _G["VUHDO_updateBuffRaidGroup"];

	--VUHDO_PANEL_MODELS = _G["VUHDO_PANEL_MODELS"];
	VUHDO_determineRole = _G["VUHDO_determineRole"];
	VUHDO_getUnitHealthPercent = _G["VUHDO_getUnitHealthPercent"];
	VUHDO_isConfigDemoUsers = _G["VUHDO_isConfigDemoUsers"];
	VUHDO_updateBouquetsForEvent = _G["VUHDO_updateBouquetsForEvent"];
	VUHDO_resetClusterCoordDeltas = _G["VUHDO_resetClusterCoordDeltas"];
	VUHDO_getUnitZoneName = _G["VUHDO_getUnitZoneName"];
	VUHDO_cleanupSpellTraceForUnit = _G["VUHDO_cleanupSpellTraceForUnit"];
	VUHDO_syncAuraContainersForUnit = _G["VUHDO_deferSyncAuraContainersForUnit"];
	VUHDO_initUnitAuraSlots = _G["VUHDO_initUnitAuraSlots"];
	VUHDO_unregisterUnitForEvents = _G["VUHDO_unregisterUnitForEvents"];
	VUHDO_unregisterAllUnitEventFrames = _G["VUHDO_unregisterAllUnitEventFrames"];

	VUHDO_INTERNAL_TOGGLES = _G["VUHDO_INTERNAL_TOGGLES"];
	VUHDO_PANEL_UNITS = _G["VUHDO_PANEL_UNITS"];

	sTrigger = VUHDO_CONFIG["EMERGENCY_TRIGGER"];
	sCurrentMode = VUHDO_getEffectiveMode();

	VUHDO_DEFAULT_PROFILE = _G["VUHDO_DEFAULT_PROFILE"];
	VUHDO_DEFAULT_LAYOUT = _G["VUHDO_DEFAULT_LAYOUT"];

	return;

end

----------------------------------------------------

local VUHDO_UNIT_AFK_DC = { };



--
local tNameCount;
local function VUHDO_updateAllRaidNames()

	twipe(VUHDO_RAID_NAMES);
	twipe(VUHDO_RAID_FULL_NAMES);
	twipe(VUHDO_RAID_NAME_COUNTS);

	for tUnit, tInfo in pairs(VUHDO_RAID) do
		if not VUHDO_isSpecialUnit(tUnit) and not tInfo["hasSecretIdentity"] then
			-- ensure not to overwrite a player name with a pet's identical name
			if not VUHDO_RAID_NAMES[tInfo["name"]] or not tInfo["isPet"] then
				VUHDO_RAID_NAMES[tInfo["name"]] = tUnit;
			end

			if tInfo["fullName"] and (not VUHDO_RAID_FULL_NAMES[tInfo["fullName"]] or not tInfo["isPet"]) then
				VUHDO_RAID_FULL_NAMES[tInfo["fullName"]] = tUnit;
			end

			if not tInfo["isPet"] and tInfo["name"] then
				tNameCount = VUHDO_RAID_NAME_COUNTS[tInfo["name"]] or 0;

				VUHDO_RAID_NAME_COUNTS[tInfo["name"]] = tNameCount + 1;
			end
		end
	end

	VUHDO_resetNameTextCache();

	return;

end



--
local function VUHDO_isValidEmergency(anInfo)

	if anInfo["isPet"] or anInfo["dead"] or not anInfo["connected"] or (not anInfo["hasSecretCharmed"] and anInfo["charmed"]) then
		return false;
	end

	if anInfo["hasSecretRange"] then
		return true;
	end

	return anInfo["range"];

end



--
local function VUHDO_setTopEmergencies(aMaxAnz)
	twipe(VUHDO_EMERGENCIES);
	for tIndex, tUnit in ipairs(VUHDO_RAID_SORTED) do
		VUHDO_EMERGENCIES[tUnit] = tIndex;
		if tIndex == aMaxAnz then return; end
	end
end



--
local VUHDO_EMERGENCY_SORTERS = {
	[VUHDO_MODE_EMERGENCY_MOST_MISSING]
		= function(aUnit, anotherUnit)
				return VUHDO_RAID[aUnit]["healthmax"] - VUHDO_RAID[aUnit]["health"]
							> VUHDO_RAID[anotherUnit]["healthmax"] - VUHDO_RAID[anotherUnit]["health"];
			end,

	[VUHDO_MODE_EMERGENCY_PERC]
		= function(aUnit, anotherUnit)
					return VUHDO_RAID[aUnit]["health"] / VUHDO_RAID[aUnit]["healthmax"]
								< VUHDO_RAID[anotherUnit]["health"] / VUHDO_RAID[anotherUnit]["healthmax"];
			end,

	[VUHDO_MODE_EMERGENCY_LEAST_LEFT]
		= function(aUnit, anotherUnit)
				return VUHDO_RAID[aUnit]["health"] < VUHDO_RAID[anotherUnit]["health"];
			end,
}



--
local function VUHDO_sortEmergencies()

	-- FIXME: emergency mode degraded - disabled when secrets detected
	if sSecretsEnabled then
		twipe(VUHDO_EMERGENCIES);

		return;
	end

	twipe(VUHDO_RAID_SORTED);

	for tUnit, tInfo in pairs(VUHDO_RAID) do
		if not VUHDO_isSpecialUnit(tUnit) 
			and VUHDO_getUnitHealthPercent(tInfo) < sTrigger and VUHDO_isValidEmergency(tInfo) then

			VUHDO_RAID_SORTED[#VUHDO_RAID_SORTED + 1] = tUnit;
 		end
	end

	tsort(VUHDO_RAID_SORTED, VUHDO_EMERGENCY_SORTERS[sCurrentMode]);
	VUHDO_setTopEmergencies(VUHDO_CONFIG["MAX_EMERGENCIES"]);

	return;

end



-- Avoid reordering sorting by max-health if someone dies or gets offline
local tEmptyInfo = {};
local function VUHDO_getUnitSortMaxHp(aUnit)
	return VUHDO_RAID[aUnit][
		((VUHDO_RAID[aUnit] or tEmptyInfo)["sortMaxHp"] ~= nil and InCombatLockdown())
			and "sortMaxHp" or "healthmax"
	];
end



--
local tIsAfk;
local tIsConnected;
local tInChatLockdown;
local function VUHDO_updateAfkDc(aUnit)
	tIsConnected = UnitIsConnected(aUnit);

	tInChatLockdown = InChatMessagingLockdown();

	if tInChatLockdown then
		tIsAfk = false;
	else
		tIsAfk = UnitIsAFK(aUnit);
	end

	if tIsAfk or not tIsConnected then
		if not VUHDO_UNIT_AFK_DC[aUnit] then VUHDO_UNIT_AFK_DC[aUnit] = GetTime(); end
	else
		VUHDO_UNIT_AFK_DC[aUnit] = nil;
	end

	return tIsAfk, tIsConnected, VUHDO_RAID[aUnit] ~= nil and tIsConnected ~= VUHDO_RAID[aUnit]["connected"];
end



--
function VUHDO_getAfkDcTime(aUnit)
	return VUHDO_UNIT_AFK_DC[aUnit];
end



--
function VUHDO_invalidateUnitVisuals(aUnit, anIsFullRefreshPending)

	if not aUnit then
		return;
	end

	if sSecretsEnabled then
		VUHDO_hideAurasForUnit(aUnit);
	else
		VUHDO_removeHots(aUnit);
		VUHDO_removeAllDebuffIcons(aUnit);
	end

	VUHDO_clearUnitAuraCache(aUnit);

	if VUHDO_INTERNAL_TOGGLES and VUHDO_INTERNAL_TOGGLES[37] and VUHDO_CONFIG and VUHDO_CONFIG["SHOW_SPELL_TRACE"] then
		VUHDO_cleanupSpellTraceForUnit(aUnit);
	end

	if anIsFullRefreshPending and VUHDO_getUnitButtons(aUnit) then
		VUHDO_invalidateUnitBouquetChangeStates(aUnit);
	else
		VUHDO_initEventBouquetsFor(aUnit);
	end

	return;

end



do
	--
	local function VUHDO_setUnitDeadState(aUnit, anInfo, anIsDead)

		if anInfo["dead"] == anIsDead then
			return;
		end

		if not anIsDead then
			VUHDO_setUnitInfoHealthMax(anInfo, UnitHealthMax(aUnit));
		end

		anInfo["dead"] = anIsDead;

		if VUHDO_getUnitButtons(aUnit) then
			VUHDO_updateHealthBarsFor(aUnit, 10); -- VUHDO_UPDATE_ALIVE
		else
			VUHDO_updateBouquetsForEvent(aUnit, 10); -- VUHDO_UPDATE_ALIVE
		end

		VUHDO_syncAuraContainersForUnit(aUnit);

		return;

	end



	-- Sets a Member info into raid array
	local tUnitId;
	local tIsPet;
	local tClassName;
	local tPowerType;
	local tIsAfk, tIsConnected;
	local tLocalClass;
	local tIsDead;
	local tClassId;
	local tInfo;
	local tNewHealth;
	local tName, tRealm;
	local tIsDcChange;
	local tOwner;
	local tUnitCharmed;
	local tManaMax;
	function VUHDO_setHealth(aUnit, aMode)

		tInfo = VUHDO_RAID[aUnit];

		if VUHDO_isSpecialUnit(aUnit) and not UnitExists(aUnit) then
			return;
		end

		tUnitId = VUHDO_getUnitIds();
		tOwner = VUHDO_PET_2_OWNER[aUnit];
		tIsPet = tOwner ~= nil;

		if strfind(aUnit, tUnitId, 1, true) or tIsPet or aUnit == "player" or VUHDO_isSpecialUnit(aUnit) then
			tIsDead = VUHDO_isUnitDead(aUnit);

			if tIsDead then
				-- mode 1 callers always follow with a full mode 1 bouquet refresh
				VUHDO_invalidateUnitVisuals(aUnit, 1 == aMode);
			end

			if 1 == aMode then -- VUHDO_UPDATE_ALL
				tLocalClass, tClassName = UnitClass(aUnit);
				tPowerType = UnitPowerType(aUnit);
				tIsAfk, tIsConnected, _ = VUHDO_updateAfkDc(aUnit);

				tInfo = VUHDO_getOrCreateUnitInfo(aUnit);

				tInfo["ownerUnit"] = tOwner;

				if tIsPet then
					if VUHDO_USER_CLASS_COLORS["petClassColor"] and VUHDO_RAID[tInfo["ownerUnit"]] then
						tClassId = VUHDO_RAID[tInfo["ownerUnit"]]["classId"] or VUHDO_ID_PETS;
					else
						tClassId = VUHDO_ID_PETS;
					end

					tInfo["hasSecretClass"] = false;
					tInfo["blizzardClassColor"] = nil;
				elseif sSecretsEnabled and issecretvalue(tClassName) then
					tClassId = nil;

					tInfo["hasSecretClass"] = true;
					tInfo["blizzardClassColor"] = VUHDO_getBlizzardClassColorMixin(tClassName, tInfo["blizzardClassColor"]);
				else
					tClassId = VUHDO_CLASS_IDS[tClassName];

					tInfo["hasSecretClass"] = false;
					tInfo["blizzardClassColor"] = nil;
				end

				tName, tRealm = UnitName(aUnit);

				VUHDO_setUnitInfoHealthMax(tInfo, UnitHealthMax(aUnit));

				tInfo["health"] = UnitHealth(aUnit);

				if sSecretsEnabled then
					tInfo["hasSecretHealth"] = issecretvalue(tInfo["health"]);
				else
					tInfo["hasSecretHealth"] = false;
				end

				tInfo["name"] = tName;

				if sSecretsEnabled then
					tInfo["hasSecretName"] = issecretvalue(tName);
					tInfo["hasSecretIdentity"] = issecretvalue(tName) or issecretvalue(tRealm);
				else
					tInfo["hasSecretName"] = false;
					tInfo["hasSecretIdentity"] = false;
				end

				if tInfo["hasSecretIdentity"] then
					tInfo["fullName"] = nil;
				else
					tInfo["fullName"] = VUHDO_buildUnitFullName(tName, tRealm);
				end

				if sSecretsEnabled and issecretvalue(tRealm) then
					tInfo["nameSuffix"] = tRealm;
				elseif tRealm and tRealm ~= "" then
					tInfo["nameSuffix"] = tRealm;
				else
					tInfo["nameSuffix"] = nil;
				end

				tInfo["number"] = VUHDO_getUnitNo(aUnit);
				tInfo["unit"] = aUnit;
				tInfo["guid"] = UnitGUID(aUnit);
				tInfo["class"] = tClassName;
				tInfo["range"] = VUHDO_isInRange(aUnit, true);

				if sSecretsEnabled then
					tInfo["hasSecretRange"] = issecretvalue(tInfo["range"]);
				else
					tInfo["hasSecretRange"] = false;
				end

				tInfo["debuff"], tInfo["debuffName"] = VUHDO_determineAura(aUnit);
				tInfo["isPet"] = tIsPet;
				tInfo["powertype"] = tonumber(tPowerType);
				tInfo["power"] = UnitPower(aUnit);
				tInfo["powermax"] = UnitPowerMax(aUnit);

				tManaMax = UnitPowerMax(aUnit, VUHDO_UNIT_POWER_MANA);

				if sSecretsEnabled and issecretvalue(tManaMax) then
					tInfo["hasMana"] = VUHDO_UNIT_POWER_MANA == tInfo["powertype"];
				else
					tInfo["hasMana"] = tManaMax > 0;
				end

				if sSecretsEnabled then
					tInfo["hasSecretPower"] = issecretvalue(tInfo["power"]) or issecretvalue(tInfo["powermax"]);
				else
					tInfo["hasSecretPower"] = false;
				end

				tInfo["canAttack"] = UnitCanAttack("player", aUnit);

				tUnitCharmed = UnitIsCharmed(aUnit);

				if sSecretsEnabled and issecretvalue(tUnitCharmed) then
					if not tIsDead and tInfo["canAttack"] then
						tInfo["hasSecretCharmed"] = true;
						tInfo["secretCharmed"] = tUnitCharmed;
						tInfo["charmed"] = false;
					else
						tInfo["hasSecretCharmed"] = false;
						tInfo["secretCharmed"] = nil;
						tInfo["charmed"] = false;
					end
				else
					tInfo["hasSecretCharmed"] = false;
					tInfo["secretCharmed"] = nil;
					tInfo["charmed"] = tUnitCharmed and tInfo["canAttack"];
				end

				tInfo["aggro"] = false;
				tInfo["group"] = VUHDO_getUnitGroup(aUnit, tIsPet);
				tInfo["dead"] = tIsDead;
				tInfo["afk"] = tIsAfk;
				tInfo["connected"] = tIsConnected;
				tInfo["threat"] = UnitThreatSituation(aUnit) or 0;
				tInfo["threatPerc"] = 0;
				tInfo["isVehicle"] = UnitHasVehicleUI(aUnit);
				tInfo["petUnit"] = VUHDO_OWNER_2_PET[aUnit];
				tInfo["targetUnit"] = VUHDO_getTargetUnit(aUnit);
				tInfo["classId"] = tClassId;
				tInfo["sortMaxHp"] = VUHDO_getUnitSortMaxHp(aUnit);
				tInfo["role"] = VUHDO_determineRole(aUnit);
				tInfo["healthLossPerc"] = GetUnitTotalModifiedMaxHealthPercent(aUnit);
				tInfo["raidIcon"] = GetRaidTargetIndex(aUnit);

				if sSecretsEnabled then
					tInfo["hasSecretRaidIcon"] = issecretvalue(tInfo["raidIcon"]);
				else
					tInfo["hasSecretRaidIcon"] = false;
				end

				tInfo["visible"] = UnitIsVisible(aUnit); -- Reihenfolge beachten
				tInfo["zone"], tInfo["map"] = VUHDO_getUnitZoneName(aUnit); -- ^^

				if "player" == aUnit or "pet" == aUnit or not VUHDO_isUnitRangeCheckable(aUnit) then
					tInfo["baseRange"] = true;
				else
					tInfo["baseRange"] = UnitInRange(aUnit);
				end

				tInfo["isEventRange"] = VUHDO_isUnitRangeEventDriven(aUnit);

				tInfo["isAltPower"] = VUHDO_isAltPowerActive(aUnit);
				--[[tInfo["missbuff"] = nil;
				tInfo["mibucateg"] = nil;
				tInfo["mibuvariants"] = nil;]]

				if tInfo["hasSecretName"] or tInfo["hasSecretClass"] then
					tInfo["className"] = "";
				elseif sSecretsEnabled and issecretvalue(tLocalClass) then
					tInfo["className"] = "";
				elseif tLocalClass == tName then
					tInfo["className"] = UnitCreatureType(aUnit) or "";
				else
					tInfo["className"] = tLocalClass or "";
				end

				if not VUHDO_isSpecialUnit(aUnit) and not tInfo["hasSecretIdentity"] then
					if not tIsPet and tInfo["fullName"] and tInfo["fullName"] == tName and VUHDO_RAID_NAMES[tName] then
						VUHDO_IS_SUSPICIOUS_ROSTER = true;
					end

					-- ensure not to overwrite a player name with a pet's identical name
					if not VUHDO_RAID_NAMES[tName] or not tIsPet then
						VUHDO_RAID_NAMES[tName] = aUnit;
					end

					if tInfo["fullName"] and (not VUHDO_RAID_FULL_NAMES[tInfo["fullName"]] or not tIsPet) then
						VUHDO_RAID_FULL_NAMES[tInfo["fullName"]] = aUnit;
					end
				end

			elseif tInfo then
				tIsAfk, tInfo["connected"], tIsDcChange = VUHDO_updateAfkDc(aUnit);

				if tIsDcChange then
					VUHDO_updateBouquetsForEvent(aUnit, 19); -- VUHDO_UPDATE_DC
				end

				if 2 == aMode then -- VUHDO_UPDATE_HEALTH
					tNewHealth = UnitHealth(aUnit);

					if not sSecretsEnabled and not tIsDead and tInfo["health"] > 0 then
						tInfo["lifeLossPerc"] = tNewHealth / tInfo["health"];
					end

					tInfo["health"] = tNewHealth;

					if sSecretsEnabled then
						tInfo["hasSecretHealth"] = issecretvalue(tInfo["health"]);

						if not tInfo["hasSecretHealthMax"] and (not tInfo["healthmax"] or tInfo["healthmax"] <= 0) then
							VUHDO_setUnitInfoHealthMax(tInfo, UnitHealthMax(aUnit));
						end
					else
						tInfo["hasSecretHealth"] = false;

						if not tInfo["healthmax"] or tInfo["healthmax"] <= 0 then
							VUHDO_setUnitInfoHealthMax(tInfo, UnitHealthMax(aUnit));
						end

						tInfo["hasSecretHealthMax"] = false;
					end

				elseif 3 == aMode then -- VUHDO_UPDATE_HEALTH_MAX
					VUHDO_setUnitInfoHealthMax(tInfo, UnitHealthMax(aUnit));

					tInfo["sortMaxHp"] = VUHDO_getUnitSortMaxHp(aUnit);
					tInfo["healthLossPerc"] = GetUnitTotalModifiedMaxHealthPercent(aUnit);

				elseif VUHDO_UPDATE_HEALTH_LOSS == aMode then -- VUHDO_UPDATE_HEALTH_LOSS
					if UnitExists(aUnit) then
						tInfo["healthLossPerc"] = GetUnitTotalModifiedMaxHealthPercent(aUnit);
					end

				elseif 6 == aMode then -- VUHDO_UPDATE_AFK
					tInfo["afk"] = tIsAfk;
				end

				VUHDO_setUnitDeadState(aUnit, tInfo, tIsDead);
			end
		end
	end
end
local VUHDO_setHealth = VUHDO_setHealth;



--
local function VUHDO_setHealthSafe(aUnit, aMode)

	if UnitExists(aUnit) then
		VUHDO_setHealth(aUnit, aMode);
	end

end



-- Callback for UNIT_HEALTH / UNIT_MAXHEALTH events
local tOwner;
local tIsPet;
function VUHDO_updateHealth(aUnit, aMode)

	-- as of patch 7.1 we are seeing empty units on health related events
	if not aUnit then
		return;
	end

	tIsPet = VUHDO_RAID[aUnit] and VUHDO_RAID[aUnit]["isPet"];

	if not tIsPet or VUHDO_INTERNAL_TOGGLES[26] then -- VUHDO_UPDATE_PETS  -- Enth„lt nur Pets als eigene Balken, vehicles werden ?ber owner dargestellt s.unten
		VUHDO_setHealth(aUnit, aMode);
		VUHDO_updateHealthBarsFor(aUnit, aMode);
	end

	if tIsPet then -- Vehikel?
		tOwner = VUHDO_RAID[aUnit]["ownerUnit"];

		-- tOwner may not be present when leaving a vehicle
		if VUHDO_RAID[tOwner] and VUHDO_RAID[tOwner]["isVehicle"] then
			VUHDO_setHealth(tOwner, aMode);
			VUHDO_updateHealthBarsFor(tOwner, aMode);
		end
	end

	if 1 ~= sCurrentMode -- VUHDO_MODE_NEUTRAL
		and (2 == aMode or 3 == aMode) then -- VUHDO_UPDATE_HEALTH -- VUHDO_UPDATE_HEALTH_MAX
		-- Remove old emergencies
		VUHDO_FORCE_RESET = true;

		for tUnit, _ in pairs(VUHDO_EMERGENCIES) do
			VUHDO_updateHealthBarsFor(tUnit, 11); -- VUHDO_UPDATE_EMERGENCY
		end

		if not sSecretsEnabled then
			VUHDO_sortEmergencies();
		end

		-- Set new Emergencies
		VUHDO_FORCE_RESET = false;

		for tUnit, _ in pairs(VUHDO_EMERGENCIES) do
			VUHDO_updateHealthBarsFor(tUnit, 11); -- VUHDO_UPDATE_EMERGENCY
		end
	end

	return;

end



--
local tIcon;
function VUHDO_updateAllRaidTargetIndices()

	for tUnit, tInfo in pairs(VUHDO_RAID) do
		tIcon = GetRaidTargetIndex(tUnit);

		if sSecretsEnabled and (issecretvalue(tIcon) or issecretvalue(tInfo["raidIcon"])) then
			tInfo["raidIcon"] = tIcon;
			tInfo["hasSecretRaidIcon"] = issecretvalue(tIcon);

			VUHDO_updateBouquetsForEvent(tUnit, 24); -- VUHDO_UPDATE_RAID_TARGET
		elseif tInfo["raidIcon"] ~= tIcon then
			tInfo["raidIcon"] = tIcon;
			tInfo["hasSecretRaidIcon"] = false;

			VUHDO_updateBouquetsForEvent(tUnit, 24); -- VUHDO_UPDATE_RAID_TARGET
		end
	end

	return;

end



-- Add to groups 1-8
local function VUHDO_addUnitToGroup(aUnit, aGroupNum)

	if "player" ~= aUnit or not VUHDO_CONFIG["OMIT_SELF"] then
		if not VUHDO_CONFIG["OMIT_OWN_GROUP"] or aGroupNum ~= VUHDO_PLAYER_GROUP then
			tinsert(VUHDO_GROUPS[aGroupNum] or {}, aUnit);
		end

		if VUHDO_PLAYER_GROUP == aGroupNum then tinsert(VUHDO_GROUPS[10], aUnit); end -- VUHDO_ID_GROUP_OWN
	end

	return;

end



--
local function VUHDO_addUnitToClass(aUnit, aClassId)

	if ("player" ~= aUnit or not VUHDO_CONFIG["OMIT_SELF"]) and aClassId then
		tinsert(VUHDO_GROUPS[aClassId], aUnit);
	end

	return;

end



--
local function VUHDO_removeUnitFromRaidGroups(aUnit)
	for tModelId, tAllUnits in pairs(VUHDO_GROUPS) do
		if tModelId ~= 41 and tModelId ~= 42 and tModelId ~= 43 and tModelId ~= 44 then  -- VUHDO_ID_MAINTANKS -- VUHDO_ID_PRIVATE_TANKS -- VUHDO_ID_MAIN_ASSISTS -- VUHDO_ID_BOSSES
			for tIndex, tUnit in pairs(tAllUnits) do
				if tUnit == aUnit then
					tremove(tAllUnits, tIndex);
				end
			end
		end
	end
end



--
local function VUHDO_removeSpecialFromAllRaidGroups()
	for tUnit, _ in pairs(VUHDO_RAID) do
		if VUHDO_CONFIG["OMIT_MAIN_TANKS"] and VUHDO_isModelConfigured(41) and VUHDO_isUnitInModelIterative(tUnit, 41) then -- VUHDO_ID_MAINTANKS
			VUHDO_removeUnitFromRaidGroups(tUnit); -- VUHDO_ID_MAINTANKS
		elseif VUHDO_CONFIG["OMIT_PLAYER_TARGETS"] and VUHDO_isModelConfigured(42) and VUHDO_isUnitInModelIterative(tUnit, 42) then -- VUHDO_ID_PRIVATE_TANKS
			VUHDO_removeUnitFromRaidGroups(tUnit); -- VUHDO_ID_PRIVATE_TANKS
		elseif VUHDO_CONFIG["OMIT_MAIN_ASSIST"] and VUHDO_isModelConfigured(43) and VUHDO_isUnitInModelIterative(tUnit, 43) then -- VUHDO_ID_MAIN_ASSISTS
			VUHDO_removeUnitFromRaidGroups(tUnit); -- VUHDO_ID_MAIN_ASSISTS
		elseif VUHDO_isModelConfigured(44) and VUHDO_isUnitInModelIterative(tUnit, 44) then -- VUHDO_ID_BOSSES
			VUHDO_removeUnitFromRaidGroups(tUnit); -- VUHDO_ID_BOSSES
		end
	end
end



--
local tRole;
local function VUHDO_addUnitToSpecial(aUnit)
	if VUHDO_CONFIG["OMIT_DFT_MTS"] and "TANK" == (UnitGroupRolesAssigned(aUnit)) then
		tinsert(VUHDO_GROUPS[41], aUnit); -- VUHDO_ID_MAINTANKS
		return;
	end

	if not IsInRaid() then return; end

	_, _, _, _, _, _, _, _, _, tRole = GetRaidRosterInfo(VUHDO_RAID[aUnit]["number"]);
	if "MAINTANK" == tRole then tinsert(VUHDO_GROUPS[41], aUnit); -- VUHDO_ID_MAINTANKS
	elseif "MAINASSIST" == tRole then tinsert(VUHDO_GROUPS[43], aUnit); end -- VUHDO_ID_MAIN_ASSISTS
end



--
local function VUHDO_addUnitToCtraMainTanks()
	local tUnit;

	for tCnt = 1, 8 do -- VUHDO_MAX_MTS
		tUnit = VUHDO_MAINTANKS[tCnt];
		if tUnit then VUHDO_tableUniqueAdd(VUHDO_GROUPS[41], tUnit); end -- VUHDO_ID_MAINTANKS
	end
end



do
	--
	local tName;
	local tCount;
	function VUHDO_buildUnitFullName(aName, aSecondPart)

		if not aName or aName == "" then
			return nil;
		end

		if sSecretsEnabled and (issecretvalue(aName) or issecretvalue(aSecondPart)) then
			return nil;
		end

		if aSecondPart and aSecondPart ~= "" then
			return aName .. "-" .. aSecondPart;
		end

		return aName;

	end



	--
	function VUHDO_rosterHasAnySecretIdentity()

		for tUnit, tInfo in pairs(VUHDO_RAID) do
			if tInfo["hasSecretIdentity"] then
				return true;
			end
		end

		return false;

	end



	--
	function VUHDO_getUnitIdentityKey(aInfo)

		if not aInfo or aInfo["hasSecretIdentity"] then
			return nil;
		end

		if aInfo["fullName"] then
			return aInfo["fullName"];
		end

		return aInfo["name"];

	end



	--
	function VUHDO_normalizePlayerName(aName)

		if not aName or aName == "" then
			return nil;
		end

		if sSecretsEnabled and issecretvalue(aName) then
			return nil;
		end

		tName = aName;

		if VUHDO_SURNAME_CAPABILITY and VUHDO_SURNAME_SEPARATOR and VUHDO_SURNAME_SEPARATOR ~= "" then
			tName = gsub(tName, VUHDO_SURNAME_SEPARATOR, "-");
		end

		return tName;

	end



	--
	function VUHDO_resolveUnitByName(aToken)

		if not aToken or aToken == "" then
			return nil;
		end

		tName = VUHDO_normalizePlayerName(aToken);

		if tName and VUHDO_RAID_FULL_NAMES[tName] then
			return VUHDO_RAID_FULL_NAMES[tName];
		end

		if VUHDO_RAID_FULL_NAMES[aToken] then
			return VUHDO_RAID_FULL_NAMES[aToken];
		end

		twipe(sPrivateTankNameMatches);

		tCount = 0;

		for tUnit, tInfo in pairs(VUHDO_RAID) do
			if not VUHDO_isSpecialUnit(tUnit) and not tInfo["isPet"] and not tInfo["hasSecretIdentity"] then
				if tInfo["name"] == aToken or tInfo["fullName"] == aToken or tInfo["fullName"] == tName then
					tCount = tCount + 1;

					tinsert(sPrivateTankNameMatches, tInfo["fullName"] or tInfo["name"]);

					if 1 == tCount then
						tName = tUnit;
					end
				end
			end
		end

		if 1 == tCount then
			return tName;
		end

		if tCount > 1 then
			return nil, sPrivateTankNameMatches;
		end

		return nil;

	end



	--
	function VUHDO_getUnitExternalName(aUnit)

		tName = GetUnitName(aUnit, true);

		if not tName or tName == "" then
			tName = VUHDO_getUnitIdentityKey(VUHDO_RAID[aUnit]);
		end

		if sSecretsEnabled and tName and issecretvalue(tName) then
			return nil;
		end

		return tName;

	end



	--
	function VUHDO_getUnitByPrivateTankName(aToken)

		return VUHDO_resolveUnitByName(aToken);

	end

end



--
local tPrivateTankInfo;
function VUHDO_getPrivateTankKey(aUnit)

	tPrivateTankInfo = VUHDO_RAID[aUnit];

	if not tPrivateTankInfo then
		return nil;
	end

	return VUHDO_getUnitIdentityKey(tPrivateTankInfo);

end



--
function VUHDO_getUnitByPrivateTankKey(aKey)

	if not aKey then
		return nil;
	end

	if VUHDO_RAID_FULL_NAMES[aKey] then
		return VUHDO_RAID_FULL_NAMES[aKey];
	end

	return VUHDO_RAID_NAMES[aKey];

end



--
local tGuid;
local tUnit;
function VUHDO_getPrivateTankUnitFromTarget()

	tGuid = UnitGUID("target");

	if tGuid and not (sSecretsEnabled and issecretvalue(tGuid)) then
		tUnit = VUHDO_RAID_GUIDS[tGuid];

		if tUnit then
			return tUnit;
		end
	end

	for tUnit, tInfo in pairs(VUHDO_RAID) do
		if not VUHDO_isSpecialUnit(tUnit) and not tInfo["isPet"] and UnitIsUnit("target", tUnit) then
			return tUnit;
		end
	end

	return nil;

end



--
local tPtUnit;
local tPtFullName;
local function VUHDO_addUnitToPrivateTanks()
	if not VUHDO_CONFIG["OMIT_TARGET"] then tinsert(VUHDO_GROUPS[42], "target"); end -- VUHDO_ID_PRIVATE_TANKS
	if not VUHDO_CONFIG["OMIT_FOCUS"] then tinsert(VUHDO_GROUPS[42], "focus"); end -- VUHDO_ID_PRIVATE_TANKS

	twipe(sPrivateTankKeyMigrations);

	for tPtKey, _ in pairs(VUHDO_PLAYER_TARGETS) do
		tPtUnit = VUHDO_getUnitByPrivateTankKey(tPtKey);

		if tPtUnit then
			tPtFullName = VUHDO_getPrivateTankKey(tPtUnit);

			if tPtFullName and tPtFullName ~= tPtKey then
				sPrivateTankKeyMigrations[tPtKey] = tPtFullName;
			end

			VUHDO_tableUniqueAdd(VUHDO_GROUPS[42], tPtUnit); -- VUHDO_ID_PRIVATE_TANKS
		elseif not VUHDO_rosterHasAnySecretIdentity() then
			sPrivateTankKeyMigrations[tPtKey] = false;
		end
	end

	for tPtKey, tPtMigration in pairs(sPrivateTankKeyMigrations) do
		VUHDO_PLAYER_TARGETS[tPtKey] = nil;

		if tPtMigration then
			VUHDO_PLAYER_TARGETS[tPtMigration] = true;
		end
	end

	return;

end



--
local function VUHDO_addUnitToBosses()
	for tBossUnitId, _ in pairs(VUHDO_BOSS_UNITS) do
		VUHDO_tableUniqueAdd(VUHDO_GROUPS[44], tBossUnitId); -- VUHDO_ID_BOSSES
	end
end



--
local tVehicleInfo = { ["isVehicle"] = true };
local function VUHDO_addUnitToPets(aPetUnit)
	if (VUHDO_RAID[VUHDO_RAID[aPetUnit]["ownerUnit"]] or tVehicleInfo)["isVehicle"] then return; end
	tinsert(VUHDO_GROUPS[40], aPetUnit); -- VUHDO_ID_PETS
end



--
local tRole;
local function VUHDO_addUnitToRole(aUnit)
	if "player" == aUnit and VUHDO_CONFIG["OMIT_SELF"] then return; end

	tRole = VUHDO_RAID[aUnit]["role"] or 62; -- -- VUHDO_ID_RANGED_DAMAGE

	tinsert(VUHDO_GROUPS[tRole], aUnit);
	if tRole == 63 or tRole == 62 then tinsert(VUHDO_GROUPS[51], aUnit); -- VUHDO_ID_RANGED_HEAL -- VUHDO_ID_RANGED_DAMAGE -- VUHDO_ID_RANGED
	elseif tRole == 61 or tRole == 60 then tinsert(VUHDO_GROUPS[50], aUnit); end -- VUHDO_ID_MELEE_DAMAGE -- VUHDO_ID_MELEE_TANK -- VUHDO_ID_MELEE
end



--
local function VUHDO_addUnitToVehicles(aUnit)
	if VUHDO_RAID[aUnit]["petUnit"] then tinsert(VUHDO_GROUPS[70], VUHDO_RAID[aUnit]["petUnit"]); end -- VUHDO_ID_VEHICLES
end



--
local function VUHDO_updateGroupArrays(anWasMacroRestore)
	-- Get an empty array for each group
	for _, tTypeMembers in pairs(VUHDO_ID_TYPE_MEMBERS) do
		for _, tMember in pairs(tTypeMembers) do
			if not VUHDO_GROUPS[tMember] then VUHDO_GROUPS[tMember] = { };
			else twipe(VUHDO_GROUPS[tMember]); end
		end
	end

	for tUnit, tInfo in pairs(VUHDO_RAID) do
		if not tInfo["isPet"] then
			if not VUHDO_isSpecialUnit(tUnit) then
				VUHDO_addUnitToGroup(tUnit, tInfo["group"]);
				VUHDO_addUnitToClass(tUnit, tInfo["classId"]);
				VUHDO_addUnitToVehicles(tUnit);
				VUHDO_addUnitToSpecial(tUnit);
			end
		else
			VUHDO_addUnitToPets(tUnit);
		end
	end
	VUHDO_GROUPS[80][1] = "player"; -- VUHDO_ID_SELF
	VUHDO_GROUPS[81][1] = "pet"; -- VUHDO_ID_SELF_PET
	VUHDO_GROUPS[82][1] = "target"; -- VUHDO_ID_TARGET
	VUHDO_GROUPS[83][1] = "focus"; -- VUHDO_ID_FOCUS

	VUHDO_addUnitToCtraMainTanks();
	VUHDO_addUnitToPrivateTanks();
	VUHDO_addUnitToBosses();

	-- Need MTs for role estimation
	for tUnit, tInfo in pairs(VUHDO_RAID) do
		if not VUHDO_isSpecialUnit(tUnit) and not tInfo["isPet"] then
			VUHDO_addUnitToRole(tUnit);
		end
	end
	if not anWasMacroRestore then
		VUHDO_removeSpecialFromAllRaidGroups();
	end
	VUHDO_initDynamicPanelModels();
end



-- Uniquely buffer all units defined in a panel
local tPanelUnits = { };
local tHasVehicles;
local tVehicleUnit;
local function VUHDO_updateAllPanelUnits()

	VUHDO_resetRemoveFromRaidGroupsCache();

	for tPanelNum = 1, 10 do -- VUHDO_MAX_PANELS
		twipe(VUHDO_PANEL_UNITS[tPanelNum]);

		if VUHDO_PANEL_MODELS[tPanelNum] then
			tHasVehicles = VUHDO_isModelInPanel(tPanelNum, 70); -- VUHDO_ID_VEHICLES
			twipe(tPanelUnits);
			for tUnit, _ in pairs(VUHDO_RAID) do
				if VUHDO_isUnitInPanel(tPanelNum, tUnit) then tPanelUnits[tUnit] = tUnit; end

				if tHasVehicles and not VUHDO_RAID[tUnit]["isPet"] then
					tVehicleUnit = VUHDO_RAID[tUnit]["petUnit"];
					if tVehicleUnit then tPanelUnits[tVehicleUnit] = tVehicleUnit end -- e.g. "focus", "target"
				end
			end

			if VUHDO_isModelInPanel(tPanelNum, 42) then -- VUHDO_ID_PRIVATE_TANKS
				if not VUHDO_CONFIG["OMIT_TARGET"] then tPanelUnits["target"] = "target"; end
				if not VUHDO_CONFIG["OMIT_FOCUS"] then tPanelUnits["focus"] = "focus"; end
			end

			if VUHDO_isModelInPanel(tPanelNum, 82) then -- VUHDO_ID_TARGET
				tPanelUnits["target"] = "target";
			end

			if VUHDO_isModelInPanel(tPanelNum, 83) then -- VUHDO_ID_FOCUS
				tPanelUnits["focus"] = "focus";
			end

			for _, tUnit in pairs(tPanelUnits) do
				tinsert(VUHDO_PANEL_UNITS[tPanelNum], tUnit);
			end
		end
	end
end



--
local tGuid;
local function VUHDO_updateAllGuids()

	twipe(VUHDO_RAID_GUIDS);

	for tUnit, _ in pairs(VUHDO_RAID) do
		if tUnit ~= "focus" and tUnit ~= "target" then
			tGuid = UnitGUID(tUnit);

			if tGuid and not (sSecretsEnabled and issecretvalue(tGuid)) then
				VUHDO_RAID_GUIDS[tGuid] = tUnit;
			end
		end
	end

	return;

end



local VUHDO_migrateBuffWatchIdentityKeys;
local VUHDO_convertMainTanks;



do
	--
	local tKey;
	local tUnit;
	local tIdentity;
	function VUHDO_migrateIdentityKeyedSavedTable(aTable)

		if not aTable then
			return;
		end

		for tKey, _ in pairs(aTable) do
			if VUHDO_RAID_FULL_NAMES[tKey] then
				tUnit = VUHDO_RAID_FULL_NAMES[tKey];
			else
				tUnit = VUHDO_resolveUnitByName(tKey);
			end

			if tUnit then
				tIdentity = VUHDO_getUnitIdentityKey(VUHDO_RAID[tUnit]);

				if tIdentity and tIdentity ~= tKey then
					if aTable[tIdentity] == nil then
						aTable[tIdentity] = aTable[tKey];
					end

					aTable[tKey] = nil;
				end
			end
		end

		return;

	end



	--
	VUHDO_migrateBuffWatchIdentityKeys = function()

		if not VUHDO_BUFF_SETTINGS then
			return;
		end

		for _, tBuffSettings in pairs(VUHDO_BUFF_SETTINGS) do
			if tBuffSettings["name"] then
				if VUHDO_RAID_FULL_NAMES[tBuffSettings["name"]] then
					tUnit = VUHDO_RAID_FULL_NAMES[tBuffSettings["name"]];
				else
					tUnit = VUHDO_resolveUnitByName(tBuffSettings["name"]);
				end

				if tUnit then
					tIdentity = VUHDO_getUnitIdentityKey(VUHDO_RAID[tUnit]);

					if tIdentity then
						tBuffSettings["name"] = tIdentity;
					end
				end
			end
		end

		return;

	end;



	--
	VUHDO_convertMainTanks = function()

		twipe(VUHDO_MAINTANKS);

		for tCnt = 1, 8 do -- VUHDO_MAX_MTS
			tKey = VUHDO_MAINTANK_NAMES[tCnt];

			if tKey then
				if VUHDO_RAID_FULL_NAMES[tKey] then
					tUnit = VUHDO_RAID_FULL_NAMES[tKey];
				else
					tUnit = VUHDO_resolveUnitByName(tKey);
				end

				if tUnit then
					tIdentity = VUHDO_getUnitIdentityKey(VUHDO_RAID[tUnit]);

					if tIdentity and tIdentity ~= tKey then
						VUHDO_MAINTANK_NAMES[tCnt] = tIdentity;
					end

					VUHDO_MAINTANKS[tCnt] = tUnit;
				elseif not VUHDO_rosterHasAnySecretIdentity() then
					VUHDO_MAINTANK_NAMES[tCnt] = nil;
				end
			end
		end

		return;

	end

end



--
local function VUHDO_createClusterUnits()
	twipe(VUHDO_CLUSTER_BASE_RAID);
	VUHDO_resetClusterCoordDeltas();

	for tUnit, tInfo in pairs(VUHDO_RAID) do
		if not tInfo["isPet"] and "focus" ~= tUnit and "target" ~= tUnit then
			VUHDO_CLUSTER_BASE_RAID[#VUHDO_CLUSTER_BASE_RAID + 1] = tInfo;
		end
	end
end



--
function VUHDO_backupTankAssignmentsForDemo()

	if sPreDemoMainTankNames ~= nil then
		return;
	end

	sPreDemoMainTankNames = VUHDO_deepCopyTable(VUHDO_MAINTANK_NAMES);
	sPreDemoPlayerTargets = VUHDO_deepCopyTable(VUHDO_PLAYER_TARGETS);

	return;

end



--
function VUHDO_restoreTankAssignmentsAfterDemo()

	if sPreDemoMainTankNames == nil then
		return;
	end

	twipe(VUHDO_MAINTANK_NAMES);
	VUHDO_tableAddAllKeys(VUHDO_MAINTANK_NAMES, sPreDemoMainTankNames);

	twipe(VUHDO_PLAYER_TARGETS);
	VUHDO_tableAddAllKeys(VUHDO_PLAYER_TARGETS, sPreDemoPlayerTargets);

	sPreDemoMainTankNames = nil;
	sPreDemoPlayerTargets = nil;

	return;

end



--
-- Reload all raid members into the raid array e.g. in case of raid roster change
function VUHDO_reloadRaidMembers()

	local tPlayer;
	local tMaxMembers;
	local tUnit, tPetUnit;
	local tWasRestored = false;

	VUHDO_IS_SUSPICIOUS_ROSTER = false;

	if GetNumGroupMembers() == 0 and not UnitExists("party1") and not sIsRestoredAfterDc then
		VUHDO_IN_COMBAT_RELOG = true;
		tWasRestored = VUHDO_buildRaidFromMacro();
		VUHDO_updateAllRaidNames();
		if (tWasRestored) then
			VUHDO_normalRaidReload(true);
		end
		sIsRestoredAfterDc = true;

	elseif VUHDO_isConfigDemoUsers() then
		VUHDO_backupTankAssignmentsForDemo();
		VUHDO_demoSetupResetUsers();
		VUHDO_reloadRaidDemoUsers();
		VUHDO_updateAllRaidNames();

	else
		VUHDO_restoreTankAssignmentsAfterDemo();
		VUHDO_PLAYER_RAID_ID = VUHDO_getPlayerRaidUnit();
		VUHDO_IN_COMBAT_RELOG = false;
		sIsRestoredAfterDc = true;
		tUnit, tPetUnit = VUHDO_getUnitIds();

		tMaxMembers = ("raid" == tUnit) and GetNumGroupMembers() or ("party" == tUnit) and 4 or 0;

		for tDepartedUnit, _ in pairs(VUHDO_RAID) do
			if not UnitExists(tDepartedUnit) then
				if sSecretsEnabled then
					VUHDO_hideAurasForUnit(tDepartedUnit);
				else
					VUHDO_removeHots(tDepartedUnit);
					VUHDO_removeAllDebuffIcons(tDepartedUnit);
					VUHDO_resetDebuffsFor(tDepartedUnit);
				end

				VUHDO_clearUnitAuraCache(tDepartedUnit);

				if VUHDO_INTERNAL_TOGGLES and VUHDO_INTERNAL_TOGGLES[37] and VUHDO_CONFIG and VUHDO_CONFIG["SHOW_SPELL_TRACE"] then
					VUHDO_cleanupSpellTraceForUnit(tDepartedUnit);
				end

				VUHDO_unregisterUnitForEvents(tDepartedUnit);

				VUHDO_initEventBouquetsFor(tDepartedUnit);
			end
		end

		twipe(VUHDO_RAID);
		twipe(VUHDO_RAID_NAMES);
		twipe(VUHDO_RAID_FULL_NAMES);

		VUHDO_unregisterAllUnitEventFrames();

		for tCnt = 1, tMaxMembers do
			tPlayer = tUnit .. tCnt;
			if UnitExists(tPlayer) and tPlayer ~= VUHDO_PLAYER_RAID_ID then
				VUHDO_setHealth(tPlayer, 1); -- VUHDO_UPDATE_ALL
				VUHDO_setHealthSafe(tPetUnit .. tCnt, 1); -- VUHDO_UPDATE_ALL
			end
		end

		VUHDO_setHealthSafe("player", 1); -- VUHDO_UPDATE_ALL
		VUHDO_setHealthSafe("pet", 1); -- VUHDO_UPDATE_ALL
		VUHDO_setHealthSafe("focus", 1); -- VUHDO_UPDATE_ALL

		if VUHDO_INTERNAL_TOGGLES[27] then -- VUHDO_UPDATE_PLAYER_TARGET
			VUHDO_setHealthSafe("target", 1); -- VUHDO_UPDATE_ALL
		end

		for tBossUnitId, _ in pairs(VUHDO_BOSS_UNITS) do
			if UnitExists(tBossUnitId) then
				VUHDO_setHealth(tBossUnitId, 1); -- VUHDO_UPDATE_ALL
			else
				-- FIXME: find a more efficient way to trigger boss removal
				if sSecretsEnabled then
					VUHDO_hideAurasForUnit(tBossUnitId);
				else
					VUHDO_removeHots(tBossUnitId);
					VUHDO_removeAllDebuffIcons(tBossUnitId);
					VUHDO_resetDebuffsFor(tBossUnitId);
				end

				VUHDO_clearUnitAuraCache(tBossUnitId);

				if VUHDO_INTERNAL_TOGGLES and VUHDO_INTERNAL_TOGGLES[37] and VUHDO_CONFIG and VUHDO_CONFIG["SHOW_SPELL_TRACE"] then
					VUHDO_cleanupSpellTraceForUnit(tBossUnitId);
				end

				VUHDO_updateTargetBars(tBossUnitId);
				table.wipe(VUHDO_RAID[tBossUnitId] or tEmptyInfo);

				VUHDO_unregisterUnitForEvents(tBossUnitId);

				VUHDO_RAID[tBossUnitId] = nil;

				VUHDO_initHealthBarsFor(tBossUnitId);
			end
		end

		VUHDO_TIMERS["MIRROR_TO_MACRO"] = 8;
	end

	VUHDO_PLAYER_GROUP = VUHDO_getUnitGroup(VUHDO_PLAYER_RAID_ID, false);

	VUHDO_trimInspected();
	VUHDO_migrateIdentityKeyedSavedTable(_G["VUHDO_MANUAL_ROLES"]);
	VUHDO_migrateBuffWatchIdentityKeys();
	VUHDO_convertMainTanks();
	VUHDO_updateGroupArrays(tWasRestored);
	VUHDO_updateAllPanelUnits();
	VUHDO_updateAllGuids();
	VUHDO_updateBuffRaidGroup();
	VUHDO_updateBuffPanel();

	if sCurrentMode ~= 1 then  -- VUHDO_MODE_NEUTRAL
		if not sSecretsEnabled then
			VUHDO_sortEmergencies();
		end
	end

	VUHDO_createClusterUnits();

	if VUHDO_IS_SUSPICIOUS_ROSTER then
		VUHDO_normalRaidReload();
	end

	return;

end



--
local tPlayer;
local tMaxMembers;
local tUnitType = "foo";
local tPetUnitType;
local tInfo;
local tIsDcChange;
local tPet;
function VUHDO_refreshRaidMembers()

	VUHDO_PLAYER_RAID_ID = VUHDO_getPlayerRaidUnit();
	VUHDO_IN_COMBAT_RELOG = false;

	tUnitType, tPetUnitType = VUHDO_getUnitIds();

	tMaxMembers = ("raid" == tUnitType) and 40 or ("party" == tUnitType) and 4 or 0;

	for tCnt = 1, tMaxMembers do
		tPlayer = tUnitType .. tCnt;

		if UnitExists(tPlayer) and tPlayer ~= VUHDO_PLAYER_RAID_ID then
			tInfo = VUHDO_RAID[tPlayer];
			tGuid = UnitGUID(tPlayer);

			if not tInfo or (tGuid and not (sSecretsEnabled and issecretvalue(tGuid)) and VUHDO_RAID_GUIDS[tGuid] ~= tPlayer) then
				VUHDO_setHealth(tPlayer, 1); -- VUHDO_UPDATE_ALL
			else
				if tGuid and not (sSecretsEnabled and issecretvalue(tGuid)) and tInfo["guid"] and tInfo["guid"] ~= tGuid then
					VUHDO_invalidateUnitVisuals(tPlayer);
					VUHDO_syncAuraContainersForUnit(tPlayer);
				end

				tInfo["group"] = VUHDO_getUnitGroup(tPlayer, false);

				tInfo["isVehicle"] = UnitHasVehicleUI(tPlayer);

				if tInfo["isVehicle"] then
					local tRaidId = UnitInRaid(tPlayer);

					if tRaidId and not UnitTargetsVehicleInRaidUI(tPlayer) then
						tInfo["isVehicle"] = false;
					end
				end

				tInfo["afk"], tInfo["connected"], tIsDcChange = VUHDO_updateAfkDc(tPlayer);

				if tIsDcChange then
					VUHDO_updateBouquetsForEvent(tPlayer, 19); -- VUHDO_UPDATE_DC
				end

				VUHDO_setHealthSafe(tPetUnitType .. tCnt, 1); -- VUHDO_UPDATE_ALL
			end

		elseif VUHDO_RAID[tPlayer] then
			VUHDO_RAID[tPlayer]["connected"] = false;

			if VUHDO_INTERNAL_TOGGLES and VUHDO_INTERNAL_TOGGLES[37] and VUHDO_CONFIG and VUHDO_CONFIG["SHOW_SPELL_TRACE"] then
				VUHDO_cleanupSpellTraceForUnit(tPlayer);
			end

			tPet = VUHDO_RAID[tPlayer]["petUnit"];

			if VUHDO_RAID[tPet] then
				VUHDO_RAID[tPet]["connected"] = false;

				if VUHDO_INTERNAL_TOGGLES and VUHDO_INTERNAL_TOGGLES[37] and VUHDO_CONFIG and VUHDO_CONFIG["SHOW_SPELL_TRACE"] then
					VUHDO_cleanupSpellTraceForUnit(tPet);
				end
			end
		end
	end

	VUHDO_setHealthSafe("player", 1); -- VUHDO_UPDATE_ALL
	VUHDO_setHealthSafe("pet", 1); -- VUHDO_UPDATE_ALL
	VUHDO_setHealthSafe("focus", 1); -- VUHDO_UPDATE_ALL

	if VUHDO_INTERNAL_TOGGLES[27] then -- VUHDO_UPDATE_PLAYER_TARGET
		VUHDO_setHealthSafe("target", 1); -- VUHDO_UPDATE_ALL
	end

	for tBossUnitId, _ in pairs(VUHDO_BOSS_UNITS) do
		if UnitExists(tBossUnitId) then -- and UnitIsFriend("player", tBossUnitId) then
			tInfo = VUHDO_RAID[tBossUnitId];
			tGuid = UnitGUID(tBossUnitId);

			-- FIXME: cannot track boss identity when GUID is secret
			if not tInfo or (tGuid and not (sSecretsEnabled and issecretvalue(tGuid)) and VUHDO_RAID_GUIDS[tGuid] ~= tBossUnitId) then
				VUHDO_setHealth(tBossUnitId, 1); -- VUHDO_UPDATE_ALL
			else
				tInfo["group"] = VUHDO_getUnitGroup(tBossUnitId, false);
				tInfo["isVehicle"] = UnitHasVehicleUI(tBossUnitId);

				tInfo["afk"] = false;
				tInfo["connected"] = true;
			end
		else
			-- FIXME: find a more efficient way to trigger boss removal
			if sSecretsEnabled then
				VUHDO_hideAurasForUnit(tBossUnitId);
			else
				VUHDO_removeHots(tBossUnitId);
				VUHDO_removeAllDebuffIcons(tBossUnitId);
				VUHDO_resetDebuffsFor(tBossUnitId);
			end

			VUHDO_clearUnitAuraCache(tBossUnitId);

			if VUHDO_INTERNAL_TOGGLES and VUHDO_INTERNAL_TOGGLES[37] and VUHDO_CONFIG and VUHDO_CONFIG["SHOW_SPELL_TRACE"] then
				VUHDO_cleanupSpellTraceForUnit(tBossUnitId);
			end

			VUHDO_updateTargetBars(tBossUnitId);
			table.wipe(VUHDO_RAID[tBossUnitId] or tEmptyInfo);

			VUHDO_unregisterUnitForEvents(tBossUnitId);

			VUHDO_RAID[tBossUnitId] = nil;

			VUHDO_initHealthBarsFor(tBossUnitId);
		end
	end

	VUHDO_PLAYER_GROUP = VUHDO_getUnitGroup(VUHDO_PLAYER_RAID_ID, false);

	VUHDO_updateAllRaidNames();
	VUHDO_trimInspected();
	VUHDO_migrateIdentityKeyedSavedTable(_G["VUHDO_MANUAL_ROLES"]);
	VUHDO_migrateBuffWatchIdentityKeys();
	VUHDO_convertMainTanks();
	VUHDO_updateGroupArrays(false);
	VUHDO_updateAllPanelUnits();
	VUHDO_updateAllGuids();
	VUHDO_updateBuffRaidGroup();

	if not sSecretsEnabled and sCurrentMode ~= 1 then -- VUHDO_MODE_NEUTRAL
		VUHDO_sortEmergencies();
	end

	VUHDO_createClusterUnits();

	return;

end