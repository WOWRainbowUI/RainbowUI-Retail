local addonName, lv = ...

-- Delve and Labyrinth tracking for the Instances window's Delves and
-- Labyrinths tabs. Everything here comes from what the game reports in Delves
-- (researched with /lvdelvedebug):
--   * a Delve or Labyrinth is a scenario instance with difficulty 208;
--   * the tier is the tierText of the scenario's "Delves" header widget;
--   * a Labyrinth is told apart by its instance ID, and between chambers its
--     scenario step is "Choose Your Path" (step 16826), so a chamber is counted
--     each time the step comes back to that hub after a chamber's step;
--   * a Delve is one scenario with several stages (Atal'Aman: numStages 4).
--     The game does not reliably send SCENARIO_COMPLETED or set isComplete for
--     it, so a Delve also counts as completed once its last stage's
--     objectives are all done, or when the scenario ends while you are still
--     inside after reaching the last stage;
--   * bountiful Delves are the Delve entrances whose map icon is
--     "delves-bountiful".
-- Runs are kept account-wide in LiteVaultDB.delves.runs (newest first).

lv.DelveTracker = lv.DelveTracker or {}
local Tracker = lv.DelveTracker

local DELVE_DIFFICULTY_ID = 208
local MAX_RUNS = 200
local RESUME_WINDOW = 2 * 3600 -- a /reload or disconnect inside resumes the run
local LABYRINTH_HUB_STEP_ID = 16826
local LABYRINTH_INSTANCES = { [3043] = true } -- The Labyrinth of Kindo'jan
local BOUNTIFUL_SCAN_MAPS = { 2537 } -- Quel'Thalas: every Midnight Delve entrance
local HEADER_DELVES_WIDGET_TYPE = 29 -- Enum.UIWidgetVisualizationType.ScenarioHeaderDelves

Tracker.DELVE_DIFFICULTY_ID = DELVE_DIFFICULTY_ID
Tracker.LABYRINTH_HUB_STEP_ID = LABYRINTH_HUB_STEP_ID
Tracker.LABYRINTH_INSTANCES = LABYRINTH_INSTANCES

local function SafeCall(owner, name, ...)
    local fn = owner and owner[name]
    if type(fn) ~= "function" then return nil end
    local ok, a, b = pcall(fn, ...)
    if not ok then return nil end
    return a, b
end

local function EnsureDB()
    LiteVaultDB = LiteVaultDB or {}
    LiteVaultDB.delves = LiteVaultDB.delves or {}
    local db = LiteVaultDB.delves
    db.runs = db.runs or {}
    return db
end
Tracker.EnsureDB = EnsureDB

local function Now() return time() end

local function WeekStart()
    return (lv.GetLastWeeklyReset and lv.GetLastWeeklyReset()) or 0
end

local function DayStart()
    local untilReset = lv.GetSecondsUntilDailyReset and tonumber(lv.GetSecondsUntilDailyReset())
    if not untilReset then return Now() - 86400 end
    return Now() - math.max(0, 86400 - untilReset)
end

local function PlayerClass()
    local data = LiteVaultDB and lv.PLAYER_KEY and LiteVaultDB[lv.PLAYER_KEY]
    if data and data.class then return data.class end
    local _, class = UnitClass and UnitClass("player")
    return class
end

-- What the game says about the instance the player is in, or nil outside a Delve.
local function ReadInstance()
    if type(GetInstanceInfo) ~= "function" then return nil end
    local name, instanceType, difficultyID, _, _, _, _, instanceID = GetInstanceInfo()
    if instanceType ~= "scenario" or difficultyID ~= DELVE_DIFFICULTY_ID then return nil end
    return { name = name, instanceID = instanceID }
end

-- The tier shown in the scenario header ("Tier 11"), or nil if not shown yet.
function Tracker.ReadTier(step)
    step = step or SafeCall(C_ScenarioInfo, "GetScenarioStepInfo")
    local setID = type(step) == "table" and step.widgetSetID
    if type(setID) ~= "number" or setID <= 0 then return nil end
    local widgets = SafeCall(C_UIWidgetManager, "GetAllWidgetsBySetID", setID)
    if type(widgets) ~= "table" then return nil end
    for _, widget in ipairs(widgets) do
        if widget.widgetType == HEADER_DELVES_WIDGET_TYPE then
            local info = SafeCall(C_UIWidgetManager, "GetScenarioHeaderDelvesWidgetVisualizationInfo", widget.widgetID)
            local tier = type(info) == "table" and tonumber(info.tierText)
            if tier then return tier end
        end
    end
    return nil
end

local function SaveRun(run)
    local db = EnsureDB()
    if run.recorded then return end
    run.recorded = true
    local record = {
        kind = run.kind,
        charKey = run.charKey,
        class = run.class,
        name = run.name,
        instanceID = run.instanceID,
        tier = run.tier,
        startTime = run.startTime,
        endTime = run.endTime or Now(),
        completed = run.completed and true or nil,
    }
    record.duration = math.max(0, (record.endTime or 0) - (record.startTime or 0))
    if run.kind == "labyrinth" then
        record.chambers = run.chambers or 0
        record.chamberNames = {}
        for index, title in ipairs(run.chamberNames or {}) do record.chamberNames[index] = title end
    end
    table.insert(db.runs, 1, record)
    while #db.runs > MAX_RUNS do table.remove(db.runs) end
end

-- Ends the run in progress. A Delve is only kept when it was completed; a
-- Labyrinth is kept once at least one chamber was cleared (you can leave a
-- Labyrinth early and still keep the chambers you cleared).
local function FinishRun(run, endTime)
    if not run or run.recorded then return end
    run.endTime = endTime or run.lastSeen or Now()
    if run.kind == "labyrinth" then
        if (run.chambers or 0) > 0 or run.completed then SaveRun(run) end
    elseif run.completed then
        SaveRun(run)
    end
end

local function NewRun(instance)
    return {
        kind = LABYRINTH_INSTANCES[instance.instanceID] and "labyrinth" or "delve",
        charKey = lv.PLAYER_KEY,
        class = PlayerClass(),
        name = instance.name,
        instanceID = instance.instanceID,
        startTime = Now(),
        lastSeen = Now(),
        chambers = 0,
        chamberNames = {},
    }
end

-- Counts the chamber whose step the run is on, once.
local function CountChamber(run)
    if not run.stepID or run.stepID == LABYRINTH_HUB_STEP_ID or run.countedStepID == run.stepID then return end
    run.chambers = (run.chambers or 0) + 1
    run.chamberNames[#run.chamberNames + 1] = run.stepTitle
    run.countedStepID = run.stepID
end

-- Follows the scenario step: in a Labyrinth, coming back to the hub after a
-- chamber's step means that chamber was cleared.
local function TrackStep(run, step)
    if type(step) ~= "table" or not step.stepID then return end
    if step.stepID == LABYRINTH_HUB_STEP_ID then run.kind = "labyrinth" end
    if run.kind == "labyrinth" and step.stepID == LABYRINTH_HUB_STEP_ID then
        CountChamber(run)
    end
    if step.stepID ~= run.stepID then
        run.stepID = step.stepID
        run.stepTitle = step.title
        if step.stepID ~= LABYRINTH_HUB_STEP_ID then run.countedStepID = nil end
    end
end

-- True when every objective of the scenario step is done.
local function StepObjectivesDone(step)
    local count = type(step) == "table" and tonumber(step.numCriteria) or 0
    if not count or count < 1 then return false end
    for index = 1, count do
        local criteria = SafeCall(C_ScenarioInfo, "GetCriteriaInfo", index)
        if type(criteria) ~= "table" or not criteria.completed then return false end
    end
    return true
end

-- A Delve is done when the game says so, when the last stage's objectives are
-- all complete, or when the scenario ends (while you are still inside) after
-- you reached the last stage of a multi-stage Delve.
local function DelveFinished(run, scenario, step)
    if type(scenario) == "table" then
        if scenario.isComplete then return true end
        local stage, stages = tonumber(scenario.currentStage), tonumber(scenario.numStages)
        if stage and stages and stages > 0 and stage >= stages then
            run.finalStage = true
            run.multiStage = stages > 1
            if not (type(step) == "table" and step.isBonusStep) and StepObjectivesDone(step) then return true end
        end
        if run.finalStage and run.multiStage and type(step) ~= "table" then return true end
        return false
    end
    return run.finalStage and run.multiStage or false
end

-- Takes a Labyrinth run that was saved while you were still inside back out of
-- the history so it can keep counting (an earlier version ended the run when
-- the first chamber was cleared).
local function ReopenLabyrinth(db, run)
    for index, record in ipairs(db.runs) do
        if record.kind == "labyrinth" and record.charKey == run.charKey and record.startTime == run.startTime then
            table.remove(db.runs, index)
            break
        end
    end
    run.recorded, run.completed, run.endTime = nil, nil, nil
    -- That version already counted the chamber it was in; do not count it again.
    local names = run.chamberNames or {}
    if (run.chambers or 0) > 0 and run.stepID ~= LABYRINTH_HUB_STEP_ID and names[#names] == run.stepTitle then
        run.countedStepID = run.stepID
    end
end

-- Called on scenario events and on a short ticker while inside.
function Tracker.Poll(completedEvent)
    local db = EnsureDB()
    local instance = ReadInstance()
    local run = db.current

    if not instance then
        if run then
            FinishRun(run)
            db.current = nil
        end
        Tracker.UpdateTicker(false)
        return
    end

    if run and (run.instanceID ~= instance.instanceID or run.charKey ~= lv.PLAYER_KEY
        or Now() - (run.lastSeen or 0) > RESUME_WINDOW) then
        FinishRun(run)
        run = nil
        db.current = nil
    end
    if run and run.recorded and run.kind == "labyrinth" then
        ReopenLabyrinth(db, run)
    end
    if run and run.recorded then
        -- Finished and saved; still inside. Nothing more to follow until you leave.
        Tracker.UpdateTicker(false)
        return
    end
    if not run then
        run = NewRun(instance)
        db.current = run
    end
    run.lastSeen = Now()

    local step = SafeCall(C_ScenarioInfo, "GetScenarioStepInfo")
    TrackStep(run, step)
    local tier = Tracker.ReadTier(step)
    if tier then run.tier = math.max(run.tier or 0, tier) end

    local scenario = SafeCall(C_ScenarioInfo, "GetScenarioInfo")
    local complete = completedEvent or (type(scenario) == "table" and scenario.isComplete)
    if not complete and run.kind ~= "labyrinth" then
        complete = DelveFinished(run, scenario, step)
    end
    if complete and not run.recorded then
        if run.kind == "labyrinth" then
            -- Each chamber is its own scenario and reports complete when cleared.
            -- Count it; the run itself ends when you leave the Labyrinth.
            CountChamber(run)
        else
            run.completed = true
            FinishRun(run, Now())
        end
    end
    Tracker.UpdateTicker(not run.recorded)
    if lv.UpdateInstancePanel then lv.UpdateInstancePanel() end
end

-- Keys, shards and this week's shards, per character.
function Tracker.SnapshotCharacter()
    local data = LiteVaultDB and lv.PLAYER_KEY and LiteVaultDB[lv.PLAYER_KEY]
    if type(data) ~= "table" then return end
    local shards = SafeCall(C_CurrencyInfo, "GetCurrencyInfo", 3310)
    if type(shards) ~= "table" then return end
    data.delveShards = {
        earned = tonumber(shards.quantityEarnedThisWeek) or 0,
        max = tonumber(shards.maxWeeklyQuantity) or 0,
        at = Now(),
    }
end

-- Today's bountiful Delves, read from the Midnight continent map.
function Tracker.ScanBountiful()
    local found, seen = {}, {}
    local sawAny = false
    for _, mapID in ipairs(BOUNTIFUL_SCAN_MAPS) do
        local poiIDs = SafeCall(C_AreaPoiInfo, "GetDelvesForMap", mapID)
        if type(poiIDs) == "table" then
            for _, poiID in ipairs(poiIDs) do
                local poi = SafeCall(C_AreaPoiInfo, "GetAreaPOIInfo", mapID, poiID)
                if type(poi) == "table" and poi.name then
                    sawAny = true
                    if poi.atlasName == "delves-bountiful" and not seen[poi.name] then
                        seen[poi.name] = true
                        found[#found + 1] = poi.name
                    end
                end
            end
        end
    end
    if not sawAny then return end -- the map was not readable from here: keep the last list
    table.sort(found)
    EnsureDB().bountiful = { list = found, at = Now() }
end

-- ---------------------------------------------------------------------------
-- Queries for the panel
-- ---------------------------------------------------------------------------

function Tracker.GetCurrentRun()
    local run = EnsureDB().current
    if run and not run.recorded and ReadInstance() then return run end
    return nil
end

-- The Labyrinth run you are in, as a history record, once it has a cleared
-- chamber. It is only saved when you leave, but the week, best and recent
-- lists should count it already.
local function OpenLabyrinthRecord()
    local run = Tracker.GetCurrentRun()
    if not run or run.kind ~= "labyrinth" or (run.chambers or 0) == 0 then return nil end
    local names = {}
    for index, title in ipairs(run.chamberNames or {}) do names[index] = title end
    local endTime = run.lastSeen or Now()
    return {
        kind = "labyrinth", charKey = run.charKey, class = run.class, name = run.name,
        instanceID = run.instanceID, tier = run.tier, startTime = run.startTime, endTime = endTime,
        duration = math.max(0, endTime - (run.startTime or endTime)),
        chambers = run.chambers, chamberNames = names, inProgress = true,
    }
end

-- The Delve you are in, for the Recent Delves list. It is not saved (and does
-- not count anywhere) until it is completed.
local function OpenDelveRecord()
    local run = Tracker.GetCurrentRun()
    if not run or run.kind ~= "delve" then return nil end
    local endTime = run.lastSeen or Now()
    return {
        kind = "delve", charKey = run.charKey, class = run.class, name = run.name,
        instanceID = run.instanceID, tier = run.tier, startTime = run.startTime, endTime = endTime,
        duration = math.max(0, endTime - (run.startTime or endTime)), inProgress = true,
    }
end

-- Runs of one kind, newest first, optionally since a time and capped. A
-- Labyrinth run in progress comes first; so does a Delve in progress, in the
-- full list only (not in counts since a time).
function Tracker.GetRuns(kind, since, limit)
    local out = {}
    local open
    if kind == "labyrinth" then
        open = OpenLabyrinthRecord()
    elseif kind == "delve" and not since then
        open = OpenDelveRecord()
    end
    if open and (not since or open.endTime >= since) then out[1] = open end
    if limit and #out >= limit then return out end
    for _, run in ipairs(EnsureDB().runs) do
        if run.kind == kind and (not since or (run.endTime or 0) >= since) then
            out[#out + 1] = run
            if limit and #out >= limit then break end
        end
    end
    return out
end

function Tracker.GetWeekRuns(kind)
    return Tracker.GetRuns(kind, WeekStart())
end

-- Bountiful Delves for today, or nil when nothing was read since the daily reset.
function Tracker.GetBountiful()
    local cached = EnsureDB().bountiful
    if not cached or (cached.at or 0) < DayStart() then return nil end
    return cached.list
end

-- Shards earned this week (and the weekly cap) for a character record.
function Tracker.GetShardsThisWeek(data)
    local shards = type(data) == "table" and data.delveShards
    if not shards or (shards.at or 0) < WeekStart() then return 0, shards and shards.max or 0 end
    return shards.earned or 0, shards.max or 0
end

local function BetterLabyrinthRun(a, b)
    if not b then return true end
    if (a.chambers or 0) ~= (b.chambers or 0) then return (a.chambers or 0) > (b.chambers or 0) end
    return (a.tier or 0) > (b.tier or 0)
end

-- Best Labyrinth run overall, and each character's best.
function Tracker.GetLabyrinthBests()
    local overall, byChar = nil, {}
    local runs = EnsureDB().runs
    local open = OpenLabyrinthRecord()
    if open then
        runs = { open }
        for _, run in ipairs(EnsureDB().runs) do runs[#runs + 1] = run end
    end
    for _, run in ipairs(runs) do
        if run.kind == "labyrinth" then
            if BetterLabyrinthRun(run, overall) then overall = run end
            if run.charKey and BetterLabyrinthRun(run, byChar[run.charKey]) then byChar[run.charKey] = run end
        end
    end
    return overall, byChar
end

-- ---------------------------------------------------------------------------
-- Events
-- ---------------------------------------------------------------------------

local frame = CreateFrame("Frame")
local ticker

function Tracker.UpdateTicker(active)
    if active and not ticker and C_Timer and C_Timer.NewTicker then
        ticker = C_Timer.NewTicker(2, function() Tracker.Poll() end)
    elseif not active and ticker then
        ticker:Cancel()
        ticker = nil
    end
end

for _, event in ipairs({ "PLAYER_ENTERING_WORLD", "ZONE_CHANGED_NEW_AREA", "SCENARIO_UPDATE",
    "SCENARIO_CRITERIA_UPDATE", "SCENARIO_COMPLETED", "ACTIVE_DELVE_DATA_UPDATE",
    "CURRENCY_DISPLAY_UPDATE", "AREA_POIS_UPDATED" }) do
    pcall(frame.RegisterEvent, frame, event)
end

frame:SetScript("OnEvent", function(_, event)
    if event == "CURRENCY_DISPLAY_UPDATE" then
        Tracker.SnapshotCharacter()
        return
    end
    if event == "AREA_POIS_UPDATED" then
        Tracker.ScanBountiful()
        return
    end
    if event == "PLAYER_ENTERING_WORLD" or event == "ZONE_CHANGED_NEW_AREA" then
        Tracker.SnapshotCharacter()
        Tracker.ScanBountiful()
    end
    Tracker.Poll(event == "SCENARIO_COMPLETED")
end)
