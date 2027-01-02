-- Run from the addon root with Lua 5.1: lua Tests/HealerCC.lua [HealerCC folder]
-- With a folder, live alerts are built by HealerCC's own code instead of the
-- equivalent sequence below. Widgets are mocked: this is not an in-game check.
local unpack = unpack or table.unpack
local healerCCPath = arg and arg[1]
local count = 0
local function check(value, label)
    assert(value, label)
    count = count + 1
end

function wipe(t) for k in pairs(t) do t[k] = nil end return t end
function CopyTable(t)
    local out = {}
    for k, v in pairs(t) do out[k] = type(v) == "table" and CopyTable(v) or v end
    return out
end
function strtrim(s) return s:match("^%s*(.-)%s*$") end
function GetTime() return 0 end
function InCombatLockdown() return false end
function geterrorhandler() return error end
function hooksecurefunc(target, name, hook)
    local original = target[name]
    target[name] = function(...)
        local results = {original(...)}
        hook(...)
        return unpack(results)
    end
end
STANDARD_TEXT_FONT = "game.ttf"
GameFontNormal = {GetFont = function() return STANDARD_TEXT_FONT end}
StaticPopupDialogs = {}

local YELLOW = {r = 1, g = 0.8, b = 0, a = 1}

local function run(isForever)
    local edition = isForever and "Forever" or "Retail"
    local function expect(value, label) check(value, edition .. ": " .. label) end

    -- Auras are secret: the client denies addon access to initialized buttons.
    local aurasSecret = false
    local function IsDenied(object)
        return type(object) == "table" and rawget(object, "restricted") == true and aurasSecret
    end
    function issecretvalue() return false end
    function canaccessallvalues(...)
        for i = 1, select("#", ...) do
            if IsDenied((select(i, ...))) then return false end
        end
        return true
    end
    function GetBuildInfo() return isForever and "1.60.1" or "12.1.7", "test", "test", isForever and 16001 or 120107 end

    local queued, loaded, modules = {}, {HealerCC = true, sArena_Reloaded = true}, {}
    C_Timer = {After = function(_, fn) queued[#queued + 1] = fn end}
    C_AddOns = {
        IsAddOnLoaded = function(name) return loaded[name] == true end,
        GetAddOnMetadata = function() return "test" end,
    }
    local function drain()
        while #queued > 0 do table.remove(queued, 1)() end
    end

    -- ---------------------------------------------------------------------
    -- Widgets: one shared method table per object type, as in the client.
    -- ---------------------------------------------------------------------
    local function noop() end
    local function Inert(_, key)
        if type(key) == "string" and (key:find("^Set") or key:find("^Add") or key:find("^Clear")
            or key:find("^Enable") or key:find("^Play")) then
            return noop
        end
    end
    local methods = {}
    local base = setmetatable({}, {__index = Inert})
    local function Type(name)
        if not methods[name] then methods[name] = setmetatable({}, {__index = base}) end
        return methods[name]
    end
    local NewObject
    function base:GetObjectType() assert(not IsDenied(self), "forbidden object"); return self.objectType end
    function base:IsForbidden() assert(not IsDenied(self), "forbidden object"); return false end
    function base:GetName() assert(not IsDenied(self), "forbidden object"); return self.name end
    function base:GetParent() assert(not IsDenied(self), "forbidden object"); return self.parent end
    function base:GetChildren() return unpack(self.children) end
    function base:GetRegions() return unpack(self.regions) end
    function base:GetWidth() return 36 end
    function base:GetHeight() return 36 end
    function base:GetFrameLevel() return 1 end
    function base:SetAlpha(value) self.alpha = value end
    function base:IsShown() return true end
    function base:Show() end
    function base:Hide() end
    function base:CreateTexture() return NewObject("Texture") end
    function base:CreateAnimationGroup() return NewObject("AnimationGroup") end
    function base:CreateAnimation() return NewObject("Animation") end
    function base:CreateFontString()
        local region = NewObject("FontString", nil, self)
        region.font, region.size, region.flags = "default.ttf", 12, ""
        return region
    end
    local text = Type("FontString")
    function text:SetFont(font, size, flags) self.font, self.size, self.flags = font, size, flags; return true end
    function text:GetFont() return self.font, self.size, self.flags end
    function text:SetTextColor(r, g, b, a) self.r, self.g, self.b, self.a = r, g, b, a end

    local cooldownAPI = Type("Cooldown")
    function cooldownAPI:SetHideCountdownNumbers(value) self.hideNumbers = value end
    function cooldownAPI:GetHideCountdownNumbers() return self.hideNumbers end
    function cooldownAPI:SetDrawEdge(value) self.drawEdge = value end
    function cooldownAPI:SetDrawSwipe(value) self.drawSwipe = value end
    function cooldownAPI:SetReverse(value) self.reverse = value end
    function cooldownAPI:SetSwipeColor(r, g, b, a) self.swipe = {r, g, b, a} end
    function cooldownAPI:SetCooldownFromDurationObject() end
    function cooldownAPI:SetCooldown() end
    function cooldownAPI:Clear() end
    function cooldownAPI:GetCountdownFontString() return self.countdown end

    function NewObject(objectType, name, parent)
        local object = setmetatable({
            objectType = objectType, name = name, parent = parent, children = {}, regions = {},
        }, {__index = Type(objectType)})
        if parent and objectType ~= "FontString" then
            parent.children[#parent.children + 1] = object
        end
        if objectType == "Cooldown" then
            object.countdown = object:CreateFontString()
            object.regions[1] = object.countdown
        end
        if name then _G[name] = object end
        return object
    end

    local liveButtons = {}
    local function NewAuraButton(container)
        local button = NewObject("AuraButton", nil, container)
        function button:SetDurationCooldown(cooldown)
            self.boundCooldown = cooldown
            cooldown:SetCooldownFromDurationObject({})
        end
        function button:SetDurationText(region)
            self.boundText = region
            if self.boundCooldown then self.boundCooldown:SetCooldownFromDurationObject({}) end
        end
        function button:GetDurationText() assert(not IsDenied(self), "forbidden object"); return self.boundText end
        return button
    end
    function CreateFrame(objectType, name, parent)
        local frame = NewObject(objectType, name, parent)
        if objectType == "AuraContainer" then
            function frame:AddAuraGroup(_, _, options)
                for _ = 1, 2 do
                    local button = NewAuraButton(self)
                    options.initializeFrame(button)
                    button.restricted = true
                    liveButtons[#liveButtons + 1] = button
                end
            end
        end
        return frame
    end

    for name in pairs(_G) do
        if type(name) == "string" and name:find("^HealerCC") then _G[name] = nil end
    end
    UIParent = NewObject("Frame", "UIParent")
    NewObject("Frame", "HealerCCAnchor", UIParent)
    NewObject("Frame", "HealerCCEnemyAnchor", UIParent)

    -- ---------------------------------------------------------------------
    -- HealerCC: its own code when a folder is given, else the same sequence.
    -- ---------------------------------------------------------------------
    local serial = 0
    local BuildAlert
    if healerCCPath then
        AuraContainerSortMethod = {AuraInstanceIDOnly = 0}
        AuraContainerSortDirection = {Normal = 0}
        AnchorUtil = {FlowLayoutAxis = {Horizontal = 0}, FlowDirection = {Right = 0, Down = 1}}
        C_StringUtil = {CreateNumericRuleFormatter = function() return NewObject("Formatter") end}
        Enum = {NumericRuleFormatRounding = {Up = 0, Down = 1}, UnitAuraSoundTrigger = {Added = 0}}
        local hcc = {PriorityCrowdControlSpellIDs = {}, CrowdControlSpellIDs = {}}
        for _, path in ipairs({"ClientCompat.lua", "locales/enUS.lua", "Config/Constants.lua",
                "Config/Defaults.lua", "Shared.lua", "UI/AuraContainerAlerts.lua"}) do
            assert(loadfile(healerCCPath .. "/" .. path))("HealerCC", hcc)
        end
        BuildAlert = function(decimals, showTimer)
            local first = #liveButtons + 1
            local profile = CopyTable(hcc.Defaults)
            profile.Icons.ShowTimerText = showTimer ~= false
            profile.Icons.ShowTimerDecimals = decimals == true
            hcc.NativeAuraAlerts.UpdateSide("friendly", _G.HealerCCAnchor, {party1 = true}, {
                Enabled = true, Profile = profile, Defaults = hcc.Defaults, ShowIcons = true,
            })
            drain()
            local button = assert(liveButtons[first], "HealerCC built no live alert")
            return button.boundCooldown, button, button.boundText
        end
    else
        local function Name(kind)
            serial = serial + 1
            return "HealerCCNative" .. kind .. serial
        end
        BuildAlert = function(decimals, showTimer)
            local first = #liveButtons + 1
            showTimer = showTimer ~= false
            CreateFrame("AuraContainer", Name("IconContainer"), _G.HealerCCAnchor):AddAuraGroup("CC", "HARMFUL", {
                initializeFrame = function(button)
                    local cooldown = CreateFrame("Cooldown", Name("Cooldown"), button)
                    cooldown:SetDrawSwipe(true)
                    cooldown:SetDrawEdge(false)
                    cooldown:SetSwipeColor(0, 0, 0, 0.8)
                    button:SetDurationCooldown(cooldown)
                    cooldown:SetHideCountdownNumbers(not showTimer or decimals == true)
                    local numbers = cooldown:GetCountdownFontString()
                    numbers:SetFont("healercc.ttf", 22, "OUTLINE")
                    numbers:SetTextColor(1, 1, 1, 1)
                    if decimals then
                        local overlay = CreateFrame("Frame", nil, button)
                        local durationText = overlay:CreateFontString()
                        durationText:SetFont("healercc.ttf", 22, "OUTLINE")
                        durationText:SetTextColor(1, 1, 1, 1)
                        button:SetDurationText(durationText, {})
                    end
                end,
            })
            drain()
            local button = liveButtons[first]
            return button.boundCooldown, button, button.boundText
        end
    end

    -- HealerCC loads first and can build alerts at once after a reload.
    local early, _, earlyText = BuildAlert(true)
    local timerSize = earlyText.size

    -- ---------------------------------------------------------------------
    -- MiniCE
    -- ---------------------------------------------------------------------
    local ns = {ClientCompat = {IsForever = isForever}}
    local MCE = {}
    function MCE:NewModule(name)
        local module = {IsEnabled = function(self) return self.enabled == true end}
        modules[name] = module
        return module
    end
    function MCE:GetModule(name) return modules[name] end
    local locale = setmetatable({}, {__index = function(_, key) return key end})
    function LibStub(name, optional)
        if name == "AceAddon-3.0" then
            return {NewAddon = function() return MCE end, GetAddon = function() return MCE end}
        end
        if name == "AceLocale-3.0" then return {GetLocale = function() return locale end} end
        if name == "AceDBOptions-3.0" then return {GetOptionsTable = function() return {} end} end
        if name == "AceConfigRegistry-3.0" then return {NotifyChange = function() end} end
        if optional then return nil end
        return {}
    end
    local function load(path) assert(loadfile(path))("MinimalistCooldownEdge", ns) end
    for _, path in ipairs({"Core/Constants.lua", "Core/Core.lua"}) do load(path) end
    ns.RunNextFrame = function(fn) queued[#queued + 1] = fn end
    for _, path in ipairs({"Modules/TextFit.lua", "Modules/TargetRegistry.lua", "Modules/Classifier.lua",
            "Modules/StyleEngine.lua", "Modules/DurationColorController.lua", "Modules/BatchProcessor.lua",
            "Modules/HookBridge.lua", "Adapters/HealerCCAdapter.lua", "Adapters/SArenaAdapter.lua",
            "UI/Options.lua"}) do
        load(path)
    end
    local C = ns.Constants
    local HEALERCC = C.Categories.HealerCC
    MCE.db = {profile = CopyTable(MCE.defaults.profile)}
    local config = MCE.db.profile.categories[HEALERCC]
    config.enabled = true
    config.font = "minice.ttf"
    config.textColor = CopyTable(YELLOW)
    MCE.db.profile.durationTextColors.enabled = true

    local registry, engine, batch = modules.TargetRegistry, modules.StyleEngine, modules.BatchProcessor
    batch:SetStyleCallback(function(frame, category) engine:ApplyStyle(frame, category) end)
    for _, name in ipairs({"StyleEngine", "DurationColorController", "HealerCCAdapter", "SArenaAdapter", "HookBridge"}) do
        modules[name]:OnEnable()
        modules[name].enabled = true
    end
    local function refresh()
        engine:WipeState()
        registry:WipeAll()
        registry:RebuildAll()
        for cooldown in registry:IterateAll() do batch:QueueUpdate(cooldown) end
        drain()
    end
    local function styled(region)
        return region.font == "minice.ttf" and region.size == timerSize
            and region.r == YELLOW.r and region.g == YELLOW.g and region.b == YELLOW.b
    end

    -- Alerts that existed before MiniCE.
    expect(not styled(earlyText), "HealerCC draws its own timer before MiniCE starts")
    refresh()
    expect(registry:GetCategory(early) == HEALERCC, "discover alerts built before MiniCE loaded")
    expect(styled(earlyText), "style a decimal timer built before MiniCE loaded")
    expect(early.hideNumbers == true, "no second number behind an existing decimal timer")

    -- Alerts built afterwards, out of combat then while auras are secret.
    local plain = BuildAlert(false)
    expect(registry:GetCategory(plain) == HEALERCC, "claim a live alert")
    expect(styled(plain.countdown), "keep MiniCE's font and color after HealerCC sets its own")
    expect(plain.hideNumbers == false, "show the live countdown")
    aurasSecret = true
    plain:SetCooldownFromDurationObject({})
    drain()
    expect(registry:GetCategory(plain) == HEALERCC and styled(plain.countdown),
        "an aura received in combat keeps its style")
    refresh()
    expect(registry:GetCategory(plain) == HEALERCC and styled(plain.countdown),
        "a full refresh in combat keeps restricted alerts")
    expect(styled(earlyText), "a full refresh in combat keeps decimal timers")
    plain.countdown:SetFont("healercc.ttf", 30, "OUTLINE")
    expect(plain.countdown.font == "minice.ttf" and plain.countdown.size == 30,
        "HealerCC keeps deciding the timer size")
    plain.countdown:SetFont("healercc.ttf", timerSize, "OUTLINE")
    aurasSecret = false

    -- Decimal timers and Hide Numbers.
    local decimal, _, decimalText = BuildAlert(true)
    expect(styled(decimalText), "style the decimal timer")
    expect(decimal.hideNumbers == true, "draw the decimal timer once")
    config.hideCountdownNumbers = true
    refresh()
    expect(plain.hideNumbers == true and decimalText.parent.alpha == 0, "Hide Numbers hides both kinds of timers")
    config.hideCountdownNumbers = false
    refresh()
    expect(plain.hideNumbers == false and decimalText.parent.alpha == 1, "both kinds of timers come back")
    expect(decimal.hideNumbers == true, "the decimal timer is still drawn once")

    local silent = BuildAlert(false, false)
    expect(silent.hideNumbers == true, "respect a timer turned off in HealerCC")
    refresh()
    expect(silent.hideNumbers == true, "a refresh keeps it off")

    -- Preview icons.
    local function Preview(anchorName, prefix)
        local container = CreateFrame("Frame", prefix .. "1Container", _G[anchorName])
        local icon = CreateFrame("Frame", prefix .. "1", container)
        local layer = CreateFrame("Frame", nil, icon)
        local cooldown = CreateFrame("Cooldown", prefix .. "1Cooldown", layer)
        cooldown:SetHideCountdownNumbers(false)
        cooldown:SetCooldownFromDurationObject({})
        cooldown.countdown:SetFont("healercc.ttf", timerSize, "OUTLINE")
        cooldown.countdown:SetTextColor(1, 1, 1, 1)
        drain()
        return cooldown
    end
    for anchorName, prefix in pairs({HealerCCAnchor = "HealerCCIcon", HealerCCEnemyAnchor = "HealerCCEnemyIcon"}) do
        local preview = Preview(anchorName, prefix)
        expect(registry:GetCategory(preview) == HEALERCC and styled(preview.countdown), "style " .. prefix)
        refresh()
        expect(registry:GetCategory(preview) == HEALERCC and styled(preview.countdown), "rediscover " .. prefix)
    end

    -- Foreign frames.
    local other = CreateFrame("Cooldown", "OtherNativeCooldown1", UIParent)
    other:SetHideCountdownNumbers(true)
    other:SetCooldownFromDurationObject({})
    drain()
    expect(registry:GetCategory(other) == nil and other.hideNumbers == true, "leave other cooldowns alone")
    local impostor = CreateFrame("Cooldown", nil, UIParent)
    impostor.name = plain.name
    impostor:SetHideCountdownNumbers(false)
    expect(registry:GetCategory(impostor) == nil, "reject a frame that only reports an alert's name")

    -- Category off: HealerCC keeps its own look.
    config.enabled = false
    local untouched = BuildAlert(false)
    drain()
    expect(untouched.countdown.font ~= "minice.ttf" and untouched.countdown.r == 1 and untouched.countdown.g == 1,
        "do nothing while the category is off")
    config.enabled = true
    aurasSecret = true
    refresh()
    expect(styled(untouched.countdown), "enabling the category in combat styles alerts built while it was off")
    aurasSecret = false

    -- Options and availability per edition.
    local options = MCE:GetOptions()
    local toggle = options.args.general.args.quickToggles.args.toggleHealerCC
    expect(not options.args[HEALERCC].hidden() and not toggle.hidden(), "HealerCC settings are visible")
    expect(options.args[C.Categories.SArena].hidden() == isForever, "sArena stays Retail only")
    loaded.HealerCC = false
    _G.HealerCCAnchor, _G.HealerCCEnemyAnchor = nil, nil
    MCE:SetAddonLoadState("HealerCC", false)
    expect(options.args[HEALERCC].hidden() and toggle.hidden(), "HealerCC settings are hidden without HealerCC")
    local late = CreateFrame("Cooldown", "HealerCCNativeCooldown999", UIParent)
    late:SetHideCountdownNumbers(false)
    expect(registry:GetCategory(late) == nil, "claim nothing without HealerCC")
end

run(false)
run(true)
print(("PASS: %d assertions (HealerCC previews and live alerts, %s, Retail and Forever; mocked UI)")
    :format(count, healerCCPath and "HealerCC's own alert code" or "equivalent alert sequence"))
