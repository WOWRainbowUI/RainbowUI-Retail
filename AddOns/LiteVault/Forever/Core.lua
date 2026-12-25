-- Forever/Core.lua - WoW Forever foundation: character identity, saved data and
-- the current character's snapshot. Loaded only by LiteVault_Forever.toc, where
-- it takes the place of Retail's Core.lua.
local addonName, lv = ...

LiteVaultDB = LiteVaultDB or {}
LiteVaultOrder = LiteVaultOrder or {}
LiteVaultMinimapDB = LiteVaultMinimapDB or {}

lv.IsForever = true
function lv.GetClientInterfaceVersion()
    return tonumber((select(4, GetBuildInfo()))) or 0
end
local regionNames = { "US", "KR", "EU", "TW", "CN" }
lv.REGION = regionNames[GetCurrentRegion and GetCurrentRegion() or 1] or "US"

-- ============================================================
-- WORDING
-- Forever has no Warbands. Retail's Warband texts reuse the matching text without
-- the word, which every language already has. This runs before the other files
-- read their labels.
-- ============================================================

local WORDING = {
    LABEL_WARBAND_PROFIT = "LABEL_WEEKLY_PROFIT",
    LABEL_WARBAND_WEEKLY_PROFIT = "LABEL_WEEKLY_PROFIT",
    BUTTON_WARBAND_PROFIT_EXPORT = "BUTTON_WEEKLY_PROFIT_EXPORT",
    BUTTON_WARBAND_PROFIT_BREAKDOWN = "LINK_PROFIT_BREAKDOWN",
    TEXT_PROFIT_GOALS_SUBTITLE = "TEXT_PROFIT_SUBTITLE",
    TEXT_PROFIT_WARBAND_BREAKDOWN_SUBTITLE = "TEXT_PROFIT_SUBTITLE",
    TEXT_PROFIT_WARBAND_BREAKDOWN_GAINS = "LABEL_ALL_CHARACTERS",
    TEXT_PROFIT_WARBAND_BREAKDOWN_SPEND = "LABEL_ALL_CHARACTERS",
    TEXT_PROFIT_GRAPH_EMPTY_WARBAND = "TEXT_PROFIT_GRAPH_EMPTY_WEEKLY",
    TEXT_PROFIT_LEDGER_EMPTY_WARBAND = "TEXT_PROFIT_LEDGER_EMPTY_WEEKLY",
    -- Raid window. Raids need not all reset weekly, so "This Week" is "Current".
    LABEL_WARBAND = "LABEL_ALL_CHARACTERS",
    LABEL_WARBAND_PROGRESSION = "LABEL_ALL_CHARACTERS",
    LABEL_THIS_WEEK = "TAB_RAID_CURRENT",
    STATUS_NOT_SAVED_KILLED = "STATUS_NOT_KILLED",
    -- Calendar filter: every holiday that is not Darkmoon or PvP.
    FILTER_BONUS = "BUTTON_WORLD_EVENTS",
    -- Factions tab, before any reputation was read.
    MSG_NO_FACTION_WEEKLY_COMPLETIONS = "MSG_NO_CHAR_DATA",
}
local GOALS = {
    enUS = "Goals", deDE = "Ziele", frFR = "Objectifs", esES = "Objetivos", ptBR = "Metas",
    ruRU = "Цели", zhCN = "目标", zhTW = "目標", koKR = "목표",
}
local FACTIONS = {
    enUS = "Each character's standing with every faction.", deDE = "Der Ruf jedes Charakters bei jeder Fraktion.",
    frFR = "La réputation de chaque personnage auprès de chaque faction.", esES = "La reputación de cada personaje con cada facción.",
    ptBR = "A reputação de cada personagem com cada facção.", ruRU = "Репутация каждого персонажа у каждой фракции.",
    zhCN = "每个角色在各阵营的声望。", zhTW = "每個角色在各陣營的聲望。", koKR = "모든 진영에 대한 각 캐릭터의 평판입니다.",
}
local BAG_OPTION = {
    enUS = "Hide the Bags button and disable saved bag and bank viewing.",
    deDE = "Versteckt den Taschen-Button und deaktiviert die Ansicht von gespeicherten Taschen und Bank.",
    frFR = "Masque le bouton Sacs et désactive la consultation des sacs et de la banque enregistrés.",
    esES = "Oculta el botón de Bolsas y desactiva la visualización de bolsas y banco guardados.",
    ptBR = "Oculta o botão de Bolsas e desativa a visualização de bolsas e banco salvos.",
    ruRU = "Скрывает кнопку Сумок и отключает просмотр сохранённых сумок и банка.",
    zhCN = "隐藏背包按钮并禁用保存的背包和银行查看功能。",
    zhTW = "隱藏背包按鈕並停用已儲存的背包和銀行的查看功能。",
    koKR = "가방 버튼을 숨기고 저장된 가방과 은행 보기를 비활성화합니다.",
}
local INSTANCES = {
    enUS = { "Every character's dungeon and raid runs, and the hourly dungeon limit", "5 per hour" },
    deDE = { "Dungeon- und Schlachtzugsläufe aller Charaktere und das Stundenlimit", "5 pro Stunde" },
    frFR = { "Donjons et raids de tous les personnages, et la limite horaire", "5 par heure" },
    esES = { "Mazmorras y bandas de todos los personajes, y el límite por hora", "5 por hora" },
    ptBR = { "Masmorras e raides de todos os personagens, e o limite por hora", "5 por hora" },
    ruRU = { "Подземелья и рейды всех персонажей и часовой лимит", "5 в час" },
    zhCN = { "所有角色的地下城与团队副本记录，以及每小时上限", "每小时5次" },
    zhTW = { "所有角色的地城與團隊副本紀錄，以及每小時上限", "每小時5次" },
    koKR = { "모든 캐릭터의 던전 및 공격대 기록과 시간당 제한", "시간당 5회" },
}
for locale, data in pairs(lv.LocaleData or {}) do
    local instances = INSTANCES[locale] or INSTANCES.enUS
    data.TEXT_INSTANCES_SUBTITLE, data.LABEL_HOURLY_LIMIT = instances[1], instances[2]
    for _, key in ipairs({ "SECTION_INSTANCE_CAP", "LABEL_CAP_CURRENT", "MSG_CAP_WARNING", "MSG_CAP_SLOT_OPEN" }) do
        if data[key] then data[key] = data[key]:gsub("10", "5") end -- the limit; see Forever/Instances.lua
    end
    data.OPTION_DISABLE_BAG_VIEWING_DESC = BAG_OPTION[locale] or BAG_OPTION.enUS
    data.TEXT_FACTIONS_SUBTITLE = FACTIONS[locale] or FACTIONS.enUS
    data.LABEL_PROFIT_GOALS = GOALS[locale] or GOALS.enUS
    data.TITLE_RAIDS_CHARACTER_FMT = "{character} - {season}" -- the "season" is the window's name
    for key, source in pairs(WORDING) do
        if data[source] then data[key] = data[source] end
    end
