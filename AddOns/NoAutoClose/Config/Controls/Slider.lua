--- @class NumyConfigNS
local ns = select(2, ...);

--- @class NumyConfig
local Config = ns.Config;
local resolve = Config.resolve;

--- @param label NumyConfig_DynamicString
--- @param settingKey string|number
--- @param tooltip NumyConfig_DynamicString?
--- @param options NumyConfig_SliderOptions # see Settings.CreateSliderOptions
--- @param defaultValue number?
--- @param dbTableOverride table?
--- @return SettingsListElementInitializer initializer
--- @return AddOnSettingMixin setting
function Config:MakeSlider(label, settingKey, tooltip, options, defaultValue, dbTableOverride)
    defaultValue = self:ResolveDefaultValue(settingKey, defaultValue);

    local setting = self:RegisterSetting(settingKey, dbTableOverride or self.db, Settings.VarType.Number, resolve(label), defaultValue);
    local textOnly = true; -- re-initializing would interrupt dragging the slider
    local initializer = self:AddInitializer(Settings.CreateSliderInitializer(setting, options, resolve(tooltip)), label, tooltip, textOnly);

    return initializer, setting;
end
