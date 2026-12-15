---@class addonTableCoolinator
local addonTable = select(2, ...)

local function GetColor(rgb, a)
  local color = CreateColorFromRGBHexString(rgb)
  return {r = color.r, g = color.g, b = color.b, a = a}
end

local actionButtons = addonTable.Constants.ActionButtons
local bonusActionButtons = addonTable.Constants.BonusActionButtons

local mapping = addonTable.Constants.ActionButtonsRemapping.Default
local useActionsAsIndex = false
local style = "actionBarBlizzard"

addonTable.Utilities.OnAddonLoaded("ElvUI", function()
  mapping = addonTable.Constants.ActionButtonsRemapping.ElvUI
  style = "actionBarSquare"
end)

addonTable.Utilities.OnAddonLoaded("Bartender4", function()
  mapping = addonTable.Constants.ActionButtonsRemapping.Bartender4
  style = "actionBarBlizzard"
  useActionsAsIndex = true
end)

addonTable.Display.ActionBarsMixin = {}

function addonTable.Display.ActionBarsMixin:OnLoad()
  self:SetScript("OnEvent", self.OnEvent)
  self:RegisterEvent("UPDATE_BONUS_ACTIONBAR")
  self:RegisterEvent("UPDATE_VEHICLE_ACTIONBAR")
  self:RegisterEvent("UPDATE_OVERRIDE_ACTIONBAR")
  self:RegisterEvent("PET_BATTLE_OPENING_START")
  self:RegisterEvent("PET_BATTLE_OVER")
  self:RegisterEvent("CVAR_UPDATE")

  self:RegisterEvent("ACTIONBAR_SLOT_CHANGED")

  self.disabled = {}
  self.actionCache = {}

  addonTable.CallbackRegistry:RegisterCallback("Designer.Open", function()
    self.disabled.designer = true
    self:Delayout()
  end)
  addonTable.CallbackRegistry:RegisterCallback("Designer.Close", function()
    self.disabled.designer = nil
    if not addonTable.Utilities.IsAurasRestricted() then
      self:UpdateSlots()
    end
    self:Layout()
  end)

  self.firstStart = true
  self.slotsToWidget = {}
  self.pools = {
    auras = addonTable.Display.GeneratePool(addonTable.Display.AuraIconNextMixin),
    totems = addonTable.Display.GeneratePool(addonTable.Display.TotemIconMixin),
    stack = addonTable.Display.GeneratePool(addonTable.Display.StackMixin),
    wrappers = CreateFramePool("Frame", UIParent),
  }

  addonTable.CallbackRegistry:RegisterCallback("FinalizeAuras", function()
    addonTable.Core.AutoGenerateActionBarsLayout()

    if addonTable.Config.Get(addonTable.Config.Options.APPLY_ACTION_BAR_WIDGETS) then
      self:UpdateSlots()
      self:Layout()
    end
  end)

  addonTable.CallbackRegistry:RegisterCallback("Layout", function()
    if not addonTable.Utilities.IsAurasRestricted() then
      self:UpdateSlots()
    end
    self:Layout()
  end)
end

function addonTable.Display.ActionBarsMixin:Layout()
  self:Delayout()

  if next(self.disabled) or not addonTable.Config.Get(addonTable.Config.Options.APPLY_ACTION_BAR_WIDGETS) then
    return
  end

  local actionStart = _G[(mapping[actionButtons[1].widgetPrefix] or actionButtons[1].widgetPrefix) .. "1"]:CalculateAction()
  if actionStart ~= 1 then
    local hit
    for i = #bonusActionButtons, 1, -1 do
      if bonusActionButtons[i].start <= actionStart and bonusActionButtons[i].start + bonusActionButtons[i].count >= actionStart then
        hit = i
        break
      end
    end

    if hit then
      local info = bonusActionButtons[hit]
      for j = info.start, info.start + info.count - 1 do
        if self.slotsToWidget[j] then
          self.slotsToWidget[j]:Show()
        end
      end
    end
  else
    for i = 1, actionButtons[1].count do
      if self.slotsToWidget[i] then
        self.slotsToWidget[i]:Show()
      end
    end
  end

  for i = 2, #actionButtons do
    local info = actionButtons[i]
    if info.widgetPrefix then
      for j = info.start, info.start + info.count - 1 do
        if self.slotsToWidget[j] then
          self.slotsToWidget[j]:Show()
        end
      end
    end
  end
end

function addonTable.Display.ActionBarsMixin:Delayout()
  for _, widget in pairs(self.slotsToWidget) do
    widget:Hide()
  end
end

addonTable.Display.ActionBarsMixin.GetStack = addonTable.Display.BaseLayoutManagerMixin.GetStack

