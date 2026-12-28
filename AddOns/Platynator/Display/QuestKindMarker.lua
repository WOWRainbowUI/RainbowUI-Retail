---@class addonTablePlatynator
local addonTable = select(2, ...)

addonTable.Display.QuestKindMarkerMixin = {}

function addonTable.Display.QuestKindMarkerMixin:SetUnit(unit)
  self.unit = unit
  if self.unit then
    addonTable.CallbackRegistry:RegisterCallback("QuestInfoUpdate", self.UpdateMarker, self)
    self:UpdateMarker()
  else
    self:Strip()
  end
end

function addonTable.Display.QuestKindMarkerMixin:Strip()
  addonTable.CallbackRegistry:UnregisterCallback("QuestInfoUpdate", self)
  self.marker:SetTexCoord(0, 1, 0, 1)
end

function addonTable.Display.QuestKindMarkerMixin:UpdateMarker()
  self:Hide()
  for _, info in ipairs(addonTable.Display.Utilities.GetQuestInfo(self.unit)) do
    if info.isKill or info.isAcquire then
      self:Show()
      if info.isKill then
        self.marker:SetTexture("Interface/AddOns/Platynator/Assets/Special/Markers/quest-kill.png")
      else
        self.marker:SetTexture("Interface/AddOns/Platynator/Assets/Special/Markers/quest-acquire.png")
      end
    end
  end
  self:SetShown(#addonTable.Display.Utilities.GetQuestInfo(self.unit) > 0)
end

function addonTable.Display.QuestKindMarkerMixin:OnEvent(eventName, ...)
  self:UpdateMarker()
end
