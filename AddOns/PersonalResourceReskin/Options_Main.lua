-- Options_Main.lua
-- The /prr window: every module adds its page here (a tab). The second half
-- fills in settings some modules never had in the menu, so all bars offer the
-- same things.

local AceConfig = LibStub and LibStub("AceConfig-3.0", true)
local AceConfigDialog = LibStub and LibStub("AceConfigDialog-3.0", true)
local APP = "PersonalResourceReskinPlus"

local mainOptions = {
    name = "Personal Resource Reskin Plus",
    type = "group",
    childGroups = "tab",
    args = {

    },
}

PersonalResourceReskinPlus_Options = {
    mainOptions = mainOptions,
    RegisterSubOptions = function(key, opts)
        mainOptions.args[key] = opts
    end,
    Notify = function()
        local reg = LibStub and LibStub("AceConfigRegistry-3.0", true)
        if reg then reg:NotifyChange(APP) end
    end,
    Register = function()
        if AceConfig and AceConfigDialog then
            AceConfig:RegisterOptionsTable(APP, mainOptions)
            AceConfigDialog:AddToBlizOptions(APP, "Personal Resource Reskin Plus")
        end
    end,
}

local function Profile()
    return PersonalResourceReskin and PersonalResourceReskin.db and PersonalResourceReskin.db.profile or nil
end

---------------------------------------------------------------------------
-- anchor to Blizzard's Personal Resource Display, for bars that had no such
-- setting. get(key) / set(key, value) read and write the bar's own settings.
---------------------------------------------------------------------------
function PRR_AnchorToPRD(frame, get)
    if not get("anchorToPRD") then return false end
    local prd = _G.PersonalResourceDisplayFrame
    local bar
    if get("anchorTarget") == "POWER" then
        bar = prd and prd.PowerBar
    else
        bar = prd and prd.HealthBarsContainer and prd.HealthBarsContainer.healthBar
    end
    if not bar then return false end
    local offset = get("anchorOffset") or 10
    frame:ClearAllPoints()
    if get("anchorPosition") == "ABOVE" then
        frame:SetPoint("BOTTOM", bar, "TOP", 0, offset)
    else
        frame:SetPoint("TOP", bar, "BOTTOM", 0, -offset)
    end
    return true
end
function PRR_AnchorOptions(get, set, apply, order)
    local function off() return not get("anchorToPRD") end
    local function S(key, name, desc, values, default, o)
        return { name = name, desc = desc, type = "select", values = values, order = o, disabled = off,
            get = function() return get(key) or default end, set = function(_, v) set(key, v); apply() end }
    end
    return {
        anchorToPRD = {
            name = "Anchor to Personal Resource Display", desc = "Attach to PRD health or power bar.", type = "toggle", order = order,
            get = function() return get("anchorToPRD") and true or false end,
            set = function(_, v) set("anchorToPRD", v); apply() end,
        },
        anchorTarget = S("anchorTarget", "Anchor Target", "Which PRD bar to attach to.", { HEALTH = "Health Bar", POWER = "Power Bar" }, "HEALTH", order + 0.01),
        anchorPosition = S("anchorPosition", "Anchor Position", "Above or below that bar.", { ABOVE = "Above", BELOW = "Below" }, "BELOW", order + 0.02),
        anchorOffset = {
            name = "Anchor Offset", desc = "Distance from that bar.", type = "range", min = -100, max = 200, step = 1, order = order + 0.03, disabled = off,
            get = function() return get("anchorOffset") or 10 end,
            set = function(_, v) set("anchorOffset", v); apply() end,
        },
    }
end

---------------------------------------------------------------------------
-- hide a bar while a condition is true. The modules show their bar again on
-- many events, so this listens to Show itself. Only this addon's own frames.
---------------------------------------------------------------------------
local gates = {}
local function Gate(frame, mustHide, mayShow)
    if not frame or gates[frame] then return end
    gates[frame] = { mustHide = mustHide, mayShow = mayShow }
    hooksecurefunc(frame, "Show", function(f)
        if mustHide() then
            gates[f].held = true
            f:Hide()
        end
    end)
end
local function CheckGates()
    for f, g in pairs(gates) do
        if g.mustHide() then
            if f:IsShown() then g.held = true; f:Hide() end
        elseif g.held then
            g.held = nil
            if g.mayShow and g.mayShow() then f:Show() end
        end
    end
