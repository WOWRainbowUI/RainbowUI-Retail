--=====================================================================================
-- RGX | Simple Quest Plates! - events.lua

-- Author: DonnieDice
-- Description: Event handling and management
--=====================================================================================

local addonName, SQP = ...
local SQPSettings = SQP.db.global

local RGX = _G.RGXFramework

local function TryInitializeUI()
    if not SQPSettings then
        return
    end
    if SQP and type(SQP.InitializeFrameworkUI) == "function" then
        SQP:InitializeFrameworkUI()
    end
end

-- ADDON_LOADED: Initialize saved variables and settings
function SQP:ADDON_LOADED(addon)
    if addon ~= addonName then return end
    
    -- One-time migration for players who installed the separate Forever
    -- variant before the merged single addon existed: if this fresh install
    -- never wrote SQPSettings but the Forever file still exists with profile
    -- data, seed from it before the framework adopts the loaded table.
    local current = _G.SQPSettings
    -- This runs before db:Adopt(). The database is constructed at chunk load
    -- (data/core.lua), before the client deserializes SavedVariables, and
    -- NewDatabase fills the constructed Default profile with defaults. When
    -- the file carries no SQPSettings the client leaves that constructed
    -- store in the global, so "nothing was saved" is identity with the
    -- constructed store (or an absent global) -- never emptiness, which the
    -- constructor already defeats.
    local noSavedSettings = current == nil
        or (SQP.db ~= nil and current == SQP.db._raw)
    -- The adopted table becomes the live database in place (Adopt rebinds and
    -- migration writes flatAdopted/structure into it), so copy it: the legacy
    -- global must stay a read-only snapshot of the old file.
    local function CopySettings(value)
        if type(value) ~= "table" then return value end
        local copy = {}
        for key, entry in pairs(value) do copy[key] = CopySettings(entry) end
        return copy
    end
    local function AdoptLegacy(candidate)
        if type(candidate) == "table" and type(candidate.profiles) == "table"
            and noSavedSettings then
            _G.SQPSettings = CopySettings(candidate)
            if type(_G.SQPSettings.currentProfile) ~= "string" or _G.SQPSettings.currentProfile == "" then
                _G.SQPSettings.currentProfile = "Default"
            end
            return true
        end
        return false
    end
    -- Separate Forever and Classic installs predate the one-package build.
    -- Seed from whichever legacy file exists only when this install has never
    -- written SQPSettings, so a current profile is never overwritten.
    if not AdoptLegacy(_G.SQPForeverSettings) then
        AdoptLegacy(_G.SQPClassicSettings)
    end

    self:LoadSettings()
    -- Adopt the client-loaded SavedVariables into the database before use:
    -- the DB was constructed at file load, before SVs deserialized.
    if self.db and type(self.db.Adopt) == "function" then
        pcall(function() self.db:Adopt() end)
    end
    self:MigrateLegacyFontDefaults()
    TryInitializeUI()
    
    -- Reanchor existing plates after settings load
    for plate, questFrame in pairs(self.QuestPlates) do
        if questFrame then
            self:RefreshQuestPlateAnchor(plate)
            questFrame:SetScale(SQPSettings.scale or 1.1)
        end
    end
    
    RGX:UnregisterEvent("ADDON_LOADED", "SQP_ADDON_LOADED")
end

-- PLAYER_LOGIN: Initialize addon systems
function SQP:PLAYER_LOGIN()
    -- Welcome message (two-line SQP green format)
    -- local loadedLine = self.L["MSG_LOADED_LINE1"] or "Loaded successfully. Type |cfffff569/sqp help|r for commands."
    -- local versionLine = self.L["MSG_LOADED_LINE2"] or "|cffffff00Version:|r |cff8080ff%s|r"
    -- self:PrintMessage(loadedLine)
    -- self:PrintMessage(string.format(versionLine, self.VERSION))
    
    -- Framework-driven UI bootstrap
    TryInitializeUI()
    -- Register the options category on login, before a minimap or slash click.
    -- The framework builds visible tab content when the panel is first opened.
    if not self.optionsPanel and type(self.CreateOptionsPanel) == "function" then
        self:CreateOptionsPanel()
    end
    
    -- Load world quests
    self:LoadWorldQuests()
    
    -- Cache quest indexes
    self:CacheQuestIndexes()
end