end
if lv.ReloadLocales then lv.ReloadLocales() end
local L = lv.L

-- ============================================================
-- RETAIL SEASON DATA
-- Retail's cards ask for these while they are built. Forever has no upgrade
-- currencies, and Forever/Window.lua hides the parts that would show them.
-- ============================================================

function lv.GetActiveUpgradeSeasonKey() return "forever" end
function lv.GetActiveCrestDefinitions() return {} end
function lv.GetActiveCatalystCurrencyID() return 0 end
function lv.GetActiveSparkItemID() return 0 end

-- Raids for Retail's raid window (RaidLockouts.lua). These three only fill the
-- window until the server reports a character's lockouts; Forever/Raids.lua then
-- uses the server's own raid and boss names. Names are English, so other
-- languages start empty.
lv.FOREVER_MAX_BOSSES = 16
lv.ForeverRaidSeason = {
    category = "current", progressionTrackingActive = true, firstKillTrackingActive = true,
    labelKey = "BUTTON_RAID_LOCKOUTS", raidOrder = {}, raids = {},
}
lv.ForeverStarterRaids = {
    { name = "Onyxia's Lair", bosses = { "Onyxia" } },
    { name = "Barrow Deeps", bosses = { "Chillhowl", "Khalith the Dreadspinner", "Amethrax", "Ravus and Darlissa",
        "Elder Tangleclaw", "Well of Sorrow", "Del'lynar Songwood", "Sonya Darkhallow", "Umbrinoth" } },
    { name = "Hyjal Summit", bosses = { "Bandalar", "Time-Lost Battalion", "Old Gloomlurker", "Kathris the Haunted",
        "Elder Minderel", "Council of Thorns", "The Wild King", "Ancient of Decay", "Sylvestris Dusksong",
        "Gharalis the Abyssal", "Anara Chillwind", "Tracker Stillwind", "Nythus the Dreambound" } },
}

