local addonName = ...;
--- @class NumyConfigNS
local ns = select(2, ...);

--- @class NumyConfig
local Config = {}
ns.Config = Config;

--- @type table<string, string>
local L;
local settingPrefix = addonName .. "_Setting_";

local mediaPath = ([[Interface\AddOns\%s\Config\media]]):format(addonName);
--[==[@debug@
mediaPath = [[Interface\AddOns\!!!NumyConfig\Config\media]];
--@end-debug@]==]

local PAYPAL_TEXTURE = ([[|T%s\paypal.tga:0|t]]):format(mediaPath);
local COFFEE_TEXTURE = ([[|T%s\coffee.tga:0|t]]):format(mediaPath);
local GITHUB_TEXTURE = ([[|T%s\github.tga:0|t]]):format(mediaPath);
local DISCORD_TEXTURE = ([[|T%s\discord.tga:0|t]]):format(mediaPath);

--- @param value NumyConfig_DynamicString?
--- @return string?
local function resolve(value)
    if type(value) == 'function' then
        return value();
    end

    return value;
end

Config.resolve = resolve; -- for the control files

--- Like Blizzard's {@link Settings.InitTooltip}, but the name isn't wrapped: long names without spaces would be cut off
--- @param initializer SettingsListElementInitializer
local function initLabelTooltip(initializer)
    GameTooltip_AddHighlightLine(SettingsTooltip, initializer:GetName(), false);
    local tooltip = initializer:GetTooltip();
    if tooltip then
        GameTooltip_AddNormalLine(SettingsTooltip, resolve(tooltip));
    end
end

--- @enum NumyConfig_DynamicRowRefresh
Config.DynamicRowRefresh = {
    Reinitialize = 1,
    TextOnly = 2, -- only update the row's Text
    ListEntry = 3, -- re-initialize when the entry at the row's index changes
};
local DynamicRowRefresh = Config.DynamicRowRefresh;

--- @private
--- @return number
function Config:GetModuleOrder(moduleName)
    local map = tInvert(self.moduleOrder);

    return map[moduleName] or error('Unknown order for module: ' .. moduleName);
end

--- @return SettingsVerticalLayoutMixin
local function createLayout()
    local layout = CreateVerticalLayout() --[[@as SettingsVerticalLayoutMixin]];

    -- Blizzard's version searches SettingsPanel:GetCurrentLayout(), which is an unrelated layout; and since we don't share, any initializer with a parent, has that parent in the layout
    local function isParentInitializerInLayout(initializer)
        return initializer.GetParentInitializer ~= nil and initializer:GetParentInitializer() ~= nil;
    end

    local addInitializer = layout.AddInitializer;
    function layout:AddInitializer(initializer)
        initializer.IsParentInitializerInLayout = isParentInitializerInLayout;

        return addInitializer(self, initializer);
    end

    return layout;
end

