local lib, oldMinor = LibStub:NewLibrary("LibAppropriateItems-1.0", 4)
if not lib then return end

local playerclass, playerclassid = UnitClassBase("player")
local valid_classes

--- Can a given class equip this at all?
-- @param item Any valid argument for GetItemInfoInstant
-- @param[opt] class The class that can equip the item, as classFile or classID returns from UnitClass, defaults to the current player
-- @return Whether the item can be equipped
function lib:CanEquip(item, class)
    return lib:IsAppropriate(item, class) ~= nil
end

--- Is the item "appropriate", per transmog rules -- i.e. is it equipable and of the primary armor-type
-- @param item Any valid argument for GetItemInfoInstant
-- @param[opt] class The class that can equip the item, as classFile or classID returns from UnitClass, defaults to the current player
-- @return Whether the item is appropriate
function lib:IsAppropriate(item, class)
    -- TODO: class-restricted items, offhand-restricted items?
    class = class or playerclass
    local slot, _, itemclass, itemsubclass = select(4, C_Item.GetItemInfoInstant(item))
    if slot == 'INVTYPE_CLOAK' then
        -- Cloaks are cloth, technically. But everyone can wear them.
        return true
    end
    if type(class) == "number" then
        local info = C_CreatureInfo.GetClassInfo(class)
        class = info and info.classFile
    end
    if not (class and valid_classes[class] and itemclass and itemsubclass) then
        return
    end
    if valid_classes[class][itemclass] and valid_classes[class][itemclass][itemsubclass] ~= nil then
        return valid_classes[class][itemclass][itemsubclass]
    end
    if valid_classes.ALL[itemclass] and valid_classes.ALL[itemclass][itemsubclass] ~= nil then
        return valid_classes.ALL[itemclass][itemsubclass]
    end
end

local proficiency_spells, armor_rank, unlock_levels

local function KnownProficiencies()
    if lib.known then return lib.known end
    local known, any = {}, false
    for itemclass, subclasses in pairs(proficiency_spells) do
        known[itemclass] = {}
        for subclass, spells in pairs(subclasses) do
            known[itemclass][subclass] = false
            for _, spellID in ipairs(spells) do
                if IsPlayerSpell(spellID) then
                    known[itemclass][subclass] = true
                    any = true
                end
            end
        end
    end
    -- Nothing known means the spells aren't loaded yet; don't cache that
    if not any then return end
    local knownarmor = known[Enum.ItemClass.Armor] or {}
    local classarmor = valid_classes[playerclass] and valid_classes[playerclass][Enum.ItemClass.Armor] or {}
    for subclass, rank in pairs(armor_rank) do
        if knownarmor[subclass] and classarmor[subclass] ~= nil and rank > (armor_rank[known.bestarmor] or 0) then
            known.bestarmor = subclass
        end
    end
    lib.known = known
    return known
end

--- Is the item appropriate for the player's character as it is now?
-- Like IsAppropriate, but it knows that classic characters must learn their
-- weapon and armor types. Until a class learns its main armor type, the best
-- armor type the player knows is the appropriate one.
-- @param item Any valid argument for GetItemInfoInstant
-- @return Whether the item is appropriate, with the same three values as IsAppropriate
-- @return If the player can't wear the item's armor type yet, the level their class usually learns it (or nil)
function lib:IsAppropriateForPlayer(item)
    local appropriate = lib:IsAppropriate(item)
    local slot, _, itemclass, itemsubclass = select(4, C_Item.GetItemInfoInstant(item))
    if slot == 'INVTYPE_CLOAK' then
        return appropriate
    end
    local known = KnownProficiencies()
    local isknown = known and known[itemclass] and known[itemclass][itemsubclass]
    if isknown == nil then
        return appropriate
    end
    if not isknown then
        if appropriate == nil or itemclass ~= Enum.ItemClass.Armor then return end
        return nil, unlock_levels[playerclass] and unlock_levels[playerclass][itemsubclass]
    end
    if itemclass == Enum.ItemClass.Armor and armor_rank[itemsubclass] and known.bestarmor then
        return itemsubclass == known.bestarmor
    end
    -- The class data is from retail, so trust what the player has learned over it
    return appropriate ~= false
end

lib.frame = lib.frame or CreateFrame("Frame")
lib.frame:UnregisterAllEvents()
lib.frame:RegisterEvent("SPELLS_CHANGED")
lib.frame:SetScript("OnEvent", function()
    lib.known = nil
end)
lib.known = nil

-- Data

