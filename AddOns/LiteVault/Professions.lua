-- Professions.lua - Profession details window for LiteVault
local addonName, lv = ...
local CreateFrame = lv.CreateFrame or CreateFrame -- flat Modern backdrops (Theme.lua)
local L = lv.L
local function LT(key, fallback)
    local v = L and L[key]
    if not v or v == key then
        local enUS = lv.LocaleData and lv.LocaleData["enUS"]
        return fallback or (enUS and enUS[key]) or key
    end
    return v
end

local SetCircularBadgeState = lv.SetCircularBadgeState
local SetCircularBadgeTexture = lv.SetCircularBadgeTexture
local CreateCircularBadge = lv.CreateCircularBadge

local PROFESSION_WINDOW_BADGE_STYLE = {
    frameSize = 36,
    hoverSize = 32,
    shellSize = 30,
    innerSize = 28,
    iconSize = 28,
}

-- 1. DATA COLLECTION

-- Cache for expansion-specific profession skill line IDs (captured when profession window opens)
local cachedChildSkillLines = {}
local cachedExpansionMode = "midnight"
local emptyProfessionScanPendingByCharacter = {}

-- Hardcoded fallback mappings for current expansion (TWW/Khaz Algar)
-- Parent skill line ID -> Current expansion child skill line ID
local KHAZ_ALGAR_SKILL_LINES = {
    [164] = 2872,  -- Blacksmithing
    [165] = 2880,  -- Leatherworking
    [171] = 2871,  -- Alchemy
    [182] = 2877,  -- Herbalism
    [186] = 2881,  -- Mining
    [197] = 2883,  -- Tailoring
    [202] = 2875,  -- Engineering
    [333] = 2874,  -- Enchanting
    [393] = 2882,  -- Skinning
    [755] = 2879,  -- Jewelcrafting
    [773] = 2878,  -- Inscription
}

-- Midnight fallback mappings (used after Midnight is detected/captured once)
local MIDNIGHT_SKILL_LINES = {
    [171] = 2906,  -- Alchemy
    [164] = 2907,  -- Blacksmithing
    [333] = 2909,  -- Enchanting
    [202] = 2910,  -- Engineering
    [182] = 2912,  -- Herbalism
    [773] = 2913,  -- Inscription
    [755] = 2914,  -- Jewelcrafting
    [165] = 2915,  -- Leatherworking
    [186] = 2916,  -- Mining
    [393] = 2917,  -- Skinning
    [197] = 2918,  -- Tailoring
}

local MIDNIGHT_TREASURE_QUESTS = {
    [171] = { -- Alchemy
        unique = {89111, 89112, 89113, 89114, 89115, 89116, 89117, 89118},
        weekly = {93528, 93529},
    },
    [164] = { -- Blacksmithing
        unique = {89177, 89178, 89179, 89180, 89181, 89182, 89183, 89184},
        weekly = {93530, 93531},
    },
    [333] = { -- Enchanting
        unique = {89100, 89101, 89102, 89103, 89104, 89105, 89106, 89107},
        weekly = {93532, 93533, 95048, 95049, 95050, 95051, 95052, 95053},
    },
    [202] = { -- Engineering
        unique = {89133, 89134, 89135, 89136, 89137, 89138, 89139, 89140},
        weekly = {93534, 93535},
    },
    [182] = { -- Herbalism
        unique = {89155, 89156, 89157, 89158, 89159, 89160, 89161, 89162},
        weekly = {81425, 81426, 81427, 81428, 81429, 81430},
    },
    [773] = { -- Inscription
        unique = {89067, 89068, 89069, 89070, 89071, 89072, 89073, 89074},
        weekly = {93536, 93537},
    },
    [755] = { -- Jewelcrafting
        unique = {89122, 89123, 89124, 89125, 89126, 89127, 89128, 89129},
        weekly = {93538, 93539},
    },
    [165] = { -- Leatherworking
        unique = {89089, 89090, 89091, 89092, 89093, 89094, 89095, 89096},
        weekly = {93540, 93541},
    },
    [186] = { -- Mining
        unique = {89144, 89145, 89146, 89147, 89148, 89149, 89150, 89151},
        weekly = {88673, 88674, 88675, 88676, 88677, 88678},
    },
    [393] = { -- Skinning
        unique = {89166, 89167, 89168, 89169, 89170, 89171, 89172, 89173},
        weekly = {88529, 88530, 88534, 88536, 88537, 88549},
    },
    [197] = { -- Tailoring
        unique = {89078, 89079, 89080, 89081, 89082, 89083, 89084, 89085},
        weekly = {93542, 93543},
    },
}

local MIDNIGHT_GLYPH_ZONES = {
    {
        key = "eversong",
        map = 2395,
        zoneName = "Eversong Woods",
        achievementID = 61576,
        glyphs = {
            { x = 0.4832, y = 0.0667, criteriaID = 110335, label = "The Shining Span" },
            { x = 0.6520, y = 0.3258, criteriaID = 110336, label = "Brightwing Estate" },
            { x = 0.5892, y = 0.1954, criteriaID = 110337, label = "Silvermoon City" },
            { x = 0.4000, y = 0.5960, criteriaID = 110338, label = "Goldenmist Village" },
            { x = 0.4947, y = 0.4803, criteriaID = 110339, label = "Path of Dawn" },
            { x = 0.3945, y = 0.4563, criteriaID = 110340, label = "Sunsail Anchorage" },
            { x = 0.6261, y = 0.6278, criteriaID = 110341, label = "Dawnstar Spire" },
            { x = 0.5246, y = 0.6754, criteriaID = 110342, label = "Tranquillien" },
            { x = 0.3343, y = 0.6540, criteriaID = 110343, label = "Daggerspine Point" },
            { x = 0.5843, y = 0.5831, criteriaID = 110344, label = "Suncrown Tree" },
            { x = 0.4320, y = 0.4636, criteriaID = 110345, label = "Fairbreeze Village" },
        },
    },
    {
        key = "harandar",
        map = 2413,
        zoneName = "Harandar",
        achievementID = 61582,
        glyphs = {
            { x = 0.6024, y = 0.4436, criteriaID = 110364, label = "Blossoming Terrace" },
            { x = 0.4707, y = 0.5321, criteriaID = 110365, label = "The Cradle" },
            { x = 0.3450, y = 0.2360, criteriaID = 112628, label = "Roots of Teldrassil" },
            { x = 0.6930, y = 0.4593, criteriaID = 110367, label = "Roots of Amirdrassil" },
            { x = 0.5412, y = 0.3558, criteriaID = 110368, label = "Blooming Lattice" },
            { x = 0.7301, y = 0.2599, criteriaID = 110369, label = "Roots of Nordrassil" },
            { x = 0.4454, y = 0.6280, criteriaID = 110370, label = "Fungara Village" },
            { x = 0.2653, y = 0.6139, criteriaID = 110366, label = "Roots of Shaladrassil" },
            { x = 0.6186, y = 0.6750, criteriaID = 110371, label = "Rift of Aln" },
        },
    },
    {
        key = "voidstorm",
        map = 2405,
        zoneName = "Voidstorm",
        achievementID = 61583,
        glyphs = {
            { x = 0.5135, y = 0.6271, criteriaID = 110372, label = "The Voidspire" },
            { x = 0.3716, y = 0.4996, criteriaID = 110373, label = "The Molt" },
            { x = 0.3567, y = 0.6109, criteriaID = 110374, label = "The Ingress" },
            { x = 0.3990, y = 0.7098, criteriaID = 110375, label = "The Bladeburrows" },
            { x = 0.5495, y = 0.4554, criteriaID = 110376, label = "Gnawing Reach" },
            { x = 0.3622, y = 0.4497, criteriaID = 110377, label = "Hanaar Outpost" },
            { x = 0.3891, y = 0.7611, criteriaID = 110378, label = "Ethereum Refinery" },
            { x = 0.4530, y = 0.5226, criteriaID = 110379, label = "Master's Perch" },
            { x = 0.6508, y = 0.7193, criteriaID = 110380, label = "Obscurion Citadel" },
            { x = 0.3605, y = 0.3726, criteriaID = 110381, label = "Shadowguard Point" },
            { x = 0.4927, y = 0.8746, criteriaID = 110382, label = "The Gorging Pit" },
        },
    },
    {
        key = "zulaman",
        map = 2437,
        zoneName = "Zul'Aman",
        achievementID = 61581,
        glyphs = {
            { x = 0.1917, y = 0.7064, criteriaID = 110353, label = "Revantusk Sedge" },
            { x = 0.4292, y = 0.3436, criteriaID = 110355, label = "Shadebasin Watch" },
            { x = 0.5363, y = 0.8039, criteriaID = 110354, label = "Temple of Akil'zon" },
            { x = 0.5148, y = 0.2357, criteriaID = 110356, label = "Temple of Jan'alai" },
            { x = 0.5320, y = 0.5448, criteriaID = 110357, label = "Strait of Hexx'alor" },
            { x = 0.3955, y = 0.1977, criteriaID = 110358, label = "Witherbark Bluffs" },
            { x = 0.3041, y = 0.8478, criteriaID = 110359, label = "Nalorakk's Prowl" },
            { x = 0.2791, y = 0.2860, criteriaID = 110360, label = "Zeb'Alar Lumberyard" },
            { x = 0.2482, y = 0.5483, criteriaID = 110361, label = "Amani Pass" },
            { x = 0.4669, y = 0.8217, criteriaID = 110362, label = "Solemn Valley" },
            { x = 0.4274, y = 0.8014, criteriaID = 110363, label = "Spiritpaw Burrow" },
        },
    },
}

local COILED_ISLE_GLYPH_ZONE = {
    key = "coiled_isle",
    map = 2512,
    zoneName = "The Coiled Isle",
    achievementID = 63395,
    minInterface = 120100,
    glyphs = {
        { x = 0.374, y = 0.605, achievementID = 63394, label = "The Fangs" },
        { x = 0.288, y = 0.753, achievementID = 63421, label = "The Wreck of Sethralis's Scales" },
        { x = 0.458, y = 0.649, achievementID = 63423, label = "Gate of the Eastern Fang" },
        { x = 0.641, y = 0.607, achievementID = 63425, label = "The Whispering Marsh" },
        { x = 0.520, y = 0.384, achievementID = 63427, label = "The Serpent's Tail" },
        { x = 0.438, y = 0.442, achievementID = 63430, label = "Gate of the Serpent's Eye" },
        { x = 0.266, y = 0.631, achievementID = 63420, label = "The Forum" },
        { x = 0.406, y = 0.905, achievementID = 63422, label = "Southern Island" },
        { x = 0.589, y = 0.489, achievementID = 63424, label = "Tokka's Landing" },
        { x = 0.703, y = 0.482, achievementID = 63426, label = "The Wreck of Paku's Talon" },
        { x = 0.429, y = 0.306, achievementID = 63428, label = "Blistering Terrace" },
    },
}

local glyphInterfaceVersion = select(4, GetBuildInfo())
if (tonumber(glyphInterfaceVersion) or 0) >= COILED_ISLE_GLYPH_ZONE.minInterface then
    table.insert(MIDNIGHT_GLYPH_ZONES, COILED_ISLE_GLYPH_ZONE)
end

