--- @class NumyConfigNS
local ns = select(2, ...);

--- @class NumyConfig
local Config = ns.Config;
local resolve = Config.resolve;

local calculateHeight;
do
    local heightCalculator = UIParent:CreateFontString(nil, "ARTWORK", "GameFontNormal");
    local deferrer = CreateFrame("Frame");
    deferrer:Hide();
    deferrer.callbacks = {};
    deferrer:SetScript("OnUpdate", function()
        for _, callback in pairs(deferrer.callbacks) do
            securecallfunction(callback);
        end
        deferrer.callbacks = {};
    end);
    function deferrer:Defer(callback)
        table.insert(self.callbacks, callback);
        self:Show();
    end
    calculateHeight = function(data, deferred)
        local text, indent = data.name, data.indent;
        heightCalculator:SetWidth(635 - (indent * 15));
        heightCalculator:SetText(text);

        data.extent = heightCalculator:GetStringHeight();
        if not deferred then
            deferrer:Defer(function() calculateHeight(data, true); end);
        end
    end
end

--- @param text NumyConfig_DynamicString
--- @param indent number? # default 0
--- @return SettingsListElementInitializer
function Config:MakeText(text, indent)
    local data = {
        name = resolve(text),
        indent = indent or 0,
    };
    calculateHeight(data);
    --- @type SettingsListElementInitializer
    local textInitializer = Settings.CreateElementInitializer("NoAutoClose_SettingsTextTemplate", data);

    if type(text) == 'function' then
        self.hasDynamicText = true;
        function textInitializer:GetExtent()
            self.data.name = text();
            calculateHeight(self.data, true);

            return self.data.extent;
        end
    else
        function textInitializer:GetExtent() return self.data.extent; end
    end

    return self:AddInitializer(textInitializer, text);
end

NoAutoClose_SettingsTextMixin = CreateFromMixins(DefaultTooltipMixin);
--- @class NumyConfig_TextMixin
local mixin = NoAutoClose_SettingsTextMixin;

--- @param initializer SettingsListElementInitializer
function mixin:Init(initializer)
    local data = initializer:GetData();
    local extent = initializer:GetExtent();
    self.Text:SetText(data.name);
    self.Text:SetHeight(extent);
    self:SetHeight(extent);
    local indent = data.indent or 0;
    self.Text:SetPoint('TOPLEFT', (7 + (indent * 15)), 0);
end
