--- Kaliel's Tracker
--- Copyright (c) 2012-2026, Marouan Sabbagh <mar.sabbagh@gmail.com>
--- All Rights Reserved.
---
--- This file is part of addon Kaliel's Tracker.

---@type KT
local addonName, KT = ...

KT.TITLE = C_AddOns.GetAddOnMetadata(addonName, "Title")
KT.VERSION = C_AddOns.GetAddOnMetadata(addonName, "Version")
KT.AUTHOR = C_AddOns.GetAddOnMetadata(addonName, "Author")
KT.LOCALE = GetLocale()

do
    local version, build = GetBuildInfo()
    KT.FLAVOR = {
        name = "",
        slug = "",
        version = version,
        build = build
    }
end

KT.IS_WOW_RETAIL = (WOW_PROJECT_ID == WOW_PROJECT_MAINLINE)
KT.IS_WOW_FOREVER = (WOW_PROJECT_ID == WOW_PROJECT_CAMELOT)
KT.IS_WOW_MODERN = (KT.IS_WOW_RETAIL or KT.IS_WOW_FOREVER)

KT.MIN_COMPATIBLE_VERSION = "7.0.0"

KT.PATH = "Interface\\AddOns\\"..addonName.."\\"
KT.MEDIA_PATH = KT.PATH.."Media\\"

KT.MODULES = {}

KT.QUEST_DASH = "- "
KT_QUEST_DASH = KT.QUEST_DASH
KT.RETRIEVING_DATA = RETRIEVING_DATA.."..."

KT.TRACKER_DEFAULT_COLOR = { r = 0.93, g = 0.76, b = 0 }

KT.PLAYER_FACTION_COLORS = {
    Horde = "ff0000",
    Alliance = "007fff"
}

KT.QUALITY_COLORS = {
    Poor = "9d9d9d",
    Common = "ffffff",
    Uncommon = "1eff00",
    Rare = "0070dd",
    Epic = "a335ee",
    Legendary = "ff8000",
    Artifact = "e6cc80"
}

KT.AZERITE_CURRENCY_ID = C_CurrencyInfo.GetAzeriteCurrencyID()
KT.WAR_RESOURCES_CURRENCY_ID = C_CurrencyInfo.GetWarResourcesCurrencyID()
KT.ORDER_RESOURCES_CURRENCY_ID = 1220

KT.WORLD_QUEST_REWARD_TYPE_FLAG_MONEY = 0x0001
KT.WORLD_QUEST_REWARD_TYPE_FLAG_RESOURCES = 0x0002
KT.WORLD_QUEST_REWARD_TYPE_FLAG_ARTIFACT_POWER = 0x0004
KT.WORLD_QUEST_REWARD_TYPE_FLAG_MATERIALS = 0x0008
KT.WORLD_QUEST_REWARD_TYPE_FLAG_EQUIPMENT = 0x0010
KT.WORLD_QUEST_REWARD_TYPE_FLAG_REPUTATION = 0x0020
KT.WORLD_QUEST_REWARD_TYPE_FLAG_OTHERS = 0x10000

-- Tags
KT.QUEST_TAGS = {
    [Enum.QuestTag.Group] = "g",
    [Enum.QuestTag.Dungeon] = "d",
    [Enum.QuestTag.Heroic] = "hc",
    [Enum.QuestTag.Raid] = "r",
    [Enum.QuestTag.Raid10] = "r10",
    [Enum.QuestTag.Raid25] = "r25",
    [Enum.QuestTag.Delve] = "de",
    [Enum.QuestTag.Scenario] = "s",
    [Enum.QuestTag.Account] = "a",
    [Enum.QuestTag.PvP] = "pvp",
    [Enum.QuestTag.Legendary] = "leg",
}

KT.INSTANCE_TAGS = {
    [Enum.QuestTag.Dungeon] = true,
    [Enum.QuestTag.Heroic] = true,
    [Enum.QuestTag.Raid] = true,
    [Enum.QuestTag.Raid10] = true,
    [Enum.QuestTag.Raid25] = true,
    [Enum.QuestTag.Scenario] = true,
    [Enum.QuestTag.Delve] = true
}

