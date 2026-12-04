---@type KT
local _, KT = ...

local settings = {
	headerText = TRACKER_HEADER_QUESTS,
	events = { "QUEST_LOG_UPDATE", "QUEST_WATCH_LIST_CHANGED", "QUEST_AUTOCOMPLETE", "SUPER_TRACKING_CHANGED", "QUEST_TURNED_IN", "QUEST_POI_UPDATE" },  -- MSA
	lineTemplate = "KT_QuestObjectiveLineTemplate",
	blockTemplate = "KT_ObjectiveTrackerQuestPOIBlockTemplate",
	rightEdgeFrameSpacing = 2,
	-- for this module
	questItemButtonSettings = {
		template = "KT_QuestObjectiveItemButtonTemplate",
		offsetX = 0,
		offsetY = 0,
	},
	findGroupButtonSettings = {
		template = "KT_QuestObjectiveFindGroupButtonTemplate",
		offsetX = 5,
		offsetY = 2,
	},
};

KT_QuestObjectiveTrackerMixin = CreateFromMixins(KT_ObjectiveTrackerModuleMixin, settings, KT_AutoQuestPopupTrackerMixin);

function KT_QuestObjectiveTrackerMixin:InitModule()
	self:AddTag("quest");
	self:WatchMoney(false);
end

function KT_QuestObjectiveTrackerMixin:OnEvent(event, ...)
	if event == "QUEST_AUTOCOMPLETE" then
		local questID = ...;
		self:AddAutoQuestPopUp(questID, "COMPLETE");
	elseif event == "QUEST_WATCH_LIST_CHANGED" then
		local questID, added = ...;
		if added then
			local block = self:GetExistingBlock(questID);
			if not block then
				self:SetNeedsFanfare(questID);
			end
		end
		self:MarkDirty();
	elseif event == "QUEST_TURNED_IN" then
		local questID = ...;
		local block = self:GetExistingBlock(questID);
		if block then
			block:PlayTurnInAnimation();
		end
	else
		self:MarkDirty();
	end
end