--- @param prettyAddonName string
--- @param db table # saved variable table
--- @param defaults table<string, any>? # default values for settings
--- @param localeTable table<string, string>? # localization table
--- @param moduleParent NumyConfig_AceAddon? # if passed, will be used to iterate modules and build a module style config
--- @param moduleOrder string[]? # order of modules for display; required if moduleParent is given
--- @param basicModulesCallback fun(configBuilder: NumyConfigBuilder)? # if given, will be called to at the start of the basic modules section
function Config:Init(prettyAddonName, githubRepo, db, defaults, localeTable, moduleParent, moduleOrder, basicModulesCallback)
    --[==[@debug@
    local devAddon = '!!!NumyConfig';
    if not C_AddOns.IsAddOnLoaded(devAddon) and C_AddOns.IsAddOnLoadOnDemand(devAddon) then
        C_AddOns.EnableAddOn(devAddon);
        C_AddOns.LoadAddOn(devAddon);
    end
    --@end-debug@]==]

    --- @type table<string, string>
    L = localeTable or setmetatable({}, { __index = function(_, key) return key; end });
    self.L = L; -- for the control files
    self.moduleOrder = moduleOrder;
    self.defaults = defaults;
    self.prettyAddonName = prettyAddonName;
    self.githubRepo = githubRepo;
    self.db = db;

    self.layout = createLayout();
    self.onSettingValueChanged = function()
        self:RefreshDisplay();
        self:QueueRefresh();
    end;
    --- @private
    --- @type table<table, NumyConfig_DynamicRowRefresh> # [initializer] = how to refresh its strings
    self.dynamicRows = {};
    --- @private
    self.hasDynamicText = false;
    --- @private
    --- @type NumyConfig_List[]
    self.lists = {};
    --- @private
    --- @type table<table, NumyConfig_ListRowEntry> # [initializer] = the entry its row showed at the last refresh
    self.listRowEntries = {};

    self.canvasPanel = CreateFrame('Frame');
    self.canvasPanel:Hide();
    self.canvasPanel.SettingsList = CreateFrame('Frame', nil, self.canvasPanel, 'SettingsListTemplate');
    self.canvasPanel.SettingsList:SetAllPoints();
    self:InitSettingsList(self.canvasPanel.SettingsList, prettyAddonName);
    self.canvasPanel.OnRefresh = function()
        if self.canvasPanel:IsShown() then
            self:DisplaySettingsList(self.canvasPanel.SettingsList);
        end
    end;

    self.category = Settings.RegisterCanvasLayoutCategory(self.canvasPanel, prettyAddonName);

    local version = C_AddOns.GetAddOnMetadata(addonName, "Version") or "";
    self:MakeText(L["Version:"] .. " " .. WHITE_FONT_COLOR:WrapTextInColorCode(version));

    self:MakeDonationPrompt();
    self:MakeSupportButtons();

    self:MakeMultiButton(
        L["Pop out settings"],
        function() self:OpenSettingsExternal(); end,
        L["Open these settings in a separate window."],
        { { atlas = "RedButton-Expand" } }
    ):AddShownPredicate(function() return not self.isPopoutPanelRefresh; end);

    if moduleParent then
        --- @type NumyConfig_ModuleInfo[]
        local modulesWithConfig = {};
        --- @type NumyConfig_ModuleInfo[]
        local modulesWithoutConfig = {};
        for moduleName, module in moduleParent:IterateModules() do
            --- @class NumyConfig_ModuleInfo
            local moduleInfo = { module = module, moduleName = moduleName, order = self:GetModuleOrder(moduleName) };
            if module.BuildConfig then
                table.insert(modulesWithConfig, moduleInfo);
            else
                table.insert(modulesWithoutConfig, moduleInfo);
            end
        end

        if modulesWithoutConfig[1] then
            table.sort(modulesWithoutConfig, function(a, b) return a.order < b.order; end);

            local _, isExpanded = self:MakeExpandableSection(L["Basic Modules"]);
            local configBuilder = self:MakeConfigBuilder(self.db.modules, isExpanded);
            if basicModulesCallback then
                basicModulesCallback(configBuilder);
            end
            for _, moduleInfo in ipairs(modulesWithoutConfig) do
                local moduleName, module = moduleInfo.moduleName, moduleInfo.module;
                configBuilder:MakeCheckbox(
                    module:GetName(),
                    moduleName,
                    module:GetDescription(),
                    function(_, value)
                        if value then
                            module:Enable();
                        else
                            module:Disable();
                        end
                    end,
                    true
                );
            end
        end

        local function formatModuleName(moduleName, enabled)
            return enabled
                and moduleName
                or moduleName .. RED_FONT_COLOR:WrapTextInColorCode(' (' .. ADDON_DISABLED .. ')');
        end
        table.sort(modulesWithConfig, function(a, b) return a.order < b.order; end);
        for _, moduleInfo in ipairs(modulesWithConfig) do
            local moduleName, module = moduleInfo.moduleName, moduleInfo.module;

            local setting = self:RegisterSetting(moduleName, self.db.modules, Settings.VarType.Boolean, ENABLE, true);
            local function onChange(_, value)
                if value then
                    module:Enable();
                else
                    module:Disable();
                end

                self:NotifyChange(true); -- re-init is required to update the enable checkbox as well
            end

            setting:SetValueChangedCallback(onChange)
            local expandInitializer, isExpanded = self:MakeExpandableSection(
                function() return formatModuleName(module:GetName(), self.db.modules[moduleName]); end,
                module:GetDescription(),
                setting,
                onChange,
                L['Enable this module']
            );

            self.db.moduleDb[moduleName] = self.db.moduleDb[moduleName] or {};
            local moduleDb = self.db.moduleDb[moduleName];
            local configBuilder = self:MakeConfigBuilder(moduleDb, isExpanded);

            configBuilder:MakeText(module:GetDescription());
            local enableInitializer = configBuilder:MakeCheckbox(
                ENABLE,
                moduleName,
                L['Enable this module'],
                onChange,
                true,
                self.db.modules
            );
            configBuilder:SetEnableInitializer(enableInitializer);
            configBuilder:SetExpandInitializer(expandInitializer);

            securecallfunction(module.BuildConfig, module, configBuilder, moduleDb);
        end
    end

    Settings.RegisterAddOnCategory(self.category);
