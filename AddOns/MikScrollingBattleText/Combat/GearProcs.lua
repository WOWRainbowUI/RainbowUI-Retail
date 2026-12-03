local ns = MikSBT.CombatEngine
local bloodmail = {
    items = { 14611, 14612, 14614, 14615, 14616 },
    requiredPieces = 3,
    iconSpell = 772, -- Generic bleed artwork from Rend.
}

local GearProcs = {
    bySpell = {
        [21919] = { item = 17705, name = "Thrash Blade" },
        [15494] = { item = 11684, name = "Ironfoe" },
        [15601] = { item = 11815, name = "Hand of Justice" },
    },
}

local function IsEquippedItem(item)
    local client = MikSBT.Compatibility and MikSBT.Compatibility.Client
    if not (client and client.isForever and C_Item and C_Item.IsEquippedItem) then return false end
    local equipped = C_Item.IsEquippedItem(item)
    return ns.Bool(equipped) and equipped
end

function GearProcs.IsEquipped(rule)
    return IsEquippedItem(rule.item)
end

function GearProcs.PeriodicIcon(school)
    if school ~= ns.SCHOOL_PHYSICAL then return nil end
    local pieces = 0
    for _, item in ipairs(bloodmail.items) do
        if IsEquippedItem(item) then
            pieces = pieces + 1
            if pieces == bloodmail.requiredPieces then
                return ns.SpellIcon(bloodmail.iconSpell)
            end
        end
    end
end

function GearProcs.Name(rule)
    local name = C_Item and C_Item.GetItemNameByID and C_Item.GetItemNameByID(rule.item)
    return ns.Text(name) and name or rule.name
end

ns.GearProcs = GearProcs
