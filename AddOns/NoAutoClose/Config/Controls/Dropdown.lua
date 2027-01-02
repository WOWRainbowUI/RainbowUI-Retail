--- @class NumyConfigNS
local ns = select(2, ...);

--- @class NumyConfig
local Config = ns.Config;
local resolve = Config.resolve;

--- @param label NumyConfig_DynamicString
--- @param settingKey string|number
--- @param tooltip NumyConfig_DynamicString?
--- @param options NumyConfig_DropDownOptions|fun(): NumyConfig_DropDownOptions
--- @param defaultValue any?
--- @param dbTableOverride table?
--- @param controlType Settings.ControlType?
--- @param useProxy boolean?
--- @return SettingsListElementInitializer initializer
--- @return AddOnSettingMixin setting
function Config:MakeDropdown(label, settingKey, tooltip, options, defaultValue, dbTableOverride, controlType, useProxy)
    defaultValue = self:ResolveDefaultValue(settingKey, defaultValue);

    if type(defaultValue) == 'table' and controlType == Settings.ControlType.Checkbox and not useProxy then
        error("Default value for checkbox dropdowns must be a number value or useProxy must be true.");
    end

    local dbTable = dbTableOverride or self.db;
    local opts = self:FormatOptions(options, controlType, useProxy);
    if controlType == Settings.ControlType.Checkbox and useProxy then
        local proxy = {};
        local valueMap = {};
        for i, option in ipairs(opts()) do
            valueMap[i] = option._actualValue;
        end
        local orig = dbTable
        setmetatable(proxy, {
            __index = function()
                local value = orig[settingKey];
                local mask = 0;
                for i, optionValue in pairs(valueMap) do
                    if value[optionValue] then
                        mask = bit.bor(mask, bit.lshift(1, i - 1));
                    end
                end

                return mask;
            end,
            __newindex = function(_, _, v)
                for i, optionValue in pairs(valueMap) do
                    orig[settingKey][optionValue] = bit.band(v, bit.lshift(1, i - 1)) > 0;
                end
            end
        });
        dbTable = proxy;
        defaultValue = proxy[settingKey];
    end

    local setting = self:RegisterSetting(settingKey, dbTable, type(defaultValue), resolve(label), defaultValue);
    local initializer = self:AddInitializer(Settings.CreateDropdownInitializer(setting, opts, resolve(tooltip)), label, tooltip);

    return initializer, setting;
end