proficiency_spells = {}
-- Legion lets every class wear its armor types from level 1
if LE_EXPANSION_LEVEL_CURRENT < LE_EXPANSION_LEGION then
    proficiency_spells[Enum.ItemClass.Armor] = {
        [Enum.ItemArmorSubclass.Cloth] = {9078},
        [Enum.ItemArmorSubclass.Leather] = {9077},
        [Enum.ItemArmorSubclass.Mail] = {8737, 119811}, -- the second is plate classes in Pandaria
        [Enum.ItemArmorSubclass.Plate] = {750},
        [Enum.ItemArmorSubclass.Shield] = {9116},
    }
end
-- Cataclysm lets every class use its weapon types without training
local weapon_spells = LE_EXPANSION_LEVEL_CURRENT < LE_EXPANSION_CATACLYSM and {
    Axe1H = 196,
    Axe2H = 197,
    Bows = 264,
    Guns = 266,
    Mace1H = 198,
    Mace2H = 199,
    Polearm = 200,
    Sword1H = 201,
    Sword2H = 202,
    Staff = 227,
    Unarmed = 15590, -- Fist Weapons
    Dagger = 1180,
    Thrown = 2567,
    Crossbow = 5011,
    Wand = 5009,
}
if weapon_spells then
    proficiency_spells[Enum.ItemClass.Weapon] = {}
    for name, spellID in pairs(weapon_spells) do
        local subclass = Enum.ItemWeaponSubclass[name]
        if subclass then
            proficiency_spells[Enum.ItemClass.Weapon][subclass] = {spellID}
        end
    end
end

armor_rank = {
    [Enum.ItemArmorSubclass.Cloth] = 1,
    [Enum.ItemArmorSubclass.Leather] = 2,
    [Enum.ItemArmorSubclass.Mail] = 3,
    [Enum.ItemArmorSubclass.Plate] = 4,
}

-- Before Legion these classes trained their main armor type at 40
unlock_levels = {
    WARRIOR = {[Enum.ItemArmorSubclass.Plate] = 40},
    PALADIN = {[Enum.ItemArmorSubclass.Plate] = 40},
    HUNTER = {[Enum.ItemArmorSubclass.Mail] = 40},
    SHAMAN = {[Enum.ItemArmorSubclass.Mail] = 40},
}

