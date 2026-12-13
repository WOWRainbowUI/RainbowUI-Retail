-- Forever biome lookup. Curated English rows migrated from Terrain Indicator.
local _, RGX = ...
local WorldMap = RGX:GetModule("worldmap")
local areaBiomes = RGX._foreverBiomeAreas
RGX._foreverBiomeAreas = nil
local biomeData = {}

-- Zone name (English, as returned by GetZoneText on an enUS client) -> biomes.
-- Zones are multi-biome: every listed biome counts there. First entry is the
-- primary biome used for the frame colour.
local ZONE_ROWS = {
    -- Eastern Kingdoms
    { "Alterac Mountains",           "mountain", "snowy" },
    { "Arathi Highlands",            "forest", "mountain" },
    { "Badlands",                    "wasteland", "desert", "mountain" },
    { "Blackrock Mountain",          "mountain", "city" },
    { "Blasted Lands",               "wasteland", "desert" },
    { "Booty Bay",                   "forest", "city" },
    { "Burning Steppes",             "wasteland", "mountain" },
    { "Deadwind Pass",               "wasteland", "haunted", "mountain" },
    { "Dun Morogh",                  "forest", "mountain", "snowy" },
    { "Duskwood",                    "forest", "haunted" },
    { "Eastern Plaguelands",         "forest", "wasteland", "haunted" },
    { "Elwynn Forest",               "forest" },
    { "Gilneas",                     "forest", "haunted", "city" },
    { "Hillsbrad Foothills",         "forest", "mountain" },
    { "Ironforge",                   "city", "underground" },
    { "Loch Modan",                  "forest", "mountain" },
    { "Redridge Mountains",          "forest", "mountain" },
    { "Ruins of Gilneas",            "forest", "haunted", "city" },
    { "Ruins of Lordaeron",          "wasteland", "haunted", "city" },
    { "Searing Gorge",               "wasteland", "mountain" },
    { "Silverpine Forest",           "forest", "wasteland", "haunted" },
    { "Stormwind City",              "forest", "city" },
    { "Stranglethorn Vale",          "forest", "mountain" },
    { "Swamp of Sorrows",            "marsh", "forest", "haunted" },
    { "The Hinterlands",             "forest", "mountain" },
    { "Tirisfal Glades",             "forest", "wasteland", "haunted" },
    { "Undercity",                   "wasteland", "haunted", "city", "underground" },
    { "Western Plaguelands",         "forest", "wasteland", "haunted" },
    { "Westfall",                    "forest", "wasteland" },
    { "Wetlands",                    "marsh", "forest" },
    { "City of Dalaran",             "city" },
    -- Kalimdor
    { "Ashenvale",                   "forest" },
    { "Azshara",                     "forest", "mountain" },
    { "Darkshore",                   "marsh", "forest" },
    { "Darkspear Islands",           "forest" },
    { "Darnassus",                   "forest", "city" },
    { "Desolace",                    "wasteland", "desert" },
    { "Dustwallow Marsh",            "marsh", "forest" },
    { "Everlook",                    "city" },
    { "Felwood",                     "forest", "wasteland", "haunted" },
    { "Feralas",                     "marsh", "forest" },
    { "Gadgetzan",                   "city" },
    { "Moonglade",                   "forest" },
    { "Mount Hyjal",                 "forest", "mountain" },
    { "Mulgore",                     "forest", "mountain" },
    { "Orgrimmar",                   "wasteland", "desert", "city" },
    { "Silithus",                    "wasteland", "desert" },
    { "Stonetalon Mountains",        "forest", "mountain" },
    { "Tanaris",                     "wasteland", "desert" },
    { "Teldrassil",                  "forest" },
    { "The Barrens",                 "wasteland", "desert", "mountain" },
    { "Thousand Needles",            "mountain", "desert" },
    { "Thunder Bluff",               "mountain", "city" },
    { "Un'Goro Crater",              "marsh", "forest" },
    { "Winterspring",                "forest", "mountain", "snowy" },
    -- New in Forever
    { "Alcaz Prison",                "city", "underground" },
    { "Blackmaw Hold",               "forest", "mountain", "city", "underground" },
    { "Excavation Site: Wetlands",   "marsh", "forest" },
    { "Krol'dok Stronghold",         "forest", "mountain", "city" },
    { "Riverglades",                 "marsh", "forest" },
    { "Shen'dralas",                 "forest", "wasteland", "haunted" },
    { "Thalanaar",                   "forest" },
    { "The Drowned City",            "marsh", "haunted", "city" },
    { "The Hall of Thanes",          "haunted", "city", "underground" },
    { "The Shaper's Terrace",        "marsh", "forest" },
    { "Valanaar",                    "forest", "city" },
    { "Zephras Isle",                "forest", "mountain" },
    -- Dungeons and raids
    { "Ahn'Qiraj",                   "desert", "city" },
    { "Gates of Ahn'Qiraj",          "desert", "city" },
    { "Ruins of Ahn'Qiraj",          "desert", "city" },
    { "Temple of Ahn'Qiraj",         "desert", "city" },
    { "Blackfathom Deeps",           "city" },
    { "Blackrock Depths",            "city", "underground" },
    { "Blackrock Spire",             "city", "underground" },
    { "Blackwing Lair",              "city", "underground" },
    { "Dire Maul",                   "forest", "haunted", "city" },
    { "Gnomeregan",                  "city", "underground" },
    { "Maraudon",                    "marsh", "haunted", "underground" },
    { "Molten Core",                 "underground" },
    { "Naxxramas",                   "haunted", "city" },
    { "Onyxia's Lair",               "underground" },
    { "Ragefire Chasm",              "underground" },
    { "Razorfen Downs",              "wasteland", "haunted", "city" },
    { "Razorfen Kraul",              "wasteland", "city" },
    { "Scarlet Monastery",          "haunted", "city" },
    { "Scholomance",                 "haunted", "city" },
    { "Shadowfang Keep",             "forest", "haunted", "city" },
    { "Stratholme",                  "wasteland", "haunted", "city" },
    { "The Deadmines",               "city", "underground" },
    { "The Stockade",                "city", "underground" },
    { "The Temple of Atal'Hakkar",   "marsh", "haunted", "city" },
    { "Uldaman",                     "desert", "city", "underground" },
    { "Wailing Caverns",             "marsh", "underground" },
    { "Zul'Farrak",                  "wasteland", "haunted", "desert", "city" },
    { "Zul'Gurub",                   "forest", "haunted", "city" },
    -- Battlegrounds
    { "Alterac Valley",              "forest", "mountain", "snowy" },
    { "Arathi Basin",                "forest", "mountain" },
    { "Warsong Gulch",               "forest", "city" },
}