-- Nameplate events
function SQP:NAME_PLATE_CREATED(plate)
    -- Keep NAME_PLATE_CREATED cheap. Building the full overlay here can happen
    -- in large batches during login/area transitions and trip WoW's script timer.
    self.Nameplates[plate] = plate
end

function SQP:NAME_PLATE_UNIT_ADDED(unitID)
    local plate = SQP.Compat.GetNamePlateForUnit(unitID)
    if plate then
        self:OnPlateShow(plate, unitID)
    end
end

function SQP:NAME_PLATE_UNIT_REMOVED(unitID)
    local plate = SQP.Compat.GetNamePlateForUnit(unitID)
    if plate then
        self:OnPlateHide(plate, unitID)
    end
end

-- Target/mouseover updates (helps tooltip-driven detection on Classic)
function SQP:PLAYER_TARGET_CHANGED()
    if UnitExists("target") then
        local plate = SQP.Compat.GetNamePlateForUnit and SQP.Compat.GetNamePlateForUnit("target")
        if plate then
            plate._unitID = "target"
            self:UpdateQuestIcon(plate, "target")
        end
    end
end

function SQP:UPDATE_MOUSEOVER_UNIT()
    if UnitExists("mouseover") then
        local plate = SQP.Compat.GetNamePlateForUnit and SQP.Compat.GetNamePlateForUnit("mouseover")
        if plate then
            plate._unitID = "mouseover"
            self:UpdateQuestIcon(plate, "mouseover")
        end
    end
end

-- Raid markers changed: marked plates must drop their quest overlay (and
-- unmarked plates may regain it). Read-only re-evaluation; Blizzard keeps
-- full ownership of the marker frames.
function SQP:RAID_TARGET_UPDATE()
    self:ReevaluateActivePlates()
    self:RefreshAllNameplates()
end

-- Quest events with throttling (using RGX:After for debounce)
local questUpdatePending = false

function SQP:UNIT_QUEST_LOG_CHANGED(unitID)
	-- Only process player quest changes, ignore group members
	if unitID == "player" then
		self:CacheQuestIndexes()
		self:QUEST_LOG_UPDATE()
	end
end

function SQP:QUEST_LOG_UPDATE()
	-- Debounce this spammy event using RGX:After
	if questUpdatePending then return end
	questUpdatePending = true
	RGX:After(0.3, function()
		questUpdatePending = false
		self:CacheQuestIndexes()
		self:ReevaluateActivePlates()
		self:RefreshAllNameplates()
	end)
end

function SQP:QUEST_ACCEPTED(questLogIndex, questID)
    if questID and C_QuestLog and C_QuestLog.IsQuestTask and C_QuestLog.IsQuestTask(questID) then
        local questName = C_TaskQuest and C_TaskQuest.GetQuestInfoByQuestID and C_TaskQuest.GetQuestInfoByQuestID(questID)
        if questName then
            self.ActiveWorldQuests[questName] = questID
        end
    end
    self:UNIT_QUEST_LOG_CHANGED('player')
end

function SQP:QUEST_REMOVED(questID)
    if C_TaskQuest and C_TaskQuest.GetQuestInfoByQuestID then
        local questName = C_TaskQuest.GetQuestInfoByQuestID(questID)
        if questName and self.ActiveWorldQuests[questName] then
            self.ActiveWorldQuests[questName] = nil
        end
    end
    self:UNIT_QUEST_LOG_CHANGED('player')
    self:ReevaluateActivePlates()
    self:RefreshAllNameplates()
end

function SQP:QUEST_COMPLETE()
    -- Quest objectives all met — refresh immediately so icons hide promptly
    self:ReevaluateActivePlates()
    self:RefreshAllNameplates()
end

function SQP:QUEST_WATCH_LIST_CHANGED(questID, added)
    self:QUEST_ACCEPTED(nil, questID)
end

-- World state events
function SQP:PLAYER_LEAVING_WORLD()
    RGX:UnregisterEvent("QUEST_LOG_UPDATE", "SQP_QUEST_LOG_UPDATE")
end

function SQP:PLAYER_ENTERING_WORLD()
    RGX:RegisterEvent("QUEST_LOG_UPDATE", function(event, ...) SQP:QUEST_LOG_UPDATE(...) end, "SQP_QUEST_LOG_UPDATE")
    -- Re-apply the saved minimap icon choice after every loading screen.
    if type(self.ApplyMinimapVisibility) == "function" then
        self:ApplyMinimapVisibility()
    end
    -- Refresh all nameplates when entering world
    self:RefreshAllNameplates()
