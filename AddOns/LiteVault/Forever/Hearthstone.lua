-- Forever/Hearthstone.lua - where each character's hearthstone goes and when it is
-- ready. Retail's teleport panel (Teleports.lua) lists the characters, and the card
-- button that opens Retail's Currency window opens it.
local addonName, lv = ...

local HEARTHSTONE = 6948
local MAX_ROWS = 14 -- the mouse wheel reaches the rest

-- The first two replace the texts of Retail's panel.
local TEXTS = {
    enUS = { "Hearthstones", "Use", "Hearthstone", "Log in on this character to see its hearthstone.", "Click to compare all characters." },
    deDE = { "Ruhesteine", "Benutzen", "Ruhestein", "Logge dich mit diesem Charakter ein, um seinen Ruhestein zu sehen.", "Klicken, um alle Charaktere zu vergleichen." },
    frFR = { "Pierres de foyer", "Utiliser", "Pierre de foyer", "Connectez-vous avec ce personnage pour voir sa pierre de foyer.", "Cliquez pour comparer tous les personnages." },
    esES = { "Piedras de hogar", "Usar", "Piedra de hogar", "Entra con este personaje para ver su piedra de hogar.", "Haz clic para comparar todos los personajes." },
    ptBR = { "Pedras de Regresso", "Usar", "Pedra de Regresso", "Entre com este personagem para ver a pedra de regresso dele.", "Clique para comparar todos os personagens." },
    ruRU = { "Камни возвращения", "Исп.", "Камень возвращения", "Войдите за этого персонажа, чтобы увидеть его камень возвращения.", "Щелкните, чтобы сравнить всех персонажей." },
    zhCN = { "炉石", "使用", "炉石", "登录该角色后即可查看其炉石。", "点击比较所有角色。" },
    zhTW = { "爐石", "使用", "爐石", "登入該角色後即可查看其爐石。", "點擊比較所有角色。" },
    koKR = { "귀환석", "사용", "귀환석", "이 캐릭터로 접속하면 귀환석 정보가 표시됩니다.", "클릭하면 모든 캐릭터를 비교합니다." },
}
for locale, data in pairs(lv.LocaleData or {}) do
    data.TELEPORT_PANEL_TITLE, data.TELEPORT_CAST_BTN, data.LABEL_HEARTHSTONE, data.TEXT_HEARTHSTONE_LOGIN,
        data.TOOLTIP_HEARTHSTONE_CLICK = unpack(TEXTS[locale] or TEXTS.enUS)
end
if lv.ReloadLocales then lv.ReloadLocales() end
local L = lv.L

-- ============================================================
-- THE LOGGED-IN CHARACTER
-- ============================================================

-- Forever/Core.lua calls this with each refresh. While the client is still loading it
-- names no place; the saved one then stays.
function lv.SaveHearthstone(db)
    local location = GetBindLocation and GetBindLocation()
    if issecretvalue and issecretvalue(location) then location = nil end
    if type(location) ~= "string" or location == "" then return end
    db.hearth = db.hearth or {}
    db.hearth.location = location
    local left = lv.GetItemTimeLeft(HEARTHSTONE)
    if left > 0 then db.hearth.readyAt = math.floor(time() + left) end
end

local function SecondsLeft(data)
    return math.max(0, (data.hearth.readyAt or 0) - time())
end

local queued = false
local events = CreateFrame("Frame")
for _, event in ipairs({ "PLAYER_ENTERING_WORLD", "HEARTHSTONE_BOUND", "BAG_UPDATE_COOLDOWN" }) do
    pcall(events.RegisterEvent, events, event)
end
events:SetScript("OnEvent", function()
    if queued then return end
    queued = true
    C_Timer.After(1, function()
        queued = false
        local db = lv.PLAYER_KEY and LiteVaultDB[lv.PLAYER_KEY]
        if type(db) == "table" then lv.SaveHearthstone(db) end
        lv.UpdateTeleportPanel()
    end)
end)

-- ============================================================
-- THE CARD BUTTON
-- ============================================================

