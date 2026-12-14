---@class addonTableCoolinator
local addonTable = select(2, ...)

addonTable.Display.AuraInvertedIconMixin = {}

local offsetSize = addonTable.Constants.nativeSize - 4
local wrapperSize = 100

function addonTable.Display.AuraInvertedIconMixin:OnLoad()
  self:SetSize(offsetSize, offsetSize)
  self:SetIgnoringChildrenForBounds(true)

  self:SetScript("OnShow", self.OnShow)
  self:SetScript("OnHide", self.OnHide)

  self.ButtonInit = function(auraButton)
    auraButton:SetCollapsesLayout(true)
    auraButton:SetMouseMotionEnabled(false)
    PixelUtil.SetRoundLayoutToNearestPixelRecursively(auraButton, true)
  end

  self.SizeButton = function(auraButton, details)
    auraButton:SetSize(wrapperSize, wrapperSize)
    auraButton:SetScale(self:GetEffectiveScale() / UIParent:GetScale())
  end

  self.Container = CreateFrame("Frame", nil, self)
  self.Container:SetPoint("CENTER")
  self.Container:SetClipsChildren(true)
  self.AuraWrapper = CreateFrame("Frame", nil, self)
  self.AuraWrapper:SetPoint("TOPLEFT", self.Container)
  self.AuraWrapper.TopLeft = CreateFrame("Frame", nil, self.AuraWrapper)
  self.AuraWrapper.TopLeft:SetSize(0.0001, 0.0001)
  self.AuraWrapper.TopLeft:SetPoint("TOPLEFT")
  self.AuraWrapper.helpfulSizing = CreateFrame("Frame", nil, self.AuraWrapper, "DisableUntrustedLayoutScriptsTemplate")
  self.AuraWrapper.helpfulSizing:SetSize(0.0001, 0.0001)
  self.AuraWrapper.helpfulPetSizing = CreateFrame("Frame", nil, self.AuraWrapper, "DisableUntrustedLayoutScriptsTemplate")
  self.AuraWrapper.helpfulPetSizing:SetSize(0.0001, 0.0001)
  self.AuraWrapper.harmfulSizing = CreateFrame("Frame", nil, self.AuraWrapper, "DisableUntrustedLayoutScriptsTemplate")
  self.AuraWrapper.harmfulSizing:SetSize(0.0001, 0.0001)
  self.AuraWrapper:SetSize(10, 10)
  self.iconWrapper = CreateFrame("Frame", nil, self.Container)
  self.iconWrapper:SetPoint("TOPLEFT", self.AuraWrapper, "TOPRIGHT")
  self.Icon = self.iconWrapper:CreateTexture()
  self.Icon:SetPoint("CENTER")
  self.Icon.Tint = self.iconWrapper:CreateTexture(nil, "OVERLAY")
  self.Icon.Tint:SetTexture("Interface/AddOns/Coolinator/Assets/Special/white.png")
  self.Icon.Tint:SetAllPoints()
  self.Icon.Tint:Hide()
  self.iconWrapper.Icon = self.Icon

  self.Glow = addonTable.Utilities.InitFrameWithMixin(self.iconWrapper, addonTable.Display.GlowMixin)
  self.Glow:SetAllPoints(self.Icon)
  self.Glow:Hide()
end

function addonTable.Display.AuraInvertedIconMixin:Enable()
end

function addonTable.Display.AuraInvertedIconMixin:Disable()
end

function addonTable.Display.AuraInvertedIconMixin:IgnoreForSizing()
  return false
end

function addonTable.Display.AuraInvertedIconMixin:GetDefaultSize()
  return offsetSize, offsetSize
end

