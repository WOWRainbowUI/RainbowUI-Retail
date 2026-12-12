---@class addonTableCoolinator
local addonTable = select(2, ...)

local offsetSize = addonTable.Constants.nativeSize - 4

local function Sanitise(dim, step)
  local root = math.sqrt(step)
  return math.floor(dim / step / root) * step * root
end

addonTable.Display.GroupMixin = {}

function addonTable.Display.GroupMixin:OnLoad()
  self:SetScript("OnEvent", self.OnEvent)
end

function addonTable.Display.GroupMixin:Disable()
  self:UnregisterAllEvents()
  self:SetScript("OnUpdate", nil)
end

function addonTable.Display.GroupMixin:GetDefaultSize()
  return self.width, self.height
end

function addonTable.Display.GroupMixin:SetDefaultSize(width, height)
  self.width, self.height = width, height
end

function addonTable.Display.GroupMixin:ApplySize(width, height)
  self:UpdateVisibility()

  if self.details.layout == "horizontal" then
    local step = PixelUtil.GetPixelToUIUnitFactor() / self:GetEffectiveScale()
    local padding = addonTable.Display.ModPadding(self.details.padding * offsetSize, step)
    local activeCount = 0
    for _, w in ipairs(self.children) do
      if not self.autoSize or (w:IsShown() or not w.ShouldCollapse or not w.ShouldCollapse()) then
        activeCount = activeCount + 1
      end
    end
    if activeCount > 0 then
      if self.details.targetWidth then
        width = self.details.targetWidth * addonTable.Assets.BarBordersSize.width
      elseif width == 0 then
        width = self.width
      end
      width = Sanitise(width, step)
      local elementWidth = (width - padding * (activeCount - 1)) / activeCount
      if self.details.targetHeight then
        height = self.details.targetHeight * addonTable.Assets.BarBordersSize.height
      end
      height = height and math.max(self.height, height) or self.height
      height = Sanitise(height, step)

      local elementSteps = Round(elementWidth / step)
      local stepsLeft = Round((width + padding) / step - elementSteps * activeCount - padding / step * activeCount)
      local bonusStep = stepsLeft / activeCount
      bonusStep = bonusStep > 0 and math.ceil(bonusStep) or math.floor(bonusStep)
      for index, w in ipairs(self.children) do
        if w.ApplySize then
          local bonus = 0
          -- Spread the extra out
          if stepsLeft < 0 then
            bonus = math.max(stepsLeft, bonusStep)
            stepsLeft = math.min(0, stepsLeft - bonusStep)
          elseif stepsLeft > 0 then
            bonus = math.min(stepsLeft, bonusStep)
            stepsLeft = math.max(0, stepsLeft - bonusStep)
          end
          w:ApplySize((elementSteps + bonus) * step / w:GetScale(), height / w:GetScale())
        end
      end
    end

  elseif self.details.layout == "vertical" then
    local step = PixelUtil.GetPixelToUIUnitFactor() / self:GetEffectiveScale()
    local padding = addonTable.Display.ModPadding(self.details.padding * offsetSize, step)
    local activeCount = 0
    for _, w in ipairs(self.children) do
      if not self.autoSize or (w:IsShown() or not w.ShouldCollapse or not w.ShouldCollapse()) then
        activeCount = activeCount + 1
      end
    end
    if activeCount > 0 then
      if self.details.targetHeight then
        height = self.details.targetHeight * addonTable.Assets.BarBordersSize.height
      elseif height == 0 then
        height = self.height
      end
      height = Sanitise(height, step)
      local elementHeight = (height - padding * (activeCount - 1)) / activeCount
      width = width and math.max(self.width, width) or self.width
      if self.details.targetWidth then
        width = self.details.targetWidth * addonTable.Assets.BarBordersSize.width
      end
      width = Sanitise(width, step)

      local elementSteps = Round(elementHeight / step)
      local stepsLeft = height / step - elementSteps * activeCount - padding / step * (activeCount - 1)
      local bonusStep = math.ceil(stepsLeft / activeCount)
      for index, w in ipairs(self.children) do
        if w.ApplySize then
          local bonus = 0
          -- Spread the extra out
          if stepsLeft < 0 then
            bonus = math.max(stepsLeft, bonusStep)
            stepsLeft = math.min(0, stepsLeft + bonusStep)
          elseif stepsLeft > 0 then
            bonus = math.min(stepsLeft, bonusStep)
            stepsLeft = math.max(0, stepsLeft + bonusStep)
          end
          w:ApplySize(width / w:GetScale(), (elementSteps + bonus) * step / w:GetScale())
          stepsLeft = stepsLeft - elementSteps - bonus
        end
      end
    end

  else
    width = width and math.max(self.width, width) or self.width
    height = height and math.max(self.height, height) or self.height

    for _, w in ipairs(self.children) do
      if w.ApplySize then
        w:ApplySize(width / w:GetScale(), height / w:GetScale())
      end
    end
  end
