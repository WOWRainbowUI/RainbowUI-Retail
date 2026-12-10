if not DBM:IsForever() then return end

local mod	= DBM:NewMod("JarienandSothos", "DBM-Party-Vanilla", 16)

mod:SetRevision("20261209032138")
mod:EnableGenericTrash()
mod:SetEncounterID(3760)
mod:SetCreatureID(16101, 16102)
mod:SetBossHPInfoToHighest()
mod:SetZone(329)

mod:RegisterCombat("combat")
