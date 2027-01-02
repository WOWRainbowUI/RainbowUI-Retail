--- @class NumyConfigNS
local ns = select(2, ...);

--- @class NumyConfig
local Config = ns.Config;
local resolve = Config.resolve;

--- @param label NumyConfig_DynamicString
--- @param settingKey string|number
--- @param tooltip NumyConfig_DynamicString?
--- @param defaultValue boolean?
--- @param dbTableOverride table?
--- @return SettingsListElementInitializer initializer
--- @return AddOnSettingMixin setting
function Config:MakeCheckbox(label, settingKey, tooltip, defaultValue, dbTableOverride)
    defaultValue = self:ResolveDefaultValue(settingKey, defaultValue);

    local setting = self:RegisterSetting(settingKey, dbTableOverride or self.db, Settings.VarType.Boolean, resolve(label), defaultValue);
    local initializer = self:AddInitializer(Settings.CreateCheckboxInitializer(setting, nil, resolve(tooltip)), label, tooltip);

    return initializer, setting;
end
