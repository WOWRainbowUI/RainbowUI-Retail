--- @class NumyConfigNS
local ns = select(2, ...);

--- @class NumyConfig
local Config = ns.Config;
local resolve = Config.resolve;

--- @param label NumyConfig_DynamicString
--- @param onClick fun(button: Button, buttonIndex: number)
--- @param tooltip NumyConfig_DynamicString?
--- @param buttonTexts table<number, NumyConfig_DynamicString|NumyConfig_MultiButtonInfo>
--- @return SettingsListElementInitializer initializer
function Config:MakeMultiButton(label, onClick, tooltip, buttonTexts)
    local data = {
        name = resolve(label),
        tooltip = resolve(tooltip),
        buttonTexts = buttonTexts,
        OnButtonClick = onClick,
    };
    local initializer = Settings.CreateSettingInitializer('NoAutoClose_SettingsMultiButtonControlTemplate', data);
    initializer:AddSearchTags(data.name);
    local hasDynamicButtonText = false;
    for _, buttonText in pairs(buttonTexts) do
        hasDynamicButtonText = hasDynamicButtonText
            or type(buttonText) == 'function'
            or (type(buttonText) == 'table' and (type(buttonText.text) == 'function' or buttonText.isEnabled ~= nil or buttonText.dropdown ~= nil));
    end
    if hasDynamicButtonText and type(label) ~= 'function' then
        label = function() return data.name; end; -- marks the row as dynamic, so the button texts refresh too
    end

    return self:AddInitializer(initializer, label, tooltip);
end

NoAutoClose_SettingsMultiButtonControlMixin = CreateFromMixins(SettingsListElementMixin);
--- @class NumyConfig_MultiButtonControlMixin
local mixin = NoAutoClose_SettingsMultiButtonControlMixin;

function mixin:Init(initializer)
    SettingsListElementMixin.Init(self, initializer);
    --- @param button Button
    local function onClick(button)
        self.data.OnButtonClick(button, button:GetID());
    end
    --- @param button Button
    local function onEnter(button)
        local buttonText = self.data.buttonTexts[button:GetID()];
        local buttonTooltip = type(buttonText) == 'table' and resolve(buttonText.tooltip);
        GameTooltip:SetOwner(button, "ANCHOR_TOP");
        if buttonTooltip then
            GameTooltip_AddHighlightLine(GameTooltip, buttonTooltip);
        else
            GameTooltip_AddHighlightLine(GameTooltip, initializer:GetName(), false);
            GameTooltip_AddNormalLine(GameTooltip, initializer:GetTooltip());
        end
        GameTooltip:Show();
    end
    local function onLeave() GameTooltip:Hide(); end
    self.ButtonContainer.buttonPool:ReleaseAll();
    self.ButtonContainer.plainButtonPool:ReleaseAll();
    self.ButtonContainer.dropdownPool:ReleaseAll();

    local anchorTarget;
    for i, buttonText in ipairs(self.data.buttonTexts) do
        local button;
        local isDropdown = type(buttonText) == "table" and buttonText.dropdown ~= nil;
        if isDropdown then
            local info = buttonText --[[@as NumyConfig_MultiButtonInfo]];
            local dropdown = self.ButtonContainer.dropdownPool:Acquire();
            dropdown:SetWidth(info.width or 110);
            Config:SetupMultiSelect(dropdown, info.dropdown);
            dropdown:SetTooltip(info.tooltip and function(tooltip) GameTooltip_SetTitle(tooltip, resolve(info.tooltip)); end or nil);
            button = dropdown;
        elseif type(buttonText) ~= "table" or buttonText.text then
            button = self.ButtonContainer.buttonPool:Acquire();
            button:SetTextToFit(resolve((type(buttonText) == "table" and buttonText.text or buttonText) --[[@as NumyConfig_DynamicString]]));
        else
            button = self.ButtonContainer.plainButtonPool:Acquire();
            button:SetSize(22, 22);
            if buttonText.atlas then
                button:SetNormalAtlas(buttonText.atlas);
            elseif buttonText.texture then
                button:SetNormalTexture(buttonText.texture);
            end
        end
        button:SetID(i);
        button:Show();
        if i == 1 then
            button:SetPoint("LEFT", self.ButtonContainer, "LEFT", 0, 0);
        else
            button:SetPoint("LEFT", anchorTarget, "RIGHT", 5, 0);
        end
        if not isDropdown then
            button:SetScript("OnClick", onClick);
            button:SetScript("OnEnter", onEnter);
            button:SetScript("OnLeave", onLeave);
            button:SetMotionScriptsWhileDisabled(true);
        end
        anchorTarget = button;
    end

    self:EvaluateState();
end

function mixin:EvaluateState()
    SettingsListElementMixin.EvaluateState(self);
    local enabled = SettingsControlMixin.IsEnabled(self); ---@diagnostic disable-line: param-type-mismatch

    --- @param button Button
    local function isButtonEnabled(button)
        local buttonText = self.data.buttonTexts[button:GetID()];

        return enabled and not (type(buttonText) == "table" and buttonText.isEnabled and not buttonText.isEnabled());
    end
    for button in self.ButtonContainer.buttonPool:EnumerateActive() do
        button:SetEnabled(isButtonEnabled(button));
    end
    for button in self.ButtonContainer.plainButtonPool:EnumerateActive() do
        local buttonEnabled = isButtonEnabled(button);
        button:SetEnabled(buttonEnabled);
        button:GetNormalTexture():SetDesaturated(not buttonEnabled);
        button:SetAlpha(buttonEnabled and 1 or 0.5);
    end
    for dropdown in self.ButtonContainer.dropdownPool:EnumerateActive() do
        dropdown:SetEnabled(isButtonEnabled(dropdown));
    end
    self:DisplayEnabled(enabled);
end

--- @return boolean
function mixin:IsInteracting()
    for dropdown in self.ButtonContainer.dropdownPool:EnumerateActive() do
        if dropdown:IsMenuOpen() then
            return true;
        end
    end

    return false;
end
