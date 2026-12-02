local _;

local format = string.format;
local strmatch = strmatch;
local tonumber = tonumber;
local twipe = table.wipe;

local GetItemInfo = C_Item.GetItemInfo;
local RequestLoadItemDataByID = C_Item.RequestLoadItemDataByID;

local sClickBindingWarningKeys = { };

local sButtonTitles = {
	VUHDO_I18N_LEFT_BUTTON,
	VUHDO_I18N_RIGHT_BUTTON,
	VUHDO_I18N_MIDDLE_BUTTON,
	VUHDO_I18N_BUTTON_4,
	VUHDO_I18N_BUTTON_5,
};

VUHDO_CURR_SPELL_MODIFIER = "";



do
	--
	local tComponents;
	local tNum;
	local tModel;
	local tBox;
	local tIndex;
	function VUHDO_newOptionsSpellSetModifier(aModifier)

		VUHDO_CURR_SPELL_MODIFIER = aModifier;

		tComponents = { VuhDoNewOptionsSpellMouseKeyPanelScrollPanelChild:GetChildren() };

		for _, tPanel in pairs(tComponents) do
			tNum = VUHDO_getNumbersFromString(tPanel:GetName(), 1)[1];

			if (tNum ~= nil) then
				tBox = _G[tPanel:GetName() .. "EditBox"];
				tIndex = aModifier .. tNum;

				if (VUHDO_SPELL_ASSIGNMENTS[tIndex] == nil) then
					VUHDO_SPELL_ASSIGNMENTS[tIndex] = { VUHDO_MODIFIER_KEYS[aModifier], tostring(tNum), "" };
				end

				tModel = "VUHDO_SPELL_ASSIGNMENTS." .. tIndex .. ".##3";
				tBox:SetAttribute("model", tModel);

				tBox:Hide();
				tBox:Show();
			end
		end

		tComponents = { VuhDoNewOptionsSpellMouseWheelPanel:GetChildren() };

		for _, tComp in pairs(tComponents) do
			if (tComp:IsObjectType("EditBox")) then
				tNum = VUHDO_getComponentPanelNum(tComp);
				tModel = "VUHDO_SPELLS_KEYBOARD.WHEEL." .. aModifier .. tNum .. ".##3";
				tComp:SetAttribute("model", tModel);

				tComp:Hide();
				tComp:Show();
			end
		end

		return;

	end
end



--
function VUHDO_newOptionsSpellResetClickBindingWarnings()

	twipe(sClickBindingWarningKeys);

	return;

end



do
	--
	local tModel;
	local tModifier;
	local tMouseButtonNum;
	local tActionName;
	local tClickText;
	local tWarningKey;
	function VUHDO_newOptionsSpellEditBoxCheckClickBinding(anEditBox, aHintLabel)

		if VUHDO_strempty(anEditBox:GetText()) then
			sClickBindingWarningKeys[anEditBox] = nil;

			return;
		end

		tModel = anEditBox:GetAttribute("model");

		if not tModel then
			sClickBindingWarningKeys[anEditBox] = nil;

			return;
		end

		tModifier, tMouseButtonNum = strmatch(tModel, "^VUHDO_[%u_]*SPELL_ASSIGNMENTS%.(%l*)(%d+)%.##3$");

		if not tMouseButtonNum then
			sClickBindingWarningKeys[anEditBox] = nil;

			return;
		end

		tActionName, tClickText = VUHDO_getClickBindingConflict(tModifier, tonumber(tMouseButtonNum));

		if not tActionName then
			sClickBindingWarningKeys[anEditBox] = nil;

			return;
		end

		tWarningKey = format("%s|%s", tActionName, tClickText);

		if sClickBindingWarningKeys[anEditBox] ~= tWarningKey then
			sClickBindingWarningKeys[anEditBox] = tWarningKey;

			VUHDO_Msg(format(VUHDO_I18N_CLICK_BINDING_CONFLICT, tActionName, tClickText), 1, 0.3, 0.3);
		end

		aHintLabel:SetText(VUHDO_I18N_WARNING);
		aHintLabel:SetTextColor(1, 0.3, 0.3, 1);

		return;

	end
end



--
local function VUHDO_getItemIdFromAction(anAction)

	if not anAction then
		return nil;
	end

	return tonumber(strmatch(anAction, "^item:(%d+)$"));

end



--
local function VUHDO_onItemNameOverlayFocusChanged(anEditBox)

	VUHDO_newOptionsSpellEditBoxCheckSpell(anEditBox);

	return;