function KT_QuestObjectiveTrackerMixin:OnBlockHeaderClick(block, mouseButton)
	if ChatFrameUtil.TryInsertQuestLinkForQuestID(block.id) then
		return;
	end

	local securedQuests = C_GameRules.IsGameRuleActive(Enum.GameRule.SecuredQuests);
	if mouseButton ~= "RightButton" then
		local questID = block.id;
		if not securedQuests and IsModifiedClick("QUESTWATCHTOGGLE") then
			if QuestUtil.CanRemoveQuestWatch() then
				C_QuestLog.RemoveQuestWatch(questID);
			end
		else
			local quest = KT_QuestCache:Get(questID);
			if quest.isAutoComplete and quest:IsComplete() then
				self:RemoveAutoQuestPopUp(questID);
				ShowQuestComplete(questID);
			else
				if securedQuests then
					QuestUtil.OpenQuestDetails(questID);
				else
					QuestMapFrame_OpenToQuestDetails(questID);
				end
			end
		end
	else
		local menu = MenuUtil.CreateContextMenu(self:GetContextMenuParent(), function(owner, rootDescription)
			rootDescription:SetTag("MENU_QUEST_OBJECTIVE_TRACKER");
			self.restoreGamepadFocusOnMenuClose = true;

			local questID = block.id;
			rootDescription:CreateTitle(C_QuestLog.GetTitleForQuestID(questID));

			if C_SuperTrack.GetSuperTrackedQuestID() ~= questID then
				rootDescription:CreateButton(SUPER_TRACK_QUEST, function()
					C_SuperTrack.SetSuperTrackedQuestID(questID);
				end);
			else
				rootDescription:CreateButton(STOP_SUPER_TRACK_QUEST, function()
					C_SuperTrack.SetSuperTrackedQuestID(0);
				end);
			end

			local toggleDetailsText = QuestUtil.IsShowingQuestDetails(questID) and OBJECTIVES_HIDE_VIEW_IN_QUESTLOG or OBJECTIVES_VIEW_IN_QUESTLOG;

			rootDescription:CreateButton(toggleDetailsText, function()
				if (InputUtil.IsGamepadUIEnabled() and GamepadHudMode:IsShown()) then
					GamepadHudMode:Hide();
				end
				QuestUtil.OpenQuestDetails(questID);
				self.restoreGamepadFocusOnMenuClose = false;
			end);

			if not securedQuests then
				rootDescription:CreateButton(OBJECTIVES_SHOW_QUEST_MAP, function()
					if (InputUtil.IsGamepadUIEnabled() and GamepadHudMode:IsShown()) then
						GamepadHudMode:Hide();
					end
					QuestMapFrame_OpenToQuestDetails(questID);
					self.restoreGamepadFocusOnMenuClose = false;
				end);
			end

			if not securedQuests and QuestUtil.CanRemoveQuestWatch() then
				rootDescription:CreateButton(OBJECTIVES_STOP_TRACKING, function()
					C_QuestLog.RemoveQuestWatch(questID);
				end);
			end

			if C_QuestLog.IsPushableQuest(questID) and IsInGroup() then
				rootDescription:CreateButton(SHARE_QUEST, function()
					QuestUtil.ShareQuest(questID);
				end);
			end

			if InputUtil.IsGamepadUIEnabled() then
				rootDescription:CreateButton(SHARE_IN_CHAT, function()
					local chatLink = GetQuestLink(questID);
					if not ChatFrameUtil.InsertLink(chatLink) then
						ChatFrameUtil.OpenChat(chatLink);
					end
					self.restoreGamepadFocusOnMenuClose = false;
				end);
			end

			if not securedQuests then
				rootDescription:CreateButton(ABANDON_QUEST_ABBREV, function()
					QuestMapQuestOptions_AbandonQuest(questID);
				end);
			end
		end);

		if InputUtil.IsGamepadUIEnabled() then
			menu:SetClosedCallback(function()
				local owner = self:GetContextMenuParent();
				if owner ~= nil and not self.restoreGamepadFocusOnMenuClose then
					GamepadMode.FrameControlsManager:FrameHidden(owner);
				end;
			end);
		end
	end
end

function KT_QuestObjectiveTrackerMixin:OnBlockHeaderEnter(block)
	if IsInGroup() then
		GameTooltip:ClearAllPoints();
		GameTooltip:SetPoint("TOPRIGHT", block, "TOPLEFT", 0, 0);
		GameTooltip:SetOwner(block, "ANCHOR_PRESERVE");
		GameTooltip:SetQuestPartyProgress(block.id);
        EventRegistry:TriggerEvent("OnQuestBlockHeader.OnEnter", block, block.id, true);
    else
        EventRegistry:TriggerEvent("OnQuestBlockHeader.OnEnter", block, block.id, false);
	end
end

function KT_QuestObjectiveTrackerMixin:OnBlockHeaderLeave(block)
	GameTooltip:Hide();
end

function KT_QuestObjectiveTrackerMixin:OnFreeBlock(block)
	block.ItemButton = nil;
end

function KT_QuestObjectiveTrackerMixin:GetDebugReportInfo(block)
	return { debugType = "TrackedQuest", questID = block.id, };
end

function KT.CompareQuestWatchInfos(info1, info2)  -- MSA
	local quest1, quest2 = info1.quest, info2.quest;

	if quest1:IsCalling() ~= quest2:IsCalling() then
		return quest1:IsCalling();
	end

	if quest1.overridesSortOrder ~= quest2.overridesSortOrder then
		return quest1.overridesSortOrder;
	end

	return info1.index < info2.index;
end