local TREASURE_WAYPOINT_BY_QUEST = {
    [89067] = { map = 2444, x = 0.6069, y = 0.8426 },
    [89068] = { map = 2437, x = 0.4048, y = 0.4935 },
    [89069] = { map = 2395, x = 0.4831, y = 0.7554 },
    [89070] = { map = 2413, x = 0.5243, y = 0.5261 },
    [89071] = { map = 2413, x = 0.5275, y = 0.4998 },
    [89072] = { map = 2444, x = 0.6069, y = 0.8426 },
    [89073] = { map = 2393, x = 0.4759, y = 0.5041 },
    [89074] = { map = 2395, x = 0.4035, y = 0.6124 },
    [89078] = { map = 2413, x = 0.7057, y = 0.5090 },
    [89079] = { map = 2393, x = 0.3575, y = 0.6124 },
    [89080] = { map = 2395, x = 0.4635, y = 0.3486 },
    [89081] = { map = 2413, x = 0.6976, y = 0.5105 },
    [89082] = { map = 2444, x = 0.6201, y = 0.8351 },
    [89083] = { map = 2444, x = 0.6139, y = 0.8513 },
    [89084] = { map = 2393, x = 0.3179, y = 0.6828 },
    [89085] = { map = 2437, x = 0.4053, y = 0.4937 },
    [89089] = { map = 2437, x = 0.3308, y = 0.7891 },
    [89090] = { map = 2405, x = 0.3471, y = 0.5692 },
    [89091] = { map = 2437, x = 0.3075, y = 0.8398 },
    [89092] = { map = 2536, x = 0.4530, y = 0.4559 },
    [89093] = { map = 2444, x = 0.5374, y = 0.5168 },
    [89094] = { map = 2413, x = 0.5169, y = 0.5131 },
    [89095] = { map = 2413, x = 0.3610, y = 0.2517 },
    [89096] = { map = 2393, x = 0.4477, y = 0.5626 },
    [89100] = { map = 2536, x = 0.4877, y = 0.2255 },
    [89101] = { map = 2395, x = 0.4021, y = 0.6123, zoneName = "Eversong Woods", note = "In the bottom building" },
    [89102] = { map = 2405, x = 0.3546, y = 0.5882 },
    [89103] = { map = 2395, x = 0.6075, y = 0.5301 },
    [89104] = { map = 2413, x = 0.3775, y = 0.6523 },
    [89105] = { map = 2413, x = 0.6572, y = 0.5022 },
    [89106] = { map = 2437, x = 0.4041, y = 0.5118 },
    [89107] = { map = 2395, x = 0.6349, y = 0.3259 },
    [89111] = { map = 2437, x = 0.4040, y = 0.5118 },
    [89112] = { map = 2444, x = 0.4198, y = 0.4061 },
    [89113] = { map = 2413, x = 0.3477, y = 0.2469 },
    [89114] = { map = 2437, x = 0.4040, y = 0.5118 },
    [89115] = { map = 2393, x = 0.4911, y = 0.7585 },
    [89116] = { map = 2536, x = 0.4910, y = 0.2314 },
    [89117] = { map = 2393, x = 0.4775, y = 0.5169 },
    [89118] = { map = 2405, x = 0.3279, y = 0.4330 },
    [89122] = { map = 2393, x = 0.5064, y = 0.5651 },
    [89123] = { map = 2444, x = 0.3047, y = 0.6902 },
    [89124] = { map = 2393, x = 0.2862, y = 0.4638 },
    [89125] = { map = 2395, x = 0.5662, y = 0.4088 },
    [89126] = { map = 2444, x = 0.6274, y = 0.5343 },
    [89127] = { map = 2393, x = 0.5544, y = 0.4782 },
    [89128] = { map = 2444, x = 0.5420, y = 0.5104 },
    [89129] = { map = 2395, x = 0.3964, y = 0.3882 },
    [89133] = { map = 2393, x = 0.5132, y = 0.7445 },
    [89134] = { map = 2444, x = 0.2893, y = 0.3899 },
    [89135] = { map = 2395, x = 0.3957, y = 0.4580 },
    [89136] = { map = 2413, x = 0.6799, y = 0.4980 },
    [89137] = { map = 2444, x = 0.5413, y = 0.5100 },
    [89138] = { map = 2536, x = 0.6514, y = 0.3475 },
    [89139] = { map = 2393, x = 0.5120, y = 0.5726 },
    [89140] = { map = 2437, x = 0.3420, y = 0.8780 },
    [89144] = { map = 2444, x = 0.3047, y = 0.6907 },
    [89145] = { map = 2437, x = 0.4200, y = 0.4653 },
    [89146] = { map = 2444, x = 0.5424, y = 0.5160 },
    [89147] = { map = 2395, x = 0.3798, y = 0.4537 },
    [89148] = { map = 2444, x = 0.2875, y = 0.3857 },
    [89149] = { map = 2536, x = 0.3329, y = 0.6589 },
    [89150] = { map = 2405, x = 0.4184, y = 0.3821 },
    [89151] = { map = 2413, x = 0.3884, y = 0.6586 },
    [89155] = { map = 2413, x = 0.5111, y = 0.5571 },
    [89156] = { map = 2405, x = 0.3468, y = 0.5696 },
    [89157] = { map = 2437, x = 0.4191, y = 0.4591 },
    [89158] = { map = 2395, x = 0.6426, y = 0.3046 },
    [89159] = { map = 2413, x = 0.3666, y = 0.2506 },
    [89160] = { map = 2393, x = 0.4901, y = 0.7595 },
    [89161] = { map = 2405, x = 0.3468, y = 0.5696 },
    [89162] = { map = 2413, x = 0.3832, y = 0.6704 },
    [89166] = { map = 2413, x = 0.7609, y = 0.5108 },
    [89167] = { map = 2536, x = 0.4491, y = 0.4519 },
    [89168] = { map = 2413, x = 0.6952, y = 0.4917 },
    [89169] = { map = 2444, x = 0.4550, y = 0.4240 },
    [89170] = { map = 2437, x = 0.4039, y = 0.3601 },
    [89171] = { map = 2393, x = 0.4313, y = 0.5562 },
    [89172] = { map = 2437, x = 0.3307, y = 0.7907 },
    [89173] = { map = 2395, x = 0.4840, y = 0.7625 },
    [89177] = { map = 2393, x = 0.2697, y = 0.6029 },
    [89178] = { map = 2395, x = 0.4837, y = 0.7583 },
    [89179] = { map = 2536, x = 0.3312, y = 0.6579 },
    [89180] = { map = 2395, x = 0.5683, y = 0.4077 },
    [89181] = { map = 2444, x = 0.3051, y = 0.6900 },
    [89182] = { map = 2413, x = 0.6634, y = 0.5084 },
    [89183] = { map = 2393, x = 0.4916, y = 0.6135 },
    [89184] = { map = 2393, x = 0.4853, y = 0.7438 },
}

local function IsMidnightChildLine(parentID, childID)
    return MIDNIGHT_SKILL_LINES[parentID] and MIDNIGHT_SKILL_LINES[parentID] == childID
end

-- Called when profession window opens to capture child profession info
function lv.CaptureChildProfessionInfo()
    if C_TradeSkillUI and C_TradeSkillUI.GetChildProfessionInfo then
        local childInfo = C_TradeSkillUI.GetChildProfessionInfo()
        local childID = childInfo and tonumber(childInfo.professionID) or 0
        local parentID = childInfo and tonumber(childInfo.parentProfessionID) or 0
        if childID > 0 and parentID > 0 then
            -- Store mapping: parentID -> childID
            cachedChildSkillLines[parentID] = childID
            -- Also save to DB for persistence
            if LiteVaultDB then
                LiteVaultDB.childSkillLines = LiteVaultDB.childSkillLines or {}
                LiteVaultDB.childSkillLines[parentID] = childID
            end

            -- Promote to Midnight mode once a valid Midnight child line is detected.
            local expansionName = childInfo.expansionName and tostring(childInfo.expansionName):lower() or ""
            if expansionName:find("midnight", 1, true) or IsMidnightChildLine(parentID, childID) then
                cachedExpansionMode = "midnight"
                if LiteVaultDB then
                    LiteVaultDB.professionExpansionMode = "midnight"
                end
            end
        end
    end
end

-- Load cached skill lines from DB on startup
function lv.LoadCachedSkillLines()
    if LiteVaultDB and LiteVaultDB.childSkillLines then
        for parentID, childID in pairs(LiteVaultDB.childSkillLines) do
            if tonumber(childID) and tonumber(childID) > 0 then
                cachedChildSkillLines[parentID] = childID
            end
        end
    end
    if LiteVaultDB and LiteVaultDB.professionExpansionMode == "midnight" then
        cachedExpansionMode = "midnight"
    end
end

-- Get child skill line ID with fallback to hardcoded values
local function GetChildSkillLineID(parentSkillLineID)
    -- First check cached (dynamically captured) values
    if cachedChildSkillLines[parentSkillLineID] then
        return cachedChildSkillLines[parentSkillLineID]
    end
    -- Midnight is the current expansion and must work before the profession UI is opened.
    if cachedExpansionMode == "midnight" and MIDNIGHT_SKILL_LINES[parentSkillLineID] then
        return MIDNIGHT_SKILL_LINES[parentSkillLineID]
    end
    -- Compatibility fallback for persisted/observed older expansion data.
    if KHAZ_ALGAR_SKILL_LINES[parentSkillLineID] then
        return KHAZ_ALGAR_SKILL_LINES[parentSkillLineID]
    end
    -- Last resort: return the parent ID itself
    return parentSkillLineID
end