end

-- Combat state changes
function SQP:PLAYER_REGEN_DISABLED()
    -- Entered combat
    local animationMode = SQPSettings.animationCombatMode or "always"
    if SQPSettings.hideInCombat or animationMode ~= "always" then
        self:RefreshAllNameplates()
    end
end

function SQP:PLAYER_REGEN_ENABLED()
    -- Left combat
    local animationMode = SQPSettings.animationCombatMode or "always"
    if SQPSettings.hideInCombat or animationMode ~= "always" then
        self:RefreshAllNameplates()
    end
end

-- Register all events via RGX-Framework
RGX:RegisterEvent("ADDON_LOADED", function(event, ...) SQP:ADDON_LOADED(...) end, "SQP_ADDON_LOADED")
RGX:RegisterEvent("PLAYER_LOGIN", function(event, ...) SQP:PLAYER_LOGIN(...) end, "SQP_PLAYER_LOGIN")
RGX:OnReady(function()
    TryInitializeUI()
end)

-- Register nameplate events based on version
if C_NamePlate and C_NamePlate.GetNamePlateForUnit then
    -- Modern nameplate API is available
    RGX:RegisterEvent("NAME_PLATE_CREATED", function(event, ...) SQP:NAME_PLATE_CREATED(...) end, "SQP_NAME_PLATE_CREATED")
    RGX:RegisterEvent("NAME_PLATE_UNIT_ADDED", function(event, ...) SQP:NAME_PLATE_UNIT_ADDED(...) end, "SQP_NAME_PLATE_UNIT_ADDED")
    RGX:RegisterEvent("NAME_PLATE_UNIT_REMOVED", function(event, ...) SQP:NAME_PLATE_UNIT_REMOVED(...) end, "SQP_NAME_PLATE_UNIT_REMOVED")
end
-- MoP and older versions use the OnUpdate script in compat_mop.lua

RGX:RegisterEvent("UNIT_QUEST_LOG_CHANGED", function(event, ...) SQP:UNIT_QUEST_LOG_CHANGED(...) end, "SQP_UNIT_QUEST_LOG_CHANGED")
RGX:RegisterEvent("QUEST_ACCEPTED", function(event, ...) SQP:QUEST_ACCEPTED(...) end, "SQP_QUEST_ACCEPTED")
RGX:RegisterEvent("QUEST_REMOVED", function(event, ...) SQP:QUEST_REMOVED(...) end, "SQP_QUEST_REMOVED")
RGX:RegisterEvent("QUEST_COMPLETE", function(event, ...) SQP:QUEST_COMPLETE(...) end, "SQP_QUEST_COMPLETE")
RGX:RegisterEvent("QUEST_WATCH_LIST_CHANGED", function(event, ...) SQP:QUEST_WATCH_LIST_CHANGED(...) end, "SQP_QUEST_WATCH_LIST_CHANGED")
RGX:RegisterEvent("PLAYER_LEAVING_WORLD", function(event, ...) SQP:PLAYER_LEAVING_WORLD(...) end, "SQP_PLAYER_LEAVING_WORLD")
RGX:RegisterEvent("PLAYER_ENTERING_WORLD", function(event, ...) SQP:PLAYER_ENTERING_WORLD(...) end, "SQP_PLAYER_ENTERING_WORLD")
RGX:RegisterEvent("PLAYER_REGEN_DISABLED", function(event, ...) SQP:PLAYER_REGEN_DISABLED(...) end, "SQP_PLAYER_REGEN_DISABLED")
RGX:RegisterEvent("PLAYER_REGEN_ENABLED", function(event, ...) SQP:PLAYER_REGEN_ENABLED(...) end, "SQP_PLAYER_REGEN_ENABLED")
RGX:RegisterEvent("PLAYER_TARGET_CHANGED", function(event, ...) SQP:PLAYER_TARGET_CHANGED(...) end, "SQP_PLAYER_TARGET_CHANGED")
RGX:RegisterEvent("UPDATE_MOUSEOVER_UNIT", function(event, ...) SQP:UPDATE_MOUSEOVER_UNIT(...) end, "SQP_UPDATE_MOUSEOVER_UNIT")
RGX:RegisterEvent("RAID_TARGET_UPDATE", function(event, ...) SQP:RAID_TARGET_UPDATE(...) end, "SQP_RAID_TARGET_UPDATE")