end

function Config:CopyText(text)
    if not self.dialogName then
        local function hidePopup(editBox)
            editBox:GetParent():Hide();
        end
        --- @private
        self.dialogName = 'NoAutoCloseCopyTextDialog';
        StaticPopupDialogs[self.dialogName] = {
            text = L['CTRL-C to copy'],
            button1 = CLOSE,
            --- @param dialog StaticPopupTemplate
            --- @param data string
            OnShow = function(dialog, data)
                --- @type StaticPopupTemplate_EditBox
                local editBox = dialog.GetEditBox and dialog:GetEditBox() or dialog.editBox; ---@diagnostic disable-line: undefined-field
                editBox:SetScript('OnKeyUp', function(_, key)
                    AutoCompleteEditBox_OnKeyUp(editBox, key);
                    if (dialog.which == self.dialogName) and IsControlKeyDown() and ((key == 'C') or (key == 'X')) then
                        dialog:Hide();
                    end
                end);
                editBox:SetMaxLetters(0);
                editBox:SetText(data);
                editBox:HighlightText();
            end,
            EditBoxOnEnterPressed = hidePopup,
            EditBoxOnEscapePressed = hidePopup,
            hasEditBox = true,
            editBoxWidth = 240,
            timeout = 0,
            whileDead = true,
            hideOnEscape = true,
            preferredIndex = 3,
        };
    end
    StaticPopup_Show(self.dialogName, nil, nil, text);
end

--- @param reinitialize boolean?
function Config:NotifyChange(reinitialize)
    if reinitialize then
        self:QueueRefresh(true);
    else
        self:RefreshDisplay();
    end
end

--- Refreshes on the next frame, once, no matter how often it's called this frame.
--- @private
--- @param reinitialize boolean? # also re-initialize every visible row
function Config:QueueRefresh(reinitialize)
    self.reinitializeQueued = self.reinitializeQueued or reinitialize;
    if self.refreshQueued then return; end

    self.refreshQueued = true;
    RunNextFrame(function()
        local reinitializeQueued = self.reinitializeQueued;
        self.refreshQueued = false;
        self.reinitializeQueued = false;
        self:RefreshDisplay();
        if reinitializeQueued then
            for _, settingsList in ipairs(self:GetShownSettingsLists()) do
                settingsList.ScrollBox:ForEachFrame(function(frame, initializer)
                    if not (frame.IsInteracting and frame:IsInteracting()) then
                        initializer:Resetter(frame);
                        initializer:InitFrame(frame);
                    end
                end);
            end
        end
    end);
end

--- @return boolean # whether these settings are on screen, in the Settings panel or in the standalone window
function Config:IsShown()
    return #self:GetShownSettingsLists() > 0;
