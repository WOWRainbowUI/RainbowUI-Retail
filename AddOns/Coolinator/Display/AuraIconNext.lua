---@class addonTableCoolinator
local addonTable = select(2, ...)

addonTable.Display.AuraIconNextMixin = {}

local offsetSize = addonTable.Constants.nativeSize - 4

function addonTable.Display.AuraIconNextMixin:OnLoad()
  self:SetSize(offsetSize, offsetSize)

  self:SetScript("OnShow", self.OnShow)
  self:SetScript("OnHide", self.OnHide)
  self:SetScript("OnEvent", self.OnEvent)

  self.sizeAssistants = {}

  self.ButtonInit = function(auraButton)
    auraButton:SetIgnoringChildrenForBounds(true)
    auraButton:SetCollapsesLayout(true)
    auraButton.Icon = auraButton:CreateTexture()
    auraButton.Icon:SetSize(addonTable.Constants.nativeSize, addonTable.Constants.nativeSize)
    auraButton.Icon:SetPoint("CENTER")
    auraButton:SetIcon(auraButton.Icon)

    local mask = auraButton:CreateMaskTexture()
    mask:SetAtlas("UI-HUD-CoolDownManager-Mask")
    mask:SetAllPoints(auraButton.Icon)
    auraButton.Icon:AddMaskTexture(mask)

    auraButton.TextsContainer = CreateFrame("auraButton", nil, auraButton)
    auraButton.TextsContainer:SetAllPoints(auraButton.Icon)
    auraButton.TextsContainer.stacks = auraButton.TextsContainer:CreateFontString(nil, nil, "NumberFontNormal")
    auraButton.TextsContainer.countdown = auraButton.TextsContainer:CreateFontString(nil, nil, "NumberFontNormal")
    auraButton:SetApplicationCount(auraButton.TextsContainer.stacks)

    auraButton.BaseCooldown = CreateFrame("Cooldown", nil, auraButton, "CooldownFrameTemplate")
    auraButton.BaseCooldown:SetDrawEdge(false)
    auraButton.BaseCooldown:SetAllPoints(auraButton.Icon)
    auraButton.BaseCooldown:SetDrawBling(false)
    auraButton:SetDurationCooldown(auraButton.BaseCooldown)

    auraButton.TypeBorder = CreateFrame("auraButton", nil, auraButton)
    auraButton.TypeBorder.texture = auraButton.TypeBorder:CreateTexture()
    auraButton.TypeBorder:SetAllPoints(auraButton.Icon)
    auraButton.TypeBorder.texture:SetAllPoints()
    auraButton:AddDispelTypeTexture(
      auraButton.TypeBorder.texture,
      { style = Enum.CustomAuraButtonDispelTypeTextureStyle.PreserveAsset, showIcon = false }
    )

    auraButton.PandemicBorder = CreateFrame("auraButton", nil, auraButton)
    auraButton.PandemicBorder.texture = auraButton.PandemicBorder:CreateTexture()
    auraButton.PandemicBorder.texture:SetAllPoints()
    auraButton:AddPandemicRegion(auraButton.PandemicBorder)

    auraButton.Glow = addonTable.Utilities.InitFrameWithMixin(auraButton, addonTable.Display.GlowMixin)
    auraButton.Glow:SetAllPoints()

    auraButton:SetPoint("TOPLEFT", self)

    local sizeAssistant = CreateFrame("Frame", nil, self, "DisableUntrustedLayoutScriptsTemplate")
    sizeAssistant:SetSize(0.001, 0.001)
    sizeAssistant:SetPoint("TOPLEFT", auraButton, "BOTTOMRIGHT")
    table.insert(self.sizeAssistants, sizeAssistant)
  end

  self.StyleButton = function(auraButton, details)
    auraButton.BaseCooldown:SetDrawSwipe(details.showSwipe)

    auraButton:SetCollapsesLayout(addonTable.Config.Get(addonTable.Config.Options.COMPRESS_LAYOUT))
    auraButton.details = details
    auraButton:ClearDurationText()
    auraButton:SetDurationText(auraButton.TextsContainer.countdown, {textFormatter = addonTable.Display.GetAuraDurationFormatter(details.texts.cooldown.showFractions)})
    addonTable.Display.StyleIcon({id  = details.style}, auraButton, auraButton.Icon, auraButton.TextsContainer.stacks, nil, {auraButton.Icon}, {{text = true, textWidget = auraButton.TextsContainer.countdown, swipe = true, widget = auraButton.BaseCooldown}})
    auraButton:SetMouseMotionEnabled(addonTable.Config.Get(addonTable.Config.Options.SHOW_TOOLTIPS))
    auraButton.TypeBorder:SetFrameLevel(auraButton:GetFrameLevel() + 2)
    auraButton.BaseCooldown:SetFrameLevel(auraButton:GetFrameLevel() + 3)
    auraButton.PandemicBorder:SetFrameLevel(auraButton:GetFrameLevel() + 4)
    auraButton.TextsContainer:SetFrameLevel(auraButton:GetFrameLevel() + 5)
    auraButton.PandemicBorder.texture:SetShown(details.showPandemic)

    local usingGlow = addonTable.Constants.GlowsMap[details.whenActive] ~= nil
    auraButton.Glow:SetShown(usingGlow)
    if usingGlow then
      auraButton.Glow:SetAsset(addonTable.Constants.GlowsMap[details.whenActive], details.glowColor, details.glowReverse)
      auraButton.Glow:SetFrameLevel(auraButton:GetFrameLevel() + 5)
    end
  end

  self.SetBorders = function(auraButton, details)
    auraButton.TypeBorder:SetShown(details.harmfulTypeBorder)
    if details.style == "square" then
      local asset = addonTable.Assets.IconBorders["Cooli: 1px"]
      auraButton.TypeBorder.texture:SetTexture(asset.file)
      local asset2 = addonTable.Assets.IconBorders["Cooli: 3px"]
      auraButton.PandemicBorder:SetAllPoints(auraButton.Icon)
      auraButton.PandemicBorder.texture:SetTexture(asset2.file)
    else
      local asset = addonTable.Assets.IconBorders["Cooli: CDM Dispel"]
      auraButton.TypeBorder.texture:SetTexture(asset.file)
      local asset2 = addonTable.Assets.IconBorders["Cooli: CDM Pandemic"]
      auraButton.PandemicBorder.texture:SetTexture(asset2.file)
      auraButton.PandemicBorder:ClearAllPoints()
      auraButton.PandemicBorder:SetPoint("CENTER", auraButton.Icon)
      if details.style == "actionBarBlizzard" then
        auraButton.PandemicBorder:SetSize(45, 45)
      else
        auraButton.PandemicBorder:SetSize(53, 53)
      end
    end
    auraButton.PandemicBorder.texture:SetVertexColor(self.details.pandemicColor.r, self.details.pandemicColor.g, self.details.pandemicColor.b)
  end
