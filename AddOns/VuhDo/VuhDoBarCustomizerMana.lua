local _;

local VUHDO_RAID;
local VUHDO_IN_RAID_TARGET_BUTTONS;
local VUHDO_PANEL_SETUP;
local VUHDO_BUTTON_CACHE;
local VUHDO_CONFIG;

local VUHDO_IMMEDIATE = Enum.StatusBarInterpolation.Immediate;

local pairs = pairs;
local twipe = table.wipe;

local UnitPowerType = UnitPowerType;
local UnitPower = UnitPower;
local UnitPowerMax = UnitPowerMax;
local InCombatLockdown = InCombatLockdown;

local VUHDO_getUnitButtonsSafe;
local VUHDO_getHealthBar;
local VUHDO_hideBarGradientLayer;
local VUHDO_isConfigDemoUsers;
local VUHDO_updateBouquetsForEvent;
local VUHDO_indicatorTextCallback;
local VUHDO_setStatusBarVuhDoColor;
local VUHDO_applyAllLayersToBar;
local VUHDO_updateHealthLossBar;
local VUHDO_syncOverlaysForUnit;
local VUHDO_layoutHealthBarGeometry;
local VUHDO_repositionAuraFramesForButton;
local VUHDO_setPredictionSpanManaInset;
local VUHDO_hasManaOffsetBar;

local sSecretsEnabled = VUHDO_SECRETS_ENABLED;
local sIsInverted;
local sManaInterpolation = { };
local sSideLeftInterpolation = { };
local sSideRightInterpolation = { };
local sPendingStaticManaLayouts = { };



--
function VUHDO_customManaInitLocalOverrides()

	VUHDO_RAID = _G["VUHDO_RAID"];
	VUHDO_getUnitButtonsSafe = _G["VUHDO_getUnitButtonsSafe"];
	VUHDO_IN_RAID_TARGET_BUTTONS = _G["VUHDO_IN_RAID_TARGET_BUTTONS"];
	VUHDO_PANEL_SETUP = _G["VUHDO_PANEL_SETUP"];
	VUHDO_BUTTON_CACHE = _G["VUHDO_BUTTON_CACHE"];
	VUHDO_CONFIG = _G["VUHDO_CONFIG"];

	VUHDO_getHealthBar = _G["VUHDO_getHealthBar"];
	VUHDO_hideBarGradientLayer = _G["VUHDO_hideBarGradientLayer"];
	VUHDO_isConfigDemoUsers = _G["VUHDO_isConfigDemoUsers"];
	VUHDO_updateBouquetsForEvent = _G["VUHDO_updateBouquetsForEvent"];
	VUHDO_indicatorTextCallback = _G["VUHDO_indicatorTextCallback"];
	VUHDO_setStatusBarVuhDoColor = _G["VUHDO_setStatusBarVuhDoColor"];
	VUHDO_applyAllLayersToBar = _G["VUHDO_applyAllLayersToBar"];
	VUHDO_updateHealthLossBar = _G["VUHDO_updateHealthLossBar"];
	VUHDO_syncOverlaysForUnit = _G["VUHDO_syncOverlaysForUnit"];
	VUHDO_layoutHealthBarGeometry = _G["VUHDO_layoutHealthBarGeometry"];
	VUHDO_repositionAuraFramesForButton = _G["VUHDO_repositionAuraFramesForButton"];
	VUHDO_setPredictionSpanManaInset = _G["VUHDO_setPredictionSpanManaInset"];
	VUHDO_hasManaOffsetBar = _G["VUHDO_hasManaOffsetBar"];

	VUHDO_syncOverlaysForUnit = _G["VUHDO_deferSyncOverlaysForUnit"];

	sIsInverted = { };
	for tPanelNum = 1, 10 do -- VUHDO_MAX_PANELS
		sIsInverted[tPanelNum] = VUHDO_INDICATOR_CONFIG[tPanelNum]["CUSTOM"]["MANA_BAR"]["invertGrowth"];

		sManaInterpolation[tPanelNum] = VUHDO_INDICATOR_CONFIG[tPanelNum]["CUSTOM"]["MANA_BAR"]["smooth"]
			and Enum.StatusBarInterpolation.ExponentialEaseOut or Enum.StatusBarInterpolation.Immediate;
		sSideLeftInterpolation[tPanelNum] = VUHDO_INDICATOR_CONFIG[tPanelNum]["CUSTOM"]["SIDE_LEFT"]["smooth"]
			and Enum.StatusBarInterpolation.ExponentialEaseOut or Enum.StatusBarInterpolation.Immediate;
		sSideRightInterpolation[tPanelNum] = VUHDO_INDICATOR_CONFIG[tPanelNum]["CUSTOM"]["SIDE_RIGHT"]["smooth"]
			and Enum.StatusBarInterpolation.ExponentialEaseOut or Enum.StatusBarInterpolation.Immediate;
	end