-- ============================================================
-- CHARACTER IDENTITY
-- Forever reports an empty realm name and first names repeat, so characters are
-- keyed by GUID and shown by first name plus last name.
-- ============================================================

local function PlainString(value)
    if issecretvalue and issecretvalue(value) then return nil end
    if type(value) ~= "string" or value == "" then return nil end
    return value
end

-- The current character's key, or nil while the client is still loading it.
function lv.ResolvePlayerKey()
    if lv.PLAYER_KEY then return lv.PLAYER_KEY end
    local guid = PlainString(UnitGUID and UnitGUID("player"))
    if guid and guid:find("^Player%-") then
        lv.PLAYER_KEY = guid
    end
    return lv.PLAYER_KEY
end

-- UnitName returns the last name as its second value on Forever. It can arrive
-- late, so a missing one never clears a saved one.
local function ReadSurname(firstName)
    local _, surname = (UnitNameUnmodified or UnitName)("player")
    surname = PlainString(surname)
    if not surname and C_PaidServices and C_PaidServices.GetSurname then
        local ok, result = pcall(C_PaidServices.GetSurname)
        surname = ok and PlainString(result) or nil
    end
    if surname == firstName then return nil end
    return surname
end

-- Shared files (Profit window, CSV export) use this when it exists.
function lv.GetCharacterName(charKey)
    local data = LiteVaultDB and charKey and LiteVaultDB[charKey]
    if type(data) == "table" and data.name then
        return data.surname and (data.name .. " " .. data.surname) or data.name
    end
    return L["LABEL_UNKNOWN"]
end

-- SavedVariables also holds account-wide tables; only characters have a class.
function lv.IsLiteVaultCharacterRecord(charKey, data)
    return type(charKey) == "string" and type(data) == "table" and data.class ~= nil and data.name ~= nil
end

-- ============================================================
-- WEEKLY RESET
-- ============================================================

local WEEK = 7 * 86400

function lv.GetLastWeeklyReset()
    local api = C_DateAndTime
    if api and api.GetWeeklyResetStartTime then
        local start = api.GetWeeklyResetStartTime()
        if type(start) == "number" and start > 0 then return start end
    end
    local now = (GetServerTime and GetServerTime()) or time()
    if api and api.GetSecondsUntilWeeklyReset then
        local seconds = api.GetSecondsUntilWeeklyReset()
        if type(seconds) == "number" and seconds > 0 then return now + seconds - WEEK end
    end
    return now - WEEK
end

-- Unticks every planner item when a new week starts, as its tooltip says. The
-- next reset time is saved, so an unknown reset time never clears anything.
function lv.CheckPlannerReset()
    local seconds = C_DateAndTime and C_DateAndTime.GetSecondsUntilWeeklyReset and C_DateAndTime.GetSecondsUntilWeeklyReset()
    if type(seconds) ~= "number" or seconds <= 0 then return end
    local now = GetServerTime()
    if LiteVaultDB.plannerResetAt and now >= LiteVaultDB.plannerResetAt then
        for _, data in pairs(LiteVaultDB) do
            for _, entry in ipairs(type(data) == "table" and data.weeklyPlanner or {}) do
                entry.checked = false
            end
        end
    end
    LiteVaultDB.plannerResetAt = now + seconds
end

