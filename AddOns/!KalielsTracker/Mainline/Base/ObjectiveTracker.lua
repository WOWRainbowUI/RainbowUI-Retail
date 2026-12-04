---@type KT
local _, KT = ...

KT_ObjectiveTrackerFrameMixin = { };

function KT_ObjectiveTrackerFrameMixin:OnLoad()
	KT_ObjectiveTrackerContainerMixin.OnLoad(self);

	self:RegisterEvent("ZONE_CHANGED_NEW_AREA");
	self:RegisterEvent("ZONE_CHANGED");
	self:RegisterEvent("QUEST_ACCEPTED");

	--self:RegisterForTransitions();  -- MSA - gamepad
end

function KT_ObjectiveTrackerFrameMixin:OnEvent(event, ...)
	if event == "ZONE_CHANGED_NEW_AREA" then
		C_QuestLog.SortQuestWatches();
	elseif event == "ZONE_CHANGED" then
		local mapID = C_Map.GetBestMapForUnit("player");
		if mapID ~= self.lastSortMapID then
			C_QuestLog.SortQuestWatches();
			self.lastSortMapID = mapID;
		end
	elseif ( event == "QUEST_ACCEPTED" ) then
		local questID = ...;
		if not C_QuestLog.IsQuestBounty(questID) and not C_QuestLog.IsQuestTask(questID) then
			if GetCVarBool("autoQuestWatch") and C_QuestLog.GetNumQuestWatches() < Constants.QuestWatchConsts.MAX_QUEST_WATCHES then
				C_QuestLog.AddQuestWatch(questID);
			end
		end
	end
end

function KT_ObjectiveTrackerFrameMixin:ShouldShowHeader()
	if C_GameRules.IsGameRuleActive(Enum.GameRule.ObjectiveTrackerDisabled) then
		return false;
	end

	if not self:HasAnyModules() then
		return false;
	end

	return true;
end

function KT_ObjectiveTrackerFrameMixin:UpdateHeaderPosition()
	local y = 0;
	for topPaddingProvider in pairs(self.topPaddingProviders) do
		y = y - topPaddingProvider:GetTopPadding();
	end
	self.Header:SetPoint("TOPLEFT", self.Header:GetParent(), "TOPLEFT", 0, y);
end

function KT_ObjectiveTrackerFrameMixin:Update(dirtyUpdate)
	if not self:ShouldShowHeader() then
		self.Header:Hide();
		return false;
	end

	self.Header:Show();

	local retValue = KT_ObjectiveTrackerContainerMixin.Update(self, dirtyUpdate);

	-- MSA - gamepad
	--[[if InputUtil.IsGamepadUIEnabled() then
		self:UpdateSmartNavigationOverrides();

		if KT_QuestObjectiveTracker:HasContents() then
			local currentButton = SmartNavigation:GetCurrentButton();
			if currentButton and not currentButton:IsShown() then
				self:SetTrackerTargetButton();
			end
		else
			self:SmartNavigationCloseHandler();
		end
	end]]
	self:UpdateHeaderPosition();

	return retValue;
end

-- MSA - gamepad integration is omitted