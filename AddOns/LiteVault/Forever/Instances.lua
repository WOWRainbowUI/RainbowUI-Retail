-- Forever/Instances.lua - fits Retail's Instances tab to WoW Forever. Retail's
-- files record the runs (Modules/InstanceTracker.lua), count them
-- (Modules/InstanceCap.lua) and draw the tab (UI/InstancePanel.lua); all are
-- loaded before this. What differs on Forever:
--   * a dungeon run counts from the moment you enter, not from a boss kill;
--   * walking back in after a death continues the same run;
--   * the limit is 5 entries an hour for each dungeon (hotfix of 20 November
--     2026: "each dungeon a maximum of 5 times per hour"), not 10 in total;
--   * no legacy raids and no Mythic+, Delves or Labyrinths.
local addonName, lv = ...
local L = lv.L
local Tracker, Cap = lv.InstanceTracker, lv.InstanceCap

local HOUR = 3600
local REJOIN = 30 * 60 -- an empty instance is taken to last this long

-- ============================================================
-- HOURLY LIMIT, PER DUNGEON
-- Counted over all characters, because Blizzard has not said whether the limit
-- is per character.
-- ============================================================

-- Dungeon ID -> { name, entry times, oldest first }, without entries over an hour old.
local function GetDungeons()
    LiteVaultDB.instanceCap = LiteVaultDB.instanceCap or {}
    local dungeons = LiteVaultDB.instanceCap.dungeons or {}
    LiteVaultDB.instanceCap.dungeons = dungeons
    for id, dungeon in pairs(dungeons) do
        while dungeon[1] and time() - dungeon[1] >= HOUR do table.remove(dungeon, 1) end
        if not dungeon[1] then dungeons[id] = nil end
    end
    return dungeons
end

-- The dungeon the tab's counter is about: the one you are in, else the one
-- closest to its limit.
function Cap.GetDungeon()
    local dungeons = GetDungeons()
    local run = Tracker.GetCurrentRun()
    if run and run.type == "dungeon" then
        return dungeons[run.instanceID] or { name = run.name }
    end
    local busiest
    for _, dungeon in pairs(dungeons) do
        if not busiest or #dungeon > #busiest or (#dungeon == #busiest and dungeon[#dungeon] > busiest[#busiest]) then
            busiest = dungeon
        end
    end
    return busiest
end

function Cap.GetCurrentCount()
    local dungeon = Cap.GetDungeon()
    return dungeon and #dungeon or 0
end

function Cap.GetTimeUntilSlot()
    local dungeon = Cap.GetDungeon()
    return dungeon and dungeon[1] and math.max(0, HOUR - (time() - dungeon[1])) or 0
end