function addonTable.Display.ActionBarsMixin:GetIcon(details)
  details.style = style
  if addonTable.Constants.Totems[details.resource.spellID] then
    local widget = self.pools.totems:Acquire()
    widget:Show()
    widget:Enable()
    widget:Setup(details)
    widget:SetScale(details.scale)

    return widget
  else
    local widget = self.pools.auras:Acquire()
    widget:Show()
    widget:Enable()
    widget:Setup(details)
    widget:SetScale(details.scale)
    widget:SetFrameLevel(300)

    return widget
  end
end

function addonTable.Display.ActionBarsMixin:UpdateSlots()
  assert(not addonTable.Utilities.IsAurasRestricted(), "Shouldn't have got here")

  for _, pool in pairs(self.pools) do
    pool:ReleaseAll()
  end

  local assignments = addonTable.Config.Get(addonTable.Config.Options.ACTION_BARS_ASSIGNMENTS)
  local specID = addonTable.Utilities.GetSpecID()
  local specAssociations = addonTable.Config.Get(addonTable.Config.Options.ACTION_BARS)[specID]
  if not specAssociations then
    return
  end
  local associations = specAssociations[assignments[specID]]

  if not associations then -- spec change
    return
  end

  self.slotsToWidget = {}

  local function Loop(info)
    for index = 1, info.count do
      local buttonWidget = info.widgetPrefix and _G[(mapping[info.widgetPrefix] or info.widgetPrefix) .. (index + (useActionsAsIndex and info.start - 1 or 0))]
      if buttonWidget and buttonWidget:IsVisible() then
        local action = info.start + index - 1
        local actionType, id, subType = GetActionInfo(action)

        local details
        if actionType == "spell" or actionType == "macro" and subType == "spell"then
          details = associations.mapping.ability[C_Spell.GetBaseSpell(id)]
        elseif actionType == "item" or actionType == "macro" and subType == "item"then
          details = associations.mapping.item[id]
        end

        if actionType then
          self.actionCache[action] = actionType .. "$$" .. tostring(id)
        else
          self.actionCache[action] = nil
        end

        if details then
          local scale = buttonWidget:GetWidth() * buttonWidget:GetEffectiveScale() / UIParent:GetEffectiveScale() / (addonTable.Constants.nativeSize - 4)
          local widget
          if details.kind == "icon" then
            widget = self:GetIcon(details)
          elseif details.kind == "stack" then
            widget = self:GetStack(details)
          end

          local wrapper = self.pools.wrappers:Acquire()
          wrapper:Show()
          wrapper:SetSize(10, 10)
          wrapper:SetPoint("CENTER")
          widget:SetParent(wrapper)
          wrapper:SetFrameLevel(300)
          wrapper:SetScale(scale)

          widget:SetFrameLevel(300)
          widget:SetAlpha(details.alpha)
          widget:SetPoint("CENTER", buttonWidget)
          if widget.ApplySize then
            widget:ApplySize()
          end
          widget:ApplyPadding(0, 0)

          self.slotsToWidget[action] = wrapper or widget
        end
      end
    end
  end
  for _, info in ipairs(actionButtons) do
    Loop(info)
  end
  for _, info in ipairs(bonusActionButtons) do
    Loop(info)
  end
end

function addonTable.Display.ActionBarsMixin:OnEvent(eventName, data)
  if eventName == "UPDATE_BONUS_ACTIONBAR" or eventName == "UPDATE_VEHICLE_ACTIONBAR" or eventName == "UPDATE_OVERRIDE_ACTIONBAR" then
    if (C_ActionBar.HasVehicleActionBar() and UnitVehicleSkin("player") and UnitVehicleSkin("player") ~= "") or
      (C_ActionBar.HasOverrideActionBar() and C_ActionBar.GetOverrideBarSkin() and C_ActionBar.GetOverrideBarSkin() ~= 0) then
      self.disabled.vehicle = true
      self:Delayout()
    elseif self.disabled.vehicle then
      self.disabled.vehicle = nil
      self:Layout()
    else
      self:Layout()
    end
  elseif eventName == "PET_BATTLE_OPENING_START" then
    self.disabled.petBattle = true
    self:Delayout()
  elseif eventName == "PET_BATTLE_OVER" then
    self.disabled.petBattle = nil
    self:Layout()
  elseif eventName == "ACTIONBAR_SLOT_CHANGED" then
    if addonTable.Utilities.IsAurasRestricted() then
      return
    end

    local actionType, id, _subType = GetActionInfo(data)
    if self.actionCache[data] ~= (actionType and actionType .. "$$" .. tostring(id)) then
      self:UpdateSlots()
      self:Layout()
    end
  elseif eventName == "CVAR_UPDATE" and data == "enableMultiActionBars" then
    C_Timer.After(0, function()
      if addonTable.Utilities.IsAurasRestricted() then
        return
      end

      self:UpdateSlots()
      self:Layout()
    end)
  end
end