end

function addonTable.Display.GroupMixin:ApplyPadding(horizontal, vertical)
  if not self.autoSize then
    for _, w in ipairs(self.children) do
      w:ApplyPadding(0, 0)
    end
  elseif self.details.layout == "horizontal" then
    local step = PixelUtil.GetPixelToUIUnitFactor() / self:GetEffectiveScale()
    local padding = addonTable.Display.ModPadding(self.details.padding * offsetSize, step)
    for _, w in ipairs(self.children) do
      w:ApplyPadding(padding/w:GetScale(), vertical/w:GetScale())
    end
  elseif self.details.layout == "vertical" then
    local step = PixelUtil.GetPixelToUIUnitFactor() / self:GetEffectiveScale()
    local padding = addonTable.Display.ModPadding(self.details.padding * offsetSize, step)
    for _, w in ipairs(self.children) do
      w:ApplyPadding(horizontal/w:GetScale(), padding/w:GetScale())
    end
  else
    for _, w in ipairs(self.children) do
      w:ApplyPadding(horizontal/w:GetScale(), vertical/w:GetScale())
    end
  end
end

function addonTable.Display.GroupMixin:Setup(details)
  self.details = details
  self.children = {}
  self.width, self.height = 0, 0
  self.applicableWidth, self.applicableHeight = nil, nil
  self.autoSize = addonTable.Config.Get(addonTable.Config.Options.COMPRESS_LAYOUT)

  self:SetupVisibility()

  if details.layout == "standalone" then
    self:RegisterForLayout()
  end
end

function addonTable.Display.GroupMixin:TriggerWidgetLayout()
  for _, child in ipairs(self.children) do
    if child.TriggerLayout and child.details.kind ~= "group" then
      child:TriggerLayout()
    elseif child.details.kind == "group" then
      child:TriggerWidgetLayout()
    end
  end
end

function addonTable.Display.GroupMixin:TriggerLayout()
  self:TriggerWidgetLayout()
  self:TriggerGroupLayout()
end

function addonTable.Display.GroupMixin:TriggerGroupLayout()
  for _, child in ipairs(self.children) do
    if child.TriggerLayout and child.details.kind == "group" then
      child:TriggerGroupLayout()
    end
  end
  if self.details.layout ~= "standalone" then
    self:SetSize(0.001, 0.001)
    self:ResizeToBoundsRect()
  end
end

function addonTable.Display.GroupMixin:RegisterForLayout()
  self:SetScript("OnUpdate", function()
    self:TriggerGroupLayout()
    self:TriggerWidgetLayout()
  end)
end

function addonTable.Display.GroupMixin:GetApplicableSize()
  return self.applicableWidth, self.applicableHeight
end

