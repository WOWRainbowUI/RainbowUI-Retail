--- @class NumyConfigNS
local ns = select(2, ...);

--- @class NumyConfig
local Config = ns.Config;

--- @class NumyConfigBuilder
local ConfigBuilderMixin = {};

--- @private
--- @param moduleDb table
--- @param category SettingsCategoryMixin
--- @param layout SettingsVerticalLayoutMixin
--- @param isExpanded fun(): boolean
function ConfigBuilderMixin:Init(moduleDb, category, layout, isExpanded)
    self.db = moduleDb;
    self.category = category;
    self.layout = layout;
    self.isExpanded = isExpanded;
    self.defaults = {};

    self.sliderOptions = {
        scale = self:MakeSliderOptions(0.5, 2, 0.05, function(value) return ('%.1fx'):format(value); end),
        percent = self:MakeSliderOptions(0, 1, 0.01, function(value) return ('%d%%'):format(100 * value); end),
    };
end

--- @param initializer NumyConfig_SettingsExpandableSectionInitializer
function ConfigBuilderMixin:SetExpandInitializer(initializer)
    self.expandInitializer = initializer;
end

--- @return NumyConfig_SettingsExpandableSectionInitializer
function ConfigBuilderMixin:GetExpandInitializer()
    return self.expandInitializer;
end

--- @param initializer SettingsElementHierarchyMixin
function ConfigBuilderMixin:SetEnableInitializer(initializer)
    self.enableInitializer = initializer;
end

local function applyDefaults(dbTable, defaults, nested)
    for k, v in pairs(defaults) do
        if dbTable[k] == nil then
            dbTable[k] = v;
        end
        if nested and type(v) == "table" and type(dbTable[k]) == "table" then
            applyDefaults(dbTable[k], v, true);
        end
    end
end

--- @param defaults table
--- @param applyDefaultsToNilValues boolean? # If true, any nil values in self.db will be set to the default value
--- @param applyNestedDefaults boolean? # If true, nested tables will have their defaults applied recursively
function ConfigBuilderMixin:SetDefaults(defaults, applyDefaultsToNilValues, applyNestedDefaults)
    self.defaults = defaults;
    if applyDefaultsToNilValues then
        applyDefaults(self.db, defaults, applyNestedDefaults);
    end
end

--- @param callback fun(setting: AddOnSettingMixin, value: boolean)?
function ConfigBuilderMixin:SetDefaultCallback(callback)
    self.defaultCallback = callback;
end

local hidePredicate = function() return false; end;

--- @param initializersToRemove SettingsSearchableElementMixin[]
function ConfigBuilderMixin:RemoveInitializers(initializersToRemove)
    -- actually removing the predicates from the layout caused some error that I didn't feel like investigating
    for _, initializerToRemove in pairs(initializersToRemove) do
        initializerToRemove:AddShownPredicate(hidePredicate);
    end
    Config:NotifyChange();
end

--- Moves the given initializers to be after the target initializer in the layout. Automatically redraws the layout.
--- @param initializersToMove SettingsElementHierarchyMixin[] # initializers will end up in the order they are given
--- @param targetInitializer SettingsElementHierarchyMixin? # defaults to the enable initializer
function ConfigBuilderMixin:MoveInitializersAfter(initializersToMove, targetInitializer)
    targetInitializer = targetInitializer or self.enableInitializer;
    local initializers = self.layout:GetInitializers();
    local targetIndex = tIndexOf(initializers, targetInitializer);
    if not targetIndex then
        error("Target initializer not found in layout");
    end
    for _, initializerToMove in ipairs_reverse(initializersToMove) do
        if initializerToMove == targetInitializer then
            error("Cannot move initializer after itself");
        end
        tDeleteItem(initializers, initializerToMove);
        table.insert(initializers, targetIndex + 1, initializerToMove);
    end

    Config:NotifyChange();
end

--- @param text NumyConfig_DynamicString
--- @param tooltip NumyConfig_DynamicString?
--- @param indent number? # default 0
--- @return SettingsListElementInitializer initializer
function ConfigBuilderMixin:MakeHeader(text, tooltip, indent)
    local initializer = Config:MakeHeader(text, tooltip, indent);
    initializer:AddShownPredicate(self.isExpanded);

    return initializer;
