-- Direct Paladin healing and Light's Vigil on the Forever client.
local ns = MikSBT.CombatEngine
local EARLY_LINE, LATE_LINE = 0.1, 0.12

-- Forever uses a dual-purpose cast and separate heal effects for Holy Shock.
-- Light's Vigil applies a mark. Its healing starts only when Shock spends it.
local SHOCK = {
	[1311606] = 1311606, [1311605] = 1311606,
	[20473] = 20473, [25914] = 20473,
	[20929] = 20929, [25913] = 20929,
	[20930] = 20930, [25903] = 20930,
}
local DIRECT_HEALS = {}
for _, spell in ipairs({
	19750, 19939, 19940, 19941, 19942, 19943,
	1313342, 1313343, 1313344, 1313345, 1313346, -- Flash of Light
	635, 639, 647, 1026, 1042, 3472, 10328, 10329, 25292,
	1313348, 1313349, 1313350, 1313351, 1313352, -- Holy Light
	633, 2800, 10310, -- Lay on Hands
}) do
	DIRECT_HEALS[spell] = true
end
local VIGIL = {
	[1310911] = 1310911, [1310912] = 1310911,
	[1311590] = 1311590, [1311591] = 1311590,
	[1311595] = 1311595, [1311596] = 1311595,
}
local DIRECT_HEAL_WINDOW, EARLY_HEAL, TARGET_HEAL_WINDOW, VIGIL_DURATION = 0.5, 0.05, 0.12, 30
local paladinSent, directHeal, vigil = {}, nil, nil
local healFrames = {}

local function PaladinHealRank(spell)
	return SHOCK[spell] or VIGIL[spell] or (DIRECT_HEALS[spell] and spell)
end

function ns.PaladinHealTrace(stage, spell, detail)
	if ns.paladinHealDebug then
		print(("MSBT heal %.3f %s %s %s"):format(GetTime(), stage, spell or "-", detail or ""))
	end
end

local function Forever()
	local client = MikSBT.Compatibility and MikSBT.Compatibility.Client
	return client and client.isForever
end

function ns.CanTrackPaladinHeals()
	if not Forever() or type(UnitClass) ~= "function" then return false end
	local _, class, id = UnitClass("player")
	return (ns.Number(id) and id == 2) or (ns.Text(class) and class == "PALADIN")
end

local function UnitTest(test, ...)
	if type(test) ~= "function" then return end
	local value = test(...)
	if ns.Bool(value) then return value end
end

local function UnitIdentity(unit)
	if type(UnitGUID) ~= "function" then return end
	local guid = UnitGUID(unit)
	if ns.Text(guid) then return guid end
end

-- Use a GUID where the client exposes it. Stable group tokens still work
-- when names/GUIDs are hidden and the client can identify equivalent units.
function ns.PaladinHealRecipient(unit)
	if unit ~= "player" and not UnitTest(UnitExists, unit) then return end
	if UnitTest(UnitCanAssist, "player", unit) == false then return end
	local groupToken, subgroup
	local raid = UnitTest(IsInRaid)
	if raid then
		local index = tonumber(unit:match("^raid(%d+)$"))
			or (type(UnitInRaid) == "function" and UnitInRaid(unit))
		if ns.Number(index, 1, 40) then
			groupToken = "raid" .. index
			if type(GetRaidRosterInfo) == "function" then
				local _, _, group = GetRaidRosterInfo(index)
				if ns.Number(group, 1, 8) then subgroup = group end
			end
		end
	else
		for i = 1, 4 do
			local member = "party" .. i
			if unit == member or UnitTest(UnitIsUnit, unit, member) then
				groupToken, subgroup = member, "party"
				break
			end
		end
	end
	if unit == "player" or UnitTest(UnitIsUnit, unit, "player") then
		return "player", subgroup or (not raid and "party" or nil)
	end
	if unit == "pet" or UnitTest(UnitIsUnit, unit, "pet") then return "pet" end
	if groupToken then return UnitIdentity(groupToken) or groupToken, subgroup end
	return UnitIdentity(unit) or (unit == "target" and ns.TargetKey()), subgroup
end

