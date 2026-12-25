-- Forever/Legacy.lua - fills Retail's Achievements tab (Achievements.lua) with
-- Forever's Legacy system: Legacy Challenges, the rewards for Legacy Points, and the
-- perks every character has chosen. Loaded before Achievements.lua, which calls these
-- functions. Challenges are the achievements the client says are worth Legacy Points,
-- so new ones appear by themselves.
local addonName, lv = ...

local LEGACY = Constants and Constants.LegacyConsts or {}
local POINTS_CURRENCY = LEGACY.LEGACY_POINTS_TRAIT_CURRENCY_ID or 4225
local REWARD_FACTION = LEGACY.LEGACY_REWARD_TRACK_FACTION_ID or 2802
local TREES = {
    { id = LEGACY.LEGACY_TREE_PROFESSIONS_ID or 1187, name = LEGACY_TREE_PROFESSIONS, key = "LABEL_LEGACY_PROFESSIONS", color = { 0.90, 0.64, 0.16 } },
    { id = LEGACY.LEGACY_TREE_ADVENTURE_ID or 1188, name = LEGACY_TREE_ADVENTURE, key = "LABEL_LEGACY_ADVENTURE", color = { 0.30, 0.55, 0.85 } },
    { id = LEGACY.LEGACY_TREE_PROGRESSION_ID or 1189, name = LEGACY_TREE_PROGRESSION, key = "LABEL_LEGACY_RESOURCEFULNESS", color = { 0.40, 0.70, 0.40 } },
}
local CLASS_CATEGORIES = { first = 15577, last = 15585 } -- one per class
local MAX_CARDS = 8 -- as many as fit on the page
local COLORS = {
    { 0.36, 0.62, 0.58 }, { 0.55, 0.45, 0.85 }, { 0.30, 0.55, 0.85 }, { 0.85, 0.35, 0.30 },
    { 0.40, 0.70, 0.40 }, { 0.78, 0.55, 0.30 }, { 0.60, 0.60, 0.68 },
}