local function ShowTooltip(self)
    local data = LiteVaultDB[self:GetParent().charName]
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:SetText(L["LABEL_HEARTHSTONE"], 1, 0.82, 0)
    if data and data.hearth then
        local left = SecondsLeft(data)
        GameTooltip:AddLine(data.hearth.location, 1, 1, 1)
        if left > 0 then
            GameTooltip:AddLine(lv.CooldownText(left), 0.85, 0.7, 0.36)
        else
            GameTooltip:AddLine(lv.CooldownText(0), 0.31, 0.753, 0.553)
        end
    else
        GameTooltip:AddLine(L["TEXT_HEARTHSTONE_LOGIN"], 0.7, 0.7, 0.7, true)
    end
    GameTooltip:AddLine(L["TOOLTIP_HEARTHSTONE_CLICK"], 0.6, 0.8, 1)
    GameTooltip:Show()
end

-- Forever/Window.lua calls this once for each card.
function lv.SetUpHearthstoneButton(button)
    button:SetScript("OnEnter", ShowTooltip)
    button:SetScript("OnLeave", function() GameTooltip:Hide() end)
    button:SetScript("OnClick", function() lv.ToggleTeleportPanel() end)
end

-- ============================================================
-- THE PANEL
-- ============================================================

local offset = 0

local function Characters()
    local list = { lv.PLAYER_KEY }
    for _, charKey in ipairs(LiteVaultOrder) do
        local data = LiteVaultDB[charKey]
        if charKey ~= lv.PLAYER_KEY and type(data) == "table" and not data.isIgnored then list[#list + 1] = charKey end
    end
    return list
end

local function PrepareRow(row)
    if row.locationText then return end
    local function Column(x, width)
        local text = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        text:SetPoint("LEFT", x, 0)
        text:SetWidth(width)
        text:SetJustifyH("LEFT")
        text:SetWordWrap(false)
        lv.ApplyLocaleFont(text, 11)
        return text
    end
    row.nameText:SetWordWrap(false)
    row.locationText, row.statusText = Column(176, 160), Column(344, 86)
end

local function PreparePanel(panel)
    if panel.hearthReady then return end
    panel.hearthReady = true
    panel:EnableMouseWheel(true)
    panel:SetScript("OnMouseWheel", function(_, delta)
        offset = offset - delta
        lv.UpdateTeleportPanel()
    end)
    local elapsed = 0
    panel:HookScript("OnUpdate", function(_, seconds)
        elapsed = elapsed + seconds
        if elapsed < 10 then return end
        elapsed = 0
        lv.UpdateTeleportPanel()
    end)
end

-- Teleports.lua calls this in place of its dungeon list. The first row is always the
-- logged-in character's: it alone has the button that uses the hearthstone.
function lv.UpdateHearthstonePanel(panel, GetRow, rows)
    PreparePanel(panel)
    local theme, list = lv.GetTheme(), Characters()
    local count = math.min(MAX_ROWS, #list)
    offset = math.max(0, math.min(offset, #list - count))
    for i = 1, count do
        local charKey = list[i == 1 and 1 or i + offset]
        local data, row = LiteVaultDB[charKey] or {}, GetRow(i)
        PrepareRow(row)
        local color = data.class and C_ClassColor.GetClassColor(data.class)
        local name = lv.GetCharacterName(charKey)
        row.nameText:SetText(color and color:WrapTextInColorCode(name) or name)
        local left = data.hearth and SecondsLeft(data)
        row.locationText:SetText(data.hearth and data.hearth.location or L["LABEL_UNKNOWN"])
        row.locationText:SetTextColor(unpack(data.hearth and theme.textPrimary or theme.textMuted))
        row.statusText:SetText(left and lv.CooldownText(left) or "")
        if left and left > 0 then row.statusText:SetTextColor(0.85, 0.7, 0.36) else row.statusText:SetTextColor(0.31, 0.753, 0.553) end
        row:Show()
    end
    for i = count + 1, #rows do rows[i]:Hide() end
    -- The button makes the panel one the client protects in combat.
    if not InCombatLockdown() then
        panel:SetHeight(52 + count * 34)
        local mine = LiteVaultDB[lv.PLAYER_KEY]
        local usable = mine and mine.hearth and SecondsLeft(mine) <= 0 and (C_Item.GetItemCount(HEARTHSTONE) or 0) > 0 or false
        rows[1].castBtn:SetEnabled(usable)
        rows[1].castBtn:SetAlpha(usable and 1 or 0.4)
        rows[1].castBtnSkin:SetAlpha(usable and 1 or 0.4)
    end
end
