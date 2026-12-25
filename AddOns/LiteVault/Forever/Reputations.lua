-- Forever/Reputations.lua - WoW Forever's reputations for Retail's Factions tab
-- (UI.lua, loaded after this). The factions, their names and groups come from the
-- game. The list shows the current character's standings; choosing a faction
-- lists every character's standing with it.
local addonName, lv = ...
local L = lv.L

local EXALTED = 8
local VISIBLE_ROWS = 9 -- as many of Retail's faction cards as fit in the window

-- Used when the client does not provide FACTION_BAR_COLORS.
local COLORS = {
    { 0.80, 0.30, 0.22 }, { 0.80, 0.30, 0.22 }, { 0.75, 0.27, 0 }, { 0.90, 0.70, 0 },
    { 0, 0.60, 0.10 }, { 0, 0.60, 0.10 }, { 0, 0.60, 0.10 }, { 0, 0.60, 0.10 },
}
local UNKNOWN_COLOR = { 0.45, 0.45, 0.45 }

local function StandingColor(standing)
    local color = FACTION_BAR_COLORS and FACTION_BAR_COLORS[standing]
    if color then return { color.r, color.g, color.b } end
    return COLORS[standing] or UNKNOWN_COLOR
end

local function StandingName(standing)
    return _G["FACTION_STANDING_LABEL" .. standing] or tostring(standing)
end

-- ============================================================
-- READING REPUTATIONS
-- Saved per character as reputations[factionID] = { standing, earned, needed },
-- with names and groups shared in LiteVaultDB.foreverFactions.
-- ============================================================

local lastFullScan = -10
local currentOrder = {} -- the current character's faction IDs, in the game's order

local function IsReadable(...)
    if not issecretvalue then return true end
    for i = 1, select("#", ...) do
        if issecretvalue((select(i, ...))) then return false end
    end
    return true
end

-- Saves one faction. Returns true when something changed.
local function SaveFaction(db, data)
    if not IsReadable(data.factionID, data.name, data.reaction, data.currentStanding) then return false end
    local id, standing = data.factionID, data.reaction
    if type(id) ~= "number" or id <= 0 or type(standing) ~= "number" or standing < 1 then return false end
    local low = data.currentReactionThreshold or 0
    local earned = math.max(0, (data.currentStanding or 0) - low)
    local needed = math.max(0, (data.nextReactionThreshold or 0) - low)
    db.reputations = db.reputations or {}
    local saved = db.reputations[id]
    if saved and saved.standing == standing and saved.earned == earned and saved.needed == needed then return false end
    db.reputations[id] = { standing = standing, earned = earned, needed = needed }
    return true
end

local function CurrentRecord()
    local db = lv.PLAYER_KEY and LiteVaultDB[lv.PLAYER_KEY]
    return type(db) == "table" and C_Reputation and C_Reputation.GetFactionDataByIndex and db or nil
end