-- The first five replace the texts of Retail's tab.
local KEYS = {
    "BUTTON_ACHIEVEMENTS", "TITLE_ACHIEVEMENTS", "DESC_ACHIEVEMENTS", "TAB_TRACKERS", "TAB_META_ACHIEVEMENTS",
    "TEXT_LEGACY_SUMMARY_FMT", "TEXT_LEGACY_SPENT_FMT", "LABEL_LEGACY_REWARDS", "TEXT_LEGACY_NEXT_FMT", "LABEL_LEGACY_POINTS_FMT",
    "TEXT_LEGACY_PERKS_DESC", "LABEL_LEGACY_PROFESSIONS", "LABEL_LEGACY_ADVENTURE", "LABEL_LEGACY_RESOURCEFULNESS", "LABEL_LEGACY_CLASSES",
    "TEXT_LEGACY_REWARDS_DESC",
}
local TEXTS = {
    enUS = { "Legacy", "Legacy", "Legacy Challenges, rewards and perks.", "Challenges", "Perks", "Legacy Points earned: %d", "This character: %d spent, %d to spend", "Rewards", "Next: %s", "Legacy Points: %d", "What each character has chosen. Log in on a character to add it.", "Professions", "Adventure", "Resourcefulness", "Classes", "Every reward is unlocked by the Legacy Points of all your characters." },
    deDE = { "Vermächtnis", "Vermächtnis", "Vermächtnis-Herausforderungen, Belohnungen und Vorteile.", "Herausforderungen", "Vorteile", "Verdiente Vermächtnispunkte: %d", "Dieser Charakter: %d ausgegeben, %d verfügbar", "Belohnungen", "Als Nächstes: %s", "Vermächtnispunkte: %d", "Was jeder Charakter gewählt hat. Logge dich mit einem Charakter ein, um ihn hinzuzufügen.", "Berufe", "Abenteuer", "Einfallsreichtum", "Klassen", "Jede Belohnung wird durch die Vermächtnispunkte aller deiner Charaktere freigeschaltet." },
    frFR = { "Héritage", "Héritage", "Défis, récompenses et avantages d'héritage.", "Défis", "Avantages", "Points d'héritage gagnés : %d", "Ce personnage : %d dépensés, %d à dépenser", "Récompenses", "Prochain : %s", "Points d'héritage : %d", "Les choix de chaque personnage. Connectez-vous avec un personnage pour l'ajouter.", "Métiers", "Aventure", "Ingéniosité", "Classes", "Chaque récompense se débloque avec les points d'héritage de tous vos personnages." },
    esES = { "Legado", "Legado", "Desafíos, recompensas y ventajas de legado.", "Desafíos", "Ventajas", "Puntos de legado obtenidos: %d", "Este personaje: %d gastados, %d por gastar", "Recompensas", "Siguiente: %s", "Puntos de legado: %d", "Lo que ha elegido cada personaje. Entra con un personaje para añadirlo.", "Profesiones", "Aventura", "Ingenio", "Clases", "Cada recompensa se desbloquea con los puntos de legado de todos tus personajes." },
    ptBR = { "Legado", "Legado", "Desafios, recompensas e vantagens de legado.", "Desafios", "Vantagens", "Pontos de legado obtidos: %d", "Este personagem: %d gastos, %d a gastar", "Recompensas", "Próximo: %s", "Pontos de legado: %d", "O que cada personagem escolheu. Entre com um personagem para adicioná-lo.", "Profissões", "Aventura", "Desenvoltura", "Classes", "Cada recompensa é liberada com os pontos de legado de todos os seus personagens." },
    ruRU = { "Наследие", "Наследие", "Испытания, награды и бонусы наследия.", "Испытания", "Бонусы", "Получено очков наследия: %d", "Этот персонаж: потрачено %d, доступно %d", "Награды", "Далее: %s", "Очки наследия: %d", "Выбор каждого персонажа. Войдите за персонажа, чтобы добавить его.", "Профессии", "Приключения", "Находчивость", "Классы", "Награды открываются за очки наследия всех ваших персонажей." },
    zhCN = { "传承", "传承", "传承挑战、奖励与特长。", "挑战", "特长", "已获得传承点数：%d", "当前角色：已使用%d点，可用%d点", "奖励", "下一个：%s", "传承点数：%d", "各角色已选择的特长。登录角色后即可添加。", "专业", "冒险", "足智多谋", "职业", "所有角色获得的传承点数共同解锁奖励。" },
    zhTW = { "傳承", "傳承", "傳承挑戰、獎勵與特長。", "挑戰", "特長", "已獲得傳承點數：%d", "目前角色：已使用%d點，可用%d點", "獎勵", "下一個：%s", "傳承點數：%d", "各角色已選擇的特長。登入角色後即可加入。", "專業", "冒險", "足智多謀", "職業", "所有角色獲得的傳承點數共同解鎖獎勵。" },
    koKR = { "유산", "유산", "유산 도전 과제, 보상 및 특전입니다.", "도전 과제", "특전", "획득한 유산 점수: %d", "이 캐릭터: %d점 사용, %d점 사용 가능", "보상", "다음: %s", "유산 점수: %d", "각 캐릭터가 선택한 특전입니다. 캐릭터로 접속하면 추가됩니다.", "전문 기술", "모험", "임기응변", "직업", "모든 캐릭터가 획득한 유산 점수로 보상이 해제됩니다." },
}
for locale, data in pairs(lv.LocaleData or {}) do
    local texts = TEXTS[locale] or TEXTS.enUS
    for i, key in ipairs(KEYS) do data[key] = texts[i] end
end
if lv.ReloadLocales then lv.ReloadLocales() end
local L = lv.L

-- The first result as a number, or nil when the client lacks the call or cannot tell.
local function Number(call, ...)
    if not call then return nil end
    local ok, value = pcall(call, ...)
    if not ok or issecretvalue and issecretvalue(value) then return nil end
    return tonumber(value)
end

local function Table(call, ...)
    if not call then return nil end
    local ok, value = pcall(call, ...)
    return ok and type(value) == "table" and value or nil
end

local function PointsEarned()
    return math.max(0, Number(C_MajorFactions and C_MajorFactions.GetCurrentRenownLevel, REWARD_FACTION) or 0)
end

-- ============================================================
-- ENTRIES
-- Retail's tab lists achievements by ID. A perk tree or a reward is a table instead:
-- { name, description, icon, done, total, criteria, reward }.
-- ============================================================

-- Retail's tab also asks for Retail achievements while it is built; an error about an
-- unknown one must not stop the window.
local function Results(ok, ...)
    if ok then return ... end
end

