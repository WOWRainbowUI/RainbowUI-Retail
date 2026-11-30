-- World of Warcraft: Retail and Forever run on more restrictive interface than classsic
-- versions. Two things change what Spy can do:
--
-- 1. The combat log is closed to addons. COMBAT_LOG_EVENT_UNFILTERED has no payload
--    and nothing reads it, so Spy:CombatLogEvent is gone. What information Spy gets now 
--    comes from unit tokens (nameplates, target, focus and mouseover) scanned when
--    they appear and again every second while they stay (which keeps an enemy "active",
--    like actions in the combat log used to), their spell casts (UNIT_SPELLCAST_SUCCEEDED:
--    stealth alerts, level guesses from abilities), and PARTY_KILL / the death recap
--    for the win and loss counts.
--
-- 2. Values can be secret. The client hands addon code opaque values it may display
--    but not compare, concatenate or use as a table key. Everything read from the API
--    goes through Spy:Readable first, which turns a secret into nil.

local AceLocale = LibStub("AceLocale-3.0")
local L = AceLocale:GetLocale("Spy")
local _

local SCAN_INTERVAL = 1           -- seconds between two scans of the visible units
local CAST_DEDUP_WINDOW = 1       -- one cast fires for every token of the caster
local TARGETING_WINDOW = 6        -- seconds before a death that "targeting me" counts
local RECAP_DELAYS = { 0.5, 2 }   -- the death recap is filled in shortly after PLAYER_DEAD

Spy.NamePlateUnits = {}
Spy.TargetingMe = {}
Spy.RecentCasts = {}
Spy.ForeverStats = { scans = 0, casts = 0, stealth = 0, kills = 0, deaths = 0 }

-- Secret values ---------------------------------------------------------------

function Spy:IsSecret(value)
	return issecretvalue ~= nil and issecretvalue(value) == true
end

-- The value itself, or nil when the client keeps it secret.
function Spy:Readable(value)
	if value == nil or Spy:IsSecret(value) then
		return nil
	end
	return value
end