-- Reads the whole list. Closed groups hide their factions, so they are opened
-- first and closed again after.
local function ScanAll()
    local db = CurrentRecord()
    if not db then return false end
    lastFullScan = GetTime()
    local api, opened = C_Reputation, {}
    local index = 1
    while index <= api.GetNumFactions() do
        local data = api.GetFactionDataByIndex(index)
        if data and data.isHeader and data.isCollapsed and api.ExpandFactionHeader and api.CollapseFactionHeader then
            api.ExpandFactionHeader(index)
            opened[#opened + 1] = index
        end
        index = index + 1
    end

    LiteVaultDB.foreverFactions = LiteVaultDB.foreverFactions or {}
    local order, group, changed = {}, nil, false
    for i = 1, api.GetNumFactions() do
        local data = api.GetFactionDataByIndex(i)
        if data and IsReadable(data.name, data.factionID) then
            if data.isHeader and not data.isHeaderWithRep then
                group = data.name
            else
                changed = SaveFaction(db, data) or changed
                if db.reputations and db.reputations[data.factionID] then
                    LiteVaultDB.foreverFactions[data.factionID] = { name = data.name, group = group }
                    order[#order + 1] = data.factionID
                end
            end
        end
    end

    -- Last opened first, so the earlier positions are still right.
    for i = #opened, 1, -1 do api.CollapseFactionHeader(opened[i]) end
    if #order > 0 then
        changed = changed or #order ~= #currentOrder
        currentOrder = order
    end
    return changed
end

-- Cheap refresh for a reputation gain: only factions already known.
local function UpdateKnown()
    local db = CurrentRecord()
    if not (db and db.reputations and C_Reputation.GetFactionDataByID) then return false end
    local changed, seen = false, {}
    for _, id in ipairs(currentOrder) do
        seen[id] = true
        local data = C_Reputation.GetFactionDataByID(id)
        if data then changed = SaveFaction(db, data) or changed end
    end
    -- A faction met just now shows up in an open group.
    for i = 1, C_Reputation.GetNumFactions() do
        local data = C_Reputation.GetFactionDataByIndex(i)
        if data and IsReadable(data.factionID) and (not data.isHeader or data.isHeaderWithRep)
            and (data.factionID or 0) > 0 and not seen[data.factionID] then
            return ScanAll() or changed
        end
    end
    return changed
end

-- ============================================================
-- THE LIST
-- Retail's window is built with a fixed set of cards. These slots are what its
-- cards show; scrolling changes which factions the slots hold.
-- ============================================================

local slots, shownList, offset, selected = {}, {}, 0, nil
for i = 1, VISIBLE_ROWS do slots[i] = { short = "", color = UNKNOWN_COLOR } end

function lv.GetForeverFactionCards() return slots end

-- Characters on the Dashboard whose reputations have been read.
local function TrackedCharacters()
    local list = {}
    for _, charKey in ipairs(LiteVaultOrder) do
        local data = LiteVaultDB[charKey]
        if type(data) == "table" and data.reputations and not data.isIgnored
            and (not data.region or data.region == lv.REGION) then
            list[#list + 1] = { key = charKey, data = data }
        end
    end
    return list
end

-- The current character's factions in the game's order, then any that only other
-- characters have met.
local function BuildList()
    local list, seen, others = {}, {}, {}
    local known = LiteVaultDB.foreverFactions or {}
    for _, id in ipairs(currentOrder) do
        if known[id] and not seen[id] then
            seen[id] = true
            list[#list + 1] = id
        end
    end
    for _, character in ipairs(TrackedCharacters()) do
        for id in pairs(character.data.reputations) do
            if known[id] and not seen[id] then
                seen[id] = true
                others[#others + 1] = id
            end
        end
    end
    table.sort(others, function(a, b)
        local first, second = known[a], known[b]
        if (first.group or "") ~= (second.group or "") then return (first.group or "") < (second.group or "") end
        return first.name < second.name
    end)
    for _, id in ipairs(others) do list[#list + 1] = id end
    return list
end

-- Up to two initials for the round emblem ("The Argent Dawn" -> "AD").
local function Initials(name)
    local letters = {}
    for word in name:gsub("^The ", ""):gmatch("%S+") do
        local letter = word:match("^[%u\194-\244][\128-\191]*")
        if letter and #letters < 2 then letters[#letters + 1] = letter end
    end
    return #letters > 0 and table.concat(letters) or name:match("^[%z\1-\127\194-\244][\128-\191]*") or ""
end

-- The game has no picture for these factions, so each gets one of its icons. A
-- number is an item, here the faction's own tabard. The first one this client has
-- is shown; without any, the card keeps the initials.
local ICONS = {
    -- Cities
    [47] = { "inv_misc_tournaments_symbol_dwarf" },     -- Ironforge
    [54] = { "inv_misc_tournaments_symbol_gnome" },     -- Gnomeregan
    [68] = { "inv_misc_tournaments_symbol_scourge" },   -- Undercity
    [69] = { "inv_misc_tournaments_banner_nightelf" },  -- Darnassus
    [72] = { "inv_misc_tournaments_symbol_human" },     -- Stormwind
    [76] = { "inv_misc_tournaments_symbol_orc" },       -- Orgrimmar
    [81] = { "inv_misc_tournaments_symbol_tauren" },    -- Thunder Bluff
    [530] = { "inv_misc_tournaments_symbol_troll" },    -- Darkspear Trolls
    -- Battlegrounds
    [509] = { "inv_bannerpvp_02" },                     -- The League of Arathor
    [510] = { "inv_bannerpvp_01" },                     -- The Defilers
    [729] = { "inv_bannerpvp_01" },                     -- Frostwolf Clan
    [730] = { "inv_bannerpvp_02" },                     -- Stormpike Guard
    [889] = { "inv_bannerpvp_01" },                     -- Warsong Outriders
    [890] = { "inv_bannerpvp_02" },                     -- Silverwing Sentinels
    -- World
    [59] = { "inv_ingot_mithril" },                     -- Thorium Brotherhood
    [87] = { "inv_helmet_66" },                         -- Bloodsail Buccaneers
    [270] = { "inv_jewelry_ring_46" },                  -- Zandalar Tribe
    [529] = { "inv_jewelry_talisman_07" },              -- Argent Dawn
    [576] = { "inv_misc_horn_01" },                     -- Timbermaw Hold
    [589] = { "ability_mount_pinktiger" },              -- Wintersaber Trainers
    [609] = { "ability_racial_ultravision" },           -- Cenarion Circle
    [749] = { "spell_shadow_demonbreath" },             -- Hydraxian Waterlords
    [910] = { "inv_misc_head_dragon_bronze" },          -- Brood of Nozdormu
    [70] = { "ability_rogue_eviscerate" },              -- Syndicate
    [92] = { "inv_misc_foot_centaur" },                 -- Gelkis Clan Centaur
    [93] = { "inv_misc_head_centaur_01", "inv_misc_foot_centaur" }, -- Magram Clan Centaur
    [349] = { "ability_stealth" },                      -- Ravenholdt
    [630] = { "ability_mount_raptor" },                 -- Ravasaur Trainers
    [809] = { "inv_misc_book_09" },                     -- Shen'dralar
    [909] = { "inv_misc_ticket_tarot_maelstrom_01" },   -- Darkmoon Faire
    -- Goblin towns
    [169] = { "inv_misc_coin_16" },                     -- Steamwheedle Cartel
    [21] = { "inv_misc_coin_01" },                      -- Booty Bay
    [369] = { "inv_misc_gear_01" },                     -- Gadgetzan
    [470] = { "inv_misc_spyglass_03" },                 -- Ratchet
    [577] = { "spell_frost_frostbolt02" },              -- Everlook
    [2827] = { "inv_misc_bomb_04" },                    -- Powderfuse
    -- New in Forever
    [2719] = { "ability_hunter_eagleeye" },             -- Cenarion Scouts
    [2778] = { "spell_nature_cyclone" },                -- Windshapers
    [2779] = { "inv_misc_book_11" },                    -- High Order
    [2782] = { "achievement_reputation_ogre", "ability_smash" }, -- Bolder'ok Clan (ogres)
    [2826] = { "ability_mount_ridinghorse" },           -- Brotherhood of the Horse
    [2586] = { 262765, "inv_box_01" },                  -- Azeroth Commerce Authority
    [2587] = { 262764, "inv_box_02" },                  -- Durotar Supply and Logistics
    [2740] = { "achievement_reputation_kirintor", "spell_holy_magicalsentry" }, -- Kirin Tor
    [2747] = { "inv_misc_pelt_bear_03" },               -- Barkskin Burrow
    [2758] = { "ability_druid_catform" },               -- Nightclaw Druids
    [2765] = { 274025, "spell_nature_healingtouch" },   -- Guardians of Hyjal
    [2787] = { "spell_nature_earthbind", "spell_nature_lightning" }, -- Earthen Ring
    [2819] = { "ability_eyeoftheowl" },                 -- The Watchers
}
local QUESTION_MARK = 134400 -- the game's picture for an unknown item
local foundIcons = {}

local function FactionIcon(id)
    if foundIcons[id] then return foundIcons[id] end
    for _, icon in ipairs(ICONS[id] or {}) do
        local texture
        if type(icon) == "number" then
            texture = C_Item and C_Item.GetItemIconByID and C_Item.GetItemIconByID(icon)
            if texture == QUESTION_MARK then texture = nil end
        else
            local path = "Interface\\Icons\\" .. icon
            texture = (not GetFileIDFromPath or GetFileIDFromPath(path)) and path or nil
        end
        if texture then
            foundIcons[id] = texture
            return texture
        end
    end
end

local function Reputation(charKey, id)
    local data = charKey and LiteVaultDB[charKey]
    return type(data) == "table" and data.reputations and data.reputations[id] or nil
end

local scrollBar
local function FillSlots()
    shownList = BuildList()
    offset = math.max(0, math.min(offset, #shownList - VISIBLE_ROWS))
    local selectedExists = false
    for _, id in ipairs(shownList) do selectedExists = selectedExists or id == selected end
    if not selectedExists then selected = shownList[1] end
    for i, slot in ipairs(slots) do
        local id = shownList[offset + i]
        local faction = id and LiteVaultDB.foreverFactions[id]
        local reputation = id and Reputation(lv.PLAYER_KEY, id)
        slot.key = id
        slot.labelKey = faction and faction.name or ""
        slot.short = faction and Initials(faction.name) or ""
        slot.icon = faction and FactionIcon(id) or nil
        slot.color = reputation and StandingColor(reputation.standing) or UNKNOWN_COLOR
    end
    if scrollBar then
        local hidden = math.max(0, #shownList - VISIBLE_ROWS)
        scrollBar:SetMinMaxValues(0, hidden)
        scrollBar:SetValue(offset)
        scrollBar:SetShown(hidden > 0)
    end
end

-- Called by UI.lua each time it draws the tab: fills the cards and returns the
-- selected faction, keeping the one just clicked.
function lv.PrepareForeverFactions(clicked)
    if clicked then selected = clicked end
    FillSlots()
    return selected
end

-- A card's standing, in the form Retail uses for factions without renown.
function lv.GetForeverFactionDetails(id)
    local faction = id and LiteVaultDB and LiteVaultDB.foreverFactions and LiteVaultDB.foreverFactions[id]
    -- "customFriendship" shows only the name when there is no progress to show.
    local details = { kind = "customFriendship", mode = id, name = faction and faction.name, reactionName = "--", earned = 0, threshold = 0 }
    local reputation = Reputation(lv.PLAYER_KEY, id)
    if reputation then
        details.reactionName = StandingName(reputation.standing)
        details.earned, details.threshold = reputation.earned, reputation.needed
        details.isAtMaxRenown = reputation.standing == EXALTED
    end
    return details
end

-- The panel on the right: the faction's name and group, and a row for every
-- character that has met it, best standing first.
function lv.GetForeverFactionPanel(id)
    local faction = id and LiteVaultDB.foreverFactions and LiteVaultDB.foreverFactions[id]
    if not faction then return "", "", {} end
    local rows = {}
    for _, character in ipairs(TrackedCharacters()) do
        local reputation = character.data.reputations[id]
        if reputation then
            local class = C_ClassColor.GetClassColor(character.data.class)
            local name = lv.GetCharacterName(character.key)
            local atMax = reputation.standing == EXALTED or reputation.needed <= 0
            rows[#rows + 1] = {
                name = class and string.format("|c%s%s|r", class:GenerateHexColor(), name) or name,
                statusText = StandingName(reputation.standing),
                color = StandingColor(reputation.standing),
                who = atMax and "" or lv.FormatGoldThousands(reputation.earned) .. " / " .. lv.FormatGoldThousands(reputation.needed),
                standing = reputation.standing, earned = reputation.earned, position = #rows,
            }
        end
    end
    table.sort(rows, function(a, b)
        if a.standing ~= b.standing then return a.standing > b.standing end
        if a.earned ~= b.earned then return a.earned > b.earned end
        return a.position < b.position
    end)
    return faction.name, faction.group or "", rows
end

-- ============================================================
-- SCROLLING
-- ============================================================

local function ScrollTo(position)
    position = math.max(0, math.min(math.floor(position + 0.5), #shownList - VISIBLE_ROWS))
    if position == offset then return end
    offset = position
    GameTooltip:Hide()
    lv.UpdateFactionWeeklyWindow()
end

-- Called once by Forever/Main.lua, when Retail's window exists.
function lv.InitForeverFactions()
    for _, card in ipairs(lv.factionCards) do
        card.emblemIcon:SetTexCoord(0.08, 0.92, 0.08, 0.92) -- cuts off the icon's own border
        card:EnableMouseWheel(true)
        card:SetScript("OnMouseWheel", function(_, delta) ScrollTo(offset - delta) end)
    end
    -- In the gap between the list and the panel; hidden with the panel.
    scrollBar = CreateFrame("Slider", nil, LiteVaultFactionWeeklyFrame)
    scrollBar:SetOrientation("VERTICAL")
    scrollBar:SetPoint("TOPRIGHT", LiteVaultFactionWeeklyFrame, "TOPLEFT", -6, 0)
    scrollBar:SetSize(8, VISIBLE_ROWS * 69 - 6)
    scrollBar:EnableMouse(true)
    scrollBar:SetMinMaxValues(0, 0)
    scrollBar:SetValueStep(1)
    scrollBar:SetObeyStepOnDrag(true)
    scrollBar:SetValue(0)
    scrollBar.track = scrollBar:CreateTexture(nil, "BACKGROUND")
    scrollBar.track:SetAllPoints()
    scrollBar.thumb = scrollBar:CreateTexture(nil, "ARTWORK")
    scrollBar.thumb:SetSize(8, 60)
    scrollBar:SetThumbTexture(scrollBar.thumb)
    local function Paint()
        local theme = lv.GetTheme()
        local track, thumb = theme.dataBoxBg, theme.borderPrimary
        scrollBar.track:SetColorTexture(track[1], track[2], track[3], 1)
        scrollBar.thumb:SetColorTexture(thumb[1], thumb[2], thumb[3], 1)
    end
    Paint()
    lv.RegisterThemedElement(scrollBar, Paint)
    scrollBar:SetScript("OnValueChanged", function(_, value) ScrollTo(value) end)
    lv.ForeverFactionScrollBar = scrollBar
end

-- Opens the tab with a fresh, complete list.
function lv.ShowForeverFactions()
    ScanAll()
    lv.ShowFactionSection()
end

-- ============================================================
-- EVENTS
-- ============================================================

local queued, needsFullScan = false, false
local function QueueScan(full)
    needsFullScan = needsFullScan or full
    if queued then return end
    queued = true
    C_Timer.After(full and 2 or 0.5, function()
        queued = false
        local changed
        if needsFullScan or #currentOrder == 0 then changed = ScanAll() else changed = UpdateKnown() end
        needsFullScan = false
        if changed and lv.LVWindow:IsShown() and lv.GetMainView() == "factions" then lv.UpdateFactionWeeklyWindow() end
    end)
end

local events = CreateFrame("Frame")
for _, event in ipairs({ "PLAYER_ENTERING_WORLD", "UPDATE_FACTION" }) do
    pcall(events.RegisterEvent, events, event)
end
events:SetScript("OnEvent", function(_, event)
    -- Opening and closing groups can raise UPDATE_FACTION; answering that with
    -- another scan could repeat forever.
    if event == "UPDATE_FACTION" and GetTime() - lastFullScan < 1 then return end
    QueueScan(event == "PLAYER_ENTERING_WORLD")
end)