-- ============================================================
-- CALENDAR EVENTS
-- Calendar.lua asks for an event's type here. Retail matches names from a list;
-- on Forever every holiday counts, and the type only picks the bar's color.
-- ============================================================

-- Points the client's calendar at the month on screen. Other addons and the
-- in-game calendar move it too, so this runs each time the Dashboard opens.
function lv.ShowCalendarMonth()
    if not lv.VIEW_MONTH then
        local today = date("*t")
        lv.VIEW_MONTH, lv.VIEW_YEAR = today.month, today.year
    end
    C_Calendar.SetAbsMonth(lv.VIEW_MONTH, lv.VIEW_YEAR)
end

local DARKMOON_ICONS = { [235446] = true, [235447] = true, [235448] = true }
local DARKMOON = { [""] = { r = 0.6, g = 0, b = 0.8, order = 2, key = "darkmoon" } }
local PVP = { [""] = { r = 1, g = 0, b = 0, order = 4, key = "pvp" } }
local HOLIDAY = { [""] = { r = 1, g = 0.5, b = 0, order = 5, key = "bonus" } }
local NOT_SHOWN = {}

function lv.GetCalendarEventConfig(event, title)
    if event.calendarType ~= "HOLIDAY" then return NOT_SHOWN end
    if DARKMOON_ICONS[event.iconTexture or 0] or title:find("Darkmoon", 1, true) then return DARKMOON end
    if title:find("Battleground", 1, true) or title:find("Call to Arms", 1, true) then return PVP end
    return HOLIDAY
end

-- ============================================================
-- CURRENT CHARACTER
-- ============================================================

-- Every profession slot the client reports, in its order. Returns nil while
-- skill data is still loading, so saved professions are not wiped.
local function ReadProfessions()
    if not (GetProfessions and GetProfessionInfo) then return nil end
    local slots = { n = select("#", GetProfessions()), GetProfessions() }
    local list = {}
    for i = 1, slots.n do
        if slots[i] then
            -- The 11th value can name the rank or tier; often it only repeats the name.
            local name, icon, skillLevel, maxSkillLevel, _, _, skillLineID, _, _, _, tierName = GetProfessionInfo(slots[i])
            if name and name ~= "" then
                if type(tierName) ~= "string" or tierName == "" or tierName == name then tierName = nil end
                list[#list + 1] = { name = name, icon = icon, skillLevel = skillLevel or 0, maxSkillLevel = maxSkillLevel or 0,
                    skillLineID = skillLineID, tierName = tierName }
            end
        end
    end
    return #list > 0 and list or nil
end

-- Total time played: the server's figure plus the time since it was reported.
local playedTotal, playedAt

function lv.UpdateCurrentCharData()
    local key = lv.ResolvePlayerKey()
    local name = PlainString((UnitName("player")))
    local className, class = UnitClass("player")
    if not (key and name and class) then return end

    local db = LiteVaultDB[key]
    if type(db) ~= "table" then
        db = {}
        LiteVaultDB[key] = db
    end
    db.name = name
    db.surname = ReadSurname(name) or db.surname
    db.class, db.className = class, className
    local race, raceFile = UnitRace("player")
    db.race, db.raceFile = race or db.race, raceFile or db.raceFile
    db.gender = UnitSex("player") or db.gender -- 2 = male, 3 = female
    db.faction = UnitFactionGroup("player") or db.faction
    db.level = UnitLevel("player")
    if GetAverageItemLevel then
        local _, equipped = GetAverageItemLevel()
        if type(equipped) == "number" and equipped > 0 then db.ilvl = math.floor(equipped) end
    end
    db.region = lv.REGION
    db.gold = GetMoney()
    db.professions = ReadProfessions() or db.professions
    db.lastActiveTimestamp = time()
    local today = date("*t")
    db.lastActive = string.format("%d-%d-%d", today.year, today.month, today.day) -- the calendar's login note
    if playedTotal then db.played = playedTotal + (time() - playedAt) end
    lv.SaveRestedXP(db)
    lv.SaveLegacyPerks(db)
    lv.SaveHearthstone(db)
    lv.CheckPlannerReset()
end

