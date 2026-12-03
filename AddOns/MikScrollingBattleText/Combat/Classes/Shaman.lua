local engine = MikSBT.CombatEngine
local windfuryWeapon = {
    iconSpell = 8232,
    procSpell = 439440,
    triggerSpell = 17364, -- Stormstrike
    groupDelay = 1,
    enchants = { [283] = true, [284] = true, [525] = true, [1669] = true },
}

local chainLightning = { maxDirectTargets = 3 }
local searingTotemFirstRank = 3599
local fireTotemSlot = 1
local searingTotem = {
    [searingTotemFirstRank] = 30, [6363] = 35, [6364] = 40,
    [6365] = 45, [10437] = 50, [10438] = 55,
}
local spellFacts = {
    [421] = chainLightning, [930] = chainLightning,
    [2860] = chainLightning, [10605] = chainLightning,
}
local summonTotem = { damages = false, direct = false, ticks = false }
for spell in pairs(searingTotem) do
    spellFacts[spell] = summonTotem
end

local function ActiveSearingTotem()
    if not GetNumTotemSlots or not GetTotemInfo then return nil end
    local slots = GetNumTotemSlots()
    if not engine.Number(slots, 1) then return nil end
    local fireSlotRestricted
    for slot = 1, slots do
        local active, name, _, _, icon, _, spell = GetTotemInfo(slot)
        if slot == fireTotemSlot then
            fireSlotRestricted = not engine.Public(active)
                or (engine.Bool(active) and active and not engine.Public(spell))
        end
        if engine.Bool(active) and active and engine.Public(spell) then
            if engine.Number(spell, 1) and searingTotem[spell] then return spell end
            if spell == nil or spell == 0 then
                if engine.Text(name) and name == engine.SpellName(searingTotemFirstRank) then
                    return searingTotemFirstRank
                end
                -- A ranked summon can report a different name from its cast.
                if (engine.Number(icon, 1) or engine.Text(icon))
                    and icon == engine.SpellIcon(searingTotemFirstRank) then
                    return searingTotemFirstRank
                end
            end
        end
    end
    return nil, fireSlotRestricted
end

engine.classRules.SHAMAN = {
    spellFacts = spellFacts,
    summonDamageIcon = {
        school = 4, slot = fireTotemSlot,
        activeSpell = ActiveSearingTotem, castDurations = searingTotem,
    },
    windfuryWeapon = windfuryWeapon,
    spellReach = {
        [windfuryWeapon.triggerSpell] = "melee",
    },
}

-- Shared signal and display code uses the same class-owned spell data.
engine.WindfuryWeapon = windfuryWeapon