end

--- @private
--- @return SettingsListTemplate[]
function Config:GetShownSettingsLists()
    local settingsLists = {};
    if self.canvasPanel and self.canvasPanel:IsVisible() then
        table.insert(settingsLists, self.canvasPanel.SettingsList);
    end
    if self.panel and self.panel:IsShown() then
        table.insert(settingsLists, self.panel.SettingsList);
    end

    return settingsLists;
end

--- Re-evaluates which rows are shown, without re-initializing the rows that stay.
--- @private
function Config:RefreshDisplay()
    self:UpdateLists();
    local changedListRows = {};
    for initializer, rowEntry in pairs(self.listRowEntries) do
        local entry = rowEntry.getEntry();
        if entry ~= rowEntry.entry then
            changedListRows[initializer] = true;
            rowEntry.entry = entry;
        end
    end
    for _, settingsList in ipairs(self:GetShownSettingsLists()) do
        self.isPopoutPanelRefresh = settingsList == (self.panel and self.panel.SettingsList);
        settingsList:RepairDisplay(self.layout);
        self.isPopoutPanelRefresh = false;

        local reinitialized = false;
        settingsList.ScrollBox:ForEachFrame(function(frame, initializer)
            local dynamicRefresh = self.dynamicRows[initializer];
            if dynamicRefresh == DynamicRowRefresh.ListEntry then
                dynamicRefresh = changedListRows[initializer] and DynamicRowRefresh.Reinitialize or nil;
            end
            if dynamicRefresh == DynamicRowRefresh.Reinitialize and frame.IsInteracting and frame:IsInteracting() then
                frame.Text:SetText(initializer:GetName()); -- re-initializing would interrupt typing, an open menu or key capture
            elseif dynamicRefresh == DynamicRowRefresh.Reinitialize then
                -- re-initialize in place; dropping and re-adding the row would make the list jump
                initializer:Resetter(frame);
                initializer:InitFrame(frame);
                reinitialized = true;
            elseif dynamicRefresh == DynamicRowRefresh.TextOnly then
                frame.Text:SetText(initializer:GetName());
            end
            -- both lists share the expanded state, so the other list's arrows may be stale
            if frame.EvaluateVisibility and frame.data then
                frame:EvaluateVisibility(frame.data.expanded);
            end
        end);
        if reinitialized or self.hasDynamicText then
            settingsList.ScrollBox:FullUpdate(ScrollBoxConstants.UpdateImmediately); -- dynamic text rows may have changed height, also off-screen
        end
    end
end

--- @private
--- @param settingsList SettingsListTemplate
function Config:DisplaySettingsList(settingsList)
    self:UpdateLists();
    self.isPopoutPanelRefresh = settingsList == (self.panel and self.panel.SettingsList);
    local dataProvider = CreateDataProvider();
    for _, initializer in ipairs(self.layout:GetInitializers()) do
        if initializer:ShouldShow() then
            dataProvider:Insert(initializer);
        end
    end
    self.isPopoutPanelRefresh = false;

    settingsList.ScrollBox:SetDataProvider(dataProvider);
end

local DEFAULTS_DIALOG = 'NoAutoCloseCONFIG_APPLY_DEFAULTS';

--- @private
--- @param settingsList SettingsListTemplate
--- @param title string
function Config:InitSettingsList(settingsList, title)
    if not StaticPopupDialogs[DEFAULTS_DIALOG] then
        StaticPopupDialogs[DEFAULTS_DIALOG] = {
            text = L['Are you sure you want to reset these settings to their default values? This cannot be undone.'],
            button1 = RESET,
            button2 = CANCEL,
            --- @param config NumyConfig # debug builds share one dialog between all addons, so the config comes in as data
            OnAccept = function(_, config) config:ResetToDefaults(); end,
            OnCancel = nop,
            hideOnEscape = 1,
            whileDead = 1,
            preferredIndex = 3,
            fullScreenCover = true,
        };
    end

    settingsList.Header.Title:SetText(title);
    settingsList.Header.TutorialButton:Hide();
    settingsList.Header.DefaultsButton.Text:SetText(SETTINGS_DEFAULTS);
    settingsList.Header.DefaultsButton:SetScript('OnClick', function()
        StaticPopup_Show(DEFAULTS_DIALOG, nil, nil, self);
    end);