local function Announce(dungeon, key)
    print("|cff9933ffLiteVault:|r " .. dungeon.name .. ": " .. string.format(L[key], #dungeon))
end

local function CountEntry(run, when)
    local dungeons = GetDungeons()
    local dungeon = dungeons[run.instanceID] or { name = run.name }
    dungeons[run.instanceID] = dungeon
    dungeon[#dungeon + 1] = when
    if #dungeon >= Cap.WARNING_THRESHOLD then Announce(dungeon, "MSG_CAP_WARNING") end
end

-- InstanceCap.lua calls this every second.
local full = {}
function Cap.CheckForOpenedSlot()
    local dungeons = GetDungeons()
    for id, dungeon in pairs(full) do
        if not dungeons[id] or #dungeons[id] < Cap.LOCK_THRESHOLD then
            full[id] = nil
            Announce(dungeons[id] or { name = dungeon.name }, "MSG_CAP_SLOT_OPEN")
        end
    end
    for id, dungeon in pairs(dungeons) do
        if #dungeon >= Cap.LOCK_THRESHOLD then full[id] = { name = dungeon.name } end
    end
end

-- ============================================================
-- RUNS
-- ============================================================

local EnterInstance, ExitInstance, CheckState = Tracker.OnEnterInstance, Tracker.OnExitInstance, Tracker.CheckInstanceState

local function Runs() return LiteVaultDB.instances.runs end

-- Takes the run this character left a moment ago out of the history, so it can
-- go on. A run whose instance was reset is over.
local function TakeUnfinishedRun(instanceID)
    for i = #Runs(), 1, -1 do
        local run = Runs()[i]
        if run.charKey == lv.PLAYER_KEY and run.instanceID == instanceID then
            if run.reset or time() - (run.endTime or 0) > REJOIN then return nil end
            return table.remove(Runs(), i)
        end
    end
end

function Tracker.OnEnterInstance()
    EnterInstance()
    local run = Tracker.currentRun
    run.charName = lv.GetCharacterName(lv.PLAYER_KEY)
    run.enteredAt = run.startTime
    run.capCounted = true -- counted below; Retail's code need not
    local earlier = TakeUnfinishedRun(run.instanceID)
    if earlier then
        run.before = earlier
        run.startTime = run.enteredAt - (earlier.duration or 0) -- time outside is not counted
        run.goldGained = earlier.gold or 0
    elseif run.type == "dungeon" then
        CountEntry(run, run.enteredAt)
    end
end

function Tracker.OnExitInstance()
    local run = Tracker.currentRun
    if run then run.before, run.enteredAt = nil, nil end
    ExitInstance()
end

-- Every creature's ID holds the number of the instance copy it is in. If that
-- changed since the last visit, someone else reset the dungeon: this is a new run.
local function ReadCopy(unit)
    local run = Tracker.currentRun
    if not run or run.copy then return end
    local guid = UnitGUID(unit)
    if issecretvalue and issecretvalue(guid) or type(guid) ~= "string" then return end
    local kind, _, server, instanceID, copy = strsplit("-", guid)
    if kind ~= "Creature" or tonumber(instanceID) ~= run.instanceID then return end
    run.copy = server .. "-" .. copy
    local before = run.before
    run.before = nil
    if before and before.copy and before.copy ~= run.copy then
        before.reset = true
        table.insert(Runs(), before)
        run.startTime = run.enteredAt
        run.goldGained = math.max(0, (run.goldGained or 0) - (before.gold or 0))
        if run.type == "dungeon" then CountEntry(run, run.enteredAt) end
        lv.UpdateInstancePanel()
    end
end

-- A run that was going on at logout: it goes on without the time offline, or
-- ends at the logout when this is another character, or you are no longer inside.
local function ResumeAfterLogout(run)
    local leftAt = run.leftAt
    run.leftAt = nil
    local offline = time() - leftAt
    run.startTime = run.startTime + offline
    if run.enteredAt then run.enteredAt = run.enteredAt + offline end
    if run.charKey == lv.PLAYER_KEY and offline <= REJOIN and Tracker.IsInInstance() then
        run.lastMoneySnapshot = GetMoney()
        return
    end
    Tracker.OnExitInstance()
    for _, saved in ipairs(Runs()) do
        if saved.charKey == run.charKey and saved.startTime == run.startTime then
            saved.startTime, saved.endTime = saved.startTime - offline, leftAt
        end
    end
end

function Tracker.CheckInstanceState()
    if not lv.ResolvePlayerKey() then return end
    local run = Tracker.currentRun
    if run and run.leftAt then ResumeAfterLogout(run) end
    run = Tracker.currentRun
    -- Straight from one instance into another.
    if run and Tracker.IsInInstance() and select(8, GetInstanceInfo()) ~= run.instanceID then Tracker.OnExitInstance() end
    CheckState()
end

local function MarkReset(message)
    if type(message) ~= "string" or issecretvalue and issecretvalue(message) then return end
    local before, after = (INSTANCE_RESET_SUCCESS or ""):match("^(.-)%%s(.*)$")
    if not before then return end
    local name = message:sub(#before + 1, #message - #after)
    if before .. name .. after ~= message then return end
    for _, run in ipairs(Runs()) do
        if run.charKey == lv.PLAYER_KEY and run.name == name then run.reset = true end
    end
end

local events = CreateFrame("Frame")
for _, event in ipairs({ "PLAYER_LOGOUT", "CHAT_MSG_SYSTEM", "PLAYER_TARGET_CHANGED", "UPDATE_MOUSEOVER_UNIT", "NAME_PLATE_UNIT_ADDED" }) do
    pcall(events.RegisterEvent, events, event)
end
events:SetScript("OnEvent", function(_, event, arg1)
    if event == "PLAYER_LOGOUT" then
        -- InstanceTracker.lua saves the current run, before or after this.
        local current = LiteVaultDB.instances and LiteVaultDB.instances.current
        if current then current.leftAt = time() end
        if Tracker.currentRun then Tracker.currentRun.leftAt = time() end
    elseif event == "CHAT_MSG_SYSTEM" then
        MarkReset(arg1)
    elseif event == "NAME_PLATE_UNIT_ADDED" then
        ReadCopy(arg1)
    else
        ReadCopy(event == "PLAYER_TARGET_CHANGED" and "target" or "mouseover")
    end
end)

-- ============================================================
-- THE TAB
-- UI/InstanceModern.lua calls these after its own layout and styling.
-- ============================================================

-- Recent runs take the full width; Retail has its legacy raids beside them.
function lv.LayoutForeverInstances(w, contentWidth)
    w.recentBox:SetWidth(contentWidth)
    w.recentContent:SetWidth(contentWidth - 24)
    for _, row in ipairs(w.recentRows) do row:SetWidth(contentWidth - 24) end
    for i, slot in ipairs(w.capSlots) do
        slot:SetSize(40, 12)
        slot:ClearAllPoints()
        slot:SetPoint("TOPLEFT", 14 + (i - 1) * 44, -32)
    end
end

function lv.StyleForeverInstances(w)
    w.legacyBox:Hide()
    w.segment:Hide()
    for i = Cap.LOCK_THRESHOLD + 1, #w.capSlots do w.capSlots[i]:Hide() end
    local dungeon = Cap.GetDungeon()
    w.capTitle:SetText(lv.ModernLabel(dungeon and (dungeon.name .. " - " .. L["LABEL_HOURLY_LIMIT"]) or L["SECTION_INSTANCE_CAP"]))
end
