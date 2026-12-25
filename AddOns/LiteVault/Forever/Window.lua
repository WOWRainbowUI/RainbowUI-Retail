-- Forever/Window.lua - Fits Retail's window (UI.lua) and character cards
-- (List.lua) to WoW Forever. Loaded before both, which call these functions.
local addonName, lv = ...
local L = lv.L

-- Retail's check button template is not used by any Forever addon we know of.
function lv.CreateForeverCheckButton(parent)
    local check = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")
    check:SetSize(24, 24)
    check.Text = check:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    check.Text:SetPoint("LEFT", check, "RIGHT", 4, 0)
    return check
end

-- ============================================================
-- TABS
-- UI.lua calls this while it builds the window. Retail's Achievements.lua builds its
-- tab, which shows Legacy here, and switches the tabs.
-- ============================================================

local InitRetailTabs = lv.InitAchievementsUI

function lv.InitAchievementsUI(env)
    InitRetailTabs(env)
    local SetRetailView = lv.SetMainView
    function lv.SetMainView(view)
        if view ~= "dashboard" then lv.CloseAuxPanels(view) end
        SetRetailView(view)
        if lv.GetMainView() == "dashboard" then
            lv.ShowCalendarMonth()
            lv.UpdateUI()
        end
    end
end

-- ============================================================
-- CHARACTER CARDS
-- ============================================================

local function FactionName(faction)
    if faction == "Alliance" then return FACTION_ALLIANCE or faction end
    if faction == "Horde" then return FACTION_HORDE or faction end
    return faction
end

local function ProfessionIcon(profession)
    return string.format("|T%s:16:16:0:0:64:64:5:59:5:59|t", tostring(profession.icon or 134400))
end

local function ShowProfessionTooltip(self)
    GameTooltip:SetOwner(self, "ANCHOR_TOP")
    GameTooltip:SetText(L["TOOLTIP_PROFS_TITLE"], 1, 0.82, 0)
    for _, profession in ipairs(self.professions or {}) do
        GameTooltip:AddDoubleLine(ProfessionIcon(profession) .. " " .. profession.name,
            string.format("%d/%d", profession.skillLevel or 0, profession.maxSkillLevel or 0), 1, 1, 1, 1, 1, 1)
        for _, craft in ipairs(profession.skillLineID and lv.GetCraftCooldowns(self.data, profession.skillLineID) or {}) do
            local ready = craft.left <= 0
            GameTooltip:AddDoubleLine("      " .. craft.name, lv.CooldownText(craft.left), 0.7, 0.7, 0.7,
                ready and 0.3 or 0.85, ready and 0.75 or 0.7, ready and 0.55 or 0.36)
        end
    end
    GameTooltip:Show()
end

-- Forever's own minimap mail icon in place of Retail's. The art is stored with the
-- "-c60" ending; Blizzard's minimap asks for it without.
local function SetMailIcon(icon)
    for _, atlas in ipairs({ "ui-hud-minimap-mail-icon", "ui-hud-minimap-mail-icon-c60" }) do
        if C_Texture and C_Texture.GetAtlasInfo(atlas) then
            icon:SetSize(20, 15)
            icon:SetAtlas(atlas, false, nil, true)
            return
        end
    end
end

-- Called at the end of Retail's card styling: level (and its progress) in place of the Mythic+
-- score, every profession with its skill, and no vault, keystone or upgrades.
function lv.StyleForeverCard(r, data, classColor)
    if not r.foreverReady then
        r.foreverReady = true
        r.professionFrame:SetScript("OnEnter", ShowProfessionTooltip)
        lv.SetUpHearthstoneButton(r.currencyBtn) -- in place of the Currency window
        SetMailIcon(r.mailIndicator.icon)
        r.raidBtn:HookScript("OnEnter", function() lv.AddRaidLockoutLines(r.charName) end)
    end
    for _, region in ipairs({ r.vaultBox, r.modernVault, r.modernKeyPill, r.upgradeFrame, r.prof1Badge, r.prof2Badge }) do
        region:Hide()
    end

    r.nameText:SetText(string.format("|c%s%s|r", classColor:GenerateHexColor(), lv.GetCharacterName(r.charName)))
    r.nameText:SetWidth(0)
    r.nameText:SetWidth(math.min(math.ceil(r.nameText:GetStringWidth()) + 2, 270))
    local identity = {}
    for _, part in ipairs({ data.race or "", data.className or "", FactionName(data.faction) or "" }) do
        if part ~= "" then identity[#identity + 1] = part end
    end
    r.identityText:SetText(table.concat(identity, lv.TextSeparator()))

    r.modernMplusLabel:SetText(lv.ModernLabel(LEVEL))
    r.modernMplusValue:SetText(tostring(data.level or ""))
    r.modernMplusValue:SetTextColor(1, 1, 1)
    r.modernIlvlValue:SetText("|cffffffff" .. (data.ilvl or "--") .. "|r") -- Retail's colors fit Retail's item levels

    local professions = {}
    for i, profession in ipairs(data.professions or {}) do
        professions[i] = ProfessionIcon(profession) .. " " .. (profession.skillLevel or 0)
    end
    r.professionFrame.professions, r.professionFrame.data = data.professions, data
    r.prof1Text:SetText(#professions > 0 and table.concat(professions, "   ") or L["LABEL_NO_PROFESSIONS"])
    r.prof1Text:SetWidth(0)
    r.prof1Text:ClearAllPoints()
    r.prof1Text:SetPoint("CENTER", r.professionFrame, "CENTER", 0, 0)
    r.prof1Text:Show()
    r.professionFrame:SetWidth(math.ceil(r.prof1Text:GetStringWidth()) + 28)
    lv.StyleRestedXP(r, data)
end

-- ============================================================
-- TOTALS
-- Alliance and Horde characters cannot send each other gold on Forever, so the
-- Total Gold tooltip also shows each side.
-- ============================================================

function lv.AddFactionGoldLines(formatMoney)
    local byFaction = {}
    for _, charKey in ipairs(LiteVaultOrder) do
        local data = LiteVaultDB[charKey]
        if type(data) == "table" and data.faction and not data.isIgnored then
            byFaction[data.faction] = (byFaction[data.faction] or 0) + (data.gold or 0)
        end
    end
    for _, faction in ipairs({ "Alliance", "Horde" }) do
        if byFaction[faction] then
            GameTooltip:AddDoubleLine(FactionName(faction), formatMoney(byFaction[faction]), 1, 1, 1, 1, 1, 1)
        end
    end
end