end

---------------------------------------------------------------------------
-- a dragged bar: the game re-anchors it to the nearest screen edge, but the
-- modules put it back measured from the middle, so it jumped after a reload.
-- Save the distance from the middle instead.
---------------------------------------------------------------------------
local function FixDrag(frame, db)
    if not frame or frame.__prrDrag then return end
    frame.__prrDrag = true
    frame:HookScript("OnDragStop", function(f)
        local d = db()
        if not d or d.anchorToPRD then return end
        local cx, cy = f:GetCenter()
        local ux, uy = UIParent:GetCenter()
        if not cx or not ux then return end
        local s = f:GetEffectiveScale() / UIParent:GetEffectiveScale()
        d.x = math.floor((cx * s - ux) / s + 0.5)
        d.y = math.floor((cy * s - uy) / s + 0.5)
        f:ClearAllPoints()
        f:SetPoint("CENTER", UIParent, "CENTER", d.x, d.y)
        PersonalResourceReskinPlus_Options.Notify()
    end)
end

---------------------------------------------------------------------------
-- missing settings
---------------------------------------------------------------------------
local function MountToggle(db, key, order)
    return {
        name = "Hide When Mounted", desc = "Hide this bar while you are mounted.", type = "toggle", order = order,
        get = function() return db()[key] and true or false end,
        set = function(_, v) db()[key] = v; CheckGates() end,
    }
end
local function PosSlider(name, axis, frame, db, order)
    return {
        name = name, desc = "Distance from the middle of the screen. Not used while the bar is anchored.",
        type = "range", min = -1000, max = 1000, step = 1, order = order,
        disabled = function() return db().anchorToPRD and true or false end,
        get = function() return math.floor((db()[axis] or 0) + 0.5) end,
        set = function(_, v)
            local d = db()
            d[axis] = v
            if d.anchorToPRD then return end
            frame:ClearAllPoints()
            frame:SetPoint("CENTER", UIParent, "CENTER", d.x or 0, d.y or 0)
        end,
    }
end
local function CountSlider(name, key, default, update, order)
    return {
        name = name, desc = "How many pieces the bar is divided into.", type = "range", min = 1, max = 10, step = 1, order = order,
        get = function() local p = Profile(); return p and p[key] or default end,
        set = function(_, v)
            local p = Profile()
            if not p then return end
            p[key] = v
            local fn = _G[update]
            if fn then fn() end
        end,
    }
end
local function StatusBars()
    local LSM = LibStub and LibStub("LibSharedMedia-3.0", true)
    local t = {}
    for _, k in ipairs(LSM and LSM:List("statusbar") or { "Blizzard" }) do t[k] = k end
    return t
end
-- add settings to a page that already exists (never over one it has)
local function Add(opts, list, replace)
    if not (opts and opts.args) then return end
    for k, v in pairs(list) do
        if replace or opts.args[k] == nil then opts.args[k] = v end
    end
end

