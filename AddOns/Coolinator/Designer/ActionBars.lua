---@class addonTableCoolinator
local addonTable = select(2, ...)

local function Announce()
  addonTable.CallbackRegistry:TriggerEvent("Designer.Layout")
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

addonTable.Designer.ActionBarsMixin = {}

function addonTable.Designer.ActionBarsMixin:OnLoad()
  self:SetScript("OnEvent", self.OnEvent)
  self.seenDetails = {}

  self.pools = {
    icon = addonTable.Display.GeneratePool(addonTable.Designer.IconMixin, ""),
    stack = addonTable.Display.GeneratePool(addonTable.Display.StackMixin, ""),
    addButtons = CreateFramePool("Frame", self, nil, nil, nil, function(f)
      local b = addonTable.Designer.GetButton(f, "Interface/AddOns/Coolinator/Assets/Buttons/plus.png")
      b:SetPoint("CENTER")
      b:SetAlpha(0.8)
      b:SetScale(0.7)
      f.button = b
    end),
    wrappers = CreateFramePool("Frame", UIParent),
  }

  self.auraFrame = addonTable.Designer.GetAuraDialog()
  self.auraFrame:HookScript("OnHide", function()
    self.selectedMarkerOnEdit:Hide()
    self.selection = nil
  end)
  addonTable.CallbackRegistry:RegisterCallback("Designer.Options.Hide", function()
    self.selectedMarkerOnEdit:Hide()
    self.selection = nil
  end)
  self.selectedMarkerContext = addonTable.Designer.GetSelectorMarker(CreateFrame("Frame", nil, UIParent), false)
  self.selectedMarkerContext:SetFrameLevel(9999)
  self.selectedMarkerOnEdit = addonTable.Designer.GetSelectorMarker(CreateFrame("Frame", nil, UIParent), false)
  self.selectedMarkerOnEdit:SetFrameLevel(9999)
  self.hoverMarker = addonTable.Designer.GetSelectorMarker(CreateFrame("Frame", nil, UIParent), false)
  self.hoverMarker:SetFrameLevel(9999)

  addonTable.CallbackRegistry:RegisterCallback("Designer.Open", function()
    if addonTable.Config.Get(addonTable.Config.Options.APPLY_ACTION_BAR_WIDGETS) then
      self.open = true
      self:Layout()
      self:RegisterEvent("UPDATE_BONUS_ACTIONBAR")
    end
  end)
  addonTable.CallbackRegistry:RegisterCallback("Designer.Layout", function()
    if self.open then
      self:Layout()
    end
  end)
  addonTable.CallbackRegistry:RegisterCallback("Designer.Close", function()
    self:Delayout()
    self:UnregisterEvent("UPDATE_BONUS_ACTIONBAR")
    self.open = false
  end)
  addonTable.CallbackRegistry:RegisterCallback("Designer.Options", function(_, selected)
    if not self.seenDetails[selected[1]] then
      self.selection = nil
      self.selectedMarkerOnEdit:Hide()
    end
  end)
end

addonTable.Designer.ActionBarsMixin.GetStack = addonTable.Display.BaseLayoutManagerMixin.GetStack

function addonTable.Designer.ActionBarsMixin:GetIcon(details)
  local icon = self.pools.icon:Acquire()
  icon:Show()
  icon:Setup(details)
  icon:SetScale(details.scale)
  icon.DebuffBorder:Hide()
  return icon
end

