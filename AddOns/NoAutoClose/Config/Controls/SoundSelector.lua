--- @class NumyConfigNS
local ns = select(2, ...);

--- @class NumyConfig
local Config = ns.Config;
local resolve = Config.resolve;

--- @param label NumyConfig_DynamicString
--- @param settingKey string|number
--- @param tooltip NumyConfig_DynamicString?
--- @param options NumyConfig_DropDownOptions|fun(): NumyConfig_DropDownOptions
--- @param playSoundCallback fun(sound: string)
--- @param defaultValue any?
--- @param dbTableOverride table?
--- @return SettingsListElementInitializer initializer
--- @return AddOnSettingMixin setting
function Config:MakeSoundSelector(label, settingKey, tooltip, options, playSoundCallback, defaultValue, dbTableOverride)
    defaultValue = self:ResolveDefaultValue(settingKey, defaultValue);

    local setting = self:RegisterSetting(settingKey, dbTableOverride or self.db, type(defaultValue), resolve(label), defaultValue);
    hooksecurefunc(setting, "SetValue", function(_, value)
        if playSoundCallback then
            playSoundCallback(value);
        end
    end);

    local data = {
        setting = setting,
        name = resolve(label),
        tooltip = resolve(tooltip),
        options = self:FormatOptions(options),
        playSoundCallback = playSoundCallback,
    };
    local initializer = Settings.CreateSettingInitializer('NoAutoClose_SettingsSoundSelectorTemplate', data);
    initializer:AddSearchTags(data.name);

    return self:AddInitializer(initializer, label, tooltip), setting;
end

NoAutoClose_SettingsSoundSelectorMixin = CreateFromMixins(SettingsDropdownControlMixin);
--- @class NumyConfig_SoundSelectorMixin: SettingsDropdownControlMixin
local mixin = NoAutoClose_SettingsSoundSelectorMixin;

--- @param initializer SettingsListElementInitializer
function mixin:Init(initializer)
    SettingsDropdownControlMixin.Init(self, initializer);
    --- @type NumyConfig_SoundData
    self.data = initializer:GetData();

    self.Control.IncrementButton:Hide();
    self.Control.DecrementButton:Hide();
end

function mixin:PlaySound()
    local sound = self.data.setting:GetValue();
    self.data.playSoundCallback(sound);
end