end

function Config:OpenSettingsExternal()
    self:InitSettingsExternal();
    self:DisplaySettingsList(self.panel.SettingsList);
    self.panel:Show();
    self.panel:Raise();
end

--- @private
function Config:InitSettingsExternal()
    if self.panel then return; end

    local panelName = addonName .. '_StandaloneConfigPanel';
    self.panel = CreateFrame('Frame', panelName, UIParent, 'SettingsFrameTemplate');
    self.panel:Hide();
    self.panel:SetFrameStrata('HIGH'); -- same as SettingsPanel, so popping out from it doesn't open behind it
    self.panel:SetToplevel(true);
    self.panel:SetMovable(true);
    self.panel:SetResizable(true);
    self.panel:SetSize(708, 502);
    self.panel:SetPoint('CENTER');
    self.panel.NineSlice.Text:SetText(self.prettyAddonName .. ' ' .. SETTINGS_TITLE);

    self.panel.ClosePanelButton:SetScript('OnClick', function() self.panel:Hide(); end);

    self.panel.TitleBar = CreateFrame('Frame', nil, self.panel, 'PanelDragBarTemplate');
    self.panel.TitleBar:SetPoint('TOPLEFT', 0, 0);
    self.panel.TitleBar:SetPoint('BOTTOMRIGHT', self.panel, 'TOPRIGHT', 0, -24);

    self.panel.ResizeButton = CreateFrame('Button', nil, self.panel, 'PanelResizeButtonTemplate');
    self.panel.ResizeButton:Init(self.panel, 708, 140, 708);
    self.panel.ResizeButton:SetPoint('BOTTOMRIGHT', -4, 4);

    self.panel.SettingsList = CreateFrame('Frame', nil, self.panel, 'SettingsListTemplate');
    self.panel.SettingsList:SetPoint('TOPLEFT', 22, -22);
    self.panel.SettingsList:SetPoint('BOTTOMRIGHT', -22, 11);
    self:InitSettingsList(self.panel.SettingsList, self.category:GetName());

    tinsert(UISpecialFrames, panelName);

    if _G.BlizzMoveAPI then
        --- @type BlizzMoveAPI
        local BlizzMoveAPI = BlizzMoveAPI;
        BlizzMoveAPI:RegisterAddOnFrames({
            [addonName] = {
                ['Standalone options panel'] = {
                    FrameReference = self.panel,
                    SubFrames = {
                        ['titleBar'] = {
                            FrameReference = self.panel.TitleBar,
                        },
                    },
                },
            },
        });
    end
end

--- @param openToConfigBuilder NumyConfigBuilder?
function Config:OpenSettings(openToConfigBuilder)
    if C_SettingsUtil and C_SettingsUtil.OpenSettingsPanel and InCombatLockdown() then
        self:OpenSettingsExternal();
    else
        Settings.OpenToCategory(self.category:GetID());
    end
    if openToConfigBuilder then
        openToConfigBuilder:GetExpandInitializer():SetExpanded();
    end
end

function Config:ResetToDefaults()
    local settings = {};
    for setting, category in pairs(SettingsPanel.settings) do
        if category == self.category then
            table.insert(settings, setting);
        end
    end

    table.sort(settings, function(lhs, rhs)
        return lhs:GetCommitOrder() < rhs:GetCommitOrder();
    end);

    for _, setting in ipairs(settings) do
        if not setting:HasCommitFlag(Settings.CommitFlag.KioskProtected) then
            securecallfunction(setting.SetValueToDefault, setting)
        end
    end
end