function addonTable.Designer.ActionBarsMixin:Layout()
  self:Delayout()

  local assignments = addonTable.Config.Get(addonTable.Config.Options.ACTION_BARS_ASSIGNMENTS)
  local specID = addonTable.Utilities.GetSpecID()
  local associations = addonTable.Config.Get(addonTable.Config.Options.ACTION_BARS)[specID][assignments[specID]]

  for key, kindMapping in pairs(associations.mapping) do
    for _, details in pairs(kindMapping) do
      addonTable.Core.ApplyPresets({entries = {details}})
    end
  end

  self.seenDetails = {}

  for _, info in pairs(actionButtons) do
    for index = 1, info.count do
      local buttonWidget = info.widgetPrefix and _G[(mapping[info.widgetPrefix] or info.widgetPrefix) .. (index + (useActionsAsIndex and info.start - 1 or 0))]
      if buttonWidget and buttonWidget:IsVisible() then
        local action = buttonWidget:CalculateAction()
        local actionType, id, subType = GetActionInfo(action)

        local details
        if actionType == "spell" or actionType == "macro" and subType == "spell"then
          details = associations.mapping.ability[C_Spell.GetBaseSpell(id)]
        elseif actionType == "item" or actionType == "macro" and subType == "item"then
          details = associations.mapping.item[id]
        end

        local widget
        local width = buttonWidget:GetWidth()
        local scale = width * buttonWidget:GetEffectiveScale() / UIParent:GetEffectiveScale() / (addonTable.Constants.nativeSize - 4)
        if details then
          self.seenDetails[details] = true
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

          widget:SetPoint("CENTER", buttonWidget)
          if widget.ApplySize then
            widget:ApplySize()
          end

          if details == self.selection then
            self.selectedMarkerOnEdit:SetAllPoints(widget)
          end
        elseif actionType == "spell" or actionType == "item" or actionType == "macro" and (subType == "spell" or subType == "item") then
          widget = self.pools.addButtons:Acquire()
          widget:Show()
          widget:SetAllPoints(buttonWidget)
          widget:SetScale(scale)
          widget.action = action
        end
        if widget then
          widget:SetHitRectInsets(width * 0.25, width * 0.25, width * 0.25, width * 0.25)
          widget:SetFrameLevel(300)
          local target = widget.button or widget.details.kind == "icon" and widget or widget.details.kind == "stack" and widget.children[#widget.children] or widget
          target:SetScript("OnEnter", function()
            self.hoverMarker:SetAllPoints(widget)
            self.hoverMarker:Show()

            if details then
              GameTooltip_SetDefaultAnchor(GameTooltip, widget)
              GameTooltip:SetSpellByID(details.resource and details.resource.spellID or details.entries[#details.entries].resource.spellID)
              GameTooltip:AddLine(GREEN_FONT_COLOR:WrapTextInColorCode(addonTable.Locales.CURRENTLY_ASSIGNED_AURA))
              GameTooltip:Show()
            end
          end)
          target:SetScript("OnLeave", function()
            self.hoverMarker:SetAllPoints(widget)
            self.hoverMarker:Hide()
          end)
          target:SetScript("OnMouseDown", function()
            self.auraFrame:Hide()
            addonTable.CallbackRegistry:TriggerEvent("Designer.Options", {})

            self.selectedMarkerOnEdit:Hide()
            self.selection = nil
            self.selectedMarkerOnEdit:SetAllPoints(target)
            self.selectedMarkerContext:Show()
            self.selectedMarkerContext:SetAllPoints(target)
            EventRegistry:UnregisterCallback("MenuProxy.OnClose", self)
            EventRegistry:RegisterCallback("MenuProxy.OnClose", function()
              if not Menu.GetManager():IsAnyMenuOpen() then
                self.selectedMarkerContext:Hide()
                EventRegistry:UnregisterCallback("MenuProxy.OnClose", self)
              end
            end, self)
            MenuUtil.CreateContextMenu(widget, function(_, rootDescription)
              self:GenerateMenu(rootDescription, details, function(new)
                assignments = addonTable.Config.Get(addonTable.Config.Options.ACTION_BARS_ASSIGNMENTS)
                specID = addonTable.Utilities.GetSpecID()
                associations = addonTable.Config.Get(addonTable.Config.Options.ACTION_BARS)[specID][assignments[specID]]

                actionType, id, _subType = GetActionInfo(action)

                if actionType == "spell" or actionType == "macro" and subType == "spell"then
                  associations.mapping.ability[C_Spell.GetBaseSpell(id)] = new
                elseif actionType == "item" or actionType == "macro" and subType == "item"then
                  associations.mapping.item[id] = new
                end
                Announce()
              end)
            end)
          end)
        end
      end
    end
  end
end

function addonTable.Designer.ActionBarsMixin:Delayout()
  for _, pool in pairs(self.pools) do
    pool:ReleaseAll()
  end
end

function addonTable.Designer.ActionBarsMixin:AddEntryToInsert(rootDescription, origin, inserter, noGroups)
  rootDescription:CreateButton(addonTable.Locales.AURA, function()
    self.selectedMarkerOnEdit:Show()
    self.auraFrame:Update(function(data)
      self.selectedMarkerOnEdit:Hide()
      local new = CopyTable(addonTable.Designer.Defaults.AuraIconActionBar)
      new.resource.spellID = data
      inserter(new)
    end)
  end)
end

function addonTable.Designer.ActionBarsMixin:GenerateMenu(rootDescription, origin, inserter, noGroups)
  if origin then
    if origin.kind == "stack" then
      local options = rootDescription:CreateButton(addonTable.Locales.OPTIONS)
      for _, e in ipairs(origin.entries) do
        options:CreateButton(addonTable.Designer.GetLabel(e), function()
          self.selectedMarkerOnEdit:Show()
          self.selection = e
          addonTable.CallbackRegistry:TriggerEvent("Designer.Options", {e})
        end)
      end
    else
      rootDescription:CreateButton(addonTable.Locales.OPTIONS, function()
        self.selectedMarkerOnEdit:Show()
        self.selection = origin
        addonTable.CallbackRegistry:TriggerEvent("Designer.Options", {origin})
      end)
    end
    local replace = rootDescription:CreateButton(addonTable.Locales.REPLACE)
    self:AddEntryToInsert(replace, origin, inserter, noGroups)
    local stack = rootDescription:CreateButton(addonTable.Locales.STACK)
    self:AddEntryToInsert(stack, origin, function(new)
      if origin.kind == "stack" then
        table.insert(origin.entries, new)
        inserter(origin)
      else
        local newStack = CopyTable(addonTable.Designer.Defaults.Stack)
        newStack.entries = {origin, new}
        inserter(newStack)
      end
    end, noGroups)
  else
    self:AddEntryToInsert(rootDescription, origin, inserter, noGroups)
  end
  if origin then
    rootDescription:CreateDivider()
    rootDescription:CreateButton(addonTable.Locales.DELETE, function()
      inserter(nil)
    end)
  end
end

function addonTable.Designer.ActionBarsMixin:OnEvent(eventName)
  if eventName == "UPDATE_BONUS_ACTIONBAR" then
    self:Layout()
  end
end
