--- @class NumyConfigNS
local ns = select(2, ...);

--- @class NumyConfig
local Config = ns.Config;
local resolve = Config.resolve;

--- @param label NumyConfig_DynamicString
--- @param settingKey string|number
--- @param tooltip NumyConfig_DynamicString?
--- @param defaultValue ColorRGBData?
--- @param dbTableOverride table?
--- @return SettingsListElementInitializer initializer
--- @return AddOnSettingMixin setting
function Config:MakeColorPicker(label, settingKey, tooltip, defaultValue, dbTableOverride)
    defaultValue = self:ResolveDefaultValue(settingKey, defaultValue);

    local setting = self:RegisterSetting(settingKey, dbTableOverride or self.db, 'table', resolve(label), defaultValue);
    local data = Settings.CreateSettingInitializerData(setting, nil, resolve(tooltip));

    local initializer = Settings.CreateSettingInitializer('NoAutoClose_SettingsColorControlTemplate', data);

    return self:AddInitializer(initializer, label, tooltip), setting;
end

NoAutoClose_SettingsColorControlMixin = CreateFromMixins(SettingsControlMixin);
--- @class NumyConfig_ColorControlMixin
local mixin = NoAutoClose_SettingsColorControlMixin;

--- @param colorData ColorRGBData
function mixin:SetColorVisual(colorData)
    local r, g, b = colorData.r, colorData.g, colorData.b;
    self.Text:SetTextColor(r, g, b);
    self.ColorSwatch.Color:SetVertexColor(r, g, b);
end

function mixin:Init(initializer)
    SettingsControlMixin.Init(self, initializer);

    self:SetColorVisual(self.data.setting:GetValue());

    self.ColorSwatch:SetScript("OnClick", function() self:OpenColorPicker() end);
    self.ColorSwatch:SetScript("OnEnter", function(button)
        GameTooltip:SetOwner(button, "ANCHOR_TOP");
        GameTooltip_AddHighlightLine(GameTooltip, initializer:GetName());
        GameTooltip_AddNormalLine(GameTooltip, initializer:GetTooltip());
        GameTooltip:Show();
    end);
    self.ColorSwatch:SetScript("OnLeave", function() GameTooltip:Hide(); end);

    self.Tooltip:SetScript("OnMouseUp", function()
        if self.ColorSwatch:IsEnabled() then
            self.ColorSwatch:Click();
        end
    end);

    self:EvaluateState();
end

--- @param value ColorRGBData
function mixin:SetValue(value)
    self:SetColorVisual(value);
end

function mixin:EvaluateState()
    SettingsControlMixin.EvaluateState(self);
    local enabled = self:IsEnabled();

    self.ColorSwatch:SetEnabled(enabled);
    if enabled then
        self.Text:SetTextColor(self.ColorSwatch.Color:GetVertexColor());
    else
        self.Text:SetTextColor(GRAY_FONT_COLOR:GetRGB());
    end
end

function mixin:OpenColorPicker()
    local setting = self.data.setting;
    local color = setting:GetValue();

    ColorPickerFrame:SetupColorPickerAndShow({
        r = color.r,
        g = color.g,
        b = color.b,
        opacity = color.a or nil,
        hasOpacity = color.a ~= nil,
        swatchFunc = function()
            local r, g, b = ColorPickerFrame:GetColorRGB();
            local a = ColorPickerFrame:GetColorAlpha();

            setting:SetValue({ r = r, g = g, b = b, a = a, });
        end,
        cancelFunc = function()
            local r, g, b, a = ColorPickerFrame:GetPreviousValues();

            setting:SetValue({ r = r, g = g, b = b, a = a, });
        end,
    });
end