function lv.ScanProfessionDetails()
    if not LiteVaultDB then return end
    local name = lv.PLAYER_KEY or (UnitName("player") .. "-" .. GetRealmName())
    -- Don't create entry for declined characters
    local declined = LiteVaultDB.declinedCharacters and LiteVaultDB.declinedCharacters[name]
    if declined or not LiteVaultDB[name] then return end
    local db = LiteVaultDB[name]

    local prof1, prof2, archaeology, fishing, cooking = GetProfessions()
    local scanTimestamp = time()
    local weeklyResetStart = lv.GetLastWeeklyReset and lv.GetLastWeeklyReset() or nil

    local function GetProfessionDetails(profIndex)
        if not profIndex then return nil end

        local profName, icon, skillLevel, maxSkillLevel, numAbilities, spellOffset, skillLineID = GetProfessionInfo(profIndex)
        if not profName or profName == "" then return nil end

        -- Preserve last good values when API data is temporarily unavailable.
        local prev = nil
        if db.professionDetails then
            for _, p in ipairs(db.professionDetails) do
                if p and (p.skillLineID == skillLineID or p.name == profName) then
                    prev = p
                    break
                end
            end
        end

        local details = {
            name = profName,
            icon = icon,
            skillLevel = skillLevel or 0,
            maxSkillLevel = maxSkillLevel or 0,
            skillLineID = skillLineID,
            concentration = (prev and prev.concentration) or 0,
            maxConcentration = (prev and prev.maxConcentration) or 1000,
            knowledgePoints = (prev and prev.knowledgePoints) or 0, -- backwards-compatible: unspent
            maxKnowledgePoints = (prev and prev.maxKnowledgePoints) or 0,
            knowledgeUnspent = (prev and prev.knowledgeUnspent) or 0,
            knowledgeSpent = (prev and prev.knowledgeSpent) or 0,
            knowledgeMax = (prev and prev.knowledgeMax) or 0,
            treatiseQuestID = (prev and prev.treatiseQuestID) or nil,
            treatiseDone = (prev and prev.treatiseDone) or false,
            artisanQuestID = (prev and prev.artisanQuestID) or nil,
            artisanDone = (prev and prev.artisanDone) or false,
            catchUpCurrencyID = (prev and prev.catchUpCurrencyID) or nil,
            catchUpQuantity = (prev and prev.catchUpQuantity) or 0,
            catchUpMax = (prev and prev.catchUpMax) or 0,
            catchUpName = (prev and prev.catchUpName) or nil,
            catchUpIcon = (prev and prev.catchUpIcon) or nil,
            treasureQuestStates = (prev and prev.treasureQuestStates) or nil,
            weeklySources = (prev and prev.weeklySources) or nil,
            snapshotTimestamp = scanTimestamp,
            weeklyResetStart = weeklyResetStart,
            knowledgeDerivedAuthoritative = false,
        }

        local childSkillLineID = GetChildSkillLineID(skillLineID)

        -- Get concentration from child skillline first (expansion-specific), then parent as fallback.
        if C_TradeSkillUI and C_TradeSkillUI.GetConcentrationCurrencyID then
            local function ReadConcentrationFor(skillLine)
                local currencyID = C_TradeSkillUI.GetConcentrationCurrencyID(skillLine)
                if currencyID and currencyID > 0 then
                    local currencyInfo = C_CurrencyInfo and C_CurrencyInfo.GetCurrencyInfo(currencyID)
                    if currencyInfo and type(currencyInfo.quantity) == "number" then
                        details.concentration = currencyInfo.quantity
                        details.maxConcentration = (type(currencyInfo.maxQuantity) == "number" and currencyInfo.maxQuantity > 0) and currencyInfo.maxQuantity or 1000
                        return true
                    end
                end
                return false
            end

            local gotConcentration = ReadConcentrationFor(childSkillLineID)
            if not gotConcentration and childSkillLineID ~= skillLineID then
                ReadConcentrationFor(skillLineID)
            end
        end

        -- Knowledge points: unspent first.
        if C_ProfSpecs and C_ProfSpecs.GetSpendableKnowledge then
            local kp = C_ProfSpecs.GetSpendableKnowledge(childSkillLineID)
            if type(kp) == "number" and kp >= 0 then
                details.knowledgeUnspent = kp
            end
        elseif C_ProfSpecs and C_ProfSpecs.GetCurrencyInfoForSkillLine then
            local currencyInfo = C_ProfSpecs.GetCurrencyInfoForSkillLine(childSkillLineID)
            if currencyInfo and currencyInfo.numAvailable then
                details.knowledgeUnspent = currencyInfo.numAvailable
            end
        end

        -- Unspent knowledge is authoritative. The legacy spent/max derivation used
        -- assumption-heavy trait rank arithmetic, so retain old fields only as
        -- non-authoritative compatibility data until Blizzard semantics are proven.
        details.knowledgePoints = details.knowledgeUnspent

        -- Capture the authoritative weekly-source model once for this character.
        if lv.KnowledgeSources and lv.KnowledgeSources.CaptureSnapshot then
            details.weeklySources = lv.KnowledgeSources.CaptureSnapshot(skillLineID)
            local weekly = details.weeklySources
            if weekly and weekly.treatise then
                details.treatiseQuestID = weekly.treatise.questID
                details.treatiseDone = weekly.treatise.done
            end
            if weekly and weekly.artisan then
                -- Legacy aliases retained for SavedVariables compatibility only.
                details.artisanQuestID = weekly.artisan.questIDs and weekly.artisan.questIDs[1] or nil
                details.artisanDone = (tonumber(weekly.artisan.doneCount) or 0) > 0
            end
            if weekly and weekly.catchup then
                local catchup = weekly.catchup
                local cInfo = catchup.currencyInfo
                details.catchUpCurrencyID = catchup.currencyID
                details.catchUpQuantity = cInfo and tonumber(cInfo.quantity) or 0
                details.catchUpMax = cInfo and tonumber(cInfo.maxQuantity) or 0
                details.catchUpName = cInfo and cInfo.name or nil
                details.catchUpIcon = cInfo and cInfo.iconFileID or nil
            end
        end

        local treasureData = MIDNIGHT_TREASURE_QUESTS[skillLineID]
        if treasureData then
            details.treasureQuestStates = {}
            for _, questID in ipairs(treasureData.unique or {}) do
                details.treasureQuestStates[questID] = C_QuestLog.IsQuestFlaggedCompleted(questID) and true or false
            end
            for _, questID in ipairs(treasureData.weekly or {}) do
                details.treasureQuestStates[questID] = C_QuestLog.IsQuestFlaggedCompleted(questID) and true or false
            end
        end

        return details
    end

    -- Build results into temporary table first
    local newDetails = {}

    if prof1 then
        local details = GetProfessionDetails(prof1)
        if details then
            table.insert(newDetails, details)
        end
    end

    if prof2 then
        local details = GetProfessionDetails(prof2)
        if details then
            table.insert(newDetails, details)
        end
    end

    -- Secondary professions only have a skill level: Cooking, Fishing, Archaeology.
    local secondary = {}
    for _, entry in ipairs({ { cooking, "cooking" }, { fishing, "fishing" }, { archaeology, "archaeology" } }) do
        if entry[1] then
            -- The 11th value is the expansion tier the skill belongs to ("Dragon Isles Fishing").
            local profName, icon, skillLevel, maxSkillLevel, _, _, skillLineID, _, _, _, tierName = GetProfessionInfo(entry[1])
            if profName and profName ~= "" then
                if type(tierName) ~= "string" or tierName == "" or tierName == profName then tierName = nil end
                secondary[#secondary + 1] = {
                    key = entry[2], name = profName, icon = icon, skillLineID = skillLineID, tierName = tierName,
                    skillLevel = skillLevel or 0, maxSkillLevel = maxSkillLevel or 0,
                }
            end
        end
    end
    if #secondary > 0 or #newDetails > 0 then
        db.secondaryProfessions = secondary
    end

    -- A non-empty scan is authoritative and naturally removes replaced professions.
    if #newDetails > 0 then
        db.professions = {}
        for _, details in ipairs(newDetails) do
            db.professions[#db.professions + 1] = {
                name = details.name,
                icon = details.icon,
                skillLevel = details.skillLevel,
                maxSkillLevel = details.maxSkillLevel,
            }
        end
        db.professionDetails = newDetails
        emptyProfessionScanPendingByCharacter[name] = nil
    else
        -- Require two consecutive empty scans before clearing valid cached data.
        -- This protects snapshots from transient API unavailability while allowing
        -- genuinely unlearned professions to disappear.
        if emptyProfessionScanPendingByCharacter[name] then
            db.professions = {}
            db.professionDetails = {}
            emptyProfessionScanPendingByCharacter[name] = nil
        else
            emptyProfessionScanPendingByCharacter[name] = scanTimestamp
            C_Timer.After(1, lv.ScanProfessionDetails)
        end
    end
end

-- 2. WINDOW SETUP
local currentProfChar = nil
local currentProfTab = "overview"
local pendingTreasureRefresh = false

function lv.IsCurrentProfessionCharacter(charKey)
    return charKey ~= nil and charKey == lv.PLAYER_KEY
end

local function GetStoredWeeklySourceData(profData)
    local snapshot = profData and profData.weeklySources or nil
    local status = lv.KnowledgeSources and lv.KnowledgeSources.GetSnapshotStatus
        and lv.KnowledgeSources.GetSnapshotStatus(snapshot) or "unknown"
    local summary, entries = nil, nil
    if snapshot and lv.KnowledgeSources and lv.KnowledgeSources.GetSnapshotSummary then
        summary, entries = lv.KnowledgeSources.GetSnapshotSummary(snapshot)
    end
    return summary, entries, status
end

-- ---------------------------------------------------------------------------
-- Window, Modern look: a darker header bar with the title, a gray status line
-- under it, a pill switcher for Overview / Weekly / Treasures and a small X.
-- Each profession is a flat card: icon, name and skill at the top, then the
-- tab's content (stats, weekly sources, or treasure lists with status pills).
-- ---------------------------------------------------------------------------
local PROF_HEADER_HEIGHT = 60
local PROF_WINDOW_WIDTH = lv.Layout.professionWindowWidth or 760
local PROF_CARD_WIDTH = PROF_WINDOW_WIDTH - 40
local PROF_GOLD = { 1, 0.82, 0, 1 }
local PROF_DARK_TEXT = { 0.23, 0.16, 0, 1 }

local LVProfessionWindow = CreateFrame("Frame", "LiteVaultProfessionWindow", UIParent, "BackdropTemplate")
LVProfessionWindow:SetSize(PROF_WINDOW_WIDTH, lv.Layout.professionWindowHeight or 540)
LVProfessionWindow:SetPoint("CENTER")
LVProfessionWindow:SetFrameStrata("DIALOG")
LVProfessionWindow:SetMovable(true)
LVProfessionWindow:EnableMouse(true)
LVProfessionWindow:SetToplevel(true)
LVProfessionWindow:RegisterForDrag("LeftButton")
LVProfessionWindow:SetScript("OnDragStart", LVProfessionWindow.StartMoving)
LVProfessionWindow:SetScript("OnDragStop", LVProfessionWindow.StopMovingOrSizing)
LVProfessionWindow:SetBackdrop({
    bgFile = "Interface\\Buttons\\WHITE8X8",
    edgeFile = "Interface\\Buttons\\WHITE8X8",
    edgeSize = 1,
})
lv.EnsureBorderStyle(LVProfessionWindow, "panelStructural")
LVProfessionWindow:Hide()

local function ProfText(parent, template, size, flags)
    local fs = parent:CreateFontString(nil, "OVERLAY", template or "GameFontHighlight")
    fs:SetJustifyH("LEFT")
    fs:SetWordWrap(false)
    if size then fs:SetFont(lv.LocaleFont(STANDARD_TEXT_FONT), size, flags or "") end
    return fs
end

-- Status words come as "[Done]"; pills and the status line want "Done".
local function ProfStatusWord(key)
    return (tostring(L[key] or key):gsub("^%[", ""):gsub("%]$", ""):gsub("%-", " "))
end

-- A small rounded label: gold with dark text when done, otherwise the raised
-- shade with gray text.
local function CreateProfPill(parent)
    local pill = CreateFrame("Frame", nil, parent)
    pill:SetSize(60, 18)
    pill.text = ProfText(pill, "GameFontHighlightSmall", 10)
    pill.text:SetPoint("CENTER")
    pill.text:SetJustifyH("CENTER")
    return pill
end

local function SetProfPill(pill, text, done, t)
    pill.text:SetText(text or "")
    pill:SetWidth(math.max(44, math.ceil(pill.text:GetStringWidth() or 30) + 18))
    if done then
        lv.SetCapsule(pill, PROF_GOLD)
        pill.text:SetTextColor(unpack(PROF_DARK_TEXT))
    else
        lv.SetCapsule(pill, t.buttonBg or t.backgroundAlt)
        pill.text:SetTextColor(unpack(t.textSecondary or t.textPrimary))
    end
    pill:Show()
end

-- A thin rounded bar: a track and a gold fill.
local function SetProfBar(bar, fraction, t)
    fraction = math.max(0, math.min(1, tonumber(fraction) or 0))
    lv.SetCapsule(bar, t.buttonBg or t.backgroundAlt)
    local width = math.floor((bar:GetWidth() or 0) * fraction + 0.5)
    if width < 5 then
        bar.fill:Hide()
    else
        bar.fill:SetWidth(width)
        bar.fill:Show()
        lv.SetCapsule(bar.fill, PROF_GOLD)
    end
end