-- Excluded Quest Items
KT.EXCLUDED_QUEST_ITEMS = {
    [85113] = true  -- Special Assignment: Storm's a Brewin
}

-- Locations
local MAP_CONTINENT_OVERRIDES = {
    [2509] = { mapID = 2512 },        -- Vaults of Atal'Utek
    [2600] = { mapID = 2405 },        -- Naigtal
    [2599] = { mapID = 2405 },        -- Val
    [2444] = { mapID = 2405 },        -- Slayer's Rise
    [2405] = { mapID = 2405 },        -- Voidstorm
    [2413] = { mapID = 2413 },        -- Harandar
    [2541] = { mapID = 2541 },        -- Arcantina
    [2351] = { mapID = 2351 },        -- Razorwind Shores (Housing)
    [2352] = { mapID = 2352 },        -- Founder's Point (Housing)
    [2472] = { mapID = 2371 },        -- Tazavesh
    [2371] = { mapID = 2371 },        -- K'aresh
    [2346] = { mapID = 2214 },        -- Undermine
    [2369] = { mapID = 2369 },        -- Siren Isle
    [2200] = { mapID = 2200 },        -- Emerald Dream
    [2133] = { mapID = 2133 },        -- Zaralek Cavern
    [1970] = { mapID = 1970 },        -- Zereth Mortis
    [1961] = { mapID = 1543 },        -- Korthia
    [1662] = { mapID = 1565 },        -- Queen's Conservatory
    [1355] = { mapID = 1355 },        -- Nazjatar
    [2214] = { virtualID = 2274.1 },  -- The Ringing Deeps
    [2215] = { virtualID = 2274.1 },  -- Hallowfall
    [2255] = { virtualID = 2274.1 },  -- Azj-Kahet
    [2256] = { virtualID = 2274.1 },  -- Azj-Kahet - Lower
    [2213] = { virtualID = 2274.1 },  -- City of Threads
}
KT.MAP_CONTINENT_INFO = setmetatable({}, {
    __index = function(self, mapID)
        local info = MapUtil.GetMapParentInfo(mapID, Enum.UIMapType.Continent)
        if info then
            local data = MAP_CONTINENT_OVERRIDES[mapID]
            if data and data.mapID then
                info.KTmapID = data.mapID
            elseif data and data.virtualID then
                info.KTmapID = data.virtualID
            else
                info.KTmapID = info.mapID
            end
            rawset(self, mapID, info)
        end
        return info
    end
})

KT.MAP_ZONE_OVERRIDES = {
    [2536] = 2437,  -- Zul'Aman > Atal'Aman
}

-- Visibility
KT.VISIBILITY_CONTEXTS = {
    "world",
    "city",
    "house",
    "dungeon",
    "mythicplus",
    "raid",
    "arena",
    "battleground",
    "petbattle",
    "rare"
}
KT.VISIBILITY_CONTEXTS_LOCALIZED = {
    world = "World",
    city = "City",
    house = "House",
    dungeon = "Dungeon",
    mythicplus = "Mythic+",
    raid = "Raid",
    arena = "Arena",
    battleground = "Battleground",
    petbattle = "Pet Battle",
    rare = "Rare NPC"
}

-- Major Cities
KT.MAJOR_CITY_MAPS = {
    -- Kalimdor
    [85]   = "Orgrimmar",
    [88]   = "Thunder Bluff",
    [89]   = "Darnassus",
    [381]  = "Darnassus",
    [103]  = "The Exodar",
    -- Eastern Kingdoms
    [84]   = "Stormwind City",
    [87]   = "Ironforge",
    [90]   = "Undercity",
    [382]  = "Undercity",
    [110]  = "Silvermoon City",
    -- Outland
    [111]  = "Shattrath City",
    [301]  = "Shattrath City",
    [481]  = "Shattrath City",
    -- Northrend
    [125]  = "Dalaran (Northrend)",
    [126]  = "Dalaran (Northrend)",
    -- Pandaria
    [321]  = "Shrine of Two Moons",
    [322]  = "Shrine of Seven Stars",
    [393]  = "Shrine of Two Moons",
    [394]  = "Shrine of Seven Stars",
    -- Broken Isles
    [627]  = "Dalaran (Broken Isles)",
    [628]  = "Dalaran (Broken Isles)",
    -- Zandalar
    [1165] = "Dazar'alor",
    -- Kul Tiras
    [1161] = "Boralus",
    -- Shadowlands
    [1670] = "Oribos",
    [1671] = "Oribos",
    [1672] = "Oribos",
    [1673] = "Oribos",
    -- Dragon Isles
    [2112] = "Valdrakken",
    -- Khaz Algar
    [2339] = "Dornogal",
    -- Quel'Thalas
    [2393] = "Silvermoon City",
}