function KT_QuestObjectiveTrackerMixin:BuildQuestWatchInfos()
	local infos = {};

	for i = 1, C_QuestLog.GetNumQuestWatches() do
		local questID = C_QuestLog.GetQuestIDForQuestWatchIndex(i);
		if questID then
			local quest = KT_QuestCache:Get(questID);
			if self:ShouldDisplayQuest(quest) then
				table.insert(infos, { quest = quest, index = i, KTquest = KT.QuestsCache_GetInfo(questID) });  -- MSA
			end
		end
	end

	table.sort(infos, KT.CompareQuestWatchInfos);  -- MSA
	return infos;
end

function KT_QuestObjectiveTrackerMixin:EnumQuestWatchData(func)
	local infos = self:BuildQuestWatchInfos();
	for index, questWatchInfo in ipairs(infos) do
		if not func(self, questWatchInfo.quest) then
			return;
		end
	end
end

function KT_QuestObjectiveTrackerMixin:DoQuestObjectives(block, questCompleted, questSequenced, isExistingBlock, useFullHeight)
	local questID = block.id;
	local objectiveCompleting = false;
	local questLogIndex = C_QuestLog.GetLogIndexForQuestID(questID);
	local numObjectives = GetNumQuestLeaderBoards(questLogIndex);
	local suppressProgressPercentageInObjectiveText = true;

	for objectiveIndex = 1, numObjectives do
		local text, objectiveType, finished = GetQuestLogLeaderBoard(objectiveIndex, questLogIndex, suppressProgressPercentageInObjectiveText);
		if text then
			local line = block:GetExistingLine(objectiveIndex);
			if questCompleted then
				-- only process existing lines that have not faded
				if line and line.state ~= KT_ObjectiveTrackerAnimLineState.Faded then
					line = block:AddObjective(objectiveIndex, text, nil, useFullHeight, KT_OBJECTIVE_DASH_STYLE_HIDE, KT_OBJECTIVE_TRACKER_COLOR["Complete"]);
					-- don't do anything else if a line is either COMPLETING or FADING, the anims' OnFinished will continue the process
					if not line.state or line.state == KT_ObjectiveTrackerAnimLineState.Present then
						-- this objective wasn't marked finished
						line:SetState(KT_ObjectiveTrackerAnimLineState.Completing);
					end
				end
			else
				if finished then
					if line and line.state == KT_ObjectiveTrackerAnimLineState.Faded then
						-- don't show this anymore
					elseif line then
						line = block:AddObjective(objectiveIndex, text, nil, useFullHeight, KT_OBJECTIVE_DASH_STYLE_HIDE, KT_OBJECTIVE_TRACKER_COLOR["Complete"]);
						if not line.state or line.state == KT_ObjectiveTrackerAnimLineState.Present then
							-- complete this
							line:SetState(KT_ObjectiveTrackerAnimLineState.Completing);
						end
					else
						-- didn't have a line, just show completed if not sequenced
						if not questSequenced then
							line = block:AddObjective(objectiveIndex, text, nil, useFullHeight, KT_OBJECTIVE_DASH_STYLE_HIDE, KT_OBJECTIVE_TRACKER_COLOR["Complete"]);
							line:SetState(KT_ObjectiveTrackerAnimLineState.Completed);
						end
					end
				else
					-- don't show a new objective if it's a sequenced quest if completion anim is playing on another objective
					local skipObjective = not line and questSequenced and objectiveCompleting;
					if not skipObjective then
						-- new objectives need to animate in
						if questSequenced and isExistingBlock and not line then
							line = block:AddObjective(objectiveIndex, text, nil, useFullHeight);
							line:SetState(KT_ObjectiveTrackerAnimLineState.Adding);
							PlaySound(SOUNDKIT.UI_QUEST_ROLLING_FORWARD_01);
							if objectiveType == "progressbar" then
								local progressBar = block:AddProgressBar(questID);
								progressBar:SetPercent(GetQuestProgressBarPercent(questID));
							end
						else
							line = block:AddObjective(objectiveIndex, text, nil, useFullHeight);
							-- some quest objectives can be undone
							if line.state == KT_ObjectiveTrackerAnimLineState.Completed then
								line:SetState(KT_ObjectiveTrackerAnimLineState.Present);
							end
							if objectiveType == "progressbar" then
								local progressBar = block:AddProgressBar(questID);
								progressBar:SetPercent(GetQuestProgressBarPercent(questID));
							end
						end
					end
				end
			end
			if line then
				if line.state == KT_ObjectiveTrackerAnimLineState.Completing then
					objectiveCompleting = true;
				end
			end

		end
	end
	if questCompleted and not objectiveCompleting then
		block:ForEachUsedLine(function(line, objectiveKey)
			if line.state == KT_ObjectiveTrackerAnimLineState.Completed then
				line:SetState(KT_ObjectiveTrackerAnimLineState.Fading);
			end
		end);
	end
	return objectiveCompleting;
