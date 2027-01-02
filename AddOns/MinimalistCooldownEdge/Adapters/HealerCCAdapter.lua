-- Adapters/HealerCCAdapter.lua - HealerCC cooldown discovery
--
-- HealerCC draws two kinds of icons:
--
--   * Preview icons are plain frames hanging off a named container, so they are
--     identified through their parents.
--   * Live alerts are native aura buttons (Cooldown -> AuraButton ->
--     AuraContainer). The button denies addon access while auras are secret, so
--     its cooldown is identified by its unique global name alone, and claimed
--     and styled while HealerCC is still initializing it.

local _, addon = ...
local C = addon.Constants
local MCE = LibStub("AceAddon-3.0"):GetAddon(C.Addon.AceName)
local Adapter = MCE:NewModule("HealerCCAdapter")

local getmetatable, pairs, pcall, type = getmetatable, pairs, pcall, type
local gsub, strmatch = string.gsub, string.match
local hooksecurefunc = hooksecurefunc

local CATEGORY = C.Categories
local HCC = C.Adapter.HealerCC
local frameState = addon.frameState
local GetParentSafe = addon.GetParentSafe

local Registry
local weakMeta = addon.weakMeta
local trackedCooldowns = setmetatable({}, weakMeta)
local nativeCooldowns = setmetatable({}, weakMeta)
-- Cooldowns whose own numbers HealerCC turned off.
local numbersHidden = setmetatable({}, weakMeta)
-- cooldown -> FontString HealerCC binds to the aura button for decimal timers.
local durationTexts = setmetatable({}, weakMeta)
local durationTextsHidden = setmetatable({}, weakMeta)
local lastNativeID = 0
local initializationHookInstalled = false

-- =========================================================================
-- PREVIEW ICONS
-- =========================================================================

local function IsHealerCCContainerName(name)
    return type(name) == "string"
        and (strmatch(name, HCC.FriendlyContainerPattern) ~= nil
            or strmatch(name, HCC.EnemyContainerPattern) ~= nil)
end

local function IsHealerCCCooldownName(name)
    return type(name) == "string"
        and (strmatch(name, HCC.FriendlyCooldownPattern) ~= nil
            or strmatch(name, HCC.EnemyCooldownPattern) ~= nil)
end

local function IsHealerCCAnchorName(name)
    return name == HCC.FriendlyAnchorName or name == HCC.EnemyAnchorName
end

local function GetHealerCCContainerAndAnchor(cooldown)
    local frame = cooldown
    for _ = 1, HCC.ContainerDepth do
        frame = frame and frame.GetParent and frame:GetParent() or nil
        if not frame then
            return nil, nil
        end
    end

    local containerName = MCE:GetFrameName(frame)
    if not IsHealerCCContainerName(containerName) then
        return nil, nil
    end

    local anchor = frame.GetParent and frame:GetParent() or nil
    local anchorName = MCE:GetFrameName(anchor)
    if not IsHealerCCAnchorName(anchorName) then
        return nil, nil
    end

    return frame, anchor
end

local function IsHealerCCCooldown(cooldown)
    if not MCE:IsHealerCCAvailable() or not cooldown or MCE:IsForbidden(cooldown) then
        return false
    end

    if not IsHealerCCCooldownName(MCE:GetFrameName(cooldown)) then
        return false
    end

    local container = GetHealerCCContainerAndAnchor(cooldown)
    return container ~= nil
end

local function RegisterCooldown(cooldown)
    if IsHealerCCCooldown(cooldown) then
        Registry:Register(cooldown, CATEGORY.HealerCC)
    end
end

local function RegisterAnchorCooldowns(anchor)
    if not anchor or MCE:IsForbidden(anchor) or not anchor.GetChildren then
        return
    end

    local children = { anchor:GetChildren() }
    for i = 1, #children do
        local container = children[i]
        if container and not MCE:IsForbidden(container) then
            local containerName = MCE:GetFrameName(container)
            if IsHealerCCContainerName(containerName) then
                local cooldownName = gsub(containerName, "Container$", "Cooldown", 1)
                RegisterCooldown(_G[cooldownName])
            end
        end
    end
end

-- =========================================================================
-- LIVE ALERTS
-- =========================================================================

local function IsNativeCooldown(cooldown)
    if not MCE:CanUseFrameAsTableKey(cooldown) then return false end
    if nativeCooldowns[cooldown] then return true end

    local name = MCE:GetFrameName(cooldown)
    return type(name) == "string"
        and strmatch(name, HCC.NativeCooldownPattern) ~= nil
        and MCE:SafeTableGet(_G, name) == cooldown
end

local function TrackNativeCooldown(cooldown)
    local state = frameState[cooldown]
    if not state then
        state = {}
        frameState[cooldown] = state
    end
    -- The restricted button would otherwise blacklist its own cooldown.
    state.allowBlacklisted = true

    nativeCooldowns[cooldown] = true
    if Registry then
        Registry:Register(cooldown, CATEGORY.HealerCC)
    end
    return state
end

local function StyleNativeCooldown(cooldown)
    if not MCE:IsCategoryActive(CATEGORY.HealerCC) then return end
    local styleEngine = MCE:GetModule("StyleEngine", true)
    if styleEngine and styleEngine:IsEnabled() then
        pcall(styleEngine.ApplyStyle, styleEngine, cooldown, CATEGORY.HealerCC)
    end
end

local function CaptureDurationText(cooldown, durationText)
    if durationTexts[cooldown] == durationText
       or not MCE:CanUseFrameAsTableKey(durationText) then
        return false
    end

    durationTexts[cooldown] = durationText
    durationTextsHidden[cooldown] = nil
    -- The text regions were already looked up when the cooldown was claimed.
    TrackNativeCooldown(cooldown).forceTextRegionRefresh = true
    return true
