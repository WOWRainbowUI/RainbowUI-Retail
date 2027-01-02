--- @class NumyConfigNS
local ns = select(2, ...);

--- @class NumyConfig
local Config = ns.Config;
local resolve = Config.resolve;

--- @param text NumyConfig_DynamicString
--- @param tooltip NumyConfig_DynamicString?
--- @param indent number? # default 0
--- @return SettingsListElementInitializer
function Config:MakeHeader(text, tooltip, indent)
    local data = { name = resolve(text), tooltip = resolve(tooltip), indent = indent or 0 };
    --- @type SettingsListElementInitializer
    local headerInitializer = Settings.CreateElementInitializer("NoAutoClose_SettingsHeaderTemplate", data);

    return self:AddInitializer(headerInitializer, text, tooltip);
end

NoAutoClose_SettingsHeaderMixin = CreateFromMixins(DefaultTooltipMixin);
--- @class NumyConfig_HeaderMixin
local mixin = NoAutoClose_SettingsHeaderMixin;

function mixin:Init(initializer)
    local data = initializer:GetData();
    self.Title:SetTextToFit(initializer:GetName());
    local indent = data.indent or 0;
    self.Title:SetPoint('TOPLEFT', (7 + (indent * 15)), -16);

    self:SetCustomTooltipAnchoring(self.Title, "ANCHOR_RIGHT");

    self:SetTooltipFunc(function() Settings.InitTooltip(initializer:GetName(), initializer:GetTooltip()) end);
end
