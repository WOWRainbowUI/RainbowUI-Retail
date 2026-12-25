local addonName, lv = ...
local CreateFrame = lv.CreateFrame or CreateFrame -- flat Modern backdrops (Theme.lua)
local L = lv.L
-- On WoW Forever this tab shows its Legacy system (Forever/Legacy.lua), whose perk trees
-- and rewards are tables where Retail has achievement IDs.
local GetAchievementInfo = lv.GetLegacyEntryInfo or GetAchievementInfo

local function GetLocaleText(key, fallback)
    local value = L and L[key]
    if value and value ~= "" and value ~= key then
        return value
    end

    local enUS = lv.LocaleData and lv.LocaleData["enUS"]
    local baseValue = enUS and enUS[key]
    if baseValue and baseValue ~= "" then
        return baseValue
    end

    return fallback or key
end

function lv.LocalizeDisplayText(text, fallback)
    if type(text) ~= "string" or text == "" then
        return fallback or text or ""
    end

    local translated = GetLocaleText(text, nil)
    if translated and translated ~= "" and translated ~= text then
        return translated
    end

    return text
end

function lv.GetLocalizedItemNameByID(itemID, fallback)
    local itemName = C_Item and C_Item.GetItemNameByID and C_Item.GetItemNameByID(itemID)
    if itemName and itemName ~= "" then
        return lv.LocalizeDisplayText(itemName, itemName)
    end

    return fallback or "Item"
end

local TREASURE_ACHIEVEMENT_REWARDS = {
    [61960] = { type = "item", itemID = 269028, label = "Pet: Sootpaw" },
    [62126] = { type = "item", itemID = 264695, label = "Toy: Interdimensional Parcel Signal" },
    [61263] = { type = "mount", name = "Vivacious Chloroceros", label = "Mount: Vivacious Chloroceros" },
    [62125] = { type = "item", itemID = 268717, label = "Toy: Pango Plating" },
    [63359] = { type = "mount", name = "Auriferous Venomfang", itemID = 275656, label = "Mount: Auriferous Venomfang" },
}
local TREASURES_OF_MIDNIGHT = {
    {
        id = 61960,
        name = "Treasures of Eversong Woods",
        treasures = {
            {
                mapID = 2393,
                x = 24.28,
                y = 69.50,
                name = "Rookery Cache",
                reward = { type = "item", itemID = 267838, label = "Pet: Sunwing Hatchling" },
                steps = {
                    { x = 24.28, y = 69.50, text = "1 Rookery Cache" },
                    { x = 24.28, y = 69.50, text = "2 Buy Tasty Meat from Farstrider Aerieminder" },
                    { x = 24.28, y = 69.50, text = "3 Feed Mischievous Chick for Rookery Cache Key" },
                    { x = 24.28, y = 69.50, text = "4 Loot Rookery Cache" },
                },
            },
            {
                mapID = 2395,
                x = 38.85,
                y = 76.08,
                name = "Triple-Locked Safebox",
                reward = { type = "item", itemID = 243106, label = "Housing Decor: Gemmed Eversong Lantern" },
                steps = {
                    { x = 38.85, y = 76.08, text = "1 Triple-Locked Safebox" },
                    { x = 38.85, y = 76.08, text = "2 Burning Torch - use it so the keys become visible" },
                    { x = 37.64, y = 74.84, text = "3 Key 1" },
                    { x = 38.48, y = 73.43, text = "4 Key 2" },
                    { x = 40.23, y = 75.81, text = "5 Key 3" },
                    { x = 38.85, y = 76.08, text = "6 Loot Triple-Locked Safebox" },
                },
            },
            {
                mapID = 2395,
                x = 40.95,
                y = 19.49,
                name = "Gift of the Phoenix",
                reward = { type = "item", itemID = 263211, label = "Housing Decor: Gilded Eversong Cup" },
                steps = {
                    { x = 40.95, y = 19.49, text = "1 Sunstrider Vessel" },
                    { x = 40.95, y = 19.49, text = "2 Collect 5 Phoenix Cinders from hatchling circles" },
                    { x = 40.95, y = 19.49, text = "3 Return Vessel" },
                    { x = 40.95, y = 19.49, text = "4 Loot Gift of the Phoenix" },
                },
            },
            { mapID = 2395, x = 43.27, y = 69.51, name = "Forgotten Ink and Quill", reward = { type = "item", itemID = 262616, label = "Housing Decor: Lively Songwriter's Quill" } },
            { mapID = 2395, x = 44.61, y = 45.59, name = "Gilded Armillary Sphere", reward = { type = "item", itemID = 265828, label = "Item: Gilded Armillary Sphere" } },
            { mapID = 2395, x = 52.32, y = 45.41, name = "Antique Nobleman's Signet Ring", reward = { type = "item", itemID = 265814, label = "Item: Noble's Signet Ring" } },
            { mapID = 2395, x = 60.67, y = 67.29, name = "Farstrider's Lost Quiver", reward = { type = "item", itemID = 265816, label = "Item: Lost Quiver" } },
            {
                mapID = 2395,
                x = 40.48,
                y = 60.84,
                name = "Stone Vat",
                reward = { type = "item", itemID = 251912, label = "Housing Decor: Goldenmist Grapes" },
                steps = {
                    { x = 40.48, y = 60.84, text = "1 Stone Vat" },
                    { x = 40.48, y = 60.84, text = "2 Collect 10 Ripe Grapes from nearby platforms" },
                    { x = 40.48, y = 60.84, text = "3 Deposit grapes into the vat" },
                    { x = 40.48, y = 60.84, text = "4 Jump in the vat" },
                    { x = 40.48, y = 60.84, text = "5 Buy Packet of Instant Yeast from Sheri" },
                    { x = 40.48, y = 60.84, text = "6 Use the vat again" },
                    { x = 40.48, y = 60.84, text = "7 Loot Stone Vat" },
                },
            },
            {
                mapID = 2395,
                x = 48.74,
                y = 75.45,
                name = "Burbling Paint Pot",
                reward = { type = "item", itemID = 246314, label = "Pet: Dali" },
                steps = {
                    { x = 48.74, y = 75.45, text = "1 Click Pot" },
                    { x = 48.74, y = 75.45, text = "2 Jump in water" },
                    { x = 48.74, y = 75.45, text = "3 Loot pet" },
                },
            },
        },
    },
    {
        id = 62126,
        name = "Treasures of Voidstorm",
        treasures = {
            {
                mapID = 2405,
                x = 48.90,
                y = 78.31,
                name = "Final Clutch of Predaxas",
                reward = { type = "item", itemID = 257446, label = "Mount: Reins of the Insatiable Shredclaw" },
                steps = {
                    { x = 48.89, y = 78.29, text = "1 Cave Entrance" },
                    { x = 48.90, y = 78.31, text = "2 Final Clutch of Predaxas - work through the electrified egg maze and loot it at the back" },
                },
            },
            {
                mapID = 2405,
                x = 25.78,
                y = 67.28,
                name = "Void-Shielded Tomb",
                reward = { type = "item", itemID = 246951, label = "Item x20: Stormarion Core" },
                steps = {
                    { x = 25.78, y = 67.27, text = "1 Void-Shielded Tomb - drink the Potion of Dissociation on the table next to it" },
                    { x = 25.90, y = 68.60, text = "2 Key of Fused Darkness" },
                    { x = 25.78, y = 67.27, text = "3 Loot Void-Shielded Tomb" },
                },
            },
            {
                mapID = 2405,
                x = 64.50,
                y = 75.49,
                name = "Bloody Sack",
                reward = { type = "item", itemID = 267139, label = "Toy: Hungry Black Hole" },
                steps = {
                    { x = 64.49, y = 75.49, text = "1 Forgotten Oubliette" },
                    { x = 64.49, y = 75.49, text = "2 Feed 4 nearby meat pieces" },
                    { x = 64.49, y = 75.49, text = "3 Bloody Sack" },
                },
            },
            {
                mapID = 2405,
                x = 54.10,
                y = 43.92,
                name = "Malignant Chest",
                reward = { type = "item", itemID = 264482, label = "Housing Decor: Void Elf Torch" },
                steps = {
                    { x = 53.21, y = 44.23, text = "1 Cave Entrance" },
                    { x = 54.10, y = 43.92, text = "2 Malignant Chest - activate the four Malignant Nodes inside until it spawns" },
                },
            },
            {
                mapID = 2444,
                x = 53.20,
                y = 32.23,
                name = "Stellar Stash",
                reward = { type = "item", itemID = 262467, label = "Housing Decor: Void Elf Round Table" },
                steps = {
                    { x = 52.26, y = 31.08, text = "1 Area Entrance" },
                    { x = 53.20, y = 32.23, text = "2 Stellar Stash - use one of the arena gateways to get inside" },
                    { x = 53.20, y = 32.23, text = "3 Pull 3 objects from the stash" },
                    { x = 53.20, y = 32.23, text = "4 Loot Stellar Stash" },
                },
            },
            {
                mapID = 2405,
                x = 47.99,
                y = 78.45,
                name = "Forgotten Researcher's Cache",
                reward = { type = "item", itemID = 250319, label = "Toy: Researcher's Shadowgraft" },
                steps = {
                    { x = 47.90, y = 78.62, text = "1 Cave Entrance" },
                    { x = 47.99, y = 78.45, text = "2 Forgotten Researcher's Cache - jump up the rocks to the small platform and loot it" },
                },
            },
            { mapID = 2444, x = 49.05, y = 20.12, name = "Scout's Pack", reward = { type = "item", itemID = 266101, label = "Cosmetic: Unused Initiate's Bulwark" } },
            { mapID = 2405, x = 55.40, y = 75.40, name = "Embedded Spear", reward = { type = "item", itemID = 266075, label = "Cosmetic: Harpoon of Extirpation" } },
            { mapID = 2405, x = 31.46, y = 44.49, name = "Quivering Egg", reward = { type = "item", itemID = 266076, label = "Pet: Nether Siphoner" } },
            {
                mapID = 2405,
                x = 28.34,
                y = 72.85,
                name = "Exaliburn",
                reward = { type = "item", itemID = 266099, label = "Cosmetic: Extinguished Exaliburn" },
                steps = {
                    { x = 28.34, y = 72.85, text = "1 Exaliburn" },
                    { x = 28.34, y = 72.85, text = "2 Potion of Unquestionable Strength" },
                    { x = 28.34, y = 72.85, text = "3 Pull Exaliburn" },
                },
            },
            {
                mapID = 2405,
                x = 35.73,
                y = 41.40,
                name = "Discarded Energy Pike",
                reward = { type = "item", itemID = 266100, label = "Cosmetic: Barbed Riftwalker Dirk" },
                steps = {
                    { x = 35.73, y = 41.40, text = "1 Discarded Energy Pike" },
                    { x = 35.73, y = 41.40, text = "2 Defeat nearby mobs" },
                    { x = 35.73, y = 41.40, text = "3 Loot Discarded Energy Pike" },
                },
            },
            { mapID = 2405, x = 43.02, y = 81.92, name = "Faindel's Quiver", reward = { type = "item", itemID = 266098, label = "Cosmetic: Faindel's Longbow" } },
            { mapID = 2405, x = 38.06, y = 68.76, name = "Half-Digested Viscera", reward = { type = "item", itemID = 264303, label = "Pet: Willie" } },
        },
    },
    {
        id = 62125,
        name = "Treasures of Zul'Aman",
        treasures = {
            {
                mapID = 2437,
                x = 21.86,
                y = 77.37,
                name = "Sealed Twilight Blade Bounty",
                reward = { type = "item", itemID = 265362, label = "Appearances: Arsenal: Twilight Blade" },
                steps = {
                    { x = 24.06, y = 75.71, text = "1 Sealing Orb #1 - complete the orb puzzle by untangling the void tethers" },
                    { x = 26.09, y = 74.07, text = "2 Sealing Orb #2 - complete the orb puzzle by untangling the void tethers" },
                    { x = 26.09, y = 80.69, text = "3 Sealing Orb #3 - complete the orb puzzle by untangling the void tethers" },
                    { x = 23.99, y = 78.90, text = "4 Sealing Orb #4 - complete the orb puzzle by untangling the void tethers" },
                    { x = 21.81, y = 77.38, text = "5 Sealed Twilight Blade Bounty - after all 4 puzzles are done, loot it" },
                },
            },
            { mapID = 2437, x = 42.02, y = 47.79, name = "Burrow Bounty", reward = { type = "item", itemID = 254749, label = "Item: Phial of Burrow Balm" } },
            {
                mapID = 2437,
                x = 40.45,
                y = 35.95,
                name = "Secret Formula",
                rewards = {
                    { type = "item", itemID = 256326, label = "Item: Fetid Dartfrog Idol" },
                    { type = "item", itemID = 257149, label = "Item: Old Tome" },
                },
            },
            {
                mapID = 2437,
                x = 46.92,
                y = 82.25,
                name = "Honored Warrior's Cache",
                reward = { type = "item", itemID = 257223, label = "Mount: Ancestral War Bear" },
                steps = {
                    { x = 47.03, y = 82.36, text = "1 Cave Entrance" },
                    { x = 46.80, y = 82.00, text = "2 Honored Warrior's Cache - interact with the chest first so the urns appear" },
                    { x = 32.68, y = 83.51, text = "3 Nalorakk's Chosen - interact with urn, defeat the mob, collect the token" },
                    { x = 34.53, y = 33.50, text = "4 Halazzi's Chosen - interact with urn, defeat the mob, collect the token" },
                    { x = 54.76, y = 22.38, text = "5 Jan'alai's Chosen - interact with urn, defeat the mob, collect the token" },
                    { x = 51.58, y = 84.90, text = "6 Akil'zon's Chosen - interact with urn, defeat the mob, collect the token" },
                    { x = 46.93, y = 81.97, text = "7 Honored Warrior's Cache - after collecting all 4 tokens, loot it" },
                },
            },
            { mapID = 2437, x = 21.12, y = 67.09, name = "Bait and Tackle", reward = { type = "item", itemID = 255157, label = "Item: Abyss Angler's Fish Log" } },
            {
                mapID = 2437,
                x = 52.33,
                y = 65.94,
                name = "Mrruk's Mangy Trove",
                reward = { type = "item", itemID = 255428, label = "Item: Tolpani's Medicine Satchel" },
                steps = {
                    { x = 52.34, y = 65.50, text = "1 Mrruk the Musclefin - defeat him near Amani'zar Village" },
                    { x = 52.34, y = 65.50, text = "2 Mrruk's Mangy Trove - loot it at the same spot" },
                },
            },
            { mapID = 2437, x = 42.62, y = 52.45, name = "Abandoned Nest", reward = { type = "item", itemID = 255008, label = "Pet: Weathered Eagle Egg (hatches into Scruffbeak)" } },
        },
    },
    {
        id = 61263,
        name = "Treasures of Harandar",
        note = "NOTE_HARANDAR_TREASURE_REQUIREMENTS",
        treasures = {
            { mapID = 2413, x = 71.69, y = 31.04, name = "Failed Shroom Jumper's Satchel", reward = { type = "item", itemID = 258963, label = "Toy: Shroom Jumper's Parachute" } },
            { mapID = 2413, x = 47.00, y = 50.33, name = "Burning Branch of the World Tree", reward = { type = "item", itemID = 258900, label = "Item: Charred World Tree Branch" } },
            { mapID = 2413, x = 73.63, y = 65.29, name = "Sporelord's Fight Prize", reward = { type = "item", itemID = 263289, label = "Cosmetic: Sporelord's Authority" } },
            { mapID = 2413, x = 62.92, y = 51.17, name = "Reliquary's Lost Paintbrush", reward = { type = "item", itemID = 263287, label = "Cosmetic: Reliquary-Keeper's Lost Shortbow" } },
            { mapID = 2413, x = 55.69, y = 39.43, name = "Kemet's Simmering Cauldron", reward = { type = "item", itemID = 258903, label = "Pet: Percival" } },
            {
                mapID = 2413,
                x = 51.20,
                y = 52.90,
                name = "Gift of the Cycle",
                reward = { type = "item", itemID = 259084 },
                steps = {
                    { x = 51.13, y = 47.57, text = "1 Altar of Innocence - on top of mountain, meditate to talk to Spirit" },
                    { x = 51.12, y = 50.55, text = "2 A Tattered Ball - return it to Altar of Innocence" },
                    { x = 47.19, y = 53.12, text = "3 Altar of Vigor - on top of mountain, meditate to talk to Spirit" },
                    { x = 45.11, y = 54.12, text = "4 A Lost Hunting Knife - return it to Altar of Vigor" },
                    { x = 51.14, y = 58.50, text = "5 Altar of Wisdom - on top of mountain, meditate to talk to Spirit" },
                    { x = 51.39, y = 56.00, text = "6 A Rolled-Up Pillow - return it to Altar of Wisdom" },
                    { x = 47.24, y = 50.77, text = "7 Gift of the Cycle - in big den with portal in the lake" },
                },
            },
            {
                mapID = 2413,
                x = 27.51,
                y = 67.97,
                name = "Impenetrably Sealed Gourd",
                reward = { type = "item", itemID = 260730, label = "Pet: Perturbed Sporebat" },
                steps = {
                    { x = 27.49, y = 68.02, text = "1 Cave Entrance" },
                    { x = 27.08, y = 67.75, text = "2 Mysterious Red Fluid - inside cave" },
                    { x = 26.69, y = 68.01, text = "3 Mysterious Purple Fluid - inside cave" },
                    { mapID = 2412, x = 26.57, y = 67.94, text = "4 Durable Vase - upper level, mix into Fizzing Fluid" },
                    { x = 26.74, y = 67.65, text = "5 Impenetrably Sealed Gourd - upper level, use Fizzing Fluid then loot" },
                },
            },
            {
                mapID = 2413,
                x = 46.60,
                y = 67.80,
                name = "Sporespawned Cache",
                reward = { type = "mount", name = "Untainted Grove Crawler" },
                steps = {
                    { x = 41.33, y = 67.99, text = "1 Fungal Mallet - small, tucked into rocky alcove near orange door, interact to gain 5-minute buff" },
                    { x = 46.66, y = 67.81, text = "2 Mycelium Gong - ring before buff expires" },
                    { x = 46.66, y = 67.81, text = "3 Sporespawned Cache - spawns beside gong" },
                },
            },
            {
                mapID = 2413,
                x = 40.61,
                y = 27.99,
                name = "Peculiar Cauldron",
                reward = { type = "item", itemID = 252017, label = "Mount: Ruddy Sporeglider" },
                steps = {
                    { x = 40.66, y = 28.05, text = "1 Peculiar Cauldron - under the bridge east of Har'mara" },
                    { x = 40.66, y = 28.05, text = "2 Farm Flame-Hardened Sap of Teldrassil in the nearby river" },
                    { x = 40.66, y = 28.05, text = "3 Return and loot Peculiar Cauldron after 150 Crystalized Resin Fragment" },
                },
            },
        },
    },
}

local COILED_ISLE_TREASURES = {
    id = 63359,
    name = "Treasures of the Coiled Isle",
    minInterface = 120100,
    treasures = {
        {
            mapID = 2512, x = 71.82, y = 66.66, name = "Amani Privateer's Cache",
            steps = {
                { mapID = 2512, x = 73.40, y = 66.10, text = "1 Grisly Cod Pool - fish up a Grisly Morsel" },
                { mapID = 2512, x = 72.50, y = 67.20, text = "2 Hungry Dolphin - feed it the morsel and remain underwater" },
                { mapID = 2512, x = 73.10, y = 67.00, text = "3 Waterlogged Crate - follow the dolphin and loot one key half" },
                { mapID = 2512, x = 72.40, y = 68.40, text = "4 Broken Urn - loot the other key half" },
                { mapID = 2512, x = 71.82, y = 66.66, text = "5 Combine the key pieces and open Amani Privateer's Cache" },
            },
        },
        {
            mapID = 2512, x = 65.41, y = 5.58, name = "Sunken Diver's Chest",
            steps = {
                { mapID = 2512, x = 65.41, y = 5.58, text = "1 Sunken Diver's Chest" },
                { mapID = 2512, x = 65.41, y = 5.58, text = "2 Obtain 3 Diver's Key Fragments from nearby Glittering Grouper Brinetail" },
                { mapID = 2512, x = 65.41, y = 5.58, text = "3 Combine the fragments into Diver's Key" },
                { mapID = 2512, x = 65.41, y = 5.58, text = "4 Return to Sunken Diver's Chest and loot it" },
            },
        },
        {
            mapID = 2512, x = 43.56, y = 67.51, name = "Profane Ritual Spoils",
            steps = {
                { mapID = 2512, x = 43.56, y = 67.51, text = "1 Profane Ritual Table" },
                { mapID = 2512, x = 43.56, y = 67.51, text = "2 Click Top Right" },
                { mapID = 2512, x = 43.56, y = 67.51, text = "3 Click Top Left" },
                { mapID = 2512, x = 43.56, y = 67.51, text = "4 Click Bottom Right" },
                { mapID = 2512, x = 43.56, y = 67.51, text = "5 Click Bottom Left" },
                { mapID = 2512, x = 43.56, y = 67.51, text = "6 Loot Profane Ritual Spoils" },
            },
        },
        { mapID = 2512, x = 31.38, y = 83.60, name = "Possessed Vase" },
        { mapID = 2512, x = 55.20, y = 37.96, name = "Tarnished Amani Glaive" },
        {
            mapID = 2512, x = 68.05, y = 65.89, name = "Lost Spirit",
            steps = {
                { mapID = 2512, x = 70.25, y = 64.45, text = "1 Forgotten Trinket" },
                { mapID = 2512, x = 68.05, y = 65.89, text = "2 Lost Spirit - return with the trinket and use the new dialogue option" },
                { mapID = 2512, x = 68.05, y = 65.89, text = "3 Loot the treasure left by the spirit" },
            },
        },
        { mapID = 2512, x = 46.86, y = 29.62, name = "Damaged Loa Trinket" },
        { mapID = 2512, x = 66.92, y = 28.05, name = "Ornate Bottle" },
        { mapID = 2512, x = 49.33, y = 31.96, name = "Waterlogged Basket" },
        { mapID = 2512, x = 73.35, y = 56.67, name = "Crumbling Urn" },
        {
            mapID = 2512, x = 58.14, y = 45.76, name = "Vul'zahn's Smuggled Treasure",
            steps = {
                { mapID = 2512, x = 58.14, y = 45.76, text = "1 Vul'zahn - ask about the treasure" },
                { mapID = 2512, x = 57.97, y = 48.75, text = "2 Witherbark Cook - ask for food" },
                { mapID = 2512, x = 57.25, y = 48.49, text = "3 Apothecary Dezi - obtain the headache medicine" },
                { mapID = 2512, x = 57.97, y = 48.75, text = "4 Witherbark Cook - give the medicine and obtain Snuffling Boar Stew" },
                { mapID = 2512, x = 58.14, y = 45.76, text = "5 Vul'zahn - give him the stew and receive the treasure key" },
                { mapID = 2512, x = 58.14, y = 45.76, text = "6 Loot Vul'zahn's Smuggled Treasure" },
            },
        },
        { mapID = 2512, x = 45.90, y = 66.20, name = "Fangbound Sack" },
        {
            mapID = 2512, x = 67.21, y = 48.38, name = "Grave of Someone Forgotten",
            steps = {
                { mapID = 2512, x = 67.21, y = 48.38, text = "1 Grave of Someone Forgotten - interact with the grave or nearby spirit" },
                { mapID = 2512, x = 70.40, y = 58.40, text = "2 Spirit of Zan'ja" },
                { mapID = 2512, x = 66.40, y = 57.20, text = "3 Spirit of Ru'ko" },
                { mapID = 2512, x = 69.10, y = 52.70, text = "4 Spirit of Zuzan" },
                { mapID = 2512, x = 67.21, y = 48.38, text = "5 Return to the Grave" },
            },
        },
        {
            mapID = 2512, x = 70.61, y = 76.70, name = "Brine-Crusted Chest",
            steps = {
                { mapID = 2512, x = 71.90, y = 82.80, text = "1 Search Bubbling Clams for a Luminescent Pearl" },
                { mapID = 2512, x = 70.60, y = 77.10, text = "2 Nacretta - place the pearl for her" },
                { mapID = 2512, x = 70.60, y = 77.10, text = "3 Pick up the Dropped Key" },
                { mapID = 2512, x = 70.61, y = 76.70, text = "4 Open the Brine-Crusted Chest" },
            },
        },
        { mapID = 2512, x = 75.38, y = 68.37, name = "Malfunctioning Staff" },
        { mapID = 2512, x = 60.41, y = 59.49, name = "Jaktu's Cursed Blade" },
        { mapID = 2512, x = 58.14, y = 43.62, name = "Cracked Skull" },
        { mapID = 2512, x = 64.71, y = 36.65, name = "Venomjade Necklace" },
        { mapID = 2512, x = 53.15, y = 43.14, name = "Stinking Vessel" },
        { mapID = 2512, x = 29.53, y = 67.08, name = "Smoldering Incense" },
        { mapID = 2512, x = 64.92, y = 79.00, name = "Forgotten Mask", note = "NOTE_FORGOTTEN_MASK_LOCATION" },
        { mapID = 2512, x = 44.01, y = 26.60, name = "Zul'jan's Stash" },
    },
}

if lv.GetClientInterfaceVersion() >= COILED_ISLE_TREASURES.minInterface then
    table.insert(TREASURES_OF_MIDNIGHT, COILED_ISLE_TREASURES)
end
local MIDNIGHT_DELVER_CRITERIA = {
    { id = 61741, name = "Delve Loremaster: Midnight" },
    { id = 61723, name = "Curio Fanatic: Midnight" },
    { id = 61901, name = "Midnight: Leave No Treasure Unfound" },
    {
        key = "seasonalNemesis",
        id = lv.GetActiveUpgradeSeasonKey() == "midnight_s2" and 63326 or 61797,
        name = lv.GetActiveUpgradeSeasonKey() == "midnight_s2" and "My Venomous Nemesis" or "My Shady Nemesis",
        variants = {
            { season="midnight_s1", id=61797, name="My Shady Nemesis" },
            { season="midnight_s2", id=63326, name="My Venomous Nemesis" },
        },
    },
}
-- Midnight: Leave No Treasure Unfound. Each Delve has its own "<Delve>
-- Discoveries" achievement for three Sturdy Chests inside it. Keyed by that
-- achievement; mapID is the inside-Delve map (wago.tools UiMap), coordinates
-- are from method.gg's Delve guides.
local DELVE_TREASURE_WAYPOINTS = {
    [61863] = { delve = "Atal'Aman", mapID = 2535, chests = { { 48.33, 50.44 }, { 53.15, 57.99 }, { 52.98, 65.38 } } },
    [61893] = { delve = "Parhelion Plaza", mapID = 2545, chests = { { 9.63, 50.36 }, { 40.91, 86.91 }, { 22.41, 61.01 } } },
    [61895] = { delve = "The Darkway", mapID = 2525, chests = { { 45.84, 45.55 }, { 52.99, 43.07 }, { 41.62, 48.25 } } },
    [61897] = { delve = "The Grudge Pit", mapID = 2510, chests = { { 67.33, 28.77 }, { 67.33, 59.30 }, { 70.00, 32.20 } } },
    [61899] = { delve = "Sunkiller Sanctum", mapID = 2528, chests = { { 49.79, 50.50 }, { 60.14, 40.75 }, { 38.16, 48.99 } } },
    [63170] = { delve = "Gnarldor Isle", mapID = 2635, chests = { { 61.36, 67.87 }, { 53.07, 41.08 }, { 28.05, 38.33 } } },
    [61892] = { delve = "The Shadow Enclave", mapID = 2502, chests = { { 54.58, 48.93 }, { 56.07, 36.07 }, { 54.62, 84.87 } } },
    [61894] = { delve = "Collegiate Calamity", mapID = 2547, chests = { { 30.96, 12.51 }, { 81.26, 32.11 }, { 29.53, 53.97 } } },
    [61896] = { delve = "Twilight Crypts", mapID = 2503, chests = { { 57.23, 85.52 }, { 46.96, 49.84 }, { 21.72, 36.21 } } },
    [61898] = { delve = "The Gulf of Memory", mapID = 2505, chests = { { 39.90, 26.65 }, { 55.24, 27.07 }, { 54.41, 25.09 } } },
    [61900] = { delve = "Shadowguard Point", mapID = 2506, chests = { { 41.79, 53.72 }, { 58.26, 41.56 }, { 58.67, 60.53 } } },
    [63171] = { delve = "The Ring of Glory", mapID = 2633, chests = { { 42.90, 23.11 }, { 48.09, 93.23 }, { 26.02, 73.18 } } },
}
lv.DELVE_TREASURE_WAYPOINTS = DELVE_TREASURE_WAYPOINTS
local MIDNIGHT_HIGHEST_PEAKS_CRITERIA = {
    { id = 62288, name = "Eversong Woods: The Highest Peaks" },
    { id = 62289, name = "Zul'Aman: The Highest Peaks" },
    { id = 62290, name = "Harandar: The Highest Peaks" },
    { id = 62291, name = "Voidstorm: The Highest Peaks" },
}
local MIDNIGHT_RARES_OF_MIDNIGHT = {
    { id = 61507, name = "A Bloody Song" },
    { id = 62122, name = "Tallest Tree in the Forest" },
    { id = 61264, name = "Leaf None Behind" },
    { id = 62130, name = "The Ultimate Predator" },
}
local COILED_ISLE_RARES_ACHIEVEMENT = { id = 63358, name = "Coiled to Strike", minInterface = 120100 }
local MIDNIGHT_RARES_REWARDS = {
    [61507] = { type = "item", itemID = 257367, label = "Housing Decor: Silvermoon Energy Focus" },
    [62122] = { type = "item", itemID = 264335, label = "Housing Decor: Colossal Amani Stone Visage" },
    [61264] = { type = "item", itemID = 264266, label = "Housing Decor: Lightbloom Moss Mound" },
    [62130] = { type = "item", itemID = 264493, label = "Housing Decor: Opened Domanaar Storage Crate" },
    [63358] = { type = "item", itemID = 263873, label = "Housing Decor: Amani Forge" },
}
local MIDNIGHT_RARES_SHARED_LOOT = {
    [61507] = {
        { itemID = 251788, label = "Gift of Light" },
        { itemID = 251791, label = "Holy Retributor's Order" },
        { itemID = 257147, label = "Cobalt Dragonhawk" },
        { itemID = 257156, label = "Cerulean Hawkstrider" },
    },
    [62122] = {
        { itemID = 251783, label = "Lost Idol of the Hash'ey" },
        { itemID = 251784, label = "Sylvan Wakrapuku" },
        { itemID = 265543, label = "Tempered Amani Spearhead" },
        { itemID = 265554, label = "Reinforced Amani Haft" },
        { itemID = 265560, label = "Toughened Amani Leather Wrap" },
        { itemID = 257152, label = "Amani Sharptalon" },
        { itemID = 257200, label = "Escaped Witherbark Pango" },
    },
    [61264] = {
        { itemID = 251782, label = "Withered Saptor's Paw" },
        { itemID = 255826, label = "Mysterious Skyshards" },
        { itemID = 246735, label = "Rootstalker Grimlynx" },
        { itemID = 252012, label = "Vibrant Petalwing" },
        { itemID = 264895, label = "Trials of the Florafaun Hunter", note = "Drops from: Ha'kalawe, Queen Lashtongue, Dracaena, Oro'ohna, Pterrock" },
    },
    [62130] = {
        { itemID = 246951, label = "Stormarion Core" },
        { itemID = 251786, label = "Ever-Collapsing Void Fissure" },
        { itemID = 264694, label = "Ultradon Cuirass" },
        { itemID = 264701, label = "Cosmic Bell" },
        { itemID = 257085, label = "Augmented Stormray" },
        { itemID = 260635, label = "Sanguine Harrower" },
    },
}

local EVER_PAINTING_ENTRIES = {
    { mapID = 2395, x = 50.78, y = 41.32, name = "Anar'alah Belore" },
    { mapID = 2395, x = 46.07, y = 64.36, name = "Babble and Brook" },
    { mapID = 2395, x = 42.63, y = 62.66, name = "Elrendar's Song" },
    { mapID = 2395, x = 55.11, y = 59.66, name = "Light Consuming" },
    { mapID = 2395, x = 41.80, y = 56.37, name = "Lost Lamppost" },
    { mapID = 2395, x = 39.00, y = 78.22, name = "Memories of Ghosts" },
    { mapID = 2395, x = 53.95, y = 75.63, name = "Sway of Red and Gold" },
}
local EVER_PAINTING_REWARD = {
    type = "item",
    itemID = 244656,
    label = "Housing Decor: Silvermoon Painter's Cushion",
}
local RUNESTONE_RUSH_ENTRIES = {
    { mapID = 2395, x = 47.36, y = 58.61, name = "Elrendar River Runestone", boss = "Sapmaw the Infestor" },
    { mapID = 2395, x = 38.36, y = 55.54, name = "Ath'ran Runestone", boss = "Commander Viskaj" },
    { mapID = 2395, x = 61.77, y = 61.77, name = "Dawnstar Spire Runestone", boss = "Hal'nok the Trampler" },
    { mapID = 2395, x = 41.13, y = 73.83, name = "Sanctum of the Moon Runestone", boss = "Commander Gravok" },
    { mapID = 2395, x = 40.48, y = 13.61, name = "Sunstrider Isle Runestone", boss = "Claw of the Void" },
}
lv.RUNESTONE_RUSH_ENTRIES = RUNESTONE_RUSH_ENTRIES
local RUNESTONE_RUSH_REWARD = nil
local THE_PARTY_MUST_GO_ON_ENTRIES = {
    { mapID = 2395, x = 42.40, y = 46.67, name = "Blood Knights" },
    { mapID = 2395, x = 42.62, y = 46.17, name = "Magisters" },
    { mapID = 2395, x = 42.87, y = 46.41, name = "Farstriders" },
    { mapID = 2395, x = 42.82, y = 45.63, name = "Shades of the Row" },
}
local THE_PARTY_MUST_GO_ON_REWARD = {
    type = "item",
    itemID = 251909,
    label = "Housing Decor: Eversong Feast Platter",
}
local EXPLORE_EVERSONG_WOODS_ENTRIES = {
    { mapID = 2395, x = 55.60, y = 81.42, name = "Amani Pass" },
    { mapID = 2395, x = 63.47, y = 29.19, name = "Brightwing Estate" },
    { mapID = 2395, x = 46.80, y = 45.36, name = "Fairbreeze Village" },
    { mapID = 2395, x = 40.49, y = 60.45, name = "Goldenmist Village" },
    { mapID = 2393, x = 45.66, y = 83.82, name = "Silvermoon City" },
    { mapID = 2395, x = 53.44, y = 61.17, name = "Suncrown Village" },
    { mapID = 2395, x = 42.16, y = 19.37, name = "Sunstrider Isle" },
    { mapID = 2395, x = 48.46, y = 65.65, name = "Tranquillien" },
    { mapID = 2395, x = 35.77, y = 79.64, name = "Windrunner Spire" },
}
local EXPLORE_EVERSONG_WOODS_REWARD = nil
local EXPLORE_VOIDSTORM_ENTRIES = {
    { mapID = 2405, x = 29.58, y = 53.58, name = "Nexus-Point Antius" },
    { mapID = 2405, x = 37.75, y = 47.07, name = "Shadowguard Point" },
    { mapID = 2405, x = 51.78, y = 70.03, name = "Howling Ridge" },
    { mapID = 2405, x = 39.82, y = 83.32, name = "Nexus-Point Mid'Ar" },
    { mapID = 2405, x = 55.74, y = 77.01, name = "Obscurion Citadel" },
    { mapID = 2444, x = 47.30, y = 72.08, name = "Slayer's Rise" },
    { mapID = 2405, x = 26.52, y = 67.09, name = "Stormarion Citadel" },
    { mapID = 2405, x = 35.87, y = 57.89, name = "The Ingress" },
    { mapID = 2405, x = 51.41, y = 56.06, name = "The Voidspire" },
    { mapID = 2405, x = 64.00, y = 61.77, name = "Nexus-Point Xenas" },
}
local EXPLORE_VOIDSTORM_REWARD = nil
local THRILL_OF_THE_CHASE_REWARD = nil
local A_SINGULAR_PROBLEM_REWARD = nil
local EXPLORE_ZULAMAN_ENTRIES = {
    { mapID = 2536, x = 25.74, y = 47.30, name = "Atal'Aman" },
    { mapID = 2437, x = 43.50, y = 66.89, name = "Amani'Zar Village" },
    { mapID = 2437, x = 51.77, y = 80.10, name = "Temple of Akil'zon" },
    { mapID = 2437, x = 33.09, y = 32.71, name = "Temple of Halazzi" },
    { mapID = 2437, x = 51.14, y = 24.06, name = "Temple of Jan'alai" },
    { mapID = 2437, x = 31.58, y = 83.86, name = "Den of Nalorakk" },
    { mapID = 2437, x = 38.09, y = 26.84, name = "Witherbark Bluffs" },
    { mapID = 2437, x = 29.86, y = 77.36, name = "Broken Throne" },
    { mapID = 2437, x = 43.39, y = 42.95, name = "Maisara Deeps" },
    { mapID = 2437, x = 53.13, y = 54.45, name = "Strait of Hexx'alor" },
}
local EXPLORE_ZULAMAN_REWARD = nil
local EXPLORE_HARANDAR_ENTRIES = {
    { mapID = 2413, x = 72.97, y = 57.78, name = "Har'kuai" },
    { mapID = 2413, x = 58.68, y = 24.08, name = "Har'athir" },
    { mapID = 2413, x = 45.58, y = 28.00, name = "Blooming Lattice" },
    { mapID = 2413, x = 67.67, y = 71.93, name = "The Blinding Bloom" },
    { mapID = 2413, x = 39.39, y = 65.25, name = "The Grudge Pit" },
    { mapID = 2413, x = 38.78, y = 78.16, name = "The Rift of Aln" },
    { mapID = 2413, x = 27.39, y = 81.54, name = "Fungara Village" },
    { mapID = 2413, x = 53.56, y = 43.07, name = "The Den" },
    { mapID = 2413, x = 29.98, y = 46.21, name = "Gloom Mire" },
    { mapID = 2413, x = 62.17, y = 55.44, name = "Har'mara" },
}
local EXPLORE_HARANDAR_REWARD = nil
local ABUNDANCE_PROSPEROUS_PLENTITUDE_ENTRIES = {
    { mapID = 2395, x = 56.73, y = 65.78, name = "Eversong Woods: Watha'nan Crypts" },
    { mapID = 2437, x = 31.61, y = 26.09, name = "Zul'Aman: Loaknit Den" },
    { mapID = 2413, x = 66.21, y = 61.67, name = "Harandar: Floaret Grotto" },
    { mapID = 2405, x = 38.85, y = 53.37, name = "Voidstorm: Abundant Voidburrow" },
}
local ABUNDANCE_PROSPEROUS_PLENTITUDE_REWARD = nil
local ALTAR_OF_BLESSINGS_REWARD = nil
local FOREVER_SONG_CHILDREN = {
    { id = 61960, name = "Treasures of Eversong Woods", subView = "treasures", selectedID = 61960 },
    { id = 61855, name = "Explore Eversong Woods", subView = "exploreeversong" },
    { id = 61507, name = "A Bloody Song", subView = "rares", selectedID = 61507 },
    { id = 61961, name = "Runestone Rush", subView = "runestonerush" },
    { id = 62186, name = "The Party Must Go On", subView = "partymustgoon" },
    { id = 62185, name = "Ever Painting", subView = "everpainting" },
}
local FOREVER_SONG_REWARD = nil
local YELLING_INTO_THE_VOIDSTORM_CHILDREN = {
    { name = "The Ultimate Predator", subView = "rares", selectedID = 62130 },
    { name = "Treasures of Voidstorm", subView = "treasures", selectedID = 62126 },
    { name = "Explore Voidstorm", subView = "explorevoidstorm" },
    { name = "Thrill of the Chase", subView = "thrillofthechase" },
    { name = "A Singular Problem", subView = "asingularproblem" },
}
local YELLING_INTO_THE_VOIDSTORM_REWARD = nil
local LIGHT_UP_THE_NIGHT_CHILDREN = {
    { id = 62261, name = "Forever Song", subView = "foreversong" },
    { id = 61453, name = "Making an Amani Out of You", subView = "makinganamani" },
    { id = 62260, name = "That's Aln, Folks!", subView = "thatsalnfolks" },
    { id = 62256, name = "Yelling into the Voidstorm", subView = "yellingintovoidstorm" },
}
local LIGHT_UP_THE_NIGHT_REWARD = { type = "item", itemID = 252011 }
local MAKING_AN_AMANI_OUT_OF_YOU_CHILDREN = {
    { name = "Treasures of Zul'Aman", subView = "treasures", selectedID = 62125 },
    { name = "Tallest Tree in the Forest", subView = "rares", selectedID = 62122 },
    { name = "Explore Zul'Aman", subView = "explorezulaman" },
    { name = "Abundance: Prosperous Plentitude!", subView = "abundanceprosperous" },
    { name = "Altar of Blessings: Sacred Buffet Devotee", subView = "altarofblessings" },
}
local MAKING_AN_AMANI_OUT_OF_YOU_REWARD = nil
local THATS_ALN_FOLKS_CHILDREN = {
    { name = "Treasures of Harandar", subView = "treasures", selectedID = 61263 },
    { name = "Explore Harandar", subView = "exploreharandar" },
    { name = "Leaf None Behind", subView = "rares", selectedID = 61264 },
    { name = "Chronicler of the Haranir", subView = "chronicleroftheharanir" },
    { name = "Legends Never Die", subView = "legendsneverdie" },
    { name = "No Time to Paws", subView = "notimetopaws" },
    { name = "Dust 'Em Off", subView = "dustemoff" },
    { name = "From The Cradle to the Grave", subView = "fromthecradletothegrave" },
}
local THATS_ALN_FOLKS_REWARD = nil
local LEGENDS_NEVER_DIE_REWARD = { type = "item", itemID = 264259 }
local DUST_MOTH_COORD_DATA = {
    { questID = 92196, moth = 1, renown = 1, x = 36.35, y = 48.39 },
    { questID = 92256, moth = 2, renown = 4, x = 36.97, y = 48.30 },
    { questID = 92207, moth = 3, renown = 1, x = 38.33, y = 47.44 },
    { questID = 92295, moth = 4, renown = 9, x = 34.61, y = 48.54 },
    { questID = 92208, moth = 5, renown = 1, x = 33.95, y = 44.04 },
    { questID = 92230, moth = 6, renown = 1, x = 41.61, y = 40.12 },
    { questID = 92224, moth = 7, renown = 4, x = 43.06, y = 39.45 },
    { questID = 92242, moth = 8, renown = 4, x = 43.26, y = 40.35 },
    { questID = 92223, moth = 9, renown = 4, x = 44.02, y = 38.12 },
    { questID = 92241, moth = 10, renown = 4, x = 41.95, y = 37.72 },
    { questID = 92236, moth = 11, renown = 4, x = 44.78, y = 35.69 },
    { questID = 92268, moth = 12, renown = 9, x = 47.73, y = 32.85 },
    { questID = 92232, moth = 13, renown = 1, x = 50.35, y = 33.60 },
    { questID = 92270, moth = 14, renown = 9, x = 54.54, y = 31.76 },
    { questID = 92227, moth = 15, renown = 1, x = 55.14, y = 32.88 },
    { questID = 92238, moth = 16, renown = 4, x = 58.67, y = 30.20 },
    { questID = 92199, moth = 17, renown = 1, x = 55.00, y = 27.55 },
    { questID = 92269, moth = 18, renown = 9, x = 52.42, y = 29.21 },
    { questID = 92283, moth = 19, renown = 9, x = 48.49, y = 28.27 },
    { questID = 92293, moth = 20, renown = 9, x = 48.55, y = 26.23 },
    { questID = 92198, moth = 21, renown = 1, x = 49.88, y = 25.51 },
    { questID = 92284, moth = 22, renown = 9, x = 47.76, y = 23.38 },
    { questID = 92225, moth = 23, renown = 1, x = 46.38, y = 24.88 },
    { questID = 92278, moth = 24, renown = 9, x = 43.18, y = 27.34 },
    { questID = 92301, moth = 25, renown = 1, x = 41.59, y = 27.44 },
    { questID = 92259, moth = 26, renown = 4, x = 42.19, y = 22.26 },
    { questID = 92297, moth = 27, renown = 9, x = 39.21, y = 18.35 },
    { questID = 92285, moth = 28, renown = 9, x = 34.63, y = 24.22 },
    { questID = 92197, moth = 29, renown = 1, x = 36.11, y = 26.39 },
    { questID = 92300, moth = 30, renown = 1, x = 40.44, y = 34.46 },
    { questID = 92286, moth = 31, renown = 9, x = 44.43, y = 45.18 },
    { questID = 92231, moth = 32, renown = 1, x = 47.63, y = 46.96 },
    { questID = 92243, moth = 33, renown = 4, x = 46.86, y = 48.47 },
    { questID = 92251, moth = 34, renown = 4, x = 48.27, y = 50.58 },
    { questID = 92214, moth = 35, renown = 1, x = 52.93, y = 50.65 },
    { questID = 92258, moth = 36, renown = 4, x = 54.49, y = 52.06 },
    { questID = 92277, moth = 37, renown = 9, x = 53.01, y = 55.98 },
    { questID = 92229, moth = 38, renown = 1, x = 53.76, y = 59.10 },
    { questID = 92309, moth = 39, renown = 9, x = 56.58, y = 57.16 },
    { questID = 92206, moth = 40, renown = 1, x = 59.44, y = 54.33 },
    { questID = 92311, moth = 41, renown = 9, x = 62.51, y = 53.75 },
    { questID = 92252, moth = 42, renown = 4, x = 61.24, y = 50.46 },
    { questID = 92209, moth = 43, renown = 1, x = 60.34, y = 48.58 },
    { questID = 92253, moth = 44, renown = 4, x = 60.72, y = 45.40 },
    { questID = 92254, moth = 45, renown = 4, x = 62.49, y = 44.32 },
    { questID = 92305, moth = 46, renown = 1, x = 59.98, y = 43.05 },
    { questID = 92245, moth = 47, renown = 4, x = 62.43, y = 40.85 },
    { questID = 92216, moth = 48, renown = 4, x = 63.74, y = 41.45 },
    { questID = 92261, moth = 49, renown = 4, x = 65.89, y = 44.71 },
    { questID = 92272, moth = 50, renown = 9, x = 67.04, y = 48.39 },
    { questID = 92315, moth = 51, renown = 9, x = 69.44, y = 48.98 },
    { questID = 92289, moth = 52, renown = 9, x = 65.14, y = 50.85 },
    { questID = 92262, moth = 53, renown = 4, x = 63.99, y = 48.63 },
    { questID = 92299, moth = 54, renown = 1, x = 56.58, y = 47.65 },
    { questID = 92255, moth = 55, renown = 4, x = 54.49, y = 38.85 },
    { questID = 92302, moth = 56, renown = 1, x = 50.63, y = 40.62 },
    { questID = 92244, moth = 57, renown = 4, x = 61.42, y = 37.12 },
    { questID = 92226, moth = 58, renown = 1, x = 62.34, y = 37.14 },
    { questID = 92217, moth = 59, renown = 4, x = 61.28, y = 35.17 },
    { questID = 92279, moth = 60, renown = 9, x = 66.50, y = 33.10 },
    { questID = 92304, moth = 61, renown = 1, x = 69.03, y = 31.20 },
    { questID = 92281, moth = 62, renown = 9, x = 68.25, y = 27.78 },
    { questID = 92303, moth = 63, renown = 1, x = 65.43, y = 27.12 },
    { questID = 92257, moth = 64, renown = 4, x = 67.97, y = 19.99 },
    { questID = 92222, moth = 65, renown = 4, x = 60.34, y = 17.77 },
    { questID = 92282, moth = 66, renown = 9, x = 56.02, y = 24.52 },
    { questID = 92237, moth = 67, renown = 4, x = 51.38, y = 20.32 },
    { questID = 92233, moth = 68, renown = 1, x = 68.69, y = 36.33 },
    { questID = 92271, moth = 69, renown = 9, x = 71.17, y = 39.10 },
    { questID = 92260, moth = 70, renown = 4, x = 72.87, y = 37.19 },
    { questID = 92280, moth = 71, renown = 9, x = 72.04, y = 33.14 },
    { questID = 92316, moth = 72, renown = 9, x = 75.83, y = 50.15 },
    { questID = 92310, moth = 73, renown = 9, x = 74.09, y = 53.39 },
    { questID = 92220, moth = 74, renown = 4, x = 74.00, y = 57.23 },
    { questID = 92221, moth = 75, renown = 4, x = 71.71, y = 58.82 },
    { questID = 92215, moth = 76, renown = 1, x = 71.38, y = 58.63 },
    { questID = 92240, moth = 77, renown = 4, x = 73.71, y = 61.73 },
    { questID = 92292, moth = 78, renown = 9, x = 69.35, y = 62.94 },
    { questID = 92200, moth = 79, renown = 1, x = 66.30, y = 62.82 },
    { questID = 92290, moth = 80, renown = 9, x = 62.57, y = 64.63 },
    { questID = 92263, moth = 81, renown = 4, x = 62.49, y = 58.67 },
    { questID = 92264, moth = 82, renown = 4, x = 65.30, y = 57.74 },
    { questID = 92228, moth = 83, renown = 1, x = 66.96, y = 56.57 },
    { questID = 92291, moth = 84, renown = 9, x = 71.73, y = 67.45 },
    { questID = 92239, moth = 85, renown = 4, x = 73.71, y = 68.30 },
    { questID = 92306, moth = 86, renown = 1, x = 67.73, y = 68.86 },
    { questID = 92218, moth = 87, renown = 4, x = 55.79, y = 66.64 },
    { questID = 92219, moth = 88, renown = 4, x = 55.61, y = 64.29 },
    { questID = 92234, moth = 89, renown = 1, x = 50.26, y = 69.66 },
    { questID = 92294, moth = 90, renown = 9, x = 49.04, y = 70.69 },
    { questID = 92276, moth = 91, renown = 9, x = 46.10, y = 71.84 },
    { questID = 92235, moth = 92, renown = 1, x = 49.26, y = 75.52 },
    { questID = 92250, moth = 93, renown = 4, x = 51.88, y = 76.62 },
    { questID = 92275, moth = 94, renown = 9, x = 50.10, y = 80.17 },
    { questID = 92205, moth = 95, renown = 1, x = 52.41, y = 80.78 },
    { questID = 92274, moth = 96, renown = 9, x = 54.00, y = 73.03 },
    { questID = 92267, moth = 97, renown = 9, x = 47.24, y = 66.10 },
    { questID = 92204, moth = 98, renown = 1, x = 42.19, y = 66.51 },
    { questID = 92246, moth = 99, renown = 4, x = 41.34, y = 66.13 },
    { questID = 92314, moth = 100, renown = 9, x = 41.06, y = 67.35 },
    { questID = 92265, moth = 101, renown = 4, x = 41.34, y = 68.07 },
    { questID = 92296, moth = 102, renown = 9, x = 34.48, y = 68.99 },
    { questID = 92213, moth = 103, renown = 1, x = 32.06, y = 67.08 },
    { questID = 92312, moth = 104, renown = 9, x = 28.83, y = 66.91 },
    { questID = 92287, moth = 105, renown = 9, x = 27.39, y = 70.32 },
    { questID = 92211, moth = 106, renown = 1, x = 30.31, y = 73.39 },
    { questID = 92202, moth = 107, renown = 1, x = 33.37, y = 75.61 },
    { questID = 92247, moth = 108, renown = 4, x = 35.89, y = 74.26 },
    { questID = 92249, moth = 109, renown = 4, x = 36.09, y = 81.44 },
    { questID = 92203, moth = 110, renown = 1, x = 31.84, y = 81.76 },
    { questID = 92212, moth = 111, renown = 1, x = 32.62, y = 84.77 },
    { questID = 92288, moth = 112, renown = 9, x = 29.84, y = 87.65 },
    { questID = 92248, moth = 113, renown = 4, x = 30.80, y = 63.65 },
    { questID = 92201, moth = 114, renown = 1, x = 33.37, y = 63.49 },
    { questID = 92308, moth = 115, renown = 9, x = 39.36, y = 61.37 },
    { questID = 92266, moth = 116, renown = 4, x = 39.09, y = 55.10 },
    { questID = 92313, moth = 117, renown = 9, x = 40.88, y = 51.52 },
    { questID = 92210, moth = 118, renown = 1, x = 43.21, y = 53.65 },
    { questID = 92273, moth = 119, renown = 9, x = 45.01, y = 58.08 },
    { questID = 92307, moth = 120, renown = 1, x = 48.54, y = 55.35 },
}
local DUST_EM_OFF_GROUPS = {
    { name = "Group 1", note = "Moths 1-40 appear at Hara'ti Renown 1. Tracking unlocks at Renown 2.", entries = {
        { mapID = 2413, x = 42.18, y = 22.28, name = "Moth #49" },
        { mapID = 2413, x = 36.10, y = 26.40, name = "Moth #8" },
        { mapID = 2413, x = 41.59, y = 27.41, name = "Moth #12" },
        { mapID = 2413, x = 49.90, y = 25.50, name = "Moth #20" },
        { mapID = 2413, x = 34.00, y = 44.10, name = "Moth #7" },
        { mapID = 2413, x = 36.40, y = 48.30, name = "Moth #9" },
        { mapID = 2413, x = 36.97, y = 48.29, name = "Moth #44" },
        { mapID = 2413, x = 38.40, y = 47.40, name = "Moth #10" },
        { mapID = 2413, x = 41.70, y = 40.10, name = "Moth #13" },
        { mapID = 2413, x = 41.94, y = 37.73, name = "Moth #48" },
        { mapID = 2413, x = 43.03, y = 39.45, name = "Moth #50" },
        { mapID = 2413, x = 43.24, y = 40.36, name = "Moth #51" },
        { mapID = 2413, x = 43.97, y = 38.10, name = "Moth #52" },
        { mapID = 2413, x = 44.79, y = 35.69, name = "Moth #53" },
        { mapID = 2413, x = 46.88, y = 48.56, name = "Moth #54" },
        { mapID = 2413, x = 47.60, y = 46.90, name = "Moth #17" },
        { mapID = 2413, x = 48.30, y = 50.60, name = "Moth #55" },
        { mapID = 2413, x = 50.40, y = 33.60, name = "Moth #22" },
        { mapID = 2413, x = 50.60, y = 40.50, name = "Moth #23" },
        { mapID = 2413, x = 30.81, y = 63.67, name = "Moth #41" },
        { mapID = 2413, x = 32.00, y = 67.10, name = "Moth #3" },
        { mapID = 2413, x = 27.39, y = 70.32, name = "Moth #81" },
        { mapID = 2413, x = 28.83, y = 66.91, name = "Moth #82" },
        { mapID = 2413, x = 33.40, y = 63.50, name = "Moth #5" },
        { mapID = 2413, x = 39.11, y = 55.10, name = "Moth #45" },
        { mapID = 2413, x = 42.19, y = 66.52, name = "Moth #14" },
        { mapID = 2413, x = 41.34, y = 66.14, name = "Moth #46" },
        { mapID = 2413, x = 41.40, y = 68.00, name = "Moth #47" },
        { mapID = 2413, x = 31.90, y = 81.80, name = "Moth #2" },
        { mapID = 2413, x = 32.60, y = 84.80, name = "Moth #4" },
        { mapID = 2413, x = 35.91, y = 74.26, name = "Moth #42" },
        { mapID = 2413, x = 36.07, y = 81.44, name = "Moth #43" },
        { mapID = 2413, x = 33.40, y = 75.60, name = "Moth #6" },
        { mapID = 2413, x = 30.30, y = 73.40, name = "Moth #1" },
        { mapID = 2413, x = 34.48, y = 68.99, name = "Moth #84" },
        { mapID = 2413, x = 41.06, y = 67.35, name = "Moth #90" },
        { mapID = 2413, x = 49.29, y = 75.54, name = "Moth #19" },
        { mapID = 2413, x = 50.30, y = 69.60, name = "Moth #21" },
        { mapID = 2413, x = 52.41, y = 80.79, name = "Moth #24" },
        { mapID = 2413, x = 51.84, y = 76.46, name = "Moth #57" },
    } },
    { name = "Group 2", note = "Moths 41-80 appear at Hara'ti Renown 4. Tracking unlocks at Renown 6.", entries = {
        { mapID = 2413, x = 39.21, y = 18.35, name = "Moth #87" },
        { mapID = 2413, x = 34.63, y = 24.22, name = "Moth #86" },
        { mapID = 2413, x = 47.76, y = 23.38, name = "Moth #97" },
        { mapID = 2413, x = 46.34, y = 24.89, name = "Moth #16" },
        { mapID = 2413, x = 51.39, y = 20.31, name = "Moth #56" },
        { mapID = 2413, x = 48.55, y = 26.23, name = "Moth #99" },
        { mapID = 2413, x = 43.18, y = 27.34, name = "Moth #91" },
        { mapID = 2413, x = 48.49, y = 28.27, name = "Moth #98" },
        { mapID = 2413, x = 55.00, y = 27.40, name = "Moth #27" },
        { mapID = 2413, x = 56.02, y = 24.52, name = "Moth #106" },
        { mapID = 2413, x = 52.42, y = 29.21, name = "Moth #102" },
        { mapID = 2413, x = 58.61, y = 30.29, name = "Moth #62" },
        { mapID = 2413, x = 54.54, y = 31.76, name = "Moth #105" },
        { mapID = 2413, x = 55.14, y = 32.83, name = "Moth #28" },
        { mapID = 2413, x = 47.73, y = 32.85, name = "Moth #96" },
        { mapID = 2413, x = 40.40, y = 34.60, name = "Moth #11" },
        { mapID = 2413, x = 54.46, y = 38.87, name = "Moth #58" },
        { mapID = 2413, x = 34.61, y = 48.54, name = "Moth #85" },
        { mapID = 2413, x = 44.43, y = 45.18, name = "Moth #92" },
        { mapID = 2413, x = 56.57, y = 47.68, name = "Moth #29" },
        { mapID = 2413, x = 40.88, y = 51.52, name = "Moth #89" },
        { mapID = 2413, x = 52.90, y = 50.70, name = "Moth #25" },
        { mapID = 2413, x = 54.50, y = 52.01, name = "Moth #59" },
        { mapID = 2413, x = 43.25, y = 53.65, name = "Moth #15" },
        { mapID = 2413, x = 48.50, y = 55.30, name = "Moth #18" },
        { mapID = 2413, x = 53.01, y = 55.98, name = "Moth #103" },
        { mapID = 2413, x = 56.58, y = 57.16, name = "Moth #107" },
        { mapID = 2413, x = 60.00, y = 43.01, name = "Moth #31" },
        { mapID = 2413, x = 53.80, y = 59.10, name = "Moth #26" },
        { mapID = 2413, x = 45.01, y = 58.08, name = "Moth #93" },
        { mapID = 2413, x = 59.50, y = 54.40, name = "Moth #30" },
        { mapID = 2413, x = 39.36, y = 61.37, name = "Moth #88" },
        { mapID = 2413, x = 55.59, y = 64.28, name = "Moth #60" },
        { mapID = 2413, x = 47.24, y = 66.10, name = "Moth #95" },
        { mapID = 2413, x = 55.78, y = 66.69, name = "Moth #61" },
        { mapID = 2413, x = 49.04, y = 70.69, name = "Moth #100" },
        { mapID = 2413, x = 46.10, y = 71.84, name = "Moth #94" },
        { mapID = 2413, x = 54.00, y = 73.03, name = "Moth #104" },
        { mapID = 2413, x = 50.10, y = 80.17, name = "Moth #101" },
        { mapID = 2413, x = 29.84, y = 87.65, name = "Moth #83" },
    } },
    { name = "Group 3", note = "Moths 81-120 appear at Hara'ti Renown 9. Tracking unlocks at Renown 11.", entries = {
        { mapID = 2413, x = 60.31, y = 17.75, name = "Moth #63" },
        { mapID = 2413, x = 67.98, y = 19.98, name = "Moth #75" },
        { mapID = 2413, x = 65.40, y = 27.10, name = "Moth #34" },
        { mapID = 2413, x = 68.25, y = 27.78, name = "Moth #113" },
        { mapID = 2413, x = 69.03, y = 31.20, name = "Moth #39" },
        { mapID = 2413, x = 66.50, y = 33.10, name = "Moth #111" },
        { mapID = 2413, x = 72.04, y = 33.14, name = "Moth #118" },
        { mapID = 2413, x = 61.32, y = 35.18, name = "Moth #66" },
        { mapID = 2413, x = 68.70, y = 36.40, name = "Moth #38" },
        { mapID = 2413, x = 62.35, y = 37.09, name = "Moth #33" },
        { mapID = 2413, x = 61.43, y = 37.10, name = "Moth #67" },
        { mapID = 2413, x = 72.87, y = 37.16, name = "Moth #77" },
        { mapID = 2413, x = 71.17, y = 39.10, name = "Moth #116" },
        { mapID = 2413, x = 62.48, y = 40.78, name = "Moth #69" },
        { mapID = 2413, x = 63.70, y = 41.43, name = "Moth #71" },
        { mapID = 2413, x = 62.52, y = 44.26, name = "Moth #70" },
        { mapID = 2413, x = 65.88, y = 44.66, name = "Moth #74" },
        { mapID = 2413, x = 60.72, y = 45.41, name = "Moth #64" },
        { mapID = 2413, x = 67.04, y = 48.39, name = "Moth #112" },
        { mapID = 2413, x = 60.37, y = 48.61, name = "Moth #32" },
        { mapID = 2413, x = 64.03, y = 48.67, name = "Moth #72" },
        { mapID = 2413, x = 69.44, y = 48.98, name = "Moth #115" },
        { mapID = 2413, x = 75.83, y = 50.15, name = "Moth #120" },
        { mapID = 2413, x = 61.20, y = 50.47, name = "Moth #65" },
        { mapID = 2413, x = 65.14, y = 50.85, name = "Moth #110" },
        { mapID = 2413, x = 74.09, y = 53.39, name = "Moth #119" },
        { mapID = 2413, x = 62.51, y = 53.75, name = "Moth #108" },
        { mapID = 2413, x = 66.95, y = 56.59, name = "Moth #36" },
        { mapID = 2413, x = 73.99, y = 57.24, name = "Moth #80" },
        { mapID = 2413, x = 65.30, y = 57.69, name = "Moth #73" },
        { mapID = 2413, x = 71.42, y = 58.61, name = "Moth #76" },
        { mapID = 2413, x = 71.39, y = 58.64, name = "Moth #40" },
        { mapID = 2413, x = 62.46, y = 58.65, name = "Moth #68" },
        { mapID = 2413, x = 73.69, y = 61.71, name = "Moth #78" },
        { mapID = 2413, x = 66.30, y = 62.80, name = "Moth #35" },
        { mapID = 2413, x = 69.35, y = 62.94, name = "Moth #114" },
        { mapID = 2413, x = 62.57, y = 64.63, name = "Moth #109" },
        { mapID = 2413, x = 71.73, y = 67.45, name = "Moth #117" },
        { mapID = 2413, x = 73.71, y = 68.27, name = "Moth #79" },
        { mapID = 2413, x = 67.76, y = 68.86, name = "Moth #37" },
    } },
    [63358] = {
        { itemID = 276803, label = "Ruby Writhe" },
        { itemID = 276549, label = "Topaz Skyfang" },
    },
}
local MIDNIGHT_RARES_DETAILS = {
    [61507] = {
        { mapID = 2395, x = 51.84, y = 74.07, name = "Warden of Weeds", note = "Wanders.", rep = "50 Silvermoon Court rep", rewards = { { itemID = 264520, label = "Warden's Leycrook" }, { itemID = 264613, label = "Steelbark Bulwark" } } },
        { mapID = 2395, x = 45.20, y = 79.15, name = "Harried Hawkstrider", note = "Runs around nearby.", rep = "50 Silvermoon Court rep", rewards = { { itemID = 264521, label = "Striderplume Focus" }, { itemID = 264522, label = "Striderplume Armbands" } } },
        { mapID = 2395, x = 54.66, y = 60.76, name = "Overfester Hydra", rep = "50 Silvermoon Court rep", rewards = { { itemID = 264523, label = "Hydrafang Blade" }, { itemID = 264524, label = "Lightblighted Verdant Vest" } } },
        { mapID = 2395, x = 36.48, y = 63.81, name = "Bloated Snapdragon", rep = "50 Silvermoon Court rep", rewards = { { itemID = 264543, label = "Snapdragon Pantaloons" }, { itemID = 264560, label = "Sharpclaw Gauntlets" }, { itemID = 260647, label = "Digested Human Hand" } } },
        { mapID = 2395, x = 63.05, y = 49.85, name = "Cre'van", note = "Wanders the camp a bit.", rep = "50 Silvermoon Court rep", rewards = { { itemID = 264573, label = "Taskmaster's Sadistic Shoulderguards" }, { itemID = 264647, label = "Cre'van's Punisher" } } },
        { mapID = 2395, x = 36.55, y = 36.24, name = "Coralfang", rep = "50 Silvermoon Court rep", rewards = { { itemID = 264602, label = "Abyss Coral Band" }, { itemID = 264629, label = "Coralfang's Hefty Fin" } } },
        { mapID = 2395, x = 36.62, y = 77.32, name = "Lady Liminus", rep = "50 Silvermoon Court rep", rewards = { { itemID = 264612, label = "Tarnished Gold Locket" }, { itemID = 264645, label = "Aged Farstrider Bow" }, { itemID = 260655, label = "Decaying Humanoid Flesh" } } },
        { mapID = 2395, x = 40.17, y = 85.32, name = "Terrinor", rep = "50 Silvermoon Court rep", rewards = { { itemID = 264537, label = "Winged Terror Gloves" }, { itemID = 264546, label = "Bat Fur Boots" } } },
        { mapID = 2395, x = 48.99, y = 87.79, name = "Bad Zed", note = "Inside building, not on rock.", rep = "50 Silvermoon Court rep", rewards = { { itemID = 264536, label = "Zedling Summoning Collar" }, { itemID = 264621, label = "Bad Zed's Worst Channeler" } } },
        { mapID = 2395, x = 34.85, y = 20.91, name = "Waverly", rep = "50 Silvermoon Court rep", rewards = { { itemID = 264608, label = "String of Lovely Blossoms" }, { itemID = 264910, label = "Shell-Cleaving Poleaxe" } } },
        { mapID = 2395, x = 56.40, y = 77.12, name = "Banuran", rep = "50 Silvermoon Court rep", rewards = { { itemID = 264526, label = "Supremely Slimy Sash" }, { itemID = 264552, label = "Frogskin Grips" } } },
        { mapID = 2395, x = 59.33, y = 79.26, name = "Lost Guardian", rep = "50 Silvermoon Court rep", rewards = { { itemID = 264555, label = "Splintered Hexwood Clasps" }, { itemID = 264575, label = "Hexwood Helm" } } },
        { mapID = 2395, x = 42.58, y = 69.27, name = "Duskburn", note = "Patrols.", rep = "50 Silvermoon Court rep", rewards = { { itemID = 264569, label = "Void-Gorged Kickers" }, { itemID = 264594, label = "Netherscale Cloak" } } },
        { mapID = 2395, x = 51.73, y = 45.70, name = "Malfunctioning Construct", rep = "50 Silvermoon Court rep", rewards = { { itemID = 264584, label = "Stonecarved Smashers" }, { itemID = 264603, label = "Guardian's Gemstone Loop" } } },
        { mapID = 2395, x = 45.62, y = 38.78, name = "Dame Bloodshed", note = "Wanders.", rep = "50 Silvermoon Court rep", rewards = { { itemID = 264595, label = "Lynxhide Shawl" }, { itemID = 264624, label = "Fang of the Dame" } } },
    },
    [62122] = {
        { mapID = 2437, x = 34.42, y = 33.07, name = "Necrohexxer Raz'ka", rep = "50 Amani rep", rewards = { { itemID = 264527, label = "Vile Hexxer's Mantle" }, { itemID = 264611, label = "Pendant of Siphoned Vitality" } } },
        { mapID = 2437, x = 51.45, y = 18.44, name = "The Snapping Scourge", rep = "50 Amani rep", rewards = { { itemID = 264585, label = "Snapper Steppers" }, { itemID = 264617, label = "Scourge's Spike" } } },
        { mapID = 2437, x = 51.82, y = 72.88, name = "Skullcrusher Harak", rep = "50 Amani rep", rewards = { { itemID = 264542, label = "Skullcrusher's Mantle" }, { itemID = 264631, label = "Harak's Skullcutter" } } },
        { mapID = 2437, x = 28.73, y = 23.97, name = "Lightwood Borer", rep = "50 Amani rep", rewards = { { itemID = 264557, label = "Borerplate Pauldrons" }, { itemID = 264640, label = "Sharpened Borer Claw" } } },
        { mapID = 2437, x = 50.80, y = 65.19, name = "Mrrlokk", rep = "50 Amani rep", rewards = { { itemID = 264570, label = "Reinforced Chainmrrl" }, { itemID = 264580, label = "Mrrlokk's Mrgl Grrdle" } } },
        { mapID = 2437, x = 39.01, y = 50.02, name = "Poacher Rav'ik", rep = "50 Amani rep", rewards = { { itemID = 264627, label = "Rav'ik's Spare Hunting Spear" }, { itemID = 264911, label = "Forest Hunter's Arc" } } },
        { mapID = 2437, x = 30.65, y = 45.07, name = "Spinefrill", rep = "50 Amani rep", rewards = { { itemID = 264554, label = "Frilly Leather Vest" }, { itemID = 264620, label = "Pufferspine Spellpierce" } } },
        { mapID = 2437, x = 46.43, y = 51.90, name = "Oophaga", rep = "50 Amani rep", rewards = { { itemID = 264528, label = "Goop-Coated Leggings" }, { itemID = 264541, label = "Egg-Swaddling Sash" } } },
        { mapID = 2437, x = 47.88, y = 34.21, name = "Tiny Vermin", rep = "50 Amani rep", rewards = { { itemID = 264648, label = "Verminscale Gavel" }, { itemID = 264597, label = "Leechtooth Band" } } },
        { mapID = 2437, x = 21.27, y = 70.64, name = "Voidtouched Crustacean", rep = "50 Amani rep", rewards = { { itemID = 264564, label = "Crab Wrangling Harness" }, { itemID = 264586, label = "Crustacean Carapace Chestguard" } } },
        { mapID = 2437, x = 39.49, y = 20.11, name = "The Devouring Invader", note = "Cave entrance at 39.49, 19.95.", rep = "50 Amani rep", rewards = { { itemID = 264559, label = "Devourer's Visage" }, { itemID = 264638, label = "Fangs of the Invader" } } },
        { mapID = 2437, x = 33.69, y = 88.98, name = "Elder Oaktalon", rep = "50 Amani rep", rewards = { { itemID = 264547, label = "Worn Furbolg Bindings" }, { itemID = 264529, label = "Cover of the Furbolg Elder" } } },
        { mapID = 2437, x = 47.76, y = 20.97, name = "Depthborn Eelamental", rep = "50 Amani rep", rewards = { { itemID = 264598, label = "Eelectrum Signet" }, { itemID = 264618, label = "Strangely Eelastic Blade" } } },
        { mapID = 2437, x = 46.69, y = 43.45, name = "The Decaying Diamondback", rep = "50 Amani rep", rewards = { { itemID = 264525, label = "Wrapped Antenna Cuffs" }, { itemID = 264582, label = "Diamondback-Scale Legguards" } } },
        { mapID = 2437, x = 45.11, y = 41.48, name = "Ash'an the Empowered", rep = "50 Amani rep", rewards = { { itemID = 264593, label = "Warcloak of the Butcher" }, { itemID = 264643, label = "Ash'an's Spare Cleaver" } } },
    },
    [61264] = {
        { mapID = 2413, x = 51.17, y = 45.34, name = "Rhazul", rep = "50 Hara'ti rep", rewards = { { itemID = 264530, label = "Grimfur Mittens" }, { itemID = 264622, label = "Grimfang Shank" } } },
        { mapID = 2413, x = 68.66, y = 39.04, name = "Chironex", rep = "50 Hara'ti rep", rewards = { { itemID = 264538, label = "Translucent Membrane Slippers" }, { itemID = 264544, label = "Grounded Death Cap" } } },
        { mapID = 2413, x = 69.03, y = 59.95, name = "Ha'kalawe", rep = "50 Hara'ti rep", rewards = { { itemID = 264553, label = "Deepspore Leather Galoshes" }, { itemID = 264592, label = "Ha'kalawe's Flawless Wing" } } },
        { mapID = 2413, x = 72.64, y = 69.34, name = "Tallcap the Truthspreader", rep = "50 Hara'ti rep", rewards = { { itemID = 264532, label = "Robes of Flowing Truths" }, { itemID = 264650, label = "Truthspreader's Truth Spreader" } } },
        { mapID = 2413, x = 59.86, y = 47.02, name = "Queen Lashtongue", rep = "50 Hara'ti rep", rewards = { { itemID = 264566, label = "Lashtongue's Leaffroggers" }, { itemID = 264571, label = "Ironleaf Wristguards" } } },
        { mapID = 2413, x = 64.43, y = 47.52, name = "Chlorokyll", rep = "50 Hara'ti rep", rewards = { { itemID = 264604, label = "Sludgy Verdant Signet" }, { itemID = 264626, label = "Scepter of Radiant Conversion" } } },
        { mapID = 2413, x = 65.77, y = 32.86, name = "Stumpy", rep = "50 Hara'ti rep", rewards = { { itemID = 264635, label = "Stumpy's Stump" }, { itemID = 264578, label = "Stumpy's Terrorplate" } } },
        { mapID = 2413, x = 56.82, y = 34.09, name = "Serrasa", rep = "50 Hara'ti rep", rewards = { { itemID = 264568, label = "Serrated Scale Gauntlets" }, { itemID = 264639, label = "Razorfang Hacker" } } },
        { mapID = 2413, x = 45.61, y = 29.69, name = "Mindrot", rep = "50 Hara'ti rep", rewards = { { itemID = 264550, label = "Fungal Stalker's Stockings" }, { itemID = 264649, label = "Mindrot Claw-Hammer" } } },
        { mapID = 2413, x = 40.65, y = 43.13, name = "Dracaena", rep = "50 Hara'ti rep", rewards = { { itemID = 264562, label = "Plated Grove Vest" }, { itemID = 264644, label = "Crawler's Mindscythe" } } },
        { mapID = 2413, x = 36.56, y = 74.83, name = "Treetop", rep = "50 Hara'ti rep", rewards = { { itemID = 264633, label = "Treetop Battlestave" }, { itemID = 264581, label = "Bloombark Spaulders" } } },
        { mapID = 2413, x = 28.10, y = 81.83, name = "Oro'ohna", rep = "50 Hara'ti rep", rewards = { { itemID = 264591, label = "Radiant Petalwing's Feather" }, { itemID = 264616, label = "Lightblighted Sapdrinker" } } },
        { mapID = 2413, x = 27.38, y = 71.39, name = "Pterrock", rep = "50 Hara'ti rep", rewards = { { itemID = 264567, label = "Rockscale Hood" }, { itemID = 264576, label = "Slatescale Grips" } } },
        { mapID = 2413, x = 39.66, y = 60.76, name = "Ahl'ua'huhi", rep = "50 Hara'ti rep", rewards = { { itemID = 264534, label = "Bogvine Shoulderguards" }, { itemID = 264540, label = "Mirevine Wristguards" } } },
        { mapID = 2413, x = 44.42, y = 15.99, name = "Annulus the Worldshaker", rep = "50 Hara'ti rep", rewards = { { itemID = 264607, label = "Spore-Laden Choker" }, { itemID = 264614, label = "Fungal Cap Guard" } } },
    },
    [62130] = {
        { mapID = 2405, x = 29.52, y = 50.05, name = "Sundereth the Caller", rep = "50 Singularity rep", rewards = { { itemID = 264619, label = "Nethersteel Spellblade" }, { itemID = 264539, label = "Robes of the Voidcaller" } } },
        { mapID = 2405, x = 34.12, y = 82.13, name = "Territorial Voidscythe", rep = "50 Singularity rep", rewards = { { itemID = 264565, label = "Voidscale Shoulderpads" }, { itemID = 264642, label = "Carving Voidscythe" } } },
        { mapID = 2405, x = 35.68, y = 81.16, name = "Tremora", rep = "50 Singularity rep", rewards = { { itemID = 264610, label = "Escaped Specimen's ID Tag" }, { itemID = 264646, label = "Specimen Sinew Longbow" } } },
        { mapID = 2405, x = 43.69, y = 51.48, name = "Screammaxa the Matriarch", rep = "50 Singularity rep", rewards = { { itemID = 264545, label = "Harrower-Claw Grips" }, { itemID = 264583, label = "Barbute of the Winged Hunter" } } },
        { mapID = 2405, x = 47.16, y = 79.77, name = "Bane of the Vilebloods", rep = "50 Singularity rep", rewards = { { itemID = 264558, label = "Vileblood Resistant Sabatons" }, { itemID = 264572, label = "Netherplate Clasp" } } },
        { mapID = 2405, x = 39.49, y = 64.61, name = "Aeonelle Blackstar", rep = "50 Singularity rep", rewards = { { itemID = 264549, label = "Ever-Devouring Shoulderguards" }, { itemID = 264637, label = "Cosmic Hunter's Glaive" } } },
        { mapID = 2405, x = 37.88, y = 71.79, name = "Lotus Darkblossom", rep = "50 Singularity rep", rewards = { { itemID = 264632, label = "Darkblossom's Crook" }, { itemID = 264548, label = "Sash of Cosmic Tranquility" } } },
        { mapID = 2405, x = 55.70, y = 79.47, name = "Queen o' War", rep = "50 Singularity rep", rewards = { { itemID = 264533, label = "Queen's Tentacle Sash" }, { itemID = 264601, label = "Queen's Eye Band" } } },
        { mapID = 2405, x = 48.81, y = 53.00, name = "Ravengerus", rep = "50 Singularity rep", rewards = { { itemID = 264535, label = "Leggings of the Cosmic Harrower" }, { itemID = 264589, label = "Voidfused Wing Cloak" } } },
        { mapID = 2444, x = 46.36, y = 40.96, name = "Rakshur the Bonegrinder", rep = "50 Singularity rep", rewards = { { itemID = 264561, label = "Primal Bonestompers" }, { itemID = 264630, label = "Colossal Voidsunderer" } } },
        { mapID = 2405, x = 35.62, y = 49.37, name = "Bilemaw the Gluttonous", rep = "50 Singularity rep", rewards = { { itemID = 264579, label = "Hungering Wristplates" }, { itemID = 264623, label = "Shredding Fang" } } },
        { mapID = 2444, x = 41.03, y = 89.14, name = "Eruundi", note = "Patrols around Master's Perch.", rep = "50 Singularity rep", rewards = { { itemID = 264563, label = "Eruundi's Wristguards" }, { itemID = 264600, label = "Ancient Argussian Band" } } },
        { mapID = 2405, x = 40.19, y = 41.40, name = "Nightbrood", rep = "50 Singularity rep", rewards = { { itemID = 264551, label = "Nightbrood's Jaw" }, { itemID = 264574, label = "Netherterror's Legplates" } } },
        { mapID = 2405, x = 53.96, y = 62.73, name = "Far'thana the Mad", rep = "50 Singularity rep", rewards = { { itemID = 264912, label = "Void-Channeler's Spire" }, { itemID = 264913, label = "Focused Netherslicer" } } },
    },
    [63358] = {
        { mapID = 2512, x = 53.8, y = 72.0, name = "Farthik the Plunderer", note = "Interact with the Unguarded Chest to bring Farthik down and make him attackable.", rep = "50 Zul'jarra's Forces rep" },
        { mapID = 2512, x = 24.9, y = 73.6, name = "Kari'zah the Forgotten", note = "South of The Forum near the sewer exit facing the ocean.", rep = "50 Zul'jarra's Forces rep" },
        { mapID = 2512, x = 43.9, y = 50.9, name = "Hisstara", note = "Inside the structure in the Venom Rise area, south of the Gate of the Serpent's Eye.", rep = "50 Zul'jarra's Forces rep" },
        { mapID = 2512, x = 69.6, y = 44.8, name = "Garsecg", note = "In the Mlurkkr Mire area.", rep = "50 Zul'jarra's Forces rep" },
        { mapID = 2512, x = 57.6, y = 67.4, name = "Coin-Eye Skully", note = "Swims in a large patrol circle south of Tokka's Landing near the Tidebound Grotto entrance. The waypoint marks the patrol area rather than a fixed spawn position.", rep = "50 Zul'jarra's Forces rep" },
        { mapID = 2512, x = 58.1, y = 40.1, name = "Sss'alik", note = "Patrols the nearby area north of Tokka's Landing. The waypoint marks the patrol area.", rep = "50 Zul'jarra's Forces rep" },
        { mapID = 2512, x = 50.1, y = 68.9, name = "Siltmouth", note = "Near the bottom of the venom waterfall at the lower level of the Gate of the Eastern Fang.", rep = "50 Zul'jarra's Forces rep" },
        { mapID = 2512, x = 31.7, y = 56.7, name = "Lockjaw", note = "In the northern area of The Forum near the upper waterfall.", rep = "50 Zul'jarra's Forces rep" },
        { mapID = 2613, x = 37.7, y = 17.5, name = "Szarith the Fanged", note = "Inside The Underbelly. Enter the Vaults at 45.4, 64.9 on map 2512, then enter The Underbelly at 47.3, 6.4 on map 2509.", rep = "50 Zul'jarra's Forces rep" },
        { mapID = 2642, x = 63.5, y = 62.4, name = "Nar'zira", note = "Inside the Tomb of the Lost Priest. Surface entrance is at 52.4, 43.1 on map 2512.", rep = "50 Zul'jarra's Forces rep" },
        { mapID = 2512, x = 70.4, y = 63.7, name = "Big Mon", note = "Patrols around the Altar of Wrath in the Whispering Marsh.", rep = "50 Zul'jarra's Forces rep", rewards = { { itemID = 280540, label = "Lil' Mon" } } },
        { mapID = 2512, x = 52.1, y = 32.4, name = "Destra", note = "In the northern Serpent's Tail area, southwest of the Azta'rec delve entrance.", rep = "50 Zul'jarra's Forces rep" },
    },
}
if lv.GetClientInterfaceVersion() >= COILED_ISLE_RARES_ACHIEVEMENT.minInterface then
    table.insert(MIDNIGHT_RARES_OF_MIDNIGHT, COILED_ISLE_RARES_ACHIEVEMENT)
end
local MIDNIGHT_HIGHEST_PEAKS_WAYPOINTS = {
    [62288] = {
        { mapID = 2393, x = 20.12, y = 79.73, name = "Telescope #1" },
        { mapID = 2395, x = 40.40, y = 10.08, name = "Telescope #2" },
        { mapID = 2395, x = 54.59, y = 51.02, name = "Telescope #3" },
        { mapID = 2395, x = 37.40, y = 47.87, name = "Telescope #4" },
        { mapID = 2395, x = 50.21, y = 85.45, name = "Telescope #5" },
    },
    [62289] = {
        { mapID = 2395, x = 63.65, y = 85.12, name = "Telescope #1" },
        { mapID = 2437, x = 53.03, y = 82.04, name = "Telescope #2" },
        { mapID = 2437, x = 57.70, y = 21.24, name = "Telescope #3" },
        { mapID = 2437, x = 41.86, y = 41.61, name = "Telescope #4" },
        { mapID = 2437, x = 27.79, y = 69.95, name = "Telescope #5" },
    },
    [62290] = {
        { mapID = 2413, x = 53.47, y = 58.60, name = "Telescope #1" },
        { mapID = 2413, x = 49.38, y = 75.94, name = "Telescope #2" },
        { mapID = 2413, x = 69.20, y = 46.38, name = "Telescope #3" },
        { mapID = 2413, x = 69.38, y = 63.37, name = "Telescope #4" },
        { mapID = 2413, x = 68.20, y = 25.93, name = "Telescope #5" },
    },
    [62291] = {
        { mapID = 2405, x = 41.75, y = 70.26, name = "Telescope #1" },
        { mapID = 2405, x = 39.66, y = 61.18, name = "Telescope #2" },
        { mapID = 2405, x = 55.46, y = 67.20, name = "Telescope #3" },
        { mapID = 2405, x = 37.80, y = 54.98, name = "Telescope #4" },
        { mapID = 2405, x = 36.49, y = 44.33, name = "Telescope #5" },
    },
}
local MIDNIGHT_HIGHEST_PEAKS_REWARDS = {
    [62288] = { type = "item", itemID = 254773, rewardID = 10542, label = "Painting: Eversong Lantern" },
    [62289] = { type = "item", itemID = 256925, rewardID = 11325, label = "Housing Decor: Amani Spearhunter's Spit" },
    [62290] = { type = "item", itemID = 265792, rewardID = 17516, label = "Housing Decor: Fungarian Vine Fence" },
    [62291] = { type = "item", itemID = 264656, rewardID = 15890, label = "Housing Decor: Void Elf Weapon Rack" },
}
local MIDNIGHT_HIGHEST_PEAKS_RENOWN_KEYS = {
    [62288] = "BUTTON_SILVERMOON_COURT",
    [62289] = "BUTTON_AMANI_TRIBE",
    [62290] = "BUTTON_HARATI",
    [62291] = "BUTTON_SINGULARITY",
}

-- Which telescopes are used. When the game lists one criterion per telescope,
-- that is used directly. When it only reports a count, LiteVault records the
-- telescope nearest the player each time the count goes up (per character).
local TELESCOPE_RECORD_RADIUS = 0.03
local peaksLastCount = {}

local function ReadPeaksCriteria(achievementID)
    local list = {}
    if not (GetAchievementNumCriteria and GetAchievementCriteriaInfo) then return list end
    for index = 1, (GetAchievementNumCriteria(achievementID) or 0) do
        local _, _, completed, quantity, required = GetAchievementCriteriaInfo(achievementID, index)
        list[#list + 1] = { done = completed and true or false, quantity = tonumber(quantity) or 0, required = tonumber(required) or 0 }
    end
    return list
end

-- Telescopes used so far: (count, true) from a counted criterion, or (nil, false)
-- when the game lists each telescope as its own criterion.
local function GetPeaksUsedCount(achievementID, criteria)
    if #criteria == 1 and criteria[1].required > 1 then
        return math.min(criteria[1].quantity, criteria[1].required), true
    end
    return nil, false
end

local function GetTelescopeRecords(achievementID, create)
    local db = LiteVaultDB and lv.PLAYER_KEY and LiteVaultDB[lv.PLAYER_KEY]
    if type(db) ~= "table" then return nil end
    if not db.telescopesUsed then
        if not create then return nil end
        db.telescopesUsed = {}
    end
    if not db.telescopesUsed[achievementID] and create then db.telescopesUsed[achievementID] = {} end
    return db.telescopesUsed[achievementID]
end

function lv.RecordUsedTelescopes()
    for achievementID, points in pairs(MIDNIGHT_HIGHEST_PEAKS_WAYPOINTS) do
        local count, counted = GetPeaksUsedCount(achievementID, ReadPeaksCriteria(achievementID))
        if counted then
            local previous = peaksLastCount[achievementID]
            peaksLastCount[achievementID] = count
            if previous and count > previous and C_Map and C_Map.GetBestMapForUnit and C_Map.GetPlayerMapPosition then
                local mapID = C_Map.GetBestMapForUnit("player")
                local position = mapID and C_Map.GetPlayerMapPosition(mapID, "player")
                local px, py
                if position then px, py = position:GetXY() end
                local records = px and GetTelescopeRecords(achievementID, true)
                if records then
                    local nearest, nearestDistance
                    for index, point in ipairs(points) do
                        if point.mapID == mapID and not records[index] then
                            local dx, dy = point.x / 100 - px, point.y / 100 - py
                            local distance = math.sqrt(dx * dx + dy * dy)
                            if distance <= TELESCOPE_RECORD_RADIUS and (not nearestDistance or distance < nearestDistance) then
                                nearest, nearestDistance = index, distance
                            end
                        end
                    end
                    if nearest then records[nearest] = true end
                end
            end
        end
    end
end

-- One state per telescope: "done", "not_started", or "unknown" when the game's
-- count is higher than the telescopes LiteVault saw being used.
function lv.GetTelescopeStates(achievementID, achieved)
    local points = MIDNIGHT_HIGHEST_PEAKS_WAYPOINTS[achievementID] or {}
    local states = {}
    if achieved then
        for index = 1, #points do states[index] = "done" end
        return states
    end
    local criteria = ReadPeaksCriteria(achievementID)
    local count, counted = GetPeaksUsedCount(achievementID, criteria)
    if not counted then
        if #criteria == #points then
            for index = 1, #points do states[index] = criteria[index].done and "done" or "not_started" end
        else
            for index = 1, #points do states[index] = "unknown" end
        end
        return states
    end
    local records = GetTelescopeRecords(achievementID, false) or {}
    local recorded = 0
    for index = 1, #points do
        if records[index] then recorded = recorded + 1 end
    end
    for index = 1, #points do
        if records[index] then
            states[index] = "done"
        elseif count <= recorded then
            states[index] = "not_started"
        else
            states[index] = "unknown"
        end
    end
    return states
end


local ACH = {
    MIDNIGHT_GLYPH_HUNTER = 61584,
    GLORY_OF_THE_MIDNIGHT_DELVER = 61906,
    MIDNIGHT_HIGHEST_PEAKS = 62057,
    EVER_PAINTING = 62185,
    RUNESTONE_RUSH = 61961,
    THE_PARTY_MUST_GO_ON = 62186,
    EXPLORE_EVERSONG_WOODS = 61855,
    FOREVER_SONG = 62261,
    LIGHT_UP_THE_NIGHT = 62386,
    THATS_ALN_FOLKS = 62260,
    YELLING_INTO_THE_VOIDSTORM = 62256,
    EXPLORE_VOIDSTORM = 61857,
    THRILL_OF_THE_CHASE = 62133,
    A_SINGULAR_PROBLEM = 61913,
    MAKING_AN_AMANI_OUT_OF_YOU = 61453,
    EXPLORE_ZULAMAN = 61856,
    EXPLORE_HARANDAR = 61520,
    ABUNDANCE_PROSPEROUS_PLENTITUDE = 61943,
    ALTAR_OF_BLESSINGS = 62121,
    NO_TIME_TO_PAWS = 61219,
    CHRONICLER_OF_THE_HARANIR = 61344,
    LEGENDS_NEVER_DIE = 61574,
    DUST_EM_OFF = 61052,
    FROM_THE_CRADLE_TO_THE_GRAVE = 61860,
    STUDENT_OF_HISSSTORY = 63662,
}
ACH.STUDENT_OF_HISSSTORY_CONFIG = {
    id = 63662,
    name = "Student of Hissstory",
    minInterface = 120100,
    reward = { type = "item", itemID = 280419, label = "Toy: Cursed Badge of the Soulcoilers" },
    objects = {
        { mapID = 2512, x = 42.5, y = 65.0, name = "Head Mason's Tablet", note = "NOTE_HEAD_MASONS_TABLET_LOCATION", rep = "250 Zul'jarra's Forces rep" },
        { mapID = 2512, x = 70.0, y = 65.9, name = "Worn Tablet", note = "Inside the Altar of Wrath in the Whispering Marsh.", rep = "250 Zul'jarra's Forces rep" },
        { mapID = 2512, x = 31.6, y = 83.7, name = "Message in a Bottle", note = "On the shore beside the wreck of Sethraliss's Scale.", rep = "250 Zul'jarra's Forces rep" },
        { mapID = 2512, x = 25.0, y = 67.8, name = "Forum Rules", note = "In The Forum, at the base of the stone structure.", rep = "250 Zul'jarra's Forces rep" },
        { mapID = 2512, x = 71.9, y = 44.9, name = "Zandalari Logbook", note = "In the water next to the shipwreck near the Wreck of Paku's Talon.", rep = "250 Zul'jarra's Forces rep" },
        { mapID = 2512, x = 57.4, y = 80.3, name = "Amani Exile's Words", note = "On Gnarldor Isle inside the base of a large fallen hollow tree.", rep = "250 Zul'jarra's Forces rep" },
        { mapID = 2512, x = 50.7, y = 68.4, name = "Abandoned Tablet", note = "Below the broken bridge east of the Gate of the Eastern Fang.", rep = "250 Zul'jarra's Forces rep" },
        { mapID = 2512, x = 45.8, y = 47.9, name = "Oily Black Stone", note = "Inside the venom pool in Venom Rise. The inscription can be understood in Shadow Priest Voidform, but this is not required for achievement credit.", rep = "250 Zul'jarra's Forces rep" },
        { mapID = 2512, x = 34.1, y = 36.5, name = "Survival Journals", note = "Washed ashore on the small island near The Forum area.", rep = "250 Zul'jarra's Forces rep" },
        { mapID = 2512, x = 32.5, y = 63.7, name = "Profaned Plaque", note = "NOTE_PROFANED_PLAQUE_LOCATION", rep = "250 Zul'jarra's Forces rep" },
    },
}
ACH.STUDENT_OF_HISSSTORY_CONFIG.available = lv.GetClientInterfaceVersion() >= ACH.STUDENT_OF_HISSSTORY_CONFIG.minInterface
ACH.HONORED_DEAD_CONFIG = {
    id = 63610,
    name = "The Honored Dead",
    minInterface = 120100,
    description = "Discover the Funerary Inscriptions throughout the Vaults of Atal'Utek.",
    objects = {
        { mapID = 2509, x = 49.46, y = 56.65, name = "To a daughter.", note = "On the right side of the second set of stairs while leaving the Amani Foothold." },
        { mapID = 2638, x = 14.55, y = 63.93, name = "To parents.", note = "On the right-side wall after entering the Profaned Mausoleum.", steps = { { mapID = 2509, x = 54.83, y = 48.11, name = "Profaned Mausoleum Entrance" }, { mapID = 2638, x = 14.55, y = 63.93, name = "To parents." } } },
        { mapID = 2509, x = 52.93, y = 33.92, name = "To a captain.", note = "At the top of the right-side staircase leading toward the Venomous Abyss raid." },
        { mapID = 2509, x = 45.84, y = 61.86, name = "To failure.", note = "Inside the Amani Foothold on the left-side pillar near the staircase." },
        { mapID = 2509, x = 46.78, y = 7.74, name = "To a sister.", note = "At the far north of the Vaults near the Underbelly entrance." },
        { mapID = 2509, x = 42.65, y = 32.92, name = "To a stranger.", note = "Underneath the left-side bridge leading toward the Venomous Abyss raid entrance." },
        { mapID = 2509, x = 52.16, y = 45.30, name = "To a lover.", note = "In the right-side corridor near the middle of the Vaults." },
        { mapID = 2509, x = 55.63, y = 40.47, name = "To a dream.", note = "On the right side when entering the Gate of the Serpent's Eye from inside the Vaults." },
        { mapID = 2509, x = 42.83, y = 39.93, name = "To sons.", note = "At the top of the staircase leading toward the venom lake near the center of the Vaults." },
        { mapID = 2509, x = 47.24, y = 28.92, name = "To a father.", note = "Below the connecting bridges leading toward the Venomous Abyss raid." },
        { mapID = 2636, x = 77.01, y = 36.87, name = "To comrades.", note = "Inside the Vault of Restless Bones.", steps = { { mapID = 2509, x = 39.70, y = 48.19, name = "Vault of Restless Bones Entrance" }, { mapID = 2636, x = 77.01, y = 36.87, name = "To comrades." } } },
        { mapID = 2509, x = 56.44, y = 23.02, name = "To a shield-bearer.", note = "Near the Seal of Wrath in the northern Vaults." },
    },
}
ACH.HONORED_DEAD_CONFIG.available = lv.GetClientInterfaceVersion() >= ACH.HONORED_DEAD_CONFIG.minInterface
ACH.META_12_1 = {
    minInterface = 120100,
    parents = {
        {
            id = 63639, name = "Ula'tek Uncoiled",
            children = {
                { id = 62297, name = "The Curse of Ula'tek", criteria = { "Legacy of the Amani", "Ghosts of the Past", "The Battle for Atal'Utek", "An Island of Fangs", "Original Sin", "The Call of the Void" } },
                { id = 63359, name = "Treasures of the Coiled Isle", subView = "treasures", selectedID = 63359 },
                { id = 63358, name = "Coiled to Strike", subView = "rares", selectedID = 63358 },
                { id = 63640, name = "Explore the Coiled Isle", criteria = { "Blistering Terrace", "Gate of the Serpent's Eye", "Mlurkkr Mire", "The Serpent's Tail", "Tokka's Landing", "Gate of the Eastern Fang", "Gnarldor Isle", "The Forum", "The Whispering Marsh", "Wreck of Paku's Talon" } },
            },
        },
        {
            id = 63630, name = "Assault the Vault", reward = { type = "item", itemID = 276801, label = "Mount: Venomous Coiler" },
            children = {
                { id = 63598, name = "Roll the Patrol", note = "Complete all twelve Temple Patrol variants.", criteria = { "Broken Bonds", "Slay Children of Ula'tek", "Scavenged Weapons", "Congealed Venom", "Vengeance for the Dead", "Calming the Dead", "Slay the Restless", "Siphon Venom", "Breath and Bile", "Dragged Below", "Ash to Ash", "Laid to Rest" }, details = {
                    { name = "Broken Bonds", note = "Free 6 Amani Soldiers." }, { name = "Slay Children of Ula'tek", note = "Defeat 6 Children of Ula'tek forces." },
                    { name = "Scavenged Weapons", note = "Gather 8 Scavenged Weapons." }, { name = "Congealed Venom", note = "Gather 8 Congealed Venom." },
                    { name = "Vengeance for the Dead", note = "Defeat the nearby marked enemy." }, { name = "Calming the Dead", note = "Assist with 5 elements of Er'inye's ritual." },
                    { name = "Slay the Restless", note = "Defeat 6 nearby undead." }, { name = "Siphon Venom", note = "Siphon venom from the totem while avoiding ground effects." },
                    { name = "Breath and Bile", note = "Collect 5 Rotten Pneuma and 5 Ophidian Bile." }, { name = "Dragged Below", note = "Rescue 5 Desperate Warriors using the rope mechanic." },
                    { name = "Ash to Ash", note = "Burn 6 Slain Warriors." }, { name = "Laid to Rest", note = "Locate and burn a nearby spirit's bones." },
                } },
                { id = 63599, name = "Submerge the Incursion", note = "Temple Incursions are 10-minute group events that begin after the current Temple Strike is completed when an Incursion is available.", criteria = { "Cache of the Three", "Summoning Ritual", "Supplies Must Flow" } },
                { id = 62649, name = "A Lone Wanderer", note = "During Purifying Earth and Sky, use the Shrine of Sky to become a Spiritwing. Fly through one of the large blue Wandering Soul Globes.", criteria = { "Soul Globe" } },
                { id = 62600, name = "Ritual Behavior", note = "Collect each offering and deliver it to the Ritual Altar during Summoning Ritual.", ritualWaypoint = { mapID = 2509, x = 47.22, y = 54.42, name = "Ritual Altar" }, criteria = { "Petrified Egg", "Spirit Urn", "Venomous Ooze" }, details = {
                    { mapID = 2509, x = 42.00, y = 47.00, name = "Petrified Egg", note = "Found on the ground on the western side of the ritual area; deliver it to the Ritual Altar." },
                    { mapID = 2509, x = 54.00, y = 49.00, name = "Spirit Urn", note = "Found on the ground on the eastern side of the ritual area; deliver it to the Ritual Altar." },
                    { name = "Venomous Ooze", note = "NOTE_RITUAL_BEHAVIOR_VENOMOUS_OOZE" },
                } },
                { id = 63610, name = "The Honored Dead", subView = "honoreddead" },
                { id = 63600, name = "Spike the Strike", note = "Complete all six Temple Strike variants.", criteria = { "Purifying Earth and Sky", "The Underbelly", "Overflowing Venom", "Ruuk'jar's Clutch", "Profane Pyres", "Cursed Depths" }, details = {
                    { name = "Purifying Earth and Sky", note = "Use the Earth/Sky transformations and collect the event objectives." }, { name = "The Underbelly", note = "Enter the Underbelly and defeat Ula'tek's forces." },
                    { name = "Overflowing Venom", note = "Defeat summoned snakes and interrupt summoning rituals." }, { name = "Ruuk'jar's Clutch", note = "Enter the portals and destroy Ruuk'jar's eggs." },
                    { name = "Profane Pyres", note = "Gather souls, burn them in the pyres and use the flames against sarcophagi." }, { name = "Cursed Depths", note = "Enter the marked crevices beneath the Seal of Wrath and defeat the enemies inside." },
                } },
                { id = 63601, name = "Oppose the Foes", note = "An Ancient Foe appears after a successful Temple Incursion. Defeat all three Ancient Foes.", criteria = { "Congealed Malice", "Susarikk", "Khu'tulak" } },
                { id = 62604, name = "Dance While Everyone Watches", note = "During Cache of the Three, /dance inside the defense circle at each stone until the achievement credit triggers.", criteria = { "Many Faces Stone", "Poison Stone", "Stone of Shackles" }, details = {
                    { name = "Many Faces Stone", note = "Dance inside the defense circle at the Shrine of Many Faces." }, { name = "Poison Stone", note = "Dance inside the defense circle at the Shrine of Venom / Poison." }, { name = "Stone of Shackles", note = "Dance inside the defense circle at the Shrine of Shackles." },
                } },
                { id = 62601, name = "Soft Underbelly", note = "Five visible named criteria; completion is read from Blizzard.", criteria = { "Champion of the Scale", "Priest of the First Rattle", "Vserix the Sneaky", "Guardian of the Sacrifice", "Szarith the Fanged" }, details = {
                    { name = "Champion of the Scale", note = "Available during Temple Strike: The Underbelly." }, { name = "Priest of the First Rattle", note = "Available during Temple Strike: The Underbelly." },
                    { name = "Vserix the Sneaky", note = "Can be encountered in the Underbelly independently of the Strike." }, { name = "Guardian of the Sacrifice", note = "Available during Temple Strike: The Underbelly." },
                    MIDNIGHT_RARES_DETAILS[63358][9],
                } },
                { id = 63636, name = "Fully Corroded", note = "Unlock all 20 required Altar of Corrosion talents. Spirit Corrosion comes from Corrosive Coin progression, Renown rewards, and Corrosive Relic discoveries.", rewardText = "Title: the Snake", criteria = { "Talents Unlocked" }, details = { { mapID = 2509, x = 51.2, y = 62.6, name = "Talents Unlocked", note = "Altar of Corrosion / Er'inye. Unlock all 20 required Altar of Corrosion talents." } }, requiredQuantity = 20 },
            },
        },
    },
}
ACH.META_12_1.available = lv.GetClientInterfaceVersion() >= ACH.META_12_1.minInterface
ACH.REWARD_ITEM = {
    CRIMSON_DRAGONHAWK = 257145,
    GIGANTO_MANIS = 257199,
}
local function HasAchievement(achievementID)
    if not achievementID then
        return false
    end
    local _, _, _, completed = GetAchievementInfo(achievementID)
    return completed and true or false
end

local function GetAchievementName(achievementID, fallback)
    if achievementID and GetAchievementInfo then
        local _, name = GetAchievementInfo(achievementID)
        if name and name ~= "" then
            return name
        end
    end
    return fallback or ("Achievement " .. tostring(achievementID))
end

local function GetAchievementDescription(achievementID)
    if achievementID and GetAchievementInfo then
        local _, _, _, _, _, _, _, description = GetAchievementInfo(achievementID)
        if description and description ~= "" then
            return description
        end
    end
    return nil
end

local function GetAchievementRewardText(achievementID)
    if achievementID and GetAchievementInfo then
        local _, _, _, _, _, _, _, _, _, _, rewardText = GetAchievementInfo(achievementID)
        if rewardText and rewardText ~= "" then
            return rewardText
        end
    end
    return nil
end

local function GetMountRewardInfoByName(mountName)
    if not (mountName and C_MountJournal and C_MountJournal.GetMountIDs and C_MountJournal.GetMountInfoByID) then
        return nil
    end
    for _, journalID in ipairs(C_MountJournal.GetMountIDs() or {}) do
        local name, spellID, icon = C_MountJournal.GetMountInfoByID(journalID)
        if name == mountName then
            return {
                journalID = journalID,
                spellID = spellID,
                icon = icon,
                name = name,
            }
        end
    end
    return nil
end

local function GetAchievementRewardDisplayInfo(achievementID, rewardText)
    local override = achievementID and TREASURE_ACHIEVEMENT_REWARDS[achievementID]
    if override then
        if override.type == "mount" and override.name then
            local mountInfo = GetMountRewardInfoByName(override.name)
            local mountName = (mountInfo and mountInfo.name) or override.name
            return {
                icon = (mountInfo and mountInfo.icon) or (override.itemID and C_Item and C_Item.GetItemIconByID and C_Item.GetItemIconByID(override.itemID)) or nil,
                label = override.label or string.format(GetLocaleText("TEXT_ACHIEVEMENT_MOUNT_FMT", "Mount: %s"), mountName),
                tooltipType = mountInfo and "mount" or (override.itemID and "item" or nil),
                tooltipValue = (mountInfo and mountInfo.spellID) or override.itemID,
            }
        end
        if override.type == "item" and override.itemID then
            return {
                icon = C_Item and C_Item.GetItemIconByID and C_Item.GetItemIconByID(override.itemID) or nil,
                label = override.label or rewardText,
                tooltipType = "item",
                tooltipValue = override.itemID,
            }
        end
    end
    if rewardText and rewardText ~= "" then
        return {
            label = rewardText,
        }
    end
    return nil
end

local function SetAchievementTreasureWaypoint(mapID, x, y, title)
    if not (mapID and x and y) then
        return
    end

    local nx, ny = x / 100, y / 100
    local displayTitle = title or "Treasure"

    if _G.TomTom and _G.TomTom.AddWaypoint then
        _G.TomTom:AddWaypoint(mapID, nx, ny, { title = displayTitle, persistent = false, minimap = true, world = true })
        return
    end

    -- Some maps (inside Delves, for one) do not take a map pin without TomTom:
    -- say so, with the coordinates, instead of doing nothing.
    if C_Map and C_Map.CanSetUserWaypointOnMap and not C_Map.CanSetUserWaypointOnMap(mapID) then
        print("|cff9933ff" .. (L["MSG_PREFIX"] or "LiteVault:") .. "|r " .. (L["MSG_TOMTOM_NOT_DETECTED"] or "TomTom not detected.")
            .. " " .. string.format("%s (%.1f, %.1f)", displayTitle, x, y))
        return
    end

    if C_Map and C_Map.SetUserWaypoint and C_SuperTrack and C_SuperTrack.SetSuperTrackedUserWaypoint and UiMapPoint and UiMapPoint.CreateFromCoordinates then
        local point = UiMapPoint.CreateFromCoordinates(mapID, nx, ny)
        if point then
            C_Map.SetUserWaypoint(point)
            C_SuperTrack.SetSuperTrackedUserWaypoint(true)
        end
    end
end

local function CreateMetaAchievementHomeOverlay(parent, btn, note)
    if not (parent and btn and note) then
        return nil
    end
    local box = CreateFrame("Frame", nil, parent)
    box:SetPoint("TOPLEFT", btn, "TOPLEFT", -10, 26)
    box:SetPoint("BOTTOMRIGHT", note, "BOTTOMRIGHT", 10, -22)
    local overlay = parent:CreateTexture(nil, "OVERLAY", nil, 3)
    overlay:SetTexture("Interface\\AddOns\\LiteVault\\MetaOverlay.png")
    overlay:SetTexCoord(0, 1, 0, 1) -- MetaOverlay.png is pre-cropped to the frame
    overlay:SetPoint("TOPLEFT", box, "TOPLEFT", -18, 32)
    overlay:SetPoint("BOTTOMRIGHT", box, "BOTTOMRIGHT", 18, -24)
    overlay:SetBlendMode("BLEND")
    overlay:SetAlpha(0.98)
    box.Overlay = overlay
    return box
end

local function NormalizeAchievementTreasureName(text)
    if not text or text == "" then
        return nil
    end
    local normalized = tostring(text):lower()
    normalized = normalized:gsub("|c%x%x%x%x%x%x%x%x", "")
    normalized = normalized:gsub("|r", "")
    normalized = normalized:gsub("[^%w%s]", "")
    normalized = normalized:gsub("%s+", " ")
    normalized = normalized:gsub("^%s+", "")
    normalized = normalized:gsub("%s+$", "")
    return normalized
end

local function GetDustMothQuestIDForCoord(x, y)
    if not (x and y) then
        return nil
    end
    local bestQuestID
    local bestDistanceSq
    local maxDistanceSq = 0.80 * 0.80
    for _, info in ipairs(DUST_MOTH_COORD_DATA or {}) do
        local dx = x - info.x
        local dy = y - info.y
        local distanceSq = (dx * dx) + (dy * dy)
        if distanceSq <= maxDistanceSq and (not bestDistanceSq or distanceSq < bestDistanceSq) then
            bestDistanceSq = distanceSq
            bestQuestID = info.questID
        end
    end
    return bestQuestID
end

local function IsDustMothCollected(info)
    local questID = info and GetDustMothQuestIDForCoord(info.x, info.y)
    if not (questID and C_QuestLog) then
        return false
    end
    if C_QuestLog.IsQuestFlaggedCompletedOnAccount then
        return C_QuestLog.IsQuestFlaggedCompletedOnAccount(questID) and true or false
    end
    if C_QuestLog.IsQuestFlaggedCompleted then
        return C_QuestLog.IsQuestFlaggedCompleted(questID) and true or false
    end
    return false
end

local function HasMountRewardFromItem(itemID)
    if not (itemID and C_MountJournal and C_MountJournal.GetMountIDs and C_MountJournal.GetMountInfoByID) then
        return false
    end
    local rewardName = C_Item and C_Item.GetItemNameByID and C_Item.GetItemNameByID(itemID)
    if not rewardName or rewardName == "" then
        if C_Item and C_Item.RequestLoadItemDataByID then
            C_Item.RequestLoadItemDataByID(itemID)
        end
        return false
    end
    for _, journalID in ipairs(C_MountJournal.GetMountIDs() or {}) do
        local name, _, _, _, _, _, _, _, _, _, isCollected = C_MountJournal.GetMountInfoByID(journalID)
        if name == rewardName then
            return isCollected and true or false
        end
    end
    return false
end


function lv.InitAchievementsUI(env)
local LVWindow = env.LVWindow
local dashboardTab = env.dashboardTab
local profitTab = env.profitTab
local instancesTab = env.instancesTab
local achievementsBtn = env.achievementsBtn
local factionsTab = env.factionsTab
local optionsTab = env.optionsTab
local currentMainView = (env.getCurrentMainView and env.getCurrentMainView()) or "dashboard"
local UIText = env.UIText or lv.UIText or function(key, fallback)
    return GetLocaleText(key, fallback)
end
local function GetTrackedAchievementEntriesUnavailableText(achievementID, fallback)
    return string.format(
        UIText("TEXT_TRACKED_ACHIEVEMENT_ENTRIES_UNAVAILABLE_FMT"),
        GetAchievementName(achievementID, fallback)
    )
end
local RefreshAchievementsView
local function SetDashboardContentVisible(visible)
    if env.setDashboardContentVisible then
        env.setDashboardContentVisible(visible)
    end
end

local function SetProfitContentVisible(visible)
    if env.setProfitContentVisible then
        env.setProfitContentVisible(visible)
    end
end
local function SetFactionCardsVisible(visible)
    if env.setFactionCardsVisible then
        env.setFactionCardsVisible(visible)
    end
end
local function GetFactionWeeklyWindow()
    if env.getFactionWeeklyWindow then
        return env.getFactionWeeklyWindow()
    end
    return nil
end
local AchievementView = CreateFrame("Frame", nil, LVWindow, "BackdropTemplate")
AchievementView:SetPoint("TOPLEFT", 35, -65)
AchievementView:SetPoint("BOTTOMRIGHT", -15, 25)
AchievementView:SetBackdrop({
    bgFile = "Interface\\Buttons\\WHITE8X8",
    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    edgeSize = 14,
})
lv.EnsureBorderStyle(AchievementView, "panel")
AchievementView:Hide()
lv.AchievementView = AchievementView

do
    local t = lv.GetTheme and lv.GetTheme()
    if t then
        AchievementView:SetBackdropColor(unpack(t.backgroundTransparent))
        lv.ApplyBorderStyle(AchievementView, "panel", t)
    end
end

local achievementsTitle = AchievementView:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
achievementsTitle:SetPoint("TOPLEFT", 18, -14)
achievementsTitle:SetText(UIText("TITLE_ACHIEVEMENTS"))

local achievementsSubtitle = AchievementView:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
achievementsSubtitle:SetPoint("TOPLEFT", 18, -38)
achievementsSubtitle:SetJustifyH("LEFT")
achievementsSubtitle:SetText(UIText("DESC_ACHIEVEMENTS"))

local achievementSubView = "home"
local achievementHomeSection = "trackers"
local achievementReturnSection = "trackers"

local achievementHome = CreateFrame("Frame", nil, AchievementView)
achievementHome:SetPoint("TOPLEFT", 0, 0)
achievementHome:SetPoint("BOTTOMRIGHT", 0, 0)
local home = {}

home.sectionNav = CreateFrame("Frame", nil, achievementHome)
home.sectionNav:SetPoint("TOPLEFT", 18, -68)
home.sectionNav:SetSize(330, 34)
home.sectionButtons = {}
for i, info in ipairs({
    { key = "trackers", label = "TAB_TRACKERS" },
    { key = "meta", label = "TAB_META_ACHIEVEMENTS" },
}) do
    local btn = CreateFrame("Button", nil, home.sectionNav, "BackdropTemplate")
    btn:SetSize(info.key == "trackers" and 120 or 178, 28)
    btn:SetPoint("LEFT", i == 1 and home.sectionNav or home.sectionButtons[i - 1], i == 1 and "LEFT" or "RIGHT", i == 1 and 0 or 8, 0)
    btn:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        edgeSize = 10,
        insets = { left = 2, right = 2, top = 2, bottom = 2 },
    })
    btn.Text = btn:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    btn.Text:SetPoint("CENTER")
    btn.Text:SetText(UIText(info.label))
    btn.sectionKey = info.key
    home.sectionButtons[i] = btn
end

home.trackersContent = CreateFrame("Frame", nil, achievementHome)
home.trackersContent:SetAllPoints(achievementHome)
home.metaContent = CreateFrame("Frame", nil, achievementHome)
home.metaContent:SetAllPoints(achievementHome)

home.treasureLaunchBtn = CreateFrame("Button", nil, home.trackersContent, "BackdropTemplate")
home.treasureLaunchBtn:SetSize(220, 34)
home.treasureLaunchBtn:SetPoint("TOPLEFT", 18, -118)
home.treasureLaunchBtn:SetBackdrop({
    bgFile = "Interface\\Buttons\\WHITE8X8",
    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    edgeSize = 12,
    insets = { left = 3, right = 3, top = 3, bottom = 3 }
})
home.treasureLaunchBtn.Text = home.treasureLaunchBtn:CreateFontString(nil, "OVERLAY", "GameFontNormal")
home.treasureLaunchBtn.Text:SetPoint("CENTER")
home.treasureLaunchBtn.Text:SetText(UIText("Treasures of Midnight"))
if lv.ApplyLocaleFont then
    lv.ApplyLocaleFont(home.treasureLaunchBtn.Text, 11)
end

home.treasureLaunchNote = home.trackersContent:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
home.treasureLaunchNote:SetPoint("TOPLEFT", home.treasureLaunchBtn, "BOTTOMLEFT", 2, -10)
home.treasureLaunchNote:SetPoint("TOPRIGHT", home.treasureLaunchBtn, "BOTTOMRIGHT", -2, -10)
home.treasureLaunchNote:SetJustifyH("LEFT")
home.treasureLaunchNote:SetWordWrap(true)
home.treasureLaunchNote:SetText("|cffb8b8b8" .. UIText("TEXT_MIDNIGHT_TREASURES_TRACKER_DESCRIPTION") .. "|r")

home.glyphHunterLaunchBtn = CreateFrame("Button", nil, home.trackersContent, "BackdropTemplate")
home.glyphHunterLaunchBtn:SetSize(220, 34)
home.glyphHunterLaunchBtn:SetPoint("TOPLEFT", home.treasureLaunchNote, "BOTTOMLEFT", 0, -22)
home.glyphHunterLaunchBtn:SetBackdrop({
    bgFile = "Interface\\Buttons\\WHITE8X8",
    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    edgeSize = 12,
    insets = { left = 3, right = 3, top = 3, bottom = 3 }
})
home.glyphHunterLaunchBtn.Text = home.glyphHunterLaunchBtn:CreateFontString(nil, "OVERLAY", "GameFontNormal")
home.glyphHunterLaunchBtn.Text:SetPoint("CENTER")
home.glyphHunterLaunchBtn.Text:SetText(GetAchievementName(ACH.MIDNIGHT_GLYPH_HUNTER, UIText("BUTTON_MIDNIGHT_GLYPH_HUNTER")))
if lv.ApplyLocaleFont then
    lv.ApplyLocaleFont(home.glyphHunterLaunchBtn.Text, 11)
end

home.glyphRewardIcon = home.trackersContent:CreateTexture(nil, "ARTWORK")
home.glyphRewardIcon:SetSize(18, 18)
home.glyphRewardIcon:SetPoint("TOPLEFT", home.glyphHunterLaunchBtn, "BOTTOMLEFT", 2, -10)
if C_Item and C_Item.GetItemIconByID then
    home.glyphRewardIcon:SetTexture(C_Item.GetItemIconByID(ACH.REWARD_ITEM.CRIMSON_DRAGONHAWK))
end

home.glyphRewardText = home.trackersContent:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
home.glyphRewardText:SetPoint("LEFT", home.glyphRewardIcon, "RIGHT", 6, 0)
home.glyphRewardText:SetJustifyH("LEFT")
home.glyphRewardText:SetText(string.format("%s: |cffff8040%s|r", UIText("LABEL_REWARD"), lv.GetLocalizedItemNameByID(ACH.REWARD_ITEM.CRIMSON_DRAGONHAWK, GetLocaleText("LABEL_UNKNOWN", "Unknown"))))

home.glyphRewardNote = home.trackersContent:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
home.glyphRewardNote:SetPoint("TOPLEFT", home.glyphRewardIcon, "BOTTOMLEFT", 0, -4)
home.glyphRewardNote:SetPoint("RIGHT", home.glyphHunterLaunchBtn, "RIGHT", -2, 0)
home.glyphRewardNote:SetJustifyH("LEFT")
home.glyphRewardNote:SetWordWrap(true)
home.glyphRewardNote:SetText("|cffb8b8b8" .. UIText("DESC_GLYPH_REWARD") .. "|r")

home.delverLaunchBtn = CreateFrame("Button", nil, home.trackersContent, "BackdropTemplate")
home.delverLaunchBtn:SetSize(220, 34)
home.delverLaunchBtn:SetPoint("TOPLEFT", home.glyphRewardNote, "BOTTOMLEFT", 0, -22)
home.delverLaunchBtn:SetBackdrop({
    bgFile = "Interface\\Buttons\\WHITE8X8",
    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    edgeSize = 12,
    insets = { left = 3, right = 3, top = 3, bottom = 3 }
})
home.delverLaunchBtn.Text = home.delverLaunchBtn:CreateFontString(nil, "OVERLAY", "GameFontNormal")
home.delverLaunchBtn.Text:SetPoint("CENTER")
home.delverLaunchBtn.Text:SetText(UIText("Glory of the Midnight Delver"))
if lv.ApplyLocaleFont then
    lv.ApplyLocaleFont(home.delverLaunchBtn.Text, 11)
end

home.delverRewardIcon = home.trackersContent:CreateTexture(nil, "ARTWORK")
home.delverRewardIcon:SetSize(18, 18)
home.delverRewardIcon:SetPoint("TOPLEFT", home.delverLaunchBtn, "BOTTOMLEFT", 2, -10)
if C_Item and C_Item.GetItemIconByID then
    home.delverRewardIcon:SetTexture(C_Item.GetItemIconByID(ACH.REWARD_ITEM.GIGANTO_MANIS))
end

home.delverRewardText = home.trackersContent:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
home.delverRewardText:SetPoint("LEFT", home.delverRewardIcon, "RIGHT", 6, 0)
home.delverRewardText:SetJustifyH("LEFT")
home.delverRewardText:SetText(string.format("%s: |cffff8040%s|r", UIText("LABEL_REWARD"), lv.GetLocalizedItemNameByID(ACH.REWARD_ITEM.GIGANTO_MANIS, GetLocaleText("LABEL_UNKNOWN", "Unknown"))))

home.delverRewardNote = home.trackersContent:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
home.delverRewardNote:SetPoint("TOPLEFT", home.delverRewardIcon, "BOTTOMLEFT", 0, -4)
home.delverRewardNote:SetPoint("RIGHT", home.delverLaunchBtn, "RIGHT", -2, 0)
home.delverRewardNote:SetJustifyH("LEFT")
home.delverRewardNote:SetWordWrap(true)
home.delverRewardNote:SetText("|cffb8b8b8" .. UIText("TEXT_DELVER_MOUNT_REWARD_REQUIREMENT") .. "|r")

local function CreateAchievementLaunchButton(parent, anchorTarget, offsetY, text)
    local btn = CreateFrame("Button", nil, parent, "BackdropTemplate")
    btn:SetSize(220, 34)
    btn:SetPoint("TOPLEFT", anchorTarget, "BOTTOMLEFT", 0, offsetY)
    btn:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        edgeSize = 12,
        insets = { left = 3, right = 3, top = 3, bottom = 3 }
    })
    btn.Text = btn:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    btn.Text:SetPoint("CENTER")
    btn.Text:SetText(text)
    if lv.ApplyLocaleFont then
        lv.ApplyLocaleFont(btn.Text, 11)
    end
    return btn
end

local function CreateAchievementLaunchNote(parent, anchorTarget, text)
    local note = parent:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    note:SetPoint("TOPLEFT", anchorTarget, "BOTTOMLEFT", 2, -10)
    note:SetPoint("TOPRIGHT", anchorTarget, "BOTTOMRIGHT", -2, -10)
    note:SetJustifyH("LEFT")
    note:SetWordWrap(true)
    note:SetText(text)
    return note
end

local function CreateAchievementChoiceButton(parent, achievementID, yOffset, onSelect)
    local btn = CreateFrame("Button", nil, parent, "BackdropTemplate")
    btn:SetSize(410, 22)
    btn:SetPoint("TOPLEFT", 0, yOffset)
    btn:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        edgeSize = 10,
        insets = { left = 2, right = 2, top = 2, bottom = 2 }
    })
    btn.Text = btn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    btn.Text:SetPoint("LEFT", 8, 0)
    btn.Text:SetJustifyH("LEFT")
    btn.achievementID = achievementID
    btn:SetScript("OnClick", function(self)
        onSelect(self.achievementID)
    end)
    btn:SetScript("OnEnter", function(self)
        local t = lv.GetTheme()
        self:SetBackdropBorderColor(unpack(t.borderHover))
        self:SetBackdropColor(unpack(t.buttonBgHover))
        self.Text:SetTextColor(unpack(t.textPrimary))
    end)
    btn:SetScript("OnLeave", function()
        RefreshAchievementsView()
    end)
    return btn
end

local function CreateAchievementRewardDisplay(parent, yOffset)
    local reward = {}
    reward.icon = parent:CreateTexture(nil, "ARTWORK")
    reward.icon:SetSize(32, 32)
    reward.icon:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, yOffset)
    reward.icon:Hide()

    reward.label = parent:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    reward.label:SetPoint("LEFT", reward.icon, "RIGHT", 6, 0)
    reward.label:SetPoint("RIGHT", parent, "RIGHT", -12, 0)
    reward.label:SetJustifyH("LEFT")
    reward.label:SetWordWrap(true)
    reward.label:Hide()

    reward.button = CreateFrame("Button", nil, parent)
    reward.button:SetPoint("TOPLEFT", reward.icon, "TOPLEFT", -2, 2)
    reward.button:SetPoint("BOTTOMRIGHT", reward.label, "BOTTOMRIGHT", 2, -2)
    reward.button:Hide()

    return reward
end

home.peaksLaunchBtn = CreateAchievementLaunchButton(
    home.trackersContent,
    home.delverRewardNote,
    -22,
    GetAchievementName(ACH.MIDNIGHT_HIGHEST_PEAKS, UIText("Midnight, the Highest Peaks"))
)
home.peaksLaunchNote = CreateAchievementLaunchNote(
    home.trackersContent,
    home.peaksLaunchBtn,
    "|cffb8b8b8" .. UIText("TEXT_MIDNIGHT_PEAKS_TRACKER_DESCRIPTION") .. "|r"
)

home.raresLaunchBtn = CreateAchievementLaunchButton(
    home.trackersContent,
    home.peaksLaunchNote,
    -22,
    UIText("Rares of Midnight")
)
home.raresLaunchNote = CreateAchievementLaunchNote(
    home.trackersContent,
    home.raresLaunchBtn,
    "|cffb8b8b8" .. UIText("TEXT_MIDNIGHT_RARES_TRACKER_DESCRIPTION") .. "|r"
)

home.loreLaunchBtn = CreateAchievementLaunchButton(
    home.trackersContent,
    home.raresLaunchNote,
    -22,
    GetAchievementName(ACH.STUDENT_OF_HISSSTORY, "Student of Hissstory")
)
home.loreLaunchNote = CreateAchievementLaunchNote(
    home.trackersContent,
    home.loreLaunchBtn,
    "|cffb8b8b8" .. UIText("TEXT_COILED_ISLE_LORE_INSTRUCTION") .. "|r"
)
if not ACH.STUDENT_OF_HISSSTORY_CONFIG.available then
    home.loreLaunchBtn:Hide()
    home.loreLaunchNote:Hide()
end

home.ulatekLaunchBtn = CreateAchievementLaunchButton(home.metaContent, home.loreLaunchNote, -22, GetAchievementName(63639, "Ula'tek Uncoiled"))
home.ulatekLaunchNote = CreateAchievementLaunchNote(home.metaContent, home.ulatekLaunchBtn, "|cffb8b8b8" .. UIText("TEXT_COILED_ISLE_META_INSTRUCTION") .. "|r")
home.ulatekLaunchMetaOverlay = CreateMetaAchievementHomeOverlay(home.metaContent, home.ulatekLaunchBtn, home.ulatekLaunchNote)
home.assaultVaultLaunchBtn = CreateAchievementLaunchButton(home.trackersContent, home.loreLaunchNote, -22, GetAchievementName(63630, "Assault the Vault"))
home.assaultVaultLaunchNote = CreateAchievementLaunchNote(home.trackersContent, home.assaultVaultLaunchBtn, "|cffb8b8b8" .. UIText("TEXT_ATALUTEK_META_INSTRUCTION") .. "|r")
home.honoredDeadLaunchBtn = CreateAchievementLaunchButton(home.trackersContent, home.assaultVaultLaunchNote, -22, GetAchievementName(ACH.HONORED_DEAD_CONFIG.id, ACH.HONORED_DEAD_CONFIG.name))
home.honoredDeadLaunchNote = CreateAchievementLaunchNote(home.trackersContent, home.honoredDeadLaunchBtn, "|cffb8b8b8" .. UIText(ACH.HONORED_DEAD_CONFIG.description) .. "|r")
if not ACH.META_12_1.available then
    home.ulatekLaunchBtn:Hide(); home.ulatekLaunchNote:Hide()
    home.assaultVaultLaunchBtn:Hide(); home.assaultVaultLaunchNote:Hide()
end
if not ACH.HONORED_DEAD_CONFIG.available then
    home.honoredDeadLaunchBtn:Hide(); home.honoredDeadLaunchNote:Hide()
end

home.everPaintingLaunchBtn = CreateAchievementLaunchButton(
    achievementHome,
    home.raresLaunchNote,
    -22,
    GetAchievementName(ACH.EVER_PAINTING, UIText("Ever-Painting"))
)
home.everPaintingLaunchNote = CreateAchievementLaunchNote(
    achievementHome,
    home.everPaintingLaunchBtn,
    "|cffb8b8b8" .. UIText("TEXT_EVER_PAINTING_TRACKER_PLACEHOLDER") .. "|r"
)
home.everPaintingLaunchBtn:Hide()
home.everPaintingLaunchNote:Hide()

home.runestoneRushLaunchBtn = CreateAchievementLaunchButton(
    achievementHome,
    home.everPaintingLaunchNote,
    -22,
    GetAchievementName(ACH.RUNESTONE_RUSH, UIText("Runestone Rush"))
)
home.runestoneRushLaunchNote = CreateAchievementLaunchNote(
    achievementHome,
    home.runestoneRushLaunchBtn,
    "|cffb8b8b8" .. UIText("TEXT_RUNESTONE_RUSH_TRACKER_PLACEHOLDER") .. "|r"
)
home.runestoneRushLaunchBtn:Hide()
home.runestoneRushLaunchNote:Hide()

home.partyMustGoOnLaunchBtn = CreateAchievementLaunchButton(
    achievementHome,
    home.runestoneRushLaunchNote,
    -22,
    GetAchievementName(ACH.THE_PARTY_MUST_GO_ON, UIText("The Party Must Go On"))
)
home.partyMustGoOnLaunchNote = CreateAchievementLaunchNote(
    achievementHome,
    home.partyMustGoOnLaunchBtn,
    "|cffb8b8b8" .. UIText("TEXT_PARTY_TRACKER_PLACEHOLDER") .. "|r"
)
home.partyMustGoOnLaunchBtn:Hide()
home.partyMustGoOnLaunchNote:Hide()

home.exploreEversongLaunchBtn = CreateAchievementLaunchButton(
    achievementHome,
    home.raresLaunchNote,
    -22,
    GetAchievementName(ACH.EXPLORE_EVERSONG_WOODS, UIText("Explore Eversong Woods"))
)
home.exploreEversongLaunchNote = CreateAchievementLaunchNote(
    achievementHome,
    home.exploreEversongLaunchBtn,
    "|cffb8b8b8" .. UIText("TEXT_EXPLORE_EVERSONG_TRACKER_PLACEHOLDER") .. "|r"
)
home.exploreEversongLaunchBtn:ClearAllPoints()
home.exploreEversongLaunchBtn:SetPoint("TOPLEFT", home.treasureLaunchBtn, "TOPRIGHT", 40, 56)
home.exploreEversongLaunchBtn:Hide()
home.exploreEversongLaunchNote:Hide()

home.foreverSongLaunchBtn = CreateAchievementLaunchButton(
    achievementHome,
    home.treasureLaunchNote,
    -22,
    GetAchievementName(ACH.FOREVER_SONG, UIText("Forever Song"))
)
home.foreverSongLaunchNote = CreateAchievementLaunchNote(
    achievementHome,
    home.foreverSongLaunchBtn,
    "|cffb8b8b8" .. UIText("TEXT_EVERSONG_META_TRACKER_DESCRIPTION") .. "|r"
)
home.foreverSongLaunchBtn:ClearAllPoints()
home.foreverSongLaunchBtn:SetPoint("TOPLEFT", home.treasureLaunchBtn, "TOPRIGHT", 78, 0)
home.foreverSongLaunchNote:ClearAllPoints()
home.foreverSongLaunchNote:SetPoint("TOPLEFT", home.foreverSongLaunchBtn, "BOTTOMLEFT", 2, -10)
home.foreverSongLaunchNote:SetPoint("TOPRIGHT", home.foreverSongLaunchBtn, "BOTTOMRIGHT", -2, -10)

home.yellingIntoVoidstormLaunchBtn = CreateAchievementLaunchButton(
    achievementHome,
    home.foreverSongLaunchNote,
    -22,
    GetAchievementName(ACH.YELLING_INTO_THE_VOIDSTORM, UIText("Yelling into the Voidstorm"))
)
home.yellingIntoVoidstormLaunchNote = CreateAchievementLaunchNote(
    achievementHome,
    home.yellingIntoVoidstormLaunchBtn,
    "|cffb8b8b8" .. UIText("TEXT_VOIDSTORM_META_TRACKER_DESCRIPTION") .. "|r"
)
home.yellingIntoVoidstormLaunchBtn:ClearAllPoints()
home.yellingIntoVoidstormLaunchBtn:SetPoint("TOPLEFT", home.foreverSongLaunchNote, "BOTTOMLEFT", -2, -22)
home.yellingIntoVoidstormLaunchNote:ClearAllPoints()
home.yellingIntoVoidstormLaunchNote:SetPoint("TOPLEFT", home.yellingIntoVoidstormLaunchBtn, "BOTTOMLEFT", 2, -10)
home.yellingIntoVoidstormLaunchNote:SetPoint("TOPRIGHT", home.yellingIntoVoidstormLaunchBtn, "BOTTOMRIGHT", -2, -10)

home.makingAnAmaniLaunchBtn = CreateAchievementLaunchButton(
    achievementHome,
    home.yellingIntoVoidstormLaunchNote,
    -22,
    GetAchievementName(ACH.MAKING_AN_AMANI_OUT_OF_YOU, UIText("Making an Amani Out of You"))
)
home.makingAnAmaniLaunchNote = CreateAchievementLaunchNote(
    achievementHome,
    home.makingAnAmaniLaunchBtn,
    "|cffb8b8b8" .. UIText("TEXT_ZULAMAN_META_TRACKER_DESCRIPTION") .. "|r"
)
home.makingAnAmaniLaunchBtn:ClearAllPoints()
home.makingAnAmaniLaunchBtn:SetPoint("TOPLEFT", home.yellingIntoVoidstormLaunchNote, "BOTTOMLEFT", -2, -22)
home.thatsAlnFolksLaunchBtn = CreateAchievementLaunchButton(
    achievementHome,
    home.makingAnAmaniLaunchNote,
    -22,
    GetAchievementName(ACH.THATS_ALN_FOLKS, UIText("That's Aln, Folks!"))
)
home.thatsAlnFolksLaunchNote = CreateAchievementLaunchNote(
    achievementHome,
    home.thatsAlnFolksLaunchBtn,
    "|cffb8b8b8" .. UIText("TEXT_HARANDAR_META_TRACKER_DESCRIPTION") .. "|r"
)
home.thatsAlnFolksLaunchBtn:ClearAllPoints()
home.thatsAlnFolksLaunchBtn:SetPoint("TOPLEFT", home.makingAnAmaniLaunchNote, "BOTTOMLEFT", -2, -22)

home.lightUpTheNightLaunchBtn = CreateAchievementLaunchButton(
    home.metaContent,
    home.thatsAlnFolksLaunchNote,
    -22,
    GetAchievementName(ACH.LIGHT_UP_THE_NIGHT, UIText("Light Up the Night"))
)
home.lightUpTheNightLaunchNote = CreateAchievementLaunchNote(
    home.metaContent,
    home.lightUpTheNightLaunchBtn,
    "|cffb8b8b8" .. UIText("TEXT_MIDNIGHT_ZONE_META_REWARD_REQUIREMENT") .. "|r"
)
home.lightUpTheNightLaunchBtn:ClearAllPoints()
home.lightUpTheNightLaunchBtn:SetPoint("TOPLEFT", home.treasureLaunchBtn, "TOPRIGHT", 78, 0)
home.lightUpTheNightLaunchBtn:SetSize(220, 34)
home.lightUpTheNightLaunchNote:ClearAllPoints()
home.lightUpTheNightLaunchNote:SetPoint("TOPLEFT", home.lightUpTheNightLaunchBtn, "BOTTOMLEFT", 2, -10)
home.lightUpTheNightLaunchNote:SetPoint("TOPRIGHT", home.lightUpTheNightLaunchBtn, "BOTTOMRIGHT", -2, -10)
home.lightUpTheNightLaunchNote:SetJustifyH("LEFT")
home.lightUpTheNightMetaOverlay = CreateMetaAchievementHomeOverlay(home.metaContent, home.lightUpTheNightLaunchBtn, home.lightUpTheNightLaunchNote)
home.foreverSongLaunchBtn:Hide()
home.foreverSongLaunchNote:Hide()
home.yellingIntoVoidstormLaunchBtn:Hide()
home.yellingIntoVoidstormLaunchNote:Hide()
home.makingAnAmaniLaunchBtn:Hide()
home.makingAnAmaniLaunchNote:Hide()
home.thatsAlnFolksLaunchBtn:Hide()
home.thatsAlnFolksLaunchNote:Hide()
do
    local t = lv.GetTheme and lv.GetTheme()
    if t then
        home.treasureLaunchBtn:SetBackdropColor(unpack(t.buttonBgAlt or t.buttonBg))
        home.treasureLaunchBtn:SetBackdropBorderColor(unpack(t.borderPrimary))
        home.treasureLaunchBtn.Text:SetTextColor(unpack(t.textPrimary))
        home.glyphHunterLaunchBtn:SetBackdropColor(unpack(t.buttonBgAlt or t.buttonBg))
        home.glyphHunterLaunchBtn:SetBackdropBorderColor(unpack(t.borderPrimary))
        home.glyphHunterLaunchBtn.Text:SetTextColor(unpack(t.textPrimary))
        home.peaksLaunchBtn:SetBackdropColor(unpack(t.buttonBgAlt or t.buttonBg))
        home.peaksLaunchBtn:SetBackdropBorderColor(unpack(t.borderPrimary))
        home.peaksLaunchBtn.Text:SetTextColor(unpack(t.textPrimary))
        home.raresLaunchBtn:SetBackdropColor(unpack(t.buttonBgAlt or t.buttonBg))
        home.raresLaunchBtn:SetBackdropBorderColor(unpack(t.borderPrimary))
        home.raresLaunchBtn.Text:SetTextColor(unpack(t.textPrimary))
        home.loreLaunchBtn:SetBackdropColor(unpack(t.buttonBgAlt or t.buttonBg))
        home.loreLaunchBtn:SetBackdropBorderColor(unpack(t.borderPrimary))
        home.loreLaunchBtn.Text:SetTextColor(unpack(t.textPrimary))
        for _, btn in ipairs({ home.ulatekLaunchBtn, home.assaultVaultLaunchBtn }) do
            btn:SetBackdropColor(unpack(t.buttonBgAlt or t.buttonBg)); btn:SetBackdropBorderColor(unpack(t.borderPrimary)); btn.Text:SetTextColor(unpack(t.textPrimary))
        end
        home.everPaintingLaunchBtn:SetBackdropColor(unpack(t.buttonBgAlt or t.buttonBg))
        home.everPaintingLaunchBtn:SetBackdropBorderColor(unpack(t.borderPrimary))
        home.everPaintingLaunchBtn.Text:SetTextColor(unpack(t.textPrimary))
        home.runestoneRushLaunchBtn:SetBackdropColor(unpack(t.buttonBgAlt or t.buttonBg))
        home.runestoneRushLaunchBtn:SetBackdropBorderColor(unpack(t.borderPrimary))
        home.runestoneRushLaunchBtn.Text:SetTextColor(unpack(t.textPrimary))
        home.partyMustGoOnLaunchBtn:SetBackdropColor(unpack(t.buttonBgAlt or t.buttonBg))
        home.partyMustGoOnLaunchBtn:SetBackdropBorderColor(unpack(t.borderPrimary))
        home.partyMustGoOnLaunchBtn.Text:SetTextColor(unpack(t.textPrimary))
        home.exploreEversongLaunchBtn:SetBackdropColor(unpack(t.buttonBgAlt or t.buttonBg))
        home.exploreEversongLaunchBtn:SetBackdropBorderColor(unpack(t.borderPrimary))
        home.exploreEversongLaunchBtn.Text:SetTextColor(unpack(t.textPrimary))
        home.foreverSongLaunchBtn:SetBackdropColor(unpack(t.buttonBgAlt or t.buttonBg))
        home.foreverSongLaunchBtn:SetBackdropBorderColor(unpack(t.borderPrimary))
        home.foreverSongLaunchBtn.Text:SetTextColor(unpack(t.textPrimary))
        home.yellingIntoVoidstormLaunchBtn:SetBackdropColor(unpack(t.buttonBgAlt or t.buttonBg))
        home.yellingIntoVoidstormLaunchBtn:SetBackdropBorderColor(unpack(t.borderPrimary))
        home.yellingIntoVoidstormLaunchBtn.Text:SetTextColor(unpack(t.textPrimary))
        home.makingAnAmaniLaunchBtn:SetBackdropColor(unpack(t.buttonBgAlt or t.buttonBg))
        home.makingAnAmaniLaunchBtn:SetBackdropBorderColor(unpack(t.borderPrimary))
        home.makingAnAmaniLaunchBtn.Text:SetTextColor(unpack(t.textPrimary))
        home.thatsAlnFolksLaunchBtn:SetBackdropColor(unpack(t.buttonBgAlt or t.buttonBg))
        home.thatsAlnFolksLaunchBtn:SetBackdropBorderColor(unpack(t.borderPrimary))
        home.thatsAlnFolksLaunchBtn.Text:SetTextColor(unpack(t.textPrimary))
        home.lightUpTheNightLaunchBtn:SetBackdropColor(unpack(t.buttonBgAlt or t.buttonBg))
        home.lightUpTheNightLaunchBtn:SetBackdropBorderColor(unpack(t.borderPrimary))
        home.lightUpTheNightLaunchBtn.Text:SetTextColor(unpack(t.textPrimary))
    end
end

home.treasureLaunchBtn:SetScript("OnEnter", function(self)
    local t = lv.GetTheme()
    self:SetBackdropBorderColor(unpack(t.borderHover))
    self:SetBackdropColor(unpack(t.buttonBgHover))
    self.Text:SetTextColor(unpack(t.textPrimary))
end)
home.treasureLaunchBtn:SetScript("OnLeave", function(self)
    local t = lv.GetTheme()
    self:SetBackdropBorderColor(unpack(t.borderPrimary))
    self:SetBackdropColor(unpack(t.buttonBgAlt or t.buttonBg))
    self.Text:SetTextColor(unpack(t.textPrimary))
end)

home.glyphHunterLaunchBtn:SetScript("OnEnter", function(self)
    local t = lv.GetTheme()
    self:SetBackdropBorderColor(unpack(t.borderHover))
    self:SetBackdropColor(unpack(t.buttonBgHover))
    self.Text:SetTextColor(unpack(t.textPrimary))
end)
home.glyphHunterLaunchBtn:SetScript("OnLeave", function(self)
    local t = lv.GetTheme()
    self:SetBackdropBorderColor(unpack(t.borderPrimary))
    self:SetBackdropColor(unpack(t.buttonBgAlt or t.buttonBg))
    self.Text:SetTextColor(unpack(t.textPrimary))
end)

home.delverLaunchBtn:SetScript("OnEnter", function(self)
    local t = lv.GetTheme()
    self:SetBackdropBorderColor(unpack(t.borderHover))
    self:SetBackdropColor(unpack(t.buttonBgHover))
    self.Text:SetTextColor(unpack(t.textPrimary))
end)
home.delverLaunchBtn:SetScript("OnLeave", function(self)
    local t = lv.GetTheme()
    self:SetBackdropBorderColor(unpack(t.borderPrimary))
    self:SetBackdropColor(unpack(t.buttonBgAlt or t.buttonBg))
    self.Text:SetTextColor(unpack(t.textPrimary))
end)

home.peaksLaunchBtn:SetScript("OnEnter", function(self)
    local t = lv.GetTheme()
    self:SetBackdropBorderColor(unpack(t.borderHover))
    self:SetBackdropColor(unpack(t.buttonBgHover))
    self.Text:SetTextColor(unpack(t.textPrimary))
end)
home.peaksLaunchBtn:SetScript("OnLeave", function(self)
    local t = lv.GetTheme()
    self:SetBackdropBorderColor(unpack(t.borderPrimary))
    self:SetBackdropColor(unpack(t.buttonBgAlt or t.buttonBg))
    self.Text:SetTextColor(unpack(t.textPrimary))
end)

home.raresLaunchBtn:SetScript("OnEnter", function(self)
    local t = lv.GetTheme()
    self:SetBackdropBorderColor(unpack(t.borderHover))
    self:SetBackdropColor(unpack(t.buttonBgHover))
    self.Text:SetTextColor(unpack(t.textPrimary))
end)
home.raresLaunchBtn:SetScript("OnLeave", function(self)
    local t = lv.GetTheme()
    self:SetBackdropBorderColor(unpack(t.borderPrimary))
    self:SetBackdropColor(unpack(t.buttonBgAlt or t.buttonBg))
    self.Text:SetTextColor(unpack(t.textPrimary))
end)

home.loreLaunchBtn:SetScript("OnEnter", function(self)
    local t = lv.GetTheme()
    self:SetBackdropBorderColor(unpack(t.borderHover))
    self:SetBackdropColor(unpack(t.buttonBgHover))
    self.Text:SetTextColor(unpack(t.textPrimary))
end)
home.loreLaunchBtn:SetScript("OnLeave", function(self)
    local t = lv.GetTheme()
    self:SetBackdropBorderColor(unpack(t.borderPrimary))
    self:SetBackdropColor(unpack(t.buttonBgAlt or t.buttonBg))
    self.Text:SetTextColor(unpack(t.textPrimary))
end)
for _, btn in ipairs({ home.ulatekLaunchBtn, home.assaultVaultLaunchBtn }) do
    btn:SetScript("OnEnter", function(self) local t = lv.GetTheme(); self:SetBackdropBorderColor(unpack(t.borderHover)); self:SetBackdropColor(unpack(t.buttonBgHover)) end)
    btn:SetScript("OnLeave", function(self) local t = lv.GetTheme(); self:SetBackdropBorderColor(unpack(t.borderPrimary)); self:SetBackdropColor(unpack(t.buttonBgAlt or t.buttonBg)) end)
end

home.everPaintingLaunchBtn:SetScript("OnEnter", function(self)
    local t = lv.GetTheme()
    self:SetBackdropBorderColor(unpack(t.borderHover))
    self:SetBackdropColor(unpack(t.buttonBgHover))
    self.Text:SetTextColor(unpack(t.textPrimary))
end)
home.everPaintingLaunchBtn:SetScript("OnLeave", function(self)
    local t = lv.GetTheme()
    self:SetBackdropBorderColor(unpack(t.borderPrimary))
    self:SetBackdropColor(unpack(t.buttonBgAlt or t.buttonBg))
    self.Text:SetTextColor(unpack(t.textPrimary))
end)

home.runestoneRushLaunchBtn:SetScript("OnEnter", function(self)
    local t = lv.GetTheme()
    self:SetBackdropBorderColor(unpack(t.borderHover))
    self:SetBackdropColor(unpack(t.buttonBgHover))
    self.Text:SetTextColor(unpack(t.textPrimary))
end)
home.runestoneRushLaunchBtn:SetScript("OnLeave", function(self)
    local t = lv.GetTheme()
    self:SetBackdropBorderColor(unpack(t.borderPrimary))
    self:SetBackdropColor(unpack(t.buttonBgAlt or t.buttonBg))
    self.Text:SetTextColor(unpack(t.textPrimary))
end)

home.partyMustGoOnLaunchBtn:SetScript("OnEnter", function(self)
    local t = lv.GetTheme()
    self:SetBackdropBorderColor(unpack(t.borderHover))
    self:SetBackdropColor(unpack(t.buttonBgHover))
    self.Text:SetTextColor(unpack(t.textPrimary))
end)
home.partyMustGoOnLaunchBtn:SetScript("OnLeave", function(self)
    local t = lv.GetTheme()
    self:SetBackdropBorderColor(unpack(t.borderPrimary))
    self:SetBackdropColor(unpack(t.buttonBgAlt or t.buttonBg))
    self.Text:SetTextColor(unpack(t.textPrimary))
end)

home.exploreEversongLaunchBtn:SetScript("OnEnter", function(self)
    local t = lv.GetTheme()
    self:SetBackdropBorderColor(unpack(t.borderHover))
    self:SetBackdropColor(unpack(t.buttonBgHover))
    self.Text:SetTextColor(unpack(t.textPrimary))
end)
home.exploreEversongLaunchBtn:SetScript("OnLeave", function(self)
    local t = lv.GetTheme()
    self:SetBackdropBorderColor(unpack(t.borderPrimary))
    self:SetBackdropColor(unpack(t.buttonBgAlt or t.buttonBg))
    self.Text:SetTextColor(unpack(t.textPrimary))
end)

home.foreverSongLaunchBtn:SetScript("OnEnter", function(self)
    local t = lv.GetTheme()
    self:SetBackdropBorderColor(unpack(t.borderHover))
    self:SetBackdropColor(unpack(t.buttonBgHover))
    self.Text:SetTextColor(unpack(t.textPrimary))
end)
home.foreverSongLaunchBtn:SetScript("OnLeave", function(self)
    local t = lv.GetTheme()
    self:SetBackdropBorderColor(unpack(t.borderPrimary))
    self:SetBackdropColor(unpack(t.buttonBgAlt or t.buttonBg))
    self.Text:SetTextColor(unpack(t.textPrimary))
end)

home.yellingIntoVoidstormLaunchBtn:SetScript("OnEnter", function(self)
    local t = lv.GetTheme()
    self:SetBackdropBorderColor(unpack(t.borderHover))
    self:SetBackdropColor(unpack(t.buttonBgHover))
    self.Text:SetTextColor(unpack(t.textPrimary))
end)
home.yellingIntoVoidstormLaunchBtn:SetScript("OnLeave", function(self)
    local t = lv.GetTheme()
    self:SetBackdropBorderColor(unpack(t.borderPrimary))
    self:SetBackdropColor(unpack(t.buttonBgAlt or t.buttonBg))
    self.Text:SetTextColor(unpack(t.textPrimary))
end)

home.makingAnAmaniLaunchBtn:SetScript("OnEnter", function(self)
    local t = lv.GetTheme()
    self:SetBackdropBorderColor(unpack(t.borderHover))
    self:SetBackdropColor(unpack(t.buttonBgHover))
    self.Text:SetTextColor(unpack(t.textPrimary))
end)
home.makingAnAmaniLaunchBtn:SetScript("OnLeave", function(self)
    local t = lv.GetTheme()
    self:SetBackdropBorderColor(unpack(t.borderPrimary))
    self:SetBackdropColor(unpack(t.buttonBgAlt or t.buttonBg))
    self.Text:SetTextColor(unpack(t.textPrimary))
end)
home.thatsAlnFolksLaunchBtn:SetScript("OnEnter", function(self)
    local t = lv.GetTheme()
    self:SetBackdropBorderColor(unpack(t.borderHover))
    self:SetBackdropColor(unpack(t.buttonBgHover))
    self.Text:SetTextColor(unpack(t.textPrimary))
end)
home.thatsAlnFolksLaunchBtn:SetScript("OnLeave", function(self)
    local t = lv.GetTheme()
    self:SetBackdropBorderColor(unpack(t.borderPrimary))
    self:SetBackdropColor(unpack(t.buttonBgAlt or t.buttonBg))
    self.Text:SetTextColor(unpack(t.textPrimary))
end)

home.lightUpTheNightLaunchBtn:SetScript("OnEnter", function(self)
    local t = lv.GetTheme()
    self:SetBackdropBorderColor(unpack(t.borderHover))
    self:SetBackdropColor(unpack(t.buttonBgHover))
    self.Text:SetTextColor(unpack(t.textPrimary))
end)
home.lightUpTheNightLaunchBtn:SetScript("OnLeave", function(self)
    local t = lv.GetTheme()
    self:SetBackdropBorderColor(unpack(t.borderPrimary))
    self:SetBackdropColor(unpack(t.buttonBgAlt or t.buttonBg))
    self.Text:SetTextColor(unpack(t.textPrimary))
end)

local glyphHunterBackBtn = CreateFrame("Button", nil, AchievementView, "BackdropTemplate")
glyphHunterBackBtn:SetSize(72, 22)
glyphHunterBackBtn:SetPoint("TOPRIGHT", -14, -12)
glyphHunterBackBtn:SetBackdrop({
    bgFile = "Interface\\Buttons\\WHITE8X8",
    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    edgeSize = 12,
    insets = { left = 3, right = 3, top = 3, bottom = 3 }
})
glyphHunterBackBtn.Text = glyphHunterBackBtn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
glyphHunterBackBtn.Text:SetPoint("CENTER")
glyphHunterBackBtn.Text:SetText(UIText("BUTTON_BACK"))
glyphHunterBackBtn:Hide()
do
    local t = lv.GetTheme and lv.GetTheme()
    if t then
        glyphHunterBackBtn:SetBackdropColor(unpack(t.buttonBgAlt or t.buttonBg))
        glyphHunterBackBtn:SetBackdropBorderColor(unpack(t.borderPrimary))
        glyphHunterBackBtn.Text:SetTextColor(unpack(t.textPrimary))
    end
end
glyphHunterBackBtn:SetScript("OnEnter", function(self)
    local t = lv.GetTheme()
    self:SetBackdropBorderColor(unpack(t.borderHover))
    self:SetBackdropColor(unpack(t.buttonBgHover))
    self.Text:SetTextColor(unpack(t.textPrimary))
end)
glyphHunterBackBtn:SetScript("OnLeave", function(self)
    local t = lv.GetTheme()
    self:SetBackdropBorderColor(unpack(t.borderPrimary))
    self:SetBackdropColor(unpack(t.buttonBgAlt or t.buttonBg))
    self.Text:SetTextColor(unpack(t.textPrimary))
end)

local treasureView, treasureSummary, treasureDetailTitle, treasureRewardText, treasureRewardIcon, treasureRewardLabel, treasureRewardButton, treasureCriteriaRows, treasureAchievementButtons, treasureSelectedAchievementID, treasureButtons, treasureStepButtons, treasureSelectedEntry, treasureCollapseCooldownIndex, treasureCollapseCooldownUntil
local delverView, delverSummary, delverCriteriaTitle, delverCriteriaRows, delverAchievementButtons, delverSelectedAchievementID, delverDetailTitle
local peaksView, peaksSummary, peaksRewardIcon, peaksRewardLabel, peaksRewardButton, peaksCriteriaTitle, peaksCriteriaRows, peaksAchievementButtons, peaksSelectedAchievementID, peaksDetailTitle
local rares = {}
local everPainting = {}
local runestoneRush = {}
local partyMustGoOn = {}
local exploreEversong = {}
local foreverSong = {}
local lightUpTheNight = {}
local yellingIntoVoidstorm = {}
local exploreVoidstorm = {}
local thrillOfTheChase = {}
local aSingularProblem = {}
local makingAnAmaniOutOfYou = {}
local thatsAlnFolks = {}
local exploreZulaman = {}
local exploreHarandar = {}
local abundanceProsperous = {}
local altarOfBlessings = {}
local noTimeToPaws = {}
local fromTheCradleToTheGrave = {}
local chroniclerOfTheHaranir = {}
local studentOfHissstory = {}
local meta121 = { parentIndex = nil, childIndex = nil }
local legendsNeverDie = {}
local dustEmOff = {}
local dustEmOffSelectedGroup = 1
local function ApplyAchievementsTheme(theme)
    if not theme then return end
    AchievementView:SetBackdropColor(unpack(theme.backgroundTransparent))
    lv.ApplyBorderStyle(AchievementView, "panel", theme)
    achievementsTitle:SetTextColor(unpack(theme.textGold or theme.textPrimary))
    achievementsSubtitle:SetTextColor(unpack(theme.textSecondary))
    for _, btn in ipairs(home.sectionButtons or {}) do
        local selected = btn.sectionKey == achievementHomeSection
        btn:SetBackdropColor(unpack(selected and (theme.buttonBgHover or theme.buttonBg) or (theme.buttonBgAlt or theme.buttonBg)))
        btn:SetBackdropBorderColor(unpack(selected and (theme.borderHover or theme.borderPrimary) or theme.borderPrimary))
        btn.Text:SetTextColor(unpack(theme.textPrimary))
    end
    home.treasureLaunchBtn:SetBackdropColor(unpack(theme.buttonBgAlt or theme.buttonBg))
    home.treasureLaunchBtn:SetBackdropBorderColor(unpack(theme.borderPrimary))
    home.treasureLaunchBtn.Text:SetTextColor(unpack(theme.textPrimary))
    if home.treasureLaunchNote then home.treasureLaunchNote:SetTextColor(unpack(theme.textSecondary)) end
    home.glyphHunterLaunchBtn:SetBackdropColor(unpack(theme.buttonBgAlt or theme.buttonBg))
    home.glyphHunterLaunchBtn:SetBackdropBorderColor(unpack(theme.borderPrimary))
    home.glyphHunterLaunchBtn.Text:SetTextColor(unpack(theme.textPrimary))
    home.delverLaunchBtn:SetBackdropColor(unpack(theme.buttonBgAlt or theme.buttonBg))
    home.delverLaunchBtn:SetBackdropBorderColor(unpack(theme.borderPrimary))
    home.delverLaunchBtn.Text:SetTextColor(unpack(theme.textPrimary))
    if home.peaksLaunchBtn then
        home.peaksLaunchBtn:SetBackdropColor(unpack(theme.buttonBgAlt or theme.buttonBg))
        home.peaksLaunchBtn:SetBackdropBorderColor(unpack(theme.borderPrimary))
        home.peaksLaunchBtn.Text:SetTextColor(unpack(theme.textPrimary))
    end
    if home.peaksLaunchNote then home.peaksLaunchNote:SetTextColor(unpack(theme.textSecondary)) end
    if home.raresLaunchBtn then
        home.raresLaunchBtn:SetBackdropColor(unpack(theme.buttonBgAlt or theme.buttonBg))
        home.raresLaunchBtn:SetBackdropBorderColor(unpack(theme.borderPrimary))
        home.raresLaunchBtn.Text:SetTextColor(unpack(theme.textPrimary))
    end
    if home.raresLaunchNote then home.raresLaunchNote:SetTextColor(unpack(theme.textSecondary)) end
    for _, entry in ipairs({
        { button = home.loreLaunchBtn, note = home.loreLaunchNote },
        { button = home.ulatekLaunchBtn, note = home.ulatekLaunchNote },
        { button = home.assaultVaultLaunchBtn, note = home.assaultVaultLaunchNote },
        { button = home.honoredDeadLaunchBtn, note = home.honoredDeadLaunchNote },
    }) do
        if entry.button then
            entry.button:SetBackdropColor(unpack(theme.buttonBgAlt or theme.buttonBg))
            entry.button:SetBackdropBorderColor(unpack(theme.borderPrimary))
            entry.button.Text:SetTextColor(unpack(theme.textPrimary))
        end
        if entry.note then entry.note:SetTextColor(unpack(theme.textSecondary)) end
    end
    if home.everPaintingLaunchBtn then
        home.everPaintingLaunchBtn:SetBackdropColor(unpack(theme.buttonBgAlt or theme.buttonBg))
        home.everPaintingLaunchBtn:SetBackdropBorderColor(unpack(theme.borderPrimary))
        home.everPaintingLaunchBtn.Text:SetTextColor(unpack(theme.textPrimary))
    end
    if home.everPaintingLaunchNote then home.everPaintingLaunchNote:SetTextColor(unpack(theme.textSecondary)) end
    if home.runestoneRushLaunchBtn then
        home.runestoneRushLaunchBtn:SetBackdropColor(unpack(theme.buttonBgAlt or theme.buttonBg))
        home.runestoneRushLaunchBtn:SetBackdropBorderColor(unpack(theme.borderPrimary))
        home.runestoneRushLaunchBtn.Text:SetTextColor(unpack(theme.textPrimary))
    end
    if home.runestoneRushLaunchNote then home.runestoneRushLaunchNote:SetTextColor(unpack(theme.textSecondary)) end
    if home.partyMustGoOnLaunchBtn then
        home.partyMustGoOnLaunchBtn:SetBackdropColor(unpack(theme.buttonBgAlt or theme.buttonBg))
        home.partyMustGoOnLaunchBtn:SetBackdropBorderColor(unpack(theme.borderPrimary))
        home.partyMustGoOnLaunchBtn.Text:SetTextColor(unpack(theme.textPrimary))
    end
    if home.partyMustGoOnLaunchNote then home.partyMustGoOnLaunchNote:SetTextColor(unpack(theme.textSecondary)) end
    if home.exploreEversongLaunchBtn then
        home.exploreEversongLaunchBtn:SetBackdropColor(unpack(theme.buttonBgAlt or theme.buttonBg))
        home.exploreEversongLaunchBtn:SetBackdropBorderColor(unpack(theme.borderPrimary))
        home.exploreEversongLaunchBtn.Text:SetTextColor(unpack(theme.textPrimary))
    end
    if home.exploreEversongLaunchNote then home.exploreEversongLaunchNote:SetTextColor(unpack(theme.textSecondary)) end
    if home.foreverSongLaunchBtn then
        home.foreverSongLaunchBtn:SetBackdropColor(unpack(theme.buttonBgAlt or theme.buttonBg))
        home.foreverSongLaunchBtn:SetBackdropBorderColor(unpack(theme.borderPrimary))
        home.foreverSongLaunchBtn.Text:SetTextColor(unpack(theme.textPrimary))
    end
    if home.foreverSongLaunchNote then home.foreverSongLaunchNote:SetTextColor(unpack(theme.textSecondary)) end
    if home.yellingIntoVoidstormLaunchBtn then
        home.yellingIntoVoidstormLaunchBtn:SetBackdropColor(unpack(theme.buttonBgAlt or theme.buttonBg))
        home.yellingIntoVoidstormLaunchBtn:SetBackdropBorderColor(unpack(theme.borderPrimary))
        home.yellingIntoVoidstormLaunchBtn.Text:SetTextColor(unpack(theme.textPrimary))
    end
    if home.yellingIntoVoidstormLaunchNote then home.yellingIntoVoidstormLaunchNote:SetTextColor(unpack(theme.textSecondary)) end
    if home.makingAnAmaniLaunchBtn then
        home.makingAnAmaniLaunchBtn:SetBackdropColor(unpack(theme.buttonBgAlt or theme.buttonBg))
        home.makingAnAmaniLaunchBtn:SetBackdropBorderColor(unpack(theme.borderPrimary))
        home.makingAnAmaniLaunchBtn.Text:SetTextColor(unpack(theme.textPrimary))
    end
    if home.makingAnAmaniLaunchNote then home.makingAnAmaniLaunchNote:SetTextColor(unpack(theme.textSecondary)) end
    if home.thatsAlnFolksLaunchBtn then
        home.thatsAlnFolksLaunchBtn:SetBackdropColor(unpack(theme.buttonBgAlt or theme.buttonBg))
        home.thatsAlnFolksLaunchBtn:SetBackdropBorderColor(unpack(theme.borderPrimary))
        home.thatsAlnFolksLaunchBtn.Text:SetTextColor(unpack(theme.textPrimary))
    end
    if home.thatsAlnFolksLaunchNote then home.thatsAlnFolksLaunchNote:SetTextColor(unpack(theme.textSecondary)) end
    if home.lightUpTheNightLaunchBtn then
        home.lightUpTheNightLaunchBtn:SetBackdropColor(unpack(theme.buttonBgAlt or theme.buttonBg))
        home.lightUpTheNightLaunchBtn:SetBackdropBorderColor(unpack(theme.borderPrimary))
        home.lightUpTheNightLaunchBtn.Text:SetTextColor(unpack(theme.textPrimary))
    end
    if home.lightUpTheNightLaunchNote then home.lightUpTheNightLaunchNote:SetTextColor(unpack(theme.textSecondary)) end
    glyphHunterBackBtn:SetBackdropColor(unpack(theme.buttonBgAlt or theme.buttonBg))
    glyphHunterBackBtn:SetBackdropBorderColor(unpack(theme.borderPrimary))
    glyphHunterBackBtn.Text:SetTextColor(unpack(theme.textPrimary))
    if treasureSummary then treasureSummary:SetTextColor(unpack(theme.textSecondary)) end
    if treasureDetailTitle then treasureDetailTitle:SetTextColor(unpack(theme.textGold or theme.textPrimary)) end
    if treasureRewardText then treasureRewardText:SetTextColor(unpack(theme.textPrimary)) end
    if treasureRewardLabel then treasureRewardLabel:SetTextColor(unpack(theme.textPrimary)) end
    for _, btn in ipairs(treasureAchievementButtons or {}) do
        btn:SetBackdropColor(unpack(theme.buttonBgAlt or theme.buttonBg))
        btn:SetBackdropBorderColor(unpack(theme.borderPrimary))
        btn.Text:SetTextColor(unpack(theme.textPrimary))
    end
    for _, row in ipairs(treasureCriteriaRows or {}) do
        row:SetTextColor(unpack(theme.textPrimary))
    end
    for _, btn in ipairs(treasureButtons or {}) do
        btn:SetBackdropColor(unpack(theme.buttonBgAlt or theme.buttonBg))
        btn:SetBackdropBorderColor(unpack(theme.borderPrimary))
        btn.Text:SetTextColor(unpack(theme.textPrimary))
        if btn.rewardLabel then
            btn.rewardLabel:SetTextColor(unpack(theme.textSecondary))
        end
    end
    for _, btn in ipairs(treasureStepButtons or {}) do
        btn:SetBackdropColor(unpack(theme.dataBoxBgAlt or theme.dataBoxBg))
        btn:SetBackdropBorderColor(unpack(theme.borderPrimary))
        btn.Text:SetTextColor(unpack(theme.textPrimary))
    end
    delverSummary:SetTextColor(unpack(theme.textSecondary))
    delverCriteriaTitle:SetTextColor(unpack(theme.textGold or theme.textPrimary))
    delverDetailTitle:SetTextColor(unpack(theme.textGold or theme.textPrimary))
    for _, btn in ipairs(delverAchievementButtons or {}) do
        btn:SetBackdropColor(unpack(theme.buttonBgAlt or theme.buttonBg))
        btn:SetBackdropBorderColor(unpack(theme.borderPrimary))
        btn.Text:SetTextColor(unpack(theme.textPrimary))
    end
    for _, row in ipairs(delverCriteriaRows) do
        row:SetTextColor(unpack(theme.textPrimary))
    end
    if peaksSummary then peaksSummary:SetTextColor(unpack(theme.textSecondary)) end
    if peaksRewardLabel then peaksRewardLabel:SetTextColor(unpack(theme.textSecondary)) end
    if peaksCriteriaTitle then peaksCriteriaTitle:SetTextColor(unpack(theme.textGold or theme.textPrimary)) end
    if peaksDetailTitle then peaksDetailTitle:SetTextColor(unpack(theme.textGold or theme.textPrimary)) end
    for _, btn in ipairs(peaksAchievementButtons or {}) do
        btn:SetBackdropColor(unpack(theme.buttonBgAlt or theme.buttonBg))
        btn:SetBackdropBorderColor(unpack(theme.borderPrimary))
        btn.Text:SetTextColor(unpack(theme.textPrimary))
    end
    for _, row in ipairs(peaksCriteriaRows or {}) do
        if row.SetBackdropColor then
            row:SetBackdropColor(unpack(theme.buttonBgAlt or theme.buttonBg))
            row:SetBackdropBorderColor(unpack(theme.borderPrimary))
        end
        if row.Text then
            row.Text:SetTextColor(unpack(theme.textPrimary))
        end
        if row.RenownText then
            row.RenownText:SetTextColor(unpack(theme.textSecondary))
        end
    end
    if rares.summary then rares.summary:SetTextColor(unpack(theme.textSecondary)) end
    if rares.rewardLabel then rares.rewardLabel:SetTextColor(unpack(theme.textPrimary)) end
    if rares.sharedLootTitle then rares.sharedLootTitle:SetTextColor(unpack(theme.textGold or theme.textPrimary)) end
    if rares.criteriaTitle then rares.criteriaTitle:SetTextColor(unpack(theme.textGold or theme.textPrimary)) end
    if rares.detailTitle then rares.detailTitle:SetTextColor(unpack(theme.textGold or theme.textPrimary)) end
    for _, btn in ipairs(rares.achievementButtons or {}) do
        btn:SetBackdropColor(unpack(theme.buttonBgAlt or theme.buttonBg))
        btn:SetBackdropBorderColor(unpack(theme.borderPrimary))
        btn.Text:SetTextColor(unpack(theme.textPrimary))
    end
    for _, row in ipairs(rares.criteriaRows or {}) do
        if row.SetBackdropColor then
            row:SetBackdropColor(unpack(theme.buttonBgAlt or theme.buttonBg))
            row:SetBackdropBorderColor(unpack(theme.borderPrimary))
        end
        if row.Text then
            row.Text:SetTextColor(unpack(theme.textPrimary))
        end
    end
    for _, slot in ipairs(rares.sharedLootSlots or {}) do
        if slot.label then
            slot.label:SetTextColor(unpack(theme.textSecondary))
        end
    end
    if everPainting.summary then everPainting.summary:SetTextColor(unpack(theme.textSecondary)) end
    if everPainting.criteriaTitle then everPainting.criteriaTitle:SetTextColor(unpack(theme.textGold or theme.textPrimary)) end
    if everPainting.rewardLabel then everPainting.rewardLabel:SetTextColor(unpack(theme.textPrimary)) end
    if everPainting.detailTitle then everPainting.detailTitle:SetTextColor(unpack(theme.textGold or theme.textPrimary)) end
    if everPainting.emptyText then everPainting.emptyText:SetTextColor(unpack(theme.textSecondary)) end
    for _, row in ipairs(everPainting.rows or {}) do
        row:SetBackdropColor(unpack(theme.buttonBgAlt or theme.buttonBg))
        row:SetBackdropBorderColor(unpack(theme.borderPrimary))
        if row.Text then
            row.Text:SetTextColor(unpack(theme.textPrimary))
        end
    end
    if runestoneRush.summary then runestoneRush.summary:SetTextColor(unpack(theme.textSecondary)) end
    if runestoneRush.criteriaTitle then runestoneRush.criteriaTitle:SetTextColor(unpack(theme.textGold or theme.textPrimary)) end
    if runestoneRush.rewardLabel then runestoneRush.rewardLabel:SetTextColor(unpack(theme.textPrimary)) end
    if runestoneRush.detailTitle then runestoneRush.detailTitle:SetTextColor(unpack(theme.textGold or theme.textPrimary)) end
    if runestoneRush.emptyText then runestoneRush.emptyText:SetTextColor(unpack(theme.textSecondary)) end
    for _, row in ipairs(runestoneRush.rows or {}) do
        row:SetBackdropColor(unpack(theme.buttonBgAlt or theme.buttonBg))
        row:SetBackdropBorderColor(unpack(theme.borderPrimary))
        if row.Text then
            row.Text:SetTextColor(unpack(theme.textPrimary))
        end
    end
    if partyMustGoOn.summary then partyMustGoOn.summary:SetTextColor(unpack(theme.textSecondary)) end
    if partyMustGoOn.criteriaTitle then partyMustGoOn.criteriaTitle:SetTextColor(unpack(theme.textGold or theme.textPrimary)) end
    if partyMustGoOn.rewardLabel then partyMustGoOn.rewardLabel:SetTextColor(unpack(theme.textPrimary)) end
    if partyMustGoOn.detailTitle then partyMustGoOn.detailTitle:SetTextColor(unpack(theme.textGold or theme.textPrimary)) end
    if partyMustGoOn.emptyText then partyMustGoOn.emptyText:SetTextColor(unpack(theme.textSecondary)) end
    for _, row in ipairs(partyMustGoOn.rows or {}) do
        row:SetBackdropColor(unpack(theme.buttonBgAlt or theme.buttonBg))
        row:SetBackdropBorderColor(unpack(theme.borderPrimary))
        if row.Text then
            row.Text:SetTextColor(unpack(theme.textPrimary))
        end
    end
    if exploreEversong.summary then exploreEversong.summary:SetTextColor(unpack(theme.textSecondary)) end
    if exploreEversong.criteriaTitle then exploreEversong.criteriaTitle:SetTextColor(unpack(theme.textGold or theme.textPrimary)) end
    if exploreEversong.rewardLabel then exploreEversong.rewardLabel:SetTextColor(unpack(theme.textPrimary)) end
    if exploreEversong.detailTitle then exploreEversong.detailTitle:SetTextColor(unpack(theme.textGold or theme.textPrimary)) end
    if exploreEversong.emptyText then exploreEversong.emptyText:SetTextColor(unpack(theme.textSecondary)) end
    for _, row in ipairs(exploreEversong.rows or {}) do
        row:SetBackdropColor(unpack(theme.buttonBgAlt or theme.buttonBg))
        row:SetBackdropBorderColor(unpack(theme.borderPrimary))
        if row.Text then
            row.Text:SetTextColor(unpack(theme.textPrimary))
        end
    end
    if exploreVoidstorm.summary then exploreVoidstorm.summary:SetTextColor(unpack(theme.textSecondary)) end
    if exploreVoidstorm.criteriaTitle then exploreVoidstorm.criteriaTitle:SetTextColor(unpack(theme.textGold or theme.textPrimary)) end
    if exploreVoidstorm.rewardLabel then exploreVoidstorm.rewardLabel:SetTextColor(unpack(theme.textPrimary)) end
    if exploreVoidstorm.detailTitle then exploreVoidstorm.detailTitle:SetTextColor(unpack(theme.textGold or theme.textPrimary)) end
    if exploreVoidstorm.emptyText then exploreVoidstorm.emptyText:SetTextColor(unpack(theme.textSecondary)) end
    for _, row in ipairs(exploreVoidstorm.rows or {}) do
        row:SetBackdropColor(unpack(theme.buttonBgAlt or theme.buttonBg))
        row:SetBackdropBorderColor(unpack(theme.borderPrimary))
        if row.Text then
            row.Text:SetTextColor(unpack(theme.textPrimary))
        end
    end
    if thrillOfTheChase.summary then thrillOfTheChase.summary:SetTextColor(unpack(theme.textSecondary)) end
    if thrillOfTheChase.criteriaTitle then thrillOfTheChase.criteriaTitle:SetTextColor(unpack(theme.textGold or theme.textPrimary)) end
    if thrillOfTheChase.rewardLabel then thrillOfTheChase.rewardLabel:SetTextColor(unpack(theme.textPrimary)) end
    if thrillOfTheChase.detailTitle then thrillOfTheChase.detailTitle:SetTextColor(unpack(theme.textGold or theme.textPrimary)) end
    if thrillOfTheChase.emptyText then thrillOfTheChase.emptyText:SetTextColor(unpack(theme.textSecondary)) end
    for _, row in ipairs(thrillOfTheChase.rows or {}) do
        row:SetBackdropColor(unpack(theme.buttonBgAlt or theme.buttonBg))
        row:SetBackdropBorderColor(unpack(theme.borderPrimary))
        if row.Text then
            row.Text:SetTextColor(unpack(theme.textPrimary))
        end
    end
    if aSingularProblem.summary then aSingularProblem.summary:SetTextColor(unpack(theme.textSecondary)) end
    if aSingularProblem.criteriaTitle then aSingularProblem.criteriaTitle:SetTextColor(unpack(theme.textGold or theme.textPrimary)) end
    if aSingularProblem.rewardLabel then aSingularProblem.rewardLabel:SetTextColor(unpack(theme.textPrimary)) end
    if aSingularProblem.detailTitle then aSingularProblem.detailTitle:SetTextColor(unpack(theme.textGold or theme.textPrimary)) end
    if aSingularProblem.emptyText then aSingularProblem.emptyText:SetTextColor(unpack(theme.textSecondary)) end
    if aSingularProblem.eventButton then
        aSingularProblem.eventButton:SetBackdropColor(unpack(theme.buttonBgAlt or theme.buttonBg))
        aSingularProblem.eventButton:SetBackdropBorderColor(unpack(theme.borderPrimary))
        if aSingularProblem.eventButton.Text then
            aSingularProblem.eventButton.Text:SetTextColor(unpack(theme.textPrimary))
        end
    end
    for _, row in ipairs(aSingularProblem.rows or {}) do
        row:SetBackdropColor(unpack(theme.buttonBgAlt or theme.buttonBg))
        row:SetBackdropBorderColor(unpack(theme.borderPrimary))
        if row.Text then
            row.Text:SetTextColor(unpack(theme.textPrimary))
        end
    end
    if exploreZulaman.summary then exploreZulaman.summary:SetTextColor(unpack(theme.textSecondary)) end
    if exploreZulaman.criteriaTitle then exploreZulaman.criteriaTitle:SetTextColor(unpack(theme.textGold or theme.textPrimary)) end
    if exploreZulaman.rewardLabel then exploreZulaman.rewardLabel:SetTextColor(unpack(theme.textPrimary)) end
    if exploreZulaman.detailTitle then exploreZulaman.detailTitle:SetTextColor(unpack(theme.textGold or theme.textPrimary)) end
    if exploreZulaman.emptyText then exploreZulaman.emptyText:SetTextColor(unpack(theme.textSecondary)) end
    for _, row in ipairs(exploreZulaman.rows or {}) do
        row:SetBackdropColor(unpack(theme.buttonBgAlt or theme.buttonBg))
        row:SetBackdropBorderColor(unpack(theme.borderPrimary))
        if row.Text then
            row.Text:SetTextColor(unpack(theme.textPrimary))
        end
    end
    if exploreHarandar.summary then exploreHarandar.summary:SetTextColor(unpack(theme.textSecondary)) end
    if exploreHarandar.criteriaTitle then exploreHarandar.criteriaTitle:SetTextColor(unpack(theme.textGold or theme.textPrimary)) end
    if exploreHarandar.rewardLabel then exploreHarandar.rewardLabel:SetTextColor(unpack(theme.textPrimary)) end
    if exploreHarandar.detailTitle then exploreHarandar.detailTitle:SetTextColor(unpack(theme.textGold or theme.textPrimary)) end
    if exploreHarandar.emptyText then exploreHarandar.emptyText:SetTextColor(unpack(theme.textSecondary)) end
    for _, row in ipairs(exploreHarandar.rows or {}) do
        row:SetBackdropColor(unpack(theme.buttonBgAlt or theme.buttonBg))
        row:SetBackdropBorderColor(unpack(theme.borderPrimary))
        if row.Text then
            row.Text:SetTextColor(unpack(theme.textPrimary))
        end
    end
    if abundanceProsperous.summary then abundanceProsperous.summary:SetTextColor(unpack(theme.textSecondary)) end
    if abundanceProsperous.criteriaTitle then abundanceProsperous.criteriaTitle:SetTextColor(unpack(theme.textGold or theme.textPrimary)) end
    if abundanceProsperous.rewardLabel then abundanceProsperous.rewardLabel:SetTextColor(unpack(theme.textPrimary)) end
    if abundanceProsperous.detailTitle then abundanceProsperous.detailTitle:SetTextColor(unpack(theme.textGold or theme.textPrimary)) end
    if abundanceProsperous.emptyText then abundanceProsperous.emptyText:SetTextColor(unpack(theme.textSecondary)) end
    for _, row in ipairs(abundanceProsperous.rows or {}) do
        row:SetBackdropColor(unpack(theme.buttonBgAlt or theme.buttonBg))
        row:SetBackdropBorderColor(unpack(theme.borderPrimary))
        if row.Text then
            row.Text:SetTextColor(unpack(theme.textPrimary))
        end
    end
    if foreverSong.summary then foreverSong.summary:SetTextColor(unpack(theme.textSecondary)) end
    if foreverSong.criteriaTitle then foreverSong.criteriaTitle:SetTextColor(unpack(theme.textGold or theme.textPrimary)) end
    if foreverSong.rewardLabel then foreverSong.rewardLabel:SetTextColor(unpack(theme.textPrimary)) end
    if foreverSong.detailTitle then foreverSong.detailTitle:SetTextColor(unpack(theme.textGold or theme.textPrimary)) end
    if foreverSong.emptyText then foreverSong.emptyText:SetTextColor(unpack(theme.textSecondary)) end
    for _, btn in ipairs(foreverSong.childButtons or {}) do
        btn:SetBackdropColor(unpack(theme.buttonBgAlt or theme.buttonBg))
        btn:SetBackdropBorderColor(unpack(theme.borderPrimary))
        if btn.Text then
            btn.Text:SetTextColor(unpack(theme.textPrimary))
        end
    end
    if lightUpTheNight.summary then lightUpTheNight.summary:SetTextColor(unpack(theme.textSecondary)) end
    if lightUpTheNight.criteriaTitle then lightUpTheNight.criteriaTitle:SetTextColor(unpack(theme.textGold or theme.textPrimary)) end
    if lightUpTheNight.rewardLabel then lightUpTheNight.rewardLabel:SetTextColor(unpack(theme.textPrimary)) end
    if lightUpTheNight.detailTitle then lightUpTheNight.detailTitle:SetTextColor(unpack(theme.textGold or theme.textPrimary)) end
    if lightUpTheNight.emptyText then lightUpTheNight.emptyText:SetTextColor(unpack(theme.textSecondary)) end
    for _, btn in ipairs(lightUpTheNight.childButtons or {}) do
        btn:SetBackdropColor(unpack(theme.buttonBgAlt or theme.buttonBg))
        btn:SetBackdropBorderColor(unpack(theme.borderPrimary))
        if btn.Text then
            btn.Text:SetTextColor(unpack(theme.textPrimary))
        end
    end
    if yellingIntoVoidstorm.summary then yellingIntoVoidstorm.summary:SetTextColor(unpack(theme.textSecondary)) end
    if yellingIntoVoidstorm.criteriaTitle then yellingIntoVoidstorm.criteriaTitle:SetTextColor(unpack(theme.textGold or theme.textPrimary)) end
    if yellingIntoVoidstorm.rewardLabel then yellingIntoVoidstorm.rewardLabel:SetTextColor(unpack(theme.textPrimary)) end
    if yellingIntoVoidstorm.detailTitle then yellingIntoVoidstorm.detailTitle:SetTextColor(unpack(theme.textGold or theme.textPrimary)) end
    if yellingIntoVoidstorm.emptyText then yellingIntoVoidstorm.emptyText:SetTextColor(unpack(theme.textSecondary)) end
    for _, btn in ipairs(yellingIntoVoidstorm.childButtons or {}) do
        btn:SetBackdropColor(unpack(theme.buttonBgAlt or theme.buttonBg))
        btn:SetBackdropBorderColor(unpack(theme.borderPrimary))
        if btn.Text then
            btn.Text:SetTextColor(unpack(theme.textPrimary))
        end
    end
    if altarOfBlessings.summary then altarOfBlessings.summary:SetTextColor(unpack(theme.textSecondary)) end
    if altarOfBlessings.criteriaTitle then altarOfBlessings.criteriaTitle:SetTextColor(unpack(theme.textGold or theme.textPrimary)) end
    if altarOfBlessings.rewardLabel then altarOfBlessings.rewardLabel:SetTextColor(unpack(theme.textPrimary)) end
    if altarOfBlessings.detailTitle then altarOfBlessings.detailTitle:SetTextColor(unpack(theme.textGold or theme.textPrimary)) end
    if altarOfBlessings.emptyText then altarOfBlessings.emptyText:SetTextColor(unpack(theme.textSecondary)) end
    for _, row in ipairs(altarOfBlessings.rows or {}) do
        row:SetBackdropColor(unpack(theme.buttonBgAlt or theme.buttonBg))
        row:SetBackdropBorderColor(unpack(theme.borderPrimary))
        if row.Text then
            row.Text:SetTextColor(unpack(theme.textPrimary))
        end
    end
    if makingAnAmaniOutOfYou.summary then makingAnAmaniOutOfYou.summary:SetTextColor(unpack(theme.textSecondary)) end
    if makingAnAmaniOutOfYou.criteriaTitle then makingAnAmaniOutOfYou.criteriaTitle:SetTextColor(unpack(theme.textGold or theme.textPrimary)) end
    if makingAnAmaniOutOfYou.rewardLabel then makingAnAmaniOutOfYou.rewardLabel:SetTextColor(unpack(theme.textPrimary)) end
    if makingAnAmaniOutOfYou.detailTitle then makingAnAmaniOutOfYou.detailTitle:SetTextColor(unpack(theme.textGold or theme.textPrimary)) end
    if makingAnAmaniOutOfYou.emptyText then makingAnAmaniOutOfYou.emptyText:SetTextColor(unpack(theme.textSecondary)) end
    for _, btn in ipairs(makingAnAmaniOutOfYou.childButtons or {}) do
        btn:SetBackdropColor(unpack(theme.buttonBgAlt or theme.buttonBg))
        btn:SetBackdropBorderColor(unpack(theme.borderPrimary))
        if btn.Text then
            btn.Text:SetTextColor(unpack(theme.textPrimary))
        end
    end
    if thatsAlnFolks.summary then thatsAlnFolks.summary:SetTextColor(unpack(theme.textSecondary)) end
    if thatsAlnFolks.criteriaTitle then thatsAlnFolks.criteriaTitle:SetTextColor(unpack(theme.textGold or theme.textPrimary)) end
    if thatsAlnFolks.rewardLabel then thatsAlnFolks.rewardLabel:SetTextColor(unpack(theme.textPrimary)) end
    if thatsAlnFolks.detailTitle then thatsAlnFolks.detailTitle:SetTextColor(unpack(theme.textGold or theme.textPrimary)) end
    if thatsAlnFolks.emptyText then thatsAlnFolks.emptyText:SetTextColor(unpack(theme.textSecondary)) end
    for _, btn in ipairs(thatsAlnFolks.childButtons or {}) do
        btn:SetBackdropColor(unpack(theme.buttonBgAlt or theme.buttonBg))
        btn:SetBackdropBorderColor(unpack(theme.borderPrimary))
        if btn.Text then
            btn.Text:SetTextColor(unpack(theme.textPrimary))
        end
    end
    if noTimeToPaws.summary then noTimeToPaws.summary:SetTextColor(unpack(theme.textSecondary)) end
    if noTimeToPaws.criteriaTitle then noTimeToPaws.criteriaTitle:SetTextColor(unpack(theme.textGold or theme.textPrimary)) end
    if noTimeToPaws.rewardLabel then noTimeToPaws.rewardLabel:SetTextColor(unpack(theme.textPrimary)) end
    if noTimeToPaws.detailTitle then noTimeToPaws.detailTitle:SetTextColor(unpack(theme.textGold or theme.textPrimary)) end
    if noTimeToPaws.emptyText then noTimeToPaws.emptyText:SetTextColor(unpack(theme.textSecondary)) end
    for _, row in ipairs(noTimeToPaws.rows or {}) do
        row:SetBackdropColor(unpack(theme.buttonBgAlt or theme.buttonBg))
        row:SetBackdropBorderColor(unpack(theme.borderPrimary))
        if row.Text then
            row.Text:SetTextColor(unpack(theme.textPrimary))
        end
    end
    if fromTheCradleToTheGrave.summary then fromTheCradleToTheGrave.summary:SetTextColor(unpack(theme.textSecondary)) end
    if fromTheCradleToTheGrave.criteriaTitle then fromTheCradleToTheGrave.criteriaTitle:SetTextColor(unpack(theme.textGold or theme.textPrimary)) end
    if fromTheCradleToTheGrave.rewardLabel then fromTheCradleToTheGrave.rewardLabel:SetTextColor(unpack(theme.textPrimary)) end
    if fromTheCradleToTheGrave.detailTitle then fromTheCradleToTheGrave.detailTitle:SetTextColor(unpack(theme.textGold or theme.textPrimary)) end
    if fromTheCradleToTheGrave.emptyText then fromTheCradleToTheGrave.emptyText:SetTextColor(unpack(theme.textSecondary)) end
    for _, row in ipairs(fromTheCradleToTheGrave.rows or {}) do
        row:SetBackdropColor(unpack(theme.buttonBgAlt or theme.buttonBg))
        row:SetBackdropBorderColor(unpack(theme.borderPrimary))
        if row.Text then
            row.Text:SetTextColor(unpack(theme.textPrimary))
        end
    end
    if chroniclerOfTheHaranir.summary then chroniclerOfTheHaranir.summary:SetTextColor(unpack(theme.textSecondary)) end
    if chroniclerOfTheHaranir.criteriaTitle then chroniclerOfTheHaranir.criteriaTitle:SetTextColor(unpack(theme.textGold or theme.textPrimary)) end
    if chroniclerOfTheHaranir.rewardLabel then chroniclerOfTheHaranir.rewardLabel:SetTextColor(unpack(theme.textPrimary)) end
    if chroniclerOfTheHaranir.detailTitle then chroniclerOfTheHaranir.detailTitle:SetTextColor(unpack(theme.textGold or theme.textPrimary)) end
    if chroniclerOfTheHaranir.noteText then chroniclerOfTheHaranir.noteText:SetTextColor(unpack(theme.textSecondary)) end
    if chroniclerOfTheHaranir.emptyText then chroniclerOfTheHaranir.emptyText:SetTextColor(unpack(theme.textSecondary)) end
    for _, row in ipairs(chroniclerOfTheHaranir.rows or {}) do
        row:SetBackdropColor(unpack(theme.buttonBgAlt or theme.buttonBg))
        row:SetBackdropBorderColor(unpack(theme.borderPrimary))
        if row.Text then
            row.Text:SetTextColor(unpack(theme.textPrimary))
        end
    end
    if studentOfHissstory.summary then studentOfHissstory.summary:SetTextColor(unpack(theme.textSecondary)) end
    if studentOfHissstory.criteriaTitle then studentOfHissstory.criteriaTitle:SetTextColor(unpack(theme.textGold or theme.textPrimary)) end
    if studentOfHissstory.rewardLabel then studentOfHissstory.rewardLabel:SetTextColor(unpack(theme.textPrimary)) end
    if studentOfHissstory.detailTitle then studentOfHissstory.detailTitle:SetTextColor(unpack(theme.textGold or theme.textPrimary)) end
    for _, row in ipairs(studentOfHissstory.rows or {}) do
        row:SetBackdropColor(unpack(theme.buttonBgAlt or theme.buttonBg))
        row:SetBackdropBorderColor(unpack(theme.borderPrimary))
        if row.Text then row.Text:SetTextColor(unpack(theme.textPrimary)) end
    end
    if meta121.summary then meta121.summary:SetTextColor(unpack(theme.textSecondary)) end
    if meta121.rewardTitle then meta121.rewardTitle:SetTextColor(unpack(theme.textGold or theme.textPrimary)) end
    if meta121.rewardLabel then meta121.rewardLabel:SetTextColor(unpack(theme.textPrimary)) end
    if meta121.detailTitle then meta121.detailTitle:SetTextColor(unpack(theme.textGold or theme.textPrimary)) end
    if meta121.note then meta121.note:SetTextColor(unpack(theme.textSecondary)) end
    for _, row in ipairs(meta121.rows or {}) do row:SetBackdropColor(unpack(theme.buttonBgAlt or theme.buttonBg)); row:SetBackdropBorderColor(unpack(theme.borderPrimary)); row.Text:SetTextColor(unpack(theme.textPrimary)) end
    if legendsNeverDie.summary then legendsNeverDie.summary:SetTextColor(unpack(theme.textSecondary)) end
    if legendsNeverDie.criteriaTitle then legendsNeverDie.criteriaTitle:SetTextColor(unpack(theme.textGold or theme.textPrimary)) end
    if legendsNeverDie.rewardLabel then legendsNeverDie.rewardLabel:SetTextColor(unpack(theme.textPrimary)) end
    if legendsNeverDie.detailTitle then legendsNeverDie.detailTitle:SetTextColor(unpack(theme.textGold or theme.textPrimary)) end
    if legendsNeverDie.noteText then legendsNeverDie.noteText:SetTextColor(unpack(theme.textSecondary)) end
    if legendsNeverDie.emptyText then legendsNeverDie.emptyText:SetTextColor(unpack(theme.textSecondary)) end
    for _, row in ipairs(legendsNeverDie.rows or {}) do
        row:SetBackdropColor(unpack(theme.buttonBgAlt or theme.buttonBg))
        row:SetBackdropBorderColor(unpack(theme.borderPrimary))
        if row.Text then
            row.Text:SetTextColor(unpack(theme.textPrimary))
        end
    end
    if dustEmOff.summary then dustEmOff.summary:SetTextColor(unpack(theme.textSecondary)) end
    if dustEmOff.criteriaTitle then dustEmOff.criteriaTitle:SetTextColor(unpack(theme.textGold or theme.textPrimary)) end
    if dustEmOff.rewardLabel then dustEmOff.rewardLabel:SetTextColor(unpack(theme.textPrimary)) end
    if dustEmOff.detailTitle then dustEmOff.detailTitle:SetTextColor(unpack(theme.textGold or theme.textPrimary)) end
    if dustEmOff.noteText then dustEmOff.noteText:SetTextColor(unpack(theme.textSecondary)) end
    if dustEmOff.emptyText then dustEmOff.emptyText:SetTextColor(unpack(theme.textSecondary)) end
    for _, btn in ipairs(dustEmOff.groupButtons or {}) do
        btn:SetBackdropColor(unpack(theme.buttonBgAlt or theme.buttonBg))
        btn:SetBackdropBorderColor(unpack(theme.borderPrimary))
        if btn.Text then
            btn.Text:SetTextColor(unpack(theme.textPrimary))
        end
    end
    if dustEmOff.groupBackBtn then
        dustEmOff.groupBackBtn:SetBackdropColor(unpack(theme.buttonBgAlt or theme.buttonBg))
        dustEmOff.groupBackBtn:SetBackdropBorderColor(unpack(theme.borderPrimary))
        if dustEmOff.groupBackBtn.Text then
            dustEmOff.groupBackBtn.Text:SetTextColor(unpack(theme.textPrimary))
        end
    end
    for _, btn in ipairs(dustEmOff.entryButtons or {}) do
        btn:SetBackdropColor(unpack(theme.buttonBgAlt or theme.buttonBg))
        btn:SetBackdropBorderColor(unpack(theme.borderPrimary))
        if btn.IndexText then
            btn.IndexText:SetTextColor(unpack(theme.textSecondary or theme.textMuted or theme.textPrimary))
        end
        if btn.Text then
            btn.Text:SetTextColor(unpack(theme.textPrimary))
        end
    end
end

local achievementsScroll = CreateFrame("ScrollFrame", nil, AchievementView)
achievementsScroll:SetPoint("TOPLEFT", 12, -62)
achievementsScroll:SetPoint("BOTTOMRIGHT", -8, 8)
achievementsScroll:EnableMouseWheel(true)
achievementsScroll:Hide()

treasureView = CreateFrame("Frame", nil, AchievementView)
treasureView:SetPoint("TOPLEFT", 18, -70)
treasureView:SetPoint("BOTTOMRIGHT", -12, 12)
treasureView:Hide()

treasureSummary = treasureView:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
treasureSummary:SetPoint("TOPLEFT", 0, 0)
treasureSummary:SetJustifyH("LEFT")

local treasureAchievementsTitle = treasureView:CreateFontString(nil, "OVERLAY", "GameFontNormal")
treasureAchievementsTitle:SetPoint("TOPLEFT", 0, -28)
treasureAchievementsTitle:SetText(UIText("TITLE_ACHIEVEMENTS"))

treasureAchievementButtons = {}
for i, info in ipairs(TREASURES_OF_MIDNIGHT) do
    treasureAchievementButtons[i] = CreateAchievementChoiceButton(
        treasureView,
        info.id,
        -52 - ((i - 1) * 26),
        function(achievementID)
            treasureSelectedAchievementID = achievementID
            RefreshAchievementsView()
        end
    )
end

local treasureDetailOffset = (#TREASURES_OF_MIDNIGHT - 4) * 26
treasureDetailTitle = treasureView:CreateFontString(nil, "OVERLAY", "GameFontNormal")
treasureDetailTitle:SetPoint("TOPLEFT", 0, -170 - treasureDetailOffset)
treasureDetailTitle:SetText(UIText("LABEL_REWARD"))

treasureRewardText = treasureView:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
treasureRewardText:SetPoint("TOPLEFT", 0, -196)
treasureRewardText:SetPoint("TOPRIGHT", -12, -196)
treasureRewardText:SetJustifyH("LEFT")
treasureRewardText:SetWordWrap(true)

do
    local reward = CreateAchievementRewardDisplay(treasureView, -198 - treasureDetailOffset)
    treasureRewardIcon = reward.icon
    treasureRewardLabel = reward.label
    treasureRewardButton = reward.button
end

local treasureCriteriaTitle = treasureView:CreateFontString(nil, "OVERLAY", "GameFontNormal")
treasureCriteriaTitle:SetPoint("TOPLEFT", 0, -244 - treasureDetailOffset)
treasureCriteriaTitle:SetText(UIText("LABEL_DETAILS"))

local treasureCriteriaScroll = CreateFrame("ScrollFrame", nil, treasureView)
treasureCriteriaScroll:SetPoint("TOPLEFT", 0, -268 - treasureDetailOffset)
treasureCriteriaScroll:SetPoint("BOTTOMRIGHT", -4, 0)
treasureCriteriaScroll:EnableMouseWheel(true)

local treasureCriteriaContent = CreateFrame("Frame", nil, treasureCriteriaScroll)
treasureCriteriaContent:SetSize(760, 1)
treasureCriteriaScroll:SetScrollChild(treasureCriteriaContent)
treasureCriteriaScroll:SetScript("OnMouseWheel", function(self, delta)
    local current = self:GetVerticalScroll()
    local maxScroll = math.max(0, treasureCriteriaContent:GetHeight() - self:GetHeight())
    self:SetVerticalScroll(math.max(0, math.min(maxScroll, current - (delta * 40))))
end)

treasureCriteriaRows = {}
for i = 1, 30 do
    local row = treasureCriteriaContent:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    row:SetPoint("TOPLEFT", 0, 0)
    row:SetWidth(760)
    row:SetJustifyH("LEFT")
    row:SetJustifyV("TOP")
    row:SetWordWrap(true)
    row:Hide()
    treasureCriteriaRows[i] = row
end

treasureButtons = {}
for i = 1, 22 do
    local btn = CreateFrame("Button", nil, treasureCriteriaContent, "BackdropTemplate")
    btn:SetSize(740, 22)
    btn:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        edgeSize = 10,
        insets = { left = 2, right = 2, top = 2, bottom = 2 }
    })
    btn.Text = btn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    btn.Text:SetPoint("LEFT", 8, 0)
    btn.Text:SetWidth(360)
    btn.Text:SetJustifyH("LEFT")
    btn.Text:SetWordWrap(false)
    btn.rewardIcon = btn:CreateTexture(nil, "ARTWORK")
    btn.rewardIcon:SetSize(16, 16)
    btn.rewardIcon:SetPoint("LEFT", btn, "LEFT", 390, 0)
    btn.rewardIcon:Hide()
    btn.rewardLabel = btn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    btn.rewardLabel:SetPoint("LEFT", btn.rewardIcon, "RIGHT", 6, 0)
    btn.rewardLabel:SetJustifyH("LEFT")
    btn.rewardLabel:SetWordWrap(false)
    btn.rewardLabel:Hide()
    btn.rewardButton = CreateFrame("Button", nil, btn)
    btn.rewardButton:SetPoint("LEFT", btn.rewardIcon, "LEFT", 0, -2)
    btn.rewardButton:SetPoint("RIGHT", btn.rewardLabel, "RIGHT", 2, 2)
    btn.rewardButton:SetHeight(20)
    btn.rewardButton:Hide()
    btn.rewardIcon2 = btn:CreateTexture(nil, "ARTWORK")
    btn.rewardIcon2:SetSize(16, 16)
    btn.rewardIcon2:SetPoint("LEFT", btn.rewardLabel, "RIGHT", 10, 0)
    btn.rewardIcon2:Hide()
    btn.rewardLabel2 = btn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    btn.rewardLabel2:SetPoint("LEFT", btn.rewardIcon2, "RIGHT", 6, 0)
    btn.rewardLabel2:SetJustifyH("LEFT")
    btn.rewardLabel2:SetWordWrap(false)
    btn.rewardLabel2:Hide()
    btn.rewardButton2 = CreateFrame("Button", nil, btn)
    btn.rewardButton2:SetPoint("LEFT", btn.rewardIcon2, "LEFT", 0, -2)
    btn.rewardButton2:SetPoint("RIGHT", btn.rewardLabel2, "RIGHT", 2, 2)
    btn.rewardButton2:SetHeight(20)
    btn.rewardButton2:Hide()
    btn:Hide()
    treasureButtons[i] = btn
end

treasureStepButtons = {}
for i = 1, 30 do
    local btn = CreateFrame("Button", nil, treasureCriteriaContent, "BackdropTemplate")
    btn:SetSize(720, 20)
    btn:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        edgeSize = 10,
        insets = { left = 2, right = 2, top = 2, bottom = 2 }
    })
    btn.Text = btn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    btn.Text:SetPoint("LEFT", 8, 0)
    btn.Text:SetJustifyH("LEFT")
    btn:Hide()
    treasureStepButtons[i] = btn
end

delverView = CreateFrame("Frame", nil, AchievementView)
delverView:SetPoint("TOPLEFT", 18, -70)
delverView:SetPoint("BOTTOMRIGHT", -12, 12)
delverView:Hide()

delverSummary = delverView:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
delverSummary:SetPoint("TOPLEFT", 0, 0)
delverSummary:SetJustifyH("LEFT")

delverCriteriaTitle = delverView:CreateFontString(nil, "OVERLAY", "GameFontNormal")
delverCriteriaTitle:SetPoint("TOPLEFT", 0, -28)
delverCriteriaTitle:SetText(UIText("TITLE_ACHIEVEMENTS"))

delverAchievementButtons = {}
for i, info in ipairs(MIDNIGHT_DELVER_CRITERIA) do
    delverAchievementButtons[i] = CreateAchievementChoiceButton(
        delverView,
        info.id,
        -52 - ((i - 1) * 26),
        function(achievementID)
            delverSelectedAchievementID = achievementID
            RefreshAchievementsView()
        end
    )
end

peaksView = CreateFrame("Frame", nil, AchievementView)
peaksView:SetPoint("TOPLEFT", 18, -70)
peaksView:SetPoint("BOTTOMRIGHT", -12, 12)
peaksView:Hide()

peaksSummary = peaksView:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
peaksSummary:SetPoint("TOPLEFT", 0, 0)
peaksSummary:SetJustifyH("LEFT")
peaksSummary:SetText(UIText("TEXT_TELESCOPE_ZONE_REQUIREMENT"))

do
    local reward = CreateAchievementRewardDisplay(peaksView, -198)
    peaksRewardIcon = reward.icon
    peaksRewardLabel = reward.label
    peaksRewardButton = reward.button
end

peaksCriteriaTitle = peaksView:CreateFontString(nil, "OVERLAY", "GameFontNormal")
peaksCriteriaTitle:SetPoint("TOPLEFT", 0, -170)
peaksCriteriaTitle:SetText(UIText("LABEL_REWARD"))

peaksAchievementButtons = {}
for i, info in ipairs(MIDNIGHT_HIGHEST_PEAKS_CRITERIA) do
    peaksAchievementButtons[i] = CreateAchievementChoiceButton(
        peaksView,
        info.id,
        -52 - ((i - 1) * 26),
        function(achievementID)
            peaksSelectedAchievementID = achievementID
            RefreshAchievementsView()
        end
    )
end

peaksDetailTitle = peaksView:CreateFontString(nil, "OVERLAY", "GameFontNormal")
peaksDetailTitle:SetPoint("TOPLEFT", 0, -244)
peaksDetailTitle:SetText(UIText("LABEL_DETAILS"))

peaksCriteriaRows = {}
for i = 1, 12 do
    local row = CreateFrame("Button", nil, peaksView, "BackdropTemplate")
    row:SetPoint("TOPLEFT", 0, -270 - ((i - 1) * 24))
    row:SetPoint("TOPRIGHT", -12, -270 - ((i - 1) * 24))
    row:SetHeight(20)
    row:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        edgeSize = 10,
        insets = { left = 2, right = 2, top = 2, bottom = 2 }
    })
    row.Text = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    row.Text:SetPoint("LEFT", 8, 0)
    row.Text:SetWidth(360)
    row.Text:SetJustifyH("LEFT")
    row.Text:SetWordWrap(false)
    row.RenownText = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    row.RenownText:SetPoint("LEFT", row, "LEFT", 390, 0)
    row.RenownText:SetPoint("RIGHT", row, "RIGHT", -8, 0)
    row.RenownText:SetJustifyH("LEFT")
    row.RenownText:SetWordWrap(false)
    row:EnableMouse(true)
    peaksCriteriaRows[i] = row
    row:Hide()
end

rares.view = CreateFrame("Frame", nil, AchievementView)
rares.view:SetPoint("TOPLEFT", 18, -70)
rares.view:SetPoint("BOTTOMRIGHT", -12, 12)
rares.view:Hide()

rares.summary = rares.view:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
rares.summary:SetPoint("TOPLEFT", 0, 0)
rares.summary:SetJustifyH("LEFT")
rares.summary:SetText(UIText("TEXT_MIDNIGHT_RARES_TRACKER_DESCRIPTION"))

rares.criteriaTitle = rares.view:CreateFontString(nil, "OVERLAY", "GameFontNormal")
local rareDetailOffset = (#MIDNIGHT_RARES_OF_MIDNIGHT - 4) * 26
rares.criteriaTitle:SetPoint("TOPLEFT", 0, -170 - rareDetailOffset)
rares.criteriaTitle:SetText(UIText("LABEL_REWARD"))

rares.achievementButtons = {}
for i, info in ipairs(MIDNIGHT_RARES_OF_MIDNIGHT) do
    rares.achievementButtons[i] = CreateAchievementChoiceButton(
        rares.view,
        info.id,
        -52 - ((i - 1) * 26),
        function(achievementID)
            rares.selectedAchievementID = achievementID
            RefreshAchievementsView()
        end
    )
end

do
    local reward = CreateAchievementRewardDisplay(rares.view, -198 - rareDetailOffset)
    rares.rewardIcon = reward.icon
    rares.rewardLabel = reward.label
    rares.rewardButton = reward.button
end

rares.sharedLootTitle = rares.view:CreateFontString(nil, "OVERLAY", "GameFontNormal")
rares.sharedLootTitle:SetPoint("TOPLEFT", 0, -232 - rareDetailOffset)
rares.sharedLootTitle:SetText(UIText("LABEL_SHARED_LOOT"))
rares.sharedLootTitle:Hide()

rares.sharedLootSlots = {}
for i = 1, 7 do
    local slot = {}
    slot.icon = rares.view:CreateTexture(nil, "ARTWORK")
    slot.icon:SetSize(18, 18)
    local col = (i - 1) % 4
    local row = math.floor((i - 1) / 4)
    slot.icon:SetPoint("TOPLEFT", rares.view, "TOPLEFT", 0 + (col * 185), -258 - rareDetailOffset - (row * 24))
    slot.icon:Hide()
    slot.label = rares.view:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    slot.label:SetPoint("LEFT", slot.icon, "RIGHT", 6, 0)
    slot.label:SetWidth(150)
    slot.label:SetJustifyH("LEFT")
    slot.label:SetWordWrap(false)
    slot.label:Hide()
    slot.button = CreateFrame("Button", nil, rares.view)
    slot.button:SetPoint("TOPLEFT", slot.icon, "TOPLEFT", -2, 2)
    slot.button:SetPoint("BOTTOMRIGHT", slot.label, "BOTTOMRIGHT", 2, -2)
    slot.button:Hide()
    rares.sharedLootSlots[i] = slot
end

rares.detailTitle = rares.view:CreateFontString(nil, "OVERLAY", "GameFontNormal")
rares.detailTitle:SetPoint("TOPLEFT", 0, -312 - rareDetailOffset)
rares.detailTitle:SetText(UIText("LABEL_DETAILS"))

rares.criteriaRows = {}
for i = 1, 15 do
    local btn = CreateFrame("Button", nil, rares.view, "BackdropTemplate")
    btn:SetSize(240, 24)
    local col = (i - 1) % 3
    local row = math.floor((i - 1) / 3)
    btn:SetPoint("TOPLEFT", 0 + (col * 248), -338 - rareDetailOffset - (row * 28))
    btn:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        edgeSize = 10,
        insets = { left = 2, right = 2, top = 2, bottom = 2 }
    })
    btn.Text = btn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    btn.Text:SetPoint("LEFT", 8, 0)
    btn.Text:SetWidth(150)
    btn.Text:SetJustifyH("LEFT")
    btn.Text:SetWordWrap(false)
    btn.rewardIcon = btn:CreateTexture(nil, "ARTWORK")
    btn.rewardIcon:SetSize(16, 16)
    btn.rewardIcon:SetPoint("RIGHT", btn, "RIGHT", -8, 0)
    btn.rewardIcon:Hide()
    btn.rewardButton = CreateFrame("Button", nil, btn)
    btn.rewardButton:SetPoint("TOPLEFT", btn.rewardIcon, "TOPLEFT", -2, 2)
    btn.rewardButton:SetPoint("BOTTOMRIGHT", btn.rewardIcon, "BOTTOMRIGHT", 2, -2)
    btn.rewardButton:Hide()
    btn.rewardIcon2 = btn:CreateTexture(nil, "ARTWORK")
    btn.rewardIcon2:SetSize(16, 16)
    btn.rewardIcon2:SetPoint("RIGHT", btn.rewardIcon, "LEFT", -5, 0)
    btn.rewardIcon2:Hide()
    btn.rewardButton2 = CreateFrame("Button", nil, btn)
    btn.rewardButton2:SetPoint("TOPLEFT", btn.rewardIcon2, "TOPLEFT", -2, 2)
    btn.rewardButton2:SetPoint("BOTTOMRIGHT", btn.rewardIcon2, "BOTTOMRIGHT", 2, -2)
    btn.rewardButton2:Hide()
    btn.rewardIcon3 = btn:CreateTexture(nil, "ARTWORK")
    btn.rewardIcon3:SetSize(16, 16)
    btn.rewardIcon3:SetPoint("RIGHT", btn.rewardIcon2, "LEFT", -5, 0)
    btn.rewardIcon3:Hide()
    btn.rewardButton3 = CreateFrame("Button", nil, btn)
    btn.rewardButton3:SetPoint("TOPLEFT", btn.rewardIcon3, "TOPLEFT", -2, 2)
    btn.rewardButton3:SetPoint("BOTTOMRIGHT", btn.rewardIcon3, "BOTTOMRIGHT", 2, -2)
    btn.rewardButton3:Hide()
    btn:Hide()
    rares.criteriaRows[i] = btn
end

studentOfHissstory.view = CreateFrame("Frame", nil, AchievementView)
studentOfHissstory.view:SetPoint("TOPLEFT", 18, -70)
studentOfHissstory.view:SetPoint("BOTTOMRIGHT", -12, 12)
studentOfHissstory.view:Hide()
studentOfHissstory.summary = studentOfHissstory.view:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
studentOfHissstory.summary:SetPoint("TOPLEFT", 0, 0)
studentOfHissstory.criteriaTitle = studentOfHissstory.view:CreateFontString(nil, "OVERLAY", "GameFontNormal")
studentOfHissstory.criteriaTitle:SetPoint("TOPLEFT", 0, -36)
do
    local reward = CreateAchievementRewardDisplay(studentOfHissstory.view, -64)
    studentOfHissstory.rewardIcon, studentOfHissstory.rewardLabel, studentOfHissstory.rewardButton = reward.icon, reward.label, reward.button
end
studentOfHissstory.detailTitle = studentOfHissstory.view:CreateFontString(nil, "OVERLAY", "GameFontNormal")
studentOfHissstory.detailTitle:SetPoint("TOPLEFT", 0, -110)
studentOfHissstory.detailTitle:SetText(UIText("LABEL_DETAILS"))
studentOfHissstory.rows = {}
for i = 1, 12 do
    local btn = CreateFrame("Button", nil, studentOfHissstory.view, "BackdropTemplate")
    btn:SetSize(360, 28)
    local col, row = (i - 1) % 2, math.floor((i - 1) / 2)
    btn:SetPoint("TOPLEFT", col * 372, -140 - (row * 34))
    btn:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 10, insets = { left = 2, right = 2, top = 2, bottom = 2 } })
    btn.Text = btn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    btn.Text:SetPoint("LEFT", 8, 0)
    btn.Text:SetWidth(320)
    btn.Text:SetJustifyH("LEFT")
    for slot = 1, 3 do
        local suffix = slot == 1 and "" or tostring(slot)
        btn["rewardIcon" .. suffix] = btn:CreateTexture(nil, "ARTWORK")
        btn["rewardIcon" .. suffix]:Hide()
        btn["rewardButton" .. suffix] = CreateFrame("Button", nil, btn)
        btn["rewardButton" .. suffix]:Hide()
    end
    btn:Hide()
    studentOfHissstory.rows[i] = btn
end

meta121.view = CreateFrame("Frame", nil, AchievementView)
meta121.view:SetPoint("TOPLEFT", 18, -70); meta121.view:SetPoint("BOTTOMRIGHT", -12, 12); meta121.view:Hide()
meta121.summary = meta121.view:CreateFontString(nil, "OVERLAY", "GameFontHighlight"); meta121.summary:SetPoint("TOPLEFT", 0, 0)
meta121.rewardTitle = meta121.view:CreateFontString(nil, "OVERLAY", "GameFontNormal"); meta121.rewardTitle:SetPoint("TOPLEFT", 0, -36); meta121.rewardTitle:SetText(UIText("LABEL_REWARD"))
do local reward = CreateAchievementRewardDisplay(meta121.view, -64); meta121.rewardIcon, meta121.rewardLabel, meta121.rewardButton = reward.icon, reward.label, reward.button end
meta121.detailTitle = meta121.view:CreateFontString(nil, "OVERLAY", "GameFontNormal"); meta121.detailTitle:SetPoint("TOPLEFT", 0, -110); meta121.detailTitle:SetText(UIText("LABEL_CRITERIA"))
meta121.note = meta121.view:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); meta121.note:SetPoint("TOPLEFT", 120, -110); meta121.note:SetPoint("RIGHT", -12, 0); meta121.note:SetJustifyH("LEFT")
meta121.rows = {}
for i = 1, 12 do
    local btn = CreateFrame("Button", nil, meta121.view, "BackdropTemplate"); btn:SetSize(360, 28)
    local col, row = (i - 1) % 2, math.floor((i - 1) / 2); btn:SetPoint("TOPLEFT", col * 372, -140 - (row * 34))
    btn:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 10, insets = { left = 2, right = 2, top = 2, bottom = 2 } })
    btn.Text = btn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); btn.Text:SetPoint("LEFT", 8, 0); btn.Text:SetWidth(340); btn.Text:SetJustifyH("LEFT")
    btn:Hide(); meta121.rows[i] = btn
end

everPainting.view = CreateFrame("Frame", nil, AchievementView)
everPainting.view:SetPoint("TOPLEFT", 18, -70)
everPainting.view:SetPoint("BOTTOMRIGHT", -12, 12)
everPainting.view:Hide()

everPainting.summary = everPainting.view:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
everPainting.summary:SetPoint("TOPLEFT", 0, 0)
everPainting.summary:SetJustifyH("LEFT")

everPainting.criteriaTitle = everPainting.view:CreateFontString(nil, "OVERLAY", "GameFontNormal")
everPainting.criteriaTitle:SetPoint("TOPLEFT", 0, -36)
everPainting.criteriaTitle:SetText(UIText("LABEL_REWARD"))

do
    local reward = CreateAchievementRewardDisplay(everPainting.view, -64)
    everPainting.rewardIcon = reward.icon
    everPainting.rewardLabel = reward.label
    everPainting.rewardButton = reward.button
end

everPainting.detailTitle = everPainting.view:CreateFontString(nil, "OVERLAY", "GameFontNormal")
everPainting.detailTitle:SetPoint("TOPLEFT", 0, -110)
everPainting.detailTitle:SetText(UIText("LABEL_DETAILS"))

everPainting.emptyText = everPainting.view:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
everPainting.emptyText:SetPoint("TOPLEFT", 0, -138)
everPainting.emptyText:SetPoint("RIGHT", -12, 0)
everPainting.emptyText:SetJustifyH("LEFT")
everPainting.emptyText:SetWordWrap(true)
everPainting.emptyText:SetText("|cffb8b8b8" .. GetTrackedAchievementEntriesUnavailableText(ACH.EVER_PAINTING, "Ever-Painting") .. "|r")

everPainting.rows = {}
for i = 1, 12 do
    local row = CreateFrame("Button", nil, everPainting.view, "BackdropTemplate")
    row:SetPoint("TOPLEFT", 0, -138 - ((i - 1) * 24))
    row:SetPoint("TOPRIGHT", -12, -138 - ((i - 1) * 24))
    row:SetHeight(20)
    row:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        edgeSize = 10,
        insets = { left = 2, right = 2, top = 2, bottom = 2 }
    })
    row.Text = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    row.Text:SetPoint("LEFT", 8, 0)
    row.Text:SetPoint("RIGHT", -8, 0)
    row.Text:SetJustifyH("LEFT")
    row.Text:SetWordWrap(false)
    row:Hide()
    everPainting.rows[i] = row
end

runestoneRush.view = CreateFrame("Frame", nil, AchievementView)
runestoneRush.view:SetPoint("TOPLEFT", 18, -70)
runestoneRush.view:SetPoint("BOTTOMRIGHT", -12, 12)
runestoneRush.view:Hide()

runestoneRush.summary = runestoneRush.view:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
runestoneRush.summary:SetPoint("TOPLEFT", 0, 0)
runestoneRush.summary:SetJustifyH("LEFT")

runestoneRush.criteriaTitle = runestoneRush.view:CreateFontString(nil, "OVERLAY", "GameFontNormal")
runestoneRush.criteriaTitle:SetPoint("TOPLEFT", 0, -36)
runestoneRush.criteriaTitle:SetText(UIText("LABEL_REWARD"))

do
    local reward = CreateAchievementRewardDisplay(runestoneRush.view, -64)
    runestoneRush.rewardIcon = reward.icon
    runestoneRush.rewardLabel = reward.label
    runestoneRush.rewardButton = reward.button
end

runestoneRush.detailTitle = runestoneRush.view:CreateFontString(nil, "OVERLAY", "GameFontNormal")
runestoneRush.detailTitle:SetPoint("TOPLEFT", 0, -110)
runestoneRush.detailTitle:SetText(UIText("LABEL_DETAILS"))

runestoneRush.emptyText = runestoneRush.view:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
runestoneRush.emptyText:SetPoint("TOPLEFT", 0, -138)
runestoneRush.emptyText:SetPoint("RIGHT", -12, 0)
runestoneRush.emptyText:SetJustifyH("LEFT")
runestoneRush.emptyText:SetWordWrap(true)
runestoneRush.emptyText:SetText("|cffb8b8b8" .. GetTrackedAchievementEntriesUnavailableText(ACH.RUNESTONE_RUSH, "Runestone Rush") .. "|r")

runestoneRush.rows = {}
for i = 1, 12 do
    local row = CreateFrame("Button", nil, runestoneRush.view, "BackdropTemplate")
    row:SetPoint("TOPLEFT", 0, -138 - ((i - 1) * 24))
    row:SetPoint("TOPRIGHT", -12, -138 - ((i - 1) * 24))
    row:SetHeight(20)
    row:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        edgeSize = 10,
        insets = { left = 2, right = 2, top = 2, bottom = 2 }
    })
    row.Text = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    row.Text:SetPoint("LEFT", 8, 0)
    row.Text:SetPoint("RIGHT", -8, 0)
    row.Text:SetJustifyH("LEFT")
    row.Text:SetWordWrap(false)
    row:Hide()
    runestoneRush.rows[i] = row
end

partyMustGoOn.view = CreateFrame("Frame", nil, AchievementView)
partyMustGoOn.view:SetPoint("TOPLEFT", 18, -70)
partyMustGoOn.view:SetPoint("BOTTOMRIGHT", -12, 12)
partyMustGoOn.view:Hide()

partyMustGoOn.summary = partyMustGoOn.view:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
partyMustGoOn.summary:SetPoint("TOPLEFT", 0, 0)
partyMustGoOn.summary:SetJustifyH("LEFT")

partyMustGoOn.criteriaTitle = partyMustGoOn.view:CreateFontString(nil, "OVERLAY", "GameFontNormal")
partyMustGoOn.criteriaTitle:SetPoint("TOPLEFT", 0, -36)
partyMustGoOn.criteriaTitle:SetText(UIText("LABEL_REWARD"))

do
    local reward = CreateAchievementRewardDisplay(partyMustGoOn.view, -64)
    partyMustGoOn.rewardIcon = reward.icon
    partyMustGoOn.rewardLabel = reward.label
    partyMustGoOn.rewardButton = reward.button
end

partyMustGoOn.detailTitle = partyMustGoOn.view:CreateFontString(nil, "OVERLAY", "GameFontNormal")
partyMustGoOn.detailTitle:SetPoint("TOPLEFT", 0, -110)
partyMustGoOn.detailTitle:SetText(UIText("LABEL_DETAILS"))

partyMustGoOn.emptyText = partyMustGoOn.view:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
partyMustGoOn.emptyText:SetPoint("TOPLEFT", 0, -138)
partyMustGoOn.emptyText:SetPoint("RIGHT", -12, 0)
partyMustGoOn.emptyText:SetJustifyH("LEFT")
partyMustGoOn.emptyText:SetWordWrap(true)
partyMustGoOn.emptyText:SetText("|cffb8b8b8" .. GetTrackedAchievementEntriesUnavailableText(ACH.THE_PARTY_MUST_GO_ON, "The Party Must Go On") .. "|r")

partyMustGoOn.rows = {}
for i = 1, 12 do
    local row = CreateFrame("Button", nil, partyMustGoOn.view, "BackdropTemplate")
    row:SetPoint("TOPLEFT", 0, -138 - ((i - 1) * 24))
    row:SetPoint("TOPRIGHT", -12, -138 - ((i - 1) * 24))
    row:SetHeight(20)
    row:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        edgeSize = 10,
        insets = { left = 2, right = 2, top = 2, bottom = 2 }
    })
    row.Text = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    row.Text:SetPoint("LEFT", 8, 0)
    row.Text:SetPoint("RIGHT", -8, 0)
    row.Text:SetJustifyH("LEFT")
    row.Text:SetWordWrap(false)
    row:Hide()
    partyMustGoOn.rows[i] = row
end

exploreEversong.view = CreateFrame("Frame", nil, AchievementView)
exploreEversong.view:SetPoint("TOPLEFT", 18, -70)
exploreEversong.view:SetPoint("BOTTOMRIGHT", -12, 12)
exploreEversong.view:Hide()

exploreEversong.summary = exploreEversong.view:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
exploreEversong.summary:SetPoint("TOPLEFT", 0, 0)
exploreEversong.summary:SetJustifyH("LEFT")

exploreEversong.criteriaTitle = exploreEversong.view:CreateFontString(nil, "OVERLAY", "GameFontNormal")
exploreEversong.criteriaTitle:SetPoint("TOPLEFT", 0, -36)
exploreEversong.criteriaTitle:SetText(UIText("LABEL_REWARD"))

do
    local reward = CreateAchievementRewardDisplay(exploreEversong.view, -64)
    exploreEversong.rewardIcon = reward.icon
    exploreEversong.rewardLabel = reward.label
    exploreEversong.rewardButton = reward.button
end

exploreEversong.detailTitle = exploreEversong.view:CreateFontString(nil, "OVERLAY", "GameFontNormal")
exploreEversong.detailTitle:SetPoint("TOPLEFT", 0, -110)
exploreEversong.detailTitle:SetText(UIText("LABEL_DETAILS"))

exploreEversong.emptyText = exploreEversong.view:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
exploreEversong.emptyText:SetPoint("TOPLEFT", 0, -138)
exploreEversong.emptyText:SetPoint("RIGHT", -12, 0)
exploreEversong.emptyText:SetJustifyH("LEFT")
exploreEversong.emptyText:SetWordWrap(true)
exploreEversong.emptyText:SetText("|cffb8b8b8" .. GetTrackedAchievementEntriesUnavailableText(ACH.EXPLORE_EVERSONG_WOODS, "Explore Eversong Woods") .. "|r")

exploreEversong.rows = {}
for i = 1, 12 do
    local row = CreateFrame("Button", nil, exploreEversong.view, "BackdropTemplate")
    row:SetPoint("TOPLEFT", 0, -138 - ((i - 1) * 24))
    row:SetPoint("TOPRIGHT", -12, -138 - ((i - 1) * 24))
    row:SetHeight(20)
    row:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        edgeSize = 10,
        insets = { left = 2, right = 2, top = 2, bottom = 2 }
    })
    row.Text = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    row.Text:SetPoint("LEFT", 8, 0)
    row.Text:SetPoint("RIGHT", -8, 0)
    row.Text:SetJustifyH("LEFT")
    row.Text:SetWordWrap(false)
    row:Hide()
    exploreEversong.rows[i] = row
end

exploreVoidstorm.view = CreateFrame("Frame", nil, AchievementView)
exploreVoidstorm.view:SetPoint("TOPLEFT", 18, -70)
exploreVoidstorm.view:SetPoint("BOTTOMRIGHT", -12, 12)
exploreVoidstorm.view:Hide()

exploreVoidstorm.summary = exploreVoidstorm.view:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
exploreVoidstorm.summary:SetPoint("TOPLEFT", 0, 0)
exploreVoidstorm.summary:SetJustifyH("LEFT")

exploreVoidstorm.criteriaTitle = exploreVoidstorm.view:CreateFontString(nil, "OVERLAY", "GameFontNormal")
exploreVoidstorm.criteriaTitle:SetPoint("TOPLEFT", 0, -36)
exploreVoidstorm.criteriaTitle:SetText(UIText("LABEL_REWARD"))

do
    local reward = CreateAchievementRewardDisplay(exploreVoidstorm.view, -64)
    exploreVoidstorm.rewardIcon = reward.icon
    exploreVoidstorm.rewardLabel = reward.label
    exploreVoidstorm.rewardButton = reward.button
end

exploreVoidstorm.detailTitle = exploreVoidstorm.view:CreateFontString(nil, "OVERLAY", "GameFontNormal")
exploreVoidstorm.detailTitle:SetPoint("TOPLEFT", 0, -110)
exploreVoidstorm.detailTitle:SetText(UIText("LABEL_DETAILS"))

exploreVoidstorm.emptyText = exploreVoidstorm.view:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
exploreVoidstorm.emptyText:SetPoint("TOPLEFT", 0, -138)
exploreVoidstorm.emptyText:SetPoint("RIGHT", -12, 0)
exploreVoidstorm.emptyText:SetJustifyH("LEFT")
exploreVoidstorm.emptyText:SetWordWrap(true)
exploreVoidstorm.emptyText:SetText("|cffb8b8b8" .. GetTrackedAchievementEntriesUnavailableText(ACH.EXPLORE_VOIDSTORM, "Explore Voidstorm") .. "|r")

exploreVoidstorm.rows = {}
for i = 1, 12 do
    local row = CreateFrame("Button", nil, exploreVoidstorm.view, "BackdropTemplate")
    row:SetPoint("TOPLEFT", 0, -138 - ((i - 1) * 24))
    row:SetPoint("TOPRIGHT", -12, -138 - ((i - 1) * 24))
    row:SetHeight(20)
    row:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        edgeSize = 10,
        insets = { left = 2, right = 2, top = 2, bottom = 2 }
    })
    row.Text = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    row.Text:SetPoint("LEFT", 8, 0)
    row.Text:SetPoint("RIGHT", -8, 0)
    row.Text:SetJustifyH("LEFT")
    row.Text:SetWordWrap(false)
    row:Hide()
    exploreVoidstorm.rows[i] = row
end

thrillOfTheChase.view = CreateFrame("Frame", nil, AchievementView)
thrillOfTheChase.view:SetPoint("TOPLEFT", 18, -70)
thrillOfTheChase.view:SetPoint("BOTTOMRIGHT", -12, 12)
thrillOfTheChase.view:Hide()

thrillOfTheChase.summary = thrillOfTheChase.view:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
thrillOfTheChase.summary:SetPoint("TOPLEFT", 0, 0)
thrillOfTheChase.summary:SetJustifyH("LEFT")

thrillOfTheChase.criteriaTitle = thrillOfTheChase.view:CreateFontString(nil, "OVERLAY", "GameFontNormal")
thrillOfTheChase.criteriaTitle:SetPoint("TOPLEFT", 0, -36)
thrillOfTheChase.criteriaTitle:SetText(UIText("LABEL_REWARD"))

do
    local reward = CreateAchievementRewardDisplay(thrillOfTheChase.view, -64)
    thrillOfTheChase.rewardIcon = reward.icon
    thrillOfTheChase.rewardLabel = reward.label
    thrillOfTheChase.rewardButton = reward.button
end

thrillOfTheChase.detailTitle = thrillOfTheChase.view:CreateFontString(nil, "OVERLAY", "GameFontNormal")
thrillOfTheChase.detailTitle:SetPoint("TOPLEFT", 0, -110)
thrillOfTheChase.detailTitle:SetText(UIText("LABEL_DETAILS"))

thrillOfTheChase.emptyText = thrillOfTheChase.view:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
thrillOfTheChase.emptyText:SetPoint("TOPLEFT", 0, -138)
thrillOfTheChase.emptyText:SetPoint("RIGHT", -12, 0)
thrillOfTheChase.emptyText:SetJustifyH("LEFT")
thrillOfTheChase.emptyText:SetWordWrap(true)
thrillOfTheChase.emptyText:SetText("|cffb8b8b8" .. GetTrackedAchievementEntriesUnavailableText(ACH.THRILL_OF_THE_CHASE, "Thrill of the Chase") .. "|r")

thrillOfTheChase.rows = {}
for i = 1, 12 do
    local row = CreateFrame("Button", nil, thrillOfTheChase.view, "BackdropTemplate")
    row:SetPoint("TOPLEFT", 0, -138 - ((i - 1) * 24))
    row:SetPoint("TOPRIGHT", -12, -138 - ((i - 1) * 24))
    row:SetHeight(20)
    row:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        edgeSize = 10,
        insets = { left = 2, right = 2, top = 2, bottom = 2 }
    })
    row.Text = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    row.Text:SetPoint("LEFT", 8, 0)
    row.Text:SetPoint("RIGHT", -8, 0)
    row.Text:SetJustifyH("LEFT")
    row.Text:SetWordWrap(false)
    row:Hide()
    thrillOfTheChase.rows[i] = row
end

noTimeToPaws.view = CreateFrame("Frame", nil, AchievementView)
noTimeToPaws.view:SetPoint("TOPLEFT", 18, -70)
noTimeToPaws.view:SetPoint("BOTTOMRIGHT", -12, 12)
noTimeToPaws.view:Hide()

noTimeToPaws.summary = noTimeToPaws.view:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
noTimeToPaws.summary:SetPoint("TOPLEFT", 0, 0)
noTimeToPaws.summary:SetJustifyH("LEFT")

noTimeToPaws.criteriaTitle = noTimeToPaws.view:CreateFontString(nil, "OVERLAY", "GameFontNormal")
noTimeToPaws.criteriaTitle:SetPoint("TOPLEFT", 0, -36)
noTimeToPaws.criteriaTitle:SetText(UIText("LABEL_REWARD"))

do
    local reward = CreateAchievementRewardDisplay(noTimeToPaws.view, -64)
    noTimeToPaws.rewardIcon = reward.icon
    noTimeToPaws.rewardLabel = reward.label
    noTimeToPaws.rewardButton = reward.button
end

noTimeToPaws.detailTitle = noTimeToPaws.view:CreateFontString(nil, "OVERLAY", "GameFontNormal")
noTimeToPaws.detailTitle:SetPoint("TOPLEFT", 0, -110)
noTimeToPaws.detailTitle:SetText(UIText("LABEL_DETAILS"))

noTimeToPaws.emptyText = noTimeToPaws.view:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
noTimeToPaws.emptyText:SetPoint("TOPLEFT", 0, -138)
noTimeToPaws.emptyText:SetPoint("RIGHT", -12, 0)
noTimeToPaws.emptyText:SetJustifyH("LEFT")
noTimeToPaws.emptyText:SetWordWrap(true)
noTimeToPaws.emptyText:SetText("|cffb8b8b8" .. GetTrackedAchievementEntriesUnavailableText(ACH.NO_TIME_TO_PAWS, "No Time to Paws") .. "|r")

noTimeToPaws.rows = {}
for i = 1, 12 do
    local row = CreateFrame("Button", nil, noTimeToPaws.view, "BackdropTemplate")
    row:SetPoint("TOPLEFT", 0, -138 - ((i - 1) * 24))
    row:SetPoint("TOPRIGHT", -12, -138 - ((i - 1) * 24))
    row:SetHeight(20)
    row:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        edgeSize = 10,
        insets = { left = 2, right = 2, top = 2, bottom = 2 }
    })
    row.Text = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    row.Text:SetPoint("LEFT", 8, 0)
    row.Text:SetPoint("RIGHT", -8, 0)
    row.Text:SetJustifyH("LEFT")
    row.Text:SetWordWrap(false)
    row:Hide()
    noTimeToPaws.rows[i] = row
end

fromTheCradleToTheGrave.view = CreateFrame("Frame", nil, AchievementView)
fromTheCradleToTheGrave.view:SetPoint("TOPLEFT", 18, -70)
fromTheCradleToTheGrave.view:SetPoint("BOTTOMRIGHT", -12, 12)
fromTheCradleToTheGrave.view:Hide()

fromTheCradleToTheGrave.summary = fromTheCradleToTheGrave.view:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
fromTheCradleToTheGrave.summary:SetPoint("TOPLEFT", 0, 0)
fromTheCradleToTheGrave.summary:SetJustifyH("LEFT")

fromTheCradleToTheGrave.criteriaTitle = fromTheCradleToTheGrave.view:CreateFontString(nil, "OVERLAY", "GameFontNormal")
fromTheCradleToTheGrave.criteriaTitle:SetPoint("TOPLEFT", 0, -36)
fromTheCradleToTheGrave.criteriaTitle:SetText(UIText("LABEL_REWARD"))

do
    local reward = CreateAchievementRewardDisplay(fromTheCradleToTheGrave.view, -64)
    fromTheCradleToTheGrave.rewardIcon = reward.icon
    fromTheCradleToTheGrave.rewardLabel = reward.label
    fromTheCradleToTheGrave.rewardButton = reward.button
end

fromTheCradleToTheGrave.detailTitle = fromTheCradleToTheGrave.view:CreateFontString(nil, "OVERLAY", "GameFontNormal")
fromTheCradleToTheGrave.detailTitle:SetPoint("TOPLEFT", 0, -110)
fromTheCradleToTheGrave.detailTitle:SetText(UIText("LABEL_INFO"))

fromTheCradleToTheGrave.emptyText = fromTheCradleToTheGrave.view:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
fromTheCradleToTheGrave.emptyText:SetPoint("TOPLEFT", 0, -138)
fromTheCradleToTheGrave.emptyText:SetPoint("RIGHT", -12, 0)
fromTheCradleToTheGrave.emptyText:SetJustifyH("LEFT")
fromTheCradleToTheGrave.emptyText:SetWordWrap(true)
fromTheCradleToTheGrave.emptyText:SetText("|cffb8b8b8" .. UIText("TEXT_CRADLE_FLIGHT_REQUIREMENT") .. "|r")

fromTheCradleToTheGrave.rows = {}
for i = 1, 4 do
    local row = CreateFrame("Frame", nil, fromTheCradleToTheGrave.view, "BackdropTemplate")
    row:SetSize(220, 22)
    local col = (i - 1) % 2
    local rowIndex = math.floor((i - 1) / 2)
    row:SetPoint("TOPLEFT", 0 + (col * 236), -170 - (rowIndex * 26))
    row:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        edgeSize = 10,
        insets = { left = 2, right = 2, top = 2, bottom = 2 }
    })
    row.Text = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    row.Text:SetPoint("LEFT", 8, 0)
    row.Text:SetPoint("RIGHT", -8, 0)
    row.Text:SetJustifyH("LEFT")
    row.Text:SetWordWrap(false)
    row:Hide()
    fromTheCradleToTheGrave.rows[i] = row
end

chroniclerOfTheHaranir.view = CreateFrame("Frame", nil, AchievementView)
chroniclerOfTheHaranir.view:SetPoint("TOPLEFT", 18, -70)
chroniclerOfTheHaranir.view:SetPoint("BOTTOMRIGHT", -12, 12)
chroniclerOfTheHaranir.view:Hide()

chroniclerOfTheHaranir.summary = chroniclerOfTheHaranir.view:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
chroniclerOfTheHaranir.summary:SetPoint("TOPLEFT", 0, 0)
chroniclerOfTheHaranir.summary:SetJustifyH("LEFT")

chroniclerOfTheHaranir.criteriaTitle = chroniclerOfTheHaranir.view:CreateFontString(nil, "OVERLAY", "GameFontNormal")
chroniclerOfTheHaranir.criteriaTitle:SetPoint("TOPLEFT", 0, -36)
chroniclerOfTheHaranir.criteriaTitle:SetText(UIText("LABEL_REWARD"))

do
    local reward = CreateAchievementRewardDisplay(chroniclerOfTheHaranir.view, -64)
    chroniclerOfTheHaranir.rewardIcon = reward.icon
    chroniclerOfTheHaranir.rewardLabel = reward.label
    chroniclerOfTheHaranir.rewardButton = reward.button
end

chroniclerOfTheHaranir.detailTitle = chroniclerOfTheHaranir.view:CreateFontString(nil, "OVERLAY", "GameFontNormal")
chroniclerOfTheHaranir.detailTitle:SetPoint("TOPLEFT", 0, -110)
chroniclerOfTheHaranir.detailTitle:SetText(UIText("LABEL_CRITERIA"))

chroniclerOfTheHaranir.noteText = chroniclerOfTheHaranir.view:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
chroniclerOfTheHaranir.noteText:SetPoint("TOPLEFT", 0, -138)
chroniclerOfTheHaranir.noteText:SetPoint("RIGHT", -12, 0)
chroniclerOfTheHaranir.noteText:SetJustifyH("LEFT")
chroniclerOfTheHaranir.noteText:SetWordWrap(true)
chroniclerOfTheHaranir.noteText:SetText("|cffb8b8b8" .. UIText("NOTE_HARANIR_JOURNAL_AVAILABILITY") .. "|r")

chroniclerOfTheHaranir.emptyText = chroniclerOfTheHaranir.view:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
chroniclerOfTheHaranir.emptyText:SetPoint("TOPLEFT", 0, -162)
chroniclerOfTheHaranir.emptyText:SetPoint("RIGHT", -12, 0)
chroniclerOfTheHaranir.emptyText:SetJustifyH("LEFT")
chroniclerOfTheHaranir.emptyText:SetWordWrap(true)
chroniclerOfTheHaranir.emptyText:SetText("|cffb8b8b8" .. UIText("TEXT_HARANIR_JOURNAL_INSTRUCTION") .. "|r")

chroniclerOfTheHaranir.rows = {}
for i = 1, 22 do
    local row = CreateFrame("Frame", nil, chroniclerOfTheHaranir.view, "BackdropTemplate")
    row:SetSize(220, 22)
    local col = (i - 1) % 2
    local rowIndex = math.floor((i - 1) / 2)
    row:SetPoint("TOPLEFT", 0 + (col * 236), -194 - (rowIndex * 26))
    row:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        edgeSize = 10,
        insets = { left = 2, right = 2, top = 2, bottom = 2 }
    })
    row.Text = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    row.Text:SetPoint("LEFT", 8, 0)
    row.Text:SetPoint("RIGHT", -8, 0)
    row.Text:SetJustifyH("LEFT")
    row.Text:SetWordWrap(false)
    row:Hide()
    chroniclerOfTheHaranir.rows[i] = row
end

legendsNeverDie.view = CreateFrame("Frame", nil, AchievementView)
legendsNeverDie.view:SetPoint("TOPLEFT", 18, -70)
legendsNeverDie.view:SetPoint("BOTTOMRIGHT", -12, 12)
legendsNeverDie.view:Hide()

legendsNeverDie.summary = legendsNeverDie.view:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
legendsNeverDie.summary:SetPoint("TOPLEFT", 0, 0)
legendsNeverDie.summary:SetJustifyH("LEFT")

legendsNeverDie.criteriaTitle = legendsNeverDie.view:CreateFontString(nil, "OVERLAY", "GameFontNormal")
legendsNeverDie.criteriaTitle:SetPoint("TOPLEFT", 0, -36)
legendsNeverDie.criteriaTitle:SetText(UIText("LABEL_REWARD"))

do
    local reward = CreateAchievementRewardDisplay(legendsNeverDie.view, -64)
    legendsNeverDie.rewardIcon = reward.icon
    legendsNeverDie.rewardLabel = reward.label
    legendsNeverDie.rewardButton = reward.button
end

legendsNeverDie.detailTitle = legendsNeverDie.view:CreateFontString(nil, "OVERLAY", "GameFontNormal")
legendsNeverDie.detailTitle:SetPoint("TOPLEFT", 0, -110)
legendsNeverDie.detailTitle:SetText(UIText("LABEL_CRITERIA"))

legendsNeverDie.noteText = legendsNeverDie.view:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
legendsNeverDie.noteText:SetPoint("TOPLEFT", 0, -138)
legendsNeverDie.noteText:SetPoint("RIGHT", -12, 0)
legendsNeverDie.noteText:SetJustifyH("LEFT")
legendsNeverDie.noteText:SetWordWrap(true)
legendsNeverDie.noteText:SetText("|cffb8b8b8" .. UIText("NOTE_HARANIR_LEGENDS_WEEKLY_ESTIMATE") .. "|r")

legendsNeverDie.emptyText = legendsNeverDie.view:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
legendsNeverDie.emptyText:SetPoint("TOPLEFT", 0, -162)
legendsNeverDie.emptyText:SetPoint("RIGHT", -12, 0)
legendsNeverDie.emptyText:SetJustifyH("LEFT")
legendsNeverDie.emptyText:SetWordWrap(true)
legendsNeverDie.emptyText:SetText("|cffb8b8b8" .. UIText("TEXT_HARANIR_LEGEND_DEFENSE_INSTRUCTION") .. "|r")

legendsNeverDie.rows = {}
for i = 1, 8 do
    local row = CreateFrame("Frame", nil, legendsNeverDie.view, "BackdropTemplate")
    row:SetSize(220, 22)
    local col = (i - 1) % 2
    local rowIndex = math.floor((i - 1) / 2)
    row:SetPoint("TOPLEFT", 0 + (col * 236), -194 - (rowIndex * 26))
    row:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        edgeSize = 10,
        insets = { left = 2, right = 2, top = 2, bottom = 2 }
    })
    row.Text = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    row.Text:SetPoint("LEFT", 8, 0)
    row.Text:SetPoint("RIGHT", -8, 0)
    row.Text:SetJustifyH("LEFT")
    row.Text:SetWordWrap(false)
    row:Hide()
    legendsNeverDie.rows[i] = row
end

dustEmOff.view = CreateFrame("Frame", nil, AchievementView)
dustEmOff.view:SetPoint("TOPLEFT", 18, -70)
dustEmOff.view:SetPoint("BOTTOMRIGHT", -12, 12)
dustEmOff.view:Hide()

dustEmOff.summary = dustEmOff.view:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
dustEmOff.summary:SetPoint("TOPLEFT", 0, 0)
dustEmOff.summary:SetJustifyH("LEFT")

dustEmOff.criteriaTitle = dustEmOff.view:CreateFontString(nil, "OVERLAY", "GameFontNormal")
dustEmOff.criteriaTitle:SetPoint("TOPLEFT", 0, -36)
dustEmOff.criteriaTitle:SetText(UIText("LABEL_REWARD"))

do
    local reward = CreateAchievementRewardDisplay(dustEmOff.view, -64)
    dustEmOff.rewardIcon = reward.icon
    dustEmOff.rewardLabel = reward.label
    dustEmOff.rewardButton = reward.button
end

dustEmOff.detailTitle = dustEmOff.view:CreateFontString(nil, "OVERLAY", "GameFontNormal")
dustEmOff.detailTitle:SetPoint("TOPLEFT", 0, -110)
dustEmOff.detailTitle:SetText(UIText("LABEL_ACHIEVEMENT_GROUPS"))

dustEmOff.groupBackBtn = CreateFrame("Button", nil, dustEmOff.view, "BackdropTemplate")
dustEmOff.groupBackBtn:SetSize(90, 22)
dustEmOff.groupBackBtn:SetPoint("TOPRIGHT", -8, -110)
dustEmOff.groupBackBtn:SetBackdrop({
    bgFile = "Interface\\Buttons\\WHITE8X8",
    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    edgeSize = 10,
    insets = { left = 2, right = 2, top = 2, bottom = 2 }
})
dustEmOff.groupBackBtn.Text = dustEmOff.groupBackBtn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
dustEmOff.groupBackBtn.Text:SetPoint("CENTER")
dustEmOff.groupBackBtn.Text:SetText(UIText("BUTTON_BACK_TO_GROUPS"))
dustEmOff.groupBackBtn:Hide()

dustEmOff.noteText = dustEmOff.view:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
dustEmOff.noteText:SetPoint("TOPLEFT", 0, -138)
dustEmOff.noteText:SetPoint("RIGHT", -12, 0)
dustEmOff.noteText:SetJustifyH("LEFT")
dustEmOff.noteText:SetWordWrap(true)
dustEmOff.noteText:SetText("|cffb8b8b8" .. UIText("NOTE_MOTH_TRACKER_GROUPING") .. "|r")

dustEmOff.emptyText = dustEmOff.view:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
dustEmOff.emptyText:SetPoint("TOPLEFT", 0, -170)
dustEmOff.emptyText:SetPoint("RIGHT", -12, 0)
dustEmOff.emptyText:SetJustifyH("LEFT")
dustEmOff.emptyText:SetWordWrap(true)
dustEmOff.emptyText:SetText("|cffb8b8b8" .. UIText("TEXT_COORDINATE_GROUPS_NOT_AVAILABLE") .. "|r")

dustEmOff.groupButtons = {}
for i = 1, 3 do
    local btn = CreateFrame("Button", nil, dustEmOff.view, "BackdropTemplate")
    btn:SetSize(220, 24)
    local col = (i - 1) % 2
    local row = math.floor((i - 1) / 2)
    btn:SetPoint("TOPLEFT", 0 + (col * 236), -202 - (row * 30))
    btn:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        edgeSize = 10,
        insets = { left = 2, right = 2, top = 2, bottom = 2 }
    })
    btn.Text = btn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    btn.Text:SetPoint("LEFT", 8, 0)
    btn.Text:SetPoint("RIGHT", -8, 0)
    btn.Text:SetJustifyH("LEFT")
    btn.Text:SetWordWrap(false)
    btn:Hide()
    dustEmOff.groupButtons[i] = btn
end

dustEmOff.entriesScroll = CreateFrame("ScrollFrame", nil, dustEmOff.view)
dustEmOff.entriesScroll:SetPoint("TOPLEFT", 0, -238)
dustEmOff.entriesScroll:SetPoint("BOTTOMRIGHT", -4, 8)
dustEmOff.entriesScroll:EnableMouseWheel(true)

dustEmOff.entriesContent = CreateFrame("Frame", nil, dustEmOff.entriesScroll)
dustEmOff.entriesContent:SetSize(472, 1)
dustEmOff.entriesScroll:SetScrollChild(dustEmOff.entriesContent)
dustEmOff.entriesScroll:SetScript("OnMouseWheel", function(self, delta)
    local current = self:GetVerticalScroll()
    local maxScroll = math.max(0, dustEmOff.entriesContent:GetHeight() - self:GetHeight())
    self:SetVerticalScroll(math.max(0, math.min(maxScroll, current - (delta * 40))))
end)

dustEmOff.entryButtons = {}
for i = 1, 40 do
    local btn = CreateFrame("Button", nil, dustEmOff.entriesContent, "BackdropTemplate")
    btn:SetSize(170, 22)
    local col = (i - 1) % 4
    local row = math.floor((i - 1) / 4)
    btn:SetPoint("TOPLEFT", 30 + (col * 194), 0 - (row * 26))
    btn:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        edgeSize = 10,
        insets = { left = 2, right = 2, top = 2, bottom = 2 }
    })
    btn.IndexText = dustEmOff.entriesContent:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    btn.IndexText:SetPoint("RIGHT", btn, "LEFT", -6, 0)
    btn.IndexText:SetWidth(22)
    btn.IndexText:SetJustifyH("RIGHT")
    btn.IndexText:SetJustifyV("MIDDLE")
    btn.IndexText:Hide()
    btn.Text = btn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    btn.Text:SetPoint("LEFT", 8, 0)
    btn.Text:SetPoint("RIGHT", -8, 0)
    btn.Text:SetJustifyH("LEFT")
    btn.Text:SetWordWrap(false)
    btn:Hide()
    dustEmOff.entryButtons[i] = btn
end

aSingularProblem.view = CreateFrame("Frame", nil, AchievementView)
aSingularProblem.view:SetPoint("TOPLEFT", 18, -70)
aSingularProblem.view:SetPoint("BOTTOMRIGHT", -12, 12)
aSingularProblem.view:Hide()

aSingularProblem.summary = aSingularProblem.view:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
aSingularProblem.summary:SetPoint("TOPLEFT", 0, 0)
aSingularProblem.summary:SetJustifyH("LEFT")

aSingularProblem.criteriaTitle = aSingularProblem.view:CreateFontString(nil, "OVERLAY", "GameFontNormal")
aSingularProblem.criteriaTitle:SetPoint("TOPLEFT", 0, -36)
aSingularProblem.criteriaTitle:SetText(UIText("LABEL_REWARD"))

do
    local reward = CreateAchievementRewardDisplay(aSingularProblem.view, -64)
    aSingularProblem.rewardIcon = reward.icon
    aSingularProblem.rewardLabel = reward.label
    aSingularProblem.rewardButton = reward.button
end

aSingularProblem.detailTitle = aSingularProblem.view:CreateFontString(nil, "OVERLAY", "GameFontNormal")
aSingularProblem.detailTitle:SetPoint("TOPLEFT", 0, -110)
aSingularProblem.detailTitle:SetText(UIText("LABEL_CRITERIA"))

aSingularProblem.eventButton = CreateFrame("Button", nil, aSingularProblem.view, "BackdropTemplate")
aSingularProblem.eventButton:SetSize(120, 24)
aSingularProblem.eventButton:SetPoint("TOPLEFT", 0, -138)
aSingularProblem.eventButton:SetBackdrop({
    bgFile = "Interface\\Buttons\\WHITE8X8",
    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    edgeSize = 10,
    insets = { left = 2, right = 2, top = 2, bottom = 2 }
})
aSingularProblem.eventButton.Text = aSingularProblem.eventButton:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
aSingularProblem.eventButton.Text:SetPoint("CENTER")
aSingularProblem.eventButton.Text:SetText(UIText("WORLD_EVENT_STORMARION"))

aSingularProblem.emptyText = aSingularProblem.view:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
aSingularProblem.emptyText:SetPoint("TOPLEFT", 0, -170)
aSingularProblem.emptyText:SetPoint("RIGHT", -12, 0)
aSingularProblem.emptyText:SetJustifyH("LEFT")
aSingularProblem.emptyText:SetWordWrap(true)
aSingularProblem.emptyText:SetText("|cffb8b8b8" .. GetTrackedAchievementEntriesUnavailableText(ACH.A_SINGULAR_PROBLEM, "A Singular Problem") .. "|r")

aSingularProblem.rows = {}
for i = 1, 3 do
    local row = CreateFrame("Button", nil, aSingularProblem.view, "BackdropTemplate")
    row:SetSize(220, 24)
    local col = (i - 1) % 2
    local rowIndex = math.floor((i - 1) / 2)
    row:SetPoint("TOPLEFT", 0 + (col * 236), -170 - (rowIndex * 30))
    row:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        edgeSize = 10,
        insets = { left = 2, right = 2, top = 2, bottom = 2 }
    })
    row.Text = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    row.Text:SetPoint("LEFT", 8, 0)
    row.Text:SetPoint("RIGHT", -8, 0)
    row.Text:SetJustifyH("LEFT")
    row.Text:SetWordWrap(false)
    row:Hide()
    aSingularProblem.rows[i] = row
end

exploreZulaman.view = CreateFrame("Frame", nil, AchievementView)
exploreZulaman.view:SetPoint("TOPLEFT", 18, -70)
exploreZulaman.view:SetPoint("BOTTOMRIGHT", -12, 12)
exploreZulaman.view:Hide()

exploreZulaman.summary = exploreZulaman.view:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
exploreZulaman.summary:SetPoint("TOPLEFT", 0, 0)
exploreZulaman.summary:SetJustifyH("LEFT")

exploreZulaman.criteriaTitle = exploreZulaman.view:CreateFontString(nil, "OVERLAY", "GameFontNormal")
exploreZulaman.criteriaTitle:SetPoint("TOPLEFT", 0, -36)
exploreZulaman.criteriaTitle:SetText(UIText("LABEL_REWARD"))

do
    local reward = CreateAchievementRewardDisplay(exploreZulaman.view, -64)
    exploreZulaman.rewardIcon = reward.icon
    exploreZulaman.rewardLabel = reward.label
    exploreZulaman.rewardButton = reward.button
end

exploreZulaman.detailTitle = exploreZulaman.view:CreateFontString(nil, "OVERLAY", "GameFontNormal")
exploreZulaman.detailTitle:SetPoint("TOPLEFT", 0, -110)
exploreZulaman.detailTitle:SetText(UIText("LABEL_DETAILS"))

exploreZulaman.emptyText = exploreZulaman.view:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
exploreZulaman.emptyText:SetPoint("TOPLEFT", 0, -138)
exploreZulaman.emptyText:SetPoint("RIGHT", -12, 0)
exploreZulaman.emptyText:SetJustifyH("LEFT")
exploreZulaman.emptyText:SetWordWrap(true)
exploreZulaman.emptyText:SetText("|cffb8b8b8" .. GetTrackedAchievementEntriesUnavailableText(ACH.EXPLORE_ZULAMAN, "Explore Zul'Aman") .. "|r")

exploreZulaman.rows = {}
for i = 1, 12 do
    local row = CreateFrame("Button", nil, exploreZulaman.view, "BackdropTemplate")
    row:SetPoint("TOPLEFT", 0, -138 - ((i - 1) * 24))
    row:SetPoint("TOPRIGHT", -12, -138 - ((i - 1) * 24))
    row:SetHeight(20)
    row:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        edgeSize = 10,
        insets = { left = 2, right = 2, top = 2, bottom = 2 }
    })
    row.Text = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    row.Text:SetPoint("LEFT", 8, 0)
    row.Text:SetPoint("RIGHT", -8, 0)
    row.Text:SetJustifyH("LEFT")
    row.Text:SetWordWrap(false)
    row:Hide()
    exploreZulaman.rows[i] = row
end

exploreHarandar.view = CreateFrame("Frame", nil, AchievementView)
exploreHarandar.view:SetPoint("TOPLEFT", 18, -70)
exploreHarandar.view:SetPoint("BOTTOMRIGHT", -12, 12)
exploreHarandar.view:Hide()

exploreHarandar.summary = exploreHarandar.view:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
exploreHarandar.summary:SetPoint("TOPLEFT", 0, 0)
exploreHarandar.summary:SetJustifyH("LEFT")

exploreHarandar.criteriaTitle = exploreHarandar.view:CreateFontString(nil, "OVERLAY", "GameFontNormal")
exploreHarandar.criteriaTitle:SetPoint("TOPLEFT", 0, -36)
exploreHarandar.criteriaTitle:SetText(UIText("LABEL_REWARD"))

do
    local reward = CreateAchievementRewardDisplay(exploreHarandar.view, -64)
    exploreHarandar.rewardIcon = reward.icon
    exploreHarandar.rewardLabel = reward.label
    exploreHarandar.rewardButton = reward.button
end

exploreHarandar.detailTitle = exploreHarandar.view:CreateFontString(nil, "OVERLAY", "GameFontNormal")
exploreHarandar.detailTitle:SetPoint("TOPLEFT", 0, -110)
exploreHarandar.detailTitle:SetText(UIText("LABEL_DETAILS"))

exploreHarandar.emptyText = exploreHarandar.view:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
exploreHarandar.emptyText:SetPoint("TOPLEFT", 0, -138)
exploreHarandar.emptyText:SetPoint("RIGHT", -12, 0)
exploreHarandar.emptyText:SetJustifyH("LEFT")
exploreHarandar.emptyText:SetWordWrap(true)
exploreHarandar.emptyText:SetText("|cffb8b8b8" .. GetTrackedAchievementEntriesUnavailableText(ACH.EXPLORE_HARANDAR, "Explore Harandar") .. "|r")

exploreHarandar.rows = {}
for i = 1, 12 do
    local row = CreateFrame("Button", nil, exploreHarandar.view, "BackdropTemplate")
    row:SetPoint("TOPLEFT", 0, -138 - ((i - 1) * 24))
    row:SetPoint("TOPRIGHT", -12, -138 - ((i - 1) * 24))
    row:SetHeight(20)
    row:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        edgeSize = 10,
        insets = { left = 2, right = 2, top = 2, bottom = 2 }
    })
    row.Text = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    row.Text:SetPoint("LEFT", 8, 0)
    row.Text:SetPoint("RIGHT", -8, 0)
    row.Text:SetJustifyH("LEFT")
    row.Text:SetWordWrap(false)
    row:Hide()
    exploreHarandar.rows[i] = row
end

abundanceProsperous.view = CreateFrame("Frame", nil, AchievementView)
abundanceProsperous.view:SetPoint("TOPLEFT", 18, -70)
abundanceProsperous.view:SetPoint("BOTTOMRIGHT", -12, 12)
abundanceProsperous.view:Hide()

abundanceProsperous.summary = abundanceProsperous.view:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
abundanceProsperous.summary:SetPoint("TOPLEFT", 0, 0)
abundanceProsperous.summary:SetJustifyH("LEFT")

abundanceProsperous.criteriaTitle = abundanceProsperous.view:CreateFontString(nil, "OVERLAY", "GameFontNormal")
abundanceProsperous.criteriaTitle:SetPoint("TOPLEFT", 0, -36)
abundanceProsperous.criteriaTitle:SetText(UIText("LABEL_REWARD"))

do
    local reward = CreateAchievementRewardDisplay(abundanceProsperous.view, -64)
    abundanceProsperous.rewardIcon = reward.icon
    abundanceProsperous.rewardLabel = reward.label
    abundanceProsperous.rewardButton = reward.button
end

abundanceProsperous.detailTitle = abundanceProsperous.view:CreateFontString(nil, "OVERLAY", "GameFontNormal")
abundanceProsperous.detailTitle:SetPoint("TOPLEFT", 0, -110)
abundanceProsperous.detailTitle:SetText(UIText("LABEL_DETAILS"))

abundanceProsperous.emptyText = abundanceProsperous.view:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
abundanceProsperous.emptyText:SetPoint("TOPLEFT", 0, -138)
abundanceProsperous.emptyText:SetPoint("RIGHT", -12, 0)
abundanceProsperous.emptyText:SetJustifyH("LEFT")
abundanceProsperous.emptyText:SetWordWrap(true)
abundanceProsperous.emptyText:SetText("|cffb8b8b8" .. GetTrackedAchievementEntriesUnavailableText(ACH.ABUNDANCE_PROSPEROUS_PLENTITUDE, "Abundance: Prosperous Plentitude!") .. "|r")

abundanceProsperous.rows = {}
for i = 1, 8 do
    local row = CreateFrame("Button", nil, abundanceProsperous.view, "BackdropTemplate")
    row:SetPoint("TOPLEFT", 0, -170 - ((i - 1) * 24))
    row:SetPoint("TOPRIGHT", -12, -170 - ((i - 1) * 24))
    row:SetHeight(20)
    row:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        edgeSize = 10,
        insets = { left = 2, right = 2, top = 2, bottom = 2 }
    })
    row.Text = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    row.Text:SetPoint("LEFT", 8, 0)
    row.Text:SetPoint("RIGHT", -8, 0)
    row.Text:SetJustifyH("LEFT")
    row.Text:SetWordWrap(false)
    row:Hide()
    abundanceProsperous.rows[i] = row
end

altarOfBlessings.view = CreateFrame("Frame", nil, AchievementView)
altarOfBlessings.view:SetPoint("TOPLEFT", 18, -70)
altarOfBlessings.view:SetPoint("BOTTOMRIGHT", -12, 12)
altarOfBlessings.view:Hide()

altarOfBlessings.summary = altarOfBlessings.view:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
altarOfBlessings.summary:SetPoint("TOPLEFT", 0, 0)
altarOfBlessings.summary:SetJustifyH("LEFT")

altarOfBlessings.criteriaTitle = altarOfBlessings.view:CreateFontString(nil, "OVERLAY", "GameFontNormal")
altarOfBlessings.criteriaTitle:SetPoint("TOPLEFT", 0, -36)
altarOfBlessings.criteriaTitle:SetText(UIText("LABEL_REWARD"))

do
    local reward = CreateAchievementRewardDisplay(altarOfBlessings.view, -64)
    altarOfBlessings.rewardIcon = reward.icon
    altarOfBlessings.rewardLabel = reward.label
    altarOfBlessings.rewardButton = reward.button
end

altarOfBlessings.detailTitle = altarOfBlessings.view:CreateFontString(nil, "OVERLAY", "GameFontNormal")
altarOfBlessings.detailTitle:SetPoint("TOPLEFT", 0, -110)
altarOfBlessings.detailTitle:SetText(UIText("LABEL_CRITERIA"))

altarOfBlessings.emptyText = altarOfBlessings.view:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
altarOfBlessings.emptyText:SetPoint("TOPLEFT", 0, -138)
altarOfBlessings.emptyText:SetPoint("RIGHT", -12, 0)
altarOfBlessings.emptyText:SetJustifyH("LEFT")
altarOfBlessings.emptyText:SetWordWrap(true)
altarOfBlessings.emptyText:SetText("|cffb8b8b8" .. UIText("TEXT_BLESSING_EFFECT_INSTRUCTION") .. "|r")

altarOfBlessings.rows = {}
for i = 1, 24 do
    local row = CreateFrame("Frame", nil, altarOfBlessings.view, "BackdropTemplate")
    row:SetSize(220, 22)
    local col = (i - 1) % 2
    local rowIndex = math.floor((i - 1) / 2)
    row:SetPoint("TOPLEFT", 0 + (col * 236), -170 - (rowIndex * 26))
    row:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        edgeSize = 10,
        insets = { left = 2, right = 2, top = 2, bottom = 2 }
    })
    row.Text = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    row.Text:SetPoint("LEFT", 8, 0)
    row.Text:SetPoint("RIGHT", -8, 0)
    row.Text:SetJustifyH("LEFT")
    row.Text:SetWordWrap(false)
    row:Hide()
    altarOfBlessings.rows[i] = row
end

makingAnAmaniOutOfYou.view = CreateFrame("Frame", nil, AchievementView)
makingAnAmaniOutOfYou.view:SetPoint("TOPLEFT", 18, -70)
makingAnAmaniOutOfYou.view:SetPoint("BOTTOMRIGHT", -12, 12)
makingAnAmaniOutOfYou.view:Hide()

makingAnAmaniOutOfYou.summary = makingAnAmaniOutOfYou.view:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
makingAnAmaniOutOfYou.summary:SetPoint("TOPLEFT", 0, 0)
makingAnAmaniOutOfYou.summary:SetJustifyH("LEFT")

makingAnAmaniOutOfYou.criteriaTitle = makingAnAmaniOutOfYou.view:CreateFontString(nil, "OVERLAY", "GameFontNormal")
makingAnAmaniOutOfYou.criteriaTitle:SetPoint("TOPLEFT", 0, -36)
makingAnAmaniOutOfYou.criteriaTitle:SetText(UIText("LABEL_REWARD"))

do
    local reward = CreateAchievementRewardDisplay(makingAnAmaniOutOfYou.view, -64)
    makingAnAmaniOutOfYou.rewardIcon = reward.icon
    makingAnAmaniOutOfYou.rewardLabel = reward.label
    makingAnAmaniOutOfYou.rewardButton = reward.button
end

makingAnAmaniOutOfYou.detailTitle = makingAnAmaniOutOfYou.view:CreateFontString(nil, "OVERLAY", "GameFontNormal")
makingAnAmaniOutOfYou.detailTitle:SetPoint("TOPLEFT", 0, -110)
makingAnAmaniOutOfYou.detailTitle:SetText(UIText("LABEL_CRITERIA"))

makingAnAmaniOutOfYou.emptyText = makingAnAmaniOutOfYou.view:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
makingAnAmaniOutOfYou.emptyText:SetPoint("TOPLEFT", 0, -138)
makingAnAmaniOutOfYou.emptyText:SetPoint("RIGHT", -12, 0)
makingAnAmaniOutOfYou.emptyText:SetJustifyH("LEFT")
makingAnAmaniOutOfYou.emptyText:SetWordWrap(true)
makingAnAmaniOutOfYou.emptyText:SetText("|cffb8b8b8" .. GetTrackedAchievementEntriesUnavailableText(ACH.MAKING_AN_AMANI_OUT_OF_YOU, "Making an Amani Out of You") .. "|r")

makingAnAmaniOutOfYou.childButtons = {}
for i = 1, 6 do
    local btn = CreateFrame("Button", nil, makingAnAmaniOutOfYou.view, "BackdropTemplate")
    btn:SetSize(220, 24)
    local col = (i - 1) % 2
    local row = math.floor((i - 1) / 2)
    btn:SetPoint("TOPLEFT", 0 + (col * 236), -138 - (row * 30))
    btn:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        edgeSize = 10,
        insets = { left = 2, right = 2, top = 2, bottom = 2 }
    })
    btn.Text = btn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    btn.Text:SetPoint("LEFT", 8, 0)
    btn.Text:SetPoint("RIGHT", -8, 0)
    btn.Text:SetJustifyH("LEFT")
    btn.Text:SetWordWrap(false)
    btn:Hide()
    makingAnAmaniOutOfYou.childButtons[i] = btn
end

thatsAlnFolks.view = CreateFrame("Frame", nil, AchievementView)
thatsAlnFolks.view:SetPoint("TOPLEFT", 18, -70)
thatsAlnFolks.view:SetPoint("BOTTOMRIGHT", -12, 12)
thatsAlnFolks.view:Hide()

thatsAlnFolks.summary = thatsAlnFolks.view:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
thatsAlnFolks.summary:SetPoint("TOPLEFT", 0, 0)
thatsAlnFolks.summary:SetJustifyH("LEFT")

thatsAlnFolks.criteriaTitle = thatsAlnFolks.view:CreateFontString(nil, "OVERLAY", "GameFontNormal")
thatsAlnFolks.criteriaTitle:SetPoint("TOPLEFT", 0, -36)
thatsAlnFolks.criteriaTitle:SetText(UIText("LABEL_REWARD"))

do
    local reward = CreateAchievementRewardDisplay(thatsAlnFolks.view, -64)
    thatsAlnFolks.rewardIcon = reward.icon
    thatsAlnFolks.rewardLabel = reward.label
    thatsAlnFolks.rewardButton = reward.button
end

thatsAlnFolks.detailTitle = thatsAlnFolks.view:CreateFontString(nil, "OVERLAY", "GameFontNormal")
thatsAlnFolks.detailTitle:SetPoint("TOPLEFT", 0, -110)
thatsAlnFolks.detailTitle:SetText(UIText("LABEL_CRITERIA"))

thatsAlnFolks.emptyText = thatsAlnFolks.view:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
thatsAlnFolks.emptyText:SetPoint("TOPLEFT", 0, -138)
thatsAlnFolks.emptyText:SetPoint("RIGHT", -12, 0)
thatsAlnFolks.emptyText:SetJustifyH("LEFT")
thatsAlnFolks.emptyText:SetWordWrap(true)
thatsAlnFolks.emptyText:SetText("|cffb8b8b8" .. GetTrackedAchievementEntriesUnavailableText(ACH.THATS_ALN_FOLKS, "That's Aln, Folks!") .. "|r")

thatsAlnFolks.childButtons = {}
for i = 1, 8 do
    local btn = CreateFrame("Button", nil, thatsAlnFolks.view, "BackdropTemplate")
    btn:SetSize(220, 24)
    local col = (i - 1) % 2
    local row = math.floor((i - 1) / 2)
    btn:SetPoint("TOPLEFT", 0 + (col * 236), -138 - (row * 30))
    btn:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        edgeSize = 10,
        insets = { left = 2, right = 2, top = 2, bottom = 2 }
    })
    btn.Text = btn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    btn.Text:SetPoint("LEFT", 8, 0)
    btn.Text:SetPoint("RIGHT", -8, 0)
    btn.Text:SetJustifyH("LEFT")
    btn.Text:SetWordWrap(false)
    btn:Hide()
    thatsAlnFolks.childButtons[i] = btn
end

foreverSong.view = CreateFrame("Frame", nil, AchievementView)
foreverSong.view:SetPoint("TOPLEFT", 18, -70)
foreverSong.view:SetPoint("BOTTOMRIGHT", -12, 12)
foreverSong.view:Hide()

foreverSong.summary = foreverSong.view:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
foreverSong.summary:SetPoint("TOPLEFT", 0, 0)
foreverSong.summary:SetJustifyH("LEFT")

foreverSong.criteriaTitle = foreverSong.view:CreateFontString(nil, "OVERLAY", "GameFontNormal")
foreverSong.criteriaTitle:SetPoint("TOPLEFT", 0, -36)
foreverSong.criteriaTitle:SetText(UIText("LABEL_REWARD"))

do
    local reward = CreateAchievementRewardDisplay(foreverSong.view, -64)
    foreverSong.rewardIcon = reward.icon
    foreverSong.rewardLabel = reward.label
    foreverSong.rewardButton = reward.button
end

foreverSong.detailTitle = foreverSong.view:CreateFontString(nil, "OVERLAY", "GameFontNormal")
foreverSong.detailTitle:SetPoint("TOPLEFT", 0, -110)
foreverSong.detailTitle:SetText(UIText("LABEL_DETAILS"))

foreverSong.emptyText = foreverSong.view:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
foreverSong.emptyText:SetPoint("TOPLEFT", 0, -138)
foreverSong.emptyText:SetPoint("RIGHT", -12, 0)
foreverSong.emptyText:SetJustifyH("LEFT")
foreverSong.emptyText:SetWordWrap(true)
foreverSong.emptyText:SetText("|cffb8b8b8" .. GetTrackedAchievementEntriesUnavailableText(ACH.FOREVER_SONG, "Forever Song") .. "|r")

foreverSong.childButtons = {}
for i = 1, 6 do
    local btn = CreateFrame("Button", nil, foreverSong.view, "BackdropTemplate")
    btn:SetSize(220, 24)
    local col = (i - 1) % 2
    local row = math.floor((i - 1) / 2)
    btn:SetPoint("TOPLEFT", 0 + (col * 236), -138 - (row * 30))
    btn:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        edgeSize = 10,
        insets = { left = 2, right = 2, top = 2, bottom = 2 }
    })
    btn.Text = btn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    btn.Text:SetPoint("LEFT", 8, 0)
    btn.Text:SetPoint("RIGHT", -8, 0)
    btn.Text:SetJustifyH("LEFT")
    btn.Text:SetWordWrap(false)
    btn:Hide()
    foreverSong.childButtons[i] = btn
end

yellingIntoVoidstorm.view = CreateFrame("Frame", nil, AchievementView)
yellingIntoVoidstorm.view:SetPoint("TOPLEFT", 18, -70)
yellingIntoVoidstorm.view:SetPoint("BOTTOMRIGHT", -12, 12)
yellingIntoVoidstorm.view:Hide()

yellingIntoVoidstorm.summary = yellingIntoVoidstorm.view:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
yellingIntoVoidstorm.summary:SetPoint("TOPLEFT", 0, 0)
yellingIntoVoidstorm.summary:SetJustifyH("LEFT")

yellingIntoVoidstorm.criteriaTitle = yellingIntoVoidstorm.view:CreateFontString(nil, "OVERLAY", "GameFontNormal")
yellingIntoVoidstorm.criteriaTitle:SetPoint("TOPLEFT", 0, -36)
yellingIntoVoidstorm.criteriaTitle:SetText(UIText("LABEL_REWARD"))

do
    local reward = CreateAchievementRewardDisplay(yellingIntoVoidstorm.view, -64)
    yellingIntoVoidstorm.rewardIcon = reward.icon
    yellingIntoVoidstorm.rewardLabel = reward.label
    yellingIntoVoidstorm.rewardButton = reward.button
end

yellingIntoVoidstorm.detailTitle = yellingIntoVoidstorm.view:CreateFontString(nil, "OVERLAY", "GameFontNormal")
yellingIntoVoidstorm.detailTitle:SetPoint("TOPLEFT", 0, -110)
yellingIntoVoidstorm.detailTitle:SetText(UIText("LABEL_DETAILS"))

yellingIntoVoidstorm.emptyText = yellingIntoVoidstorm.view:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
yellingIntoVoidstorm.emptyText:SetPoint("TOPLEFT", 0, -138)
yellingIntoVoidstorm.emptyText:SetPoint("RIGHT", -12, 0)
yellingIntoVoidstorm.emptyText:SetJustifyH("LEFT")
yellingIntoVoidstorm.emptyText:SetWordWrap(true)
yellingIntoVoidstorm.emptyText:SetText("|cffb8b8b8" .. GetTrackedAchievementEntriesUnavailableText(ACH.YELLING_INTO_THE_VOIDSTORM, "Yelling into the Voidstorm") .. "|r")

yellingIntoVoidstorm.childButtons = {}
for i = 1, 6 do
    local btn = CreateFrame("Button", nil, yellingIntoVoidstorm.view, "BackdropTemplate")
    btn:SetSize(220, 24)
    local col = (i - 1) % 2
    local row = math.floor((i - 1) / 2)
    btn:SetPoint("TOPLEFT", 0 + (col * 236), -138 - (row * 30))
    btn:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        edgeSize = 10,
        insets = { left = 2, right = 2, top = 2, bottom = 2 }
    })
    btn.Text = btn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    btn.Text:SetPoint("LEFT", 8, 0)
    btn.Text:SetPoint("RIGHT", -8, 0)
    btn.Text:SetJustifyH("LEFT")
    btn.Text:SetWordWrap(false)
    btn:Hide()
    yellingIntoVoidstorm.childButtons[i] = btn
end

lightUpTheNight.view = CreateFrame("Frame", nil, AchievementView)
lightUpTheNight.view:SetPoint("TOPLEFT", 18, -70)
lightUpTheNight.view:SetPoint("BOTTOMRIGHT", -12, 12)
lightUpTheNight.view:Hide()

lightUpTheNight.summary = lightUpTheNight.view:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
lightUpTheNight.summary:SetPoint("TOPLEFT", 0, 0)
lightUpTheNight.summary:SetJustifyH("LEFT")

lightUpTheNight.criteriaTitle = lightUpTheNight.view:CreateFontString(nil, "OVERLAY", "GameFontNormal")
lightUpTheNight.criteriaTitle:SetPoint("TOPLEFT", 0, -36)
lightUpTheNight.criteriaTitle:SetText(UIText("LABEL_REWARD"))

do
    local reward = CreateAchievementRewardDisplay(lightUpTheNight.view, -64)
    lightUpTheNight.rewardIcon = reward.icon
    lightUpTheNight.rewardLabel = reward.label
    lightUpTheNight.rewardButton = reward.button
end

lightUpTheNight.detailTitle = lightUpTheNight.view:CreateFontString(nil, "OVERLAY", "GameFontNormal")
lightUpTheNight.detailTitle:SetPoint("TOPLEFT", 0, -110)
lightUpTheNight.detailTitle:SetText(UIText("LABEL_CRITERIA"))

lightUpTheNight.emptyText = lightUpTheNight.view:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
lightUpTheNight.emptyText:SetPoint("TOPLEFT", 0, -138)
lightUpTheNight.emptyText:SetPoint("RIGHT", -12, 0)
lightUpTheNight.emptyText:SetJustifyH("LEFT")
lightUpTheNight.emptyText:SetWordWrap(true)
lightUpTheNight.emptyText:SetText("|cffb8b8b8" .. GetTrackedAchievementEntriesUnavailableText(ACH.LIGHT_UP_THE_NIGHT, "Light Up the Night") .. "|r")

lightUpTheNight.childButtons = {}
for i = 1, 4 do
    local btn = CreateFrame("Button", nil, lightUpTheNight.view, "BackdropTemplate")
    btn:SetSize(220, 24)
    local col = (i - 1) % 2
    local row = math.floor((i - 1) / 2)
    btn:SetPoint("TOPLEFT", 0 + (col * 236), -138 - (row * 30))
    btn:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        edgeSize = 10,
        insets = { left = 2, right = 2, top = 2, bottom = 2 }
    })
    btn.Text = btn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    btn.Text:SetPoint("LEFT", 8, 0)
    btn.Text:SetPoint("RIGHT", -8, 0)
    btn.Text:SetJustifyH("LEFT")
    btn.Text:SetWordWrap(false)
    btn:Hide()
    lightUpTheNight.childButtons[i] = btn
end

delverDetailTitle = delverView:CreateFontString(nil, "OVERLAY", "GameFontNormal")
delverDetailTitle:SetPoint("TOPLEFT", 0, -170)
delverDetailTitle:SetText(UIText("LABEL_CRITERIA"))

delverCriteriaRows = {}
for i = 1, 12 do
    local row = delverView:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    row:SetPoint("TOPLEFT", 0, -196 - ((i - 1) * 22))
    row:SetJustifyH("LEFT")
    delverCriteriaRows[i] = row
end

local achievementsContent = CreateFrame("Frame", nil, achievementsScroll)
achievementsContent:SetSize(880, 1)
achievementsScroll:SetScrollChild(achievementsContent)
achievementsScroll:SetScript("OnMouseWheel", function(self, delta)
    local current = self:GetVerticalScroll()
    local maxScroll = math.max(0, achievementsContent:GetHeight() - self:GetHeight())
    self:SetVerticalScroll(math.max(0, math.min(maxScroll, current - (delta * 40))))
end)

local achievementsEmpty = achievementsContent:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
achievementsEmpty:SetPoint("TOPLEFT", 12, -10)
achievementsEmpty:SetJustifyH("LEFT")
achievementsEmpty:SetText("|cff888888" .. UIText("MSG_NO_ACHIEVEMENT_DATA") .. "|r")
achievementsEmpty:Hide()

local achievementPanels = {}
for i = 1, 5 do
    local panel = CreateFrame("Frame", nil, achievementsContent, "BackdropTemplate")
    panel:SetSize(418, 206)
    local col = (i - 1) % 2
    local row = math.floor((i - 1) / 2)
    panel:SetPoint("TOPLEFT", 12 + (col * 432), -10 - (row * 216))
    panel:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        edgeSize = 12,
    })

    panel.header = panel:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    panel.header:SetPoint("TOPLEFT", 12, -12)
    panel.header:SetJustifyH("LEFT")

    panel.buttons = {}
    for idx = 1, 12 do
        local btn = CreateFrame("Button", nil, panel)
        btn:SetSize(190, 18)
        local btnCol = (idx - 1) % 2
        local btnRow = math.floor((idx - 1) / 2)
        btn:SetPoint("TOPLEFT", 12 + (btnCol * 198), -40 - (btnRow * 24))
        btn.text = btn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        btn.text:SetPoint("LEFT", 0, 0)
        btn.text:SetWidth(190)
        btn.text:SetWordWrap(false)
        btn.text:SetJustifyH("LEFT")
        btn:Hide()
        panel.buttons[idx] = btn
    end

    panel:Hide()
    achievementPanels[i] = panel

    do
        local t = lv.GetTheme and lv.GetTheme()
        if t then
            panel:SetBackdropColor(unpack(t.background))
            panel:SetBackdropBorderColor(unpack(t.borderSecondary))
        end
    end

    C_Timer.After(0, function()
        if lv.RegisterThemedElement then
            lv.RegisterThemedElement(panel, function(f, theme)
                f:SetBackdropColor(unpack(theme.background))
                f:SetBackdropBorderColor(unpack(theme.borderSecondary))
            end)
            local t = lv.GetTheme()
            panel:SetBackdropColor(unpack(t.background))
            panel:SetBackdropBorderColor(unpack(t.borderSecondary))
        end
    end)
end

local function RefreshAchievementsButton()
    local t = lv.GetTheme()
    if not t then return end
    local achActive = (currentMainView == "achievements")
    local instActive = (currentMainView == "instances")
    local dashActive = (currentMainView == "dashboard")
    local profitActive = (currentMainView == "profit")
    local optActive = (currentMainView == "options")
    local factionActive = (currentMainView == "factions")

    dashboardTab:SetBackdropBorderColor(unpack(dashActive and (t.borderHover or t.borderPrimary) or t.borderPrimary))
    dashboardTab:SetBackdropColor(unpack(dashActive and (t.buttonBgHover or t.buttonBgAlt or t.buttonBg) or (t.buttonBgAlt or t.buttonBg)))
    dashboardTab.Text:SetTextColor(unpack(dashActive and t.textPrimary or t.textSecondary))
    profitTab:SetBackdropBorderColor(unpack(profitActive and (t.borderHover or t.borderPrimary) or t.borderPrimary))
    profitTab:SetBackdropColor(unpack(profitActive and (t.buttonBgHover or t.buttonBgAlt or t.buttonBg) or (t.buttonBgAlt or t.buttonBg)))
    profitTab.Text:SetTextColor(unpack(profitActive and t.textPrimary or t.textSecondary))
    optionsTab:SetBackdropBorderColor(unpack(optActive and (t.borderHover or t.borderPrimary) or t.borderPrimary))
    optionsTab:SetBackdropColor(unpack(optActive and (t.buttonBgHover or t.buttonBgAlt or t.buttonBg) or (t.buttonBgAlt or t.buttonBg)))
    optionsTab.Text:SetTextColor(unpack(optActive and t.textPrimary or t.textSecondary))
    factionsTab:SetBackdropBorderColor(unpack(factionActive and (t.borderHover or t.borderPrimary) or t.borderPrimary))
    factionsTab:SetBackdropColor(unpack(factionActive and (t.buttonBgHover or t.buttonBgAlt or t.buttonBg) or (t.buttonBgAlt or t.buttonBg)))
    factionsTab.Text:SetTextColor(unpack(factionActive and t.textPrimary or t.textSecondary))
    optionsTab:ClearAllPoints()
    optionsTab:SetPoint("BOTTOMLEFT", LVWindow, "TOPLEFT", 34, -3)

    dashboardTab:ClearAllPoints()
    dashboardTab:SetPoint("LEFT", optionsTab, "RIGHT", -4, 0)

    profitTab:ClearAllPoints()
    profitTab:SetPoint("LEFT", dashboardTab, "RIGHT", -4, 0)

    factionsTab:ClearAllPoints()
    factionsTab:SetPoint("LEFT", profitTab, "RIGHT", -4, 0)

    achievementsBtn:SetBackdropBorderColor(unpack(achActive and (t.borderHover or t.borderPrimary) or t.borderPrimary))
    achievementsBtn:SetBackdropColor(unpack(achActive and (t.buttonBgHover or t.buttonBgAlt or t.buttonBg) or (t.buttonBgAlt or t.buttonBg)))
    achievementsBtn.Text:SetTextColor(unpack(achActive and t.textPrimary or t.textSecondary))
    achievementsBtn:ClearAllPoints()
    achievementsBtn:SetPoint("LEFT", factionsTab, "RIGHT", -4, 0)

    instancesTab:SetBackdropBorderColor(unpack(instActive and (t.borderHover or t.borderPrimary) or t.borderPrimary))
    instancesTab:SetBackdropColor(unpack(instActive and (t.buttonBgHover or t.buttonBgAlt or t.buttonBg) or (t.buttonBgAlt or t.buttonBg)))
    instancesTab.Text:SetTextColor(unpack(instActive and t.textPrimary or t.textSecondary))
    instancesTab:ClearAllPoints()
    instancesTab:SetPoint("LEFT", achievementsBtn, "RIGHT", -4, 0)

    -- Restyle the tabs as a flat strip in the header.
    if lv.StyleTopTab then
        lv.StyleTopTab(optionsTab, optActive)
        lv.StyleTopTab(dashboardTab, dashActive)
        lv.StyleTopTab(profitTab, profitActive)
        lv.StyleTopTab(factionsTab, factionActive)
        lv.StyleTopTab(achievementsBtn, achActive)
        lv.StyleTopTab(instancesTab, instActive)
    end
    if lv.LayoutWindowHeader then
        lv.LayoutWindowHeader()
    end
  end
lv.RefreshAchievementsButton = RefreshAchievementsButton

C_Timer.After(0, RefreshAchievementsButton)
if lv.RegisterThemedElement then
    lv.RegisterThemedElement(AchievementView, function(_, theme)
        ApplyAchievementsTheme(theme)
    end)
    lv.RegisterThemedElement(dashboardTab, function()
        RefreshAchievementsButton()
    end)
    lv.RegisterThemedElement(profitTab, function()
        RefreshAchievementsButton()
    end)
    lv.RegisterThemedElement(achievementsBtn, function()
        RefreshAchievementsButton()
    end)
    lv.RegisterThemedElement(instancesTab, function()
        RefreshAchievementsButton()
    end)
    lv.RegisterThemedElement(factionsTab, function()
        RefreshAchievementsButton()
    end)
    lv.RegisterThemedElement(optionsTab, function()
        RefreshAchievementsButton()
    end)
    lv.RegisterThemedElement(home.treasureLaunchBtn, function(btn, theme)
        btn:SetBackdropColor(unpack(theme.buttonBgAlt or theme.buttonBg))
        btn:SetBackdropBorderColor(unpack(theme.borderPrimary))
        btn.Text:SetTextColor(unpack(theme.textPrimary))
    end)
    lv.RegisterThemedElement(home.treasureLaunchNote, function(label, theme)
        label:SetTextColor(unpack(theme.textSecondary))
    end)
    lv.RegisterThemedElement(home.glyphHunterLaunchBtn, function(btn, theme)
        btn:SetBackdropColor(unpack(theme.buttonBgAlt or theme.buttonBg))
        btn:SetBackdropBorderColor(unpack(theme.borderPrimary))
        btn.Text:SetTextColor(unpack(theme.textPrimary))
    end)
    lv.RegisterThemedElement(home.peaksLaunchBtn, function(btn, theme)
        btn:SetBackdropColor(unpack(theme.buttonBgAlt or theme.buttonBg))
        btn:SetBackdropBorderColor(unpack(theme.borderPrimary))
        btn.Text:SetTextColor(unpack(theme.textPrimary))
    end)
    lv.RegisterThemedElement(home.peaksLaunchNote, function(label, theme)
        label:SetTextColor(unpack(theme.textSecondary))
    end)
    lv.RegisterThemedElement(home.raresLaunchBtn, function(btn, theme)
        btn:SetBackdropColor(unpack(theme.buttonBgAlt or theme.buttonBg))
        btn:SetBackdropBorderColor(unpack(theme.borderPrimary))
        btn.Text:SetTextColor(unpack(theme.textPrimary))
    end)
    lv.RegisterThemedElement(home.raresLaunchNote, function(label, theme)
        label:SetTextColor(unpack(theme.textSecondary))
    end)
    lv.RegisterThemedElement(home.everPaintingLaunchBtn, function(btn, theme)
        btn:SetBackdropColor(unpack(theme.buttonBgAlt or theme.buttonBg))
        btn:SetBackdropBorderColor(unpack(theme.borderPrimary))
        btn.Text:SetTextColor(unpack(theme.textPrimary))
    end)
    lv.RegisterThemedElement(home.everPaintingLaunchNote, function(label, theme)
        label:SetTextColor(unpack(theme.textSecondary))
    end)
    lv.RegisterThemedElement(home.runestoneRushLaunchBtn, function(btn, theme)
        btn:SetBackdropColor(unpack(theme.buttonBgAlt or theme.buttonBg))
        btn:SetBackdropBorderColor(unpack(theme.borderPrimary))
        btn.Text:SetTextColor(unpack(theme.textPrimary))
    end)
    lv.RegisterThemedElement(home.runestoneRushLaunchNote, function(label, theme)
        label:SetTextColor(unpack(theme.textSecondary))
    end)
    lv.RegisterThemedElement(home.partyMustGoOnLaunchBtn, function(btn, theme)
        btn:SetBackdropColor(unpack(theme.buttonBgAlt or theme.buttonBg))
        btn:SetBackdropBorderColor(unpack(theme.borderPrimary))
        btn.Text:SetTextColor(unpack(theme.textPrimary))
    end)
    lv.RegisterThemedElement(home.partyMustGoOnLaunchNote, function(label, theme)
        label:SetTextColor(unpack(theme.textSecondary))
    end)
    lv.RegisterThemedElement(home.exploreEversongLaunchBtn, function(btn, theme)
        btn:SetBackdropColor(unpack(theme.buttonBgAlt or theme.buttonBg))
        btn:SetBackdropBorderColor(unpack(theme.borderPrimary))
        btn.Text:SetTextColor(unpack(theme.textPrimary))
    end)
    lv.RegisterThemedElement(home.exploreEversongLaunchNote, function(label, theme)
        label:SetTextColor(unpack(theme.textSecondary))
    end)
    lv.RegisterThemedElement(home.foreverSongLaunchBtn, function(btn, theme)
        btn:SetBackdropColor(unpack(theme.buttonBgAlt or theme.buttonBg))
        btn:SetBackdropBorderColor(unpack(theme.borderPrimary))
        btn.Text:SetTextColor(unpack(theme.textPrimary))
    end)
    lv.RegisterThemedElement(home.foreverSongLaunchNote, function(label, theme)
        label:SetTextColor(unpack(theme.textSecondary))
    end)
    lv.RegisterThemedElement(home.yellingIntoVoidstormLaunchBtn, function(btn, theme)
        btn:SetBackdropColor(unpack(theme.buttonBgAlt or theme.buttonBg))
        btn:SetBackdropBorderColor(unpack(theme.borderPrimary))
        btn.Text:SetTextColor(unpack(theme.textPrimary))
    end)
    lv.RegisterThemedElement(home.yellingIntoVoidstormLaunchNote, function(label, theme)
        label:SetTextColor(unpack(theme.textSecondary))
    end)
    lv.RegisterThemedElement(home.makingAnAmaniLaunchBtn, function(btn, theme)
        btn:SetBackdropColor(unpack(theme.buttonBgAlt or theme.buttonBg))
        btn:SetBackdropBorderColor(unpack(theme.borderPrimary))
        btn.Text:SetTextColor(unpack(theme.textPrimary))
    end)
    lv.RegisterThemedElement(home.makingAnAmaniLaunchNote, function(label, theme)
        label:SetTextColor(unpack(theme.textSecondary))
    end)
    lv.RegisterThemedElement(home.thatsAlnFolksLaunchBtn, function(btn, theme)
        btn:SetBackdropColor(unpack(theme.buttonBgAlt or theme.buttonBg))
        btn:SetBackdropBorderColor(unpack(theme.borderPrimary))
        btn.Text:SetTextColor(unpack(theme.textPrimary))
    end)
    lv.RegisterThemedElement(home.thatsAlnFolksLaunchNote, function(label, theme)
        label:SetTextColor(unpack(theme.textSecondary))
    end)
    lv.RegisterThemedElement(home.lightUpTheNightLaunchBtn, function(btn, theme)
        btn:SetBackdropColor(unpack(theme.buttonBgAlt or theme.buttonBg))
        btn:SetBackdropBorderColor(unpack(theme.borderPrimary))
        btn.Text:SetTextColor(unpack(theme.textPrimary))
    end)
    lv.RegisterThemedElement(home.lightUpTheNightLaunchNote, function(label, theme)
        label:SetTextColor(unpack(theme.textSecondary))
    end)
    for _, btn in ipairs(treasureAchievementButtons or {}) do
        lv.RegisterThemedElement(btn, function(b, theme)
            local selected = (treasureSelectedAchievementID == b.achievementID)
            b:SetBackdropColor(unpack(selected and (theme.buttonBgHover or theme.buttonBg) or (theme.buttonBgAlt or theme.buttonBg)))
            b:SetBackdropBorderColor(unpack(selected and (theme.borderHover or theme.borderPrimary) or theme.borderPrimary))
            b.Text:SetTextColor(unpack(theme.textPrimary))
        end)
    end
    lv.RegisterThemedElement(home.delverLaunchBtn, function(btn, theme)
        btn:SetBackdropColor(unpack(theme.buttonBgAlt or theme.buttonBg))
        btn:SetBackdropBorderColor(unpack(theme.borderPrimary))
        btn.Text:SetTextColor(unpack(theme.textPrimary))
    end)
    for _, btn in ipairs(delverAchievementButtons or {}) do
        lv.RegisterThemedElement(btn, function(b, theme)
            local selected = (delverSelectedAchievementID == b.achievementID)
            b:SetBackdropColor(unpack(selected and (theme.buttonBgHover or theme.buttonBg) or (theme.buttonBgAlt or theme.buttonBg)))
            b:SetBackdropBorderColor(unpack(selected and (theme.borderHover or theme.borderPrimary) or theme.borderPrimary))
            b.Text:SetTextColor(unpack(theme.textPrimary))
        end)
    end
    for _, btn in ipairs(peaksAchievementButtons or {}) do
        lv.RegisterThemedElement(btn, function(b, theme)
            local selected = (peaksSelectedAchievementID == b.achievementID)
            b:SetBackdropColor(unpack(selected and (theme.buttonBgHover or theme.buttonBg) or (theme.buttonBgAlt or theme.buttonBg)))
            b:SetBackdropBorderColor(unpack(selected and (theme.borderHover or theme.borderPrimary) or theme.borderPrimary))
            b.Text:SetTextColor(unpack(theme.textPrimary))
        end)
    end
    for _, btn in ipairs(rares.achievementButtons or {}) do
        lv.RegisterThemedElement(btn, function(b, theme)
            local selected = (rares.selectedAchievementID == b.achievementID)
            b:SetBackdropColor(unpack(selected and (theme.buttonBgHover or theme.buttonBg) or (theme.buttonBgAlt or theme.buttonBg)))
            b:SetBackdropBorderColor(unpack(selected and (theme.borderHover or theme.borderPrimary) or theme.borderPrimary))
            b.Text:SetTextColor(unpack(theme.textPrimary))
        end)
    end
    for _, btn in ipairs(rares.criteriaRows or {}) do
        lv.RegisterThemedElement(btn, function(b, theme)
            b:SetBackdropColor(unpack(theme.buttonBgAlt or theme.buttonBg))
            b:SetBackdropBorderColor(unpack(theme.borderPrimary))
            if b.Text then
                b.Text:SetTextColor(unpack(theme.textPrimary))
            end
        end)
    end
    lv.RegisterThemedElement(glyphHunterBackBtn, function(btn, theme)
        btn:SetBackdropColor(unpack(theme.buttonBgAlt or theme.buttonBg))
        btn:SetBackdropBorderColor(unpack(theme.borderPrimary))
        btn.Text:SetTextColor(unpack(theme.textPrimary))
    end)
    lv.RegisterThemedElement(home.glyphRewardText, function(label, theme)
        label:SetTextColor(unpack(theme.textPrimary))
    end)
    lv.RegisterThemedElement(home.glyphRewardNote, function(label, theme)
        label:SetTextColor(unpack(theme.textSecondary))
    end)
    lv.RegisterThemedElement(home.delverRewardText, function(label, theme)
        label:SetTextColor(unpack(theme.textPrimary))
    end)
    lv.RegisterThemedElement(home.delverRewardNote, function(label, theme)
        label:SetTextColor(unpack(theme.textSecondary))
    end)
end

do
    local t = lv.GetTheme and lv.GetTheme()
    if t then
        ApplyAchievementsTheme(t)
    end
end

local function SetAchievementSubviewVisibility(active)
    achievementHome:SetShown(active.home)
    home.sectionNav:SetShown(active.home)
    glyphHunterBackBtn:SetShown(not active.home)
    achievementsScroll:SetShown(active.glyphs)
    treasureView:SetShown(active.treasures)
    delverView:SetShown(active.delver)
    peaksView:SetShown(active.peaks)
    rares.view:SetShown(active.rares)
    studentOfHissstory.view:SetShown(active.student or active.honoredDead)
    meta121.view:SetShown(active.meta121)
    everPainting.view:SetShown(active.everPainting)
    runestoneRush.view:SetShown(active.runestoneRush)
    partyMustGoOn.view:SetShown(active.partyMustGoOn)
    exploreEversong.view:SetShown(active.exploreEversong)
    exploreVoidstorm.view:SetShown(active.exploreVoidstorm)
    thrillOfTheChase.view:SetShown(active.thrillOfTheChase)
    noTimeToPaws.view:SetShown(active.noTimeToPaws)
    fromTheCradleToTheGrave.view:SetShown(active.fromTheCradle)
    chroniclerOfTheHaranir.view:SetShown(active.chronicler)
    legendsNeverDie.view:SetShown(active.legends)
    dustEmOff.view:SetShown(active.dustEmOff or active.dustEmOffGroup)
    aSingularProblem.view:SetShown(active.singularProblem)
    exploreZulaman.view:SetShown(active.exploreZulaman)
    exploreHarandar.view:SetShown(active.exploreHarandar)
    abundanceProsperous.view:SetShown(active.abundance)
    altarOfBlessings.view:SetShown(active.altar)
    foreverSong.view:SetShown(active.foreverSong)
    lightUpTheNight.view:SetShown(active.lightUpTheNight)
    thatsAlnFolks.view:SetShown(active.thatsAlnFolks)
    yellingIntoVoidstorm.view:SetShown(active.yellingIntoVoidstorm)
    makingAnAmaniOutOfYou.view:SetShown(active.makingAnAmani)
end

-- The Achievements tab's renderer (filled in below RefreshAchievementsView).
local achievementsModern = {}

RefreshAchievementsView = function()
    if not AchievementView:IsShown() then return end
    ApplyAchievementsTheme(lv.GetTheme and lv.GetTheme() or nil)
    achievementsModern.Render()
end
lv.RefreshAchievementsView = RefreshAchievementsView

-- ============================================================
-- MODERN STYLE
-- Home: "Achievements" with a Trackers / Meta Achievements switch, then the
-- trackers as flat cards in two columns (emblem, name, percent, description,
-- progress bar with the count, and the mount reward where there is one).
-- Detail: the tracker's achievements as a list on the left and the selected
-- one's reward and criteria (status pills) in a panel on the right. Progress
-- comes from the game's achievement criteria; LiteVault's own data adds
-- waypoints, rewards and notes to the rows it knows. Criteria that are
-- achievements themselves open as the next level.
-- ============================================================
do
    local M = achievementsModern
    local CIRCLE = "Interface\\CharacterFrame\\TempPortraitAlphaMask"
    local WHITE = "Interface\\Buttons\\WHITE8X8"
    local BODY_TOP, CARD_HEIGHT, CARD_GAP = -58, 112, 12
    local LIST_WIDTH, LIST_ROW_HEIGHT, LIST_ROW_GAP = 300, 52, 6
    local ROW_HEIGHT = 30
    local REWARD_UNEARNED = { 1, 0.502, 0.251 }
    local STATE_COLORS = {
        done = { 0.310, 0.753, 0.553 },
        in_progress = { 1, 0.82, 0 },
    }


    local function SetFontSize(fontString, size)
        local font = fontString:GetFont()
        if font then fontString:SetFont(lv.LocaleFont(font), size, "") end
    end

    local function StatusLabel(state)
        local key = state == "done" and "STATUS_DONE"
            or state == "in_progress" and "STATUS_IN_PROGRESS"
            or state == "unknown" and "LABEL_UNKNOWN"
            or "STATUS_NOT_STARTED"
        return (tostring(UIText(key)):gsub("^%[", ""):gsub("%]$", ""):gsub("%-", " "))
    end

    local function ReadCriteria(achievementID)
        if type(achievementID) == "table" then return achievementID.criteria end
        local list = {}
        if not (achievementID and GetAchievementNumCriteria and GetAchievementCriteriaInfo) then return list end
        for index = 1, (GetAchievementNumCriteria(achievementID) or 0) do
            local desc, criteriaType, completed, quantity, required, _, _, assetID = GetAchievementCriteriaInfo(achievementID, index)
            if desc and desc ~= "" then
                list[#list + 1] = {
                    name = desc,
                    done = completed and true or false,
                    quantity = tonumber(quantity) or 0,
                    required = tonumber(required) or 0,
                    childID = (criteriaType == 8 and tonumber(assetID) and assetID > 0) and assetID or nil,
                }
            end
        end
        return list
    end

    -- Completed / total for one achievement: its criteria, or a single
    -- counted criterion's quantity.
    local function GetProgress(achievementID)
        if type(achievementID) == "table" then return achievementID.done, achievementID.total end
        local criteria = ReadCriteria(achievementID)
        local done, total = 0, #criteria
        if total == 1 and criteria[1].required > 1 then
            done, total = math.min(criteria[1].quantity, criteria[1].required), criteria[1].required
        else
            for _, criterion in ipairs(criteria) do
                if criterion.done then done = done + 1 end
            end
        end
        if total == 0 then total = 1 end
        if HasAchievement(achievementID) then done = total end
        return done, total
    end

    -- An achievement whose criteria are all achievements lists those instead.
    local function GetChildAchievements(achievementID)
        local criteria = ReadCriteria(achievementID)
        if #criteria == 0 then return nil end
        local children = {}
        for _, criterion in ipairs(criteria) do
            if not criterion.childID then return nil end
            children[#children + 1] = criterion.childID
        end
        return children
    end

    local function IDsOf(list)
        local ids = {}
        for _, entry in ipairs(list or {}) do
            if entry.id then ids[#ids + 1] = entry.id end
        end
        return ids
    end

    local function GetCardDefs(section)
        if lv.GetLegacyCards then return lv.GetLegacyCards(section) end
        if section == "meta" then
            return {
                { root = ACH.LIGHT_UP_THE_NIGHT, name = GetAchievementName(ACH.LIGHT_UP_THE_NIGHT, UIText("Light Up the Night")),
                  desc = UIText("TEXT_MIDNIGHT_ZONE_META_REWARD_REQUIREMENT"), color = { 1, 0.82, 0 },
                  rewardItem = LIGHT_UP_THE_NIGHT_REWARD and LIGHT_UP_THE_NIGHT_REWARD.itemID },
                { root = 63639, name = GetAchievementName(63639, "Ula'tek Uncoiled"),
                  desc = UIText("TEXT_COILED_ISLE_META_INSTRUCTION"), color = { 0.40, 0.70, 0.40 },
                  available = ACH.META_12_1.available },
            }
        end
        return {
            { entries = IDsOf(TREASURES_OF_MIDNIGHT), name = UIText("Treasures of Midnight"),
              desc = UIText("TEXT_MIDNIGHT_TREASURES_TRACKER_DESCRIPTION"), color = { 0.90, 0.64, 0.16 } },
            { root = ACH.MIDNIGHT_GLYPH_HUNTER, name = GetAchievementName(ACH.MIDNIGHT_GLYPH_HUNTER, UIText("BUTTON_MIDNIGHT_GLYPH_HUNTER")),
              desc = UIText("DESC_GLYPH_REWARD"), color = { 0.36, 0.62, 0.58 }, rewardItem = ACH.REWARD_ITEM.CRIMSON_DRAGONHAWK },
            { root = ACH.GLORY_OF_THE_MIDNIGHT_DELVER, name = GetAchievementName(ACH.GLORY_OF_THE_MIDNIGHT_DELVER, UIText("Glory of the Midnight Delver")),
              desc = UIText("TEXT_DELVER_MOUNT_REWARD_REQUIREMENT"), color = { 0.55, 0.45, 0.85 }, rewardItem = ACH.REWARD_ITEM.GIGANTO_MANIS },
            { entries = IDsOf(MIDNIGHT_HIGHEST_PEAKS_CRITERIA), iconAchievement = ACH.MIDNIGHT_HIGHEST_PEAKS, name = GetAchievementName(ACH.MIDNIGHT_HIGHEST_PEAKS, UIText("Midnight, the Highest Peaks")),
              desc = UIText("TEXT_MIDNIGHT_PEAKS_TRACKER_DESCRIPTION"), color = { 0.30, 0.55, 0.85 } },
            { entries = IDsOf(MIDNIGHT_RARES_OF_MIDNIGHT), name = UIText("Rares of Midnight"),
              desc = UIText("TEXT_MIDNIGHT_RARES_TRACKER_DESCRIPTION"), color = { 0.85, 0.35, 0.30 } },
            { root = ACH.STUDENT_OF_HISSSTORY, name = GetAchievementName(ACH.STUDENT_OF_HISSSTORY, "Student of Hissstory"),
              desc = UIText("TEXT_COILED_ISLE_LORE_INSTRUCTION"), color = { 0.40, 0.70, 0.40 },
              available = ACH.STUDENT_OF_HISSSTORY_CONFIG.available },
            { root = 63630, name = GetAchievementName(63630, "Assault the Vault"),
              desc = UIText("TEXT_ATALUTEK_META_INSTRUCTION"), color = { 0.78, 0.55, 0.30 },
              available = ACH.META_12_1.available },
            { root = ACH.HONORED_DEAD_CONFIG.id, name = GetAchievementName(ACH.HONORED_DEAD_CONFIG.id, ACH.HONORED_DEAD_CONFIG.name),
              desc = UIText(ACH.HONORED_DEAD_CONFIG.description), color = { 0.60, 0.60, 0.68 },
              available = ACH.HONORED_DEAD_CONFIG.available },
        }
    end

    local function GetDefEntries(def)
        if def.entries then return def.entries end
        return GetChildAchievements(def.root) or { def.root }
    end

    local function GetDefProgress(def)
        if def.total then return def.done, def.total end
        if def.entries then
            local done = 0
            for _, id in ipairs(def.entries) do
                if HasAchievement(id) then done = done + 1 end
            end
            return done, math.max(1, #def.entries)
        end
        return GetProgress(def.root)
    end

    -- Initials for the emblem, from the (localized) name.
    local function Initials(name)
        local letters = {}
        for word in tostring(name or ""):gmatch("[%w\128-\255']+") do
            local first = word:match("^[%z\1-\127\194-\244][\128-\191]*")
            if first and first:match("%w") and #letters < 2 then
                letters[#letters + 1] = first:upper()
            elseif first and first:byte() >= 194 and #letters < 1 then
                letters[#letters + 1] = first
            end
        end
        return table.concat(letters)
    end

    -- LiteVault's own notes, waypoints and rewards, by criterion name.
    local function BuildDetailIndex()
        if M.index then return M.index end
        local index, visited = {}, {}
        local function Walk(node, depth)
            if type(node) ~= "table" or visited[node] or depth > 7 then return end
            visited[node] = true
            if type(node.name) == "string" and (node.mapID or node.note or node.reward or node.rewards or node.steps) then
                local key = NormalizeAchievementTreasureName(node.name)
                if key and not index[key] then index[key] = node end
            end
            for _, child in pairs(node) do
                if type(child) == "table" then Walk(child, depth + 1) end
            end
        end
        for _, root in ipairs({
            TREASURES_OF_MIDNIGHT, COILED_ISLE_TREASURES, MIDNIGHT_RARES_DETAILS, MIDNIGHT_HIGHEST_PEAKS_WAYPOINTS,
            DUST_EM_OFF_GROUPS, EXPLORE_EVERSONG_WOODS_ENTRIES, EXPLORE_VOIDSTORM_ENTRIES, EXPLORE_ZULAMAN_ENTRIES,
            EXPLORE_HARANDAR_ENTRIES, EVER_PAINTING_ENTRIES, RUNESTONE_RUSH_ENTRIES, THE_PARTY_MUST_GO_ON_ENTRIES,
            ABUNDANCE_PROSPEROUS_PLENTITUDE_ENTRIES, ACH.HONORED_DEAD_CONFIG, ACH.STUDENT_OF_HISSSTORY_CONFIG, ACH.META_12_1,
        }) do
            Walk(root, 0)
        end
        M.index = index
        return index
    end

    local function GetDetailInfo(name)
        local key = NormalizeAchievementTreasureName(name)
        return key and BuildDetailIndex()[key] or nil
    end

    local function GetDetailRewardText(info)
        if not info then return nil end
        local reward = info.reward
        if type(reward) == "table" and reward.label then return lv.LocalizeDisplayText(reward.label, reward.label) end
        if type(reward) == "string" then return lv.LocalizeDisplayText(reward, reward) end
        if type(info.rewards) == "table" and info.rewards[1] and info.rewards[1].label then
            local text = lv.LocalizeDisplayText(info.rewards[1].label, info.rewards[1].label)
            if #info.rewards > 1 then text = text .. " +" .. (#info.rewards - 1) end
            return text
        end
        return nil
    end

    -- Icon (and item, for the tooltip) of a criterion's LiteVault reward.
    local function GetDetailRewardIcon(info)
        if not info then return nil end
        local reward = type(info.reward) == "table" and info.reward
            or (type(info.rewards) == "table" and info.rewards[1]) or nil
        if not reward then return nil end
        if reward.itemID and C_Item and C_Item.GetItemIconByID then
            local icon = C_Item.GetItemIconByID(reward.itemID)
            if icon then return icon, reward.itemID end
        end
        if reward.type == "mount" and reward.name then
            local mount = GetMountRewardInfoByName(reward.name)
            if mount and mount.icon then return mount.icon, nil, mount.spellID end
        end
        return nil
    end

    -- Reward for an achievement: LiteVault's override, else Blizzard's text.
    local function GetRewardDisplay(achievementID)
        if lv.GetLegacyEntryReward then return lv.GetLegacyEntryReward(achievementID) end
        local info
        -- LiteVault's own per-achievement rewards.
        local ownReward = MIDNIGHT_HIGHEST_PEAKS_REWARDS[achievementID] or MIDNIGHT_RARES_REWARDS[achievementID]
            or (achievementID == ACH.EVER_PAINTING and EVER_PAINTING_REWARD)
            or (achievementID == ACH.THE_PARTY_MUST_GO_ON and THE_PARTY_MUST_GO_ON_REWARD) or nil
        if ownReward and ownReward.itemID then
            info = {
                label = ownReward.label,
                icon = C_Item and C_Item.GetItemIconByID and C_Item.GetItemIconByID(ownReward.itemID) or nil,
                tooltipType = "item",
                tooltipValue = ownReward.itemID,
            }
        else
            info = GetAchievementRewardDisplayInfo(achievementID, GetAchievementRewardText(achievementID))
        end
        if not info then
            for _, parent in ipairs(ACH.META_12_1.parents or {}) do
                if parent.id == achievementID and parent.reward then
                    info = {
                        label = parent.reward.label,
                        icon = parent.reward.itemID and C_Item and C_Item.GetItemIconByID and C_Item.GetItemIconByID(parent.reward.itemID) or nil,
                        tooltipType = parent.reward.itemID and "item" or nil,
                        tooltipValue = parent.reward.itemID,
                    }
                end
            end
        end
        if info and info.label then info.label = lv.LocalizeDisplayText(info.label, info.label) end
        return info
    end

    local function SetPill(row, state, theme)
        if not state then
            row.status:SetText("")
            row.status:Hide()
            lv.SetCapsuleBehind(row, nil, nil)
            return
        end
        row.status:Show()
        local color = STATE_COLORS[state]
        row.status:SetText(StatusLabel(state))
        SetFontSize(row.status, 11)
        if color then
            row.status:SetTextColor(color[1], color[2], color[3], 1)
        else
            row.status:SetTextColor(unpack(theme.textSecondary))
        end
        local pill = color and { color[1], color[2], color[3], 0.16 } or (theme.modernInset or theme.backgroundSolid)
        lv.SetCapsuleBehind(row, row.status, pill, 10, math.ceil(row.status:GetStringWidth() or 40) + 20, 20)
    end

    local function FlatBackdrop(frame)
        frame:SetBackdrop({ bgFile = WHITE })
    end

    -- ---------- Shared frames ----------
    local function EnsureFrames()
        if M.frames then return M.frames end
        local f = {}
        M.frames = f

        f.switch = CreateFrame("Frame", nil, AchievementView, "BackdropTemplate")
        FlatBackdrop(f.switch)
        f.switch:SetHeight(30)
        f.segments = {}
        for i, info in ipairs({ { key = "trackers", label = "TAB_TRACKERS" }, { key = "meta", label = "TAB_META_ACHIEVEMENTS" } }) do
            local button = CreateFrame("Button", nil, f.switch, "BackdropTemplate")
            FlatBackdrop(button)
            button:SetHeight(26)
            button.Text = button:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            button.Text:SetPoint("CENTER")
            button.sectionKey = info.key
            button.labelKey = info.label
            button:SetScript("OnClick", function(self)
                achievementHomeSection = self.sectionKey
                M.stack = nil
                RefreshAchievementsView()
            end)
            button:SetScript("OnEnter", function(self) lv.StyleSegment(self, self.sectionKey == achievementHomeSection, true) end)
            button:SetScript("OnLeave", function(self) lv.StyleSegment(self, self.sectionKey == achievementHomeSection, false) end)
            f.segments[i] = button
        end

        f.cards = {}

        -- Detail: left column and right panel.
        f.left = CreateFrame("Frame", nil, AchievementView)
        f.back = CreateFrame("Button", nil, f.left)
        f.back:SetHeight(18)
        f.back.Text = f.back:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        f.back.Text:SetPoint("LEFT")
        f.back:SetScript("OnClick", function()
            if M.stack then table.remove(M.stack) end
            if M.stack and #M.stack == 0 then M.stack = nil end
            RefreshAchievementsView()
        end)
        f.back:SetScript("OnEnter", function(self) self.Text:SetTextColor(1, 0.82, 0) end)
        f.back:SetScript("OnLeave", function(self) self.Text:SetTextColor(unpack(lv.GetTheme().textSecondary)) end)
        f.title = f.left:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
        f.title:SetJustifyH("LEFT")
        f.title:SetWordWrap(false)
        f.summary = f.left:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        f.summary:SetJustifyH("LEFT")
        f.listScroll = CreateFrame("ScrollFrame", nil, f.left)
        f.listScroll:EnableMouseWheel(true)
        f.listChild = CreateFrame("Frame", nil, f.listScroll)
        f.listChild:SetSize(LIST_WIDTH, 1)
        f.listScroll:SetScrollChild(f.listChild)
        f.listRows = {}

        f.panel = CreateFrame("Frame", nil, AchievementView, "BackdropTemplate")
        FlatBackdrop(f.panel)
        f.selName = f.panel:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
        f.selName:SetJustifyH("LEFT")
        f.selName:SetWordWrap(false)
        f.selCount = f.panel:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        f.rewardIcon = f.panel:CreateTexture(nil, "ARTWORK")
        f.rewardIcon:SetSize(20, 20)
        f.rewardLabel = f.panel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        f.rewardText = f.panel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        f.rewardText:SetJustifyH("LEFT")
        f.rewardText:SetWordWrap(false)
        f.rewardButton = CreateFrame("Button", nil, f.panel)
        f.rewardButton:SetScript("OnLeave", function() GameTooltip:Hide() end)
        f.lootLabel = f.panel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        f.lootSlots = {}
        f.detailsLabel = f.panel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        f.rowScroll = CreateFrame("ScrollFrame", nil, f.panel)
        f.rowScroll:EnableMouseWheel(true)
        f.rowChild = CreateFrame("Frame", nil, f.rowScroll)
        f.rowChild:SetSize(1, 1)
        f.rowScroll:SetScrollChild(f.rowChild)
        f.rows = {}
        f.empty = f.panel:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        f.empty:SetJustifyH("CENTER")

        for _, scroll in ipairs({ { f.listScroll, f.listChild }, { f.rowScroll, f.rowChild } }) do
            scroll[1]:SetScript("OnMouseWheel", function(self, delta)
                local maxScroll = math.max(0, scroll[2]:GetHeight() - self:GetHeight())
                self:SetVerticalScroll(math.max(0, math.min(maxScroll, self:GetVerticalScroll() - delta * 40)))
            end)
        end
        return f
    end

    -- ---------- Home cards ----------
    local function GetCard(index)
        local f = M.frames
        local card = f.cards[index]
        if card then return card end
        card = CreateFrame("Button", nil, AchievementView, "BackdropTemplate")
        FlatBackdrop(card)
        card.ring = card:CreateTexture(nil, "ARTWORK", nil, 1)
        card.ring:SetTexture(CIRCLE)
        card.ring:SetSize(40, 40)
        card.ring:SetPoint("LEFT", card, "LEFT", 16, 0)
        card.disc = card:CreateTexture(nil, "ARTWORK", nil, 2)
        card.disc:SetTexture(CIRCLE)
        card.disc:SetSize(36, 36)
        card.disc:SetPoint("CENTER", card.ring, "CENTER", 0, 0)
        card.initials = card:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        card.initials:SetPoint("CENTER", card.ring, "CENTER", 0, 0)
        -- The achievement's own icon, cut to a circle inside the colored ring.
        card.icon = card:CreateTexture(nil, "ARTWORK", nil, 3)
        card.icon:SetSize(34, 34)
        card.icon:SetPoint("CENTER", card.ring, "CENTER", 0, 0)
        card.iconMask = card:CreateMaskTexture()
        card.iconMask:SetTexture(CIRCLE, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
        card.iconMask:SetAllPoints(card.icon)
        card.icon:AddMaskTexture(card.iconMask)
        card.content = CreateFrame("Frame", nil, card)
        card.content:EnableMouse(false)
        card.content:SetPoint("LEFT", card.ring, "RIGHT", 14, 0)
        card.content:SetPoint("RIGHT", card, "RIGHT", -16, 0)
        card.name = card.content:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        card.name:SetPoint("TOPLEFT", card.content, "TOPLEFT", 0, 0)
        card.name:SetJustifyH("LEFT")
        card.name:SetWordWrap(false)
        card.state = card.content:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        card.state:SetPoint("TOPRIGHT", card.content, "TOPRIGHT", 0, -1)
        card.name:SetPoint("RIGHT", card.state, "LEFT", -10, 0)
        card.desc = card.content:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        card.desc:SetPoint("TOPLEFT", card.name, "BOTTOMLEFT", 0, -6)
        card.desc:SetJustifyH("LEFT")
        card.desc:SetWordWrap(true)
        card.track = CreateFrame("Frame", nil, card.content)
        card.track:SetHeight(6)
        card.track:SetPoint("TOPLEFT", card.desc, "BOTTOMLEFT", 0, -9)
        card.track:SetPoint("RIGHT", card.content, "RIGHT", -74, 0)
        card.fill = CreateFrame("Frame", nil, card.track)
        card.fill:SetHeight(6)
        card.fill:SetPoint("LEFT", card.track, "LEFT", 0, 0)
        card.count = card.content:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        card.count:SetPoint("RIGHT", card.content, "RIGHT", 0, 0)
        card.count:SetPoint("TOP", card.track, "TOP", 0, 4)
        card.count:SetWidth(64)
        card.count:SetJustifyH("RIGHT")
        card.rewardIcon = card.content:CreateTexture(nil, "ARTWORK")
        card.rewardIcon:SetSize(14, 14)
        card.rewardIcon:SetPoint("TOPLEFT", card.track, "BOTTOMLEFT", 0, -9)
        card.rewardLabel = card.content:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        card.rewardLabel:SetPoint("LEFT", card.rewardIcon, "RIGHT", 6, 0)
        card.rewardText = card.content:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        card.rewardText:SetPoint("LEFT", card.rewardLabel, "RIGHT", 6, 0)
        card:SetScript("OnClick", function(self)
            local def = self.def
            if not def or def.available == false then return end
            M.stack = { { title = def.name, entries = GetDefEntries(def), getEntries = def.getEntries, summary = def.summary, selected = 1, color = def.color } }
            RefreshAchievementsView()
        end)
        card:SetScript("OnEnter", function(self)
            if self.def and self.def.available ~= false then
                local c = lv.GetTheme().backgroundAlt
                self:SetBackdropColor(c[1], c[2], c[3], 1)
            end
        end)
        card:SetScript("OnLeave", function(self)
            local c = lv.GetTheme().dataBoxBg
            self:SetBackdropColor(c[1], c[2], c[3], 1)
        end)
        f.cards[index] = card
        return card
    end

    local function RenderCard(card, def, width, theme)
        card.def = def
        card:SetSize(width, CARD_HEIGHT)
        card:SetBackdropColor(theme.dataBoxBg[1], theme.dataBoxBg[2], theme.dataBoxBg[3], 1)
        card:SetBackdropBorderColor(0, 0, 0, 0)
        local color = def.color
        local available = def.available ~= false
        local inset = theme.modernInset or theme.backgroundSolid
        card.ring:SetVertexColor(color[1], color[2], color[3], 1)
        card.disc:SetVertexColor(inset[1], inset[2], inset[3], 1)
        -- Icon of the tracker's achievement (or its first one); initials only
        -- if the game has no icon for it.
        local iconAchievement = def.iconAchievement or def.root or (def.entries and def.entries[1])
        local iconTexture = def.icon or iconAchievement and GetAchievementInfo and select(10, GetAchievementInfo(iconAchievement)) or nil
        card.icon:SetTexture(iconTexture)
        card.icon:SetShown(iconTexture ~= nil)
        card.initials:SetText(Initials(def.name))
        SetFontSize(card.initials, 13)
        card.initials:SetTextColor(color[1], color[2], color[3])
        card.initials:SetShown(iconTexture == nil)

        local done, total = GetDefProgress(def)
        local complete = done >= total
        card.name:SetText(def.name)
        SetFontSize(card.name, 14)
        card.name:SetTextColor(unpack(theme.textPrimary))
        if not available then
            card.state:SetText(UIText("LABEL_ACHIEVEMENT_NOT_AVAILABLE", "Not available yet"))
            card.state:SetTextColor(unpack(theme.textMuted))
        elseif complete then
            card.state:SetText(UIText("LABEL_ACHIEVEMENT_COMPLETE", "Complete"))
            card.state:SetTextColor(unpack(theme.textGold))
        else
            card.state:SetText(math.floor(done / total * 100 + 0.5) .. "%")
            card.state:SetTextColor(unpack(theme.textSecondary))
        end
        SetFontSize(card.state, 11)

        local contentWidth = width - 16 - 40 - 14 - 16
        card.desc:SetWidth(contentWidth)
        card.desc:SetText(def.desc or "")
        SetFontSize(card.desc, 11)
        card.desc:SetTextColor(unpack(theme.textMuted))

        lv.SetCapsule(card.track, inset)
        local trackWidth = contentWidth - 74
        if done > 0 then
            card.fill:SetWidth(math.max(6, trackWidth * done / total))
            lv.SetCapsule(card.fill, complete and STATE_COLORS.done or color)
            card.fill:Show()
        else
            card.fill:Hide()
        end
        card.count:SetText(done .. " / " .. total)
        SetFontSize(card.count, 11)
        card.count:SetTextColor(unpack(theme.textMuted))

        local hasReward = def.rewardItem ~= nil
        if hasReward then
            local earned = HasAchievement(def.root) and HasMountRewardFromItem(def.rewardItem)
            local rewardColor = earned and STATE_COLORS.done or REWARD_UNEARNED
            card.rewardIcon:SetTexture(C_Item and C_Item.GetItemIconByID and C_Item.GetItemIconByID(def.rewardItem) or nil)
            card.rewardLabel:SetText(UIText("LABEL_REWARD"))
            SetFontSize(card.rewardLabel, 11)
            card.rewardLabel:SetTextColor(unpack(theme.textMuted))
            local cachedName = C_Item and C_Item.GetItemNameByID and C_Item.GetItemNameByID(def.rewardItem)
            local rewardName = (cachedName and cachedName ~= "") and lv.GetLocalizedItemNameByID(def.rewardItem) or nil
            if not rewardName then
                -- Not in the item cache yet: ask for it and redraw when it arrives.
                lv.pendingAchievementRewardItems = lv.pendingAchievementRewardItems or {}
                local rewardItemID = def.rewardItem
                if not lv.pendingAchievementRewardItems[rewardItemID] then
                    lv.pendingAchievementRewardItems[rewardItemID] = true
                    local item = Item and Item.CreateFromItemID and Item:CreateFromItemID(rewardItemID)
                    if item and item.ContinueOnItemLoad and not (item.IsItemEmpty and item:IsItemEmpty()) then
                        item:ContinueOnItemLoad(function()
                            if lv.OnAchievementRewardItemLoaded then lv.OnAchievementRewardItemLoaded(rewardItemID) end
                        end)
                    elseif C_Item and C_Item.RequestLoadItemDataByID then
                        C_Item.RequestLoadItemDataByID(rewardItemID)
                    end
                end
                rewardName = UIText("LABEL_UNKNOWN")
            end
            card.rewardText:SetText(rewardName)
            SetFontSize(card.rewardText, 11)
            card.rewardText:SetTextColor(rewardColor[1], rewardColor[2], rewardColor[3])
        end
        card.rewardIcon:SetShown(hasReward)
        card.rewardLabel:SetShown(hasReward)
        card.rewardText:SetShown(hasReward)

        local descHeight = math.ceil(card.desc:GetStringHeight() or 14)
        card.content:SetHeight(16 + 6 + descHeight + 9 + 6 + (hasReward and (9 + 14) or 0))
        card:SetAlpha(available and 1 or 0.6)
        card:Show()
    end

    local function RenderHome(theme)
        local f = M.frames
        f.left:Hide()
        f.panel:Hide()
        local defs = GetCardDefs(achievementHomeSection == "meta" and "meta" or "trackers")
        local viewWidth = AchievementView:GetWidth()
        if not viewWidth or viewWidth < 100 then viewWidth = 932 end
        local width = math.floor((viewWidth - CARD_GAP) / 2)
        for index, def in ipairs(defs) do
            local card = GetCard(index)
            local col = (index - 1) % 2
            local row = math.floor((index - 1) / 2)
            card:ClearAllPoints()
            card:SetPoint("TOPLEFT", AchievementView, "TOPLEFT", col * (width + CARD_GAP), BODY_TOP - row * (CARD_HEIGHT + CARD_GAP))
            RenderCard(card, def, width, theme)
        end
        for index = #defs + 1, #f.cards do f.cards[index]:Hide() end
    end

    -- ---------- Detail ----------
    local function GetListRow(index)
        local f = M.frames
        local row = f.listRows[index]
        if row then return row end
        row = CreateFrame("Button", nil, f.listChild, "BackdropTemplate")
        FlatBackdrop(row)
        row:SetHeight(LIST_ROW_HEIGHT)
        row.stripe = row:CreateTexture(nil, "OVERLAY")
        row.stripe:SetPoint("TOPLEFT")
        row.stripe:SetPoint("BOTTOMLEFT")
        row.stripe:SetWidth(3)
        row.stripe:SetColorTexture(1, 0.82, 0, 1)
        row.name = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        row.name:SetPoint("TOPLEFT", row, "TOPLEFT", 16, -13)
        row.name:SetJustifyH("LEFT")
        row.name:SetWordWrap(false)
        row.count = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        row.count:SetPoint("TOPRIGHT", row, "TOPRIGHT", -14, -14)
        row.name:SetPoint("RIGHT", row.count, "LEFT", -8, 0)
        row.track = CreateFrame("Frame", nil, row)
        row.track:SetHeight(4)
        row.track:SetPoint("BOTTOMLEFT", row, "BOTTOMLEFT", 16, 13)
        row.track:SetPoint("RIGHT", row, "RIGHT", -14, 0)
        row.track:EnableMouse(false)
        row.fill = CreateFrame("Frame", nil, row.track)
        row.fill:SetHeight(4)
        row.fill:SetPoint("LEFT", row.track, "LEFT", 0, 0)
        row:SetScript("OnClick", function(self)
            local level = M.stack and M.stack[#M.stack]
            if level then
                level.selected = self.entryIndex
                RefreshAchievementsView()
            end
        end)
        row:SetScript("OnEnter", function(self)
            if not self.selected then
                local c = lv.GetTheme().backgroundAlt
                self:SetBackdropColor(c[1], c[2], c[3], 1)
            end
        end)
        row:SetScript("OnLeave", function(self)
            local c = self.selected and lv.GetTheme().backgroundAlt or lv.GetTheme().dataBoxBg
            self:SetBackdropColor(c[1], c[2], c[3], 1)
        end)
        f.listRows[index] = row
        return row
    end

    local function GetDetailRow(index)
        local f = M.frames
        local row = f.rows[index]
        if row then return row end
        row = CreateFrame("Button", nil, f.rowChild)
        row:SetHeight(ROW_HEIGHT)
        row.status = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        row.status:SetPoint("RIGHT", row, "RIGHT", -10, 0)
        row.extra = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        row.extra:SetPoint("RIGHT", row.status, "LEFT", -20, 0)
        row.extra:SetJustifyH("RIGHT")
        row.extra:SetWordWrap(false)
        -- Reward item icon before the reward text; hovering it shows the item.
        row.rewardIcon = row:CreateTexture(nil, "ARTWORK")
        row.rewardIcon:SetSize(16, 16)
        row.rewardIcon:SetPoint("RIGHT", row.extra, "LEFT", -6, 0)
        row.rewardHit = CreateFrame("Button", nil, row)
        row.rewardHit:SetPoint("TOPLEFT", row.rewardIcon, "TOPLEFT", -2, 2)
        row.rewardHit:SetPoint("BOTTOMRIGHT", row.extra, "BOTTOMRIGHT", 2, -4)
        row.rewardHit:SetScript("OnEnter", function(self)
            local owner = self:GetParent()
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            if owner.rewardItemID and GameTooltip.SetItemByID then
                GameTooltip:SetItemByID(owner.rewardItemID)
            elseif owner.rewardSpellID and GameTooltip.SetMountBySpellID then
                GameTooltip:SetMountBySpellID(owner.rewardSpellID)
            else
                GameTooltip:SetText(owner.extra:GetText() or "", 1, 0.82, 0)
            end
            GameTooltip:Show()
        end)
        row.rewardHit:SetScript("OnLeave", function() GameTooltip:Hide() end)
        row.rewardHit:SetScript("OnClick", function(self)
            local owner = self:GetParent()
            local onClick = owner:GetScript("OnClick")
            if onClick then onClick(owner, "LeftButton") end
        end)
        row.name = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        row.name:SetPoint("LEFT", row, "LEFT", 0, 0)
        row.name:SetPoint("RIGHT", row.rewardIcon, "LEFT", -10, 0)
        row.name:SetJustifyH("LEFT")
        row.name:SetWordWrap(false)
        row:SetScript("OnClick", function(self)
            local criterion = self.criterion
            if not criterion or self.kind == "header" then return end
            if self.stepKey then
                -- Multi-step treasure: show or hide its steps under the row.
                M.expanded = M.expanded or {}
                M.expanded[self.stepKey] = not M.expanded[self.stepKey]
                M.keepScroll = M.frames.rowScroll:GetVerticalScroll()
                RefreshAchievementsView()
                return
            end
            if criterion.childID then
                local level = M.stack and M.stack[#M.stack]
                local entries, selected = {}, 1
                for _, other in ipairs(self.siblings or {}) do
                    if other.childID then
                        entries[#entries + 1] = other.childID
                        if other == criterion then selected = #entries end
                    end
                end
                M.stack[#M.stack + 1] = {
                    title = self.parentName, entries = entries, selected = selected,
                    color = level and level.color,
                }
                RefreshAchievementsView()
            elseif criterion.glyph and lv.SetGlyphWaypoint then
                lv.SetGlyphWaypoint(criterion.glyph, criterion.glyphZone)
            elseif self.info and self.info.mapID and self.info.x and self.info.y then
                SetAchievementTreasureWaypoint(self.info.mapID, self.info.x, self.info.y, self.waypointTitle or criterion.name)
            end
        end)
        row:SetScript("OnEnter", function(self)
            local criterion = self.criterion
            if not criterion then return end
            local info = self.info
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText(criterion.name, 1, 0.82, 0)
            if self.state then GameTooltip:AddLine(StatusLabel(self.state), 1, 1, 1) end
            if criterion.waypoint then
                GameTooltip:AddLine(string.format("%.2f, %.2f", criterion.waypoint.x, criterion.waypoint.y), 1, 1, 1)
            end
            if self.renownText then GameTooltip:AddLine(self.renownText, 1, 0.82, 0) end
            if info then
                if info.note then GameTooltip:AddLine(lv.LocalizeDisplayText(info.note, info.note), 0.8, 0.8, 0.8, true) end
                if info.rep then GameTooltip:AddLine(lv.LocalizeDisplayText(info.rep, info.rep), 0.8, 0.8, 0.8, true) end
                for _, step in ipairs(info.steps or {}) do
                    if step.text then GameTooltip:AddLine("- " .. lv.LocalizeDisplayText(step.text, step.text), 0.8, 0.8, 0.8, true) end
                end
                for _, reward in ipairs(info.rewards or {}) do
                    if reward.label then GameTooltip:AddLine(lv.LocalizeDisplayText(reward.label, reward.label), 1, 0.502, 0.251) end
                end
            end
            if criterion.childID or self.stepKey then
                GameTooltip:AddLine(UIText("TEXT_ACHIEVEMENT_CLICK_OPEN", "Click to open."), 0.6, 0.8, 1)
            elseif info and info.mapID and info.x and info.y then
                GameTooltip:AddLine(UIText("TOOLTIP_RUNESTONE_SET_WAYPOINT"), 0.6, 0.8, 1)
            end
            GameTooltip:Show()
        end)
        row:SetScript("OnLeave", function() GameTooltip:Hide() end)
        f.rows[index] = row
        return row
    end

    -- Up to three reward icons for a row (rares can drop several items).
    local function GetDetailRewardIcons(info)
        local list = {}
        if info and type(info.rewards) == "table" and #info.rewards > 1 and C_Item and C_Item.GetItemIconByID then
            for _, reward in ipairs(info.rewards) do
                if #list >= 3 then break end
                local icon = reward.itemID and C_Item.GetItemIconByID(reward.itemID)
                if icon then list[#list + 1] = { icon = icon, itemID = reward.itemID, label = reward.label } end
            end
        end
        if #list == 0 then
            local icon, itemID, spellID = GetDetailRewardIcon(info)
            if icon then list[1] = { icon = icon, itemID = itemID, spellID = spellID } end
        end
        return list
    end

    -- Second and third reward icons on a detail row, left of the first.
    local function GetRowIcon(row, index)
        row.moreIcons = row.moreIcons or {}
        local button = row.moreIcons[index]
        if button then return button end
        button = CreateFrame("Button", nil, row)
        button:SetSize(16, 16)
        button.icon = button:CreateTexture(nil, "ARTWORK")
        button.icon:SetAllPoints()
        button:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            if self.itemID and GameTooltip.SetItemByID then
                GameTooltip:SetItemByID(self.itemID)
            else
                GameTooltip:SetText(self.label and lv.LocalizeDisplayText(self.label, self.label) or "", 1, 0.82, 0)
            end
            GameTooltip:Show()
        end)
        button:SetScript("OnLeave", function() GameTooltip:Hide() end)
        row.moreIcons[index] = button
        return button
    end

    -- One item of a rare achievement's shared loot: icon and name, item tooltip.
    local function GetLootSlot(index)
        local f = M.frames
        local slot = f.lootSlots[index]
        if slot then return slot end
        slot = CreateFrame("Button", nil, f.panel)
        slot.icon = slot:CreateTexture(nil, "ARTWORK")
        slot.icon:SetSize(20, 20)
        slot.icon:SetPoint("LEFT", slot, "LEFT", 0, 0)
        slot.label = slot:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        slot.label:SetPoint("LEFT", slot.icon, "RIGHT", 6, 0)
        slot.label:SetPoint("RIGHT", slot, "RIGHT", 0, 0)
        slot.label:SetJustifyH("LEFT")
        slot.label:SetWordWrap(false)
        slot:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            if self.itemID and GameTooltip.SetItemByID then
                GameTooltip:SetItemByID(self.itemID)
            else
                GameTooltip:SetText(self.label:GetText() or "", 1, 0.82, 0)
            end
            if self.note and self.note ~= "" then
                GameTooltip:AddLine(" ")
                GameTooltip:AddLine(UIText(self.note, self.note), 0.8, 0.8, 0.8, true)
            end
            GameTooltip:Show()
        end)
        slot:SetScript("OnLeave", function() GameTooltip:Hide() end)
        f.lootSlots[index] = slot
        return slot
    end

    -- Shared loot strip under the reward line; returns the new list top.
    local function RenderSharedLoot(theme, achievementID, listTop, width)
        local f = M.frames
        local loot = MIDNIGHT_RARES_SHARED_LOOT[achievementID]
        local count = 0
        if loot and #loot > 0 then
            f.lootLabel:ClearAllPoints()
            f.lootLabel:SetPoint("TOPLEFT", f.panel, "TOPLEFT", 14, listTop)
            f.lootLabel:SetText(lv.ModernLabel(UIText("LABEL_SHARED_LOOT")))
            SetFontSize(f.lootLabel, 10)
            f.lootLabel:SetTextColor(unpack(theme.textMuted))
            f.lootLabel:Show()
            local slotWidth = math.floor(width / #loot)
            for _, item in ipairs(loot) do
                if item.itemID then
                    count = count + 1
                    local slot = GetLootSlot(count)
                    slot:ClearAllPoints()
                    slot:SetPoint("TOPLEFT", f.panel, "TOPLEFT", 14 + (count - 1) * slotWidth, listTop - 16)
                    slot:SetSize(math.max(24, slotWidth - 8), 20)
                    slot.icon:SetTexture(C_Item and C_Item.GetItemIconByID and C_Item.GetItemIconByID(item.itemID) or nil)
                    slot.label:SetText(item.label and lv.LocalizeDisplayText(item.label, item.label) or lv.GetLocalizedItemNameByID(item.itemID, "Item"))
                    SetFontSize(slot.label, 11)
                    slot.label:SetTextColor(unpack(theme.textSecondary))
                    slot.itemID, slot.note = item.itemID, item.note
                    slot:Show()
                end
            end
            listTop = listTop - 46
        else
            f.lootLabel:Hide()
        end
        for i = count + 1, #f.lootSlots do f.lootSlots[i]:Hide() end
        return listTop
    end

    -- Dust 'Em Off: LiteVault's moth groups (with waypoints) replace the game's
    -- single counted criterion.
    local function GetMothCriteria()
        local list = {}
        for _, group in ipairs(DUST_EM_OFF_GROUPS or {}) do
            local got, total = 0, #(group.entries or {})
            for _, moth in ipairs(group.entries or {}) do
                if IsDustMothCollected(moth) then got = got + 1 end
            end
            list[#list + 1] = { kind = "header", name = lv.LocalizeDisplayText(group.name, group.name), note = group.note, got = got, total = total }
            for _, moth in ipairs(group.entries or {}) do
                list[#list + 1] = { kind = "moth", name = moth.name, waypoint = moth, done = IsDustMothCollected(moth), quantity = 0, required = 0 }
            end
        end
        return list
    end

    local function RenderDetail(theme)
        local f = M.frames
        for _, card in ipairs(f.cards) do card:Hide() end
        local level = M.stack[#M.stack]
        local entries = level.getEntries and level.getEntries() or level.entries or {}
        if #entries == 0 then
            M.stack = nil
            return false
        end
        level.selected = math.max(1, math.min(level.selected or 1, #entries))
        local selectedID = entries[level.selected]
        local color = level.color or theme.textGold

        -- Left column.
        f.left:ClearAllPoints()
        f.left:SetPoint("TOPLEFT", AchievementView, "TOPLEFT", 0, BODY_TOP)
        f.left:SetPoint("BOTTOMLEFT", AchievementView, "BOTTOMLEFT", 0, 0)
        f.left:SetWidth(LIST_WIDTH)
        f.left:Show()
        local previous = M.stack[#M.stack - 1]
        local backLabel = previous and previous.title
            or UIText(achievementHomeSection == "meta" and "TAB_META_ACHIEVEMENTS" or "TAB_TRACKERS")
        f.back:ClearAllPoints()
        f.back:SetPoint("TOPLEFT", f.left, "TOPLEFT", 0, 0)
        f.back.Text:SetText("< " .. backLabel)
        SetFontSize(f.back.Text, 12)
        f.back.Text:SetTextColor(unpack(theme.textSecondary))
        f.back:SetWidth(math.ceil(f.back.Text:GetStringWidth() or 60) + 4)
        f.back:Show()
        f.title:ClearAllPoints()
        f.title:SetPoint("TOPLEFT", f.back, "BOTTOMLEFT", 0, -6)
        f.title:SetPoint("RIGHT", f.left, "RIGHT", 0, 0)
        f.title:SetText(level.title or "")
        SetFontSize(f.title, 16)
        f.title:SetTextColor(unpack(theme.textPrimary))
        local doneCount = 0
        for _, id in ipairs(entries) do
            if HasAchievement(id) then doneCount = doneCount + 1 end
        end
        f.summary:ClearAllPoints()
        f.summary:SetPoint("TOPLEFT", f.title, "BOTTOMLEFT", 0, -4)
        f.summary:SetText(level.summary or string.format(UIText("TEXT_ACHIEVEMENT_PROGRESS_FMT", "%d of %d complete"), doneCount, #entries))
        SetFontSize(f.summary, 11)
        f.summary:SetTextColor(unpack(theme.textMuted))
        f.listScroll:ClearAllPoints()
        f.listScroll:SetPoint("TOPLEFT", f.summary, "BOTTOMLEFT", 0, -12)
        f.listScroll:SetPoint("BOTTOMRIGHT", f.left, "BOTTOMRIGHT", 0, 0)
        local inset = theme.modernInset or theme.backgroundSolid
        for index, id in ipairs(entries) do
            local row = GetListRow(index)
            local done, total = GetProgress(id)
            local complete = done >= total
            local selected = index == level.selected
            row.entryIndex = index
            row.selected = selected
            row:ClearAllPoints()
            row:SetPoint("TOPLEFT", f.listChild, "TOPLEFT", 0, -(index - 1) * (LIST_ROW_HEIGHT + LIST_ROW_GAP))
            row:SetWidth(LIST_WIDTH)
            local bg = selected and theme.backgroundAlt or theme.dataBoxBg
            row:SetBackdropColor(bg[1], bg[2], bg[3], 1)
            row:SetBackdropBorderColor(0, 0, 0, 0)
            row.stripe:SetShown(selected)
            row.name:SetText(GetAchievementName(id))
            SetFontSize(row.name, 12)
            row.name:SetTextColor(unpack(theme.textPrimary))
            row.count:SetText(done .. " / " .. total)
            SetFontSize(row.count, 11)
            if complete then
                row.count:SetTextColor(unpack(STATE_COLORS.done))
            else
                row.count:SetTextColor(unpack(theme.textMuted))
            end
            lv.SetCapsule(row.track, inset)
            if done > 0 then
                row.fill:SetWidth(math.max(4, (LIST_WIDTH - 30) * done / total))
                lv.SetCapsule(row.fill, complete and STATE_COLORS.done or color)
                row.fill:Show()
            else
                row.fill:Hide()
            end
            row:Show()
        end
        for index = #entries + 1, #f.listRows do f.listRows[index]:Hide() end
        f.listChild:SetHeight(#entries * (LIST_ROW_HEIGHT + LIST_ROW_GAP))

        -- Right panel: selected achievement.
        f.panel:ClearAllPoints()
        f.panel:SetPoint("TOPLEFT", AchievementView, "TOPLEFT", LIST_WIDTH + 20, BODY_TOP)
        f.panel:SetPoint("BOTTOMRIGHT", AchievementView, "BOTTOMRIGHT", 0, 0)
        f.panel:SetBackdropColor(theme.dataBoxBg[1], theme.dataBoxBg[2], theme.dataBoxBg[3], 1)
        f.panel:SetBackdropBorderColor(0, 0, 0, 0)
        f.panel:Show()
        local selName = GetAchievementName(selectedID)
        local selDone, selTotal = GetProgress(selectedID)
        f.selCount:ClearAllPoints()
        f.selCount:SetPoint("TOPRIGHT", f.panel, "TOPRIGHT", -14, -14)
        f.selCount:SetText(selDone .. " / " .. selTotal)
        SetFontSize(f.selCount, 12)
        f.selCount:SetTextColor(unpack(theme.textMuted))
        f.selName:ClearAllPoints()
        f.selName:SetPoint("TOPLEFT", f.panel, "TOPLEFT", 14, -12)
        f.selName:SetPoint("RIGHT", f.selCount, "LEFT", -10, 0)
        f.selName:SetText(selName)
        SetFontSize(f.selName, 15)
        f.selName:SetTextColor(unpack(theme.textPrimary))

        local reward = GetRewardDisplay(selectedID)
        local listTop = -40
        if reward and reward.label then
            local earned = HasAchievement(selectedID)
            local rewardColor = earned and STATE_COLORS.done or REWARD_UNEARNED
            f.rewardIcon:ClearAllPoints()
            f.rewardIcon:SetPoint("TOPLEFT", f.panel, "TOPLEFT", 14, -40)
            f.rewardIcon:SetTexture(reward.icon)
            f.rewardIcon:SetShown(reward.icon ~= nil)
            f.rewardLabel:ClearAllPoints()
            if reward.icon then
                f.rewardLabel:SetPoint("LEFT", f.rewardIcon, "RIGHT", 8, 0)
            else
                f.rewardLabel:SetPoint("LEFT", f.panel, "TOPLEFT", 14, -50)
            end
            f.rewardLabel:SetText(UIText("LABEL_REWARD"))
            SetFontSize(f.rewardLabel, 11)
            f.rewardLabel:SetTextColor(unpack(theme.textMuted))
            f.rewardLabel:Show()
            f.rewardText:ClearAllPoints()
            f.rewardText:SetPoint("LEFT", f.rewardLabel, "RIGHT", 8, 0)
            f.rewardText:SetPoint("RIGHT", f.panel, "RIGHT", -14, 0)
            f.rewardText:SetText(reward.label)
            SetFontSize(f.rewardText, 11)
            f.rewardText:SetTextColor(rewardColor[1], rewardColor[2], rewardColor[3])
            f.rewardText:Show()
            f.rewardButton:ClearAllPoints()
            f.rewardButton:SetPoint("TOPLEFT", f.panel, "TOPLEFT", 12, -38)
            f.rewardButton:SetPoint("RIGHT", f.panel, "RIGHT", -12, 0)
            f.rewardButton:SetHeight(24)
            f.rewardButton:SetScript("OnEnter", function(self)
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                if reward.tooltipType == "item" and reward.tooltipValue and GameTooltip.SetItemByID then
                    GameTooltip:SetItemByID(reward.tooltipValue)
                elseif reward.tooltipType == "mount" and reward.tooltipValue and GameTooltip.SetMountBySpellID then
                    GameTooltip:SetMountBySpellID(reward.tooltipValue)
                else
                    GameTooltip:SetText(reward.label, 1, 0.82, 0)
                end
                GameTooltip:Show()
            end)
            f.rewardButton:Show()
            listTop = -76
        else
            f.rewardIcon:Hide()
            f.rewardLabel:Hide()
            f.rewardText:Hide()
            f.rewardButton:Hide()
        end

        local rowWidth = math.max(1, (f.panel:GetWidth() or 612) - 28)
        if rowWidth < 50 then rowWidth = (AchievementView:GetWidth() or 932) - LIST_WIDTH - 20 - 28 end
        listTop = RenderSharedLoot(theme, selectedID, listTop, rowWidth)

        f.detailsLabel:ClearAllPoints()
        f.detailsLabel:SetPoint("TOPLEFT", f.panel, "TOPLEFT", 14, listTop)
        f.detailsLabel:SetText(lv.ModernLabel(UIText("LABEL_DETAILS")))
        SetFontSize(f.detailsLabel, 10)
        f.detailsLabel:SetTextColor(unpack(theme.textMuted))
        f.detailsLabel:Show()
        f.rowScroll:ClearAllPoints()
        f.rowScroll:SetPoint("TOPLEFT", f.panel, "TOPLEFT", 14, listTop - 16)
        f.rowScroll:SetPoint("BOTTOMRIGHT", f.panel, "BOTTOMRIGHT", -14, 12)

        local criteria = ReadCriteria(selectedID)
        if selectedID == ACH.DUST_EM_OFF then criteria = GetMothCriteria() end
        -- Highest Peaks: LiteVault's telescope list (keyed by achievement, not by
        -- criterion name) replaces the criteria.
        local waypointList = MIDNIGHT_HIGHEST_PEAKS_WAYPOINTS[selectedID]
        local renownText
        if waypointList and #waypointList > 0 then
            local telescopeStates = lv.GetTelescopeStates(selectedID, HasAchievement(selectedID))
            criteria = {}
            for i, point in ipairs(waypointList) do
                local telescopeState = telescopeStates[i] or "unknown"
                criteria[i] = { name = point.name, done = telescopeState == "done", quantity = 0, required = 0, waypoint = point, fixedState = telescopeState }
            end
            local renownKey = MIDNIGHT_HIGHEST_PEAKS_RENOWN_KEYS[selectedID]
            local renownLabel = (renownKey and L[renownKey] and L[renownKey] ~= renownKey) and L[renownKey] or nil
            renownText = renownLabel and string.format(UIText("LABEL_100_RENOWN_FMT"), renownLabel) or nil
        end
        -- A Delve's Discoveries achievement: its three Sturdy Chests, each with
        -- its spot inside the Delve. The game only reports the chests found as
        -- a count, so a chest shows done once the whole achievement is.
        local delveTreasure = DELVE_TREASURE_WAYPOINTS[selectedID]
        if delveTreasure then
            local complete = HasAchievement(selectedID)
            criteria = {}
            for i, chest in ipairs(delveTreasure.chests) do
                local label = string.format(UIText("LABEL_STURDY_CHEST_FMT", "Sturdy Chest %d"), i)
                criteria[i] = {
                    name = label, done = complete, quantity = 0, required = 0,
                    waypoint = { mapID = delveTreasure.mapID, x = chest[1], y = chest[2], name = label },
                }
            end
        end
        -- Glyph Hunter zones: one row per glyph, with its map waypoint.
        for _, zone in ipairs((lv.GetMidnightGlyphZones and lv.GetMidnightGlyphZones()) or {}) do
            if zone.achievementID == selectedID and type(zone.glyphs) == "table" and #zone.glyphs > 0 then
                criteria = {}
                for i, glyph in ipairs(zone.glyphs) do
                    criteria[i] = {
                        name = glyph.label, quantity = 0, required = 0,
                        done = (lv.IsGlyphCompleted and lv.IsGlyphCompleted(zone, glyph)) or HasAchievement(selectedID),
                        waypoint = { mapID = zone.map, x = glyph.x * 100, y = glyph.y * 100 },
                        glyph = glyph, glyphZone = zone,
                    }
                end
                break
            end
        end
        -- Rows to draw: each criterion, a moth group's header, and the steps of
        -- an opened multi-step treasure.
        local display = {}
        for _, criterion in ipairs(criteria) do
          if criterion.kind == "header" then
            display[#display + 1] = {
                kind = "header", criterion = criterion, info = { note = criterion.note },
                state = (criterion.got >= criterion.total and "done") or (criterion.got > 0 and "in_progress") or "not_started",
                extra = criterion.got .. " / " .. criterion.total,
            }
          else
            local info = criterion.waypoint or criterion.info or GetDetailInfo(criterion.name)
            local state, extra = "not_started", nil
            if criterion.childID then
                local childDone, childTotal = GetProgress(criterion.childID)
                extra = childDone .. " / " .. childTotal
                if criterion.done or childDone >= childTotal then
                    state = "done"
                elseif childDone > 0 then
                    state = "in_progress"
                end
            elseif criterion.done then
                state = "done"
            elseif criterion.required > 1 and criterion.quantity > 0 then
                state = "in_progress"
            end
            if criterion.waypoint then
                extra = string.format("%.2f, %.2f", criterion.waypoint.x, criterion.waypoint.y)
            elseif not criterion.childID then
                if criterion.required > 1 then
                    extra = math.min(criterion.quantity, criterion.required) .. " / " .. criterion.required
                else
                    extra = GetDetailRewardText(info)
                end
            end
            if criterion.done then state = "done" end
            if criterion.fixedState then state = criterion.fixedState end
            local entry = {
                kind = criterion.kind, criterion = criterion, info = info, state = state, extra = extra,
                renownText = renownText, indent = criterion.kind == "moth" and 14 or 0,
            }
            if not criterion.childID and criterion.required <= 1 then entry.icons = GetDetailRewardIcons(info) end
            local steps = (not criterion.childID and not criterion.waypoint and info and type(info.steps) == "table" and #info.steps > 0) and info.steps or nil
            if steps then entry.stepKey = selectedID .. ":" .. criterion.name end
            display[#display + 1] = entry
            if steps and M.expanded and M.expanded[entry.stepKey] then
                for _, step in ipairs(steps) do
                    if step.x and step.y then
                        local text = step.text and lv.LocalizeDisplayText(step.text, step.text) or ""
                        display[#display + 1] = {
                            kind = "step", indent = 14,
                            criterion = { name = text, waypoint = step },
                            info = { mapID = step.mapID or info.mapID, x = step.x, y = step.y },
                            waypointTitle = criterion.name,
                            extra = string.format("%.2f, %.2f", step.x, step.y),
                        }
                    end
                end
            end
          end
        end

        for index, entry in ipairs(display) do
            local row = GetDetailRow(index)
            local criterion = entry.criterion
            row.kind = entry.kind
            row.stepKey = entry.stepKey
            row.waypointTitle = entry.waypointTitle
            row.renownText = entry.renownText
            row.criterion = criterion
            row.siblings = criteria
            row.parentName = selName
            row.info = entry.info
            row.state = entry.state
            row:ClearAllPoints()
            row:SetPoint("TOPLEFT", f.rowChild, "TOPLEFT", 0, -(index - 1) * ROW_HEIGHT)
            row:SetWidth(rowWidth)
            SetPill(row, entry.state, theme)
            row.extra:SetText(entry.extra or "")
            SetFontSize(row.extra, 11)
            row.extra:SetTextColor(unpack(theme.textMuted))
            row.extra:SetWidth(math.min(220, math.ceil(row.extra:GetStringWidth() or 0) + 2))
            local icons = entry.icons or {}
            local first = icons[1]
            row.rewardItemID = first and first.itemID or nil
            row.rewardSpellID = first and first.spellID or nil
            row.rewardIcon:SetTexture(first and first.icon or nil)
            row.rewardIcon:SetShown(first ~= nil)
            row.rewardIcon:SetWidth(first and 16 or 1)
            row.rewardHit:SetShown(first ~= nil)
            local leftmost = row.rewardIcon
            for i = 2, 3 do
                local data = icons[i]
                if data then
                    local button = GetRowIcon(row, i)
                    button:ClearAllPoints()
                    button:SetPoint("RIGHT", leftmost, "LEFT", -4, 0)
                    button.icon:SetTexture(data.icon)
                    button.itemID, button.label = data.itemID, data.label
                    button:Show()
                    leftmost = button
                elseif row.moreIcons and row.moreIcons[i] then
                    row.moreIcons[i]:Hide()
                end
            end
            row.name:ClearAllPoints()
            row.name:SetPoint("LEFT", row, "LEFT", entry.indent or 0, 0)
            row.name:SetPoint("RIGHT", leftmost, "LEFT", -10, 0)
            row.name:SetText(criterion.name)
            SetFontSize(row.name, entry.kind == "step" and 11 or 12)
            if entry.kind == "header" then
                row.name:SetTextColor(unpack(theme.textGold or theme.textPrimary))
            elseif entry.kind == "step" then
                row.name:SetTextColor(unpack(theme.textSecondary))
            else
                row.name:SetTextColor(unpack(theme.textPrimary))
            end
            row:Show()
        end
        for index = #display + 1, #f.rows do f.rows[index]:Hide() end
        f.rowChild:SetSize(rowWidth, math.max(1, #display * ROW_HEIGHT))
        f.rowScroll:SetVerticalScroll(M.keepScroll or 0)
        M.keepScroll = nil
        if #display == 0 then
            f.empty:ClearAllPoints()
            f.empty:SetPoint("TOPLEFT", f.panel, "TOPLEFT", 24, listTop - 40)
            f.empty:SetPoint("RIGHT", f.panel, "RIGHT", -24, 0)
            f.empty:SetText(GetAchievementDescription(selectedID) or UIText("TEXT_ACHIEVEMENT_NO_DETAILS", "No details for this achievement."))
            SetFontSize(f.empty, 12)
            f.empty:SetTextColor(unpack(theme.textMuted))
            f.empty:Show()
        else
            f.empty:Hide()
        end
        return true
    end

    -- ---------- Page frame, title and switch ----------
    local function LayoutPage(theme)
        local f = M.frames
        AchievementView:ClearAllPoints()
        AchievementView:SetPoint("TOPLEFT", LVWindow, "TOPLEFT", 24, -68)
        AchievementView:SetPoint("BOTTOMRIGHT", LVWindow, "BOTTOMRIGHT", -24, 20)
        AchievementView:SetBackdropColor(0, 0, 0, 0)
        AchievementView:SetBackdropBorderColor(0, 0, 0, 0)
        if AchievementView.lvBorderStyleInner then AchievementView.lvBorderStyleInner:Hide() end
        achievementsTitle:ClearAllPoints()
        achievementsTitle:SetPoint("TOPLEFT", AchievementView, "TOPLEFT", 0, 0)
        achievementsTitle:SetText(UIText("TITLE_ACHIEVEMENTS"))
        SetFontSize(achievementsTitle, 20)
        achievementsTitle:SetTextColor(unpack(theme.textPrimary))
        achievementsSubtitle:ClearAllPoints()
        achievementsSubtitle:SetPoint("TOPLEFT", achievementsTitle, "BOTTOMLEFT", 0, -4)
        achievementsSubtitle:SetText(lv.GetLegacySummary and lv.GetLegacySummary() or UIText("DESC_ACHIEVEMENTS"))
        SetFontSize(achievementsSubtitle, 12)
        achievementsSubtitle:SetTextColor(unpack(theme.textMuted))

        local track = theme.modernInset or theme.backgroundSolid
        f.switch:SetBackdropColor(track[1], track[2], track[3], 1)
        f.switch:SetBackdropBorderColor(0, 0, 0, 0)
        local x = 2
        for _, button in ipairs(f.segments) do
            button.Text:SetText(UIText(button.labelKey))
            SetFontSize(button.Text, 12)
            local width = math.ceil(button.Text:GetStringWidth() or 60) + 28
            button:SetWidth(width)
            button:ClearAllPoints()
            button:SetPoint("LEFT", f.switch, "LEFT", x, 0)
            x = x + width
            lv.StyleSegment(button, button.sectionKey == achievementHomeSection, false)
        end
        f.switch:SetWidth(x + 2)
        f.switch:ClearAllPoints()
        f.switch:SetPoint("TOPRIGHT", AchievementView, "TOPRIGHT", 0, -6)
        f.switch:Show()
    end

    -- Draws the tab.
    function M.Render()
        local theme = lv.GetTheme()
        EnsureFrames()
        -- Hide every base page; this view draws its own.
        SetAchievementSubviewVisibility({})
        glyphHunterBackBtn:Hide()
        achievementsEmpty:Hide()
        for _, panel in ipairs(achievementPanels) do panel:Hide() end
        LayoutPage(theme)
        if M.stack and RenderDetail(theme) then return true end
        RenderHome(theme)
        return true
    end

    -- A theme refresh while the tab is open redraws it right away.
    lv.RegisterThemedElement(AchievementView, function()
        if AchievementView:IsShown() then RefreshAchievementsView() end
    end)
end

function lv.SetMainView(view)
    currentMainView = ((view == "achievements") or (view == "instances") or (view == "options") or (view == "factions") or (view == "profit")) and view or "dashboard"
    if currentMainView ~= "factions" and lv.HideFactionSection then lv.HideFactionSection() end
    if env.setCurrentMainView then
        env.setCurrentMainView(currentMainView)
    end
    if lv.LVVaultWindow then
        lv.LVVaultWindow:Hide()
    end
    if lv.ProfitGraphWindow then
        lv.ProfitGraphWindow:Hide()
    end
    if currentMainView == "achievements" then
        achievementSubView = "home"
        achievementHomeSection = "trackers"
        achievementReturnSection = "trackers"
        achievementsModern.stack = nil
        if lv.CloseAuxPanels then lv.CloseAuxPanels(nil) end
        SetDashboardContentVisible(false)
        SetProfitContentVisible(false)
        SetFactionCardsVisible(false)
        AchievementView:Show()
        if lv.OptionsPanel then lv.OptionsPanel:Hide() end
        if _G["LiteVaultInstancePanel"] then _G["LiteVaultInstancePanel"]:Hide() end
        local factionWeeklyWindow = GetFactionWeeklyWindow()
        if factionWeeklyWindow then factionWeeklyWindow:Hide() end
        ApplyAchievementsTheme(lv.GetTheme and lv.GetTheme() or nil)
        RefreshAchievementsView()
    elseif currentMainView == "factions" then
        AchievementView:Hide()
        if lv.OptionsPanel then lv.OptionsPanel:Hide() end
        if _G["LiteVaultInstancePanel"] then _G["LiteVaultInstancePanel"]:Hide() end
        SetDashboardContentVisible(false)
        SetProfitContentVisible(false)
        if lv.ShowForeverFactions then
            lv.ShowForeverFactions()
        elseif lv.ShowFactionSection then
            lv.ShowFactionSection()
        else
            local factionWeeklyWindow = GetFactionWeeklyWindow()
            if factionWeeklyWindow then factionWeeklyWindow:Show() end
            SetFactionCardsVisible(true)
        end
    elseif currentMainView == "options" then
        AchievementView:Hide()
        if _G["LiteVaultInstancePanel"] then _G["LiteVaultInstancePanel"]:Hide() end
        local factionWeeklyWindow = GetFactionWeeklyWindow()
        if factionWeeklyWindow then factionWeeklyWindow:Hide() end
        SetDashboardContentVisible(false)
        SetProfitContentVisible(false)
        SetFactionCardsVisible(false)
        if lv.OptionsPanel then
            if LiteVaultDB then
                if lv.disableTimePlayedCB then
                    lv.disableTimePlayedCB:SetChecked(LiteVaultDB.disableTimePlayed or false)
                end
                local use24 = false
                if GetCVarBool then
                    use24 = GetCVarBool("timeMgrUseMilitaryTime")
                else
                    use24 = (LiteVaultDB.use24HourClock ~= false)
                end
                if lv.timeFormatCB then
                    lv.timeFormatCB:SetChecked(use24 and true or false)
                end
                if lv.disableBagViewCB then
                    lv.disableBagViewCB:SetChecked(LiteVaultDB.disableBagViewing or false)
                end
                if lv.disableOverlayCB then
                    lv.disableOverlayCB:SetChecked(LiteVaultDB.disableCharacterOverlay or false)
                end
            end
            if lv.UpdateLangButtons then
                lv.UpdateLangButtons()
            end
            lv.OptionsPanel:Show()
            if lv.UpdateOptionsPanelLayout then
                lv.UpdateOptionsPanelLayout()
            end
        end
    elseif currentMainView == "profit" then
        AchievementView:Hide()
        if lv.OptionsPanel then lv.OptionsPanel:Hide() end
        if _G["LiteVaultInstancePanel"] then _G["LiteVaultInstancePanel"]:Hide() end
        local factionWeeklyWindow = GetFactionWeeklyWindow()
        if factionWeeklyWindow then factionWeeklyWindow:Hide() end
        if lv.CloseAuxPanels then lv.CloseAuxPanels(nil) end
        SetDashboardContentVisible(false)
        SetFactionCardsVisible(false)
        SetProfitContentVisible(true)
        if lv.UpdateProfitDisplays then
            lv.UpdateProfitDisplays()
        end
    elseif currentMainView == "instances" then
        AchievementView:Hide()
        if lv.OptionsPanel then lv.OptionsPanel:Hide() end
        local factionWeeklyWindow = GetFactionWeeklyWindow()
        if factionWeeklyWindow then factionWeeklyWindow:Hide() end
        if lv.CloseAuxPanels then lv.CloseAuxPanels("instances") end
        SetDashboardContentVisible(false)
        SetProfitContentVisible(false)
        SetFactionCardsVisible(false)
        if lv.ShowInstancePanel then
            lv.ShowInstancePanel()
        end
    else
        AchievementView:Hide()
        if lv.OptionsPanel then lv.OptionsPanel:Hide() end
        if _G["LiteVaultInstancePanel"] then _G["LiteVaultInstancePanel"]:Hide() end
        local factionWeeklyWindow = GetFactionWeeklyWindow()
        if factionWeeklyWindow then factionWeeklyWindow:Hide() end
        SetDashboardContentVisible(true)
        SetProfitContentVisible(false)
        SetFactionCardsVisible(false)
    end
    RefreshAchievementsButton()
end

home.glyphHunterLaunchBtn:SetScript("OnClick", function()
    achievementSubView = "glyphs"
    RefreshAchievementsView()
end)

home.treasureLaunchBtn:SetScript("OnClick", function()
    achievementSubView = "treasures"
    treasureSelectedAchievementID = TREASURES_OF_MIDNIGHT[1] and TREASURES_OF_MIDNIGHT[1].id or nil
    RefreshAchievementsView()
end)

home.delverLaunchBtn:SetScript("OnClick", function()
    achievementSubView = "delver"
    RefreshAchievementsView()
end)

home.peaksLaunchBtn:SetScript("OnClick", function()
    achievementSubView = "peaks"
    peaksSelectedAchievementID = MIDNIGHT_HIGHEST_PEAKS_CRITERIA[1] and MIDNIGHT_HIGHEST_PEAKS_CRITERIA[1].id or nil
    RefreshAchievementsView()
end)

home.raresLaunchBtn:SetScript("OnClick", function()
    achievementSubView = "rares"
    rares.selectedAchievementID = MIDNIGHT_RARES_OF_MIDNIGHT[1] and MIDNIGHT_RARES_OF_MIDNIGHT[1].id or nil
    RefreshAchievementsView()
end)

home.loreLaunchBtn:SetScript("OnClick", function()
    if not ACH.STUDENT_OF_HISSSTORY_CONFIG.available then return end
    achievementSubView = "studentofhissstory"
    RefreshAchievementsView()
end)
home.honoredDeadLaunchBtn:SetScript("OnClick", function()
    if not ACH.HONORED_DEAD_CONFIG.available then return end
    meta121.honoredDeadReturn = nil
    achievementReturnSection = "trackers"
    achievementSubView = "honoreddead"
    RefreshAchievementsView()
end)
home.ulatekLaunchBtn:SetScript("OnClick", function() if ACH.META_12_1.available then meta121.parentIndex = 1; meta121.childIndex = nil; achievementSubView = "meta121"; RefreshAchievementsView() end end)
home.assaultVaultLaunchBtn:SetScript("OnClick", function() if ACH.META_12_1.available then meta121.parentIndex = 2; meta121.childIndex = nil; achievementSubView = "meta121"; RefreshAchievementsView() end end)

home.everPaintingLaunchBtn:SetScript("OnClick", function()
    achievementSubView = "everpainting"
    RefreshAchievementsView()
end)

home.runestoneRushLaunchBtn:SetScript("OnClick", function()
    achievementSubView = "runestonerush"
    RefreshAchievementsView()
end)

home.partyMustGoOnLaunchBtn:SetScript("OnClick", function()
    achievementSubView = "partymustgoon"
    RefreshAchievementsView()
end)

home.exploreEversongLaunchBtn:SetScript("OnClick", function()
    achievementSubView = "exploreeversong"
    RefreshAchievementsView()
end)

home.foreverSongLaunchBtn:SetScript("OnClick", function()
    achievementSubView = "foreversong"
    RefreshAchievementsView()
end)

home.lightUpTheNightLaunchBtn:SetScript("OnClick", function()
    achievementSubView = "lightupthenight"
    RefreshAchievementsView()
end)

home.yellingIntoVoidstormLaunchBtn:SetScript("OnClick", function()
    achievementSubView = "yellingintovoidstorm"
    RefreshAchievementsView()
end)

home.makingAnAmaniLaunchBtn:SetScript("OnClick", function()
    achievementSubView = "makinganamani"
    RefreshAchievementsView()
end)

home.thatsAlnFolksLaunchBtn:SetScript("OnClick", function()
    achievementSubView = "thatsalnfolks"
    RefreshAchievementsView()
end)

for _, btn in ipairs(home.sectionButtons) do
    btn:SetScript("OnClick", function(self)
        achievementHomeSection = self.sectionKey
        achievementReturnSection = self.sectionKey
        RefreshAchievementsView()
    end)
    btn:SetScript("OnEnter", function(self)
        local t = lv.GetTheme()
        self:SetBackdropColor(unpack(t.buttonBgHover or t.buttonBg))
        self:SetBackdropBorderColor(unpack(t.borderHover or t.borderPrimary))
    end)
    btn:SetScript("OnLeave", function()
        ApplyAchievementsTheme(lv.GetTheme and lv.GetTheme() or nil)
    end)
end

glyphHunterBackBtn:SetScript("OnClick", function()
    if achievementSubView == "honoreddead" and meta121.honoredDeadReturn then
        meta121.honoredDeadReturn = nil
        achievementSubView = "meta121"
    elseif achievementSubView == "meta121" and meta121.childIndex then
        meta121.childIndex = nil
    else
        achievementSubView = "home"
        achievementHomeSection = achievementReturnSection
    end
    RefreshAchievementsView()
end)

function lv.GetMainView()
    return currentMainView
end

LVWindow:HookScript("OnShow", function()
    if lv.SetMainView then
        lv.SetMainView(currentMainView)
    end
end)

dashboardTab:SetScript("OnClick", function()
    lv.SetMainView("dashboard")
end)

profitTab:SetScript("OnClick", function()
    lv.SetMainView("profit")
end)

achievementsBtn:SetScript("OnClick", function()
    lv.SetMainView("achievements")
end)

instancesTab:SetScript("OnClick", function()
    lv.SetMainView("instances")
end)

optionsTab:SetScript("OnClick", function()
    lv.SetMainView("options")
end)

factionsTab:SetScript("OnClick", function()
    lv.SetMainView("factions")
end)

local achievementEventFrame = CreateFrame("Frame")
achievementEventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
achievementEventFrame:RegisterEvent("CRITERIA_UPDATE")
achievementEventFrame:RegisterEvent("ACHIEVEMENT_EARNED")
achievementEventFrame:RegisterEvent("GET_ITEM_INFO_RECEIVED")
achievementEventFrame:RegisterEvent("ITEM_DATA_LOAD_RESULT")
-- A reward item a card was waiting on has loaded: redraw so its name shows.
function lv.OnAchievementRewardItemLoaded(itemID)
    local pending = lv.pendingAchievementRewardItems
    if not (pending and itemID and pending[itemID]) then return end
    pending[itemID] = nil
    local name = C_Item and C_Item.GetItemNameByID and C_Item.GetItemNameByID(itemID)
    if name and name ~= "" and AchievementView:IsShown() then
        RefreshAchievementsView()
    end
end
achievementEventFrame:SetScript("OnEvent", function(_, event, itemID)
    if event == "GET_ITEM_INFO_RECEIVED" or event == "ITEM_DATA_LOAD_RESULT" then
        lv.OnAchievementRewardItemLoaded(itemID)
        return
    elseif not lv.IsForever then
        lv.RecordUsedTelescopes()
    end
    if AchievementView:IsShown() then
        RefreshAchievementsView()
    end
end)

end





