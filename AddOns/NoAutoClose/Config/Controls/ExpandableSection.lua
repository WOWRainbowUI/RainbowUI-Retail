--- @class NumyConfigNS
local ns = select(2, ...);

--- @class NumyConfig
local Config = ns.Config;
local resolve = Config.resolve;

--- @param sectionName NumyConfig_DynamicString
--- @param tooltip NumyConfig_DynamicString?
--- @param setting AddOnSettingMixin? # If provided, it'll add a checkbox to the expand box to enable/disable the setting
--- @param checkboxTooltip NumyConfig_DynamicString? # Tooltip for the checkbox; only applies if a setting is provided
--- @return NumyConfig_SettingsExpandableSectionInitializer initializer
--- @return fun(): boolean isExpanded
function Config:MakeExpandableSection(sectionName, tooltip, setting, onChange, checkboxTooltip)
    local nameGetter = sectionName;
    if type(sectionName) == "string" then
        nameGetter = function() return sectionName; end
    end

    --- @class NumyConfig_SettingsExpandableSectionInitializer: SettingsExpandableSectionInitializer
    local expandInitializer = CreateFromMixins(SettingsExpandableSectionInitializer);

    --- @type NumyConfig_ExpandSettingData
    local data = {
        name = nameGetter(),
        nameGetter = nameGetter,
        expanded = false,
        setting = setting,
        tooltip = tooltip,
        checkboxTooltip = checkboxTooltip,
        refreshDisplay = function() self:RefreshDisplay(); end,
    };
    expandInitializer:Init("NoAutoClose_SettingsExpandTemplate", data);

    expandInitializer.GetExtent = ScrollBoxFactoryInitializerMixin.GetExtent
    function expandInitializer:InitFrame(frame)
        self.data.name = self.data.nameGetter();

        SettingsExpandableSectionInitializer.InitFrame(self, frame);
    end

    --- @param isExpanded boolean?
    function expandInitializer:SetExpanded(isExpanded)
        expandInitializer.data.expanded = isExpanded ~= false;
        expandInitializer.data.refreshDisplay();
    end

    if type(sectionName) == 'function' or type(tooltip) == 'function' or type(checkboxTooltip) == 'function' then
        self.dynamicRows[expandInitializer] = Config.DynamicRowRefresh.Reinitialize;
    end
    self:AddInitializer(expandInitializer);

    return expandInitializer, function() return expandInitializer.data.expanded; end;
end

NoAutoClose_SettingsExpandMixin = CreateFromMixins(SettingsExpandableSectionMixin);
--- @class NumyConfig_ExpandMixin: SettingsExpandableSectionMixin
local mixin = NoAutoClose_SettingsExpandMixin;

--- @param initializer NumyConfig_SettingsExpandableSectionInitializer
function mixin:Init(initializer)
    SettingsExpandableSectionMixin.Init(self, initializer);
    --- @type NumyConfig_ExpandSettingData
    self.data = initializer.data;
    self:EvaluateVisibility(self.data.expanded);

    local setting = self.data.setting;
    self.Button.Checkbox:SetShown(setting ~= nil);
    if setting then
        self.Button.Checkbox:Init(setting:GetValue());
        self.Button.Checkbox:SetScript("OnClick", function(checkbox)
            local value = checkbox:GetChecked();
            setting:SetValue(value);
        end);

        if self.data.checkboxTooltip then
            self.Button.Checkbox:SetTooltipFunc(function()
                GameTooltip_AddHighlightLine(SettingsTooltip, self.data.nameGetter());
                if self.data.tooltip then
                    GameTooltip_AddNormalLine(SettingsTooltip, resolve(self.data.tooltip));
                end
                GameTooltip_AddInstructionLine(SettingsTooltip, resolve(self.data.checkboxTooltip));
            end);
        end
    end

    if self.data.tooltip then
        --self.Tooltip.tooltipXOffset = -800;
        self.Tooltip.tooltipAnchoring = "ANCHOR_TOP";
        self.Tooltip:SetTooltipFunc(function()
            GameTooltip_AddHighlightLine(SettingsTooltip, self.data.nameGetter());
            GameTooltip_AddNormalLine(SettingsTooltip, resolve(self.data.tooltip));
        end);
    end
end

function mixin:OnExpandedChanged(expanded)
    self:EvaluateVisibility(expanded);
    self.data.refreshDisplay();
end

function mixin:EvaluateVisibility(expanded)
    -- elvui wants this function to exist
    if expanded then
        self.Button.Right:SetAtlas("Options_ListExpand_Right_Expanded", TextureKitConstants.UseAtlasSize);
    else
        self.Button.Right:SetAtlas("Options_ListExpand_Right", TextureKitConstants.UseAtlasSize);
    end
end

function mixin:CalculateHeight()
    return self:GetHeight();
end