end

----------------------------------------------------


--
local tInfo;
local tPowerType;
function VUHDO_updateManaBars(aUnit, aChange)

	tInfo = VUHDO_RAID[aUnit];

	if not tInfo then
		return;
	end

	if tInfo["isVehicle"] then
		aUnit = tInfo["petUnit"];

		if not aUnit then
			return;
		end

		tInfo = VUHDO_RAID[aUnit];

		if not tInfo then
			return;
		end
	end

	if not VUHDO_isConfigDemoUsers() then
		tPowerType, _ = UnitPowerType(aUnit);

		tInfo["powertype"] = tonumber(tPowerType);

		if 1 == aChange then
			tInfo["power"] = UnitPower(aUnit, tInfo["powertype"]);
		elseif 2 == aChange  then
			tInfo["powermax"] = UnitPowerMax(aUnit, tInfo["powertype"]);
		elseif 3 == aChange then
			tInfo["powermax"] = UnitPowerMax(aUnit, tInfo["powertype"]);
			tInfo["power"] = UnitPower(aUnit, tInfo["powertype"]);
		end

		if sSecretsEnabled then
			tInfo["hasSecretPower"] = issecretvalue(tInfo["power"]) or issecretvalue(tInfo["powermax"]);
		else
			tInfo["hasSecretPower"] = false;
		end
	end

	if tInfo["powertype"] == 0 then -- VUHDO_UNIT_POWER_MANA
		VUHDO_updateBouquetsForEvent(aUnit, 13); -- VUHDO_UPDATE_MANA

		if 3 == aChange then
			VUHDO_updateBouquetsForEvent(aUnit, 21); -- VUHDO_UPDATE_OTHER_POWERS
		end
	else
		VUHDO_updateBouquetsForEvent(aUnit, 21); -- VUHDO_UPDATE_OTHER_POWERS

		if 3 == aChange then
			VUHDO_updateBouquetsForEvent(aUnit, 13); -- VUHDO_UPDATE_MANA
		end
	end

	if 2 == aChange or 3 == aChange then
		VUHDO_syncOverlaysForUnit(aUnit);
	end

	return;

end



--
function VUHDO_updateAllPowerTypes()

	if VUHDO_isConfigDemoUsers() then
		return;
	end

	for tUnit, tUnitInfo in pairs(VUHDO_RAID) do
		if not tUnitInfo["isVehicle"] and tUnitInfo["powertype"] ~= UnitPowerType(tUnit) then
			VUHDO_updateManaBars(tUnit, 3);
		end
	end

	return;

end



--
function VUHDO_deferUpdateAllPowerTypes(aPriority)

	if VUHDO_isConfigDemoUsers() then
		return;
	end

	for tUnit, tUnitInfo in pairs(VUHDO_RAID) do
		if not tUnitInfo["isVehicle"] and tUnitInfo["powertype"] ~= UnitPowerType(tUnit) then
			VUHDO_deferTask(VUHDO_DEFER_UPDATE_MANA_BARS, aPriority or VUHDO_DEFERRED_TASK_PRIORITY_HIGH, tUnit, 3);
		end
	end

	return;

