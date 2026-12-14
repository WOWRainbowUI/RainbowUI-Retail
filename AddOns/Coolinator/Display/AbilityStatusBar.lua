---@class addonTableCoolinator
local addonTable = select(2, ...)

addonTable.Display.AbilityStatusBarMixin = CreateFromMixins(addonTable.Display.BaseDurationStatusBarMixin)

function addonTable.Display.AbilityStatusBarMixin:OnLoad()
  addonTable.Display.BaseDurationStatusBarMixin.OnLoad(self)
  self.spellCallback = function()
    self:UpdateSpellByID(self.spellID)
  end
end

function addonTable.Display.AbilityStatusBarMixin:Enable(details)
  addonTable.CallbackRegistry:RegisterCallback("Update.SpellIcons", function(_, spellID)
    if self.spellID and (not spellID or C_Spell.GetBaseSpell(self.spellID) == spellID) then
      self.Icon:SetTexture(C_Spell.GetSpellTexture(self.spellID))
    end
  end, self)

  addonTable.CallbackRegistry:RegisterCallback("Update.SpellsDisplay", function(_, spellID)
    if not self.spellID then
      return
    end
    local override = C_Spell.GetOverrideSpell(self.details.resource.spellID)
    if override ~= self.spellID then
      addonTable.Display.AbilityTracking:UnregisterCallback(self.spellID, self.spellCallback)
      self:UpdateSpellByID(override)
    end
  end, self)
end

function addonTable.Display.AbilityStatusBarMixin:Disable(details)
  self:UnregisterAllEvents()

  addonTable.CallbackRegistry:UnregisterCallback("Update.SpellIcons", self)
  addonTable.CallbackRegistry:UnregisterCallback("Update.SpellsDisplay", self)

  if self.ticker then
    self.ticker:Cancel()
  end
end

function addonTable.Display.AbilityStatusBarMixin:Setup(details)
  addonTable.Display.BaseDurationStatusBarMixin.Setup(self, details)

  self.progressStyle = details.progressStyle == "fill" and Enum.StatusBarTimerDirection.ElapsedTime or Enum.StatusBarTimerDirection.RemainingTime

  self.ignoreGCD = details.resource.spellID ~= addonTable.Constants.GCD and not addonTable.Config.Get(addonTable.Config.Options.SHOW_GCD_SWIPE)
  local spellID = addonTable.Utilities.IsAbilitySpellKnown(details.resource.spellID, details.resource.rank) or details.resource.spellID
  self:UpdateSpellByID(spellID)

  addonTable.Display.AbilityTracking:RegisterCallback(spellID, self.spellCallback)
end

function addonTable.Display.AbilityStatusBarMixin:UpdateSpellByID(spellID)
  self.spellID = spellID
  self.Icon:SetTexture(C_Spell.GetSpellTexture(spellID))

  if self.ticker then
    self.ticker:Cancel()
  end

  local state = addonTable.Display.AbilityTracking:Get(self.spellID)
  self:SetShown(state.cooldown and (state.cooldown.focus or not self.ignoreGCD) or self.details.keepVisible)

  if state.cooldown and (state.cooldown.focus or not self.ignoreGCD) then
    self.statusBar:SetTimerDuration(state.cooldown.duration, nil, self.progressStyle)

    self.DurationBinding:SetDuration(state.cooldown.duration)
    self.DurationBinding:Enable()
    self.DurationBinding:UpdateFontString()

    local color = self.details.foreground.color
    self.statusBar:GetStatusBarTexture():SetVertexColor(color.r, color.g, color.b)
  else
    self.DurationBinding:Disable()

    self.statusBar:SetMinMaxValues(0, 1)
    self.statusBar:SetValue(1)
    local color = self.details.foreground.readyColor
    self.statusBar:GetStatusBarTexture():SetVertexColor(color.r, color.g, color.b)
  end

  if C_Spell.IsSpellDataCached(spellID) then
    self.TextsContainer.Name:SetText(C_Spell.GetSpellName(spellID))
  else
    Spell:CreateFromSpellID(spellID):ContinueOnSpellLoad(function()
      self.TextsContainer.Name:SetText(C_Spell.GetSpellName(spellID))
    end)
  end

  if not self:IsShown() then
    self:Hide()
    if self.ticker then
      self.ticker:Cancel()
      self.ticker = nil
    end
  else
    self:Show()

    self.ticker = C_Timer.NewTicker(0.1, function()
      state = addonTable.Display.AbilityTracking:Get(self.spellID)
      self:SetShown(state.cooldown and (state.cooldown.focus or not self.ignoreGCD) or self.details.keepVisible)
      if not self:IsShown() then
        self.ticker:Cancel()
        self.ticker = nil
      end
    end)
  end
end
