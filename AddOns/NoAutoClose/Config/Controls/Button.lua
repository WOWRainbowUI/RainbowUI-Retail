--- @class NumyConfigNS
local ns = select(2, ...);

--- @class NumyConfig
local Config = ns.Config;
local resolve = Config.resolve;

--- @param label NumyConfig_DynamicString
--- @param onClick fun(self: Button)
--- @param tooltip NumyConfig_DynamicString?
--- @return SettingsListElementInitializer initializer
function Config:MakeButton(label, onClick, tooltip)
    local data = {
        name = resolve(label),
        tooltip = resolve(tooltip),
        buttonText = resolve(label),
        OnButtonClick = onClick,
    };
    local initializer = Settings.CreateSettingInitializer('NoAutoClose_SettingsButtonControlTemplate', data);
    initializer:AddSearchTags(data.name);

    return self:AddInitializer(initializer, label, tooltip);
end

NoAutoClose_SettingsButtonControlMixin = CreateFromMixins(SettingsListElementMixin);
--- @class NumyConfig_ButtonControlMixin
local mixin = NoAutoClose_SettingsButtonControlMixin;

function mixin:Init(initializer)
    SettingsListElementMixin.Init(self, initializer);

    self.Button:SetText(initializer:GetName());
    self.Button:SetScript("OnClick", self.data.OnButtonClick);
    self.Button:SetScript("OnEnter", function(button)
        GameTooltip:SetOwner(button, "ANCHOR_TOP");
        GameTooltip_AddHighlightLine(GameTooltip, initializer:GetName());
        GameTooltip_AddNormalLine(GameTooltip, initializer:GetTooltip());
        GameTooltip:Show();
    end);
    self.Button:SetScript("OnLeave", function() GameTooltip:Hide(); end);

    self:EvaluateState();
end

function mixin:EvaluateState()
    SettingsListElementMixin.EvaluateState(self);
    local enabled = SettingsControlMixin.IsEnabled(self); ---@diagnostic disable-line: param-type-mismatch

    self.Button:SetEnabled(enabled);
    self:DisplayEnabled(enabled);
end