end

--- @param text NumyConfig_DynamicString
--- @param indent number? # default 0
--- @return SettingsListElementInitializer initializer
function ConfigBuilderMixin:MakeText(text, indent)
    local initializer = Config:MakeText(text, indent);
    initializer:AddShownPredicate(self.isExpanded);

    return initializer;
end

--- @param label NumyConfig_DynamicString
--- @param onClick fun(self: Button)
--- @param tooltip NumyConfig_DynamicString?
--- @return SettingsListElementInitializer initializer
function ConfigBuilderMixin:MakeButton(label, onClick, tooltip)
    local initializer = Config:MakeButton(label, onClick, tooltip);
    initializer:AddShownPredicate(self.isExpanded);

    return initializer;
end

--- @param label NumyConfig_DynamicString
--- @param settingKey string|number
--- @param tooltip NumyConfig_DynamicString?
--- @param callback fun(setting: AddOnSettingMixin, value: boolean)?
--- @param defaultValue boolean?
--- @param overrideTable table?
--- @return SettingsListElementInitializer initializer
--- @return AddOnSettingMixin setting
function ConfigBuilderMixin:MakeCheckbox(label, settingKey, tooltip, callback, defaultValue, overrideTable)
    if defaultValue == nil then
        defaultValue = self.defaults[settingKey];
    end
    local initializer, setting = Config:MakeCheckbox(label, settingKey, tooltip, defaultValue, overrideTable or self.db);
    initializer:AddShownPredicate(self.isExpanded);
    if self.defaultCallback then
        setting:SetValueChangedCallback(self.defaultCallback);
    end
    if callback then
        setting:SetValueChangedCallback(callback);
    end

    return initializer, setting;
end

--- @param minValue number? # default 0
--- @param maxValue number? # default 1
--- @param rate number? # Size between steps; Defaults to 100 steps
--- @param displayFormatter nil|fun(value: number): string # optional Right text formatter
--- @return NumyConfig_SliderOptions
function ConfigBuilderMixin:MakeSliderOptions(minValue, maxValue, rate, displayFormatter)
    local sliderOptions = Settings.CreateSliderOptions(minValue, maxValue, rate);
    if displayFormatter then
        sliderOptions:SetLabelFormatter(MinimalSliderWithSteppersMixin.Label.Right, displayFormatter);
    end

    return sliderOptions --[[@as NumyConfig_SliderOptions]];
end

--- @param label NumyConfig_DynamicString
--- @param settingKey string|number
--- @param tooltip NumyConfig_DynamicString?
--- @param options NumyConfig_SliderOptions
--- @param callback fun(setting: AddOnSettingMixin, value: number)?
--- @param defaultValue number?
--- @param overrideTable table?
--- @return SettingsListElementInitializer initializer
--- @return AddOnSettingMixin setting
function ConfigBuilderMixin:MakeSlider(label, settingKey, tooltip, options, callback, defaultValue, overrideTable)
    if defaultValue == nil then
        defaultValue = self.defaults[settingKey];
    end
    local initializer, setting = Config:MakeSlider(label, settingKey, tooltip, options, defaultValue, overrideTable or self.db);
    initializer:AddShownPredicate(self.isExpanded);
    if self.defaultCallback then
        setting:SetValueChangedCallback(self.defaultCallback);
    end
    if callback then
        setting:SetValueChangedCallback(callback);
    end

    return initializer, setting;
end

--- @param label NumyConfig_DynamicString
--- @param settingKey string|number
--- @param tooltip NumyConfig_DynamicString?
--- @param options NumyConfig_DropDownOptions|fun(): NumyConfig_DropDownOptions
--- @param callback fun(setting: AddOnSettingMixin, value: any)?
--- @param defaultValue any?
--- @param overrideTable table?
--- @param controlType Settings.ControlType?
--- @param useProxy boolean?
--- @return SettingsListElementInitializer initializer
--- @return AddOnSettingMixin setting
function ConfigBuilderMixin:MakeDropdown(label, settingKey, tooltip, options, callback, defaultValue, overrideTable, controlType, useProxy)
    if defaultValue == nil then
        defaultValue = self.defaults[settingKey];
    end
    local initializer, setting = Config:MakeDropdown(label, settingKey, tooltip, options, defaultValue, overrideTable or self.db, controlType, useProxy);
    initializer:AddShownPredicate(self.isExpanded);
    if self.defaultCallback then
        setting:SetValueChangedCallback(self.defaultCallback);
    end
    if callback then
        setting:SetValueChangedCallback(callback);
    end

    return initializer, setting;
