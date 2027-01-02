--- @class NumyConfigNS
local ns = select(2, ...);

--- @class NumyConfig
local Config = ns.Config;
local resolve = Config.resolve;

--- @param label NumyConfig_DynamicString
--- @param settingKey string|number
--- @param tooltip NumyConfig_DynamicString?
--- @param defaultValue number|string|nil
--- @param dbTableOverride table?
--- @param valueParser NumyConfig_InputParser?
--- @param onSubmit nil|fun(text: string) # called with the trimmed text, unless it's empty
--- @return SettingsListElementInitializer initializer
--- @return AddOnSettingMixin setting
function Config:MakeInput(label, settingKey, tooltip, defaultValue, dbTableOverride, valueParser, onSubmit)
    defaultValue = self:ResolveDefaultValue(settingKey, defaultValue);

    local setting = self:RegisterSetting(settingKey, dbTableOverride or self.db, type(defaultValue), resolve(label), defaultValue);
    local data = Settings.CreateSettingInitializerData(setting, nil, resolve(tooltip));
    data.onSubmit = onSubmit;
    data.parseValue = valueParser;

    local initializer = Settings.CreateSettingInitializer('NoAutoClose_SettingsInputControlTemplate', data);

    return self:AddInitializer(initializer, label, tooltip), setting;
end

--- Like MakeInput, but stores a number. Text that isn't a number is reverted; numbers are clamped and rounded.
--- @param label NumyConfig_DynamicString
--- @param settingKey string|number
--- @param tooltip NumyConfig_DynamicString?
--- @param defaultValue number?
--- @param dbTableOverride table?
--- @param minValue number?
--- @param maxValue number?
--- @param decimals number? # round to this many decimals; not rounded by default
--- @return SettingsListElementInitializer initializer
--- @return AddOnSettingMixin setting
function Config:MakeNumberInput(label, settingKey, tooltip, defaultValue, dbTableOverride, minValue, maxValue, decimals)
    --- @type NumyConfig_InputParser
    local valueParser = function(text)
        local value = tonumber(text);
        if not value or value ~= value or value == math.huge or value == -math.huge then return nil; end

        if decimals then
            local multiplier = 10 ^ decimals;
            value = math.floor(value * multiplier + 0.5) / multiplier;
        end
        if minValue then value = math.max(value, minValue); end
        if maxValue then value = math.min(value, maxValue); end

        return value;
    end;

    return self:MakeInput(label, settingKey, tooltip, defaultValue, dbTableOverride, valueParser);
end

--- A text input that hands the confirmed text to onSubmit, then clears itself; e.g. to add an entry to a list.
--- @param label NumyConfig_DynamicString
--- @param onSubmit fun(text: string) # called with the trimmed text, unless it's empty
--- @param tooltip NumyConfig_DynamicString?
--- @return SettingsListElementInitializer initializer
function Config:MakeSubmitInput(label, onSubmit, tooltip)
    return self:MakeInput(label, 'text', tooltip, '', { text = '' }, nil, onSubmit);
end

NoAutoClose_SettingsInputControlMixin = CreateFromMixins(SettingsControlMixin);
--- @class NumyConfig_InputControlMixin
local mixin = NoAutoClose_SettingsInputControlMixin;

--- @param initializer SettingsListElementInitializer
function mixin:Init(initializer)
    SettingsControlMixin.Init(self, initializer);

    self.InputBox:SetText(tostring(self.data.setting:GetValue()));
    self.InputBox:SetScript("OnKeyUp", function(_, key)
        if key == "ENTER" then
            self:ConfirmInput();
        end
    end);
    self.InputBox:SetScript("OnTextChanged", function()
        self.OkayButton:SetShown(self.InputBox:GetText() ~= tostring(self.data.setting:GetValue()));
    end);

    self.OkayButton:SetScript("OnClick", function() self:ConfirmInput(); end);
end

--- @param value string|number
function mixin:SetValue(value)
    self.InputBox:SetText(tostring(value));
    self.OkayButton:Hide();
end

--- @return boolean
function mixin:IsInteracting()
    return self.InputBox:HasFocus();
end

function mixin:ConfirmInput()
    if self.data.onSubmit then
        local text = strtrim(self.InputBox:GetText());
        self:SetValue('');
        self.InputBox:ClearFocus();
        if text ~= '' then
            self.data.onSubmit(text);
        end

        return;
    end

    local setting = self.data.setting;
    local value = self.InputBox:GetText();
    if self.data.parseValue then
        value = self.data.parseValue(value);
    end
    if value ~= nil then
        setting:SetValue(value);
    end
    self:SetValue(setting:GetValue()); -- in case the value got changed/reformatted along the way
    self.InputBox:ClearFocus();
end
