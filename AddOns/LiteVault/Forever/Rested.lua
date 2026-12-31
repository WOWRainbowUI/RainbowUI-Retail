-- Forever/Rested.lua - level progress and rested XP on the character cards.
-- The client only knows the logged-in character's, so the others' rested XP is
-- estimated from their last snapshot. The rates are those the ToonLedger addon
-- uses, which its measurements at login confirm:
--   * 5% of the level every 8 hours in an inn or city, up to 150% of the level;
--   * each rank of the Well Rested talent adds 4% to both;
--   * nothing more after 7 days logged out.
-- A quarter of the rate elsewhere is what players report.
local addonName, lv = ...

local CAP, RATE_PER_SECOND = 1.5, 0.05 / (8 * 3600) -- in levels
local AWAY_RATE, RANK_BONUS = 0.25, 0.04
local MAX_OFFLINE = 7 * 86400
local WELL_RESTED_TREE, WELL_RESTED_NODE = 1188, 110301 -- in the Legacy talent tree

local TEXTS = {
    enUS = { "XP", "Rested", "Estimated since this character logged out.", "Fully rested in about %s", "Fully rested", "Logged out away from an inn or city: rested XP builds slower.", "Rested XP stops building after 7 days logged out.", "Character Fully Rested" },
    deDE = { "EP", "Ausgeruht", "Geschätzt seit dem Ausloggen dieses Charakters.", "Voll ausgeruht in etwa %s", "Voll ausgeruht", "Außerhalb von Gasthaus oder Stadt ausgeloggt: Ausgeruht-EP steigen langsamer.", "Nach 7 Tagen im ausgeloggten Zustand steigen die Ausgeruht-EP nicht weiter.", "Charakter voll ausgeruht" },
    frFR = { "XP", "Repos", "Estimé depuis la déconnexion de ce personnage.", "Entièrement reposé dans environ %s", "Entièrement reposé", "Déconnecté hors d'une auberge ou d'une ville : l'XP de repos augmente plus lentement.", "L'XP de repos n'augmente plus après 7 jours de déconnexion.", "Personnage entièrement reposé" },
    esES = { "EXP", "Descanso", "Estimado desde que este personaje se desconectó.", "Descansado por completo en unos %s", "Descansado por completo", "Desconectado fuera de una posada o ciudad: la experiencia de descanso aumenta más despacio.", "La experiencia de descanso deja de aumentar tras 7 días desconectado.", "Personaje descansado por completo" },
    ptBR = { "EXP", "Descanso", "Estimado desde que este personagem saiu do jogo.", "Totalmente descansado em cerca de %s", "Totalmente descansado", "Saiu fora de uma estalagem ou cidade: a EXP de descanso aumenta mais devagar.", "A EXP de descanso para de aumentar após 7 dias fora do jogo.", "Personagem totalmente descansado" },
    ruRU = { "Опыт", "Отдых", "Оценка с момента выхода персонажа из игры.", "Полный отдых примерно через %s", "Полный отдых", "Выход вне таверны или города: бонус отдыха копится медленнее.", "Бонус отдыха перестаёт копиться через 7 дней после выхода.", "Персонаж полностью отдохнул" },
    zhCN = { "经验", "休息", "根据该角色下线后的时间估算。", "约%s后休息奖励达到上限", "休息奖励已达上限", "未在旅店或城市下线：休息奖励累积较慢。", "下线7天后休息奖励不再累积。", "角色休息奖励已达上限" },
    zhTW = { "經驗", "休息", "根據該角色下線後的時間估算。", "約%s後休息獎勵達到上限", "休息獎勵已達上限", "未在旅店或城市下線：休息獎勵累積較慢。", "下線7天後休息獎勵不再累積。", "角色休息獎勵已達上限" },
    koKR = { "경험치", "휴식", "이 캐릭터가 접속을 종료한 이후의 추정치입니다.", "약 %s 후 휴식 경험치 최대", "휴식 경험치 최대", "여관이나 도시 밖에서 접속 종료: 휴식 경험치가 더 느리게 쌓입니다.", "접속 종료 후 7일이 지나면 휴식 경험치가 더 이상 쌓이지 않습니다.", "캐릭터 휴식 경험치 최대" },
}
for locale, data in pairs(lv.LocaleData or {}) do
    local texts = TEXTS[locale] or TEXTS.enUS
    data.LABEL_XP, data.LABEL_RESTED, data.TEXT_RESTED_ESTIMATE, data.TEXT_RESTED_FULL_IN, data.TEXT_RESTED_FULL,
        data.TEXT_RESTED_AWAY, data.TEXT_RESTED_STOPS, data.TEXT_CHARACTER_FULLY_RESTED = unpack(texts)