end

--- @param label NumyConfig_DynamicString
--- @param tooltip NumyConfig_DynamicString?
--- @param getOptions fun(): NumyConfig_MultiSelectOption[]
--- @param isSelected fun(value: any): boolean
--- @param setSelected fun(value: any, selected: boolean)
--- @param getSummaryText fun(): string?
--- @param resetToDefault fun()?
--- @return SettingsListElementInitializer initializer
function ConfigBuilderMixin:MakeMultiSelectDropdown(label, tooltip, getOptions, isSelected, setSelected, getSummaryText, resetToDefault)
    local initializer = Config:MakeMultiSelectDropdown(label, tooltip, getOptions, isSelected, setSelected, getSummaryText, resetToDefault);
    initializer:AddShownPredicate(self.isExpanded);

    return initializer;
end

--- @param label NumyConfig_DynamicString
--- @param settingKey string|number
--- @param tooltip NumyConfig_DynamicString?
--- @param options NumyConfig_DropDownOptions|fun(): NumyConfig_DropDownOptions
--- @param playSoundCallback fun(sound: string)
--- @param callback fun(setting: AddOnSettingMixin, value: any)?
--- @param defaultValue any?
--- @param overrideTable table?
--- @return SettingsListElementInitializer initializer
--- @return AddOnSettingMixin setting
function ConfigBuilderMixin:MakeSoundSelector(label, settingKey, tooltip, options, playSoundCallback, callback, defaultValue, overrideTable)
    if defaultValue == nil then
        defaultValue = self.defaults[settingKey];
    end
    local initializer, setting = Config:MakeSoundSelector(label, settingKey, tooltip, options, playSoundCallback, defaultValue, overrideTable or self.db);
    initializer:AddShownPredicate(self.isExpanded);
    if self.defaultCallback then
        setting:SetValueChangedCallback(self.defaultCallback);
    end
    if callback then
        setting:SetValueChangedCallback(callback);
    end

    return initializer, setting;
end

--- @param label NumyConfig_DynamicString
--- @param settingKey string|number
--- @param tooltip NumyConfig_DynamicString?
--- @param callback fun(setting: AddOnSettingMixin, value: string)?
--- @param defaultValue string?
--- @param overrideTable table?
--- @return SettingsListElementInitializer initializer
--- @return AddOnSettingMixin setting
function ConfigBuilderMixin:MakeInput(label, settingKey, tooltip, callback, defaultValue, overrideTable)
    if defaultValue == nil then
        defaultValue = self.defaults[settingKey];
    end
    local initializer, setting = Config:MakeInput(label, settingKey, tooltip, defaultValue, overrideTable or self.db);
    initializer:AddShownPredicate(self.isExpanded);
    if self.defaultCallback then
        setting:SetValueChangedCallback(self.defaultCallback);
    end
    if callback then
        setting:SetValueChangedCallback(callback);
    end

    return initializer, setting;
end

--- @param label NumyConfig_DynamicString
--- @param settingKey string|number
--- @param tooltip NumyConfig_DynamicString?
--- @param callback fun(setting: AddOnSettingMixin, value: number)?
--- @param defaultValue number?
--- @param overrideTable table?
--- @param minValue number?
--- @param maxValue number?
--- @param decimals number? # round to this many decimals; not rounded by default
--- @return SettingsListElementInitializer initializer
--- @return AddOnSettingMixin setting
function ConfigBuilderMixin:MakeNumberInput(label, settingKey, tooltip, callback, defaultValue, overrideTable, minValue, maxValue, decimals)
    if defaultValue == nil then
        defaultValue = self.defaults[settingKey];
    end
    local initializer, setting = Config:MakeNumberInput(label, settingKey, tooltip, defaultValue, overrideTable or self.db, minValue, maxValue, decimals);
    initializer:AddShownPredicate(self.isExpanded);
    if self.defaultCallback then
        setting:SetValueChangedCallback(self.defaultCallback);
    end
    if callback then
        setting:SetValueChangedCallback(callback);
    end

    return initializer, setting;