local function ClassBars(class)
    -- frame name, saved table name, page key, "hide when mounted" setting (nil: the module does it itself)
    local BARS = {
        DEATHKNIGHT = { "CustomDeathKnightRuneBar", "CustomDeathKnightRuneBarDB", "CustomDeathKnightRuneBar", "hideWhenMounted" },
        MAGE = { "CustomMageArcaneOrb", "CustomMageArcaneOrbDB", "CustomMageArcaneOrb", "hideWhenMounted" },
        ROGUE = { "CustomRogueComboBar", "CustomRogueComboBarDB", "CustomRogueComboBar", "hideWhenMounted" },
        PALADIN = { "CustomHolyPowerBar", "CustomHolyPowerBarDB", "CustomHolyPowerBar", "hideOnMount" },
        EVOKER = { "CustomEssenceBar", "CustomEssenceBarDB", "CustomEssenceBar" },
        DRUID = { "CustomDruidComboBar", "CustomDruidComboBarDB", "CustomDruidComboBar" },
        WARLOCK = { "CustomSoulShardBar", "CustomSoulShardBarDB", "CustomSoulShardBar" },
        MONK = { "CustomWindwalkerMonkOrbBar", "CustomWindwalkerMonkOrbBarDB", "CustomWindwalkerMonkOrbBar" },
    }
    local b = BARS[class]
    if not b then return end
    local frame = _G[b[1]]
    local function db() return _G[b[2]] or {} end
    if not frame then return end
    FixDrag(frame, db)
    if b[4] then
        Gate(frame, function() return db()[b[4]] and IsMounted() and true or false end,
            function() return db().enabled ~= false end)
    end
    local opts = (class == "ROGUE" and _G.CustomRogueComboBarOptions) or (class == "MAGE" and _G.CustomMageArcaneOrbOptions)
        or mainOptions.args[b[3]]
    if class == "DEATHKNIGHT" or class == "MAGE" or class == "ROGUE" then
        Add(opts, { hideWhenMounted = MountToggle(db, "hideWhenMounted", 0.55) })
    elseif class == "PALADIN" then
        Add(opts, { hideOnMount = MountToggle(db, "hideOnMount", 0.57) }, true)
    elseif class == "WARLOCK" then
        Add(opts, { enabled = {
            name = "Enable Soul Shard Bar", desc = "Off: Blizzard's own shards come back after a /reload.", type = "toggle", order = 0.1,
            get = function() return db().enabled ~= false end,
            set = function(_, v) db().enabled = v; if _G.PRR_SoulShardVisibility then _G.PRR_SoulShardVisibility() end end,
        } })
    elseif class == "MONK" and opts and opts.args then
        opts.args.yOffset = nil   -- wrote a value the bar never read
    end
    if class == "DEATHKNIGHT" or class == "MAGE" or class == "EVOKER" or class == "MONK" then
        Add(opts, {
            prrX = PosSlider("X Position", "x", frame, db, 8.01),
            prrY = PosSlider("Y Position", "y", frame, db, 8.02),
        })
    end
end

-- the Brewmaster stagger bar only had settings in Edit Mode: the same ones here
local staggerPage
local function StaggerPage()
    local function db()
        CustomBrewmasterStaggerBarDB = CustomBrewmasterStaggerBarDB or {}
        return CustomBrewmasterStaggerBarDB
    end
    local function Refresh() if _G.PRR_StaggerBarRefresh then _G.PRR_StaggerBarRefresh() end end
    local function Pos(axis, name, order)
        return {
            name = name, desc = "Distance from the middle of the screen. Not used while the bar is anchored.",
            type = "range", min = -1000, max = 1000, step = 1, order = order,
            disabled = function() return db().anchorToPRD and true or false end,
            hidden = function() return not (_G.PRR_StaggerBarPos and _G.PRR_StaggerBarPos()) end,
            get = function() local x, y = _G.PRR_StaggerBarPos(); return axis == "x" and x or y end,
            set = function(_, v)
                local x, y = _G.PRR_StaggerBarPos()
                if axis == "x" then x = v else y = v end
                _G.PRR_StaggerBarPos(x, y)
            end,
        }
    end
    staggerPage = {
        name = "|cFF00FF96Brewmaster Stagger Bar|r", type = "group", order = 890,
        args = {
            enabled = {
                name = "Enable Stagger Bar", desc = "Off: Blizzard's own stagger bar is used.", type = "toggle", order = 1,
                get = function() return db().enabled ~= false end,
                set = function(_, v) db().enabled = v; Refresh() end,
            },
            showText = {
                name = "Show Stagger Number", type = "toggle", order = 2,
                get = function() return not db().hideText end,
                set = function(_, v) db().hideText = not v; Refresh() end,
            },
            x = Pos("x", "X Position", 3),
            y = Pos("y", "Y Position", 4),
            note = {
                name = "The other settings show up here once the bar has been on screen (Brewmaster, Personal Resource Display on, not mounted).",
                type = "description", order = 5,
                hidden = function() return staggerPage.filled end,
            },
        },
    }
    PersonalResourceReskinPlus_Options.RegisterSubOptions("BrewmasterStaggerBar", staggerPage)
end