end

-- HealerCC binds its decimal timer right after it hides the cooldown's numbers.
local function WatchDurationText(cooldown)
    local button = GetParentSafe(cooldown)
    if type(MCE:SafeTableGet(button, "SetDurationText")) ~= "function" then return end

    pcall(hooksecurefunc, button, "SetDurationText", function(_, durationText)
        if CaptureDurationText(cooldown, durationText) then
            StyleNativeCooldown(cooldown)
        end
    end)
end

-- Alerts created before MiniCE loaded missed the initialization hook.
local function AdoptExistingCooldown(cooldown)
    TrackNativeCooldown(cooldown)

    local getHidden = MCE:SafeTableGet(cooldown, "GetHideCountdownNumbers")
    if type(getHidden) == "function" then
        local ok, hidden = pcall(getHidden, cooldown)
        if ok and not MCE:IsSecretValue(hidden) then
            numbersHidden[cooldown] = hidden == true or nil
        end
    end

    local button = GetParentSafe(cooldown)
    local getDurationText = MCE:SafeTableGet(button, "GetDurationText")
    if type(getDurationText) == "function" then
        local ok, durationText = pcall(getDurationText, button)
        if ok and durationText then
            CaptureDurationText(cooldown, durationText)
        end
    end
end

-- HealerCC numbers all its native frames with one counter, so cooldown IDs have
-- small gaps. IDs only grow: a later rebuild resumes after the last one found.
local function DiscoverNativeCooldowns()
    local id, misses = lastNativeID, 0
    while misses < HCC.NativeNameMissLimit do
        id = id + 1
        local cooldown = MCE:SafeTableGet(_G, HCC.NativeCooldownPrefix .. id)
        if cooldown then
            misses = 0
            lastNativeID = id
            if not nativeCooldowns[cooldown] and IsNativeCooldown(cooldown) then
                AdoptExistingCooldown(cooldown)
            end
        else
            misses = misses + 1
        end
    end
end

local function OnHideCountdownNumbers(cooldown, hide)
    -- Shared Cooldown API: leave before any name lookup whenever possible.
    if not MCE:IsHealerCCAvailable() then return end
    local category = Registry and Registry:GetCategory(cooldown)
    if category and category ~= CATEGORY.HealerCC then return end

    local isNative = IsNativeCooldown(cooldown)
    if not isNative and not IsHealerCCCooldown(cooldown) then return end

    local state = frameState[cooldown]
    if state and state.suppressHideNums then return end
    if type(hide) ~= "boolean" or MCE:IsSecretValue(hide) then return end

    numbersHidden[cooldown] = hide or nil
    if not isNative then return end

    TrackNativeCooldown(cooldown)
    if hide then WatchDurationText(cooldown) end
    StyleNativeCooldown(cooldown)
end

local function InstallInitializationHook()
    if initializationHookInstalled or type(CreateFrame) ~= "function" then return end

    local probe = CreateFrame("Cooldown")
    local meta = probe and getmetatable(probe)
    local cooldownAPI = meta and meta.__index
    if type(cooldownAPI) ~= "table"
       or type(cooldownAPI.SetHideCountdownNumbers) ~= "function" then
        return
    end

    hooksecurefunc(cooldownAPI, "SetHideCountdownNumbers", OnHideCountdownNumbers)
    initializationHookInstalled = true
end

-- =========================================================================
-- ADAPTER API
-- =========================================================================

function Adapter:OnEnable()
    Registry = MCE:GetModule("TargetRegistry")
    Registry:RegisterAdapter(CATEGORY.HealerCC, self)
    InstallInitializationHook()
end

function Adapter:Rebuild()
    if not MCE:IsHealerCCAvailable() then return end

    RegisterAnchorCooldowns(_G[HCC.FriendlyAnchorName])
    RegisterAnchorCooldowns(_G[HCC.EnemyAnchorName])

    for cooldown in pairs(trackedCooldowns) do
        if cooldown and not MCE:IsForbidden(cooldown) and IsHealerCCCooldown(cooldown) then
            Registry:Register(cooldown, CATEGORY.HealerCC)
        else
            trackedCooldowns[cooldown] = nil
        end
    end

    for cooldown in pairs(nativeCooldowns) do
        TrackNativeCooldown(cooldown)
    end
    DiscoverNativeCooldowns()
end

function Adapter:TryClaim(cooldown)
    if not MCE:IsHealerCCAvailable() then return nil end

    if IsNativeCooldown(cooldown) then
        TrackNativeCooldown(cooldown)
        return CATEGORY.HealerCC
    end
    if IsHealerCCCooldown(cooldown) then
        trackedCooldowns[cooldown] = true
        return CATEGORY.HealerCC
    end
    return nil
end

function Adapter:GetDurationText(cooldown)
    return durationTexts[cooldown]
end

-- Hide Numbers applies to whichever text HealerCC draws. Returns whether the
-- cooldown's own numbers must be hidden: they stay off when HealerCC turned them
-- off, otherwise a decimal timer would be drawn twice.
function Adapter:ApplyNumberVisibility(cooldown, hide)
    hide = hide == true
    local durationText = durationTexts[cooldown]
    if durationText and (durationTextsHidden[cooldown] == true) ~= hide then
        -- The client owns the alpha of a bound text; its holder frame only
        -- carries that text.
        local holder = GetParentSafe(durationText)
        local setAlpha = MCE:SafeTableGet(holder, "SetAlpha")
        if type(setAlpha) == "function" and pcall(setAlpha, holder, hide and 0 or 1) then
            durationTextsHidden[cooldown] = hide
        end
    end
    return hide or numbersHidden[cooldown] == true
end

-- HealerCC can create alerts at login, so hook before the first event.
InstallInitializationHook()
