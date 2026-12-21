local max = math.max;
local min = math.min;
local floor = math.floor;
local format = string.format;

local sPanelName = "VuhDoLnfIconTextDialogRootPane";
local sLastName = nil;
local sTable = nil;

do
	--
	local tOptionsFrame;
	local tButtonScaleRatio;
	local tOptionsScaleRatio;
	local tWidth;
	local tHeight;
	local tBoundsLeft;
	local tBoundsRight;
	local tBoundsTop;
	local tBoundsBottom;
	local tLeft;
	local tBottom;
	function VUHDO_lnfStandardFontSetPosition(aPanel, aButton, anAlignFrame)

		tOptionsFrame = VuhDoNewOptionsTabbedFrame;

		aPanel:ClearAllPoints();

		if anAlignFrame then
			VUHDO_PixelUtil.SetPoint(aPanel, "BOTTOMRIGHT", anAlignFrame, "TOPRIGHT", 0, 4);

			return;
		end

		if not tOptionsFrame or not tOptionsFrame:IsShown() then
			VUHDO_PixelUtil.SetPoint(aPanel, "CENTER", "UIParent", "CENTER", 0, 0);

			return;
		end

		if not aButton then
			VUHDO_PixelUtil.SetPoint(aPanel, "CENTER", tOptionsFrame, "CENTER", 0, 0);

			return;
		end

		tButtonScaleRatio = aButton:GetEffectiveScale() / aPanel:GetEffectiveScale();
		tOptionsScaleRatio = tOptionsFrame:GetEffectiveScale() / aPanel:GetEffectiveScale();

		tWidth = aPanel:GetWidth();
		tHeight = aPanel:GetHeight();

		tBoundsLeft = min(tOptionsFrame:GetLeft() * tOptionsScaleRatio, aButton:GetLeft() * tButtonScaleRatio);
		tBoundsRight = max(tOptionsFrame:GetRight() * tOptionsScaleRatio, aButton:GetRight() * tButtonScaleRatio);
		tBoundsTop = max(tOptionsFrame:GetTop() * tOptionsScaleRatio, aButton:GetTop() * tButtonScaleRatio);
		tBoundsBottom = min(tOptionsFrame:GetBottom() * tOptionsScaleRatio, aButton:GetBottom() * tButtonScaleRatio);

		tLeft = (aButton:GetLeft() + aButton:GetRight()) * 0.5 * tButtonScaleRatio - tWidth * 0.5;
		tBottom = aButton:GetTop() * tButtonScaleRatio + 4;

		if tBottom + tHeight > tBoundsTop then
			tBottom = aButton:GetBottom() * tButtonScaleRatio - 4 - tHeight;
		end

		tLeft = max(tBoundsLeft, min(tLeft, tBoundsRight - tWidth));
		tBottom = max(tBoundsBottom, min(tBottom, tBoundsTop - tHeight));

		VUHDO_PixelUtil.SetPoint(aPanel, "BOTTOMLEFT", "UIParent", "BOTTOMLEFT", tLeft, tBottom);

		return;

	end
end



do
	--
	local tAccentColor;
	function VUHDO_lnfStandardFontGetNameColorCode()

		tAccentColor = VUHDO_lnfSkinGetAccentColor();

		if not tAccentColor then
			return "|c00000099";
		end

		return format("|cff%02x%02x%02x", floor(tAccentColor[1] * 255 + 0.5), floor(tAccentColor[2] * 255 + 0.5), floor(tAccentColor[3] * 255 + 0.5));

	end
end



