--- @class NumyConfigNS
local ns = select(2, ...);

--- @class NumyConfig
local Config = ns.Config;
local resolve = Config.resolve;

--- A dropdown with a checkbox per option; the menu stays open while ticking, and refreshes its checkmarks after every click.
--- @param label NumyConfig_DynamicString
--- @param tooltip NumyConfig_DynamicString?
--- @param getOptions fun(): NumyConfig_MultiSelectOption[] # called each time the menu opens
--- @param isSelected fun(value: any): boolean
--- @param setSelected fun(value: any, selected: boolean)
--- @param getSummaryText fun(): string? # text of the closed dropdown
--- @param resetToDefault fun()? # called by the Defaults buttons; without it, Defaults leaves the selection alone
--- @return SettingsListElementInitializer initializer
function Config:MakeMultiSelectDropdown(label, tooltip, getOptions, isSelected, setSelected, getSummaryText, resetToDefault)
    --- @type NumyConfig_MultiSelectData
    local data = {
        name = resolve(label),
        tooltip = resolve(tooltip),
        getOptions = getOptions,
        isSelected = isSelected,
        setSelected = setSelected,
        getSummaryText = getSummaryText,
    };
    local initializer = Settings.CreateSettingInitializer('NoAutoClose_SettingsMultiSelectDropdownTemplate', data);
    self:AddInitializer(initializer, label, tooltip);
    self.dynamicRows[initializer] = Config.DynamicRowRefresh.Reinitialize; -- the selection may change outside the menu
    if resetToDefault then
        -- a proxy setting, so both Defaults buttons reach it: applying its default calls resetToDefault
        local proxy = setmetatable({}, {
            __index = function() return 'current'; end,
            __newindex = function() resetToDefault(); end,
        });
        self:RegisterSetting('selection', proxy, Settings.VarType.String, resolve(label), 'default');
    end

    return initializer;
end

--- Checkboxes and action buttons, as in MakeMultiSelectDropdown; also used by multi-button rows
--- @private
--- @param dropdown WowStyle2DropdownTemplate
--- @param info NumyConfig_MultiSelectInfo
function Config:SetupMultiSelect(dropdown, info)
    dropdown:SetSelectionText(function() return info.getSummaryText(); end);
    dropdown:SetupMenu(function(_, rootDescription)
        for _, option in ipairs(info.getOptions()) do
            if option.onClick then
                rootDescription:CreateButton(option.text, option.onClick);
            else
                rootDescription:CreateCheckbox(
                    option.text,
                    function() return info.isSelected(option.value); end,
                    function() info.setSelected(option.value, not info.isSelected(option.value)); end
                );
            end
        end
    end);
    dropdown:GenerateMenu(); -- SetupMenu skips this while the dropdown is hidden, which would leave a stale summary
end

NoAutoClose_SettingsMultiSelectDropdownMixin = CreateFromMixins(SettingsListElementMixin);
--- @class NumyConfig_MultiSelectDropdownMixin
local mixin = NoAutoClose_SettingsMultiSelectDropdownMixin;

function mixin:OnLoad()
    SettingsListElementMixin.OnLoad(self);

    self.Control = CreateFrame("Frame", nil, self, "SettingsDropdownWithButtonsTemplate");
    self.Control:SetPoint("LEFT", self, "CENTER", -48, 3); -- same as Blizzard's dropdown rows
    self.Control:HideSteppers();
end

--- @param initializer SettingsListElementInitializer
function mixin:Init(initializer)
    SettingsListElementMixin.Init(self, initializer);
    Config:SetupMultiSelect(self.Control.Dropdown, self.data);

    self:EvaluateState();
end

--- @return boolean
function mixin:IsInteracting()
    return self.Control.Dropdown:IsMenuOpen();
end

function mixin:EvaluateState()
    SettingsListElementMixin.EvaluateState(self);
    local enabled = SettingsControlMixin.IsEnabled(self); ---@diagnostic disable-line: param-type-mismatch

    self.Control:SetEnabled(enabled);
    self:DisplayEnabled(enabled);
end
