-- Forever/Professions.lua - fits Retail's profession window (Professions.lua,
-- loaded before this) to WoW Forever: skill and rank in place of knowledge and
-- concentration, crafting cooldowns, and no Weekly or Treasures tabs.
-- Forever/Core.lua saves the professions.
local addonName, lv = ...

local TEXTS = {
    enUS = { "Cooldowns", "Ready" }, deDE = { "Abklingzeiten", "Bereit" }, frFR = { "Temps de recharge", "Prêt" },
    esES = { "Reutilización", "Listo" }, ptBR = { "Recargas", "Pronto" }, ruRU = { "Восстановление", "Готово" },
    zhCN = { "冷却时间", "就绪" }, zhTW = { "冷卻時間", "就緒" }, koKR = { "재사용 대기시간", "준비됨" },
}
for locale, data in pairs(lv.LocaleData or {}) do
    data.LABEL_COOLDOWNS, data.STATUS_COOLDOWN_READY = unpack(TEXTS[locale] or TEXTS.enUS)
end
if lv.ReloadLocales then lv.ReloadLocales() end
local L = lv.L

local window = lv.LVProfessionWindow
window.segment:Hide() -- the Overview is the only tab
local WINDOW_HEIGHT, MAX_WINDOW_HEIGHT = 364, 640 -- 364: two professions and the secondary ones
window:SetHeight(WINDOW_HEIGHT)

-- Cooking, Fishing, First Aid. The icons tell them apart in data saved before the
-- skill line was.
local SECONDARY_LINES = { [185] = true, [356] = true, [129] = true }
local SECONDARY_ICONS = { [133971] = true, [136245] = true, [135966] = true }

