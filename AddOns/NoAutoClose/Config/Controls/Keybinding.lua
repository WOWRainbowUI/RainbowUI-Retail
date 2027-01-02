--- @class NumyConfigNS
local ns = select(2, ...);

--- @class NumyConfig
local Config = ns.Config;
local resolve = Config.resolve;

--- A key binding button, like the ones in Blizzard's Keybindings settings. Stores a binding string like "SHIFT-E".
--- @param label NumyConfig_DynamicString
--- @param settingKey string|number
--- @param tooltip NumyConfig_DynamicString?
--- @param defaultValue string?
--- @param dbTableOverride table?
--- @param buttons NumyConfig_RowButtonInfo[]? # optional icon buttons to show after the keybind button
--- @return SettingsListElementInitializer initializer
--- @return AddOnSettingMixin setting # its value is '' while unbound, but proxied storage will store nil in the db
function Config:MakeKeybinding(label, settingKey, tooltip, defaultValue, dbTableOverride, buttons)
    if self.capturedRows then
        defaultValue = nil; -- list rows belong to their entry, which has no default
    elseif defaultValue == nil and self.defaults then
        defaultValue = self.defaults[settingKey];
    end
    local dbTable = dbTableOverride or self.db;
    if defaultValue and dbTable[settingKey] == nil then
        dbTable[settingKey] = defaultValue;
    end
    -- settings can't be set to nil, so unbound is '' in the setting; in the db it's nil, or '' if nil would mean "use the default"
    local unbound = defaultValue and defaultValue ~= '' and '' or nil;
    local proxy = setmetatable({}, {
        __index = function(_, key) return dbTable[key] or ''; end,
        __newindex = function(_, key, value)
            if value == '' then
                dbTable[key] = unbound;
            else
                dbTable[key] = value;
            end
        end,
    });
    local setting = self:RegisterSetting(settingKey, proxy, Settings.VarType.String, resolve(label), defaultValue or '');
    local data = Settings.CreateSettingInitializerData(setting, nil, resolve(tooltip));
    data.buttons = buttons;
    local initializer = Settings.CreateSettingInitializer('NoAutoClose_SettingsKeybindingControlTemplate', data);
    for _, button in ipairs(buttons or {}) do
        if button.isEnabled and type(label) ~= 'function' then
            label = function() return data.name; end; -- marks the row as dynamic, so isEnabled is re-evaluated
            break;
        end
    end

    return self:AddInitializer(initializer, label, tooltip), setting;
end

NoAutoClose_SettingsKeybindingControlMixin = CreateFromMixins(SettingsControlMixin);
--- @class NumyConfig_KeybindingControlMixin
local mixin = NoAutoClose_SettingsKeybindingControlMixin;

--- @type NumyConfig_KeybindingControlMixin? # one key button listens at a time, like Blizzard's KeybindListener
local listeningControl;

--- @param initializer SettingsListElementInitializer
function mixin:Init(initializer)
    SettingsControlMixin.Init(self, initializer);
    self:StopListening();

    self.Button:SetScript("OnClick", function(_, mouseButton) self:OnButtonClick(mouseButton); end);
    self.Button:SetScript("OnHide", function() self:StopListening(); end);
    self.Button:SetScript("OnEvent", function() -- GLOBAL_MOUSE_DOWN while listening
        if not self.Button:IsMouseOver() then
            self:StopListening(); -- a click elsewhere cancels, as Blizzard's input blocker does
        end
    end);
    self.Button:SetScript("OnEnter", function() self:ShowTooltip(); end);
    self.Button:SetScript("OnLeave", function() GameTooltip:Hide(); end);

    self.ButtonContainer.buttonPool:ReleaseAll();
    local anchorTarget = self.Button;
    for _, info in ipairs(self.data.buttons or {}) do
        local button = self.ButtonContainer.buttonPool:Acquire();
        button:SetSize(22, 22);
        if info.atlas then
            button:SetNormalAtlas(info.atlas);
        elseif info.texture then
            button:SetNormalTexture(info.texture);
        end
        button:SetPoint("LEFT", anchorTarget, "RIGHT", 5, 0);
        button:SetScript("OnClick", function() info.onClick(); end);
        button:SetScript("OnEnter", function()
            local buttonTooltip = resolve(info.tooltip);
            if not buttonTooltip then return; end

            GameTooltip:SetOwner(button, "ANCHOR_TOP");
            GameTooltip_AddHighlightLine(GameTooltip, buttonTooltip);
            GameTooltip:Show();
        end);
        button:SetScript("OnLeave", function() GameTooltip:Hide(); end);
        button:SetMotionScriptsWhileDisabled(true);
        button.info = info;
        button:Show();
        anchorTarget = button;
    end

    self:SetValue(self.data.setting:GetValue());
    self:EvaluateState();
end

