-- soulstrackerveng.lua
-- Originally from: Enhanced Cooldown Manager by Argium, Copyright (C) 2023 Argium
-- Modified for PersonalResourceReskin by [Ckraigfriend], 2026
-- This file is licensed under the GNU General Public License v3.0 (GPL-3.0)
-- See LICENSE for details.
-- Changelog:
-- [2026-01-23] Adapted for PersonalResourceReskin by [Ckraigfriend]

-- Only load for Demon Hunters
local _, class = UnitClass("player")
if class ~= "DEMONHUNTER" then return end

-- SoulsTrackerVeng options
local function get(info)
    local key = info[#info]
    local db = PersonalResourceReskin and PersonalResourceReskin.db and PersonalResourceReskin.db.profile
    if not db then return nil end
    return db["SoulsTrackerVeng_"..key]
end

local function set(info, value)
    local key = info[#info]
    local db = PersonalResourceReskin and PersonalResourceReskin.db and PersonalResourceReskin.db.profile
    if not db then return end
    db["SoulsTrackerVeng_"..key] = value
    if _G.SoulsTrackerVeng_Update then _G.SoulsTrackerVeng_Update() end
end

-- Expose bar for options handlers
local bar

local LSM = LibStub and LibStub("LibSharedMedia-3.0", true)
local function GetLSMStatusbarList()
    if not LSM then return { ["Blizzard"] = "Blizzard" } end
    local bars = LSM:HashTable("statusbar")
    local list = {}
    for k, v in pairs(bars) do
        local filename = (type(v) == "string" and v:match("[^\\/]+$")) or tostring(k)  -- some textures are file IDs (numbers)
        list[k] = filename
    end
    return list
end

local SoulsTrackerVengOptions = {
    type = "group",
    name = "|cFFA330C9Vengeance Soul Fragments|r",
    order = 900,
    args = {
        header = {
            order = 0,
            type = "header",
            name = "Vengeance Demon Hunter Soul Fragments Bar",
        },
        fillingTexture = {
            order = 2.5,
            type = "select",
            name = "Filling Texture",
            desc = "Select the filling (main bar) texture from SharedMedia.",
            values = function() return GetLSMStatusbarList() end,
            get = function()
                local db = PersonalResourceReskin and PersonalResourceReskin.db and PersonalResourceReskin.db.profile
                return db and db.SoulsTrackerVeng_fillingTexture or "Blizzard"
            end,
            set = function(_, val)
                local db = PersonalResourceReskin and PersonalResourceReskin.db and PersonalResourceReskin.db.profile
                if not db then return end
                db.SoulsTrackerVeng_fillingTexture = val
                if _G.SoulsTrackerVeng_Update then _G.SoulsTrackerVeng_Update() end
            end,
        },
        tickTexture = {
            order = 2.6,
            type = "select",
            name = "Segment Texture",
            desc = "Select the segment (tick) texture from SharedMedia.",
            values = function() return GetLSMStatusbarList() end,
            get = function()
                local db = PersonalResourceReskin and PersonalResourceReskin.db and PersonalResourceReskin.db.profile
                return db and db.SoulsTrackerVeng_tickTexture or "Blizzard"
            end,
            set = function(_, val)
                local db = PersonalResourceReskin and PersonalResourceReskin.db and PersonalResourceReskin.db.profile
                if not db then return end
                db.SoulsTrackerVeng_tickTexture = val
                if _G.SoulsTrackerVeng_Update then _G.SoulsTrackerVeng_Update() end
            end,
        },
        enabled = {
            order = 1,
            type = "toggle",
            name = "Enable Souls Tracker",
            desc = "Show the segmented soul fragments bar for Vengeance Demon Hunter.",
            get = function() return get({"enabled"}) ~= false end,
            set = function(_, val)
                set({"enabled"}, val)
                SoulsTrackerVengFrame:SetShown(val)
                if val then
                    -- start updating again (it was stopped when turned off)
                    SoulsTrackerVengFrame:GetScript("OnEvent")(SoulsTrackerVengFrame, "PLAYER_ENTERING_WORLD")
                else
                    SoulsTrackerVengFrame:SetScript("OnUpdate", nil)
                end
            end,
        },
        bgColor = {
            order = 3,
            type = "color",
            name = "Background Color",
            hasAlpha = true,
            get = function()
                local c = get({"bgColor"}) or {0.08, 0.08, 0.08, 0.75}
                return c[1], c[2], c[3], c[4]
            end,
            set = function(_, r, g, b, a)
                set({"bgColor"}, {r, g, b, a})
                if _G.SoulsTrackerVeng_Update then _G.SoulsTrackerVeng_Update() end
            end,
        },
        segmentGradientStart = {
            order = 8,
            type = "color",
            name = "Segment Gradient Start",
            hasAlpha = true,
            get = function()
                local db = PersonalResourceReskin and PersonalResourceReskin.db and PersonalResourceReskin.db.profile
                local c = db and db.SoulsTrackerVeng_segmentGradientStart or {0.46, 0.98, 1.00, 1}
                return c[1], c[2], c[3], c[4]
            end,
            set = function(_, r, g, b, a)
                local db = PersonalResourceReskin and PersonalResourceReskin.db and PersonalResourceReskin.db.profile
                if not db then return end
                db.SoulsTrackerVeng_segmentGradientStart = {r, g, b, a}
                if _G.SoulsTrackerVeng_Update then _G.SoulsTrackerVeng_Update() end
            end,
        },
        segmentGradientEnd = {
            order = 9,
            type = "color",
            name = "Segment Gradient End",
            hasAlpha = true,
            get = function()
                local db = PersonalResourceReskin and PersonalResourceReskin.db and PersonalResourceReskin.db.profile
                local c = db and db.SoulsTrackerVeng_segmentGradientEnd or {0.00, 0.50, 1.00, 1}
                return c[1], c[2], c[3], c[4]
            end,
            set = function(_, r, g, b, a)
                local db = PersonalResourceReskin and PersonalResourceReskin.db and PersonalResourceReskin.db.profile
                if not db then return end
                db.SoulsTrackerVeng_segmentGradientEnd = {r, g, b, a}
                if _G.SoulsTrackerVeng_Update then _G.SoulsTrackerVeng_Update() end
            end,
        },
        hideWhenMounted = {
            order = 10,
            type = "toggle",
            name = "Hide When Mounted",
            desc = "Hide the soul fragments bar while mounted.",
            get = function()
                local db = PersonalResourceReskin and PersonalResourceReskin.db and PersonalResourceReskin.db.profile
                return db and db.SoulsTrackerVeng_hideWhenMounted or false
            end,
            set = function(_, val)
                local db = PersonalResourceReskin and PersonalResourceReskin.db and PersonalResourceReskin.db.profile
                if not db then return end
                db.SoulsTrackerVeng_hideWhenMounted = val
                if _G.SoulsTrackerVeng_Update then _G.SoulsTrackerVeng_Update() end
            end,
        },
        width = {
            order = 4,
            type = "range",
            name = "Bar Width",
            min = 60, max = 400, step = 0.001,
            get = function() return get({"width"}) or 120 end,
            set = function(_, val)
                set({"width"}, val)
                _G.SoulsTrackerVengFrame:SetWidth(val)
            end,
        },
        height = {
            order = 5,
            type = "range",
            name = "Bar Height",
            min = 8, max = 80, step = 0.001,
            get = function() return get({"height"}) or 24 end,
            set = function(_, val)
                set({"height"}, val)
                _G.SoulsTrackerVengFrame:SetHeight(val)
            end,
        },
        yOffset = {
            order = 6,
            type = "range",
            name = "Vertical Offset",
            desc = "Vertical position when not anchored.",
            min = -400, max = 400, step = 0.001,
            get = function() return get({"yOffset"}) or -200 end,
            set = function(_, val)
                set({"yOffset"}, val)
                -- Use saved x/y for consistent movement
                local db = PersonalResourceReskin and PersonalResourceReskin.db and PersonalResourceReskin.db.profile
                local x = db and (db.SoulsTrackerVeng_xOffset or 0) or 0
                db.SoulsTrackerVeng_yOffset = val
                _G.SoulsTrackerVengFrame:ClearAllPoints()
                _G.SoulsTrackerVengFrame:SetPoint("CENTER", UIParent, "CENTER", x, val)
            end,
            disabled = function() return get({"anchorToPRD"}) end,
        },
        anchorToPRD = {
            order = 6.1,
            type = "toggle",
            name = "Anchor to Personal Resource Display",
            desc = "Attach to PRD health or power bar.",
            get = function() return get({"anchorToPRD"}) end,
            set = function(_, val)
                set({"anchorToPRD"}, val)
            end,
        },
        anchorTarget = {
            order = 6.2,
            type = "select",
            name = "Anchor Target",
            desc = "Choose which PRD bar to anchor to.",
            values = { HEALTH = "Health Bar", POWER = "Power Bar" },
            get = function() return get({"anchorTarget"}) or "HEALTH" end,
            set = function(_, val)
                set({"anchorTarget"}, val)
            end,
            disabled = function() return not get({"anchorToPRD"}) end,
        },
        anchorPosition = {
            order = 6.3,
            type = "select",
            name = "Anchor Position",
            desc = "Place above or below the selected PRD bar.",
            values = { ABOVE = "Above", BELOW = "Below" },
            get = function() return get({"anchorPosition"}) or "BELOW" end,
            set = function(_, val)
                set({"anchorPosition"}, val)
            end,
            disabled = function() return not get({"anchorToPRD"}) end,
        },
        anchorOffset = {
            order = 6.4,
            type = "range",
            name = "Anchor Offset",
            desc = "Vertical offset from the PRD bar when anchored.",
            min = -100, max = 200, step = 1,
            get = function() return get({"anchorOffset"}) or 10 end,
            set = function(_, val)
                set({"anchorOffset"}, val)
            end,
            disabled = function() return not get({"anchorToPRD"}) end,
        },
        xOffset = {
            order = 7,
            type = "range",
            name = "Horizontal Offset",
            desc = "Horizontal position when not anchored.",
            min = -400, max = 400, step = 0.001,
            get = function() local db = PersonalResourceReskin and PersonalResourceReskin.db and PersonalResourceReskin.db.profile return db and (db.SoulsTrackerVeng_xOffset or 0) or 0 end,
            set = function(_, val)
                local db = PersonalResourceReskin and PersonalResourceReskin.db and PersonalResourceReskin.db.profile
                if not db then return end
                db.SoulsTrackerVeng_xOffset = val
                if _G.SoulsTrackerVeng_Update then _G.SoulsTrackerVeng_Update() end
            end,
            disabled = function() return get({"anchorToPRD"}) end,
        },
        link = {
            order = 1000,
            type = "input",
            name = "Original Addon (copy URL):",
            get = function() return "https://www.curseforge.com/wow/addons/enhanced-cooldown-manager" end,
            set = function() end,
            width = "full",
            dialogControl = "EditBox",
            desc = "Original by Argium."
        },
    },
}

_G.SoulsTrackerVengOptions = SoulsTrackerVengOptions

-- SoulsTrackerVeng.lua
-- Standalone Soul Fragments tracker for Vengeance Demon Hunter

local function GetPRDHealthBar()
    local prd = _G.PersonalResourceDisplayFrame
    if prd and prd.HealthBarsContainer and prd.HealthBarsContainer.healthBar then
        return prd.HealthBarsContainer.healthBar
    end
    return _G.PersonalResourceDisplayHealthBar
end

local function GetPRDPowerBar()
    local prd = _G.PersonalResourceDisplayFrame

    if prd and prd.PowerBar then
        return prd.PowerBar
    end
    return nil
end

local function GetPRDAnchorFrame()
    local db = PersonalResourceReskin and PersonalResourceReskin.db and PersonalResourceReskin.db.profile
    if not db or not db.SoulsTrackerVeng_anchorToPRD then return nil end
    local target = db.SoulsTrackerVeng_anchorTarget or "HEALTH"
    return (target == "POWER") and GetPRDPowerBar() or GetPRDHealthBar()
end


local SoulsTrackerVeng = CreateFrame("Frame", "SoulsTrackerVengFrame", UIParent)
SoulsTrackerVeng:SetSize(120, 24)
SoulsTrackerVeng:SetPoint("CENTER", UIParent, "CENTER", 0, -200)
SoulsTrackerVeng:SetFrameStrata("LOW")
SoulsTrackerVeng:Hide()


local DEFAULT_NUM_SOULS = 6
local SOUL_SPELL_ID = 247454 -- Soul Fragment spell
local SOUL_COLOR = {0.46, 0.98, 1.00, 1}
local SOUL_BG_COLOR = {0.08, 0.08, 0.08, 0.75}


bar = CreateFrame("StatusBar", nil, SoulsTrackerVeng)
bar:SetAllPoints(SoulsTrackerVeng)
bar:SetStatusBarColor(unpack(SOUL_COLOR))
bar:SetFrameStrata("LOW")
-- Background
local bg = bar:CreateTexture(nil, "BACKGROUND")
bg:SetAllPoints(bar)
bg:SetColorTexture(unpack(SOUL_BG_COLOR))
bar.bg = bg
-- Dynamic tick drawing
local ticks = {}
local function UpdateTicks(numSouls)
    for _, tick in ipairs(ticks) do tick:Hide() end
    local w, h = bar:GetWidth(), bar:GetHeight()
    local db = PersonalResourceReskin and PersonalResourceReskin.db and PersonalResourceReskin.db.profile
    local tickTextureName = db and db.SoulsTrackerVeng_tickTexture or "Blizzard"
    local tickTexture = LSM and LSM:Fetch("statusbar", tickTextureName) or "Interface\\TARGETINGFRAME\\UI-StatusBar"
    for i = 1, (numSouls or DEFAULT_NUM_SOULS) - 1 do
        if not ticks[i] then
            ticks[i] = bar:CreateTexture(nil, "OVERLAY")
        end
        ticks[i]:SetTexture(tickTexture)
        ticks[i]:SetVertexColor(0, 0, 0, 1)
        ticks[i]:SetSize(2, h)
        ticks[i]:SetPoint("LEFT", bar, "LEFT", i * (w / (numSouls or DEFAULT_NUM_SOULS)) - 1, 0)
        ticks[i]:Show()
    end
end
bar:SetScript("OnSizeChanged", function(self)
    local db = PersonalResourceReskin and PersonalResourceReskin.db and PersonalResourceReskin.db.profile
    local numSouls = (db and db.SoulsTrackerVeng_numSouls) or DEFAULT_NUM_SOULS
    UpdateTicks(numSouls)
end)
bar:GetScript("OnSizeChanged")(bar) -- Initial draw

local function GetSoulCount()
    local count = C_Spell.GetSpellCastCount and C_Spell.GetSpellCastCount(SOUL_SPELL_ID)
    return count
end


-- 12.2: the soul count is a hidden ("secret") number in combat and a status
-- bar refuses it from addon code. Then the bar is drawn as one piece per
-- soul, each shown or hidden by a game curve (the hidden number is never
-- read). If the game refuses that too, the number is shown as text.
local ShowSoulCount
local SoulDiag = { path = "none", err = {} }
local segs, segCurves = {}, {}
local function SegCurve(i)
    if segCurves[i] ~= nil then return segCurves[i] end
    local cv = false
    if C_CurveUtil and C_CurveUtil.CreateCurve and Enum and Enum.LuaCurveType then
        local ok, c = pcall(C_CurveUtil.CreateCurve)
        if ok and c then
            local ok2 = pcall(function()
                c:SetType(Enum.LuaCurveType.Step)
                c:AddPoint(0, 0)
                c:AddPoint(i - 0.5, 1)
            end)
            if ok2 then cv = c end
        end
    end
    segCurves[i] = cv
    return cv
end

local function HideSegs()
    for _, t in ipairs(segs) do t:Hide() end
end

local function CountText()
    if not bar.countText then
        bar.countText = bar:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        bar.countText:SetPoint("CENTER", bar, "CENTER", 0, 0)
    end
    return bar.countText
end

local function ShowBySegments(count, numSouls)
    local w = bar:GetWidth()
    if not w or w <= 0 then return false end
    local fill = bar:GetStatusBarTexture()
    local texPath = fill and fill.GetTexture and fill:GetTexture()
    local r, g, b, a = bar:GetStatusBarColor()
    for i = 1, numSouls do
        local cv = SegCurve(i)
        if not cv then return false end
        local t = segs[i]
        if not t then
            t = bar:CreateTexture(nil, "ARTWORK")
            segs[i] = t
        end
        if texPath then t:SetTexture(texPath) else t:SetColorTexture(1, 1, 1, 1) end
        t:SetVertexColor(r or 1, g or 1, b or 1, a or 1)
        t:ClearAllPoints()
        t:SetPoint("TOPLEFT", bar, "TOPLEFT", (i - 1) * w / numSouls, 0)
        t:SetSize(w / numSouls, bar:GetHeight())
        local ok, alpha = pcall(cv.Evaluate, cv, count)
        if not ok then SoulDiag.err.evaluate = tostring(alpha); return false end
        local ok2, e2 = pcall(t.SetAlpha, t, alpha)
        if not ok2 then SoulDiag.err.alpha = tostring(e2); return false end
        t:Show()
    end
    for i = numSouls + 1, #segs do segs[i]:Hide() end
    return true
end

ShowSoulCount = function(count, numSouls)
    SoulDiag.secret = issecretvalue and issecretvalue(count) or false
    SoulDiag.isnil = (count == nil)
    -- normal numbers: the status bar as before
    local ok, e = pcall(bar.SetValue, bar, count)
    if ok then
        SoulDiag.path = "status bar"
        HideSegs()
        if bar.countText then bar.countText:Hide() end
        return
    end
    SoulDiag.err.setvalue = tostring(e)
    bar:SetValue(0)
    if ShowBySegments(count, numSouls) then
        SoulDiag.path = "pieces (curve)"
        if bar.countText then bar.countText:Hide() end
        return
    end
    HideSegs()
    local fs = CountText()
    local ok3, e3 = pcall(fs.SetText, fs, count)
    if ok3 then fs:Show(); SoulDiag.path = "number text" else fs:Hide(); SoulDiag.path = "nothing"; SoulDiag.err.text = tostring(e3) end
end

-- 12.2: the game fills the bar itself. An aura container with one slot for the
-- Soul Fragments buff covers the bar; its stacks (= souls) drive a fill bar.
-- Made out of combat only (the game doesn't allow it in a fight); until then,
-- and on older clients, the bar is drawn as before.
local SOUL_AURA_ID = 203981
local soulBox, soulBoxLook
local function SoulLook(db, numSouls)
    local w = bar:GetWidth()
    if issecretvalue and issecretvalue(w) then w = 0 end
    w = math.floor((w or 0) + 0.5)
    local function C(c) return type(c) == "table" and table.concat({ c[1] or 1, c[2] or 1, c[3] or 1, c[4] or 1 }, ",") or "-" end
    return table.concat({ tostring(db and db.SoulsTrackerVeng_fillingTexture), C(db and db.SoulsTrackerVeng_segmentGradientStart),
        C(db and db.SoulsTrackerVeng_segmentGradientEnd), tostring(numSouls), tostring(w) }, "|")
end
local function SoulBox(db, numSouls)
    if (select(4, GetBuildInfo()) or 0) < 120200 or not C_AuraContainerUtil then return nil end
    local look = SoulLook(db, numSouls)
    if soulBox ~= nil and (soulBoxLook == look or InCombatLockdown()) then return soulBox end
    if InCombatLockdown() then return nil end
    -- new look or number of souls: the old one is locked by the game, make a fresh one
    if soulBox then pcall(soulBox.SetEnabled, soulBox, false); pcall(soulBox.Hide, soulBox) end
    soulBox, soulBoxLook = false, look
    if C_AddOns and C_AddOns.IsAddOnLoaded and not C_AddOns.IsAddOnLoaded("Blizzard_AuraContainer") then
        pcall(C_AddOns.LoadAddOn, "Blizzard_AuraContainer")
    end
    local ok, box = pcall(CreateFrame, "AuraContainer", nil, bar, "CustomAuraContainerTemplate")
    if not ok or not box or type(box.AddAuraSlot) ~= "function" then return false end
    box:SetAllPoints(bar)
    local fillOK = false
    local okSlot = pcall(box.AddAuraSlot, box, "souls", "HELPFUL", {
        candidateFilters = { includeSpellIDs = { [SOUL_AURA_ID] = true } },
        initializeFrame = function(button)
            pcall(button.SetMouseClickEnabled, button, false)
            pcall(button.SetMouseMotionEnabled, button, false)
            button:ClearAllPoints()
            button:SetAllPoints(box)
            local sb = CreateFrame("StatusBar", nil, button)
            sb:SetAllPoints(button)
            local texName = db and db.SoulsTrackerVeng_fillingTexture or "Blizzard"
            sb:SetStatusBarTexture(LSM and LSM:Fetch("statusbar", texName) or "Interface\\TARGETINGFRAME\\UI-StatusBar")
            sb:SetStatusBarColor(unpack(SOUL_COLOR))
            local g1, g2 = db and db.SoulsTrackerVeng_segmentGradientStart, db and db.SoulsTrackerVeng_segmentGradientEnd
            local tex = sb:GetStatusBarTexture()
            if g1 and g2 and tex and tex.SetGradient then
                tex:SetGradient("HORIZONTAL", CreateColor(g1[1], g1[2], g1[3], g1[4]), CreateColor(g2[1], g2[2], g2[3], g2[4]))
            end
            -- the dividers again, above the fill
            local w = bar:GetWidth()
            if issecretvalue and issecretvalue(w) then w = 0 end
            for i = 1, (w > 0 and numSouls or 1) - 1 do
                local t = sb:CreateTexture(nil, "OVERLAY")
                t:SetColorTexture(0, 0, 0, 1)
                t:SetPoint("TOP", sb, "TOPLEFT", i * w / numSouls, 0)
                t:SetPoint("BOTTOM", sb, "BOTTOMLEFT", i * w / numSouls, 0)
                t:SetWidth(2)
            end
            fillOK = pcall(button.SetApplicationBar, button, sb, { minApplications = 0, maxApplications = numSouls })
        end,
    })
    if not okSlot then pcall(box.Hide, box); return false end
    pcall(box.SetUnit, box, "player")
    pcall(box.SetEnabled, box, true)
    pcall(box.UpdateAllAuras, box)
    SoulDiag.fill = fillOK
    soulBox = box
    return box
end

SLASH_PRRSOULS1 = "/prrsouls"
SlashCmdList.PRRSOULS = function()
    local P = function(m) print("|cff66ccffPRR souls|r " .. m) end
    local raw = C_Spell.GetSpellCastCount and C_Spell.GetSpellCastCount(247454)
    local sec = issecretvalue and issecretvalue(raw)
    P(("combat %s | count %s | secret %s | drawn with: %s | frame shown %s"):format(tostring(InCombatLockdown()),
        sec and "hidden" or tostring(raw), tostring(sec), SoulDiag.path, tostring(SoulsTrackerVengFrame and SoulsTrackerVengFrame:IsShown())))
    local spec = GetSpecialization and GetSpecialization()
    P(("spec %s, bar %dx%d"):format(tostring(spec), math.floor(bar:GetWidth() + 0.5), math.floor(bar:GetHeight() + 0.5)))
    for k, v in pairs(SoulDiag.err) do P("failed " .. k .. ": " .. v) end
    -- is there a power type that also holds the souls? (power is a number the
    -- bar may use in combat). Shown out of combat, where numbers aren't hidden.
    if not InCombatLockdown() then
        local found = {}
        for i = 0, 30 do
            local okM, mx = pcall(UnitPowerMax, "player", i)
            local okV, v = pcall(UnitPower, "player", i)
            if okM and okV and type(mx) == "number" and mx > 0 and not (issecretvalue and (issecretvalue(mx) or issecretvalue(v))) then
                local name = "?"
                for k, n in pairs(Enum.PowerType or {}) do if n == i then name = k end end
                found[#found + 1] = ("%d %s = %s/%s"):format(i, name, tostring(v), tostring(mx))
            end
        end
        P("power types: " .. (#found > 0 and table.concat(found, ", ") or "none"))
    end
end

local function ApplySavedOptions()
    local db = PersonalResourceReskin and PersonalResourceReskin.db and PersonalResourceReskin.db.profile
    if not db then return end
    -- Filling texture
    local texName = db.SoulsTrackerVeng_fillingTexture or "Blizzard"
    local tex = LSM and LSM:Fetch("statusbar", texName) or "Interface\\TARGETINGFRAME\\UI-StatusBar"
    if bar and bar.SetStatusBarTexture then bar:SetStatusBarTexture(tex) end
    -- Color or gradient
    local gradStart = db.SoulsTrackerVeng_segmentGradientStart
    local gradEnd = db.SoulsTrackerVeng_segmentGradientEnd
    local useGradient = gradStart and gradEnd
    local barTexture = bar and bar.GetStatusBarTexture and bar:GetStatusBarTexture() or nil
    if useGradient and barTexture and barTexture.SetGradient then
        barTexture:SetGradient("HORIZONTAL",
            CreateColor(gradStart[1], gradStart[2], gradStart[3], gradStart[4]),
            CreateColor(gradEnd[1], gradEnd[2], gradEnd[3], gradEnd[4])
        )
    else
        local c = db.SoulsTrackerVeng_color or {0.46, 0.98, 1.00, 1}
        if bar and bar.SetStatusBarColor then bar:SetStatusBarColor(unpack(c)) end
        if barTexture and barTexture.SetGradient then
            -- Remove any previous gradient by setting a solid color
            barTexture:SetColorTexture(c[1], c[2], c[3], c[4])
        end
    end
    -- BG Color
    local bgc = db.SoulsTrackerVeng_bgColor or {0.08, 0.08, 0.08, 0.75}
    if bar and bar.bg then bar.bg:SetColorTexture(unpack(bgc)) end
    -- Size
    local w = db.SoulsTrackerVeng_width or 120
    local h = db.SoulsTrackerVeng_height or 24
    SoulsTrackerVeng:SetWidth(w)
    SoulsTrackerVeng:SetHeight(h)
    -- Position: anchor to PRD or use X/Y
    SoulsTrackerVeng:ClearAllPoints()
    local anchorFrame = GetPRDAnchorFrame()
    if anchorFrame then
        local pos = db.SoulsTrackerVeng_anchorPosition or "BELOW"
        local offset = db.SoulsTrackerVeng_anchorOffset or 10
        if pos == "ABOVE" then
            SoulsTrackerVeng:SetPoint("BOTTOM", anchorFrame, "TOP", 0, offset)
        else
            SoulsTrackerVeng:SetPoint("TOP", anchorFrame, "BOTTOM", 0, -offset)
        end
    else
        local x = db.SoulsTrackerVeng_xOffset or 0
        local y = db.SoulsTrackerVeng_yOffset or -200
        SoulsTrackerVeng:SetPoint("CENTER", UIParent, "CENTER", x, y)
    end
    -- Enable/disable
    local enabled = db.SoulsTrackerVeng_enabled ~= false
    SoulsTrackerVeng:SetShown(enabled)
end

ApplySavedOptions() -- Apply initial textures

local prdHooked = false

local function HookPRDAnchor()
    local anchorFrame = GetPRDAnchorFrame()
    if not anchorFrame or prdHooked then return end
    
    local function OnPRDChange()
        ApplySavedOptions()
    end
    
    anchorFrame:HookScript("OnSizeChanged", OnPRDChange)
    if anchorFrame.SetPoint then
        hooksecurefunc(anchorFrame, "SetPoint", OnPRDChange)
    end
    if anchorFrame.SetScale then
        hooksecurefunc(anchorFrame, "SetScale", OnPRDChange)
    end
    
    prdHooked = true
end


local lastUpdate = 0
local updateFrequency = 0.066 -- ~15 FPS, configurable if desired

local function UpdateSouls()
    ApplySavedOptions()
    local db = PersonalResourceReskin and PersonalResourceReskin.db and PersonalResourceReskin.db.profile
    -- turned off in the options: stay hidden (this used to Show() it again
    -- on the next update, so unticking "Enable Souls Tracker" did nothing)
    if db and db.SoulsTrackerVeng_enabled == false then
        SoulsTrackerVeng:Hide()
        return
    end
    
    -- Hook to PRD if anchored
    if db and db.SoulsTrackerVeng_anchorToPRD and not prdHooked then
        HookPRDAnchor()
    end
    
    local hideWhenMounted = db and db.SoulsTrackerVeng_hideWhenMounted
    if hideWhenMounted and IsMounted() then
        SoulsTrackerVeng:Hide()
        return
    end
    local numSouls = (db and db.SoulsTrackerVeng_numSouls) or DEFAULT_NUM_SOULS
    bar:SetMinMaxValues(0, numSouls)
    if SoulBox(db, numSouls) then
        -- the game fills the bar; ours is only the background under it
        SoulDiag.path = "the game (Soul Fragments buff)"
        bar:SetValue(0)
        HideSegs()
        if bar.countText then bar.countText:Hide() end
    else
        ShowSoulCount(GetSoulCount() or 0, numSouls)
    end
    UpdateTicks(numSouls)
    SoulsTrackerVeng:Show()
end

local function OnUpdateThrottled(self, elapsed)
    lastUpdate = lastUpdate + elapsed
    if lastUpdate >= updateFrequency then
        UpdateSouls()
        lastUpdate = 0
    end
end

SoulsTrackerVeng:RegisterEvent("PLAYER_ENTERING_WORLD")
SoulsTrackerVeng:RegisterEvent("UNIT_POWER_UPDATE")
SoulsTrackerVeng:RegisterEvent("PLAYER_SPECIALIZATION_CHANGED")
SoulsTrackerVeng:RegisterEvent("UNIT_DISPLAYPOWER")
SoulsTrackerVeng:RegisterEvent("UNIT_MAXPOWER")
SoulsTrackerVeng:RegisterEvent("PLAYER_TALENT_UPDATE")
SoulsTrackerVeng:RegisterEvent("PLAYER_REGEN_ENABLED")
SoulsTrackerVeng:RegisterEvent("PLAYER_REGEN_DISABLED")
SoulsTrackerVeng:RegisterEvent("RUNE_POWER_UPDATE")
SoulsTrackerVeng:RegisterEvent("RUNE_TYPE_UPDATE")
SoulsTrackerVeng:RegisterEvent("UNIT_AURA")
SoulsTrackerVeng:SetScript("OnEvent", function(self, event, ...)
    local function IsVengeanceDH()
        local _, class = UnitClass("player")
        if class ~= "DEMONHUNTER" then return false end
        local spec = GetSpecialization()
        return spec == 2 -- 2 = Vengeance
    end

    if not IsVengeanceDH() then
        SoulsTrackerVeng:Hide()
        SoulsTrackerVeng:SetScript("OnUpdate", nil)
        -- Keep PLAYER_SPECIALIZATION_CHANGED registered so we can detect swapping back to Vengeance
        return
    end
    local db = PersonalResourceReskin and PersonalResourceReskin.db and PersonalResourceReskin.db.profile
    if db and db.SoulsTrackerVeng_enabled == false then
        SoulsTrackerVeng:Hide()
        SoulsTrackerVeng:SetScript("OnUpdate", nil)
        return
    end
    local hideWhenMounted = db and db.SoulsTrackerVeng_hideWhenMounted
    if hideWhenMounted and IsMounted() then
        SoulsTrackerVeng:Hide()
        SoulsTrackerVeng:SetScript("OnUpdate", nil)
        return
    end
    if event == "PLAYER_ENTERING_WORLD" or event == "PLAYER_SPECIALIZATION_CHANGED" then
        ApplySavedOptions()
        UpdateSouls()
        SoulsTrackerVeng:SetScript("OnUpdate", OnUpdateThrottled)
    elseif event == "UNIT_POWER_UPDATE" then
        local unit, powerType = ...
        if unit == "player" then
            UpdateSouls()
        end
    elseif event == "UNIT_AURA" then
        local unit = ...
        if unit == "player" then
            OnUpdateThrottled(self, updateFrequency) -- force a throttled update
        end
    elseif event == "RUNE_POWER_UPDATE" or event == "RUNE_TYPE_UPDATE" then
        UpdateSouls()
    else
        UpdateSouls()
    end
end)

-- Only show for Vengeance Demon Hunter
local function ShouldShowSoulsBar()
    local _, class = UnitClass("player")
    if class ~= "DEMONHUNTER" then return false end
    local spec = GetSpecialization()
    return spec == 2 -- 2 = Vengeance
end

hooksecurefunc(SoulsTrackerVeng, "Show", function(self)
    if not ShouldShowSoulsBar() then self:Hide() end
end)

-- Expose for manual update/testing
_G.SoulsTrackerVeng_Update = UpdateSouls
