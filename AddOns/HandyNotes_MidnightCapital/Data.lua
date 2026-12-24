local addonName, ns = ...
local L = ns.L

-- Official Midnight Silvermoon City uiMapID
ns.mapID = 2393

-- Coordinates are multiplied by 10000 to form the index (e.g., 50.2, 66.2 => 50206620)
ns.nodes = {
    -- ==========================================
    -- SERVICES & AMENITIES
    -- ==========================================
    [50206620] = { title = L.NODE_BANK_TITLE, category = "services", icon = "banker", desc = L.NODE_BANK_DESC, npc = L.NPC_VAULT_KEEPER },
    [50307490] = { title = L.NODE_BAZAAR_TITLE, category = "services", icon = "auctioneer", desc = L.NODE_BAZAAR_DESC, npc = L.NPC_AUCTIONEER },
    [55107030] = { title = L.NODE_MAIN_INN_TITLE, category = "services", icon = "innkeeper", desc = L.NODE_MAIN_INN_DESC, npc = L.NPC_INNKEEPER },
    [48306170] = { title = L.NODE_GEAR_UPGRADES_TITLE, category = "services", icon = "upgrade_gear", desc = L.NODE_GEAR_UPGRADES_DESC, npc = L.NPC_VASKARN_CUZOLTH },
    [40206480] = { title = L.NODE_CATALYST_TITLE, category = "services", icon = "catalyst", desc = L.NODE_CATALYST_DESC, npc = L.NPC_CATALYST },
    [51804840] = { title = L.NODE_BLACK_MARKET_TITLE, category = "services", icon = "auctioneer", desc = L.NODE_BLACK_MARKET_DESC, npc = L.NPC_MADAM_GOYA },
    [52405820] = { title = L.NODE_TRANSMOG_TITLE, category = "services", icon = "transmogrifier", desc = L.NODE_TRANSMOG_DESC, npc = L.NPC_WARPWEAVER },
    [42207850] = { title = L.NODE_BARBER_TITLE, category = "services", icon = "barber", desc = L.NODE_BARBER_DESC, npc = L.NPC_TRIM_AND_DYE_EXPERT },
    [66916209] = { title = L.NODE_SILVERMOON_INN_TITLE, category = "services", icon = "innkeeper", desc = L.NODE_SILVERMOON_INN_DESC, faction = "Horde" },
    [72046487] = { title = L.NODE_SILVERMOON_BANK_TITLE, category = "services", icon = "banker", desc = L.NODE_SILVERMOON_BANK_DESC, faction = "Horde" },
    [67647074] = { title = L.NODE_SILVERMOON_AUCTION_HOUSE_TITLE, category = "services", icon = "auctioneer", desc = L.NODE_SILVERMOON_AUCTION_HOUSE_DESC, faction = "Horde" },
    [70068327] = { title = L.NODE_SILVERMOON_CATALYST_TITLE, category = "services", icon = "catalyst", desc = L.NODE_SILVERMOON_CATALYST_DESC, faction = "Horde" },

    -- ==========================================
    -- TRAVEL & PORTALS
    -- ==========================================
    [42305830] = { title = L.NODE_TIMEWAYS_TITLE, category = "portals", icon = "portal", desc = L.NODE_TIMEWAYS_DESC, npc = L.NPC_LINDORMI },

    -- ==========================================
    -- MIDNIGHT ACTIVITIES & COMBAT
    -- ==========================================
    [52107770] = { title = L.NODE_DELVERS_TITLE, category = "activities", icon = "delves", desc = L.NODE_DELVERS_DESC, npc = L.NPC_VALEERA_ASTRANDIS },
    [36308110] = { title = L.NODE_PVP_TITLE, category = "activities", icon = "battlemaster", desc = L.NODE_PVP_DESC, npc = L.NPC_GLADIATOR_VENDORS },
    [36208450] = { title = L.NODE_TRAINING_DUMMIES_TITLE, category = "activities", icon = "training_dummy", desc = L.NODE_TRAINING_DUMMIES_DESC, npc = L.NPC_TARGET_DUMMIES },
    
    -- ==========================================
    -- PROFESSIONS
    -- ==========================================
    [45705220] = { title = L.NODE_PROFESSIONS_AREA_TITLE, category = "professions", icon = "profession", desc = L.NODE_PROFESSIONS_AREA_DESC },
    [45205560] = { title = L.NODE_CRAFTING_ORDERS_TITLE, category = "professions", icon = "crafting_orders", desc = L.NODE_CRAFTING_ORDERS_DESC, npc = L.NPC_CONSORTIUM_CLERK },
    [44706020] = { title = L.NODE_FISHING_TITLE, category = "professions", icon = "fishing", desc = L.NODE_FISHING_DESC, npc = L.NPC_FISHING_MASTER },
    [56306970] = { title = L.NODE_COOKING_TITLE, category = "professions", icon = "cook", desc = L.NODE_COOKING_DESC, npc = L.NPC_SYLANN },

    -- Primary profession trainers in the Bazaar. skillLine is the base profession,
    -- used by the "only my professions" option.
    [46985207] = { title = L.NODE_ALCHEMY_TRAINER_TITLE, category = "professions", icon = "alchemy", npc = L.NPC_ALCHEMY_TRAINER, skillLine = 171 },
    [43745186] = { title = L.NODE_BLACKSMITHING_TRAINER_TITLE, category = "professions", icon = "blacksmithing", npc = L.NPC_BLACKSMITHING_TRAINER, skillLine = 164 },
    [47915390] = { title = L.NODE_ENCHANTING_TRAINER_TITLE, category = "professions", icon = "enchanting", npc = L.NPC_ENCHANTING_TRAINER, skillLine = 333 },
    [43615406] = { title = L.NODE_ENGINEERING_TRAINER_TITLE, category = "professions", icon = "engineering", npc = L.NPC_ENGINEERING_TRAINER, skillLine = 202 },
    [48205152] = { title = L.NODE_HERBALISM_TRAINER_TITLE, category = "professions", icon = "herbalism", npc = L.NPC_HERBALISM_TRAINER, skillLine = 182 },
    [46815173] = { title = L.NODE_INSCRIPTION_TRAINER_TITLE, category = "professions", icon = "inscription", npc = L.NPC_INSCRIPTION_TRAINER, skillLine = 773 },
    [48135500] = { title = L.NODE_JEWELCRAFTING_TRAINER_TITLE, category = "professions", icon = "jewelcrafting", npc = L.NPC_JEWELCRAFTING_TRAINER, skillLine = 755 },
    [43215579] = { title = L.NODE_LEATHERWORKING_TRAINER_TITLE, category = "professions", icon = "leatherworking", npc = L.NPC_LEATHERWORKING_TRAINER, skillLine = 165 },
    [42685284] = { title = L.NODE_MINING_TRAINER_TITLE, category = "professions", icon = "mining", npc = L.NPC_MINING_TRAINER, skillLine = 186 },
    [43275559] = { title = L.NODE_SKINNING_TRAINER_TITLE, category = "professions", icon = "skinning", npc = L.NPC_SKINNING_TRAINER, skillLine = 393 },
    [48145408] = { title = L.NODE_TAILORING_TRAINER_TITLE, category = "professions", icon = "tailoring", npc = L.NPC_TAILORING_TRAINER, skillLine = 197 },
}

return ns