--
function VUHDO_lnfStandardFontInitFromModel(aModel, aName, aButton, anAlignFrame)
	local tTable = VUHDO_lnfGetValueFrom(aModel);
	local tComponent;
	local tPanel = VuhDoLnfIconTextDialog;

	if (tPanel:IsShown() and aName == sLastName) then
		tPanel:Hide();
		return;
	end
	sLastName = aName;
	sTable = tTable;

	tPanel:Hide();

	tComponent = _G[sPanelName .. "AnchorTextureCenterBar"];
	tComponent:SetAlpha(0.75);


	tComponent = _G[sPanelName .. "TitleLabelLabel"];
	tComponent:SetText(VUHDO_I18N_ICON_TEXT_SETTINGS .. " " .. VUHDO_lnfStandardFontGetNameColorCode() .. (aName or "?") .. "|r");

	tComponent = _G[sPanelName .. "AnchorTextureLeftRadioButton"];
	VUHDO_lnfSetRadioModel(tComponent, aModel .. ".ANCHOR", "LEFT");
	tComponent = _G[sPanelName .. "AnchorTextureTopRadioButton"];
	VUHDO_lnfSetRadioModel(tComponent, aModel .. ".ANCHOR", "TOP");
	tComponent = _G[sPanelName .. "AnchorTextureTopLeftRadioButton"];
	VUHDO_lnfSetRadioModel(tComponent, aModel .. ".ANCHOR", "TOPLEFT");
	tComponent = _G[sPanelName .. "AnchorTextureTopRightRadioButton"];
	VUHDO_lnfSetRadioModel(tComponent, aModel .. ".ANCHOR", "TOPRIGHT");
	tComponent = _G[sPanelName .. "AnchorTextureBottomRadioButton"];
	VUHDO_lnfSetRadioModel(tComponent, aModel .. ".ANCHOR", "BOTTOM");
	tComponent = _G[sPanelName .. "AnchorTextureBottomLeftRadioButton"];
	VUHDO_lnfSetRadioModel(tComponent, aModel .. ".ANCHOR", "BOTTOMLEFT");
	tComponent = _G[sPanelName .. "AnchorTextureRightRadioButton"];
	VUHDO_lnfSetRadioModel(tComponent, aModel .. ".ANCHOR", "RIGHT");
	tComponent = _G[sPanelName .. "AnchorTextureBottomRightRadioButton"];
	VUHDO_lnfSetRadioModel(tComponent, aModel .. ".ANCHOR", "BOTTOMRIGHT");
	tComponent = _G[sPanelName .. "AnchorTextureCenterRadioButton"];
	VUHDO_lnfSetRadioModel(tComponent, aModel .. ".ANCHOR", "CENTER");

	tComponent = _G[sPanelName .. "XAdjustSlider"];
	VUHDO_lnfSetModel(tComponent, aModel .. ".X_ADJUST");
	tComponent = _G[sPanelName .. "YAdjustSlider"];
	VUHDO_lnfSetModel(tComponent, aModel .. ".Y_ADJUST");
	tComponent = _G[sPanelName .. "ScaleSlider"];
	VUHDO_lnfSetModel(tComponent, aModel .. ".SCALE");

	tComponent = _G[sPanelName .. "FontCombo"];
	VUHDO_setComboModel(tComponent, aModel .. ".FONT", VUHDO_FONTS);

	tComponent = _G[sPanelName .. "ColorTexture"];
	if (tTable["COLOR"] ~= nil) then
		VUHDO_lnfSetModel(tComponent, aModel .. ".COLOR");
		tComponent:Show();
	else
		VUHDO_lnfSetModel(tComponent, nil);
		tComponent:Hide();
	end

	tComponent = _G[sPanelName .. "MonoCheckButton"];
	VUHDO_lnfSetModel(tComponent, aModel .. ".USE_MONO");

	tComponent = _G[sPanelName .. "ShadowCheckButton"];
	VUHDO_lnfSetModel(tComponent, aModel .. ".USE_SHADOW");

	tComponent = _G[sPanelName .. "OutlineCheckButton"];
	VUHDO_lnfSetModel(tComponent, aModel .. ".USE_OUTLINE");

	tPanel:SetScale((VUHDO_OPTIONS_SETTINGS and VUHDO_OPTIONS_SETTINGS["scale"]) or 1);
	VUHDO_lnfStandardFontSetPosition(tPanel, aButton, anAlignFrame);
	tPanel:Show();
	VUHDO_lnfSkinApplyToFrameTree(tPanel);

	return;

end



--
local tLabel;
local tTexture;
local tHeight;
local tShadowAlpha, tOutlineText;
local tLastTime = -1;
local tEmpty = { };
function VUHDO_lnfStandardFontUpdateDemoText()
	tLabel = _G[sPanelName .."AnchorTextureTitleString"];
	tTexture = _G[sPanelName .."AnchorTexture"];

	if (tLastTime + 1 < GetTime()) then
		tLastTime = GetTime();
	  tLabel:SetText(random(0, 15));
	end
	tLabel:ClearAllPoints();
	tHeight = tTexture:GetHeight();
	VUHDO_PixelUtil.SetPoint(tLabel, sTable["ANCHOR"], tTexture:GetName(), sTable["ANCHOR"], sTable["X"] or 0, sTable["Y"] or 0);

	if (sTable["USE_SHADOW"]) then
		tShadowAlpha = (sTable["COLOR"] or tEmpty)["O"];
	else
		tShadowAlpha = 0;
	end

	if (sTable["USE_OUTLINE"]) then
		tOutlineText = "OUTLINE|";
	else
		tOutlineText = "";
	end

	if (sTable["USE_MONO"]) then -- -- Bugs out in MoP beta
		tOutlineText = tOutlineText .. "OUTLINEMONOCHROME";
	end

	tLabel:SetFont(VUHDO_getSafeFontPath(sTable["FONT"]), sTable["SCALE"] * 0.01 * 32, tOutlineText or "");

	if (sTable["COLOR"] ~= nil) then
		tLabel:SetShadowColor(sTable["COLOR"]["R"], sTable["COLOR"]["G"], sTable["COLOR"]["B"], tShadowAlpha);
	else
		tLabel:SetShadowColor(0, 0, 0, tShadowAlpha);
	end

	tLabel:SetShadowOffset(1, -1);

	if (sTable["COLOR"] ~= nil) then
		tLabel:SetTextColor(VUHDO_textColor(sTable["COLOR"]));
	else
		tLabel:SetTextColor(1, 1, 1, 1);
	end
end