end

--- @param label NumyConfig_DynamicString
--- @param onSubmit fun(text: string)
--- @param tooltip NumyConfig_DynamicString?
--- @return SettingsListElementInitializer initializer
function ConfigBuilderMixin:MakeSubmitInput(label, onSubmit, tooltip)
    local initializer = Config:MakeSubmitInput(label, onSubmit, tooltip);
    initializer:AddShownPredicate(self.isExpanded);

    return initializer;
end

--- @param label NumyConfig_DynamicString
--- @param settingKey string|number
--- @param tooltip NumyConfig_DynamicString?
--- @param callback fun(setting: AddOnSettingMixin, value: ColorRGBData|ColorRGBAData)?
--- @param defaultValue ColorRGBData|ColorRGBAData|nil
--- @param overrideTable table?
--- @return SettingsListElementInitializer initializer
--- @return AddOnSettingMixin setting
function ConfigBuilderMixin:MakeColorPicker(label, settingKey, tooltip, callback, defaultValue, overrideTable)
    if defaultValue == nil then
        defaultValue = self.defaults[settingKey];
    end
    local initializer, setting = Config:MakeColorPicker(label, settingKey, tooltip, defaultValue, overrideTable or self.db);
    initializer:AddShownPredicate(self.isExpanded);
    if self.defaultCallback then
        setting:SetValueChangedCallback(self.defaultCallback);
    end
    if callback then
        setting:SetValueChangedCallback(callback);
    end

    return initializer, setting;
end

--- @param label NumyConfig_DynamicString
--- @param settingKey string|number
--- @param tooltip NumyConfig_DynamicString?
--- @param callback fun(setting: AddOnSettingMixin, value: string?)? # value is nil when unbound
--- @param defaultValue string?
--- @param overrideTable table?
--- @param buttons NumyConfig_RowButtonInfo[]?
--- @return SettingsListElementInitializer initializer
--- @return AddOnSettingMixin setting
function ConfigBuilderMixin:MakeKeybinding(label, settingKey, tooltip, callback, defaultValue, overrideTable, buttons)
    if defaultValue == nil then
        defaultValue = self.defaults[settingKey];
    end
    local initializer, setting = Config:MakeKeybinding(label, settingKey, tooltip, defaultValue, overrideTable or self.db, buttons);
    initializer:AddShownPredicate(self.isExpanded);
    if self.defaultCallback then
        setting:SetValueChangedCallback(self.defaultCallback);
    end
    if callback then
        setting:SetValueChangedCallback(function(_, value) callback(setting, value ~= '' and value or nil); end);
    end

    return initializer, setting;
end

--- @param label NumyConfig_DynamicString
--- @param onClick fun(button: Button, buttonIndex: number)
--- @param tooltip NumyConfig_DynamicString?
--- @param buttonTexts table<number, NumyConfig_DynamicString|NumyConfig_MultiButtonInfo>
--- @return SettingsListElementInitializer initializer
function ConfigBuilderMixin:MakeMultiButton(label, onClick, tooltip, buttonTexts)
    local initializer = Config:MakeMultiButton(label, onClick, tooltip, buttonTexts);
    initializer:AddShownPredicate(self.isExpanded);

    return initializer;
end

--- @generic T
--- @param getEntries fun(): T[]
--- @param makeRows fun(getEntry: (fun(): T?), index: number, entry: table)
--- @param shownPredicate (fun(): boolean)? # extra shown predicate for every row, on top of the section's
function ConfigBuilderMixin:MakeList(getEntries, makeRows, shownPredicate)
    local isExpanded = self.isExpanded;
    Config:MakeList(getEntries, makeRows, function()
        return isExpanded() and (not shownPredicate or shownPredicate());
    end);
end

--- @param moduleDb table
--- @param isExpanded fun(): boolean
--- @return NumyConfigBuilder configBuilder
function Config:MakeConfigBuilder(moduleDb, isExpanded)
    return CreateAndInitFromMixin(ConfigBuilderMixin, moduleDb, self.category, self.layout, isExpanded);
end