--- @private
function Config:GetUniqueVariable()
    self.counter = self.counter or CreateCounter();

    return settingPrefix .. self.counter();
end

--- @private
--- @param settingKey string|number
--- @param dbTable table
--- @param variableType string
--- @param label NumyConfig_DynamicString
--- @param defaultValue any
--- @return AddOnSettingMixin
function Config:RegisterSetting(settingKey, dbTable, variableType, label, defaultValue)
    if self.capturedRows then
        defaultValue = nil; -- list rows belong to their entry, which has no default
    end
    local setting = Settings.RegisterAddOnSetting(self.category, self:GetUniqueVariable(), settingKey, dbTable, variableType, label, defaultValue);
    setting:SetValueChangedCallback(self.onSettingValueChanged); -- callback order is undefined, so this also refreshes on the next frame

    return setting;
end

--- Adds the initializer to the layout; function labels/tooltips are resolved whenever the row is (re)initialized.
--- @private
--- @generic T
--- @param initializer T
--- @param label NumyConfig_DynamicString?
--- @param tooltip NumyConfig_DynamicString?
--- @param textOnly boolean? # refresh only the row's Text, instead of re-initializing the row
--- @return T initializer
function Config:AddInitializer(initializer, label, tooltip, textOnly)
    local isDynamic = false;
    if type(label) == 'function' then
        initializer.GetName = function() return label(); end;
        isDynamic = true;
    end
    if type(tooltip) == 'function' then
        initializer.GetTooltip = function() return tooltip(); end;
        isDynamic = true;
    end
    if isDynamic then
        self.dynamicRows[initializer] = textOnly and DynamicRowRefresh.TextOnly or DynamicRowRefresh.Reinitialize;
    end
    local initFrame = initializer.InitFrame;
    function initializer:InitFrame(frame)
        initFrame(self, frame);
        if frame.Tooltip and frame.SetTooltipFunc then
            frame:SetTooltipFunc(function() initLabelTooltip(self); end);
        end
    end
    self.layout:AddInitializer(initializer);
    if self.capturedRows then
        table.insert(self.capturedRows, initializer);
    end

    return initializer;
end

--- A list that grows and shrinks with its entries.
--- @generic T
--- @param getEntries fun(): T[] # re-read on every refresh; call NotifyChange() after adding, removing or reordering entries
--- @param makeRows fun(getEntry: (fun(): T?), index: number, entry: table) # entry is a proxy table that can be used as dbTableOverride in sub-controls
--- @param shownPredicate (fun(): boolean)? # extra shown predicate for every row
function Config:MakeList(getEntries, makeRows, shownPredicate)
    -- a hidden row marks the list's place, so it stays put while the list has no rows of its own
    local anchor = Settings.CreateElementInitializer('NoAutoClose_SettingsTextTemplate', { name = '', indent = 0, extent = 0 });
    anchor:AddShownPredicate(function() return false; end);
    --- @type NumyConfig_List
    local list = {
        getEntries = getEntries,
        makeRows = makeRows,
        shownPredicate = shownPredicate,
        rowCount = 0,
        anchor = self:AddInitializer(anchor),
    };
    table.insert(self.lists, list);
    for index = 1, #getEntries() do
        self:AddListRow(list, index, false);
    end
end

--- @private
function Config:UpdateLists()
    for _, list in ipairs(self.lists) do
        for index = list.rowCount + 1, #list.getEntries() do
            self:AddListRow(list, index, true);
        end
    end
end

