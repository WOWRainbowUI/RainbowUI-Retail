local _;

local pairs = pairs;
local GetReadyCheckStatus = GetReadyCheckStatus;

local VUHDO_RAID;

local VUHDO_deferInitAllEventBouquets;

local sIsChecking = false;



--
function VUHDO_readyCheckInitLocalOverrides()

	VUHDO_RAID = _G["VUHDO_RAID"];
	VUHDO_deferInitAllEventBouquets = _G["VUHDO_deferInitAllEventBouquets"];

	return;

end



--
local function VUHDO_placeReadyIcon(aButton)
	local tInfo = VUHDO_RAID[aButton:GetAttribute("unit")];
	local tIcon = VUHDO_getBarRoleIcon(aButton, 20);

	if not tInfo or tInfo["isPet"] then
		tIcon:Hide();
	else
		VUHDO_UIFrameFlashStop(tIcon);
		tIcon:SetTexture("Interface\\AddOns\\VuhDo\\Images\\icon_info");
		VUHDO_PixelUtil.ApplySettings(tIcon);
		tIcon:ClearAllPoints();
		VUHDO_PixelUtil.SetPoint(tIcon, "LEFT", aButton:GetName(), "LEFT", -5, 0);
		VUHDO_PixelUtil.SetWidth(tIcon, 16);
		VUHDO_PixelUtil.SetHeight(tIcon, 16);
		tIcon:SetAlpha(1);
		tIcon:Show();
	end
end



--
local function VUHDO_placeAllReadyIcons()

	for tPanelNum = 1, VUHDO_MAX_PANELS do
		for _, tButton in pairs(VUHDO_getPanelButtons(tPanelNum)) do
			if tButton:GetAttribute("unit") then
				VUHDO_placeReadyIcon(tButton);
			else
				break;
			end
		end
	end

end



--
local function VUHDO_hideAllReadyIcons()

	for tPanelNum = 1, VUHDO_MAX_PANELS do
		for _, tButton in pairs(VUHDO_getPanelButtons(tPanelNum)) do
			if tButton:GetAttribute("unit") then
				VUHDO_UIFrameFlash(VUHDO_getBarRoleIcon(tButton, 20), 0, 2, 10, false, 0, 8);
			else
				break;
			end
		end
	end

end



--
function VUHDO_readyCheckStarted()
	sIsChecking = true;
	VUHDO_hideAllPlayerIcons();
	VUHDO_placeAllReadyIcons();
end



-- Status true = ready, nil = not ready
local function VUHDO_updateReadyIcon(aUnit, anIsReady)
	for _, tButton in pairs(VUHDO_getUnitButtonsSafe(aUnit)) do
		VUHDO_getBarRoleIcon(tButton, 20):SetTexture(
			"Interface\\AddOns\\VuhDo\\Images\\" .. (anIsReady and "icon_check_2" or "icon_cancel_1"));
		VUHDO_PixelUtil.ApplySettings(VUHDO_getBarRoleIcon(tButton, 20));
	end
end



--
function VUHDO_readyCheckConfirm(aUnit, anIsReady)
	if not VUHDO_RAID[aUnit] then return;
	elseif not sIsChecking then VUHDO_readyCheckStarted(); end

	VUHDO_updateReadyIcon(aUnit, anIsReady);
end



--
function VUHDO_readyStartCheck(aName, aDuration)

	VUHDO_readyCheckStarted();

	for tUnit, _ in pairs(VUHDO_RAID) do
		if GetReadyCheckStatus(tUnit) == "ready" then
			VUHDO_readyCheckConfirm(tUnit, true);
		end
	end

	return;

end



--
function VUHDO_readyCheckEnds()

	if sIsChecking then -- Client send READY_CHECK_ENDS on startup
		VUHDO_hideAllReadyIcons();
		VUHDO_deferInitAllEventBouquets();

		sIsChecking = false;
	end

	return;

end