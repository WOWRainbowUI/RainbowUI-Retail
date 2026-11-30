---@class addonTableCoolinator
local addonTable = select(2, ...)

local offsetSize = addonTable.Constants.nativeSize - 4

addonTable.Display.WeaponEnchantIconMixin = {}
function addonTable.Display.WeaponEnchantIconMixin:OnLoad()
  self:SetSize(offsetSize, offsetSize)
  self:SetFlattensRenderLayers(true)
  self:SetCollapsesLayout(true)
  self:SetIgnoringChildrenForBounds(true)

  self.Icon = self:CreateTexture(nil, "ARTWORK")
  self.Icon:SetPoint("CENTER")

  self.BaseCooldown = CreateFrame("Cooldown", nil, self, "CooldownFrameTemplate")
  self.BaseCooldown:SetAllPoints(self.Icon)
  self.BaseCooldown:SetDrawEdge(false)
  self.BaseCooldown:SetDrawBling(false)

  self.TextsContainer = CreateFrame("Frame", nil, self)
  self.TextsContainer:SetAllPoints(self.Icon)
  self.TextsContainer.count = self.TextsContainer:CreateFontString(nil, nil, "NumberFontNormal")

  self.Glow = addonTable.Utilities.InitFrameWithMixin(self, addonTable.Display.GlowMixin)
  self.Glow:SetAllPoints(self.Icon)
  self.Glow:Hide()

  self:SetScript("OnEvent", self.OnEvent)
  self:SetScript("OnEnter", self.OnEnter)
  self:SetScript("OnLeave", self.OnLeave)
end

function addonTable.Display.WeaponEnchantIconMixin:Style()
  addonTable.Display.StyleIcon({id = self.details.style}, self, self.Icon,
    self.TextsContainer.count, nil,
    {self.Icon},
    {{swipe = true, text = true, widget = self.BaseCooldown}}
  )
end

function addonTable.Display.WeaponEnchantIconMixin:GetDefaultSize()
  return offsetSize, offsetSize
end

function addonTable.Display.WeaponEnchantIconMixin:ApplyPadding(horizontal, vertical)
  self.paddingH, self.paddingV = horizontal, vertical
  local width, height = offsetSize + horizontal, offsetSize + vertical
  self:SetSize(width, height)
end

function addonTable.Display.WeaponEnchantIconMixin:OnEnter()
  GameTooltip_SetDefaultAnchor(GameTooltip, self)
  if self.spellID then
    GameTooltip:SetItemByID(self.spellID)
  elseif self.itemID then
    GameTooltip:SetSpellByID(select(2, C_Item.GetItemSpell(self.itemID)))
  end
end

function addonTable.Display.WeaponEnchantIconMixin:OnLeave()
  GameTooltip:Hide()
end

function addonTable.Display.WeaponEnchantIconMixin:OnEvent(eventName, ...)
  self:Update()
end

function addonTable.Display.WeaponEnchantIconMixin:SetEnabled(state)
  if state then
    self:Enable()
  else
    self:Disable()
  end
end

function addonTable.Display.WeaponEnchantIconMixin:Enable()
  self.itemID = nil
  self.spellID = nil
end

function addonTable.Display.WeaponEnchantIconMixin:Disable()
  self.itemID = nil
  self.spellID = nil

  self:UnregisterAllEvents()
end

function addonTable.Display.WeaponEnchantIconMixin:Setup(details)
  self:SetCollapsesLayout(addonTable.Config.Get(addonTable.Config.Options.COMPRESS_LAYOUT))
  self.details = details
  self.spellID = nil
  self.itemID = nil

  self:RegisterEvent("WEAPON_ENCHANT_CHANGED")

  self.wasActive = nil
  if addonTable.Constants.GlowsMap[details.whenInactive] then
    self.Glow:SetAsset(addonTable.Constants.GlowsMap[details.whenInactive], details.glowColor, details.glowReverse)
  end

  self.BaseCooldown:SetScript("OnCooldownDone", nil)
  if details.resource.spellID then
    self:UpdateSpellByID(details.resource.spellID)
  elseif details.resource.itemID then
    self:UpdateItemByID(details.resource.itemID)
  end

  self.BaseCooldown:SetDrawSwipe(details.showSwipe)
  self.BaseCooldown:SetCountdownFormatter(addonTable.Display.GetDurationFormatter(false))

  self:Style()

  self:SetMouseMotionEnabled(addonTable.Config.Get(addonTable.Config.Options.SHOW_TOOLTIPS))
  self.TextsContainer:SetFrameLevel(self:GetFrameLevel() + 4)
  self.Glow:SetFrameLevel(self:GetFrameLevel() + 3)
end

function addonTable.Display.WeaponEnchantIconMixin:ApplyVisual(visual)
  self:Show()
  self.Glow:Hide()
  self.Icon:SetDesaturated(false)
  if visual == "desaturate" then
    self.Icon:SetDesaturated(true)
  elseif visual == "hide" then
    self:Hide()
  elseif visual ~= "none" then
    self.Glow:Show()
  end
end

function addonTable.Display.WeaponEnchantIconMixin:UpdateForState(state)
  local newState = tostring(state)
  if newState ~= self.wasActive then
    local details = self.details
    self:ApplyVisual(state and details.whenActive or details.whenInactive)
  end
  self.wasActive = newState
end

function addonTable.Display.WeaponEnchantIconMixin:Update()
  local enchants = C_Item.GetWeaponEnchantInfo(0) or {}
  tAppendAll(enchants, C_Item.GetWeaponEnchantInfo(1) or {})
  tAppendAll(enchants, C_Item.GetWeaponEnchantInfo(2) or {})

  local _, active = FindInTableIf(enchants, function(e)
    return e.enchantIconID == self.iconID
      and e.hasEnchant
      and (e.enchantType == Enum.ItemEnchantType.Temporary or e.enchantType == Enum.ItemEnchantType.Imbue)
  end)

  if not active then
    self.BaseCooldown:Clear()
    self:UpdateForState(false)
    return
  end

  self:UpdateForState(start ~= 0)
  local totalTime
  if active.enchantType == Enum.ItemEnchantType.Temporary then
    totalTime = 1800
  else
    totalTime = 3600
  end
  local durationObject = C_DurationUtil.CreateDuration()
  durationObject:SetTimeFromEnd(GetTime() + active.timeLeft/1000, totalTime)
  self.BaseCooldown:SetCooldownFromDurationObject(durationObject)
end

function addonTable.Display.WeaponEnchantIconMixin:UpdateItemByID(itemID)
  self.itemID = itemID
  self.iconID = C_Item.GetItemIconByID(self.itemID)
  self.Icon:SetTexture(self.iconID)

  self:Update()
end

function addonTable.Display.WeaponEnchantIconMixin:UpdateSpellByID(spellID)
  self.spellID = spellID
  self.iconID = C_Spell.GetSpellTexture(self.spellID)
  self.Icon:SetTexture(self.iconID)

  self:Update()
end