end

function addonTable.Display.AuraIconNextMixin:Enable()
  self:RegisterEvent("ADDON_RESTRICTION_STATE_CHANGED")
end

function addonTable.Display.AuraIconNextMixin:Disable()
  self:UnregisterAllEvents()
end

function addonTable.Display.AuraIconNextMixin:IgnoreForSizing()
  return true
end

function addonTable.Display.AuraIconNextMixin:GetDefaultSize()
  return offsetSize, offsetSize
end

function addonTable.Display.AuraIconNextMixin:ApplyPadding(horizontal, vertical)
  if not self.helpfulButton then
    self.index, self.helpfulButton, self.harmfulButton, self.helpfulPetButton = addonTable.Display.GeneratePlayerAuraSlots(
      {initializeFrame = function(auraButton)
        self.ButtonInit(auraButton)
        self.StyleButton(auraButton, self.details)
        auraButton:SetSize(offsetSize + horizontal, offsetSize + vertical)
        auraButton:SetScale(self:GetEffectiveScale() / UIParent:GetScale())
        auraButton:SetFrameLevel(self:GetFrameLevel() + 1)
        PixelUtil.SetRoundLayoutToNearestPixelRecursively(auraButton, true)
      end, candidateFilters = self.include},
      {initializeFrame = function(auraButton)
        self.ButtonInit(auraButton)
        self.SetBorders(auraButton, self.details)
        self.StyleButton(auraButton, self.details)
        auraButton:SetSize(offsetSize + horizontal, offsetSize + vertical)
        auraButton:SetScale(self:GetEffectiveScale() / UIParent:GetScale())
        auraButton:SetFrameLevel(self:GetFrameLevel() + 1)
        PixelUtil.SetRoundLayoutToNearestPixelRecursively(auraButton, true)
      end, candidateFilters = self.include},
      self.details.playerSourced
    )

  elseif not addonTable.Utilities.IsAurasRestricted() then
    self.helpfulButton:SetSize(offsetSize + horizontal, offsetSize + vertical)
    self.helpfulButton:SetScale(self:GetEffectiveScale() / UIParent:GetScale())
    self.helpfulButton:SetFrameLevel(self:GetFrameLevel() + 1)
    PixelUtil.SetRoundLayoutToNearestPixelRecursively(self.helpfulButton, true)

    self.helpfulPetButton:SetSize(offsetSize + horizontal, offsetSize + vertical)
    self.helpfulPetButton:SetScale(self:GetEffectiveScale() / UIParent:GetScale())
    self.helpfulPetButton:SetFrameLevel(self:GetFrameLevel() + 1)
    PixelUtil.SetRoundLayoutToNearestPixelRecursively(self.helpfulPetButton, true)

    self.harmfulButton:SetSize(offsetSize + horizontal, offsetSize + vertical)
    self.harmfulButton:SetScale(self:GetEffectiveScale() / UIParent:GetScale())
    self.harmfulButton:SetFrameLevel(self:GetFrameLevel() + 1)
    PixelUtil.SetRoundLayoutToNearestPixelRecursively(self.harmfulButton, true)

    for _, sa in ipairs(self.sizeAssistants) do
      sa:SetRoundLayoutToNearestPixel(false)
    end
  end

  self:SetRoundLayoutToNearestPixel(false)