-- called by CustomBrewmasterStaggerBar.lua with its list of Edit Mode settings
local waitingSettings
function PRR_StaggerBarSettings(list)
    if not staggerPage then waitingSettings = list return end
    local K = LibStub and LibStub("LibEditMode", true)
    K = K and K.SettingType
    if not K or staggerPage.filled then return end
    staggerPage.filled = true
    for i, s in ipairs(list) do
        local o = { name = s.name, order = 10 + i }
        o.get = function() return s.get() end
        o.set = function(_, v) s.set(nil, v) end
        if s.kind == K.Slider then
            o.type, o.min, o.max, o.step = "range", s.minValue, s.maxValue, s.valueStep
        elseif s.kind == K.Checkbox then
            o.type = "toggle"
        elseif s.kind == K.Dropdown then
            o.type, o.values, o.sorting = "select", {}, {}
            for _, v in ipairs(s.values or {}) do
                o.values[v.value] = v.text
                o.sorting[#o.sorting + 1] = v.value
            end
        elseif s.kind == K.ColorPicker then
            o.type = "color"
            o.get = function() local c = s.get(); return c:GetRGB() end
            o.set = function(_, r, g, b) s.set(nil, CreateColor(r, g, b, 1)) end
        end
        if o.type then staggerPage.args["em" .. i] = o end
    end
    PersonalResourceReskinPlus_Options.Notify()
end

-- the absorb bar only had a window behind /absorbbarconfig
local function AbsorbPage()
    local function db() return AbsorbBarsBlizzard_Config end
    local function Update()
        local prd = _G.PersonalResourceDisplayFrame
        local bar = prd and prd.__blizzAbsorbBar
        if bar and bar.UpdateAbsorbBar then bar.UpdateAbsorbBar() end
    end
    local function Slider(name, key, min, max, step, default, order)
        return {
            name = name, type = "range", min = min, max = max, step = step, order = order, isPercent = (key == "opacity") or nil,
            get = function() return db()[key] or default end,
            set = function(_, v) db()[key] = v; Update() end,
        }
    end
    PersonalResourceReskinPlus_Options.RegisterSubOptions("AbsorbBar", {
        name = "Absorb Bar", type = "group", order = 105,
        args = {
            info = { name = "Your shields, drawn over the health bar.", type = "description", order = 0 },
            texture = {
                name = "Bar Texture", type = "select", order = 1, width = 1.5, values = StatusBars,
                get = function() return db().texture end,
                set = function(_, v) db().texture = v; Update() end,
            },
            color = {
                name = "Color", type = "color", order = 2,
                get = function() local c = db().fgColor or {}; return c.r or 1, c.g or 1, c.b or 1 end,
                set = function(_, r, g, b) db().fgColor = { r = r, g = g, b = b }; Update() end,
            },
            opacity = Slider("Opacity", "opacity", 0.1, 1, 0.01, 0.8, 3),
            x = Slider("Horizontal Offset", "x", -500, 500, 1, 0, 4),
            y = Slider("Vertical Offset", "y", -500, 500, 1, 0, 5),
        },
    })
end

-- main page: things that only had a chat command, or no setting at all
local function MainPage()
    local function Quiet(cmd, msg)
        if SlashCmdList[cmd] then SlashCmdList[cmd](msg) end
    end
    local function Offset(name, key, default, order)
        return {
            name = name, desc = "Moves Blizzard's own class resource (combo points, runes, ...) from its place above the power bar.",
            type = "range", min = -300, max = 300, step = 1, order = order,
            get = function() local p = Profile(); return p and p[key] or default end,
            set = function(_, v)
                local p = Profile()
                if p then p[key] = v end
                if _G.MoveClassResourceFrames then _G.MoveClassResourceFrames() end
            end,
        }
    end
    local main = mainOptions.args.PersonalResourceReskin
    Add(main, {
        prrShowHealth = {
            name = "Show Health Bar", desc = "Same as /prdhealth show | hide.", type = "toggle", order = 0.62,
            get = function() return not (PRDHealthToggleDB and PRDHealthToggleDB.hidden) end,
            set = function(_, v) Quiet("PRDHEALTH", v and "show" or "hide") end,
        },
        prrShowPower = {
            name = "Show Power Bar", desc = "Same as /prdpower show | hide.", type = "toggle", order = 0.63,
            get = function() local p = Profile(); return not (p and p.prdPowerBarHidden) end,
            set = function(_, v) Quiet("PRDPOWER", v and "show" or "hide") end,
        },
        prrResX = Offset("Class Resource X Offset", "resourceXOffset", 0, 0.81),
        prrResY = Offset("Class Resource Y Offset", "resourceYOffset", 14, 0.811),
    })
    local args = main and main.args
    if not args then return end
    local pht = args.phtCommands and args.phtCommands.args
    if pht then
        if pht.phtStyle and type(pht.phtStyle.values) == "table" then
            pht.phtStyle.values.percent_absorbs = "Percent + Absorbs"
            pht.phtStyle.values.current_absorbs = "Current + Absorbs"
        end
        pht.prrSize = {
            name = "Font Size", type = "range", min = 6, max = 60, step = 1, order = 5,
            get = function() return PlayerHealthTextDB and PlayerHealthTextDB.fontSize or 14 end,
            set = function(_, v)
                PlayerHealthTextDB.fontSize = v
                if type(_G.ApplyDisplaySettings) == "function" then pcall(_G.ApplyDisplaySettings) end
            end,
        }
    end
    local ppt = args.playerPowerTextOptions
    if ppt then
        ppt.values = { current = "Current", currentmax = "Current / Max", percent = "Percent", both = "Current / Max (Percent)" }
        ppt.get = function() return PlayerPowerTextDB and PlayerPowerTextDB.displayMode or "current" end
    end
end

local function Fill()
    local _, class = UnitClass("player")
    MainPage()
    AbsorbPage()
    ClassBars(class)
    if class == "MONK" then
        Add(_G.MonkOrbTrackerOptions, { numOrbs = CountSlider("Number of Orbs", "MonkOrbTracker_numOrbs", 5, "MonkOrbTracker_Update", 1.6) })
        StaggerPage()
        if waitingSettings then PRR_StaggerBarSettings(waitingSettings) end
    elseif class == "DEMONHUNTER" then
        Add(_G.SoulsTrackerVengOptions, { numSouls = CountSlider("Number of Souls", "SoulsTrackerVeng_numSouls", 6, "SoulsTrackerVeng_Update", 1.6) })
        local function on() local p = Profile(); return not (p and p.NewSpenderTracker_enabled == false) end
        Gate(_G.NewSpenderTrackerFrame, function() return not on() end)
        Add(_G.NewSpenderTrackerOptions, { enabled = {
            name = "Enable Reaver Icons", type = "toggle", order = 0.5, get = on,
            set = function(_, v) local p = Profile(); if p then p.NewSpenderTracker_enabled = v end; CheckGates() end,
        } })
    elseif class == "WARRIOR" then
        Add(_G.WarriorTrackerOptions, { tickTexture = {
            name = "Segment Texture", desc = "The lines between the segments.", type = "select", order = 2.6, values = StatusBars,
            get = function() local p = Profile(); return p and p.WarriorTracker_tickTexture or "Blizzard" end,
            set = function(_, v)
                local p = Profile()
                if p then p.WarriorTracker_tickTexture = v end
                if _G.WarriorTracker_Update then _G.WarriorTracker_Update() end
            end,
        } })
    elseif class == "DRUID" and _G.GuardianIronfurTrackerOptions then
        local o = _G.GuardianIronfurTrackerOptions
        o.order = o.order or 110
        local function db() GuardianIronfurTrackerDB = GuardianIronfurTrackerDB or {}; return GuardianIronfurTrackerDB end
        Add(o, {
            hideWhenMounted = {
                name = "Hide When Mounted", type = "toggle", order = 1.5,
                get = function() return db().hideWhenMounted and true or false end,
                set = function(_, v) db().hideWhenMounted = v; if _G.GuardianIronfurTracker_Update then _G.GuardianIronfurTracker_Update() end end,
            },
            locked = {
                name = "Lock Bar", desc = "On: the bar can't be dragged.", type = "toggle", order = 1.6,
                get = function() return db().locked and true or false end,
                set = function(_, v) db().locked = v end,
            },
        })
        PersonalResourceReskinPlus_Options.RegisterSubOptions("GuardianIronfurTracker", o)
    end
end

-- Defer registration to PLAYER_LOGIN so all sub-option files have loaded
local optRegFrame = CreateFrame("Frame")
optRegFrame:RegisterEvent("PLAYER_LOGIN")
optRegFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
optRegFrame:RegisterEvent("PLAYER_MOUNT_DISPLAY_CHANGED")
optRegFrame:SetScript("OnEvent", function(self, event)
    if event == "PLAYER_LOGIN" then
        local ok, err = pcall(Fill)
        PersonalResourceReskinPlus_Options.Register()
        if not ok then geterrorhandler()(err) end
    else
        C_Timer.After(0.1, CheckGates)
    end
end)
