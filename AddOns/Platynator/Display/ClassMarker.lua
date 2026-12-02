---@class addonTablePlatynator
local addonTable = select(2, ...)

local LSM = LibStub("LibSharedMedia-3.0")

addonTable.Display.ClassIconMarkerMixin = {}

function addonTable.Display.ClassIconMarkerMixin:SetUnit(unit)
  self.unit = unit
  if self.unit then
    if UnitIsPlayer(unit) or (UnitTreatAsPlayerForDisplay and UnitTreatAsPlayerForDisplay(unit)) then
      self:Show()
      local _, _, classID = UnitClass(unit)
      self.marker:SetSpriteSheetCell(classID, self.assetDetails.columns, self.assetDetails.rows)
    else
      self:Hide()
    end
  end
end

function addonTable.Display.ClassIconMarkerMixin:Strip()
  self.marker:ResetTexCoord()
end