function lv.RunCurrentCharacterRefresh()
    return (xpcall(lv.UpdateCurrentCharData, geterrorhandler()))
end

-- Several events can ask for a refresh at once; they share a single one.
local refreshQueued = false
function lv.QueueRefresh()
    if refreshQueued then return end
    refreshQueued = true
    C_Timer.After(0.2, function()
        refreshQueued = false
        lv.RunCurrentCharacterRefresh()
        if lv.UpdateUI then lv.UpdateUI() end
        lv.RefreshProfessionWindow()
    end)
end

-- ============================================================
-- TIME PLAYED
-- Asked for once per session. The chat frames stop listening while the answer
-- is on its way, so logging in does not print the "Total time played" lines.
-- ============================================================

local mutedChatFrames

local function RestorePlayedChat()
    for _, chatFrame in ipairs(mutedChatFrames or {}) do
        chatFrame:RegisterEvent("TIME_PLAYED_MSG")
    end
    mutedChatFrames = nil
end

local function RequestPlayed()
    if playedTotal or mutedChatFrames or LiteVaultDB.disableTimePlayed or not RequestTimePlayed then return end
    mutedChatFrames = {}
    for i = 1, NUM_CHAT_WINDOWS or 10 do
        local chatFrame = _G["ChatFrame" .. i]
        if chatFrame and chatFrame:IsEventRegistered("TIME_PLAYED_MSG") then
            chatFrame:UnregisterEvent("TIME_PLAYED_MSG")
            mutedChatFrames[#mutedChatFrames + 1] = chatFrame
        end
    end
    RequestTimePlayed()
    C_Timer.After(10, RestorePlayedChat) -- no answer: give chat its event back
end

-- ============================================================
-- EVENTS
-- This frame registers before GoldTracker's, so the character key is known by
-- the time GoldTracker handles PLAYER_LOGIN.
-- ============================================================

local events = CreateFrame("Frame")
for _, event in ipairs({ "PLAYER_LOGIN", "PLAYER_ENTERING_WORLD", "PLAYER_LOGOUT", "PLAYER_MONEY",
    "PLAYER_LEVEL_UP", "PLAYER_XP_UPDATE", "UPDATE_EXHAUSTION", "PLAYER_UPDATE_RESTING", "PLAYER_EQUIPMENT_CHANGED", "SKILL_LINES_CHANGED", "UNIT_NAME_UPDATE", "TIME_PLAYED_MSG", "CALENDAR_UPDATE_EVENT_LIST" }) do
    pcall(events.RegisterEvent, events, event)
end
events:SetScript("OnEvent", function(_, event, arg1)
    if event == "PLAYER_LOGIN" then
        lv.RestoreCharacterSortMode()
        LiteVaultDB.filters = LiteVaultDB.filters or { timewalking = true, darkmoon = true, dungeon = true, pvp = true, bonus = true }
        if LiteVaultDB.disableVolumeFog == true and SetCVar then SetCVar("VolumeFog", "0") end
        lv.RunCurrentCharacterRefresh()
        -- Asks the server for the month's events; CALENDAR_UPDATE_EVENT_LIST follows.
        C_Calendar.OpenCalendar()
        lv.ShowCalendarMonth()
        C_Timer.After(5, RequestPlayed)
    elseif event == "TIME_PLAYED_MSG" then
        if type(arg1) == "number" then playedTotal, playedAt = arg1, time() end
        -- Next frame, so chat does not receive this same message.
        if mutedChatFrames then C_Timer.After(0, RestorePlayedChat) end
        lv.QueueRefresh()
    elseif event == "PLAYER_LOGOUT" then
        -- Gold is already current from PLAYER_MONEY; only the clocks move on.
        local db = lv.PLAYER_KEY and LiteVaultDB[lv.PLAYER_KEY]
        if type(db) == "table" then
            db.lastActiveTimestamp = time()
            if playedTotal then db.played = playedTotal + (time() - playedAt) end
            lv.SaveRestedXP(db)
            if db.xp then db.xp.at = time() end
        end
    elseif event ~= "UNIT_NAME_UPDATE" or arg1 == "player" then
        lv.QueueRefresh()
    end
end)