end



do
	--
	local tManaBar;
	local tPrevHeight;
	local tManaOffsetBar;
	function VUHDO_applyManaBarLayout(aButton, aPanelNum, aManaBarHeight, aUnit)

		if not VUHDO_hasManaOffsetBar(aButton) then
			if InCombatLockdown() then
				aButton["pendingManaPanelNum"] = aPanelNum;
				aButton["pendingManaBarHeight"] = aManaBarHeight;
				aButton["pendingManaUnit"] = aUnit;

				sPendingStaticManaLayouts[aButton] = true;

				return;
			end

			sPendingStaticManaLayouts[aButton] = nil;

			tPrevHeight = aButton["manaBarLayoutHeight"];

			aButton["manaBarLayoutHeight"] = aManaBarHeight;

			VUHDO_layoutHealthBarGeometry(aButton, aPanelNum, true);

			if VUHDO_CONFIG["SHOW_HEALTH_LOSS_BAR"] and aUnit then
				VUHDO_updateHealthLossBar(aUnit);
			end

			if tPrevHeight ~= aManaBarHeight then
				VUHDO_repositionAuraFramesForButton(aButton, aPanelNum);
			end

			return;
		end

		tManaBar = VUHDO_getHealthBar(aButton, 2);
		tPrevHeight = aButton["manaBarLayoutHeight"];

		aButton["manaBarLayoutHeight"] = aManaBarHeight;

		tManaOffsetBar = VUHDO_getHealthBar(aButton, VUHDO_BAR_MANA_OFFSET);

		tManaOffsetBar:SetValue(aManaBarHeight, VUHDO_IMMEDIATE);

		if not InCombatLockdown() and tPrevHeight ~= aManaBarHeight then
			VUHDO_layoutHealthBarGeometry(aButton, aPanelNum, true);
		end

		if tManaBar then
			if aManaBarHeight > 0 then
				VUHDO_PixelUtil.Show(tManaBar);
				tManaBar:SetAlpha(1);
			else
				VUHDO_PixelUtil.Show(tManaBar);
				tManaBar:SetAlpha(0);
			end
		end

		VUHDO_setPredictionSpanManaInset(aButton, aManaBarHeight);

		if VUHDO_CONFIG["SHOW_HEALTH_LOSS_BAR"] and aUnit then
			VUHDO_updateHealthLossBar(aUnit);
		end

		if tPrevHeight ~= aManaBarHeight and not InCombatLockdown() then
			VUHDO_repositionAuraFramesForButton(aButton, aPanelNum);
		end

		return;

	end



	--
	function VUHDO_processPendingManaBarLayouts()

		for tButton, _ in pairs(sPendingStaticManaLayouts) do
			VUHDO_applyManaBarLayout(tButton, tButton["pendingManaPanelNum"],
				tButton["pendingManaBarHeight"], tButton["pendingManaUnit"]);
		end

		twipe(sPendingStaticManaLayouts);

		return;

	end
end