end
if lv.ReloadLocales then lv.ReloadLocales() end
local L = lv.L

local function MaxLevel()
    return GetMaxPlayerLevel and GetMaxPlayerLevel() or MAX_PLAYER_LEVEL or 60
end

-- ============================================================
-- THE LOGGED-IN CHARACTER
-- ============================================================

-- Rank of the Well Rested talent, or nil when the client cannot tell.
local function ReadWellRestedRank()
    if not (C_Traits and C_Traits.GetConfigIDByTreeID and C_Traits.GetNodeInfo) then return nil end
    local ok, configID = pcall(C_Traits.GetConfigIDByTreeID, WELL_RESTED_TREE)
    if not ok or type(configID) ~= "number" or configID == 0 then return nil end
    local read, node = pcall(C_Traits.GetNodeInfo, configID, WELL_RESTED_NODE)
    if not read or type(node) ~= "table" or node.ID ~= WELL_RESTED_NODE then return nil end
    return math.min(5, math.max(node.ranksPurchased or 0, node.currentRank or 0, node.activeRank or 0))
end

-- Forever/Core.lua calls this with each refresh and at logout. While the client is
-- loading or closing it reports zeros; the saved values then stay.
function lv.SaveRestedXP(db)
    local level = UnitLevel("player") or 0
    if level >= MaxLevel() then
        db.xp = nil
        return
    end
    local xp, needed, rested = UnitXP("player"), UnitXPMax("player"), GetXPExhaustion() or 0
    if issecretvalue and (issecretvalue(xp) or issecretvalue(needed) or issecretvalue(rested)) then return end
    if level <= 0 or not needed or needed <= 0 then return end
    db.xp = {
        xp = xp or 0, needed = needed, rested = rested,
        resting = IsResting() and true or false,
        rank = ReadWellRestedRank() or db.xp and db.xp.rank or 0,
        at = time(),
    }
end

-- ============================================================
-- ESTIMATE
-- ============================================================

-- Rested XP as part of a level (1.5 = 150%), the seconds until it is full (nil if
-- it will not fill up), and whether the 7 days are over.
function lv.GetRestedXP(charKey, saved)
    local rested = saved.rested / saved.needed
    local bonus = 1 + (saved.rank or 0) * RANK_BONUS
    local cap = CAP * bonus
    if charKey == lv.PLAYER_KEY then return rested, rested >= cap - 0.0005 and 0 or nil, false end
    local rate = RATE_PER_SECOND * bonus * (saved.resting and 1 or AWAY_RATE)
    local offline = math.min(MAX_OFFLINE, math.max(0, time() - saved.at))
    rested = math.max(rested, math.min(cap, rested + offline * rate))
    local untilFull = rested >= cap - 0.0005 and 0 or (cap - rested) / rate
    local stopped = untilFull > 0 and offline >= MAX_OFFLINE
    if untilFull > MAX_OFFLINE - offline then untilFull = nil end
    return rested, untilFull, stopped
end

-- ============================================================
-- THE CARD
-- ============================================================

local BAR_WIDTH = 262

local function ShowTooltip(self)
    local saved = self.saved
    local rested, untilFull, stopped = lv.GetRestedXP(self.charKey, saved)
    GameTooltip:SetOwner(self, "ANCHOR_TOP")
    GameTooltip:SetText(L["LABEL_RESTED"], 1, 0.82, 0)
    GameTooltip:AddDoubleLine(L["LABEL_XP"], BreakUpLargeNumbers(saved.xp) .. " / " .. BreakUpLargeNumbers(saved.needed), 1, 1, 1, 1, 1, 1)
    GameTooltip:AddDoubleLine(L["LABEL_RESTED"], BreakUpLargeNumbers(math.floor(rested * saved.needed + 0.5)), 1, 1, 1, 0.35, 0.62, 1)
    if untilFull == 0 then
        GameTooltip:AddLine(L["TEXT_RESTED_FULL"], 0.35, 0.62, 1)
    elseif self.charKey ~= lv.PLAYER_KEY then
        if untilFull then GameTooltip:AddLine(string.format(L["TEXT_RESTED_FULL_IN"], SecondsToTime(untilFull, true)), 1, 1, 1) end
        if not saved.resting then GameTooltip:AddLine(L["TEXT_RESTED_AWAY"], 1, 0.6, 0.2, true) end
        if stopped then GameTooltip:AddLine(L["TEXT_RESTED_STOPS"], 1, 0.6, 0.2, true) end
    end
    if self.charKey ~= lv.PLAYER_KEY then GameTooltip:AddLine(L["TEXT_RESTED_ESTIMATE"], 0.6, 0.6, 0.6, true) end
    GameTooltip:Show()