end

function KT_QuestObjectiveTrackerMixin:UpdateSingle(quest)
	KT.T_Set("questData", quest, self.name)
	local questID = quest:GetID();
	local isComplete = quest:IsComplete();
	KT.T_Set("isComplete", isComplete, self.name, "questData")
	local isSuperTracked = (questID == C_SuperTrack.GetSuperTrackedQuestID());
	local useFullHeight = true; -- Always use full height of the block for the quest tracker.
	local shouldShowWaypoint = isSuperTracked or (questID == QuestMapFrame_GetFocusedQuestID());
	local isSequenced = IsQuestSequenced(questID);
	local questLogIndex = quest:GetQuestLogIndex();
	KT.T_Set("questLogIndex", questLogIndex, self.name, "questData")
	local block, isExistingBlock = self:GetBlock(questID);

	local title = quest.title;
	-- MSA
	--[[local tagText = self:GetQuestTagText(questID);
	if tagText then
		title = title .. " " .. tagText;
	end
	title = SetQuestTitleLevelAndDifficultyColor(questID, title);]]

	if QuestUtil.CanCreateQuestGroup(questID) then
		block:AddRightEdgeFrame(self.findGroupButtonSettings, questID);
	end
	if QuestUtil.QuestShowsItemByIndex(questLogIndex, isComplete) then
		block.ItemButton = block:AddRightEdgeFrame(self.questItemButtonSettings, questLogIndex);
	end

	title = KT.LocalizationService_Get("quest.tracker.title", title, questID)  -- MSA
	block:SetHeader(title, questID, isComplete, quest);  -- MSA

	-- completion state
	local questFailed = C_QuestLog.IsFailed(questID);

	if quest.requiredMoney > 0 then
		self:WatchMoney(true);
	end

	if isComplete then
		-- don't display completion state yet if we're animating an objective completing
		local objectiveCompleting = self:DoQuestObjectives(block, isComplete, isSequenced, isExistingBlock, useFullHeight);
		if not objectiveCompleting then
			if quest.isAutoComplete then
				block:AddObjective("QuestComplete", QUEST_WATCH_QUEST_COMPLETE);
				block:AddObjective("ClickComplete", QUEST_WATCH_CLICK_TO_COMPLETE);
			else
				local completionText = GetQuestLogCompletionText(quest:GetQuestLogIndex());
				if completionText then
					if shouldShowWaypoint then
						local waypointText = C_QuestLog.GetNextWaypointText(questID);
						if waypointText ~= nil then
							block:AddObjective("Waypoint", WAYPOINT_OBJECTIVE_FORMAT_OPTIONAL:format(waypointText), nil, useFullHeight, nil, KT_OBJECTIVE_TRACKER_COLOR["Complete"]);  -- MSA
						end
					end

					local forceCompletedToUseFullHeight = true;
					block:AddObjective("QuestComplete", completionText, nil, forceCompletedToUseFullHeight, KT_OBJECTIVE_DASH_STYLE_HIDE, KT_OBJECTIVE_TRACKER_COLOR["Complete"]);  -- MSA
				else
					-- If there isn't completion text, always prefer waypoint to "Ready for turn-in".
					local waypointText = C_QuestLog.GetNextWaypointText(questID);
					if waypointText then
						block:AddObjective("Waypoint", waypointText, nil, useFullHeight);
					else
						block:AddObjective("QuestComplete", QUEST_WATCH_QUEST_READY, nil, useFullHeight, KT_OBJECTIVE_DASH_STYLE_HIDE, KT_OBJECTIVE_TRACKER_COLOR["Complete"]);
					end
				end
			end
		end
	elseif questFailed then
		block:AddObjective("Failed", FAILED, nil, useFullHeight, KT_OBJECTIVE_DASH_STYLE_HIDE, KT_OBJECTIVE_TRACKER_COLOR["Failed"]);
	else
		if shouldShowWaypoint then
			local waypointText = C_QuestLog.GetNextWaypointText(questID);
			if waypointText ~= nil then
				block:AddObjective("Waypoint", WAYPOINT_OBJECTIVE_FORMAT_OPTIONAL:format(waypointText), nil, useFullHeight);
			end
		end

		self:DoQuestObjectives(block, isComplete, isSequenced, isExistingBlock, useFullHeight);

		if quest.requiredMoney > self.playerMoney then
			local text = GetMoneyString(self.playerMoney).." / "..GetMoneyString(quest.requiredMoney);
			block:AddObjective("Money", text, nil, useFullHeight);
		end

		-- timer bar
		local timeTotal, timeElapsed = C_QuestLog.GetTimeAllowed(questID);
		if self:CanShowTimerBar() and timeTotal and timeElapsed and timeElapsed < timeTotal then
			block:AddTimerBar(timeTotal, GetTime() - timeElapsed);
		end
	end

	block:SetPOIInfo(questID, isComplete, isSuperTracked);
	return self:LayoutBlock(block);
