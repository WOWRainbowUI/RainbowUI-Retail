-- Forever/Raids.lua - WoW Forever's data for Retail's raid window
-- (RaidLockouts.lua, loaded just before this). Raids, bosses and sizes come from
-- the server, so new raids need no update here. Each lockout keeps its own reset
-- time, because raids need not all reset weekly. Kills are also kept for good in
-- the same records Retail uses.
local addonName, lv = ...
local L = lv.L

local season = lv.ForeverRaidSeason
local MAX_DIFFICULTIES = 4 -- as many as Retail's window draws for each boss

-- ============================================================
-- RAID LIST
-- ============================================================

local function SharesBoss(a, b)
    for _, first in ipairs(a) do
        for _, second in ipairs(b) do
            if first == second then return true end
        end
    end
    return false
end

local function AddRaid(name, bosses, difficulties)
    if #difficulties == 0 then
        difficulties = { { storageKey = "unknown", tag = "", labelKey = "DIFFICULTY_NORMAL" } }
    end
    season.raidOrder[#season.raidOrder + 1] = name
    season.raids[name] = { displayKey = name, bosses = bosses, bossCount = #bosses, difficulties = difficulties }
end

-- Rebuilds the window's raids: the starter list, each replaced by the server's
-- version once known, then any other raid the server has reported.
local function RebuildRaidList()
    wipe(season.raidOrder)
    wipe(season.raids)
    local known = LiteVaultDB.foreverRaids or {}
    local starters = (GetLocale() == "enUS" or GetLocale() == "enGB") and lv.ForeverStarterRaids or {}
    local names, used = {}, {}
    for name in pairs(known) do names[#names + 1] = name end
    table.sort(names)
    local function AddKnown(name, starterBosses)
        local raid, difficulties = known[name], {}
        for i, size in ipairs(raid.sizes) do
            difficulties[i] = {
                storageKey = size.id, difficultyID = size.id, labelKey = size.name,
                tag = #raid.sizes > 1 and tostring(size.players or i) or "",
            }
        end
        used[name] = true
        AddRaid(name, #raid.bosses > 0 and raid.bosses or starterBosses or {}, difficulties)
    end
    for _, starter in ipairs(starters) do
        local match
        for _, name in ipairs(names) do
            if not used[name] and (name == starter.name or SharesBoss(known[name].bosses, starter.bosses)) then match = name break end
        end
        if match then AddKnown(match, starter.bosses) else AddRaid(starter.name, starter.bosses, {}) end
    end
    for _, name in ipairs(names) do
        if not used[name] then AddKnown(name) end
    end
    lv.RefreshRaidTabs()
end

-- Remembers a raid the server reported. Returns true when something was new.
local function LearnRaid(name, difficulty, difficultyName, players, bosses)
    LiteVaultDB.foreverRaids = LiteVaultDB.foreverRaids or {}
    local raid, changed = LiteVaultDB.foreverRaids[name], false
    if not raid then
        raid, changed = { bosses = {}, sizes = {} }, true
        LiteVaultDB.foreverRaids[name] = raid
    end
    if #bosses > 0 and table.concat(bosses, "|") ~= table.concat(raid.bosses, "|") then
        raid.bosses, changed = bosses, true
    end
    for _, size in ipairs(raid.sizes) do
        if size.id == difficulty then return changed end
    end
    if #raid.sizes < MAX_DIFFICULTIES then
        raid.sizes[#raid.sizes + 1] = { id = difficulty, name = difficultyName or "", players = players }
        changed = true
    end
    return changed
end

-- ============================================================
-- READING LOCKOUTS
-- ============================================================

-- Asks the server; UPDATE_INSTANCE_INFO follows, and RaidLockouts.lua then calls
-- lv.ScanRaidInfoPanel.
function lv.ScanRaidLockouts()
    if RequestRaidInfo then RequestRaidInfo() end
end

local lastKill -- the boss just defeated, to date a first kill
local scanPending = false

-- Merges the server's list into the saved one. A raid missing from the list
-- stays until its reset time, so a list that is still loading wipes nothing.
function lv.ScanRaidInfoPanel()
    local db = lv.PLAYER_KEY and LiteVaultDB[lv.PLAYER_KEY]
    if type(db) ~= "table" or not (GetNumSavedInstances and GetSavedInstanceInfo) then return end
    local now, listChanged = GetServerTime(), false
    db.savedRaids = db.savedRaids or {}
    for key, raid in pairs(db.savedRaids) do
        if raid.resetAt <= now then db.savedRaids[key] = nil end
    end
    for i = 1, GetNumSavedInstances() do
        local name, _, reset, difficulty, locked, extended, _, isRaid, players, difficultyName, numBosses = GetSavedInstanceInfo(i)
        if isRaid and name then
            difficulty = difficulty or 0
            local names, bosses = {}, {}
            for bossIndex = 1, GetSavedInstanceEncounterInfo and math.min(numBosses or 0, lv.FOREVER_MAX_BOSSES) or 0 do
                local bossName, _, killed = GetSavedInstanceEncounterInfo(i, bossIndex)
                names[bossIndex] = bossName or L["LABEL_UNKNOWN"]
                bosses[bossIndex] = { name = names[bossIndex], killed = killed and true or false }
            end
            listChanged = LearnRaid(name, difficulty, difficultyName, players, names) or listChanged
            local raid
            if (locked or extended) and (reset or 0) > 0 then
                raid = { name = name, difficultyName = difficultyName, resetAt = now + reset, bosses = bosses }
                for bossIndex, boss in ipairs(bosses) do
                    if boss.killed then
                        local seen = lastKill and lastKill.name == boss.name and lastKill.at or nil
                        lv.RecordSeasonRaidKill(db, "forever", name, difficulty, bossIndex, nil, boss.name, { observedAt = seen })
                    end
                end
            end
            db.savedRaids[name .. "|" .. difficulty] = raid
        end
    end
    if listChanged then RebuildRaidList() end
end

local events = CreateFrame("Frame")
for _, event in ipairs({ "PLAYER_LOGIN", "UPDATE_INSTANCE_INFO", "ENCOUNTER_END", "PLAYER_REGEN_ENABLED" }) do
    pcall(events.RegisterEvent, events, event)
end
events:SetScript("OnEvent", function(_, event, _, encounterName, _, _, success)
    if event == "PLAYER_LOGIN" then
        RebuildRaidList()
    elseif event == "UPDATE_INSTANCE_INFO" then
        scanPending = InCombatLockdown() -- RaidLockouts.lua skips it in combat
    elseif event == "PLAYER_REGEN_ENABLED" then
        if scanPending then
            scanPending = false
            lv.ScanRaidInfoPanel()
            if LiteVaultRaidFrame:IsShown() then lv.UpdateRaidLockoutGrid() end
        end
    elseif success == 1 then
        lastKill = { name = encounterName, at = GetServerTime() }
        C_Timer.After(3, lv.ScanRaidLockouts) -- gives the server time to save the kill
    end
end)

-- ============================================================
-- SHOWING LOCKOUTS
-- ============================================================

-- The window's "Current" row.
function lv.GetCharacterRaidWeeklyBossState(charKey, _, raidKey, difficultyID, bossIndex)
    local data = LiteVaultDB[charKey]
    local raid = type(data) == "table" and data.savedRaids and data.savedRaids[raidKey .. "|" .. difficultyID]
    local boss = raid and raid.resetAt > GetServerTime() and raid.bosses[bossIndex]
    return boss and boss.killed or false
end

-- A character's current lockouts by name, or nil if its raids were never read.
function lv.GetRaidLockouts(charKey)
    local data = LiteVaultDB[charKey]
    if type(data) ~= "table" or not data.savedRaids then return nil end
    local list, now = {}, GetServerTime()
    for _, raid in pairs(data.savedRaids) do
        if raid.resetAt > now then list[#list + 1] = raid end
    end
    table.sort(list, function(a, b)
        if a.name ~= b.name then return a.name < b.name end
        return (a.difficultyName or "") < (b.difficultyName or "")
    end)
    return list
end

local function TimeLeft(raid)
    return SecondsToTime(math.max(60, raid.resetAt - GetServerTime()), true, nil, 2)
end

local function RaidLabel(raid)
    local kills = 0
    for _, boss in ipairs(raid.bosses) do if boss.killed then kills = kills + 1 end end
    local label = raid.name
    if raid.difficultyName and raid.difficultyName ~= "" then label = label .. " (" .. raid.difficultyName .. ")" end
    if #raid.bosses > 0 then label = string.format("%s  %d/%d", label, kills, #raid.bosses) end
    return label
end

-- Not saved, or never read.
local function NoRaidsText(raids)
    return raids and (NO_RAID_INSTANCES_SAVED or NONE) or L["MSG_NO_CHAR_DATA"]
end

-- The line above the raid tabs: the open raid's time left.
function lv.GetForeverRaidStatus(charKey, raidKey)
    local raids, parts = lv.GetRaidLockouts(charKey), {}
    for _, raid in ipairs(raids or {}) do
        if raid.name == raidKey then
            parts[#parts + 1] = string.format("%s - %s: %s", RaidLabel(raid), L["LABEL_TIME_REMAINING"], TimeLeft(raid))
        end
    end
    if #parts > 0 then return table.concat(parts, "     ") end
    if raids and #raids > 0 then return L["STATUS_NOT_KILLED"] end
    return NoRaidsText(raids)
end

-- Lockouts for the tooltip of a card's Raids button.
function lv.AddRaidLockoutLines(charKey)
    local raids = lv.GetRaidLockouts(charKey)
    GameTooltip:AddLine(" ")
    for _, raid in ipairs(raids or {}) do
        GameTooltip:AddDoubleLine(RaidLabel(raid), TimeLeft(raid), 1, 1, 1, 0.7, 0.7, 0.7)
    end
    if not raids or #raids == 0 then GameTooltip:AddLine(NoRaidsText(raids), 0.7, 0.7, 0.7, true) end
    GameTooltip:Show()
end

-- Retail draws four squares under every boss, one for each difficulty. Shows
-- only as many as the raid has, centered.
function lv.LayoutForeverOrbs(indicator, labels, hits, count)
    for i = 1, 4 do
        local shown, x = i <= count, (i - (count + 1) / 2) * 18
        for _, region in ipairs({ indicator.orbs[i], indicator.orbShells[i], hits[i] }) do
            region:ClearAllPoints()
            region:SetPoint("CENTER", indicator, "CENTER", x, 0)
            region:SetShown(shown)
        end
        labels[i]:ClearAllPoints()
        labels[i]:SetPoint("TOP", indicator, "BOTTOM", x, 1)
        labels[i]:SetShown(shown)
    end
end