biomeData.ZONES = {}
for _, row in ipairs(ZONE_ROWS) do
    local list = {}
    for i = 2, #row do list[#list + 1] = row[i] end
    biomeData.ZONES[row[1]] = list
end

-- Subzone rows win over the zone row (cities inside a zone, etc.). Same shape.
local SUBZONE_ROWS = {
    { "Booty Bay",     "forest", "city" },
    { "Everlook",      "city" },
    { "Gadgetzan",     "city" },
    { "Ironforge",     "city", "underground" },
    { "Stormwind City", "forest", "city" },
    { "Undercity",     "wasteland", "haunted", "city", "underground" },
    { "Orgrimmar",     "wasteland", "desert", "city" },
    { "Thunder Bluff", "mountain", "city" },
    { "Darnassus",     "forest", "city" },
    { "Blackrock Mountain", "mountain", "city" },
    { "Molten Core",   "underground" },
    { "Blackwing Lair", "city", "underground" },
}

biomeData.SUBZONES = {}
for _, row in ipairs(SUBZONE_ROWS) do
    local list = {}
    for i = 2, #row do list[#list + 1] = row[i] end
    biomeData.SUBZONES[row[1]] = list
end

-- Names reported by the instance API do not always exactly match a zone name.
-- Keys are NormalizeName values; values are canonical rows in ZONES.
biomeData.PLACE_ALIASES = {
    deadmines         = "The Deadmines",
    stockade          = "The Stockade",
    stormwindstockade = "The Stockade",
    sunkentemple      = "The Temple of Atal'Hakkar",
    ahnqirajtemple    = "Temple of Ahn'Qiraj",
}

-- This spelling normalization also preserves Terrain Indicator's saved binding keys.
function WorldMap:NormalizeForeverPlace(name)
    if type(name) ~= "string" or name == "" then return nil end
    local key = name:lower():gsub("\226\128\153", "'"):gsub("\226\128\152", "'")
    key = key:gsub("^%s+", ""):gsub("%s+$", ""):gsub("^the%s+", ""):gsub("[%s%p%c]", "")
    return key ~= "" and key or nil
end

local canonicalNames = {}
for name in pairs(biomeData.ZONES) do
    canonicalNames[WorldMap:NormalizeForeverPlace(name)] = name
end
for name in pairs(biomeData.SUBZONES) do
    canonicalNames[WorldMap:NormalizeForeverPlace(name)] = name
end
for key, name in pairs(biomeData.PLACE_ALIASES) do
    canonicalNames[key] = name
end

local areaIDs = {}
for id in pairs(areaBiomes) do areaIDs[#areaIDs + 1] = id end
table.sort(areaIDs)

local function MergeBiomes(primary, additional)
    local result, seen = {}, {}
    for _, list in ipairs({ primary or {}, additional or {} }) do
        for _, key in ipairs(list) do
            if not seen[key] then
                seen[key] = true
                result[#result + 1] = key
            end
        end
    end
    return result
end

-- The caller supplies a localized AreaTable name provider. Take one ordered
-- snapshot so duplicate names resolve to the same area ID each time.
function WorldMap:BuildForeverBiomeIndex(getAreaName)
    local index = {}
    if type(getAreaName) ~= "function" then return index end
    for _, id in ipairs(areaIDs) do
        local ok, name = pcall(getAreaName, id)
        local key = ok and self:NormalizeForeverPlace(name)
        if key then
            local entry = index[key]
            if entry then
                entry.list = MergeBiomes(entry.list, areaBiomes[id])
            else
                index[key] = { list = MergeBiomes(nil, areaBiomes[id]), areaID = id, name = name }
            end
        end
    end
    return index
end

function WorldMap:LookupForeverBiomes(name, index)
    local key = self:NormalizeForeverPlace(name)
    if not key then return nil end
    local canonical = canonicalNames[key]
    local known = canonical and (biomeData.SUBZONES[canonical] or biomeData.ZONES[canonical])
    local localized = index and index[key]
    local list = MergeBiomes(known, localized and localized.list)
    if #list == 0 then return nil end
    return list, canonical or localized.name, localized and localized.areaID
end

-- The host supplies most-specific-first location signals, ordered separately
-- from any user bindings. Unmatched words are never interpreted as biomes.
function WorldMap:FindForeverBiomes(candidates, index)
    for _, candidate in ipairs(candidates or {}) do
        local biomes, name, areaID = self:LookupForeverBiomes(candidate.name, index)
        if biomes then return biomes, candidate.kind or "place", name, areaID end
    end
    return nil
end