-- Menu Buttons
KT.BUTTON = {
    QUESTLOG = QuestLogMicroButton,
    ACHIEVEMENTS = AchievementMicroButton,
}

-- Keybindings
KT.KEYBINDINGS = {
    keyBindCollapse = { frameName = addonName.."MinimizeButton" },
    keyBindHide = { frameName = "KT_BindingButton" },
    keyBindClosestQuest = { frameName = addonName.."MinimizeButton", mouse = "RightButton" },
    EXTRAACTIONBUTTON1 = false
}

-- Language
KT.LANG = {
    enUS = { code = "EN", name = "English" },
    deDE = { code = "DE", name = "Deutsch" },
    frFR = { code = "FR", name = "Français" },
    esES = { code = "ES", name = "Español" },
    esMX = { code = "ES", name = "Español" },
    ptBR = { code = "PT", name = "Português" },
    itIT = { code = "IT", name = "Italiano" },
    ruRU = { code = "RU", name = "Русский" },
    koKR = { code = "KO", name = "한국어" },
    zhCN = { code = "CN", name = "简体中文" },
    zhTW = { code = "TW", name = "繁體中文" },
}

-- Texts
KT.FORMAT_LABEL_VALUE = "%s: %s"
KT.FORMAT_TEXT_HINT = "%s |cffaaaaaa(%s)|r"
KT.FORMAT = {
    TEXT_BOLD = "|cff00ffe3%s|r",
    COLOR_WARNING = "|cffff7f00%s|r",
    COLOR_WARNING2 = "|cffff4200%s|r"
}
KT.TEXT = {
    TRACKER_QUESTLOG = QUESTLOG_BUTTON,
    TRACKER_ACHIEVEMENTS = ACHIEVEMENT_BUTTON,
    ADDON_IS_ACTIVE = "|cff00ffffAddon "..KT.TITLE.." is active.|r",
    ADDON_IS_ACTIVE_DISABLED = "|cff00ffffAddon "..KT.TITLE.." is active. Some options are disabled.|r",
    ADDON_IS_ACTIVE_INTEGRATION = "|cff00ffffAddon "..KT.TITLE.." is active, and %s integration is enabled.|r",
    ADDON_IS_CONTROLLED = "|cff00ffffControlled by addon "..KT.TITLE..".|r",
    OPTION_NEW = "|cffff7fff[New]|r",
    OPTION_BETA = "|cffff7fff[Beta]|r",
    OPTION_EXPERIMENTAL = "|cffff7fff[Experimental]|r",
    OPTION_RELOADUI = "|cffff7f00Note:|r Requires Reload UI.",
    OPTION_RELOADUI_ENABLE_DISABLE = "|cffff7f00Note:|r Enabling or disabling requires Reload UI.",
    OPTION_CONTROLS_VISIBILITY_LEGEND = "\n * Normal / Heroic / Mythic / Scenario / Delve",
    OPTION_CONTROLS_VISIBILITY_LEGEND_MARKER = " *",
}
if PLAYER_DIFFICULTY_MYTHIC_PLUS and MAP_LEGEND_DELVE then
    KT.TEXT.OPTION_MODULES_SCENARIO_LEGEND = "\n * "..TRACKER_HEADER_DUNGEON.." / "..PLAYER_DIFFICULTY_MYTHIC_PLUS.." / "..CHALLENGE_MODE.." / "..TRACKER_HEADER_SCENARIO.." / "..MAP_LEGEND_DELVE.." / "..TRACKER_HEADER_PROVINGGROUNDS