end

function KT_QuestObjectiveTrackerMixin:CanShowTimerBar()
	return true;
end

-- Flavor-specific tracker overrides may provide quest tag text (for example Camelot).
function KT_QuestObjectiveTrackerMixin:GetQuestTagText(_questID)
	return nil;
end

function KT_QuestObjectiveTrackerMixin:WatchMoney(watch)
	if self.watchMoney ~= watch then
		self.watchMoney = watch;
		self.playerMoney = GetMoney();
	end
end

function KT_QuestObjectiveTrackerMixin:LayoutContents()
	local _, instanceType = IsInInstance();
	if instanceType == "arena" then
		-- no quests in arena
		return;
	end

	self:AddAutoQuestObjectives();
	-- if autoquests ran out of space, we're done
	if self:HasSkippedBlocks() then
		return;
	end

	self:WatchMoney(false);
	self:EnumQuestWatchData(self.UpdateSingle);
end

function KT_QuestObjectiveTrackerMixin:ShouldDisplayQuest(quest)
	if quest.isTask or (quest.isBounty and not isComplete) or quest:IsDisabledForSession() then
		return false;
	end

	-- MSA (fix Blizz bug)
	local classification = quest:GetQuestClassification()
	return classification ~= Enum.QuestClassification.Campaign and
			classification ~= Enum.QuestClassification.BonusObjective and
			classification ~= Enum.QuestClassification.WorldQuest
end

-- *****************************************************************************************************
-- ***** QUEST LINE
-- *****************************************************************************************************

KT_QuestObjectiveLineMixin = CreateFromMixins(KT_ObjectiveTrackerAnimLineMixin);

-- overrides base
function KT_QuestObjectiveLineMixin:OnGlowAnimFinished()
	if self.state == KT_ObjectiveTrackerAnimLineState.Completing then
		local questID = self.parentBlock.id;
		if IsQuestSequenced(questID) then
			self:SetState(KT_ObjectiveTrackerAnimLineState.Fading);
		else
			self.state = KT_ObjectiveTrackerAnimLineState.Completed;
			self:UpdateModule();
		end
	else
		KT_ObjectiveTrackerAnimLineMixin.OnGlowAnimFinished(self);
	end
end