function mixin:Release()
    self:StopListening();
    SettingsControlMixin.Release(self);
end

--- Called by SettingsControlMixin when the setting changes; the registration is released together with the row.
--- @param value string
function mixin:SetValue(value)
    -- the stored key as is (SPACE, not Spacebar), like AceGUI's keybinding button; otherwise as BindingButtonTemplate_SetupBindingButton
    if value ~= '' then
        self.Button:SetText(value);
        self.Button:SetAlpha(1);
    else
        self.Button:SetText(GRAY_FONT_COLOR:WrapTextInColorCode(NOT_BOUND));
        self.Button:SetAlpha(0.8);
    end
end

--- @return boolean
function mixin:IsInteracting()
    return self.listening;
end

function mixin:EvaluateState()
    SettingsControlMixin.EvaluateState(self);
    local enabled = self:IsEnabled();
    self.Button:SetEnabled(enabled);
    for button in self.ButtonContainer.buttonPool:EnumerateActive() do
        local buttonEnabled = enabled and not (button.info.isEnabled and not button.info.isEnabled());
        button:SetEnabled(buttonEnabled);
        button:GetNormalTexture():SetDesaturated(not buttonEnabled);
        button:SetAlpha(buttonEnabled and 1 or 0.5);
    end
end

function mixin:ShowTooltip()
    local initializer = self:GetElementData();
    local name = initializer:GetName();
    GameTooltip:SetOwner(self.Button, "ANCHOR_RIGHT");
    if self.listening then
        GameTooltip_AddHighlightLine(GameTooltip, SETTINGS_BIND_KEY_TO_COMMAND_OR_CANCEL:format(name, GetBindingText("ESCAPE")));
    else
        local key = self.data.setting:GetValue();
        GameTooltip_AddHighlightLine(GameTooltip, key ~= '' and KEY_BINDING_NAME_AND_KEY:format(name, key) or name, false);
        GameTooltip_AddNormalLine(GameTooltip, initializer:GetTooltip());
        GameTooltip_AddInstructionLine(GameTooltip, Config.L['<Left click to set a key>']);
        if key ~= '' then
            GameTooltip_AddInstructionLine(GameTooltip, KEY_BINDING_TOOLTIP);
        end
    end
    GameTooltip:Show();
end

--- Same as Blizzard's keybinding rows: left-click listens, or cancels while listening; right-click unbinds; other mouse buttons bind while listening.
--- @param mouseButton string
function mixin:OnButtonClick(mouseButton)
    if mouseButton == "LeftButton" then
        if self.listening then
            self:StopListening();
        else
            self:StartListening();
        end
    elseif mouseButton == "RightButton" then
        self:StopListening();
        self.data.setting:SetValue('');
    elseif self.listening then
        self:ProcessInput(mouseButton);
    end
end

function mixin:StartListening()
    if listeningControl then
        listeningControl:StopListening();
    end
    listeningControl = self;
    self.listening = true;
    self.Button:SetSelected(true);
    -- input scripts are only set while listening: they make the button take every key press, as KeybindListener does
    self.Button:SetScript("OnKeyDown", function(_, key) self:ProcessInput(key); end);
    self.Button:SetScript("OnGamePadButtonDown", function(_, button) self:ProcessInput(button); end);
    self.Button:SetScript("OnMouseWheel", function(_, delta) self:ProcessInput(delta > 0 and "MOUSEWHEELUP" or "MOUSEWHEELDOWN"); end);
    self.Button:EnableKeyboard(true);
    self.Button:RegisterEvent("GLOBAL_MOUSE_DOWN");
    if GameTooltip:IsOwned(self.Button) then
        self:ShowTooltip();
    end
end

function mixin:StopListening()
    if listeningControl == self then
        listeningControl = nil;
    end
    local wasListening = self.listening;
    self.listening = false;
    self.Button:SetSelected(false);
    self.Button:SetScript("OnKeyDown", nil);
    self.Button:SetScript("OnGamePadButtonDown", nil);
    self.Button:SetScript("OnMouseWheel", nil);
    self.Button:EnableKeyboard(false);
    self.Button:EnableMouseWheel(false);
    self.Button:UnregisterEvent("GLOBAL_MOUSE_DOWN");
    if wasListening and GameTooltip:IsOwned(self.Button) then
        self:ShowTooltip();
    end
end

--- @param input string # a key, mouse button or gamepad button
function mixin:ProcessInput(input)
    if input == "ESCAPE" then
        self:StopListening(); -- cancel, keeping the current binding

        return;
    end

    local key = GetConvertedKeyOrButton(input);
    if IsKeyPressIgnoredForBinding(key) then return; end -- a modifier on its own waits for the rest of the chord

    self:StopListening();
    self.data.setting:SetValue(CreateKeyChordStringUsingMetaKeyState(key));
end
