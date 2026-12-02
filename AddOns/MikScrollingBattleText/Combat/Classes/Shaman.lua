local engine = MikSBT.CombatEngine
local windfuryWeapon = {
    iconSpell = 8232,
    procSpell = 439440,
    triggerSpell = 17364, -- Stormstrike
    groupDelay = 1,
    enchants = { [283] = true, [284] = true, [525] = true, [1669] = true },
}

local chainLightning = { maxDirectTargets = 3 }
local searingTotem = {
    [3599] = true, [6363] = true, [6364] = true,
    [6365] = true, [10437] = true, [10438] = true,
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
    for slot = 1, slots do
        local active, _, _, _, _, _, spell = GetTotemInfo(slot)
        if engine.Bool(active) and active and engine.Number(spell, 1)
            and searingTotem[spell] then
            return spell
        end
    end
end

engine.classRules.SHAMAN = {
    spellFacts = spellFacts,
    summonDamageIcon = { school = 4, activeSpell = ActiveSearingTotem }, -- Fire
    windfuryWeapon = windfuryWeapon,
    spellReach = {
        [windfuryWeapon.triggerSpell] = "melee",
    },
}

-- Shared signal and display code uses the same class-owned spell data.
engine.WindfuryWeapon = windfuryWeapon