local function PaladinRecipient(target)
	local key, subgroup
	if ns.Text(target) then
		if UnitTest(UnitExists, "target") and UnitTest(UnitCanAssist, "player", "target") == false
			and (ns.IsHealCastRecipient(target, "target") or target == UnitIdentity("target")) then return end
		local tokens = { "player", "pet", "target", "mouseover", "focus" }
		local raid = UnitTest(IsInRaid)
		local count = raid and GetNumGroupMembers and GetNumGroupMembers() or 4
		if ns.Number(count, 0, 40) then
			for i = 1, count do tokens[#tokens + 1] = (raid and "raid" or "party") .. i end
		end
		for _, token in ipairs(tokens) do
			local helpful = UnitTest(UnitCanAssist, "player", token)
			if (helpful or token == "player" or (helpful == nil and token:match("^%a+%d+$")))
				and (ns.IsHealCastRecipient(target, token) or target == UnitIdentity(token)) then
				local candidate, party = ns.PaladinHealRecipient(token)
				if key and candidate and key ~= candidate then return end
				if candidate then key, subgroup = candidate, party end
			end
		end
		return key, subgroup
	end
	if UnitTest(UnitCanAssist, "player", "target") then
		return ns.PaladinHealRecipient("target")
	end
	if UnitTest(UnitCanAssist, "player", "mouseover") then
		return ns.PaladinHealRecipient("mouseover")
	end
	if UnitTest(UnitExists, "target") == false then
		return ns.PaladinHealRecipient("player")
	end
end

function ns.NotePaladinHealSent(target, guid, spell, now)
	local rank = PaladinHealRank(spell)
	if rank ~= spell or not ns.CanTrackPaladinHeals() then return false end
	local key, party = PaladinRecipient(target)
	paladinSent[rank] = { key = key, party = party, guid = ns.Text(guid) and guid or nil,
		explicitRecipient = ns.Text(target), at = now }
	ns.PaladinHealTrace("sent", spell, key and "resolved" or "unresolved")
	return true
end

function ns.NotePaladinHealCast(spell, guid, now)
	local rank = PaladinHealRank(spell)
	if not rank or not ns.CanTrackPaladinHeals() then
		if ns.paladinHealDebug and ns.CanTrackPaladinHeals() then
			ns.PaladinHealTrace("other-cast", spell)
		end
		return false
	end

	local sent = paladinSent[rank]
	if sent and (now - sent.at > (SHOCK[spell] and DIRECT_HEAL_WINDOW or 6)
		or (spell == rank and ns.Text(guid) and sent.guid and sent.guid ~= guid)) then
		sent = nil
	end
	if VIGIL[spell] and spell ~= rank then
		ns.PaladinHealTrace("vigil-effect", spell)
		return true
	end
	if SHOCK[spell] and directHeal and directHeal.spell == rank
		and (sent and sent == directHeal.sent or not sent and now - directHeal.at <= EARLY_HEAL) then
		if spell ~= rank then directHeal.effectAt = now end
		ns.PaladinHealTrace("paired-cast", spell)
		return true
	end

	local key, party
	if sent then
		key, party = sent.key, sent.party
	else
		key, party = PaladinRecipient()
		-- An explicit heal effect can land on you with an enemy selected.
		if not key and SHOCK[spell] and spell ~= rank then
			key, party = ns.PaladinHealRecipient("player")
		end
	end
	ns.PaladinHealTrace("cast", spell, key and "resolved" or "unresolved")
	-- Let the usual path try to place ordinary direct heals when the
	-- cast supplied no readable recipient.
	if not key then
		if sent and sent.explicitRecipient then
			if not VIGIL[spell] then directHeal = nil end
			return true
		end
		return not DIRECT_HEALS[spell]
	end
	if VIGIL[spell] then
		vigil = { key = key, spell = rank, at = now }
	else
		directHeal = { key = key, party = party, spell = rank, at = now, sent = sent,
			effectAt = spell ~= rank and now or nil }
		if SHOCK[spell] and vigil and vigil.key == key and now - vigil.at <= VIGIL_DURATION then
			directHeal.vigil, directHeal.vigilHeals = vigil.spell, {}
			vigil = nil
		end
	end
	return true
end

local function NearDirectHeal(entry, at)
	return entry and at - entry.at >= -EARLY_HEAL and at - entry.at <= DIRECT_HEAL_WINDOW
end

function ns.PaladinHealPending(at)
	if NearDirectHeal(directHeal, at) then return true end
	for rank, sent in pairs(paladinSent) do
		if (SHOCK[rank] or DIRECT_HEALS[rank]) and NearDirectHeal(sent, at) then return true end
	end
end

local function MatchPaladinHeal(key, party, at, confirmed, noLogAPI, targetReport)
	if not NearDirectHeal(directHeal, at) then return end
	if key == directHeal.key and not directHeal.used then
		-- An actual heal report on the selected recipient can arrive without
		-- a usable coloured line. Keep that fallback close to the matching
		-- cast (or the explicit heal effect when the server reports it).
		if confirmed or noLogAPI then
			directHeal.used = true
			return directHeal.spell
		end
		if targetReport and math.abs(at - (directHeal.effectAt or directHeal.at))
			<= TARGET_HEAL_WINDOW then
			return nil, directHeal
		end
	-- Forever can report paladin healing as school 1. A direct heal line,
	-- a spent Vigil mark, and its subgroup identify these extra reports.
	elseif confirmed and directHeal.vigil and not directHeal.vigilHeals[key]
		and (key == directHeal.key or (party and party == directHeal.party)) then
		directHeal.vigilHeals[key] = true
		return directHeal.vigil
	end
end

function ns.ResetPaladinHealing()
    paladinSent, directHeal, vigil = {}, nil, nil
    healFrames = {}
    ns.reader.paladinHeals = nil
end

function ns.RekeyPaladinHealing(old, new)
	for _, sent in pairs(paladinSent) do
		if sent.key == old then sent.key = new end
	end
	if directHeal and directHeal.key == old then directHeal.key = new end
	if vigil and vigil.key == old then vigil.key = new end
end

function ns.ForgetPaladinHealing(key)
	for rank, sent in pairs(paladinSent) do
		if sent.key == key then paladinSent[rank] = nil end
	end
	if directHeal and directHeal.key == key then directHeal = nil end
	if vigil and vigil.key == key then vigil = nil end
end

local function HasCloserHealFrame(frame, recipient, lineAt, distance)
    if not recipient then return false end
    for other in pairs(healFrames) do
        if other.epoch == frame.epoch and other.recipients[recipient] then
            local gap = lineAt - other.at
            if gap >= -EARLY_LINE and gap <= LATE_LINE and math.abs(gap) < distance then
                return true
            end
        end
    end
    return false
end

local function FindPaladinHealLine(frame, kind, recipient)
    local best, distance
    for _, line in ipairs(ns.reader.logLines or {}) do
        local gap = line.at - frame.at
        if line.source == "mine" and line.kind == kind and not line.claimed and not line.hit
            and gap >= -EARLY_LINE and gap <= LATE_LINE
            and (not distance or math.abs(gap) < distance)
            and not HasCloserHealFrame(frame, recipient, line.at, math.abs(gap)) then
            best, distance = line, math.abs(gap)
        end
    end
    return best
end

local function PresentPaladinHeal(live, heal, at, spell, line, fallback)
    local record = heal.record
    local self = heal.recipient == "player"
    if self or heal.recipient == "pet" then
        record.selfHeal, record.pet = self, not self
        record.spell = spell
        record.name, record.icon = ns.SpellName(spell), ns.SpellIcon(spell)
        live:In(record)
    end
    local outgoing = { event = "heal", amount = record.amount, school = record.school,
        crit = record.crit, tick = false, result = { who = "you", spell = spell, tick = false },
        paladinHealFallback = fallback or nil }
    if line then line.claimed, line.hit = true, { at = at, record = outgoing } end
    local emit = live.PaladinHealOut or live.Out
    emit(live, outgoing)
    ns.PaladinHealTrace(fallback and "matched-target" or "matched", spell, heal.unit)
end

local function DeferTargetFallback(frame, heal, cast)
    if cast.targetFallback then
        cast.ambiguousFallback = true
        return false
    end
    cast.targetFallback = true
    local deadline = cast.at + DIRECT_HEAL_WINDOW + LATE_LINE
    ns.Timer.After(math.max(0, deadline - GetTime()), function()
        -- Let confirmations at the end of the cast window flush first.
        ns.Timer.After(0, function()
            local live = ns.liveRouter
            if not live or frame.epoch ~= ns.reader.epoch then return end
            if directHeal == cast and not cast.used and not cast.ambiguousFallback then
                cast.used = true
                PresentPaladinHeal(live, heal, frame.at, cast.spell, nil, true)
            else
                heal.waited = true
                heal.onUnmatched(live, heal, frame.at)
            end
        end)
    end)
    return true
end

local function FlushPaladinHeals(frame, waited)
    healFrames[frame] = nil
    local live = ns.liveRouter
    if not live or frame.epoch ~= ns.reader.epoch then return end
    local logAvailable = ns.EventAvailable("COMBAT_LOG_MESSAGE")
    for _, heal in ipairs(frame.reports) do
        local line = waited and FindPaladinHealLine(frame, "heal", heal.recipient)
        local spell, fallbackCast
        if waited then
            local targetReport = heal.units.target and not FindPaladinHealLine(frame, "hot")
            spell, fallbackCast = MatchPaladinHeal(heal.recipient, heal.party,
                frame.at, line ~= nil, not logAvailable, targetReport)
        end
        if spell then
            PresentPaladinHeal(live, heal, frame.at, spell, line)
        elseif not fallbackCast or not DeferTargetFallback(frame, heal, fallbackCast) then
            if waited then
                ns.PaladinHealTrace(line and "unmatched" or "no-direct-line", nil, heal.unit)
            end
            heal.waited = waited
            heal.onUnmatched(live, heal, frame.at)
        end
    end
end

function ns.QueuePaladinHeal(unit, record, now, onUnmatched, key, priority)
    if not ns.CanTrackPaladinHeals() then return false end
    if ns.paladinHealDebug then
        local amount = ns.Number(record.amount) and tostring(record.amount) or "restricted"
        local school = ns.Number(record.school) and tostring(record.school) or "unavailable"
        ns.PaladinHealTrace("unit-heal", nil, ("%s amount=%s school=%s"):format(unit, amount, school))
    end
    local recipient, party = ns.PaladinHealRecipient(unit)
    if not recipient then return false end
    local frame = ns.reader.paladinHeals
    if not frame or frame.at ~= now then
        frame = { at = now, epoch = ns.reader.epoch, reports = {}, recipients = {} }
        ns.reader.paladinHeals = frame
        healFrames[frame] = true
        ns.Timer.After(0, function()
            if ns.reader.paladinHeals == frame then ns.reader.paladinHeals = nil end
            if ns.PaladinHealPending(frame.at) then
                ns.Timer.After(LATE_LINE, function() FlushPaladinHeals(frame, true) end)
            else
                FlushPaladinHeals(frame, false)
            end
        end)
    end

    local reports = frame.recipients[recipient]
    if not reports then
        reports = {}
        frame.recipients[recipient] = reports
    end
    priority = priority or ((unit == "player" or unit == "pet") and 3
        or unit == "target" and 2 or 0)
    if recipient == "pet" then key = nil end
    -- UNIT_COMBAT can report one heal under several aliases in the same
    -- frame. Pair by occurrence per alias so two real heals still count.
    for _, heal in ipairs(reports) do
        local first = heal.record
        local comparable = ns.Number(first.amount) and ns.Number(record.amount)
        if not heal.units[unit] and first.crit == record.crit
            and (not comparable or first.amount == record.amount) then
            heal.units[unit] = true
            if priority > heal.priority then
                heal.unit, heal.key, heal.priority, heal.record = unit, key, priority, record
                heal.onUnmatched = onUnmatched
            end
            return true
        end
    end
    local heal = { recipient = recipient, party = party, unit = unit, key = key,
        priority = priority, record = record, units = { [unit] = true }, onUnmatched = onUnmatched }
    reports[#reports + 1] = heal
    frame.reports[#frame.reports + 1] = heal
    return true
end