function addonTable.Display.AuraInvertedIconMixin:ApplyPadding(horizontal, vertical)
  if addonTable.Utilities.IsAurasRestricted() then
    return
  end

  if not self.helpfulButton then
    local doneHelpful = false
    self.index, self.helpfulButton, self.harmfulButton, self.helpfulPetButton = addonTable.Display.GeneratePlayerAuraSlots(
      {initializeFrame = function(auraButton)
        self.ButtonInit(auraButton)
        self.SizeButton(auraButton, self.details)
        auraButton:SetPoint("LEFT", self.AuraWrapper, "LEFT")
        if doneHelpful then
          self.AuraWrapper.helpfulPetSizing:SetPoint("LEFT", auraButton, "RIGHT")
        else
          self.AuraWrapper.helpfulSizing:SetPoint("LEFT", auraButton, "RIGHT")
        end
        doneHelpful = true
      end, candidateFilters = self.include},
      {initializeFrame = function(auraButton)
        self.ButtonInit(auraButton)
        self.SizeButton(auraButton, self.details)
        auraButton:SetPoint("LEFT", self.AuraWrapper, "LEFT")
        self.AuraWrapper.harmfulSizing:SetPoint("LEFT", auraButton, "RIGHT")
      end, candidateFilters = self.include},
      self.details.playerSourced
    )

  else
    self.SizeButton(self.helpfulButton, self.details)
    self.SizeButton(self.helpfulPetButton, self.details)
    self.SizeButton(self.harmfulButton, self.details)

    self.AuraWrapper.helpfulSizing:SetPoint("LEFT", self.helpfulButton, "RIGHT")
    self.AuraWrapper.helpfulPetSizing:SetPoint("LEFT", self.helpfulPetButton, "RIGHT")
    self.AuraWrapper.harmfulSizing:SetPoint("LEFT", self.harmfulButton, "RIGHT")
  end

  self:SetSize(offsetSize + horizontal, offsetSize + vertical)
end

function addonTable.Display.AuraInvertedIconMixin:Setup(details)
  self.details = details
  self.iconWrapper.details = details

  self.include = {
    includeSpellIDs = {[self.details.resource.spellID] = true},
    isFromPlayerOrPlayerPet = true,
  }

  if not details.resource.exact then
    local linked = addonTable.Utilities.GetAltAuras(details.resource.spellID)
    if linked then
      for _, spellID in ipairs(linked) do
        self.include.includeSpellIDs[spellID] = true
      end
    end
  end

  if self.helpfulButton then
    addonTable.Display.SetAuraSlotsFilters(self.index, self.include, self.include, self.details.playerSourced)
  end

  self.Icon:SetTexture(C_Spell.GetSpellTexture(self.details.resource.spellID))
  addonTable.Display.StyleIcon({id = details.style}, self.iconWrapper, self.Icon, nil, nil, {self.Icon, self.Icon.Tint}, {})

  if addonTable.Constants.GlowsMap[details.whenInactive] then
    self.Glow:Show()
    self.Glow:SetAsset(addonTable.Constants.GlowsMap[details.whenInactive], details.glowColor, details.glowReverse)
  else
    self.Glow:Hide()
  end
  self.Icon:SetDesaturated(details.whenInactive == "desaturate")
  self.Icon.Tint:SetShown(details.whenInactive == "tint")
  if details.whenInactive == "tint" then
    local color = details.tintColor
    self.Icon.Tint:SetVertexColor(color.r, color.g, color.b, color.a)
  end

  PixelUtil.SetRoundLayoutToNearestPixelRecursively(self, true)
end

function addonTable.Display.AuraInvertedIconMixin:ApplySize()
  self.iconWrapper:SetSize(wrapperSize, wrapperSize)
  self.Container:SetSize(wrapperSize, wrapperSize)
end

function addonTable.Display.AuraInvertedIconMixin:OnShow()
  if self.index then
    addonTable.Display.SetAuraSlotsEnabled(self.index, true)
  end
end

function addonTable.Display.AuraInvertedIconMixin:OnHide()
  if self.index then
    addonTable.Display.SetAuraSlotsEnabled(self.index, false)
  end
end

function addonTable.Display.AuraInvertedIconMixin:TriggerLayout()
  self:SetIgnoringChildrenForBounds(false)
  self.AuraWrapper:SetSize(0.001, 0.001)
  self.AuraWrapper:ResizeToBoundsRect()
  self:SetIgnoringChildrenForBounds(true)
end