--- @private
--- @param list NumyConfig_List
--- @param index number
--- @param move boolean # move the new rows from the end of the layout to after the list's other rows
function Config:AddListRow(list, index, move)
    list.rowCount = index;
    local function getEntry() return list.getEntries()[index]; end
    local entry = setmetatable({}, {
        __index = function(_, key)
            local current = getEntry();

            return current and current[key];
        end,
        __newindex = function(_, key, value)
            local current = getEntry();
            if current then
                current[key] = value;
            end
        end,
    });

    self.capturedRows = {};
    list.makeRows(getEntry, index, entry);
    local rows = self.capturedRows;
    self.capturedRows = nil;

    local function hasEntry() return getEntry() ~= nil; end
    for _, row in ipairs(rows) do
        row:AddShownPredicate(hasEntry);
        if list.shownPredicate then
            row:AddShownPredicate(list.shownPredicate);
        end
        if self.dynamicRows[row] ~= DynamicRowRefresh.Reinitialize then
            self.dynamicRows[row] = DynamicRowRefresh.ListEntry;
            self.listRowEntries[row] = { getEntry = getEntry, entry = getEntry() };
        end
    end
    if move then
        local initializers = self.layout:GetInitializers();
        for _ = 1, #rows do
            table.remove(initializers);
        end
        local anchorIndex = list.anchor and tIndexOf(initializers, list.anchor) or 0;
        for i, row in ipairs(rows) do
            table.insert(initializers, anchorIndex + i, row);
        end
    end
    list.anchor = rows[#rows] or list.anchor;
end

--- @private
function Config:ResolveDefaultValue(settingKey, defaultValue)
    if defaultValue == nil and not self.capturedRows then
        defaultValue = self.defaults and self.defaults[settingKey];
        if defaultValue == nil then
            error('No default value provided');
        end
    end

    return defaultValue;
end

--- @param options NumyConfig_DropDownOptions|fun(): NumyConfig_DropDownOptions
--- @param controlType Settings.ControlType?
--- @param useProxy boolean?
--- @return fun(): NumyConfig_DropDownOptions
--- @private
function Config:FormatOptions(options, controlType, useProxy)
    return function()
        local opts = options;
        if type(opts) == "function" then
            opts = opts()
        end
        local container = Settings.CreateControlTextContainer();
        for i, option in ipairs(opts) do
            if type(option) == "string" then
                option = { text = option, value = option };
            end
            local added;
            if controlType == Settings.ControlType.Checkbox then
                local value = useProxy and i or option.value;
                added = container:AddCheckbox(value, option.label or option.text, option.tooltip);
                added._actualValue = option.value;
            else
                added = container:Add(option.value, option.label or option.text, option.tooltip);
            end
            added.text = option.text;
        end

        return container:GetData();
    end
end

--- @return SettingsListElementInitializer initializer
function Config:MakeDonationPrompt()
    self:MakeText((
        L["Addon development takes a lot of time and effort. If you enjoy using %s, please consider supporting it by donating. Your support helps keep addons alive. Thank you for using my addon! :)"]
    ):format(self.prettyAddonName));

    local safeName = self.prettyAddonName:gsub("%s+", "+");
    local function onClick(_, buttonIndex)
        if buttonIndex == 1 then
            self:CopyText("https://www.paypal.com/cgi-bin/webscr?hosted_button_id=C8HP9WVKPCL8C&item_name=" .. safeName .. "&cmd=_s-xclick");
        else
            self:CopyText("https://buymeacoffee.com/numy");
        end
    end

    return self:MakeMultiButton(
        L["Donate"],
        onClick,
        (L["If you enjoy using %s, consider supporting its development with a donation."]):format(self.prettyAddonName),
        {
            PAYPAL_TEXTURE .. " PayPal",
            COFFEE_TEXTURE .. " BuyMeACoffee",
        }
    );
end

function Config:MakeSupportButtons()
    return self:MakeMultiButton(
        L["Questions or Feedback"],
        function(_, buttonIndex)
            if buttonIndex == 1 then
                self:CopyText(("https://github.com/numyaddon/%s/issues"):format(self.githubRepo));
            else
                self:CopyText("https://discord.gg/kDuePsVdVt");
            end
        end,
        (L["For issues, feedback, or general question you can check my Discord server or GitHub issues page."]):format(self.prettyAddonName),
        {
            GITHUB_TEXTURE .. " GitHub",
            DISCORD_TEXTURE .. " Discord",
        }
    );
end