end

local function CreateBar(r)
    local bar = CreateFrame("Frame", nil, r.dataBox)
    bar:SetSize(BAR_WIDTH, 28)
    bar:SetPoint("TOPRIGHT", r.dataBox, "TOPRIGHT", 0, 0)
    -- Shows a tooltip, but clicks still reach the card.
    bar:SetMouseMotionEnabled(true)
    bar:SetMouseClickEnabled(false)
    bar:SetScript("OnEnter", ShowTooltip)
    bar:SetScript("OnLeave", function() GameTooltip:Hide() end)
    local function Text(point)
        local text = bar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        text:SetFont(lv.LocaleFont(STANDARD_TEXT_FONT), 10, "")
        text:SetPoint(point, bar, point, 0, 0)
        return text
    end
    bar.xpText, bar.restedText = Text("TOPLEFT"), Text("TOPRIGHT")
    local function Strip(layer)
        local strip = bar:CreateTexture(nil, layer)
        strip:SetHeight(6)
        strip:SetPoint("TOPLEFT", bar, "TOPLEFT", 0, -18)
        return strip
    end
    bar.track, bar.restedFill, bar.xpFill = Strip("BACKGROUND"), Strip("BORDER"), Strip("ARTWORK")
    bar.track:SetWidth(BAR_WIDTH)
    bar.restedFill:SetColorTexture(0.35, 0.62, 1, 0.55)
    bar.xpFill:SetColorTexture(0.6, 0.36, 0.94, 1)
    -- The quest giver's "!" beside the rested text, for another character that is fully rested.
    local icon = CreateFrame("Frame", nil, bar)
    icon:SetSize(16, 16)
    icon:SetPoint("RIGHT", bar.restedText, "LEFT", -3, 0)
    icon.art = icon:CreateTexture(nil, "OVERLAY")
    icon.art:SetAllPoints()
    icon.art:SetTexture("Interface\\GossipFrame\\AvailableQuestIcon")
    icon:SetMouseMotionEnabled(true)
    icon:SetMouseClickEnabled(false)
    icon:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:SetText(L["TEXT_CHARACTER_FULLY_RESTED"], 1, 0.82, 0)
        GameTooltip:Show()
    end)
    icon:SetScript("OnLeave", function() GameTooltip:Hide() end)
    bar.fullIcon = icon
    return bar
end

-- Forever/Window.lua calls this while it styles a card.
function lv.StyleRestedXP(r, data)
    local saved = data.xp
    if not saved or (data.level or 0) >= MaxLevel() then
        if r.restedBar then r.restedBar:Hide() end
        return
    end
    r.restedBar = r.restedBar or CreateBar(r)
    local bar, t = r.restedBar, lv.GetTheme()
    bar.saved, bar.charKey = saved, r.charName
    local progress = math.min(1, saved.xp / saved.needed)
    local rested, untilFull = lv.GetRestedXP(r.charName, saved)
    bar.fullIcon:SetShown(untilFull == 0 and r.charName ~= lv.PLAYER_KEY)
    bar.xpText:SetText(string.format("%s %d%%", lv.ModernLabel(L["LABEL_XP"]), math.floor(progress * 100)))
    bar.xpText:SetTextColor(unpack(t.textMuted))
    bar.restedText:SetText(string.format("%s %d%%", lv.ModernLabel(L["LABEL_RESTED"]), math.floor(rested * 100 + 0.5)))
    if rested > 0 then bar.restedText:SetTextColor(0.35, 0.62, 1) else bar.restedText:SetTextColor(unpack(t.textMuted)) end
    bar.track:SetColorTexture(unpack(t.modernInset or t.backgroundSolid))
    bar.xpFill:SetWidth(math.max(1, BAR_WIDTH * progress))
    bar.xpFill:SetShown(progress > 0)
    -- The rested part starts at the current XP and ends at the level's end at most.
    local reach = math.min(1, progress + rested)
    bar.restedFill:SetWidth(math.max(1, BAR_WIDTH * reach))
    bar.restedFill:SetShown(rested > 0)
    bar:Show()
end