-- Header bar and its divider.
LVProfessionWindow.header = LVProfessionWindow:CreateTexture(nil, "BACKGROUND", nil, 2)
LVProfessionWindow.header:SetPoint("TOPLEFT", 1, -1)
LVProfessionWindow.header:SetPoint("TOPRIGHT", -1, -1)
LVProfessionWindow.header:SetHeight(PROF_HEADER_HEIGHT)
LVProfessionWindow.headerDivider = LVProfessionWindow:CreateTexture(nil, "BORDER")
LVProfessionWindow.headerDivider:SetPoint("TOPLEFT", LVProfessionWindow.header, "BOTTOMLEFT", 0, 0)
LVProfessionWindow.headerDivider:SetPoint("TOPRIGHT", LVProfessionWindow.header, "BOTTOMRIGHT", 0, 0)
LVProfessionWindow.headerDivider:SetHeight(1)

LVProfessionWindow.title = ProfText(LVProfessionWindow, "GameFontNormalLarge", 16)
LVProfessionWindow.title:SetPoint("TOPLEFT", 22, -13)

-- "Live · Last Updated: 5m ago" in gray under the title.
LVProfessionWindow.status = ProfText(LVProfessionWindow, "GameFontHighlightSmall", 11)
LVProfessionWindow.status:SetPoint("TOPLEFT", LVProfessionWindow.title, "BOTTOMLEFT", 0, -5)
LVProfessionWindow.updated = ProfText(LVProfessionWindow, "GameFontHighlightSmall", 11)
LVProfessionWindow.updated:SetPoint("LEFT", LVProfessionWindow.status, "RIGHT", 0, 0)

-- Small X at the right of the header.
local profClose = CreateFrame("Button", nil, LVProfessionWindow, "BackdropTemplate")
profClose:SetSize(30, 30)
profClose:SetPoint("RIGHT", LVProfessionWindow.header, "RIGHT", -12, 0)
profClose:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8" })
profClose.lines = {}
for i, angle in ipairs({ math.pi / 4, -math.pi / 4 }) do
    local line = profClose:CreateTexture(nil, "OVERLAY")
    line:SetSize(14, 2)
    line:SetPoint("CENTER")
    line:SetColorTexture(1, 1, 1, 1)
    line:SetRotation(angle)
    profClose.lines[i] = line
end
local function StyleProfClose(btn, hovered)
    local t = lv.GetTheme()
    if hovered then
        local c = t.buttonBgHover
        btn:SetBackdropColor(c[1], c[2], c[3], 0.6)
    else
        btn:SetBackdropColor(0, 0, 0, 0)
    end
    for _, line in ipairs(btn.lines) do
        line:SetVertexColor(unpack(hovered and t.textPrimary or t.textSecondary))
    end
end
profClose:SetScript("OnClick", function() LVProfessionWindow:Hide() end)
profClose:SetScript("OnEnter", function(self) StyleProfClose(self, true) end)
profClose:SetScript("OnLeave", function(self) StyleProfClose(self, false) end)
lv.professionCloseBtn = profClose

-- One pill-shaped switcher for the three tabs (the active one gold).
local PROF_TABS = {
    { key = "overview", label = "TAB_OVERVIEW" },
    { key = "weekly", label = "LABEL_WEEKLY" },
    { key = "treasures", label = "TAB_TREASURES" },
}
local profSegment = CreateFrame("Frame", nil, LVProfessionWindow)
profSegment:SetSize(260, 26)
profSegment:SetPoint("RIGHT", profClose, "LEFT", -12, 0)
profSegment.items = {}

local function RefreshProfessionTabButtons()
    local t = lv.GetTheme()
    if not t then return end
    local x = 3
    for _, item in ipairs(profSegment.items) do
        item.Text:SetText(L[item.labelKey] or item.labelKey)
        local width = math.ceil(item.Text:GetStringWidth() or 40) + 24
        item:SetWidth(width)
        item:ClearAllPoints()
        item:SetPoint("LEFT", profSegment, "LEFT", x, 0)
        x = x + width + 2
        if item.tabKey == currentProfTab then
            lv.SetCapsule(item, PROF_GOLD)
            item.Text:SetTextColor(unpack(PROF_DARK_TEXT))
        else
            lv.SetCapsule(item, item.hovered and (t.buttonBg or t.backgroundAlt) or nil)
            item.Text:SetTextColor(unpack(item.hovered and t.textPrimary or t.textSecondary))
        end
    end
    profSegment:SetWidth(x + 1)
    lv.SetCapsule(profSegment, t.modernInset or t.backgroundSolid)
end