do
	--
	local tAllButtons, tManaBar;
	local tManaBarHeight;
	local tPanelNum;
	local tInterpolation;
	function VUHDO_manaBarBouquetCallback(aUnit, anIsActive, anIcon, aCurrValue, aCounter, aMaxValue, aColor, aBuffName, aBouquetName, aLevel, aCurrValue2, aClipL, aClipR, aClipT, aClipB, aMaxColor, aLayerTemplate, anIsAliveTime, anEventType)

		if -1 == anEventType then -- VUHDO_UPDATE_BOUQUET_RESET
			return;
		end

		aMaxValue = aMaxValue or 0;
		aCurrValue = aCurrValue or 0;
		aCurrValue2 = aCurrValue2 or 0;

		tManaBarHeight = 0;

		for _, tButton in pairs(VUHDO_getUnitButtonsSafe(aUnit)) do
			tPanelNum = VUHDO_BUTTON_CACHE[tButton];

			if aBouquetName == nil or VUHDO_INDICATOR_CONFIG[tPanelNum]["BOUQUETS"]["MANA_BAR"] == aBouquetName then
				tManaBarHeight = 0;

				if anIsActive then
					tManaBarHeight = VUHDO_PANEL_SETUP[tPanelNum]["SCALING"]["manaBarHeight"];
				end

				tManaBar = VUHDO_getHealthBar(tButton, 2);

				tInterpolation = (tManaBar["forceImmediate"] or 1 == anEventType) and VUHDO_IMMEDIATE or sManaInterpolation[tPanelNum];
				tManaBar["forceImmediate"] = nil;

				if anIsActive and tManaBarHeight > 0 then
					tManaBar:SetMinMaxValues(0, aMaxValue);

					if tManaBar["isInverted"] then
						tManaBar:SetValue(sSecretsEnabled and aCurrValue2 or (aMaxValue - aCurrValue), tInterpolation);
					else
						tManaBar:SetValue(aCurrValue, tInterpolation);
					end

					if aLayerTemplate then
						VUHDO_applyAllLayersToBar(tButton, tManaBar, aLayerTemplate, "MANA_BAR", aBouquetName);
					elseif aColor then
						VUHDO_setStatusBarVuhDoColor(tManaBar, aColor);
					end
				else
					tManaBar:SetMinMaxValues(0, 1, Enum.StatusBarInterpolation.Immediate);
					tManaBar:SetValue((not anIsActive and tManaBar["isInverted"]) and 1 or 0);

					VUHDO_hideBarGradientLayer(tManaBar);
				end

				VUHDO_applyManaBarLayout(tButton, tPanelNum, tManaBarHeight, aUnit);

				if sSecretsEnabled then
					VUHDO_updateIndicatorAlphaChain(tButton, "MANA_BAR", VUHDO_RAID[aUnit]);
				end
			end
		end

		if not VUHDO_RAID[aUnit] then
			return;
		end

		if VUHDO_RAID[aUnit]["hasSecretName"] then
			return;
		end

		-- Targets und targets-of-target, die im Raid sind
		tAllButtons = VUHDO_IN_RAID_TARGET_BUTTONS[VUHDO_getUnitIdentityKey(VUHDO_RAID[aUnit])];

		if not tAllButtons then
			return;
		end

		for _, tButton in pairs(tAllButtons) do
			tPanelNum = VUHDO_BUTTON_CACHE[tButton];

			if aBouquetName == nil or VUHDO_INDICATOR_CONFIG[tPanelNum]["BOUQUETS"]["MANA_BAR"] == aBouquetName then
				tManaBarHeight = 0;

				if anIsActive then
					tManaBarHeight = VUHDO_PANEL_SETUP[tPanelNum]["SCALING"]["manaBarHeight"];
				end

				tManaBar = VUHDO_getHealthBar(tButton, 2);

				tInterpolation = (tManaBar["forceImmediate"] or 1 == anEventType) and VUHDO_IMMEDIATE or sManaInterpolation[tPanelNum];
				tManaBar["forceImmediate"] = nil;

				if anIsActive and tManaBarHeight > 0 then
					tManaBar:SetMinMaxValues(0, aMaxValue);

					if tManaBar["isInverted"] then
						tManaBar:SetValue(sSecretsEnabled and aCurrValue2 or (aMaxValue - aCurrValue), tInterpolation);
					else
						tManaBar:SetValue(aCurrValue, tInterpolation);
					end

					if aLayerTemplate then
						VUHDO_applyAllLayersToBar(tButton, tManaBar, aLayerTemplate, "MANA_BAR", aBouquetName);
					elseif aColor then
						VUHDO_setStatusBarVuhDoColor(tManaBar, aColor);
					end
				else
					tManaBar:SetMinMaxValues(0, 1, Enum.StatusBarInterpolation.Immediate);
					tManaBar:SetValue((not anIsActive and tManaBar["isInverted"]) and 1 or 0);

					VUHDO_hideBarGradientLayer(tManaBar);
				end

				VUHDO_applyManaBarLayout(tButton, tPanelNum, tManaBarHeight, aUnit);

				if sSecretsEnabled then
					VUHDO_updateIndicatorAlphaChain(tButton, "MANA_BAR", VUHDO_RAID[aUnit]);
				end
			end
		end

		return;

	end