else
    KT.TEXT.OPTION_MODULES_SCENARIO_LEGEND = "\n * "..TRACKER_HEADER_DUNGEON.." / "..CHALLENGE_MODE.." / "..TRACKER_HEADER_SCENARIO.." / "..TRACKER_HEADER_PROVINGGROUNDS
end

-- Base Constants
KT_OBJECTIVE_TRACKER_COLOR["Header"] = { r = 1, g = 0.5, b = 0 }                 -- orange
KT_OBJECTIVE_TRACKER_COLOR["Complete"] = { r = 0.1, g = 0.85, b = 0.1 }          -- green
KT_OBJECTIVE_TRACKER_COLOR["CompleteHighlight"] = { r = 0, g = 1, b = 0 }        -- green
KT_OBJECTIVE_TRACKER_COLOR["TimeLeft2"] = { r = 0, g = 0.5, b = 1 }              -- blue
KT_OBJECTIVE_TRACKER_COLOR["TimeLeft2Highlight"] = { r = 0.3, g = 0.65, b = 1 }  -- blue
KT_OBJECTIVE_TRACKER_COLOR["Label"] = { r = 0.5, g = 0.5, b = 0.5 }              -- gray
KT_OBJECTIVE_TRACKER_COLOR["LabelHighlight"] = { r = 0.6, g = 0.6, b = 0.6 }     -- gray
KT_OBJECTIVE_TRACKER_COLOR["Zone"] = { r = 0.1, g = 0.65, b = 1 }                -- blue
KT_OBJECTIVE_TRACKER_COLOR["ZoneHighlight"] = { r = 0.3, g = 0.8, b = 1 }        -- blue
KT_OBJECTIVE_TRACKER_COLOR["Inactive"] = GRAY_FONT_COLOR                         -- gray
KT_OBJECTIVE_TRACKER_COLOR["InactiveHighlight"] = LIGHTGRAY_FONT_COLOR           -- gray
KT_OBJECTIVE_TRACKER_COLOR["Header"].reverse = KT_OBJECTIVE_TRACKER_COLOR["HeaderHighlight"]
KT_OBJECTIVE_TRACKER_COLOR["HeaderHighlight"].reverse = KT_OBJECTIVE_TRACKER_COLOR["Header"]
KT_OBJECTIVE_TRACKER_COLOR["Complete"].reverse = KT_OBJECTIVE_TRACKER_COLOR["CompleteHighlight"]
KT_OBJECTIVE_TRACKER_COLOR["CompleteHighlight"].reverse = KT_OBJECTIVE_TRACKER_COLOR["Complete"]
KT_OBJECTIVE_TRACKER_COLOR["TimeLeft2"].reverse = KT_OBJECTIVE_TRACKER_COLOR["TimeLeft2Highlight"]
KT_OBJECTIVE_TRACKER_COLOR["TimeLeft2Highlight"].reverse = KT_OBJECTIVE_TRACKER_COLOR["TimeLeft2"]
KT_OBJECTIVE_TRACKER_COLOR["Label"].reverse = KT_OBJECTIVE_TRACKER_COLOR["LabelHighlight"]
KT_OBJECTIVE_TRACKER_COLOR["LabelHighlight"].reverse = KT_OBJECTIVE_TRACKER_COLOR["Label"]
KT_OBJECTIVE_TRACKER_COLOR["Zone"].reverse = KT_OBJECTIVE_TRACKER_COLOR["ZoneHighlight"]
KT_OBJECTIVE_TRACKER_COLOR["ZoneHighlight"].reverse = KT_OBJECTIVE_TRACKER_COLOR["Zone"]
KT_OBJECTIVE_TRACKER_COLOR["Inactive"].reverse = KT_OBJECTIVE_TRACKER_COLOR["InactiveHighlight"]
KT_OBJECTIVE_TRACKER_COLOR["InactiveHighlight"].reverse = KT_OBJECTIVE_TRACKER_COLOR["Inactive"]

-- Blizzard Constants
local maxQuests = C_QuestLog.GetMaxNumQuestsCanAccept()
if MAX_QUESTS ~= maxQuests then
    MAX_QUESTS = maxQuests  -- fix Blizz bug
end