function addonTable.Display.GroupMixin:ReanchorForSize()
  for _, child in ipairs(self.children) do
    if child.details.kind == "group" then
      child:ReanchorForSize()
    end
  end

  local details = self.details
  if details.layout == "horizontal" then
    local point = "LEFT"
    if details.alignment ~= "CENTER" then
      point = details.alignment .. point
    end
    local maxHeight = 0
    local width = 0
    local step = PixelUtil.GetPixelToUIUnitFactor() / self:GetEffectiveScale()
    local padding = addonTable.Display.ModPadding(details.padding * offsetSize, step)
    for _, child in ipairs(self.children) do
      child:ClearAllPoints()
      child:SetPoint(point, self, point, width / child:GetScale(), 0)
      local childWidth, childHeight = child:GetSize()
      if child.GetApplicableSize then
        childWidth, childHeight = child:GetApplicableSize()
      elseif issecretvalue(childWidth) then
        childWidth, childHeight = child:GetDefaultSize()
      end
      maxHeight = math.max(childHeight * child:GetScale(), maxHeight)
      width = width + (childWidth + padding / child:GetScale()) * child:GetScale()
    end
    if width > 0 then
      width = width - padding
    end
    self.applicableWidth, self.applicableHeight = width, maxHeight
    self:SetSize(width, maxHeight)

  elseif details.layout == "vertical" then
    local point = "BOTTOM"
    if details.alignment ~= "CENTER" then
      point = point .. details.alignment
    end
    local step = PixelUtil.GetPixelToUIUnitFactor() / self:GetEffectiveScale()
    local padding = addonTable.Display.ModPadding(details.padding * offsetSize, step)
    local height = 0
    local maxWidth = 0
    local lastChild
    for _, child in ipairs(self.children) do
      child:ClearAllPoints()
      child:SetPoint(point, self, point, 0, height / child:GetScale())
      local childWidth, childHeight = child:GetSize()
      if child.GetApplicableSize then
        childWidth, childHeight = child:GetApplicableSize()
      elseif issecretvalue(childWidth) then
        childWidth, childHeight = child:GetDefaultSize()
      end
      maxWidth = math.max(childWidth * child:GetScale(), maxWidth)
      height = height + (childHeight + padding / child:GetScale()) * child:GetScale()
      lastChild = child
    end
    if height > 0 then
      height = height - padding
    end
    self.applicableWidth, self.applicableHeight = maxWidth, height
    self:SetSize(maxWidth, height)
  end
end

local isDruid = UnitClassBase("player") == "DRUID"

local function IsDruidMount()
  local form = GetShapeshiftForm()
  if form == 0 or not form then
    return false
  end
  local _, _, _, spellID = GetShapeshiftFormInfo(form)
  return spellID == 783
end

local visibilityStates = {
  ["on-mount"] = {
    events = {"PLAYER_MOUNT_DISPLAY_CHANGED", "UPDATE_SHAPESHIFT_FORM"},
    checker = function()
      return IsMounted() or isDruid and IsDruidMount()
    end,
  },
  ["off-mount"] = {
    events = {"PLAYER_MOUNT_DISPLAY_CHANGED", "UPDATE_SHAPESHIFT_FORM"},
    checker = function()
      return not (IsMounted() or isDruid and IsDruidMount())
    end,
  },
  ["skyriding"] = {
    events = {"PLAYER_ENTERING_WORLD"},
    checker = function()
      return IsAdvancedFlyableArea()
    end,
  },
  ["in-combat"] = {
    events = {"PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED"},
    checker = function(event)
      return event == "PLAYER_REGEN_DISABLED" or InCombatLockdown()
    end,
  },
  ["out-of-combat"] = {
    events = {"PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED"},
    checker = function(event)
      return event ~= "PLAYER_REGEN_DISABLED" and not InCombatLockdown()
    end,
  },
  ["has-target"] = {
    events = {"PLAYER_TARGET_CHANGED"},
    checker = function()
      return UnitExists("target")
    end
  },
  ["no-target"] = {
    events = {"PLAYER_TARGET_CHANGED"},
    checker = function()
      return not UnitExists("target")
    end
  },
  ["has-target-attack"] = {
    events = {"PLAYER_TARGET_CHANGED"},
    checker = function()
      return UnitExists("target") and UnitCanAttack("player", "target") and not UnitIsDeadOrGhost("target")
    end
  },
  ["no-target-attack"] = {
    events = {"PLAYER_TARGET_CHANGED"},
    checker = function()
      return not UnitExists("target") or not UnitCanAttack("player", "target") or UnitIsDeadOrGhost("target")
    end
  },
  ["has-target-assist"] = {
    events = {"PLAYER_TARGET_CHANGED"},
    checker = function()
      return UnitExists("target") and UnitCanAssist("player", "target")
    end
  },
  ["no-target-assist"] = {
    events = {"PLAYER_TARGET_CHANGED"},
    checker = function()
      return not UnitExists("target") or not UnitCanAssist("player", "target")
    end
  },
  ["loc-rested"] = {
    events = {"PLAYER_UPDATE_RESTING", "PLAYER_ENTERING_WORLD"},
    checker = function()
      return IsResting()
    end,
  },
  ["loc-world"] = {
    events = {"PLAYER_ENTERING_WORLD", "ZONE_CHANGED_NEW_AREA", "INSTANCE_GROUP_SIZE_CHANGED"},
    checker = function()
      return not IsInInstance()
    end,
  },
  ["loc-dungeon"] = {
    events = {"PLAYER_ENTERING_WORLD"},
    checker = function()
      return select(2, GetInstanceInfo()) == "party"
    end,
  },
  ["loc-raid"] = {
    events = {"PLAYER_ENTERING_WORLD"},
    checker = function()
      return select(2, GetInstanceInfo()) == "raid"
    end,
  },
  ["loc-pvp"] = {
    events = {"PLAYER_ENTERING_WORLD"},
    checker = function()
      local t = select(2, GetInstanceInfo())
      return t == "pvp" or t == "arena"
    end,
  },
  ["loc-delve"] = {
    events = {"PLAYER_ENTERING_WORLD", "ZONE_CHANGED_NEW_AREA", "INSTANCE_GROUP_SIZE_CHANGED"},
    checker = function()
      local difficultyID = select(3, GetInstanceInfo())
      return difficultyID == 208
    end,
  },
}