end

function addonTable.Display.AuraIconNextMixin:Setup(details)
  self.details = details

  self.include = {
    includeSpellIDs = {[self.details.resource.spellID] = true},
    isFromPlayerOrPlayerPet = true,
  }

  local linked = addonTable.Utilities.GetAltAuras(details.resource.spellID)
  if linked then
    for _, spellID in ipairs(linked) do
      self.include.includeSpellIDs[spellID] = true
    end
  end

  if self.helpfulButton then
    self.StyleButton(self.helpfulButton, details)
    self.StyleButton(self.helpfulPetButton, details)

    self.SetBorders(self.harmfulButton, details)
    self.StyleButton(self.harmfulButton, details)

    addonTable.Display.SetAuraSlotsFilters(self.index, self.include, self.include, self.details.playerSourced)
  end
end

function addonTable.Display.AuraIconNextMixin:TriggerLayout()
  self:SetIgnoringChildrenForBounds(false)
  self:SetSize(0.001, 0.001)
  self:ResizeToBoundsRect()
  self:SetIgnoringChildrenForBounds(true)

  if self.helpfulButton:CanBeAccessedInContext() then
    self.helpfulButton:SetAlpha(self:GetEffectiveAlpha())
    self.helpfulPetButton:SetAlpha(self:GetEffectiveAlpha())
    self.harmfulButton:SetAlpha(self:GetEffectiveAlpha())
  end
end

function addonTable.Display.AuraIconNextMixin:ApplySize()
end

function addonTable.Display.AuraIconNextMixin:OnShow()
  if self.index then
    addonTable.Display.SetAuraSlotsEnabled(self.index, true)
  end
end

function addonTable.Display.AuraIconNextMixin:OnHide()
  if self.index then
    addonTable.Display.SetAuraSlotsEnabled(self.index, false)
  end
end

function addonTable.Display.AuraIconNextMixin:OnEvent(_, restrictionType, state)
  if addonTable.Utilities.WillRestrictionApplySoon(restrictionType, state) then
    self.helpfulButton:SetAlpha(1)
    self.helpfulPetButton:SetAlpha(1)
    self.harmfulButton:SetAlpha(1)
  end
end
