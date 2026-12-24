-- Run from the addon root with Lua 5.1: lua Tests/Feedback.lua
-- Geometry and provider mocks verify routing and sizing, not in-game visuals.
local unpack = unpack or table.unpack
local modules, loaded, queued = {}, {}, {}
local ns = { ClientCompat = { IsForever = true } }
local MCE = {}
local count = 0
local function check(value, label)
    assert(value, label)
    count = count + 1
end
function wipe(t) for k in pairs(t) do t[k] = nil end end
function CopyTable(t)
    local out = {}
    for k, v in pairs(t) do out[k] = type(v) == "table" and CopyTable(v) or v end
    return out
end
function issecretvalue(value) return type(value) == "table" and value.secret == true end
function canaccessallvalues(value) return not issecretvalue(value) end
function GetBuildInfo() return "1.60.1", "test", "test", 16001 end
function GetTime() return 0 end
function strtrim(s) return s:match("^%s*(.-)%s*$") end
local reportedErrors = {}
function geterrorhandler()
    return function(message) reportedErrors[#reportedErrors + 1] = message end
end
STANDARD_TEXT_FONT = "test"
GameFontNormal = {GetFont = function() return STANDARD_TEXT_FONT end}
StaticPopupDialogs = {}
C_Timer = {}
C_AddOns = {
    IsAddOnLoaded = function(name) return loaded[name] == true end,
    GetAddOnMetadata = function() return "test" end,
}
local function Frame(name, parent)
    local f = {name = name, parent = parent, width = 36, height = 36, scripts = {}, children = {},
        objectType = "Frame"}
    if parent and parent.children then parent.children[#parent.children + 1] = f end
    function f:GetObjectType() return self.objectType end
    function f:GetName() return self.name end
    function f:GetParent() return self.parent end
    function f:IsForbidden() return false end
    function f:GetWidth() return self.width end
    function f:GetHeight() return self.height end
    function f:Hide() end
    function f:SetScript(event, fn) self.scripts[event] = fn end
    function f:HookScript(event, fn)
        local old = self.scripts[event]
        self.scripts[event] = function(...) if old then old(...) end; fn(...) end
    end
    function f:CreateFontString() return Frame() end
    function f:SetFont(font, size, flags) self.font, self.size, self.flags = font, size, flags; return true end
    function f:GetFont() return self.font, self.size, self.flags end
    function f:SetText(text) self.text = text end
    function f:GetStringWidth() return #self.text * self.size * 0.6 end
    function f:GetStringHeight() return self.size end
    function f:GetText() error("live countdown must never be inspected") end
    return f
end
function CreateFrame(_, name, parent) return Frame(name, parent) end
UIParent = Frame("UIParent")
function hooksecurefunc() end
function MCE:NewModule(name) local module = {}; modules[name] = module; return module end
function MCE:GetModule(name) return modules[name] end
local locale = setmetatable({}, {__index = function(_, key) return key end})
function LibStub(name, optional)
    if name == "AceAddon-3.0" then return {NewAddon = function() return MCE end, GetAddon = function() return MCE end} end
    if name == "AceLocale-3.0" then return {GetLocale = function() return locale end} end
    if name == "AceDBOptions-3.0" then return {GetOptionsTable = function() return {} end} end
    if name == "AceConfigRegistry-3.0" then return {NotifyChange = function() end} end
    if optional then return nil end
    return {}
end
local function load(path) assert(loadfile(path))("MinimalistCooldownEdge", ns) end
load("Core/Constants.lua")
load("Core/Core.lua")
local C = ns.Constants
ns.RunNextFrame = function(fn) queued[#queued + 1] = fn end
local function drain()
    local work = queued; queued = {}
    for _, fn in ipairs(work) do fn() end
end

loaded.ForeverAuras = true
check(MCE:IsForeverAurasAvailable(), "detect ForeverAuras on Forever")
ns.ClientCompat.IsForever = false
check(not MCE:IsForeverAurasAvailable(), "ForeverAuras adapter is inactive on Retail")
ns.ClientCompat.IsForever = true
check(MCE.defaults.profile.categories[C.Categories.ForeverAuras].enabled == false, "integration defaults to opt-in")
check(MCE.defaults.profile.categories[C.Categories.ForeverAuras].fontSize == 18, "category defaults are complete")
MCE.db = {profile = CopyTable(MCE.defaults.profile)}
load("Modules/TargetRegistry.lua")
load("Adapters/ForeverAurasAdapter.lua")
local registry, adapter = modules.TargetRegistry, modules.ForeverAurasAdapter
adapter:OnEnable()
local regions = {}
WeakAuras = {
    GetRegion = function(id, clone) return regions[id .. (clone or "")] end,
    GetActiveStates = function(id)
        if id == "unloaded" then error("no trigger state") end
        return {[""] = {}, clone = {}, missing = {}}
    end,
}
ForeverAurasSaved = {displays = {aura = {}, unloaded = {}}}
local function Icon(id, clone)
    local region = Frame()
    region.regionType, region.id, region.cloneId = "icon", id, clone or ""
    local cooldown = Frame("WeakAurasCooldown" .. id .. (clone or ""), region)
    region.cooldown = cooldown
    regions[id .. (clone or "")] = region
    return cooldown, region
end
local original, originalRegion = Icon("aura")
local clone = Icon("aura", "clone")
adapter:Rebuild()
check(registry:GetCategory(original) == C.Categories.ForeverAuras, "discover existing icon")
check(registry:GetCategory(clone) == C.Categories.ForeverAuras, "discover active clone")
local late = Icon("late", "clone2")
check(registry:TryClaim(late) == C.Categories.ForeverAuras, "claim dynamically created clone through cooldown hooks")
local foreign = Frame("WeakAurasCooldownfake", Frame())
check(adapter:TryClaim(foreign) == nil, "name alone is insufficient")
local oldRegion = regions.aura
regions.aura = Frame()
check(adapter:TryClaim(original) == nil, "reject stale region ownership")
regions.aura = oldRegion
originalRegion.regionType = "aurabar"
check(adapter:TryClaim(original) == nil, "do not claim other region types")
originalRegion.regionType = "icon"
originalRegion.id = {secret = true}
check(adapter:TryClaim(original) == nil, "ignore secret identity")
originalRegion.id = "aura"
MCE:SetAddonLoadState("ForeverAuras", false)
check(adapter:TryClaim(original) == nil, "do not claim without the provider")
MCE:SetAddonLoadState("ForeverAuras", true)

load("Modules/TextFit.lua")
load("Modules/StyleEngine.lua")
local engine = modules.StyleEngine
engine:OnEnable()
local config = {hideCountdownNumbers = false, drawSwipe = true}
original.faHideNumbers = true
check(engine:GetDesiredHideCountdownNumbers(original, C.Categories.ForeverAuras, config) == true,
    "provider can hide native numbers")
original.faHideNumbers = false
check(engine:GetDesiredHideCountdownNumbers(original, C.Categories.ForeverAuras, config) == false,
    "provider can show native numbers")
original.faHideNumbers = {secret = true}
check(engine:GetDesiredHideCountdownNumbers(original, C.Categories.ForeverAuras, config) == nil,
    "leave secret visibility untouched")
original.faHideNumbers = nil
check(engine:GetDesiredHideCountdownNumbers(original, C.Categories.ForeverAuras, config) == nil,
    "leave external timer ownership untouched")
check(engine:GetDesiredDrawSwipe(original, C.Categories.ForeverAuras, config) == nil,
    "leave provider swipe policy untouched")
registry:RegisterAdapter(C.Categories.TellMeWhen, {GetTimerOption = function(_, _, option) return option == "drawSwipe" end})
check(engine:GetDesiredDrawSwipe(original, C.Categories.TellMeWhen, config) == true, "TellMeWhen routing still works")
check(engine:GetDesiredHideCountdownNumbers(original, C.Categories.TellMeWhen, config) == false, "TellMeWhen visibility still works")

local icon = Frame()
icon.width, icon.height = 16, 16
local fitted = ns.GetFittedFontSize(icon, "test", 18, "OUTLINE", true)
check(fitted >= 8 and fitted < 18, "small aura reserves readable text space")
local previous = fitted
for _, dimension in ipairs({20, 24, 36, 64}) do
    icon.width, icon.height = dimension, dimension
    local value = ns.GetFittedFontSize(icon, "test", 18, "OUTLINE", true)
    check(value >= previous and value <= 18, "larger icons grow toward the configured maximum")
    previous = value
end
check(previous == 18, "large icons retain the configured size")
icon.width, icon.height = 16, 36
check(ns.GetFittedFontSize(icon, "test", 18, "OUTLINE", true) == fitted, "narrow rectangular icons fit by width")
check(ns.GetFittedFontSize(icon, "test", 18, "OUTLINE", false) == 18, "fit off preserves configured size")
for _, value in ipairs({0, -1, 0/0, math.huge, {secret = true}}) do
    icon.width = value
    check(ns.GetFittedFontSize(icon, "test", 18, "OUTLINE", true) == 18, "ignore inaccessible geometry")
end
icon.GetWidth = function() error("restricted") end
check(ns.GetFittedFontSize(icon, "test", 18, "OUTLINE", true) == 18, "ignore throwing geometry getter")
-- Tainted execution: a secret number that issecretvalue alone does not flag.
icon = Frame(); icon.width, icon.height = 42, 16
local realCanAccess, realHelper = canaccessallvalues, ns.CanAccessAllValues
ns.CanAccessAllValues = function(value) return value ~= 42 and realHelper(value) end
check(ns.GetFittedFontSize(icon, "test", 18, "OUTLINE", true) == 18, "ignore geometry inaccessible to tainted code")
ns.CanAccessAllValues = function() return false end
canaccessallvalues = nil
icon.width = 16
check(ns.GetFittedFontSize(icon, "test", 18, "OUTLINE", true) == fitted, "fit without canaccessallvalues on Forever")
canaccessallvalues, ns.CanAccessAllValues = realCanAccess, realHelper
icon = Frame(); icon.width, icon.height = 16, 16
local callbacks = 0
ns.WatchTextFit(icon, true, function() callbacks = callbacks + 1 end)
icon.scripts.OnSizeChanged(icon); icon.scripts.OnSizeChanged(icon)
check(#queued == 1, "coalesce repeated resize notifications")
drain(); check(callbacks == 1, "restyle once after resize")
icon.scripts.OnSizeChanged(icon)
ns.WatchTextFit(icon, false)
drain(); check(callbacks == 1, "fit off cancels pending resize work")
local text = Frame(); text:SetFont("test", 18, "OUTLINE")
local shrunk = engine:GetFittedCooldownFontSize(text, icon, "test", 18, "OUTLINE", true, true)
text:SetFont("test", shrunk, "OUTLINE")
wipe(ns.fontState)
check(engine:GetFittedCooldownFontSize(text, icon, "test", 18, "OUTLINE", false, true) == 18,
    "restore provider font after style cache reset")

load("UI/Options.lua")
local options = MCE:GetOptions()
check(options.args[C.Categories.ForeverAuras] ~= nil, "dedicated style panel exists")
check(not options.args[C.Categories.ForeverAuras].hidden(), "style panel visible when provider is loaded")
local toggle = options.args.general.args.quickToggles.args.toggleForeverAuras
check(toggle and not toggle.hidden(), "dashboard toggle visible when provider is loaded")
local fullScan
function MCE:ForceUpdateAll(value) fullScan = value end
function MCE:MarkReloadRequired() end
toggle.set(nil, true)
check(toggle.get() == true and fullScan == true, "enabling from dashboard saves setting and rebuilds ownership")
toggle.set(nil, false)
check(toggle.get() == false, "dashboard can disable integration")
ns.ClientCompat.IsForever = false
check(options.args[C.Categories.ForeverAuras].hidden(), "style panel hidden on Retail")
check(toggle.hidden(), "dashboard toggle hidden on Retail")

-- Login notices can be muted without suppressing command feedback or protection.
local loginToggle = options.args.general.args.showLoginMessages
check(MCE.defaults.profile.showLoginMessages == true and loginToggle.get(), "login messages default to enabled")
local messages = {}
DEFAULT_CHAT_FRAME = {AddMessage = function(_, message) messages[#messages + 1] = message end}
MCE:WarnBetterBlizzFramesUnitFrameConflict()
MCE:WarnBetterBlizzPlatesNameplateConflict()
check(#messages == 2, "both compatibility notices appear by default")
MCE:WarnBetterBlizzFramesUnitFrameConflict()
MCE:WarnBetterBlizzPlatesNameplateConflict()
check(#messages == 2, "compatibility notices only appear once per session")
MCE.betterBlizzFramesUnitFrameConflictWarned = nil
MCE.betterBlizzPlatesNameplateConflictWarned = nil
loginToggle.set(nil, false)
check(not loginToggle.get() and MCE.db.profile.showLoginMessages == false, "toggle saves disabled preference")
MCE:WarnBetterBlizzFramesUnitFrameConflict()
MCE:WarnBetterBlizzPlatesNameplateConflict()
check(#messages == 2, "disabled preference suppresses both login notices")
MCE:SetAddonLoadState("BetterBlizzFrames", true)
MCE:SetAddonLoadState("BetterBlizzPlates", true)
check(MCE:IsCategoryBlockedByAddonConflict(C.Categories.Unitframe), "muted notices retain unit frame conflict protection")
check(MCE:IsCategoryBlockedByAddonConflict(C.Categories.Nameplate), "muted notices retain nameplate conflict protection")
check(options.args.general.args.quickToggles.args.toggleUnitframe.disabled(), "muted unit frame conflict stays visible in settings")
check(options.args.general.args.quickToggles.args.toggleNameplate.disabled(), "muted nameplate conflict stays visible in settings")
MCE:Print("Command feedback")
check(#messages == 3 and messages[3]:find("Command feedback", 1, true), "muting notices preserves normal chat feedback")
loginToggle.set(nil, true)
MCE:WarnBetterBlizzFramesUnitFrameConflict()
MCE:WarnBetterBlizzPlatesNameplateConflict()
check(loginToggle.get() and #messages == 5, "re-enabling permits previously muted notices")
loginToggle.set(nil, false)
local savedProfile = MCE.db.profile
MCE.db.profile = CopyTable(MCE.defaults.profile)
check(loginToggle.get(), "option follows active profile")
MCE.db.profile = savedProfile
check(not loginToggle.get(), "saved preference is read after profile replacement")

local button = Frame("ActionButton1")
local actionCooldown = Frame(nil, button)
button.cooldown = actionCooldown
local rejectVisualUpdate = true
function actionCooldown:SetDrawSwipe(value)
    if rejectVisualUpdate then error("swipe is temporarily inaccessible") end
    self.drawSwipe = value
end
function actionCooldown:SetSwipeColor(_, _, _, alpha)
    if rejectVisualUpdate then error("swipe color is temporarily inaccessible") end
    self.swipeAlpha = alpha
end
function actionCooldown:SetHideCountdownNumbers(value)
    if rejectVisualUpdate then error("countdown visibility is temporarily inaccessible") end
    self.hideNumbers = value
end
local actionbar = C.Categories.Actionbar
registry:Register(actionCooldown, actionbar)
engine:ApplyStyle(actionCooldown)
rejectVisualUpdate = false
engine:ApplyStyle(actionCooldown)
check(actionCooldown.drawSwipe == true, "retry a failed swipe visibility update")
check(actionCooldown.swipeAlpha == 0.8, "retry a failed swipe color update")
check(actionCooldown.hideNumbers == false, "retry a failed countdown visibility update")

local chargeCooldown = Frame(nil, button)
button.chargeCooldown = chargeCooldown
function chargeCooldown:IsShown() return self.shown end
MCE.db.profile.categories[actionbar].hideChargeTimers = false
chargeCooldown.shown = true
engine:ApplyStyle(actionCooldown)
check(actionCooldown.hideNumbers == true, "avoid duplicate numbers while the charge widget is visible")
chargeCooldown.shown = false
engine:ApplyStyle(actionCooldown)
check(actionCooldown.hideNumbers == false and actionCooldown.drawSwipe == true,
    "show the main cooldown's swipe and numbers when the charge widget is gone")

load("Modules/BatchProcessor.lua")
local batch = modules.BatchProcessor
local restyled = {}
local failFirstStyle = true
batch:SetStyleCallback(function(frame, category)
    if failFirstStyle then
        failFirstStyle = false
        error("one cooldown failed to style")
    end
    restyled[frame] = category
end)
local firstCooldown, secondCooldown = Frame(), Frame()
local nextCooldown = Frame()
batch:QueueUpdate(firstCooldown, actionbar)
batch:QueueUpdate(secondCooldown, actionbar)
local scheduledBatch = table.remove(queued, 1)
-- The game's work driver reports errors escaping its deferred callbacks.
xpcall(scheduledBatch, geterrorhandler())
check(#reportedErrors == 1 and reportedErrors[1]:find("one cooldown failed to style", 1, true),
    "report the styling error through the game error handler")
batch:QueueUpdate(nextCooldown, actionbar)
drain()
check((restyled[firstCooldown] == actionbar) ~= (restyled[secondCooldown] == actionbar),
    "resume the interrupted batch without retrying the failed widget")
drain()
check(restyled[nextCooldown] == actionbar, "process new updates after a styling error")

-- WoW 12.1.7 refuses secret durations on Cooldowns that carry addon script
-- handlers, so MiniCE must only hook scripts on a child driver frame.
local function ScriptlessCooldown(parent)
    local cooldown = Frame(nil, parent)
    cooldown.objectType = "Cooldown"
    cooldown.scriptAttempts = 0
    function cooldown:HookScript() self.scriptAttempts = self.scriptAttempts + 1 end
    function cooldown:SetScript() self.scriptAttempts = self.scriptAttempts + 1 end
    return cooldown
end
-- Child frames on a Cooldown made the swipe flicker in game, so none are allowed.
local fitCooldown = ScriptlessCooldown(Frame())
ns.WatchTextFit(fitCooldown, true, function() end)
check(fitCooldown.scriptAttempts == 0 and #fitCooldown.children == 0,
    "text fitting adds neither a script nor a child frame to a Cooldown")
local fitButton = Frame()
ns.WatchTextFit(fitButton, true, function() end)
check(fitButton.scripts.OnSizeChanged ~= nil, "aura buttons still refit on resize")

load("Modules/DurationColorController.lua")
check(modules.DurationColorController.EnsureCooldownLifecycleHooks == nil,
    "duration colours install no per-cooldown lifecycle scripts")
for _, path in ipairs({"Core/Core.lua", "Modules/DurationColorController.lua", "Modules/HookBridge.lua",
        "Modules/StyleEngine.lua"}) do
    local source = assert(io.open(path)):read("*a")
    check(not source:find("OnCooldownDone", 1, true), path .. " never hooks OnCooldownDone")
end

-- A region that records what styling does to its visibility and alpha.
local function CountRegion(parent, shown, text)
    local region = Frame(nil, parent)
    region.objectType, region.shown, region.alpha, region.text = "FontString", shown, 1, text
    function region:Show() self.shown = true end
    function region:Hide() self.shown = false end
    function region:SetShown(value) self.shown = value and true or false end
    function region:IsShown() return self.shown end
    function region:SetAlpha(value) self.alpha = value end
    function region:SetFont() return true end
    function region:SetTextColor() end
    function region:ClearAllPoints() end
    function region:SetPoint() end
    function region:SetDrawLayer() end
    function region:GetText() return self.text end
    return region
end

-- Player auras: Blizzard hides Count without clearing it, and the live count is
-- secret in combat, so the number of the previous aura must stay hidden.
do
    BuffFrame = Frame("BuffFrame")
    load("Modules/PlayerAuraStyler.lua")
    local styler = modules.PlayerAuraStyler
    local auraConfig = MCE.db.profile.categories[C.Categories.PlayerAura]
    auraConfig.enabled = true
    local style = auraConfig[C.PlayerAuraTypes.Buff]
    if type(style) ~= "table" then style = auraConfig end
    style.hideStackText, style.drawSwipe, style.edgeEnabled = false, false, false

    local button = Frame(nil, BuffFrame)
    function button:SetAlpha() end
    button.Icon = Frame(nil, button)
    button.Duration = CountRegion(button, true, "10 s")
    button.Count = CountRegion(button, false, "3")
    button.buttonInfo = {count = {secret = true}}
    styler:StyleAuraButton(button)
    check(button.Count.shown == false, "a stale aura count stays hidden in combat")

    button.Count.shown = true
    style.hideStackText = true
    styler:StyleAuraButton(button)
    check(button.Count.alpha == 0, "Hide Stack Text fades the aura count")
    style.hideStackText = false
    styler:StyleAuraButton(button)
    check(button.Count.alpha == 1 and button.Count.shown == true, "the aura count comes back at once")

    button.Count.shown = false
    auraConfig.enabled = false
    styler:StyleAuraButton(button)
    check(button.Count.shown == false, "disabling the category leaves Blizzard's count visibility alone")
end

-- Nameplate and unit frame stacks: same rule, also across a full refresh.
do
    engine:OnEnable()
    local plateButton = Frame()
    local plateCooldown = ScriptlessCooldown(plateButton)
    plateButton.Count = CountRegion(plateButton, false, "3")
    local plateConfig = {hideStackText = true, stackEnabled = false}
    engine:StyleStackCount(plateCooldown, plateConfig, C.Categories.Nameplate)
    check(plateButton.Count.alpha == 0, "Hide Stack Text fades nameplate counts")
    engine:WipeState()
    plateConfig.hideStackText = false
    engine:StyleStackCount(plateCooldown, plateConfig, C.Categories.Nameplate)
    check(plateButton.Count.alpha == 1 and plateButton.Count.shown == false,
        "nameplate counts are restored after a refresh without showing a stale number")

    local barButton = Frame()
    local barCooldown = ScriptlessCooldown(barButton)
    barButton.Count = CountRegion(barButton, true, "5")
    local barConfig = {hideStackText = true, stackEnabled = false}
    engine:StyleStackCount(barCooldown, barConfig, C.Categories.Actionbar)
    check(barButton.Count.shown == false, "Hide Stack Text hides action bar counts")
    engine:WipeState()
    barConfig.hideStackText = false
    engine:StyleStackCount(barCooldown, barConfig, C.Categories.Actionbar)
    check(barButton.Count.shown and barButton.Count.alpha == 1, "action bar counts come back after a refresh")
end

-- Blizzard pet bar: claimed with its own toggle, coloured from the pet slot.
do
    load("Adapters/ActionBarAdapter.lua")
    local bars, colors = modules.ActionBarAdapter, modules.DurationColorController
    bars:OnEnable()
    colors:OnEnable()
    local barConfig = MCE.db.profile.categories[C.Categories.Actionbar]
    check(barConfig.petButtonEnabled == true, "pet bar styling is on by default")
    PetActionBar = Frame("PetActionBar")
    PetActionButton1 = Frame("PetActionButton1", Frame("PetActionBarButtonContainer1", PetActionBar))
    local petCooldown = ScriptlessCooldown(PetActionButton1)
    PetActionButton1.cooldown = petCooldown
    local category, subtype = bars:TryClaim(petCooldown)
    check(category == C.Categories.Actionbar and subtype == C.ActionBarFrameTypes.PetButton, "claim Blizzard pet buttons")

    local readable = true
    local function Duration(tag)
        return {tag = tag, EvaluateRemainingDuration = function() end, IsZero = function() return false end,
            SetTimeFromEnd = function(self, endTime) self.endTime = endTime end}
    end
    C_DurationUtil = {CreateDuration = function() return Duration("slot") end}
    C_ActionBar = C_ActionBar or {}
    C_Spell = C_Spell or {}
    C_Spell.GetSpellCooldownDuration = function(spellID, ignoreGCD)
        return ignoreGCD and spellID == 17253 and Duration("spell") or nil
    end
    function GetPetActionCooldown(slot)
        assert(slot == 1)
        if readable then return 100, 8, 1 end
        return {secret = true}, {secret = true}, 1
    end
    function GetPetActionInfo() return "Bite", 1, false, false, true, true, 17253 end
    local object = colors:GetFallbackDurationObject(petCooldown)
    check(object and object.tag == "slot" and object.endTime == 108, "pet timers use the slot's cooldown")
    readable = false
    object = colors:GetFallbackDurationObject(petCooldown)
    check(object and object.tag == "spell", "pet timers use the spell's duration when the slot is secret")

    PetActionButton1.parent = Frame("ElvUI_BarPet")
    check(bars:TryClaim(petCooldown) == nil, "leave pet buttons moved by ElvUI to its adapter")
    PetActionButton1.parent = PetActionBar
    barConfig.petButtonEnabled = false
    check(bars:TryClaim(petCooldown) == nil, "the pet bar toggle turns styling off")
    barConfig.petButtonEnabled = true
    PetActionButton1, PetActionBar = nil, nil
end

-- Exercise the target/focus layout through the options and adapter rebuild path.
do
    local unitOptions = options.args[C.Categories.Unitframe].args
    local auraOptions = unitOptions.unitframeAuraVisibility.args
    local debuffsBelow = auraOptions.debuffsBelowFrame
    local buffPlacement = auraOptions.buffPlacement
    local configuration = MCE.db.profile.categories[C.Categories.Unitframe]
    local placements = C.UnitFrameBuffPlacement
    check(debuffsBelow.hidden() and buffPlacement.hidden(), "layout controls are hidden without native aura support")
    check(debuffsBelow.get() == false and buffPlacement.get() == placements.Blizzard, "existing layouts are opt-in")

    MCE:SetAddonLoadState("BetterBlizzFrames", false)
    configuration.enabled = true
    local combat = true
    local function MockAuraContainer(parent)
        local frame = Frame(nil, parent)
        frame.groups, frame.refreshCount = {}, 0
        function frame:IsEnabled() return self.enabled end
        function frame:SetEnabled(value) self.enabled = value end
        function frame:SetUnit(value) self.unit = value end
        function frame:SetMaxBuffs(value) self.maxBuffs = value end
        function frame:SetMaxDebuffs(value) self.maxDebuffs = value end
        function frame:Show() self.shown = true end
        function frame:Hide() self.shown = false end
        function frame:UpdateAllAuras() self.refreshCount = self.refreshCount + 1 end
        function frame:SetSize() end
        function frame:SetFlowLayoutAxis() end
        function frame:SetFlowLayoutPadding() end
        function frame:SetFlowLayoutMaximumLineSize() end
        function frame:SetFlowLayoutAnchorPoint(point) self.flowAnchor = point end
        function frame:SetFlowLayoutGrowthDirection(_, direction) self.growth = direction end
        function frame:ClearAllPoints() self.anchor = nil end
        function frame:SetPoint(_, anchor) self.anchor = anchor end
        function frame:AddAuraGroup(key, filter, group)
            self.groups[key] = { filter = filter, layout = group.layout, count = group.maxFrameCount }
        end
        function frame:SetAuraGroupLayout(key, layout) self.groups[key].layout = layout end
        function frame:SetAuraGroupMaxFrameCount(key, maximum) self.groups[key].count = maximum end
        return frame
    end
    local function MockUnitFrame(name, unit, buffsOnTop)
        local root = Frame(name)
        root.buffsOnTop, root.maxBuffs, root.maxDebuffs = buffsOnTop, 7, 5
        root.native = MockAuraContainer()
        root.native:SetUnit(unit)
        root.native:SetEnabled(true)
        function root:GetAuraContainer() return self.native end
        function root:ConfigureAuraContainer() end
        local bar = Frame(name .. "SpellBar", root)
        function bar:ClearAllPoints() self.anchor = nil end
        function bar:SetPoint(_, anchor)
            assert(anchor ~= self.rejectedAnchor, "test cast-bar anchor rejection")
            self.anchor = anchor
        end
        _G[name], _G[name .. "SpellBar"] = root, bar
        return root, bar
    end
    local target, targetBar = MockUnitFrame("TargetFrame", "target", true)
    local focus, focusBar = MockUnitFrame("FocusFrame", "focus", false)
    local containers = {}
    function CreateFrame(kind, name, parent)
        if kind == "AuraContainer" then
            assert(not combat, "custom containers must be created outside combat")
            local container = MockAuraContainer(parent)
            containers[#containers + 1] = container
            return container
        end
        local frame = Frame(name, parent)
        function frame:RegisterEvent(event) self[event] = true end
        function frame:RegisterUnitEvent(event) self:RegisterEvent(event) end
        function frame:UnregisterEvent(event) self[event] = nil end
        function frame:UnregisterAllEvents() end
        return frame
    end
    _G.unpack = unpack
    function InCombatLockdown() return combat end
    function UnitIsFriend(_, unit) return unit == "target" end
    function hooksecurefunc(object, method, callback)
        local original = object[method]
        object[method] = function(...)
            original(...)
            callback(...)
        end
    end
    AuraUtil = {
        AuraFilters = { Helpful = "HELPFUL", Harmful = "HARMFUL", Player = "PLAYER" },
        CreateFilterString = function(...) return table.concat({...}, "|") end,
    }
    AnchorUtil = { FlowLayoutAxis = { Horizontal = 1 }, FlowDirection = { Right = 1, Up = 2, Down = 3 } }
    C_AuraContainerUtil = { ProcessCustomAuraButtonDurationTextOptions = function() end }
    C_CurveUtil = { CreateColorCurve = function() end }
    C_StringUtil = { CreateNumericRuleFormatter = function() end }
    Enum = { DurationTextBindingProperty = {}, NumericRuleFormatRounding = {} }

    load("Adapters/UnitFrameAdapter.lua")
    local unitAdapter = modules.UnitFrameAdapter
    function unitAdapter:IsEnabled() return true end
    function MCE:ForceUpdateAll(needsFullScan)
        assert(needsFullScan, "unit frame options must request an adapter rebuild")
        unitAdapter:Rebuild()
    end
    unitAdapter:OnEnable()
    drain()
    check(#containers == 0 and unitAdapter.eventFrame.PLAYER_REGEN_ENABLED, "first setup defers frame creation in combat")
    combat = false
    unitAdapter.eventFrame.scripts.OnEvent(unitAdapter.eventFrame, "PLAYER_REGEN_ENABLED")
    drain()
    local targetMain, targetUpper, focusMain, focusUpper = unpack(containers)
    check(#containers == 4 and targetMain.unit == "target" and focusMain.unit == "focus", "reuse two containers per managed unit")
    check(not debuffsBelow.hidden() and buffPlacement.hidden(), "buff placement is hidden until separation is enabled")
    check(targetMain.growth == AnchorUtil.FlowDirection.Up and targetBar.anchor == target
        and targetMain.groups.BuffMine.layout.layoutIndex == 1, "preserve friendly layout above the frame when off")
    check(focusMain.growth == AnchorUtil.FlowDirection.Down and focusBar.anchor == focusMain
        and focusMain.groups.DebuffMine.layout.layoutIndex == 1, "preserve hostile layout below the frame when off")

    debuffsBelow.set(nil, true)
    drain()
    check(not buffPlacement.hidden(), "show three buff placements after enabling separation")
    check(buffPlacement.values[placements.Blizzard] and buffPlacement.values[placements.Above]
        and buffPlacement.values[placements.BelowDebuffs], "offer Blizzard, above, and below placements")
    check(targetMain.flowAnchor == "TOPLEFT" and focusMain.flowAnchor == "TOPLEFT"
        and targetMain.groups.DebuffMine.layout.layoutIndex == 1, "start debuffs below both frames")
    check(targetMain.groups.BuffMine.count == 0 and targetUpper.shown and targetUpper.enabled
        and targetUpper.groups.BuffMine.count == 7 and targetUpper.groups.DebuffMine == nil
        and targetUpper.growth == AnchorUtil.FlowDirection.Up, "follow Blizzard above with buffs only in the upper container")
    check(not focusUpper.enabled and focusMain.groups.BuffMine.count == 7
        and focusMain.groups.BuffMine.layout.forceNewLine and focusMain.groups.BuffOther.layout.forceNewLine,
        "each buff group can start below debuffs when it is the only group with auras")
    check(targetMain.groups.DebuffMine.filter == "HARMFUL|PLAYER" and targetMain.groups.DebuffOther.count == 0
        and targetMain.groups.DebuffMine.count == 5, "reuse the player's debuff filter and count")
    check(targetBar.anchor == targetMain and focusBar.anchor == focusMain, "anchor both cast bars below the main rows")

    targetBar.rejectedAnchor = targetMain
    targetBar:SetPoint("TOPLEFT", target)
    check(targetBar.anchor == target, "restore the Blizzard anchor if the cast bar rejects MiniCE's point")
    targetBar.rejectedAnchor = nil
    targetBar:SetPoint("TOPLEFT", target)
    check(targetBar.anchor == targetMain, "reapply the debuff anchor when Blizzard moves the cast bar")

    focus.buffsOnTop = true
    focus:ConfigureAuraContainer()
    drain()
    check(focusUpper.enabled and focusMain.groups.BuffMine.count == 0,
        "follow Blizzard when its buff placement changes while separation is enabled")
    focus.buffsOnTop = false
    focus:ConfigureAuraContainer()
    drain()
    check(not focusUpper.enabled and focusMain.groups.BuffMine.count == 7,
        "move focus buffs back below when Blizzard restores its lower anchor")

    local refreshes = targetUpper.refreshCount
    unitAdapter.eventFrame.scripts.OnEvent(unitAdapter.eventFrame, "PLAYER_TARGET_CHANGED")
    drain()
    check(targetUpper.refreshCount > refreshes, "refresh active upper buffs when the target changes")

    buffPlacement.set(nil, placements.Above)
    drain()
    check(focusUpper.shown and focusUpper.enabled and focusMain.groups.BuffOther.count == 0,
        "always above overrides Blizzard on the focus frame without duplicates")
    auraOptions.onlyMineBuffs.set(nil, true)
    drain()
    check(targetUpper.groups.BuffOther.count == 0 and focusUpper.groups.BuffOther.count == 0,
        "keep the player's buff filter when buffs move above")

    buffPlacement.set(nil, placements.BelowDebuffs)
    drain()
    check(not targetUpper.shown and not focusUpper.shown and not targetUpper.enabled and not focusUpper.enabled
        and targetMain.groups.BuffMine.count == 7 and targetMain.groups.BuffOther.count == 0,
        "below restores the helpful groups in the main container and shuts down both upper containers")
    unitOptions.unitframeCastBar.args.castBarReposition.set(nil, false)
    drain()
    check(targetBar.anchor == target and focusBar.anchor == focus, "honor the cast-bar setting with separated debuffs")
    unitOptions.unitframeCastBar.args.castBarReposition.set(nil, true)
    debuffsBelow.set(nil, false)
    drain()
    check(buffPlacement.hidden() and buffPlacement.get() == placements.BelowDebuffs
        and targetMain.flowAnchor == "BOTTOMLEFT" and targetBar.anchor == target,
        "turning separation off restores the original layout and remembers the buff choice")

    buffPlacement.set(nil, placements.Above)
    debuffsBelow.set(nil, true)
    drain()
    MCE:SetAddonLoadState("BetterBlizzFrames", true)
    unitAdapter:Rebuild()
    check(not targetMain.enabled and not targetUpper.enabled and not focusMain.enabled and not focusUpper.enabled
        and target.native.enabled and focus.native.enabled and target.native.unit == "target"
        and focus.native.unit == "focus" and focusBar.anchor == focus,
        "release both custom containers and restore native ownership on provider conflict")
    check(#containers == 4, "changing options never recreates either container")
end

print("PASS: " .. count .. " assertions (routing, providers, fitting, options, cooldown styling, target/focus layout; mocked UI)")