function lv.GetLegacyEntryInfo(id, ...)
    if type(id) ~= "table" then return Results(pcall(GetAchievementInfo, id, ...)) end
    return nil, id.name, 0, id.done >= id.total, nil, nil, nil, id.description, 0, id.icon
end

-- What finishing an entry gives.
function lv.GetLegacyEntryReward(id)
    if type(id) == "table" then return id.reward end
    local points = Number(C_Traits and C_Traits.GetTraitCurrencyForAchievement, POINTS_CURRENCY, id)
    return points and points > 0 and { label = string.format(L["LABEL_LEGACY_POINTS_FMT"], points) } or nil
end

-- ============================================================
-- CHALLENGES
-- ============================================================

local groups -- { name, entries }, read once and again when achievements change

-- The category and those above it, from the top one down.
local function CategoryPath(categoryID)
    local path = {}
    while categoryID and categoryID > 0 and #path < 10 do
        local name, parentID = GetCategoryInfo(categoryID)
        if not name then break end
        table.insert(path, 1, { id = categoryID, name = name })
        categoryID = parentID
    end
    return path
end

local function ReadGroups()
    local found, seen = {}, {}
    if GetCategoryList and C_Traits and C_Traits.GetTraitCurrencyForAchievement then
        for _, categoryID in ipairs(GetCategoryList() or {}) do
            local path
            for index = 1, GetCategoryNumAchievements(categoryID, true) or 0 do
                local id = GetAchievementInfo(categoryID, index)
                if id and not seen[id] and (Number(C_Traits.GetTraitCurrencyForAchievement, POINTS_CURRENCY, id) or 0) > 0 then
                    seen[id] = true
                    path = path or CategoryPath(categoryID)
                    found[#found + 1] = { id = id, path = path }
                end
            end
        end
    end
    -- One card per category, below the categories that all challenges share.
    local level = 1
    while found[1] and found[1].path[level + 1] do
        local shared = true
        for _, challenge in ipairs(found) do
            local category = challenge.path[level]
            if not category or category.id ~= found[1].path[level].id then shared = false end
        end
        if not shared then break end
        level = level + 1
    end
    local function Group(mergeClasses)
        local list, byID = {}, {}
        for _, challenge in ipairs(found) do
            local category = challenge.path[level] or challenge.path[#challenge.path] or { id = 0, name = L["TAB_TRACKERS"] }
            if mergeClasses and category.id >= CLASS_CATEGORIES.first and category.id <= CLASS_CATEGORIES.last then
                category = { id = -1, name = L["LABEL_LEGACY_CLASSES"] }
            end
            if not byID[category.id] then
                byID[category.id] = { name = category.name, entries = {} }
                list[#list + 1] = byID[category.id]
            end
            table.insert(byID[category.id].entries, challenge.id)
        end
        return list
    end
    local list = Group(false)
    return #list < MAX_CARDS and list or Group(true)
end

local function ChallengeCards()
    groups = groups or ReadGroups()
    local cards = {}
    for i, group in ipairs(groups) do
        local nextName
        for _, id in ipairs(group.entries) do
            local _, name, _, completed = GetAchievementInfo(id)
            if not completed then nextName = name break end
        end
        cards[i] = {
            name = group.name, entries = group.entries, color = COLORS[(i - 1) % #COLORS + 1],
            desc = nextName and string.format(L["TEXT_LEGACY_NEXT_FMT"], nextName) or "",
        }
    end
    return cards
end

-- ============================================================
-- REWARDS
-- ============================================================

local function RewardItem(reward)
    local name, icon, spellID = reward.name, reward.icon, reward.spellID
    if reward.mountID and C_MountJournal and C_MountJournal.GetMountInfoByID then
        local mountName, mountSpell, mountIcon = C_MountJournal.GetMountInfoByID(reward.mountID)
        name, icon, spellID = name or mountName, icon or mountIcon, mountSpell or spellID
    end
    if reward.itemID then
        name = name or C_Item.GetItemNameByID and C_Item.GetItemNameByID(reward.itemID)
        icon = icon or C_Item.GetItemIconByID(reward.itemID)
        if not name and C_Item.RequestLoadItemDataByID then
            -- The tab redraws when the item arrives (Achievements.lua).
            lv.pendingAchievementRewardItems = lv.pendingAchievementRewardItems or {}
            lv.pendingAchievementRewardItems[reward.itemID] = true
            C_Item.RequestLoadItemDataByID(reward.itemID)
        end
    end
    local isMount = reward.mountID and spellID
    return name or L["LABEL_UNKNOWN"], icon, isMount and "mount" or reward.itemID and "item" or nil, isMount and spellID or reward.itemID
end

local function RewardEntries()
    local entries, earned = {}, PointsEarned()
    for _, info in ipairs(Table(C_MajorFactions and C_MajorFactions.GetRenownLevels, REWARD_FACTION) or {}) do
        local level = tonumber(info.level) or 0
        for _, reward in ipairs(level > 0 and Table(C_MajorFactions.GetRenownRewardsForLevel, REWARD_FACTION, level) or {}) do
            local name, icon, tooltipType, tooltipValue = RewardItem(reward)
            entries[#entries + 1] = {
                name = name, icon = icon, description = reward.description, criteria = {},
                done = math.min(earned, level), total = level,
                reward = { label = name, icon = icon, tooltipType = tooltipType, tooltipValue = tooltipValue },
            }
        end
    end
    return entries
end

local function RewardCard()
    local entries = RewardEntries()
    if #entries == 0 then return nil end
    local card = {
        name = L["LABEL_LEGACY_REWARDS"], entries = entries, getEntries = RewardEntries, color = { 1, 0.82, 0 },
        done = entries[#entries].done, total = entries[#entries].total, desc = L["TEXT_LEGACY_REWARDS_DESC"], icon = entries[#entries].icon,
    }
    for _, entry in ipairs(entries) do
        if entry.done < entry.total then
            card.desc = string.format(L["TEXT_LEGACY_NEXT_FMT"], entry.name .. " (" .. entry.done .. " / " .. entry.total .. ")")
            break
        end
    end
    return card
end

-- ============================================================
-- PERKS
-- The client only knows the logged-in character's, so the ranks are saved with each
-- character. A perk's name, icon and highest rank are the same for everyone.
-- ============================================================

local perks = {} -- by tree ID: { node, name, icon, note, max }

local function ReadPerk(configID, nodeID)
    local node = Table(C_Traits.GetNodeInfo, configID, nodeID)
    if not node or node.ID ~= nodeID or node.isVisible == false or (node.maxRanks or 0) <= 0 then return nil end
    local entry = node.entryIDs and node.entryIDs[1] and Table(C_Traits.GetEntryInfo, configID, node.entryIDs[1])
    local definition = entry and entry.definitionID and Table(C_Traits.GetDefinitionInfo, entry.definitionID)
    if not definition then return nil end
    local spellID = definition.spellID or definition.overriddenSpellID
    local spell = spellID and C_Spell or {}
    local name = definition.overrideName or spell.GetSpellName and spell.GetSpellName(spellID)
    if not name or name == "" then return nil end
    return {
        node = nodeID, name = name, max = node.maxRanks, x = node.posX or 0, y = node.posY or 0,
        icon = definition.overrideIcon or spell.GetSpellTexture and spell.GetSpellTexture(spellID),
        note = definition.overrideDescription or spell.GetSpellDescription and spell.GetSpellDescription(spellID),
    }, math.min(node.maxRanks, math.max(node.ranksPurchased or 0, node.currentRank or 0, node.activeRank or 0))
end

-- Forever/Core.lua calls this with each refresh. A tree the client cannot read yet
-- keeps what was saved.
function lv.SaveLegacyPerks(db)
    if not (C_Traits and C_Traits.GetConfigIDByTreeID and C_Traits.GetTreeNodes and C_Traits.GetNodeInfo) then return end
    for _, tree in ipairs(TREES) do
        local configID = Number(C_Traits.GetConfigIDByTreeID, tree.id)
        local list, ranks = {}, {}
        for _, nodeID in ipairs(configID and configID > 0 and Table(C_Traits.GetTreeNodes, tree.id) or {}) do
            local perk, rank = ReadPerk(configID, nodeID)
            if perk then
                list[#list + 1] = perk
                if rank > 0 then ranks[nodeID] = rank end
            end
        end
        if #list > 0 then
            table.sort(list, function(a, b)
                if a.y ~= b.y then return a.y < b.y end
                if a.x ~= b.x then return a.x < b.x end
                return a.node < b.node
            end)
            perks[tree.id] = list
            db.legacy = db.legacy or { perks = {} }
            db.legacy.perks[tree.id] = ranks
            local currency = Table(C_Traits.GetTreeCurrencyInfo, configID, tree.id, false)
            local available = currency and currency[1] and tonumber(currency[1].quantity)
            if available then db.legacy.available = available end
        end
    end
end

local function TreeEntry(charKey, tree)
    local saved = LiteVaultDB[charKey].legacy
    local ranks = saved and saved.perks[tree.id]
    if not ranks then return nil end
    local entry = { name = lv.GetCharacterName(charKey), done = 0, total = 0, criteria = {} }
    for i, perk in ipairs(perks[tree.id]) do
        local rank = math.min(ranks[perk.node] or 0, perk.max)
        entry.done, entry.total = entry.done + rank, entry.total + perk.max
        entry.criteria[i] = {
            name = perk.icon and string.format("|T%s:16:16:0:0:64:64:5:59:5:59|t %s", tostring(perk.icon), perk.name) or perk.name,
            done = rank >= perk.max, quantity = rank, required = perk.max, info = { note = perk.note ~= "" and perk.note or nil },
        }
    end
    return entry
end

-- One entry per character, the logged-in one first.
local function TreeEntries(tree)
    local entries = {}
    if not perks[tree.id] then return entries end
    local current = LiteVaultDB[lv.PLAYER_KEY]
    if current then entries[1] = TreeEntry(lv.PLAYER_KEY, tree) end
    for _, charKey in ipairs(LiteVaultOrder) do
        local data = LiteVaultDB[charKey]
        if charKey ~= lv.PLAYER_KEY and type(data) == "table" and not data.isIgnored then
            entries[#entries + 1] = TreeEntry(charKey, tree)
        end
    end
    return entries
end

local function PerkCards()
    local cards = {}
    for i, tree in ipairs(TREES) do
        local entries = TreeEntries(tree)
        cards[i] = {
            name = tree.name or L[tree.key], color = tree.color, desc = L["TEXT_LEGACY_PERKS_DESC"], summary = " ",
            entries = entries, getEntries = function() return TreeEntries(tree) end, available = #entries > 0,
            done = entries[1] and entries[1].done or 0, total = entries[1] and entries[1].total or 1,
            icon = perks[tree.id] and perks[tree.id][1].icon,
        }
    end
    return cards
end

-- ============================================================
-- THE TAB
-- ============================================================

function lv.GetLegacyCards(section)
    if section == "meta" then return PerkCards() end
    local cards = ChallengeCards()
    local rewards = RewardCard()
    if rewards then table.insert(cards, 1, rewards) end
    return cards
end

-- The line under the title.
function lv.GetLegacySummary()
    local text = string.format(L["TEXT_LEGACY_SUMMARY_FMT"], PointsEarned())
    local saved = LiteVaultDB[lv.PLAYER_KEY] and LiteVaultDB[lv.PLAYER_KEY].legacy
    if saved and saved.available then
        local spent = 0
        for _, ranks in pairs(saved.perks) do
            for _, rank in pairs(ranks) do spent = spent + rank end
        end
        text = text .. lv.TextSeparator() .. string.format(L["TEXT_LEGACY_SPENT_FMT"], spent, saved.available)
    end
    return text
end

local events, waiting = CreateFrame("Frame"), false
for _, event in ipairs({ "PLAYER_ENTERING_WORLD", "RECEIVED_ACHIEVEMENT_LIST", "ACHIEVEMENT_EARNED", "TRAIT_CONFIG_UPDATED", "TRAIT_TREE_CURRENCY_INFO_UPDATED", "MAJOR_FACTION_RENOWN_LEVEL_CHANGED" }) do
    pcall(events.RegisterEvent, events, event)
end
events:SetScript("OnEvent", function(_, event)
    if event == "PLAYER_ENTERING_WORLD" or event == "RECEIVED_ACHIEVEMENT_LIST" or event == "ACHIEVEMENT_EARNED" then groups = nil end
    if waiting then return end
    waiting = true
    C_Timer.After(0.5, function()
        waiting = false
        local db = lv.PLAYER_KEY and LiteVaultDB[lv.PLAYER_KEY]
        if type(db) == "table" then lv.SaveLegacyPerks(db) end
        if lv.RefreshAchievementsView then lv.RefreshAchievementsView() end
    end)
end)