-- This is a three-value system:
--  true: can equip and is appropriate
--  false: can equip but isn't appropriate
--  nil: can't equip
valid_classes = {
    ALL = {
        [Enum.ItemClass.Weapon] = {
            [Enum.ItemWeaponSubclass.Generic] = true,
            [Enum.ItemWeaponSubclass.Fishingpole] = true,
        },
        [Enum.ItemClass.Armor] = {
            [Enum.ItemArmorSubclass.Generic] = true, -- includes things like trinkets and rings
            [Enum.ItemArmorSubclass.Cosmetic] = true,
        },
    },
    DEATHKNIGHT = {
        [Enum.ItemClass.Weapon] = {
            [Enum.ItemWeaponSubclass.Axe1H] = true,
            [Enum.ItemWeaponSubclass.Mace1H] = true,
            [Enum.ItemWeaponSubclass.Sword1H] = true,
            [Enum.ItemWeaponSubclass.Axe2H] = true,
            [Enum.ItemWeaponSubclass.Mace2H] = true,
            [Enum.ItemWeaponSubclass.Sword2H] = true,
            [Enum.ItemWeaponSubclass.Polearm] = true,
            -- [Enum.ItemWeaponSubclass.Warglaive] = true,
        },
        [Enum.ItemClass.Armor] = {
            [Enum.ItemArmorSubclass.Plate] = true,
            [Enum.ItemArmorSubclass.Mail] = false,
            [Enum.ItemArmorSubclass.Leather] = false,
            [Enum.ItemArmorSubclass.Cloth] = false,
        },
    },
    WARRIOR = {
        [Enum.ItemClass.Weapon] = {
            [Enum.ItemWeaponSubclass.Dagger] = true,
            [Enum.ItemWeaponSubclass.Unarmed] = true,
            [Enum.ItemWeaponSubclass.Axe1H] = true,
            [Enum.ItemWeaponSubclass.Mace1H] = true,
            [Enum.ItemWeaponSubclass.Sword1H] = true,
            [Enum.ItemWeaponSubclass.Axe2H] = true,
            [Enum.ItemWeaponSubclass.Mace2H] = true,
            [Enum.ItemWeaponSubclass.Sword2H] = true,
            [Enum.ItemWeaponSubclass.Polearm] = true,
            [Enum.ItemWeaponSubclass.Staff] = true,
            -- [Enum.ItemWeaponSubclass.Warglaive] = true,
            [Enum.ItemWeaponSubclass.Bows] = true,
            [Enum.ItemWeaponSubclass.Crossbow] = true,
            [Enum.ItemWeaponSubclass.Guns] = true,
        },
        [Enum.ItemClass.Armor] = {
            [Enum.ItemArmorSubclass.Shield] = true,
            [Enum.ItemArmorSubclass.Plate] = true,
            [Enum.ItemArmorSubclass.Mail] = false,
            [Enum.ItemArmorSubclass.Leather] = false,
            [Enum.ItemArmorSubclass.Cloth] = false,
        },
    },
    PALADIN = {
        [Enum.ItemClass.Weapon] = {
            [Enum.ItemWeaponSubclass.Axe1H] = true,
            [Enum.ItemWeaponSubclass.Mace1H] = true,
            [Enum.ItemWeaponSubclass.Sword1H] = true,
            [Enum.ItemWeaponSubclass.Axe2H] = true,
            [Enum.ItemWeaponSubclass.Mace2H] = true,
            [Enum.ItemWeaponSubclass.Sword2H] = true,
            [Enum.ItemWeaponSubclass.Polearm] = true,
        },
        [Enum.ItemClass.Armor] = {
            [Enum.ItemArmorSubclass.Shield] = true,
            [Enum.ItemArmorSubclass.Plate] = true,
            [Enum.ItemArmorSubclass.Mail] = false,
            [Enum.ItemArmorSubclass.Leather] = false,
            [Enum.ItemArmorSubclass.Cloth] = false,
        },
    },
    HUNTER = {
        [Enum.ItemClass.Weapon] = {
            [Enum.ItemWeaponSubclass.Bows] = true,
            [Enum.ItemWeaponSubclass.Crossbow] = true,
            [Enum.ItemWeaponSubclass.Guns] = true,
            [Enum.ItemWeaponSubclass.Dagger] = true,
            [Enum.ItemWeaponSubclass.Unarmed] = true,
            [Enum.ItemWeaponSubclass.Axe1H] = true,
            [Enum.ItemWeaponSubclass.Sword1H] = true,
            [Enum.ItemWeaponSubclass.Axe2H] = true,
            [Enum.ItemWeaponSubclass.Sword2H] = true,
            [Enum.ItemWeaponSubclass.Polearm] = true,
            [Enum.ItemWeaponSubclass.Staff] = true,
        },
        [Enum.ItemClass.Armor] = {
            [Enum.ItemArmorSubclass.Mail] = true,
            [Enum.ItemArmorSubclass.Leather] = false,
            [Enum.ItemArmorSubclass.Cloth] = false,
        },
    },
    SHAMAN = {
        [Enum.ItemClass.Weapon] = {
            [Enum.ItemWeaponSubclass.Dagger] = true,
            [Enum.ItemWeaponSubclass.Unarmed] = true,
            [Enum.ItemWeaponSubclass.Axe1H] = true,
            [Enum.ItemWeaponSubclass.Mace1H] = true,
            [Enum.ItemWeaponSubclass.Staff] = true,
            [Enum.ItemWeaponSubclass.Axe2H] = true,
            [Enum.ItemWeaponSubclass.Mace2H] = true,
        },
        [Enum.ItemClass.Armor] = {
            [Enum.ItemArmorSubclass.Shield] = true,
            [Enum.ItemArmorSubclass.Mail] = true,
            [Enum.ItemArmorSubclass.Leather] = false,
            [Enum.ItemArmorSubclass.Cloth] = false,
        },
    },
    DEMONHUNTER = {
        [Enum.ItemClass.Weapon] = {
            [Enum.ItemWeaponSubclass.Warglaive] = true,
            [Enum.ItemWeaponSubclass.Unarmed] = true,
            [Enum.ItemWeaponSubclass.Axe1H] = true,
            [Enum.ItemWeaponSubclass.Sword1H] = true,
        },
        [Enum.ItemClass.Armor] = {
            [Enum.ItemArmorSubclass.Leather] = true,
            [Enum.ItemArmorSubclass.Cloth] = false,
        },
    },
    ROGUE = {
        [Enum.ItemClass.Weapon] = {
            [Enum.ItemWeaponSubclass.Dagger] = true,
            [Enum.ItemWeaponSubclass.Unarmed] = true,
            [Enum.ItemWeaponSubclass.Axe1H] = true,
            [Enum.ItemWeaponSubclass.Mace1H] = true,
            [Enum.ItemWeaponSubclass.Sword1H] = true,
            [Enum.ItemWeaponSubclass.Bows] = true,
            [Enum.ItemWeaponSubclass.Crossbow] = true,
            [Enum.ItemWeaponSubclass.Guns] = true,
        },
        [Enum.ItemClass.Armor] = {
            [Enum.ItemArmorSubclass.Leather] = true,
            [Enum.ItemArmorSubclass.Cloth] = false,
        },
    },
    MONK = {
        [Enum.ItemClass.Weapon] = {
            [Enum.ItemWeaponSubclass.Unarmed] = true,
            [Enum.ItemWeaponSubclass.Axe1H] = true,
            [Enum.ItemWeaponSubclass.Mace1H] = true,
            [Enum.ItemWeaponSubclass.Sword1H] = true,
            [Enum.ItemWeaponSubclass.Polearm] = true,
            [Enum.ItemWeaponSubclass.Staff] = true,
        },
        [Enum.ItemClass.Armor] = {
            [Enum.ItemArmorSubclass.Leather] = true,
            [Enum.ItemArmorSubclass.Cloth] = false,
        },
    },
    DRUID = {
        [Enum.ItemClass.Weapon] = {
            [Enum.ItemWeaponSubclass.Dagger] = true,
            [Enum.ItemWeaponSubclass.Unarmed] = true,
            [Enum.ItemWeaponSubclass.Mace1H] = true,
            [Enum.ItemWeaponSubclass.Polearm] = true,
            [Enum.ItemWeaponSubclass.Staff] = true,
            [Enum.ItemWeaponSubclass.Mace2H] = true,
            [Enum.ItemWeaponSubclass.Bearclaw] = true,
            [Enum.ItemWeaponSubclass.Catclaw] = true,
        },
        [Enum.ItemClass.Armor] = {
            [Enum.ItemArmorSubclass.Leather] = true,
            [Enum.ItemArmorSubclass.Cloth] = false,
        },
    },
    PRIEST = {
        [Enum.ItemClass.Weapon] = {
            [Enum.ItemWeaponSubclass.Dagger] = true,
            [Enum.ItemWeaponSubclass.Wand] = true,
            [Enum.ItemWeaponSubclass.Staff] = true,
            [Enum.ItemWeaponSubclass.Mace1H] = true,
        },
        [Enum.ItemClass.Armor] = {
            [Enum.ItemArmorSubclass.Cloth] = true,
        },
    },
    MAGE = {
        [Enum.ItemClass.Weapon] = {
            [Enum.ItemWeaponSubclass.Dagger] = true,
            [Enum.ItemWeaponSubclass.Wand] = true,
            [Enum.ItemWeaponSubclass.Staff] = true,
            [Enum.ItemWeaponSubclass.Sword1H] = true,
        },
        [Enum.ItemClass.Armor] = {
            [Enum.ItemArmorSubclass.Cloth] = true,
        },
    },
    WARLOCK = {
        [Enum.ItemClass.Weapon] = {
            [Enum.ItemWeaponSubclass.Dagger] = true,
            [Enum.ItemWeaponSubclass.Wand] = true,
            [Enum.ItemWeaponSubclass.Staff] = true,
            [Enum.ItemWeaponSubclass.Sword1H] = true,
        },
        [Enum.ItemClass.Armor] = {
            [Enum.ItemArmorSubclass.Cloth] = true,
        },
    },
    EVOKER = {
        [Enum.ItemClass.Weapon] = {
            [Enum.ItemWeaponSubclass.Dagger] = true,
            [Enum.ItemWeaponSubclass.Unarmed] = true,
            [Enum.ItemWeaponSubclass.Axe1H] = true,
            [Enum.ItemWeaponSubclass.Mace1H] = true,
            [Enum.ItemWeaponSubclass.Sword1H] = true,
            [Enum.ItemWeaponSubclass.Axe2H] = true,
            [Enum.ItemWeaponSubclass.Mace2H] = true,
            [Enum.ItemWeaponSubclass.Sword2H] = true,
            [Enum.ItemWeaponSubclass.Staff] = true,
        },
        [Enum.ItemClass.Armor] = {
            [Enum.ItemArmorSubclass.Mail] = true,
            [Enum.ItemArmorSubclass.Leather] = false,
            [Enum.ItemArmorSubclass.Cloth] = false,
        },
    },
}