local frame = CreateFrame("Frame")
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:SetScript("OnEvent", function(_, event, isLogin)
  if event == "PLAYER_ENTERING_WORLD" and isLogin then
    frame:RegisterEvent("UNIT_AURA")
    return
  end
  frame:UnregisterEvent("UNIT_AURA")
  frame:UnregisterEvent("PLAYER_ENTERING_WORLD")
  if GetNumShapeshiftForms() > 0 then
    for i = 1, GetNumShapeshiftForms() do
      local _, _, _, targetSpellID = GetShapeshiftFormInfo(i)
      visibilityStates["shapeshift-" .. targetSpellID] = {
        events = {"UPDATE_SHAPESHIFT_FORM"},
        checker = function()
          local form = GetShapeshiftForm()
          if form == 0 or not form then
            return false
          end
          local _, _, _, spellID = GetShapeshiftFormInfo(form)
          return spellID == targetSpellID
        end
      }
    end
  end
end)

function addonTable.Display.GroupMixin:SetupVisibility()
  if not self.details.visibility or self.details.layout == "standalone" then
    return
  end

  for _, state in ipairs(self.details.visibility) do
    for _, condition in ipairs(state.conditions) do
      local details = visibilityStates[condition]
      if details then
        for _, event in ipairs(details.events) do
          self:RegisterEvent(event)
        end
      end
    end
  end
end

function addonTable.Display.GroupMixin:UpdateVisibility(eventName)
  if not self.details.visibility or #self.details.visibility == 0 or self.details.layout == "standalone" then
    return
  end

  local any = false
  for _, state in ipairs(self.details.visibility) do
    local all, missing = true, false
    for _, condition in ipairs(state.conditions) do
      local details = visibilityStates[condition]
      if details then
        all = all and details.checker(eventName)
        if not all then
          break
        end
      else
        missing = true
      end
    end

    if all and not missing then
      if state.action == "fade" then
        self:SetAlpha(self.details.alpha * self.details.fadeAlpha)

        if not self:IsShown() then
          self:Show()
        end
      elseif state.action == "hide" then
        self:SetAlpha(self.details.alpha)
        self:Hide()
      elseif state.action == "show" then
        self:SetAlpha(self.details.alpha)
        self:Show()
      end
      any = true
      break
    end
  end

  if not any then
    self:SetAlpha(self.details.alpha)
    self:Show()
  end
end

function addonTable.Display.GroupMixin:OnEvent(eventName)
  self:UpdateVisibility(eventName)
end