for _, tab in ipairs(PROF_TABS) do
    local item = CreateFrame("Button", nil, profSegment)
    item:SetHeight(20)
    item.tabKey, item.labelKey = tab.key, tab.label
    item.Text = ProfText(item, "GameFontHighlightSmall", 11)
    item.Text:SetPoint("CENTER")
    item.Text:SetJustifyH("CENTER")
    item:SetScript("OnEnter", function(self) self.hovered = true; RefreshProfessionTabButtons() end)
    item:SetScript("OnLeave", function(self) self.hovered = false; RefreshProfessionTabButtons() end)
    item:SetScript("OnClick", function(self)
        if currentProfTab == self.tabKey then return end
        currentProfTab = self.tabKey
        RefreshProfessionTabButtons()
        if currentProfChar then lv.ShowProfessionWindow(currentProfChar, true) end
    end)
    profSegment.items[#profSegment.items + 1] = item
end
LVProfessionWindow.segment = profSegment

local profScroll = CreateFrame("ScrollFrame", nil, LVProfessionWindow)
profScroll:SetPoint("TOPLEFT", 20, -(PROF_HEADER_HEIGHT + 14))
profScroll:SetPoint("BOTTOMRIGHT", -20, 16)
profScroll:SetClipsChildren(true)
profScroll:EnableMouseWheel(true)

local profContent = CreateFrame("Frame", nil, profScroll)
profContent:SetSize(PROF_CARD_WIDTH, 1)
profScroll:SetScrollChild(profContent)
profScroll:SetScript("OnMouseWheel", function(self, delta)
    local maxScroll = math.max(0, profContent:GetHeight() - self:GetHeight())
    self:SetVerticalScroll(math.max(0, math.min(maxScroll, self:GetVerticalScroll() - (delta * 36))))
end)

local function ApplyProfessionWindowTheme(t)
    t = t or lv.GetTheme()
    LVProfessionWindow:SetBackdropColor(unpack(t.modernWindow or t.backgroundSolid))
    lv.ApplyBorderStyle(LVProfessionWindow, "panelStructural", t)
    local header = t.modernHeader or t.backgroundSolid
    LVProfessionWindow.header:SetColorTexture(header[1], header[2], header[3], 1)
    local edge = t.modernBorder or t.borderPrimary
    LVProfessionWindow.headerDivider:SetColorTexture(edge[1], edge[2], edge[3], edge[4] or 1)
    LVProfessionWindow.title:SetTextColor(unpack(t.textPrimary))
    StyleProfClose(profClose, false)
    RefreshProfessionTabButtons()
end

lv.LVProfessionWindow = LVProfessionWindow

-- Profession cards (two professions at most).
local PROF_STAT_X = 300       -- Overview: first stat column
local PROF_STAT_GAP = 200     -- Overview: second stat column
local PROF_LIST_TOP = -66     -- Weekly / Treasures: where the lists start
local PROF_LIST_ROW = 26
local PROF_COLUMN_WIDTH = math.floor((PROF_CARD_WIDTH - 48) / 2)

-- A list row: a divider above it, a label at the left and a pill at the right.
local function CreateProfListRow(parent)
    local row = CreateFrame("Button", nil, parent)
    row:SetSize(PROF_COLUMN_WIDTH, PROF_LIST_ROW)
    row.line = row:CreateTexture(nil, "BORDER")
    row.line:SetPoint("TOPLEFT")
    row.line:SetPoint("TOPRIGHT")
    row.line:SetHeight(1)
    row.pill = CreateProfPill(row)
    row.pill:SetPoint("RIGHT", row, "RIGHT", 0, 0)
    row.text = ProfText(row, "GameFontHighlight", 12)
    row.text:SetPoint("LEFT", row, "LEFT", 0, 0)
    row.text:SetPoint("RIGHT", row.pill, "LEFT", -8, 0)
    row:Hide()
    return row
end

local profRows = {}
for i = 1, 2 do
    local f = CreateFrame("Frame", nil, profContent, "BackdropTemplate")
    f:SetSize(PROF_CARD_WIDTH, 120)
    f:SetPoint("TOPLEFT", 0, -((i - 1) * 132))
    f:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8" })

    f.iconBadge = CreateCircularBadge(f, "TOPLEFT", f, "TOPLEFT", 16, -14, PROFESSION_WINDOW_BADGE_STYLE)
    f.icon = f.iconBadge.icon

    f.name = ProfText(f, "GameFontNormalLarge", 15)
    f.name:SetPoint("TOPLEFT", f.iconBadge, "TOPRIGHT", 12, -1)
    f.name:SetWidth(240)
    f.skill = ProfText(f, "GameFontHighlightSmall", 11)
    f.skill:SetPoint("TOPLEFT", f.name, "BOTTOMLEFT", 0, -5)
    f.skill:SetWidth(240)

    -- Overview: Knowledge and Concentration as label-over-value stats.
    f.knowledgeLabel = ProfText(f, "GameFontHighlightSmall", 10)
    f.knowledgeLabel:SetPoint("TOPLEFT", PROF_STAT_X, -16)
    f.knowledge = ProfText(f, "GameFontHighlight", 14)
    f.knowledge:SetPoint("TOPLEFT", f.knowledgeLabel, "BOTTOMLEFT", 0, -5)
    f.knowledge:SetWidth(PROF_STAT_GAP - 16)

    f.concLabel = ProfText(f, "GameFontHighlightSmall", 10)
    f.concLabel:SetPoint("TOPLEFT", PROF_STAT_X + PROF_STAT_GAP, -16)
    f.concText = ProfText(f, "GameFontHighlight", 14)
    f.concText:SetPoint("TOPLEFT", f.concLabel, "BOTTOMLEFT", 0, -5)
    f.concBar = CreateFrame("Frame", nil, f)
    f.concBar:SetSize(PROF_CARD_WIDTH - PROF_STAT_X - PROF_STAT_GAP - 16, 5)
    f.concBar:SetPoint("TOPLEFT", f.concText, "BOTTOMLEFT", 0, -7)
    f.concBar.fill = CreateFrame("Frame", nil, f.concBar)
    f.concBar.fill:SetPoint("TOPLEFT")
    f.concBar.fill:SetPoint("BOTTOMLEFT")
    f.concBar.fill:SetWidth(1)

    -- Weekly: knowledge sources as rows with "done / total" pills, two columns.
    f.sourceRows = {}
    for idx = 1, 5 do
        local row = CreateProfListRow(f)
        local col = (idx <= 3) and 0 or 1
        local rowIdx = (idx <= 3) and (idx - 1) or (idx - 4)
        row:SetPoint("TOPLEFT", 16 + col * (PROF_COLUMN_WIDTH + 16), PROF_LIST_TOP - rowIdx * PROF_LIST_ROW)
        row:EnableMouse(false) -- the card's tooltip lists every source's quests
        f.sourceRows[idx] = row
    end

    -- Treasures: a gray label with its count over each list.
    f.uniqueHeader = ProfText(f, "GameFontHighlightSmall", 10)
    f.uniqueHeader:SetPoint("TOPLEFT", 16, PROF_LIST_TOP + 4)
    f.uniqueCount = ProfText(f, "GameFontHighlightSmall", 10)
    f.uniqueCount:SetPoint("TOPRIGHT", f, "TOPLEFT", 16 + PROF_COLUMN_WIDTH, PROF_LIST_TOP + 4)
    f.uniqueCount:SetJustifyH("RIGHT")
    f.weeklyHeader = ProfText(f, "GameFontHighlightSmall", 10)
    f.weeklyHeader:SetPoint("TOPLEFT", 32 + PROF_COLUMN_WIDTH, PROF_LIST_TOP + 4)
    f.weeklyCount = ProfText(f, "GameFontHighlightSmall", 10)
    f.weeklyCount:SetPoint("TOPRIGHT", f, "TOPLEFT", 32 + 2 * PROF_COLUMN_WIDTH, PROF_LIST_TOP + 4)
    f.weeklyCount:SetJustifyH("RIGHT")

    f.treasureButtons = {}
    for idx = 1, 16 do
        local btn = CreateProfListRow(f)
        local col = (idx <= 8) and 0 or 1
        local rowIdx = (idx - 1) % 8
        btn:SetPoint("TOPLEFT", 16 + col * (PROF_COLUMN_WIDTH + 16), PROF_LIST_TOP - 14 - rowIdx * PROF_LIST_ROW)
        f.treasureButtons[idx] = btn
    end

    profRows[i] = f
end

-- Secondary professions (Cooking, Fishing, Archaeology): one card on the Overview,
-- three columns of icon, name, skill and a bar. They have no knowledge or treasures.
local PROF_SECONDARY_COLUMN = math.floor((PROF_CARD_WIDTH - 32) / 3)
local profSecondary = CreateFrame("Frame", nil, profContent, "BackdropTemplate")
profSecondary:SetSize(PROF_CARD_WIDTH, 108)
profSecondary:SetBackdrop({ bgFile = "Interface\Buttons\WHITE8X8" })
profSecondary.header = ProfText(profSecondary, "GameFontHighlightSmall", 10)
profSecondary.header:SetPoint("TOPLEFT", 16, -14)
profSecondary.entries = {}
for idx = 1, 3 do
    local x = 16 + (idx - 1) * PROF_SECONDARY_COLUMN
    local e = {}
    e.badge = CreateCircularBadge(profSecondary, "TOPLEFT", profSecondary, "TOPLEFT", x, -36, PROFESSION_WINDOW_BADGE_STYLE)
    e.name = ProfText(profSecondary, "GameFontHighlight", 13)
    e.name:SetPoint("TOPLEFT", e.badge, "TOPRIGHT", 10, 0)
    e.name:SetWidth(PROF_SECONDARY_COLUMN - 62)
    e.tier = ProfText(profSecondary, "GameFontHighlightSmall", 10)
    e.tier:SetPoint("TOPLEFT", e.name, "BOTTOMLEFT", 0, -3)
    e.tier:SetWidth(PROF_SECONDARY_COLUMN - 62)
    e.tier:SetWordWrap(false)
    e.skill = ProfText(profSecondary, "GameFontHighlightSmall", 11)
    e.bar = CreateFrame("Frame", nil, profSecondary)
    e.bar:SetSize(PROF_SECONDARY_COLUMN - 62, 5)
    e.bar:SetPoint("TOPLEFT", e.skill, "BOTTOMLEFT", 0, -6)
    e.bar.fill = CreateFrame("Frame", nil, e.bar)
    e.bar.fill:SetPoint("TOPLEFT")
    e.bar.fill:SetPoint("BOTTOMLEFT")
    e.bar.fill:SetWidth(1)
    profSecondary.entries[idx] = e
end
profSecondary:Hide()
LVProfessionWindow.secondary = profSecondary

-- No professions text
local noProfText = profContent:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
noProfText:SetPoint("CENTER", 0, 0)
noProfText:SetText(L["LABEL_NO_PROFESSIONS"])
noProfText:Hide()

C_Timer.After(0, function()
    if lv.RegisterThemedElement then
        lv.RegisterThemedElement(LVProfessionWindow, function(_, theme) ApplyProfessionWindowTheme(theme) end)
    end
    ApplyProfessionWindowTheme()
end)

local QueueTreasureRefreshOnItemLoad

local function GetTreasureZoneName(questID)
    local wp = questID and TREASURE_WAYPOINT_BY_QUEST[questID]
    if wp and wp.zoneName then
        return wp.zoneName
    end
    if not wp or not C_Map or not C_Map.GetMapInfo then
        return nil
    end

    local mapInfo = C_Map.GetMapInfo(wp.map)
    if not mapInfo or not mapInfo.name then
        return nil
    end

    local zoneName = mapInfo.name
    local parentMapID = mapInfo.parentMapID
    if parentMapID and parentMapID > 0 then
        local parentInfo = C_Map.GetMapInfo(parentMapID)
        if parentInfo and parentInfo.name and parentInfo.name ~= zoneName then
            return string.format("%s (%s)", zoneName, parentInfo.name)
        end
    end

    return zoneName
end

-- Names for treatise and weekly quests whose title the game may not have loaded yet.
local QUEST_NAME_FALLBACK = {
    -- Midnight Treatises
    [95127] = "Thalassian Treatise on Alchemy",
    [95128] = "Thalassian Treatise on Blacksmithing",
    [95129] = "Thalassian Treatise on Enchanting",
    [83728] = "Thalassian Treatise on Engineering",
    [95130] = "Thalassian Treatise on Herbalism",
    [95131] = "Thalassian Treatise on Inscription",
    [95133] = "Thalassian Treatise on Jewelcrafting",
    [95134] = "Thalassian Treatise on Leatherworking",
    [95135] = "Thalassian Treatise on Mining",
    [95136] = "Thalassian Treatise on Skinning",
    [95137] = "Thalassian Treatise on Tailoring",

    -- Midnight weekly artisan quests
    [93690] = "Alchemy Services Requested",
    [93691] = "Blacksmithing Services Requested",
    [93692] = "Engineering Services Requested",
    [93693] = "Inscription Services Requested",
    [93694] = "Jewelcrafting Services Requested",
    [93695] = "Leatherworking Services Requested",
    [93696] = "Tailoring Services Requested",
    [93697] = "Enchanting Trainer Weekly",
    [93698] = "Enchanting Trainer Weekly",
    [93699] = "Enchanting Trainer Weekly",
    [93700] = "Herbalism Trainer Weekly",
    [93701] = "Herbalism Trainer Weekly",
    [93702] = "Herbalism Trainer Weekly",
    [93703] = "Herbalism Trainer Weekly",
    [93704] = "Herbalism Trainer Weekly",
    [93705] = "Mining Trainer Weekly",
    [93706] = "Mining Trainer Weekly",
    [93707] = "Mining Trainer Weekly",
    [93708] = "Mining Trainer Weekly",
    [93709] = "Mining Trainer Weekly",
    [93710] = "Skinning Trainer Weekly",
    [93711] = "Skinning Trainer Weekly",
    [93712] = "Skinning Trainer Weekly",
    [93713] = "Skinning Trainer Weekly",
    [93714] = "Skinning Trainer Weekly",
}
local TREASURE_ITEM_BY_QUEST = {
    [81425] = 238465, [81426] = 238465, [81427] = 238465, [81428] = 238465, [81429] = 238465, [81430] = 238466,
    [88529] = 238626, [88530] = 238625, [88534] = 238625, [88536] = 238625, [88537] = 238625, [88549] = 238625,
    [88673] = 237496, [88674] = 237496, [88675] = 237496, [88676] = 237496, [88677] = 237496, [88678] = 237506,
    [89067] = 238572, [89068] = 238573, [89069] = 238574, [89070] = 238575, [89071] = 238576, [89072] = 238577, [89073] = 238578, [89074] = 238579,
    [89078] = 238612, [89079] = 238613, [89080] = 238614, [89081] = 238615, [89082] = 238616, [89083] = 238617, [89084] = 238618, [89085] = 238619,
    [89089] = 238588, [89090] = 238589, [89091] = 238590, [89092] = 238591, [89093] = 238592, [89094] = 238593, [89095] = 238594, [89096] = 238595,
    [89100] = 238548, [89101] = 238549, [89102] = 238550, [89103] = 238551, [89104] = 238552, [89105] = 238553, [89106] = 238554, [89107] = 238555,
    [89111] = 238532, [89112] = 238533, [89113] = 238534, [89114] = 238535, [89115] = 238536, [89116] = 238537, [89117] = 238538, [89118] = 238539,
    [89122] = 238580, [89123] = 238581, [89124] = 238582, [89125] = 238583, [89126] = 238584, [89127] = 238585, [89128] = 238586, [89129] = 238587,
    [89133] = 238556, [89134] = 238557, [89135] = 238558, [89136] = 238559, [89137] = 238560, [89138] = 238561, [89139] = 238562, [89140] = 238563,
    [89144] = 238596, [89145] = 238597, [89146] = 238598, [89147] = 238599, [89148] = 238600, [89149] = 238601, [89150] = 238602, [89151] = 238603,
    [89155] = 238475, [89156] = 238474, [89157] = 238473, [89158] = 238472, [89159] = 238471, [89160] = 238470, [89161] = 238469, [89162] = 238468,
    [89166] = 238628, [89167] = 238629, [89168] = 238630, [89169] = 238631, [89170] = 238632, [89171] = 238633, [89172] = 238634, [89173] = 238635,
    [89177] = 238540, [89178] = 238541, [89179] = 238542, [89180] = 238543, [89181] = 238544, [89182] = 238545, [89183] = 238546, [89184] = 238547,
    [93528] = 259188, [93529] = 259189, [93530] = 259190, [93531] = 259191, [93532] = 259192, [93533] = 259193, [93534] = 259194, [93535] = 259195,
    [93536] = 259196, [93537] = 259197, [93538] = 259199, [93539] = 259198, [93540] = 259200, [93541] = 259201, [93542] = 259202, [93543] = 259203,
    [95048] = 267654, [95049] = 267654, [95050] = 267654, [95051] = 267654, [95052] = 267654, [95053] = 267655,
}

-- Treasures are named by the item they give (localized by the game); a hidden
-- tracking quest's own title is not what players see.
local function GetQuestDisplayName(questID)
    if not questID then
        return L["LABEL_UNKNOWN"]
    end
    local itemID = TREASURE_ITEM_BY_QUEST[questID]
    if itemID then
        local itemName = C_Item and C_Item.GetItemNameByID and C_Item.GetItemNameByID(itemID)
        if itemName and itemName ~= "" then
            return LT(itemName, itemName)
        end
        if C_Item and C_Item.RequestLoadItemDataByID then
            C_Item.RequestLoadItemDataByID(itemID)
            QueueTreasureRefreshOnItemLoad(itemID)
        end
    end
    local title = C_QuestLog and C_QuestLog.GetTitleForQuestID and C_QuestLog.GetTitleForQuestID(questID)
    if title and title ~= "" then
        return title
    end
    if C_QuestLog and C_QuestLog.RequestLoadQuestByID then
        C_QuestLog.RequestLoadQuestByID(questID)
    end
    if QUEST_NAME_FALLBACK[questID] then
        return QUEST_NAME_FALLBACK[questID]
    end
    local SKILL_NAME_BY_ID = {
        [171] = "Alchemy", [164] = "Blacksmithing", [333] = "Enchanting", [202] = "Engineering",
        [182] = "Herbalism", [773] = "Inscription", [755] = "Jewelcrafting", [165] = "Leatherworking",
        [186] = "Mining", [393] = "Skinning", [197] = "Tailoring",
    }
    for skillLineID, data in pairs(MIDNIGHT_TREASURE_QUESTS or {}) do
        if data.unique then
            for idx, qid in ipairs(data.unique) do
                if qid == questID then
                    local pName = L[SKILL_NAME_BY_ID[skillLineID] or ""] or SKILL_NAME_BY_ID[skillLineID] or L["LABEL_PROFESSION"]
                    return string.format(LT("LABEL_UNIQUE_TREASURE_FMT"), pName, idx)
                end
            end
        end
        if data.weekly then
            for idx, qid in ipairs(data.weekly) do
                if qid == questID then
                    local pName = L[SKILL_NAME_BY_ID[skillLineID] or ""] or SKILL_NAME_BY_ID[skillLineID] or L["LABEL_PROFESSION"]
                    return string.format(LT("LABEL_WEEKLY_TREASURE_FMT"), pName, idx)
                end
            end
        end
    end
    return string.format("%s %d", L["LABEL_QUEST"], questID)
end

local function QuestStatusLine(done, questName)
    local doneWord = L["STATUS_DONE_WORD"]
    local missWord = L["STATUS_MISSING_WORD"]
    local status = done and ("|cff00ff00" .. doneWord .. "|r") or ("|cffff5555" .. missWord .. "|r")
    return string.format("%s: %s", status, questName)
end

local function GetStoredQuestDisplayName(questID, storedName)
    if storedName and storedName ~= "" then
        return storedName
    end
    return string.format("%s %d", L["LABEL_QUEST"], tonumber(questID) or 0)
end

local function PrintProfessionMessage(msg)
    local prefix = "|cff9933ff" .. ((L and L["MSG_PREFIX"]) or "LiteVault") .. "|r "
    print(prefix .. msg)
end

local function HasTomTom()
    local loaded = C_AddOns and C_AddOns.IsAddOnLoaded and C_AddOns.IsAddOnLoaded("TomTom")
    return (loaded and _G.TomTom) and true or false
end

local function CanUseBlizzardWaypoint()
    return C_Map and C_Map.SetUserWaypoint and C_SuperTrack and C_SuperTrack.SetSuperTrackedUserWaypoint and UiMapPoint and UiMapPoint.CreateFromCoordinates
end

local function SetBlizzardTreasureWaypoint(mapID, x, y)
    if not CanUseBlizzardWaypoint() then
        return false
    end
    local point = UiMapPoint.CreateFromCoordinates(mapID, x, y)
    if not point then
        return false
    end
    C_Map.SetUserWaypoint(point)
    C_SuperTrack.SetSuperTrackedUserWaypoint(true)
    return true
end

local function SetTreasureWaypoint(questID, title)
    local wp = TREASURE_WAYPOINT_BY_QUEST[questID]
    if not wp then
        PrintProfessionMessage(L["MSG_TREASURE_NO_WAYPOINT"])
        return
    end
    local displayTitle = title or GetQuestDisplayName(questID)
    if HasTomTom() then
        _G.TomTom:AddWaypoint(wp.map, wp.x, wp.y, {
            title = displayTitle,
            persistent = false,
            source = addonName,
        })
        PrintProfessionMessage(string.format(L["MSG_TREASURE_WAYPOINT_SET"], displayTitle, wp.x * 100, wp.y * 100))
        return
    end
    if SetBlizzardTreasureWaypoint(wp.map, wp.x, wp.y) then
        PrintProfessionMessage(string.format(L["MSG_TREASURE_BLIZZ_WAYPOINT_SET"], displayTitle, wp.x * 100, wp.y * 100))
        return
    end
    PrintProfessionMessage(L["MSG_TOMTOM_NOT_DETECTED"])
end

local function SetGlyphWaypoint(glyph, zoneData)
    if not glyph or not zoneData then
        return
    end
    local displayTitle = glyph.label or LT("TAB_GLYPHS")
    if HasTomTom() then
        _G.TomTom:AddWaypoint(zoneData.map, glyph.x, glyph.y, {
            title = displayTitle,
            persistent = false,
            source = addonName,
        })
        PrintProfessionMessage(string.format(L["MSG_TREASURE_WAYPOINT_SET"], displayTitle, glyph.x * 100, glyph.y * 100))
        return
    end
    if SetBlizzardTreasureWaypoint(zoneData.map, glyph.x, glyph.y) then
        PrintProfessionMessage(string.format(L["MSG_TREASURE_BLIZZ_WAYPOINT_SET"], displayTitle, glyph.x * 100, glyph.y * 100))
        return
    end
    PrintProfessionMessage(L["MSG_TOMTOM_NOT_DETECTED"])
end

QueueTreasureRefreshOnItemLoad = function(itemID)
    if not itemID or pendingTreasureRefresh then return end
    if not C_Item or not Item or not Item.CreateFromItemID then return end
    pendingTreasureRefresh = true
    local item = Item:CreateFromItemID(itemID)
    item:ContinueOnItemLoad(function()
        pendingTreasureRefresh = false
        if currentProfChar and LVProfessionWindow and LVProfessionWindow:IsShown() and currentProfTab == "treasures" then
            lv.ShowProfessionWindow(currentProfChar, true)
        end
    end)
end

local function CleanTrackerLabel(text)
    if not text or text == "" then return text end
    -- Remove noisy tracker prefixes like "12.x Professions - Tracker - "
    local cleaned = tostring(text)
    cleaned = cleaned:gsub("^%d+%.x%s+", "")
    cleaned = cleaned:gsub("^%d+%.%d+%s+", "")
    cleaned = cleaned:gsub("^[Pp]rofessions%s*%-%s*Tracker%s*%-%s*", "")
    return cleaned
end

local function IsStoredQuestDone(profData, questID)
    if not profData or not profData.treasureQuestStates then
        return nil
    end
    local state = profData.treasureQuestStates[questID]
    if state == nil then
        return nil
    end
    return state and true or false
end

local function IsQuestDoneForCharacter(charKey, profData, questID)
    if charKey == lv.PLAYER_KEY then
        return C_QuestLog.IsQuestFlaggedCompleted(questID) and true or false
    end
    local stored = IsStoredQuestDone(profData, questID)
    if stored ~= nil then
        return stored
    end
    return false
end

local function CountCompletedQuestsForCharacter(charKey, profData, questList)
    if not questList or #questList == 0 then
        return 0, 0
    end
    local done = 0
    for _, qid in ipairs(questList) do
        if IsQuestDoneForCharacter(charKey, profData, qid) then
            done = done + 1
        end
    end
    return done, #questList
end

local function IsAchievementCriteriaDone(achievementID, criteriaID)
    if not (achievementID and criteriaID) then
        return false
    end
    local _, _, completed = GetAchievementCriteriaInfoByID(achievementID, criteriaID)
    if completed ~= nil then
        return completed and true or false
    end
    if criteriaID <= (GetAchievementNumCriteria(achievementID) or 0) then
        local _, _, fallbackDone = GetAchievementCriteriaInfo(achievementID, criteriaID)
        return fallbackDone and true or false
    end
    return false
end

local function IsGlyphDone(zoneData, glyph)
    if glyph and glyph.achievementID then
        return select(4, GetAchievementInfo(glyph.achievementID)) and true or false
    end
    return IsAchievementCriteriaDone(zoneData and zoneData.achievementID, glyph and glyph.criteriaID)
end

local function CountCompletedGlyphs(zoneData)
    if not zoneData or not zoneData.glyphs then
        return 0, 0
    end
    local done = 0
    for _, glyph in ipairs(zoneData.glyphs) do
        if IsGlyphDone(zoneData, glyph) then
            done = done + 1
        end
    end
    return done, #zoneData.glyphs
end

lv.GetMidnightGlyphZones = function()
    return MIDNIGHT_GLYPH_ZONES
end

lv.IsGlyphCompleted = function(zoneData, glyph)
    if not zoneData or not glyph then
        return false
    end
    return IsGlyphDone(zoneData, glyph)
end

lv.CountCompletedGlyphs = CountCompletedGlyphs
lv.SetGlyphWaypoint = SetGlyphWaypoint

local function FormatProfessionSnapshotAge(timestamp)
    timestamp = tonumber(timestamp)
    if not timestamp or timestamp <= 0 then
        return L["LABEL_UNKNOWN"]
    end
    local elapsed = math.max(0, time() - timestamp)
    if elapsed < 60 then
        return L["TIME_JUST_NOW"]
    elseif elapsed < 3600 then
        return string.format(L["TIME_MINUTES_AGO_FMT"], math.floor(elapsed / 60))
    elseif elapsed < 86400 then
        return string.format(L["TIME_HOURS_AGO_FMT"], math.floor(elapsed / 3600))
    end
    return string.format(L["TIME_DAYS_AGO_FMT"], math.floor(elapsed / 86400))
end

-- 3. PUBLIC FUNCTION
-- Gathering professions have no concentration.
local GATHERING_SKILL_LINES = { [182] = true, [186] = true, [393] = true }
local GATHERING_PROFESSION_NAMES = {
    ["Mining"] = true, ["Herbalism"] = true, ["Skinning"] = true,
    ["Bergbau"] = true, ["Kräuterkunde"] = true, ["Kürschnerei"] = true,
    ["Minage"] = true, ["Herboristerie"] = true, ["Dépeçage"] = true,
    ["Minería"] = true, ["Herboristería"] = true, ["Desuello"] = true,
    ["Mineração"] = true, ["Herborismo"] = true, ["Esfolamento"] = true,
    ["Горное дело"] = true, ["Травничество"] = true, ["Снятие шкур"] = true,
    ["采矿"] = true, ["草药学"] = true, ["剥皮"] = true,
    ["採礦"] = true, ["草藥學"] = true, ["剝皮"] = true,
    ["채광"] = true, ["약초채집"] = true, ["무두질"] = true,
}

-- The Weekly tab's tooltip: every knowledge source with its quests.
local function ShowKnowledgeSourcesTooltip(card)
    local entries = card._knowledgeEntries or {}
    if #entries == 0 then return end
    GameTooltip:SetOwner(card, "ANCHOR_CURSOR_RIGHT")
    GameTooltip:ClearLines()
    GameTooltip:SetText(card._profDisplayName or LT("TITLE_KNOWLEDGE_SOURCES"), 0.4, 0.8, 1)
    GameTooltip:SetClampedToScreen(true)
    for _, e in ipairs(entries) do
        if e.key == "treatise" then
            GameTooltip:AddLine(" ")
            GameTooltip:AddLine(L["LABEL_TREATISE"], 1, 0.82, 0)
            if e.questID then
                GameTooltip:AddLine(QuestStatusLine(e.done, GetStoredQuestDisplayName(e.questID, e.questName)), 1, 1, 1)
            end
        elseif e.key == "artisan" then
            GameTooltip:AddLine(" ")
            GameTooltip:AddLine(L["LABEL_ARTISAN_QUEST"], 1, 0.82, 0)
            if e.currencyInfo then
                local cur = tonumber(e.currencyInfo.quantity) or 0
                local max = tonumber(e.currencyInfo.maxQuantity) or 0
                GameTooltip:AddLine(string.format("%s: %d/%d", CleanTrackerLabel(e.currencyInfo.name) or L["LABEL_ARTISAN_QUEST"], cur, max), 1, 1, 1)
            end
            if e.questIDs and #e.questIDs > 0 then
                local doneCount = tonumber(e.doneCount) or 0
                local totalCount = tonumber(e.totalCount) or #e.questIDs
                GameTooltip:AddLine(string.format("%s: %d/%d", L["LABEL_WEEKLY"], doneCount, totalCount), 0.85, 0.85, 0.85)
                for _, qid in ipairs(e.questIDs) do
                    local done = e.questStates and e.questStates[qid] and true or false
                    GameTooltip:AddLine(QuestStatusLine(done, GetStoredQuestDisplayName(qid, e.questNames and e.questNames[qid])), 1, 1, 1)
                end
            end
        elseif e.key == "catchup" and e.currencyInfo then
            local ci = e.currencyInfo
            GameTooltip:AddLine(" ")
            GameTooltip:AddLine(CleanTrackerLabel(ci.name) or L["LABEL_CATCHUP"], 1, 0.82, 0)
            GameTooltip:AddLine(string.format("%s: %d/%d", L["LABEL_CATCHUP"], tonumber(ci.quantity) or 0, tonumber(ci.maxQuantity) or 0), 1, 1, 1)
            if e.unlockQuests and #e.unlockQuests > 0 then
                GameTooltip:AddLine(L["LABEL_UNLOCK_REQUIREMENTS"], 1, 0.82, 0)
                for _, qid in ipairs(e.unlockQuests) do
                    local done = e.unlockQuestStates and e.unlockQuestStates[qid] and true or false
                    GameTooltip:AddLine(QuestStatusLine(done, GetStoredQuestDisplayName(qid, e.unlockQuestNames and e.unlockQuestNames[qid])), 1, 1, 1)
                end
            end
        end
    end
    GameTooltip:Show()
end

-- The tooltip of one treasure row: zone, coordinates, note, and what a click does.
local function ShowTreasureTooltip(btn)
    local questID, label = btn.questID, btn.label
    GameTooltip:SetOwner(btn, "ANCHOR_CURSOR_RIGHT")
    GameTooltip:ClearLines()
    GameTooltip:SetText(label, 0.4, 0.8, 1)
    local wp = TREASURE_WAYPOINT_BY_QUEST[questID]
    if wp then
        local zoneName = GetTreasureZoneName(questID)
        if zoneName then
            GameTooltip:AddLine(string.format("%s: %s", L["LABEL_ZONE"], zoneName), 1, 1, 1)
        end
        GameTooltip:AddLine(string.format("%s: %.1f / %.1f", L["LABEL_COORDINATES"], wp.x * 100, wp.y * 100), 1, 1, 1)
        if wp.note and wp.note ~= "" then
            GameTooltip:AddLine(wp.note, 0.85, 0.85, 0.85, true)
        end
        if HasTomTom() then
            GameTooltip:AddLine(L["TOOLTIP_TREASURE_SET_WAYPOINT"], 0.2, 1, 0.2)
        elseif CanUseBlizzardWaypoint() then
            GameTooltip:AddLine(L["TOOLTIP_TREASURE_SET_BLIZZ_WAYPOINT"], 0.2, 1, 0.2)
        else
            GameTooltip:AddLine(L["MSG_TOMTOM_NOT_DETECTED"], 1, 0.2, 0.2)
        end
    else
        GameTooltip:AddLine(L["TOOLTIP_TREASURE_NO_FIXED_LOCATION"], 1, 0.82, 0)
    end
    GameTooltip:Show()
end

local function HideProfessionParts(card)
    for _, region in ipairs({ card.knowledgeLabel, card.knowledge, card.concLabel, card.concText, card.concBar,
        card.uniqueHeader, card.uniqueCount, card.weeklyHeader, card.weeklyCount }) do
        region:Hide()
    end
    for _, row in ipairs(card.sourceRows) do row:Hide() end
    for _, btn in ipairs(card.treasureButtons) do
        btn:Hide()
        btn:SetScript("OnClick", nil)
        btn:SetScript("OnEnter", nil)
        btn:SetScript("OnLeave", nil)
    end
end

-- A list row: its label, a "done / total" or status pill, and the divider.
local function FillProfListRow(row, index, text, pillText, done, t)
    row.text:SetText(text or "")
    row.text:SetTextColor(unpack(t.textPrimary))
    SetProfPill(row.pill, pillText, done, t)
    local c = t.buttonBg or t.backgroundAlt
    row.line:SetColorTexture(c[1], c[2], c[3], 1)
    row.line:SetShown(index > 1)
    row:Show()
end

local function CountPill(done, total)
    return string.format("%d / %d", done or 0, total or 0), (total or 0) > 0 and (done or 0) >= total
end

function lv.ShowProfessionWindow(charKey, forceRefresh)
    if LVProfessionWindow:IsShown() and currentProfChar == charKey and not forceRefresh then
        LVProfessionWindow:Hide()
        currentProfChar = nil
        return
    end
    currentProfChar = charKey

    -- Scan current character's professions if viewing self
    if lv.IsCurrentProfessionCharacter(charKey) then
        lv.ScanProfessionDetails()
    end

    local data = LiteVaultDB[charKey]
    if not data then return end

    local t = lv.GetTheme()
    ApplyProfessionWindowTheme(t)
    local nameOnly = charKey:match("^([^-]+)")
    if lv.GetCharacterName then nameOnly = lv.GetCharacterName(charKey) end -- WoW Forever
    local cc = C_ClassColor.GetClassColor(data.class or "WARRIOR")
    LVProfessionWindow.title:SetText(string.format(L["TITLE_PROFESSIONS"], cc:WrapTextInColorCode(nameOnly)))

    for i = 1, 2 do
        profRows[i]:Hide()
    end
    profSecondary:Hide()
    noProfText:Hide()
    profScroll:SetVerticalScroll(0)

    -- Use professionDetails if it has data, otherwise fall back to basic professions
    local profData = (data.professionDetails and #data.professionDetails > 0) and data.professionDetails or data.professions or {}
    local secondaryData = data.secondaryProfessions or {}
    if lv.GetForeverProfessions then profData, secondaryData = lv.GetForeverProfessions(data) end

    local latestSnapshot = nil
    local hasStaleSnapshot = false
    for _, prof in ipairs(profData) do
        local weekly = prof.weeklySources
        local capturedAt = weekly and tonumber(weekly.capturedAt) or tonumber(prof.snapshotTimestamp)
        if capturedAt and (not latestSnapshot or capturedAt > latestSnapshot) then
            latestSnapshot = capturedAt
        end
        local status = weekly and lv.KnowledgeSources and lv.KnowledgeSources.GetSnapshotStatus
            and lv.KnowledgeSources.GetSnapshotStatus(weekly) or "unknown"
        if status == "stale" then
            hasStaleSnapshot = true
        end
    end
    -- Status word in a soft color (green live, amber cached, red stale), the rest gray.
    local statusKey, statusColor = "STATUS_CACHED", "ffd9b45c"
    if lv.IsCurrentProfessionCharacter(charKey) then
        statusKey, statusColor = "STATUS_LIVE", "ff4fc08d"
    elseif hasStaleSnapshot then
        statusKey, statusColor = "STATUS_STALE", "ffe06c6c"
    end
    LVProfessionWindow.status:SetText(string.format("|c%s%s|r", statusColor, ProfStatusWord(statusKey)))
    LVProfessionWindow.updated:SetText(string.format("%s%s: %s", lv.TextSeparator(), L["LABEL_LAST_UPDATED"], FormatProfessionSnapshotAge(latestSnapshot)))
    LVProfessionWindow.updated:SetTextColor(unpack(t.textMuted))

    local showSecondary = currentProfTab == "overview" and #secondaryData > 0

    if #profData == 0 and not showSecondary then
        noProfText:SetTextColor(unpack(t.textMuted))
        noProfText:Show()
        profContent:SetHeight(math.max(1, profScroll:GetHeight()))
        LVProfessionWindow:Show()
        return
    end

    local yOffset = 0
    local requestedTreasureData = false
    for i, prof in ipairs(profData) do
        if i > 2 then break end
        local row = profRows[i]
        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", profContent, "TOPLEFT", 0, yOffset)
        row:SetBackdropColor(unpack(t.backgroundSolid))
        HideProfessionParts(row)
        row:SetScript("OnEnter", nil)
        row:SetScript("OnLeave", nil)

        SetCircularBadgeTexture(row.iconBadge, prof.icon or 136243)
        SetCircularBadgeState(row.iconBadge, false)
        local displayName = L[prof.name] or prof.name or L["LABEL_UNKNOWN"]
        row._profDisplayName = displayName
        row.name:SetText(displayName)
        row.name:SetTextColor(unpack(t.textPrimary))
        row.skill:SetText(string.format(L["LABEL_SKILL_LEVEL"], prof.skillLevel or 0, prof.maxSkillLevel or 0))
        row.skill:SetTextColor(unpack(t.textMuted))

        local isGathering = GATHERING_SKILL_LINES[prof.skillLineID] or GATHERING_PROFESSION_NAMES[prof.name] or false
        local cardHeight

        if lv.StyleForeverProfessionCard then
            cardHeight = lv.StyleForeverProfessionCard(row, prof, t, SetProfBar, FillProfListRow)
        elseif currentProfTab == "overview" then
            -- Knowledge, and Concentration with a bar (crafting professions only).
            row.knowledgeLabel:SetText(lv.ModernLabel(LT("LABEL_KNOWLEDGE_TITLE", "Knowledge")))
            row.knowledgeLabel:SetTextColor(unpack(t.textMuted))
            row.knowledgeLabel:Show()
            local kp = prof.knowledgePoints or 0
            if kp > 0 then
                row.knowledge:SetText(string.format(L["LABEL_KNOWLEDGE_AVAILABLE"], kp))
                row.knowledge:SetTextColor(unpack(PROF_GOLD))
            else
                row.knowledge:SetText(L["LABEL_NO_KNOWLEDGE"])
                row.knowledge:SetTextColor(unpack(t.textMuted))
            end
            row.knowledge:Show()
            if not isGathering then
                local conc = prof.concentration or 0
                local maxConc = prof.maxConcentration or 1000
                if maxConc == 0 then maxConc = 1000 end
                row.concLabel:SetText(lv.ModernLabel(LT("LABEL_CONCENTRATION_TITLE", "Concentration")))
                row.concLabel:SetTextColor(unpack(t.textMuted))
                row.concText:SetText(string.format("%d / %d", conc, maxConc))
                row.concText:SetTextColor(unpack(t.textPrimary))
                row.concLabel:Show()
                row.concText:Show()
                row.concBar:Show()
                SetProfBar(row.concBar, conc / maxConc, t)
            end
            cardHeight = 70
        elseif currentProfTab == "weekly" then
            local weeklyDone, weeklyTotal, catchCur, catchMax = 0, 0, 0, 0
            local treatiseDone, treatiseTotal = 0, 0
            local artisanDone, artisanTotal = 0, 0
            local unlockDone, unlockTotal = 0, 0
            local summary, entries, sourceStatus = GetStoredWeeklySourceData(prof)
            if summary then
                weeklyDone = tonumber(summary.weeklyDone) or 0
                weeklyTotal = tonumber(summary.weeklyTotal) or 0
                catchCur = tonumber(summary.catchUpCurrent) or 0
                catchMax = tonumber(summary.catchUpMax) or 0
            end
            for _, e in ipairs(entries or {}) do
                if e.key == "treatise" then
                    treatiseTotal = 1
                    treatiseDone = (e.done and 1) or 0
                elseif e.key == "artisan" then
                    artisanDone = tonumber(e.doneCount) or ((e.done and 1) or 0)
                    artisanTotal = tonumber(e.totalCount) or ((e.questIDs and #e.questIDs) or ((e.questID and 1) or 0))
                elseif e.key == "catchup" then
                    unlockTotal = e.unlockQuests and #e.unlockQuests or 0
                    for _, qid in ipairs(e.unlockQuests or {}) do
                        if e.unlockQuestStates and e.unlockQuestStates[qid] then
                            unlockDone = unlockDone + 1
                        end
                    end
                end
            end
            local sources = row.sourceRows
            if sourceStatus == "current" then
                row._knowledgeEntries = entries or {}
                local rows = {
                    { L["LABEL_WEEKLY"], weeklyDone, weeklyTotal },
                    { L["LABEL_CATCHUP"], catchCur, catchMax },
                    { L["LABEL_UNLOCKED"], unlockDone, unlockTotal },
                    { L["LABEL_TREATISE"], treatiseDone, treatiseTotal },
                    { L["LABEL_ARTISAN_QUEST"], artisanDone, artisanTotal },
                }
                for idx, item in ipairs(rows) do
                    local pillText, done = CountPill(item[2], item[3])
                    FillProfListRow(sources[idx], (idx <= 3) and idx or (idx - 3), item[1], pillText, done, t)
                end
            else
                -- Not scanned this week yet: the two totals as Unknown.
                row._knowledgeEntries = {}
                FillProfListRow(sources[1], 1, L["LABEL_WEEKLY"], L["LABEL_UNKNOWN"], false, t)
                FillProfListRow(sources[4], 1, L["LABEL_CATCHUP"], L["LABEL_UNKNOWN"], false, t)
            end
            row:SetScript("OnEnter", ShowKnowledgeSourcesTooltip)
            row:SetScript("OnLeave", function() GameTooltip:Hide() end)
            cardHeight = -PROF_LIST_TOP + 3 * PROF_LIST_ROW + 12
        else
            -- Treasures: unique treasures (click for a waypoint) and this week's.
            local tData = MIDNIGHT_TREASURE_QUESTS[prof.skillLineID]
            local uniqueDone, uniqueTotal = CountCompletedQuestsForCharacter(charKey, prof, tData and tData.unique or nil)
            local weeklyDoneCount, weeklyTotalCount = CountCompletedQuestsForCharacter(charKey, prof, tData and tData.weekly or nil)
            local weeklySnapshotStatus = lv.KnowledgeSources and lv.KnowledgeSources.GetSnapshotStatus
                and lv.KnowledgeSources.GetSnapshotStatus(prof.weeklySources) or "unknown"
            row.uniqueHeader:SetText(lv.ModernLabel(LT("LABEL_UNIQUE_TREASURES")))
            row.uniqueCount:SetText(string.format("%d / %d", uniqueDone, uniqueTotal))
            row.weeklyHeader:SetText(lv.ModernLabel(LT("LABEL_WEEKLY_TREASURES")))
            if weeklySnapshotStatus == "current" then
                row.weeklyCount:SetText(string.format("%d / %d", weeklyDoneCount, weeklyTotalCount))
            else
                row.weeklyCount:SetText(L["LABEL_UNKNOWN"])
            end
            for _, region in ipairs({ row.uniqueHeader, row.uniqueCount, row.weeklyHeader, row.weeklyCount }) do
                region:SetTextColor(unpack(t.textMuted))
                region:Show()
            end
            row._treasureData = tData

            local doneWord, notDoneWord = ProfStatusWord("STATUS_DONE"), ProfStatusWord("STATUS_NOT_STARTED")
            local function ConfigureTreasureButton(btn, index, questID, clickable)
                local done = IsQuestDoneForCharacter(charKey, prof, questID)
                local label = GetQuestDisplayName(questID)
                if label and label:match("^Quest%s+%d+") then
                    requestedTreasureData = true
                end
                btn.questID, btn.label = questID, label
                FillProfListRow(btn, index, label, done and doneWord or notDoneWord, done, t)
                btn:SetScript("OnEnter", ShowTreasureTooltip)
                btn:SetScript("OnLeave", function() GameTooltip:Hide() end)
                if clickable and TREASURE_WAYPOINT_BY_QUEST[questID] then
                    btn:SetScript("OnClick", function() SetTreasureWaypoint(questID, label) end)
                end
            end

            local uniqueRows, weeklyRows = 0, 0
            for idx, qid in ipairs(tData and tData.unique or {}) do
                if idx > 8 then break end
                ConfigureTreasureButton(row.treasureButtons[idx], idx, qid, true)
                uniqueRows = idx
            end
            if weeklySnapshotStatus == "current" then
                for idx, qid in ipairs(tData and tData.weekly or {}) do
                    if idx > 8 then break end
                    ConfigureTreasureButton(row.treasureButtons[8 + idx], idx, qid, false)
                    weeklyRows = idx
                end
            end
            local listRows = math.max(1, uniqueRows, weeklyRows)
            cardHeight = -PROF_LIST_TOP + 14 + listRows * PROF_LIST_ROW + 10
        end

        row:SetHeight(cardHeight)
        row:Show()
        yOffset = yOffset - (cardHeight + 12)
    end

    if showSecondary then
        profSecondary:ClearAllPoints()
        profSecondary:SetPoint("TOPLEFT", profContent, "TOPLEFT", 0, yOffset)
        profSecondary:SetBackdropColor(unpack(t.backgroundSolid))
        profSecondary.header:SetText(lv.ModernLabel(LT("LABEL_SECONDARY_PROFESSIONS", "Secondary Professions")))
        profSecondary.header:SetTextColor(unpack(t.textMuted))
        for idx, e in ipairs(profSecondary.entries) do
            local prof = secondaryData[idx]
            local shown = prof ~= nil
            e.badge:SetShown(shown)
            e.name:SetShown(shown)
            e.skill:SetShown(shown)
            e.tier:SetShown(shown and prof.tierName ~= nil)
            e.bar:SetShown(shown)
            if prof then
                SetCircularBadgeTexture(e.badge, prof.icon or 136243)
                SetCircularBadgeState(e.badge, false)
                e.name:SetText(L[prof.name] or prof.name or L["LABEL_UNKNOWN"])
                e.name:SetTextColor(unpack(t.textPrimary))
                -- Which expansion's skill this is, under the name; skill moves up without one.
                e.skill:ClearAllPoints()
                if prof.tierName then
                    e.tier:SetText(prof.tierName)
                    e.tier:SetTextColor(unpack(t.textSecondary or t.textMuted))
                    e.skill:SetPoint("TOPLEFT", e.tier, "BOTTOMLEFT", 0, -3)
                else
                    e.skill:SetPoint("TOPLEFT", e.name, "BOTTOMLEFT", 0, -4)
                end
                local maxSkill = tonumber(prof.maxSkillLevel) or 0
                e.skill:SetText(string.format("%d / %d", prof.skillLevel or 0, maxSkill))
                e.skill:SetTextColor(unpack(t.textMuted))
                SetProfBar(e.bar, maxSkill > 0 and (prof.skillLevel or 0) / maxSkill or 0, t)
            end
        end
        profSecondary:SetHeight(108)
        profSecondary:Show()
        yOffset = yOffset - (108 + 12)
    end

    profContent:SetHeight(math.max(profScroll:GetHeight(), math.abs(yOffset)))

    if currentProfTab == "treasures" and requestedTreasureData and not pendingTreasureRefresh then
        C_Timer.After(0.8, function()
            if currentProfChar == charKey and LVProfessionWindow:IsShown() and currentProfTab == "treasures" then
                lv.ShowProfessionWindow(charKey, true)
            end
        end)
    end

    LVProfessionWindow:Show()
end

-- Redraws the window if it is open.
function lv.RefreshProfessionWindow()
    if currentProfChar and LVProfessionWindow:IsShown() then lv.ShowProfessionWindow(currentProfChar, true) end
end

-- WoW Forever saves professions in Forever/Core.lua, with its own events.
if lv.IsForever then return end

-- 4. EVENTS - Update profession data periodically
local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("ADDON_LOADED")
eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
eventFrame:RegisterEvent("SKILL_LINES_CHANGED")
eventFrame:RegisterEvent("TRADE_SKILL_LIST_UPDATE")
eventFrame:RegisterEvent("TRADE_SKILL_SHOW")
eventFrame:RegisterEvent("TRADE_SKILL_CLOSE")
eventFrame:RegisterEvent("CURRENCY_DISPLAY_UPDATE")
eventFrame:RegisterEvent("QUEST_LOG_UPDATE")
eventFrame:RegisterEvent("QUEST_TURNED_IN")
eventFrame:RegisterEvent("TRAIT_TREE_CURRENCY_INFO_UPDATED")
eventFrame:RegisterEvent("TRAIT_CONFIG_UPDATED")
eventFrame:RegisterEvent("PLAYER_LOGOUT")

local professionScanGeneration = 0
local function QueueProfessionScan(delay, refreshOpenWindow)
    professionScanGeneration = professionScanGeneration + 1
    local generation = professionScanGeneration
    C_Timer.After(delay or 0.25, function()
        if generation ~= professionScanGeneration then return end
        lv.ScanProfessionDetails()
        if refreshOpenWindow and currentProfChar == lv.PLAYER_KEY and LVProfessionWindow:IsShown() then
            lv.ShowProfessionWindow(currentProfChar, true)
        end
    end)
end

-- Retry scan with increasing delays if initial scan fails
local function ScanWithRetry()
    lv.ScanProfessionDetails()

    -- Check if we got data, if not retry after delays
    local name = lv.PLAYER_KEY or (UnitName("player") .. "-" .. GetRealmName())
    local db = LiteVaultDB and LiteVaultDB[name]
    if db and (not db.professionDetails or #db.professionDetails == 0) then
        -- Retry at 5 seconds
        C_Timer.After(3, function()
            lv.ScanProfessionDetails()
            -- Check again and retry at 10 seconds if still empty
            local db2 = LiteVaultDB and LiteVaultDB[name]
            if db2 and (not db2.professionDetails or #db2.professionDetails == 0) then
                C_Timer.After(5, lv.ScanProfessionDetails)
            end
        end)
    end
end

eventFrame:SetScript("OnEvent", function(self, event, arg1)
    if event == "ADDON_LOADED" and arg1 == addonName then
        lv.LoadCachedSkillLines()
        C_Timer.After(2, ScanWithRetry)
    elseif event == "PLAYER_ENTERING_WORLD" then
        C_Timer.After(2, ScanWithRetry)
    elseif event == "TRADE_SKILL_SHOW" then
        -- Capture the child profession info when profession window opens
        C_Timer.After(0.1, function()
            lv.CaptureChildProfessionInfo()
            QueueProfessionScan(0, true)
        end)
    elseif event == "SKILL_LINES_CHANGED" or event == "TRADE_SKILL_LIST_UPDATE" or event == "TRADE_SKILL_CLOSE" then
        QueueProfessionScan(0.2, true)
    elseif event == "CURRENCY_DISPLAY_UPDATE" or event == "QUEST_LOG_UPDATE" or event == "QUEST_TURNED_IN"
        or event == "TRAIT_TREE_CURRENCY_INFO_UPDATED" or event == "TRAIT_CONFIG_UPDATED" then
        QueueProfessionScan(0.35, true)
    elseif event == "PLAYER_LOGOUT" then
        -- Ensure data is captured before logout
        lv.ScanProfessionDetails()
    end
end)