-- "Journeyman" and so on, from the client's own texts; every 75 points of maximum
-- skill is a rank. Racial bonuses raise the maximum by less than that.
local function RankName(profession)
    if profession.tierName then return profession.tierName end
    local ranks = { "APPRENTICE", "JOURNEYMAN", "EXPERT", "ARTISAN" }
    local rank = math.min(#ranks, math.floor((profession.maxSkillLevel or 0) / 75))
    local text = ranks[rank] and _G[ranks[rank]]
    return type(text) == "string" and text or nil
end

-- ============================================================
-- CRAFTING COOLDOWNS
-- The time left always comes from the client, so nothing here depends on how long
-- a cooldown is or which crafts share one. The recipe list can only be read while
-- the character's profession window is open.
-- ============================================================

local MIN_COOLDOWN = 300 -- seconds; shorter ones are not worth a line
local SALT_SHAKER, SALT_SHAKER_USE, LEATHERWORKING = 15846, 19566, 165 -- an item with a cooldown, not a recipe

-- Crafts known to have a cooldown, in case the client does not report its length:
-- transmutes and Mooncloth.
local KNOWN = {}
for _, spellID in ipairs({ 11479, 11480, 17187, 1317279, 17559, 17560, 17561, 17562, 17563, 17564, 17565, 17566, 25146, 18560 }) do
    KNOWN[spellID] = true
end

local function Number(value)
    if issecretvalue and issecretvalue(value) then return 0 end -- hidden in combat
    return type(value) == "number" and value or 0
end

-- Seconds left, from a start time and duration as the client gives them.
local function TimeLeft(start, duration)
    start, duration = Number(start), Number(duration)
    if start <= 0 or duration < MIN_COOLDOWN then return 0 end
    if start > GetTime() then start = start - 2 ^ 32 / 1000 end -- started before the computer did
    return math.max(0, start + duration - GetTime())
end

local function SpellTimeLeft(spellID)
    local info = C_Spell and C_Spell.GetSpellCooldown and C_Spell.GetSpellCooldown(spellID)
    return info and TimeLeft(info.startTime, info.duration) or 0
end

-- Seconds until an item can be used again (also for Forever/Hearthstone.lua).
function lv.GetItemTimeLeft(itemID)
    local read = C_Container.GetItemCooldown or C_Item.GetItemCooldown
    return read and TimeLeft(read(itemID)) or 0
end

local function CurrentRecord()
    local db = lv.PLAYER_KEY and LiteVaultDB[lv.PLAYER_KEY]
    return type(db) == "table" and db or nil
end

-- Reading nothing proves nothing (data may still be loading), so that keeps the
-- saved time; it runs out by itself.
local function Save(db, id, line, name, left)
    db.craftCooldowns = db.craftCooldowns or {}
    local craft = db.craftCooldowns[id] or {}
    db.craftCooldowns[id] = craft
    craft.line, craft.name = line or craft.line, name or craft.name
    if left > 0 then craft.readyAt = math.floor(time() + left) end
end

-- The open profession window's learned crafts that have a cooldown.
local function ScanRecipes(db)
    local api = C_TradeSkillUI
    if not (api and api.GetAllRecipeIDs and api.IsTradeSkillReady and api.IsTradeSkillReady()) then return end
    -- Someone else's list, from a chat link or a guild.
    if api.IsTradeSkillLinked and api.IsTradeSkillLinked() or api.IsTradeSkillGuild and api.IsTradeSkillGuild()
        or api.IsNPCCrafting and api.IsNPCCrafting() then return end
    local profession = api.GetBaseProfessionInfo and api.GetBaseProfessionInfo()
    local line = profession and profession.professionID
    if not line or line == 0 then return end
    for _, recipeID in ipairs(api.GetAllRecipeIDs() or {}) do
        local left = math.max(Number(api.GetRecipeCooldown and api.GetRecipeCooldown(recipeID)), SpellTimeLeft(recipeID))
        local length = Number(GetSpellBaseCooldown and GetSpellBaseCooldown(recipeID)) / 1000
        if left >= MIN_COOLDOWN or length >= MIN_COOLDOWN or KNOWN[recipeID] then
            local info = api.GetRecipeInfo(recipeID)
            if info and info.learned then Save(db, recipeID, line, info.name, left) end
        end
    end
end

function lv.ScanCraftCooldowns()
    local db = CurrentRecord()
    if not db then return end
    ScanRecipes(db)
    for id in pairs(db.craftCooldowns or {}) do
        if id ~= SALT_SHAKER then Save(db, id, nil, nil, SpellTimeLeft(id)) end
    end
    if (C_Item.GetItemCount(SALT_SHAKER, true) or 0) > 0 then
        Save(db, SALT_SHAKER, LEATHERWORKING, C_Item.GetItemNameByID and C_Item.GetItemNameByID(SALT_SHAKER), lv.GetItemTimeLeft(SALT_SHAKER))
    end
end

-- A profession's crafts with a cooldown: those you wait for first, soonest on top.
function lv.GetCraftCooldowns(data, line)
    local list = {}
    for id, craft in pairs(data.craftCooldowns or {}) do
        if craft.line == line and craft.name then
            list[#list + 1] = { name = craft.name, left = math.max(0, (craft.readyAt or 0) - time()) }
        end
    end
    table.sort(list, function(a, b)
        if (a.left > 0) ~= (b.left > 0) then return a.left > 0 end
        if a.left ~= b.left then return a.left < b.left end
        return a.name < b.name
    end)
    return list
end

function lv.CooldownText(left)
    if left <= 0 then return L["STATUS_COOLDOWN_READY"] end
    return SecondsToTime(math.max(60, left), true, false, 2)
end

local scanQueued = false
local function QueueScan(delay)
    if scanQueued then return end
    scanQueued = true
    C_Timer.After(delay, function()
        scanQueued = false
        lv.ScanCraftCooldowns()
        lv.RefreshProfessionWindow()
    end)
end

local events = CreateFrame("Frame")
for _, event in ipairs({ "PLAYER_ENTERING_WORLD", "TRADE_SKILL_SHOW", "TRADE_SKILL_LIST_UPDATE", "UNIT_SPELLCAST_SUCCEEDED" }) do
    pcall(events.RegisterEvent, events, event)
end
events:SetScript("OnEvent", function(_, event, unit, _, spellID)
    if event == "UNIT_SPELLCAST_SUCCEEDED" then
        if issecretvalue and (issecretvalue(unit) or issecretvalue(spellID)) or unit ~= "player" then return end
        local db = CurrentRecord()
        if spellID ~= SALT_SHAKER_USE and not (db and db.craftCooldowns and db.craftCooldowns[spellID]) then return end
        QueueScan(1)
    else
        QueueScan(event == "PLAYER_ENTERING_WORLD" and 5 or 0.5)
    end
end)

-- ============================================================
-- THE WINDOW
-- ============================================================

local ROW_HEIGHT, LIST_TOP, MAX_ROWS = 26, 80, 16 -- as Retail's Treasures lists, which show the cooldowns

local function CardHeight(profession)
    local count = math.min(MAX_ROWS, #profession.cooldowns)
    return count == 0 and 70 or LIST_TOP + math.ceil(count / 2) * ROW_HEIGHT + 10
end

-- The saved professions as Retail's window wants them: main ones, then secondary.
function lv.GetForeverProfessions(data)
    local main, secondary = {}, {}
    for _, profession in ipairs(data.professions or {}) do
        local isSecondary = SECONDARY_LINES[profession.skillLineID or 0] or SECONDARY_ICONS[profession.icon or 0]
        local list = isSecondary and secondary or main
        list[#list + 1] = {
            name = profession.name, icon = profession.icon, tierName = RankName(profession),
            skillLevel = profession.skillLevel, maxSkillLevel = profession.maxSkillLevel,
            snapshotTimestamp = data.lastActiveTimestamp,
            cooldowns = profession.skillLineID and lv.GetCraftCooldowns(data, profession.skillLineID) or {},
        }
    end
    -- Retail's window scrolls; it also grows here, so the cooldowns are in view.
    local height = WINDOW_HEIGHT
    for i = 1, math.min(2, #main) do height = height + CardHeight(main[i]) - 70 end
    window:SetHeight(math.min(MAX_WINDOW_HEIGHT, height))
    return main, secondary
end

-- A main profession's card: rank under the name, skill with a bar at the right.
-- The skill turns gold at the maximum, when it needs a trainer to go further.
-- Below it the crafts with a cooldown, in two columns. Returns the card's height.
function lv.StyleForeverProfessionCard(card, profession, theme, setBar, fillRow)
    local skill, maximum = profession.skillLevel or 0, profession.maxSkillLevel or 0
    card.skill:SetText(profession.tierName or "")
    card.concText:ClearAllPoints()
    card.concText:SetPoint("TOPLEFT", card, "TOPLEFT", 300, -20)
    card.concText:SetText(string.format(L["LABEL_SKILL_LEVEL"], skill, maximum))
    card.concText:SetTextColor(unpack((maximum > 0 and skill >= maximum) and theme.textGold or theme.textPrimary))
    card.concText:Show()
    card.concBar:SetWidth(card:GetWidth() - 316)
    card.concBar:Show()
    setBar(card.concBar, maximum > 0 and skill / maximum or 0, theme)

    local count = math.min(MAX_ROWS, #profession.cooldowns)
    if count > 0 then
        card.uniqueHeader:SetText(lv.ModernLabel(L["LABEL_COOLDOWNS"]))
        card.uniqueHeader:SetTextColor(unpack(theme.textMuted))
        card.uniqueHeader:Show()
        local perColumn = math.ceil(count / 2)
        for i = 1, count do
            local craft = profession.cooldowns[i]
            local column = i > perColumn and 1 or 0
            local place = i - column * perColumn
            fillRow(card.treasureButtons[column * 8 + place], place, craft.name, lv.CooldownText(craft.left), craft.left <= 0, theme)
        end
    end
    return CardHeight(profession)
end

-- Retail's window asks for a scan when it shows the current character.
function lv.ScanProfessionDetails()
    lv.RunCurrentCharacterRefresh()
    lv.ScanCraftCooldowns()
end