end



--
function VUHDO_manaBarTextCallback(...)
	VUHDO_indicatorTextCallback(2, ...);
end



do
	--
	local tQuota;
	local tBar;
	local tBouquetName;
	local tPanelNum;
	local tIndicatorName;
	local tSideInterpolation;
	local function VUHDO_sideBarBouquetCallback(aBarNum, aUnit, anIsActive, anIcon, aCurrValue, aCounter, aMaxValue, aColor, aBuffName, aBouquetName, aLevel, aCurrValue2, aClipL, aClipR, aClipT, aClipB, aMaxColor, aLayerTemplate, anIsAliveTime, anEventType)

		if -1 == anEventType then -- VUHDO_UPDATE_BOUQUET_RESET
			return;
		end

		aMaxValue = aMaxValue or 1;
		aCurrValue = aCurrValue or 0;

		for _, tButton in pairs(VUHDO_getUnitButtonsSafe(aUnit)) do
			tPanelNum = VUHDO_BUTTON_CACHE[tButton];

			if aBarNum == 17 then
				tBouquetName = VUHDO_INDICATOR_CONFIG[tPanelNum]["BOUQUETS"]["SIDE_LEFT"];
			elseif aBarNum == 18 then
				tBouquetName = VUHDO_INDICATOR_CONFIG[tPanelNum]["BOUQUETS"]["SIDE_RIGHT"];
			end

			if tBouquetName == aBouquetName then
				tBar = VUHDO_getHealthBar(tButton, aBarNum);

				tSideInterpolation = (17 == aBarNum) and sSideLeftInterpolation[tPanelNum] or sSideRightInterpolation[tPanelNum];
				tSideInterpolation = (tBar["forceImmediate"] or 1 == anEventType) and VUHDO_IMMEDIATE or tSideInterpolation;
				tBar["forceImmediate"] = nil;

				tBar:SetMinMaxValues(0, aMaxValue);

				if not anIsActive and not VUHDO_RAID[aUnit] then
					tQuota = 0;
				elseif tBar["isInverted"] then
					tQuota = sSecretsEnabled and aCurrValue2 or (aMaxValue - aCurrValue);
				else
					tQuota = aCurrValue;
				end

				tBar:SetValue(tQuota, tSideInterpolation);

				if anIsActive then
					if aLayerTemplate then
						tIndicatorName = (aBarNum == 17) and "SIDE_LEFT" or "SIDE_RIGHT";

						VUHDO_applyAllLayersToBar(tButton, tBar, aLayerTemplate, tIndicatorName, aBouquetName);
					elseif aColor then
						VUHDO_setStatusBarVuhDoColor(tBar, aColor);
					end
				else
					VUHDO_hideBarGradientLayer(tBar);
				end

				if sSecretsEnabled then
					tIndicatorName = (aBarNum == 17) and "SIDE_LEFT" or "SIDE_RIGHT";

					VUHDO_updateIndicatorAlphaChain(tButton, tIndicatorName, VUHDO_RAID[aUnit]);
				end
			end
		end

		return;

	end



	--
	function VUHDO_sideBarLeftBouquetCallback(...)
		VUHDO_sideBarBouquetCallback(17, ...);
	end



	--
	function VUHDO_sideBarRightBouquetCallback(...)
		VUHDO_sideBarBouquetCallback(18, ...);
	end
end



--
function VUHDO_sideLeftTextCallback(...)
	VUHDO_indicatorTextCallback(17, ...);
end



--
function VUHDO_sideRightTextCallback(...)
	VUHDO_indicatorTextCallback(18, ...);
end