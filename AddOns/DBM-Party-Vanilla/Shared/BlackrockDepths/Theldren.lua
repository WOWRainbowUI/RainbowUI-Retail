if not DBM:IsForever() then return end

local mod	= DBM:NewMod("Theldren", "DBM-Party-Vanilla", 2)

mod:SetRevision("20261209032138")
mod:EnableGenericTrash()
mod:SetEncounterID(3758)
mod:SetCreatureID(16059)
mod:SetZone(230)

mod:RegisterCombat("combat")
