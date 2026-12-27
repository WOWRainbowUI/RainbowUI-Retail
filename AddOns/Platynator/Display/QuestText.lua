---@class addonTablePlatynator
local addonTable = select(2, ...)

addonTable.Display.QuestTextMixin = {}

function addonTable.Display.QuestTextMixin:PostInit()
  self.mode = self.details.value
  self.percent = self.details.percent
  self.count = self.details.count
end

function addonTable.Display.QuestTextMixin:SetUnit(unit)
  self.unit = unit
  if self.unit then
    addonTable.CallbackRegistry:RegisterCallback("QuestInfoUpdate", self.UpdateText, self)
    self:UpdateText()
  else
    addonTable.CallbackRegistry:UnregisterCallback("QuestInfoUpdate", self)
  end
end

function addonTable.Display.QuestTextMixin:Strip()
  addonTable.CallbackRegistry:UnregisterCallback("QuestInfoUpdate", self)
  self.mode = nil
  self.percent = nil
  self.count = nil
end

function addonTable.Display.QuestTextMixin:UpdateText()
  local text = ""
  for _, info in ipairs(addonTable.Display.Utilities.GetQuestInfo(self.unit)) do
    if info.type == "count" and self.count then
      if self.mode == "remaining" then
        text = tostring(info.total - info.current)
      else
        text = info.current .. "/" .. info.total
      end
      break
    elseif info.type == "percent" and self.percent then
      if self.mode == "remaining" then
        text = (100 - info.current) .. "%"
      else
        text = info.current .. "%"
      end
      break
    end
  end

  self.text:SetText(text)
end