end



--
local tOverlay;
local tHint;
local function VUHDO_getItemNameOverlay(anEditBox)

	tOverlay = anEditBox["vuhdoItemNameOverlay"];

	if not tOverlay then
		tOverlay = anEditBox:CreateFontString(nil, "OVERLAY");

		tOverlay:SetJustifyH("LEFT");
		tOverlay:SetWordWrap(false);

		tHint = _G[anEditBox:GetName() .. "Hint"];

		VUHDO_PixelUtil.SetPoint(tOverlay, "LEFT", anEditBox, "LEFT", 1, 0);
		VUHDO_PixelUtil.SetPoint(tOverlay, "RIGHT", tHint, "LEFT", -4, 0);

		anEditBox["vuhdoItemNameOverlay"] = tOverlay;

		anEditBox:HookScript("OnEditFocusGained", VUHDO_onItemNameOverlayFocusChanged);
		anEditBox:HookScript("OnEditFocusLost", VUHDO_onItemNameOverlayFocusChanged);
	end

	return tOverlay;

end



do
	--
	local tLabel;
	local tText, tR, tG, tB;
	local tItemId;
	local tItemName;
	local tOverlay;
	local tIsItemNameShown;
	function VUHDO_newOptionsSpellEditBoxCheckSpell(anEditBox, anIsCustom)

		tText, tR, tG, tB = VUHDO_isActionValid(anEditBox:GetText(), anIsCustom);
		tLabel = _G[anEditBox:GetName() .. "Hint"];

		anEditBox["skinKeepTextColor"] = true;

		tItemId = VUHDO_getItemIdFromAction(anEditBox:GetText());
		tItemName = nil;
		tOverlay = anEditBox["vuhdoItemNameOverlay"];

		if tItemId then
			tText = format("%s %d", VUHDO_I18N_ITEM, tItemId);

			tItemName = GetItemInfo(tItemId);
		end

		tIsItemNameShown = tItemId and tItemName and not anEditBox:HasFocus();

		if tIsItemNameShown then
			tOverlay = VUHDO_getItemNameOverlay(anEditBox);

			tOverlay:SetFont(anEditBox:GetFont());
			tOverlay:SetTextColor(1, 1, 1, 1);
			tOverlay:SetShadowColor(anEditBox:GetShadowColor());
			tOverlay:SetShadowOffset(anEditBox:GetShadowOffset());
			tOverlay:SetText(tItemName);

			tOverlay:Show();

			anEditBox:SetTextColor(1, 1, 1, 0);
		else
			if tItemId and not tItemName then
				RequestLoadItemDataByID(tItemId);
			end

			if tOverlay then
				tOverlay:Hide();
			end
		end

		if (tText ~= nil) then
			if not tIsItemNameShown then
				anEditBox:SetTextColor(1, 1, 1, 1);
			end

			tLabel:SetText(tText);
			tLabel:SetTextColor(tR, tG, tB, 1);
		else
			anEditBox:SetTextColor(0.8, 0.8, 1, 1);

			tLabel:SetText("");
		end

		VUHDO_newOptionsSpellEditBoxCheckClickBinding(anEditBox, tLabel);

		return;

	end
end



--
local tFrame;
local function VUHDO_addSpellEditBox(aScrollPanel, anIndex)

	tFrame = CreateFrame("Frame", aScrollPanel:GetName() .. "E" .. anIndex, aScrollPanel, "VuhDoNewOptionsSpellMouseEditBoxTemplate");

	VUHDO_PixelUtil.SetPoint(tFrame, "TOPLEFT", aScrollPanel:GetName(), "TOPLEFT", 23, -(anIndex - 1) * tFrame:GetHeight() - 7);
	_G[tFrame:GetName() .. "LabelLabel"]:SetText(sButtonTitles[anIndex] or (VUHDO_I18N_BUTTON .. " " .. anIndex));

	return tFrame;

end



do
	--
	local tFrame;
	function VUHDO_newOptionsSpellMouseScrollPanelOnLoad(aScrollPanel)

		for tCnt = 1, VUHDO_NUM_MOUSE_BUTTONS do
			tFrame = VUHDO_addSpellEditBox(aScrollPanel, tCnt);
		end

		VUHDO_PixelUtil.SetHeight(aScrollPanel, VUHDO_NUM_MOUSE_BUTTONS * tFrame:GetHeight() + 18);

		return;

	end
end