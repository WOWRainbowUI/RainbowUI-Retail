---@class addonTableCoolinator
local addonTable = select(2, ...)

local LSM = LibStub("LibSharedMedia-3.0")

function addonTable.Display.GeneratePool(mixin, template, capacity)
  return CreateFramePool("Frame", UIParent, template or "CoolinatorPropagateMouseClicksTemplate", function(_, frame)
    if frame.Disable then
      frame:Disable()
    end
    frame:SetParent(UIParent)
    frame:ClearAllPoints()
    frame:Hide()
  end, false, function(frame)
    Mixin(frame, mixin)
    frame:OnLoad()
  end, capacity)
end

function addonTable.Display.ApplyAnchor(frame, anchor, scale)
  scale = scale or 1
  frame:ClearAllPoints()
  if #anchor == 0 then
    frame:SetPoint("CENTER")
  elseif #anchor == 3 then
    frame:SetPoint(anchor[1], frame:GetParent(), "CENTER", anchor[2] * scale, anchor[3] * scale)
  elseif #anchor == 2 then
    frame:SetPoint("CENTER", frame:GetParent(), "CENTER", anchor[1] * scale, anchor[2] * scale)
  elseif #anchor == 1 then
    frame:SetPoint(anchor[1], frame:GetParent(), "CENTER")
  end
end

do
  local fractional = C_StringUtil.CreateNumericRuleFormatter()
  fractional:SetBreakpoints({
    {
      threshold = 0,
      step = 0.1,
      rounding = Enum.NumericRuleFormatRounding.Down,
      format = "%.1f",
    },
    {
      threshold = 3,
      step = 1,
      rounding = Enum.NumericRuleFormatRounding.Down,
      format = "%d",
    },
    {
      threshold = 60,
      format = "%d:%02d",
      components = {
        {
          div = 60,
          rounding = Enum.NumericRuleFormatRounding.Down,
          step = 1,
        },
        {
          mod = 60,
          rounding = Enum.NumericRuleFormatRounding.Down,
          step = 1,
        }
      }
    },
    {
      threshold = 600,
      format = MINUTE_ONELETTER_ABBR:gsub(" ", ""),
      components = {
        {
          div = 60,
          rounding = Enum.NumericRuleFormatRounding.Nearest,
          step = 1,
        },
      }
    }
  })

  local basic = C_StringUtil.CreateNumericRuleFormatter()
  basic:SetBreakpoints({
    {
      threshold = 0,
      step = 1,
      rounding = Enum.NumericRuleFormatRounding.Down,
      format = "%d",
    },
    {
      threshold = 60,
      format = "%d:%02d",
      components = {
        {
          div = 60,
          rounding = Enum.NumericRuleFormatRounding.Down,
          step = 1,
        },
        {
          mod = 60,
          rounding = Enum.NumericRuleFormatRounding.Down,
          step = 1,
        }
      }
    },
    {
      threshold = 600,
      format = MINUTE_ONELETTER_ABBR:gsub(" ", ""),
      components = {
        {
          div = 60,
          rounding = Enum.NumericRuleFormatRounding.Nearest,
          step = 1,
        },
      }
    }
  })

  function addonTable.Display.GetDurationFormatter(isFractional)
    return isFractional and fractional or basic
  end
end

do
  local fractional = C_StringUtil.CreateNumericRuleFormatter()
  fractional:SetBreakpoints({
    {
      threshold = 0,
      step = 0.1,
      rounding = Enum.NumericRuleFormatRounding.Down,
      format = "%.1f",
    },
    {
      threshold = 3,
      step = 1,
      rounding = Enum.NumericRuleFormatRounding.Down,
      format = "%d",
    },
    {
      threshold = 60,
      format = "%d:%02d",
      components = {
        {
          div = 60,
          rounding = Enum.NumericRuleFormatRounding.Down,
          step = 1,
        },
        {
          mod = 60,
          rounding = Enum.NumericRuleFormatRounding.Down,
          step = 1,
        }
      }
    },
    {
      threshold = 600,
      format = MINUTE_ONELETTER_ABBR:gsub(" ", ""),
      components = {
        {
          div = 60,
          rounding = Enum.NumericRuleFormatRounding.Up,
          step = 1,
        },
      }
    }
  })

  local basic = C_StringUtil.CreateNumericRuleFormatter()
  basic:SetBreakpoints({
    {
      threshold = 0,
      step = 1,
      rounding = Enum.NumericRuleFormatRounding.Down,
      format = "%d",
    },
    {
      threshold = 60,
      format = "%d:%02d",
      components = {
        {
          div = 60,
          rounding = Enum.NumericRuleFormatRounding.Down,
          step = 1,
        },
        {
          mod = 60,
          rounding = Enum.NumericRuleFormatRounding.Down,
          step = 1,
        }
      }
    },
    {
      threshold = 600,
      format = MINUTE_ONELETTER_ABBR:gsub(" ", ""),
      components = {
        {
          div = 60,
          rounding = Enum.NumericRuleFormatRounding.Up,
          step = 1,
        },
      }
    }
  })

  function addonTable.Display.GetAuraDurationFormatter(isFractional)
    return isFractional and fractional or basic
  end
end

function addonTable.Display.GenerateStatusBar(self)
  self:SetScript("OnEvent", self.OnEvent)

  self.statusBar = CreateFrame("StatusBar", nil, self)
  self.statusBar:SetPoint("CENTER")
  self.statusBar:SetStatusBarTexture(LSM:Fetch("statusbar", "MM: Solid Transparency"))
  self.statusBar:SetMinMaxValues(0, 5)

  self.background = self.statusBar:CreateTexture(nil, "BACKGROUND")
  self.background:SetAllPoints(self.statusBar)
  self.borderWrapper = CreateFrame("Frame", nil, self)
  self.borderWrapper:SetAllPoints(self.statusBar)
  self.border = self.borderWrapper:CreateTexture(nil, "BORDER")
  self.border:SetPoint("CENTER")
  self.borderMask = self.statusBar:CreateMaskTexture()
  self.borderMask:SetAllPoints()

  self.GetDefaultSize = addonTable.Display.GetDefaultStatusBarSize
end

function addonTable.Display.ApplyStatusBar(details, statusBar, border, borderMask, background)
  local borderDetails = LSM:Fetch("ninesliceborder", details.border.asset, true) or LSM:Fetch("ninesliceborder", "MM: 1px")
  assert(borderDetails)
  local borderSliceDetails = LSM:Fetch("nineslice", borderDetails.nineslice)
  assert(borderSliceDetails)
  local foregroundAsset = LSM:Fetch("statusbar", details.foreground.asset, true) or LSM:Fetch("statusbar", "MM: Solid White")
  local backgroundAsset = LSM:Fetch("statusbar", details.background.asset, true) or LSM:Fetch("statusbar", "MM: Solid White")

  local rawWidth, rawHeight = details.width * addonTable.Assets.BarBordersSize.width, details.height * addonTable.Assets.BarBordersSize.height
  if details.layout == "vertical" then
    local tmp = rawWidth
    rawWidth = rawHeight
    rawHeight = tmp
    statusBar:SetOrientation("VERTICAL")
  else
    statusBar:SetOrientation("HORIZONTAL")
  end
  local borderWidth = rawWidth + (borderSliceDetails.padding.left + borderSliceDetails.padding.right) / 2
  local borderHeight = rawHeight + (borderSliceDetails.padding.top + borderSliceDetails.padding.bottom) / 2

  statusBar:SetStatusBarTexture(foregroundAsset)
  statusBar:GetStatusBarTexture():SetDrawLayer("ARTWORK")
  statusBar:SetScale(borderSliceDetails.scaleModifier * details.scale)
  statusBar:GetStatusBarTexture():SetVertexColor(details.foreground.color.r, details.foreground.color.g, details.foreground.color.b)

  local lowerScale = 1/borderSliceDetails.scaleModifier

  background:SetTexture(backgroundAsset)
  background:SetVertexColor(details.background.color.r, details.background.color.g, details.background.color.b, details.background.color.a)

  border:SetTexture(borderSliceDetails.file)
  border:SetVertexColor(details.border.color.r, details.border.color.g, details.border.color.b, details.border.color.a)
  border:SetTextureSliceMargins(borderSliceDetails.margins.left, borderSliceDetails.margins.top, borderSliceDetails.margins.right, borderSliceDetails.margins.bottom)
  if border:GetParent() ~= statusBar and border:GetParent():GetParent() ~= statusBar then
    border:SetScale(borderSliceDetails.scaleModifier * details.scale)
  end

  statusBar:GetStatusBarTexture():RemoveMaskTexture(borderMask)
  background:RemoveMaskTexture(borderMask)

  local maskDetails = borderDetails.mask
  borderMask:SetBlockingLoadsRequested(true)
  borderMask:SetTexture(maskDetails.file, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
  borderMask:SetTextureSliceMargins(maskDetails.margins.left, maskDetails.margins.top, maskDetails.margins.right, maskDetails.margins.bottom)

  statusBar:GetStatusBarTexture():AddMaskTexture(borderMask)
  background:AddMaskTexture(borderMask)

  return rawWidth, rawHeight, borderWidth, borderHeight, lowerScale
end

function addonTable.Display.GetSizingForStatusBar(frame, width, height)
  local rawWidth, rawHeight = frame.rawWidth * frame.details.scale, frame.rawHeight * frame.details.scale
  if frame.details.autoSize then
    if frame.details.layout == "horizontal" and width ~= 0 then
      rawWidth = width or rawWidth
    end
    if frame.details.layout == "vertical" and height ~= 0 then
      rawHeight = height or rawHeight
    end
  end
  local statusWidth, statusHeight = frame.rawWidth, frame.rawHeight
  local borderWidth, borderHeight = frame.borderWidth, frame.borderHeight
  local iconPadding = 0
  local iconSize = 0
  if frame.details.icon and frame.details.icon.show then
    local step = PixelUtil.GetPixelToUIUnitFactor() / frame:GetEffectiveScale()
    if frame.details.layout == "vertical" then
      iconSize = Round(frame.rawWidth * frame.details.scale / step) * step
      iconPadding = (frame.borderHeight - frame.rawHeight) / 2 + Round(1 / step) * step
      local offset = iconPadding + iconSize
      print(offset)
      local new = rawHeight - offset
      if new >= addonTable.Assets.BarBordersSize.width * 0.1 then
        statusHeight = new / frame.details.scale
        borderHeight = borderHeight + (rawHeight - offset - frame.rawHeight * frame.details.scale) / frame.details.scale
      else
        iconSize = 0
      end
    else
      iconSize = Round(frame.rawHeight * frame.details.scale / step) * step
      iconPadding = (frame.borderWidth - frame.rawWidth) / 2 + Round(1 / step) * step
      local offset = iconPadding + iconSize
      local new = rawWidth - offset
      if new >= addonTable.Assets.BarBordersSize.width * 0.1 then
        statusWidth = new / frame.details.scale
        borderWidth = borderWidth + (rawWidth - offset - frame.rawWidth * frame.details.scale) / frame.details.scale
      else
        iconSize = 0
      end
    end
  else
    statusWidth, statusHeight = rawWidth / frame.details.scale, rawHeight / frame.details.scale
    borderWidth = borderWidth + (statusWidth - frame.rawWidth)
    borderHeight = borderHeight + (statusHeight - frame.rawHeight)
  end
  return {
    rawWidth = rawWidth, rawHeight = rawHeight,
    statusWidth = statusWidth, statusHeight = statusHeight,
    borderWidth = borderWidth, borderHeight = borderHeight,
    iconSize = iconSize, iconPadding = iconPadding
  }
end

function addonTable.Display.GetDefaultStatusBarSize(self)
  return self.rawWidth * self.details.scale, self.rawHeight * self.details.scale
end

function addonTable.Display.GenerateTexts(self, byKeys)
  self.TextsContainer = CreateFrame("Frame", nil, self)
  self.TextsContainer:SetAllPoints()
  for key in pairs(byKeys) do
    self.TextsContainer[key] = self.TextsContainer:CreateFontString(nil, nil, "NumberFontNormal")
    self.TextsContainer[key]:SetWordWrap(false)
  end
end

function addonTable.Display.ApplyTexts(self, details, byKeys, scaleModifier)
  scaleModifier = scaleModifier or 1

  local font = addonTable.Config.Get(addonTable.Config.Options.NUMBER_FONT)
  local texts = details.texts
  for key, settingsKey in pairs(byKeys) do
    local settings = texts[settingsKey]
    self.TextsContainer[key]:SetFontObject(addonTable.CurrentNumberFont)
    self.TextsContainer[key]:SetShown(settings.visible)
    self.TextsContainer[key]:SetTextColor(settings.color.r, settings.color.g, settings.color.b)
    if font.flags.slug then
      self.TextsContainer[key]:SetScale(settings.scale * scaleModifier)
      self.TextsContainer[key]:SetTextScale(1)
      self.TextsContainer[key]:SetSmoothScaling(true)
    else
      self.TextsContainer[key]:SetScale(1)
      self.TextsContainer[key]:SetTextScale(settings.scale * scaleModifier)
      self.TextsContainer[key]:SetSmoothScaling(false)
    end

    local anchor = settings.anchor[1]
    self.TextsContainer[key]:SetJustifyH("CENTER")

    if settings.rotate then
      if anchor:match("TOP") then
        self.TextsContainer[key]:SetJustifyH("LEFT")
      elseif anchor:match("BOTTOM") then
        self.TextsContainer[key]:SetJustifyH("RIGHT")
      end
    else
      if anchor:match("LEFT") then
        self.TextsContainer[key]:SetJustifyH("LEFT")
      elseif anchor:match("RIGHT") then
        self.TextsContainer[key]:SetJustifyH("RIGHT")
      end
    end
  end
end

function addonTable.Display.SizeTextsForBar(self, details, byKeys, scaleModifier)
  scaleModifier = scaleModifier or 1

  local texts = details.texts
  local statusWidth = self.sizingWidth / details.scale
  local statusHeight = self.sizingHeight / details.scale
  for key, settingsKey in pairs(byKeys) do
    local scale = self.TextsContainer[key]:GetScale()
    local settings = texts[settingsKey]
    local text = self.TextsContainer[key]
    text:ClearAllPoints()
    local width = settings.widthLimit * (settings.rotate and (details.layout == "horizontal" and statusWidth or statusHeight) or statusWidth) * scaleModifier / scale
    local height = text:GetLineHeight()
    local xDiff, yDiff = 0, 0
    if settings.rotate then
      xDiff, yDiff = addonTable.Display.CalculateBarTextOffset(settings.anchor[1], width, height)
    end
    text:SetPoint(settings.anchor[1], self.statusBar, settings.anchor[1], settings.anchor[2]/scale + xDiff, settings.anchor[3]/scale + yDiff)
    text:SetWidth(width)
    text:SetRotation(settings.rotate and -math.pi / 2 or 0)
  end
end

function addonTable.Display.CalculateBarTextOffset(point, width, height)
  local top, bottom, left, right = point:match("TOP"), point:match("BOTTOM"), point:match("LEFT"), point:match("RIGHT")
  local x, y = 0, 0
  if left and top then
    x = height
  elseif left and bottom then
    x = - width + height
  elseif right and top then
    x = width
  elseif (not right and not left) and top then
    x = width / 2 + height / 2
  elseif (not right and not left) and bottom then
    x = - width / 2 + height / 2
  elseif (not top and not bottom) and right then
    x = width / 2
  elseif (not top and not bottom) and left then
    x = - width / 2 + height
  elseif (not top and not bottom) and (not left and not right) then
    x = height / 2
  end

  if top then
    y = 0
  elseif bottom then
    y = - height
  else
    y = - height / 2
  end

  return x, y
end

do
  local mapping = {
    ["total"] = Enum.DurationTextBindingProperty.TotalDuration,
    ["elapsed"] = Enum.DurationTextBindingProperty.ElapsedDuration,
    ["remaining"] = Enum.DurationTextBindingProperty.RemainingDuration,
  }
  function addonTable.Display.ConvertDurationDisplayToComponent(label)
    return mapping[label]
  end
end

do
  local spellIDToIndex = {}
  local petTotems = {}
  local totemMonitor = CreateFrame("Frame")
  totemMonitor:RegisterUnitEvent("UNIT_SPELLCAST_SUCCEEDED", "player")
  totemMonitor:RegisterEvent("PLAYER_TOTEM_UPDATE")
  totemMonitor:RegisterEvent("PLAYER_ENTERING_WORLD")

  local class = UnitClassBase("player")
  local queued
  local indexes = {}

  local function ApplySpellRanks(target, spellID, index)
    if addonTable.Constants.IsForever and addonTable.Constants.TotemsRankMapping[spellID] then
      for _, altSpellID in pairs(addonTable.Constants.TotemsRankMapping[spellID]) do
        if target[altSpellID] then
          if tIndexOf(target[altSpellID], index) == nil then
            table.insert(target[altSpellID], index)
            table.sort(target[altSpellID])
          end
        else
          target[altSpellID] = {index}
        end
      end
    end
  end

  local function AddSpellToIndex(target, spellID, index)
    if target[spellID] then
      if tIndexOf(target[spellID], index) == nil then
        table.insert(target[spellID], index)
        table.sort(target[spellID])
      end
    else
      target[spellID] = {index}
    end
    ApplySpellRanks(target, spellID, index)
  end

  local function RemoveSpellsFromIndex(target, index)
    for spellID, indexes in pairs(target) do
      local i = tIndexOf(indexes, index)
      if i ~= nil then
        table.remove(indexes, i)
        if #indexes == 0 then
          target[spellID] = nil
        end
      end
    end
  end

  local petTotemQueued = CreateFrame("Frame")

  totemMonitor:SetScript("OnEvent", function(_, eventName, ...)
    if eventName == "UNIT_SPELLCAST_SUCCEEDED" then
      local _, _, spellID = ...
      local override = addonTable.Constants.TotemTalentOverrides[spellID]
      if override and C_SpellBook.IsSpellKnown(override.talent) then
        petTotems[spellID] = {start = GetTime(), duration = override.duration, spellID = override.visual}
        C_Timer.After(override.duration, function()
          petTotems[spellID] = nil
          petTotemQueued:SetScript("OnUpdate", function()
            addonTable.CallbackRegistry:TriggerEvent("Update.Totems")
          end)
        end)
        petTotemQueued:SetScript("OnUpdate", function()
          addonTable.CallbackRegistry:TriggerEvent("Update.Totems")
        end)
      elseif addonTable.Constants.TotemSpells[spellID] then
        queued = spellID
      end
    elseif eventName == "PLAYER_TOTEM_UPDATE" then
      local newIndex = ...
      if tIndexOf(indexes, newIndex) == nil then
        table.insert(indexes, newIndex)
      end
      totemMonitor:SetScript("OnUpdate", function()
        totemMonitor:SetScript("OnUpdate", nil)
        table.sort(indexes)
        for _, index in ipairs(indexes) do
          RemoveSpellsFromIndex(spellIDToIndex, index)
          if GetTotemDuration(index) ~= nil then
            if queued then
              AddSpellToIndex(spellIDToIndex, queued, index)
              ApplySpellRanks(spellIDToIndex, queued, index)
              queued = addonTable.Constants.TotemSequenceOverrides[queued]
            elseif addonTable.Constants.ProcTotems[class] then
              AddSpellToIndex(spellIDToIndex, addonTable.Constants.ProcTotems[class], index)
            end
          end
          addonTable.CallbackRegistry:TriggerEvent("Update.Totems")
        end
        indexes = {}
      end)
    elseif eventName == "PLAYER_ENTERING_WORLD" then
      local tmp = {}
      for i = 1, 4 do
        local spellID = select(7, GetTotemInfo(i))
        if issecretvalue(spellID) then
          return
        elseif spellID then
          AddSpellToIndex(tmp, spellID, i)
          ApplySpellRanks(tmp, spellID, i)
        end
      end
      spellIDToIndex = tmp
      addonTable.CallbackRegistry:TriggerEvent("Update.Totems")
    end
  end)
  function addonTable.Display.GetTotems()
    return spellIDToIndex
  end
  function addonTable.Display.GetTotemPets()
    return petTotems
  end
end

do
  local index = 0
  local helpful = CreateFrame("AuraContainer", nil, UIParent, "CustomAuraContainerTemplate")
  helpful:SetUnit("player")
  local helpfulPet = CreateFrame("AuraContainer", nil, UIParent, "CustomAuraContainerTemplate")
  helpfulPet:SetUnit("pet")
  local harmful = CreateFrame("AuraContainer", nil, UIParent, "CustomAuraContainerTemplate")
  harmful:SetUnit("target")

  local monitor = CreateFrame("Frame")
  monitor:RegisterUnitEvent("UNIT_FACTION", "player", "target", "pet")
  monitor:RegisterUnitEvent("UNIT_TARGETABLE_CHANGED", "player", "target", "pet")
  monitor:RegisterEvent("PLAYER_TARGET_CHANGED")
  monitor:RegisterEvent("UPDATE_BONUS_ACTIONBAR")
  monitor:RegisterEvent("UPDATE_VEHICLE_ACTIONBAR")
  monitor:RegisterEvent("UPDATE_OVERRIDE_ACTIONBAR")
  monitor:RegisterEvent("PLAYER_ENTERING_WORLD")
  monitor:SetScript("OnEvent", function(_, eventName, data)
    if eventName == "PLAYER_TARGET_CHANGED" then
      harmful:SetEnabled(not UnitCanAssist("player", "target") and UnitExists("target"))
      harmful:UpdateAllAuras()
    elseif eventName == "UNIT_FACTION" or eventName == "UNIT_TARGETABLE_CHANGED" then
      if data == "target" then
        harmful:SetEnabled(not UnitCanAssist("player", "target") and UnitExists("target"))
        harmful:UpdateAllAuras()
      elseif data == "player" then
        helpful:SetEnabled(UnitCanAssist("player", "player"))
        helpful:UpdateAllAuras()
      elseif data == "pet" then
        helpfulPet:SetEnabled(UnitCanAssist("player", "pet"))
        helpfulPet:UpdateAllAuras()
      end
    else
      harmful:UpdateAllAuras()
      helpful:UpdateAllAuras()
      helpfulPet:UpdateAllAuras()
    end
  end)

  function addonTable.Display.GeneratePlayerAuraSlots(selfSettings, targetSettings, playerSourced)
    index = index + 1
    local key = tostring(index)

    return key, helpful:AddAuraSlot(key, playerSourced and "HELPFUL|PLAYER" or "HELPFUL", selfSettings), harmful:AddAuraSlot(key, playerSourced and "HARMFUL|PLAYER" or "HARMFUL", targetSettings), helpfulPet:AddAuraSlot(key, "HELPFUL", selfSettings)
  end

  function addonTable.Display.SetAuraSlotsFilters(key, selfSettings, targetSettings, playerSourced)
    helpful:SetAuraSlotFilterString(key, playerSourced and "HELPFUL|PLAYER" or "HELPFUL")
    helpfulPet:SetAuraSlotFilterString(key, "HELPFUL")
    harmful:SetAuraSlotFilterString(key, playerSourced and "HARMFUL|PLAYER" or "HARMFUL")

    helpful:SetAuraSlotCandidateFilters(key, selfSettings)
    helpfulPet:SetAuraSlotCandidateFilters(key, selfSettings)
    harmful:SetAuraSlotCandidateFilters(key, targetSettings)
  end

  function addonTable.Display.SetAuraSlotsEnabled(key, enabled)
    helpful:SetAuraSlotEnabled(key, enabled)
    helpfulPet:SetAuraSlotEnabled(key, enabled)
    harmful:SetAuraSlotEnabled(key, enabled)
  end
end

do
  local times
  if Enum.PlayerSwingType then
    times = {
      [Enum.PlayerSwingType.OffHand] = C_DurationUtil.CreateDuration(),
      [Enum.PlayerSwingType.Ranged] = C_DurationUtil.CreateDuration(),
      [Enum.PlayerSwingType.MainHand] = C_DurationUtil.CreateDuration(),
    }
  end

  if C_EventUtils.IsEventValid("PLAYER_SWING") then
    local monitor = CreateFrame("Frame")
    local signaller = C_Timer.NewTimedSignalMap(function(kind)
      times[kind]:SetTimeFromStart(0, 0)
      addonTable.CallbackRegistry:TriggerEvent("Update.SwingTimer", kind)
    end)
    monitor:SetScript("OnEvent", function(_, eventName, ...)
      if eventName == "PLAYER_SWING" then
        local duration, kind = ...
        local start = GetTime()
        times[kind]:SetTimeFromStart(start, duration)
        addonTable.CallbackRegistry:TriggerEvent("Update.SwingTimer", kind)
        signaller:CancelSignal(kind)
        signaller:SignalAfter(kind, duration + 0.05)
      end
    end)
    monitor:RegisterEvent("PLAYER_SWING")
  end

  function addonTable.Display.GetSwingDuration(swingType)
    return times[swingType]
  end
end

do
  local frame = CreateFrame("Frame")
  frame:RegisterUnitEvent("UNIT_SPELLCAST_SENT", "player")
  frame:RegisterUnitEvent("UNIT_SPELLCAST_SUCCEEDED", "player")
  frame:RegisterUnitEvent("UNIT_SPELLCAST_FAILED", "player")
  frame:RegisterUnitEvent("UNIT_SPELLCAST_FAILED_QUIET", "player")
  frame:RegisterUnitEvent("UNIT_SPELLCAST_INTERRUPTED", "player")

  local sentSpellID
  frame:SetScript("OnEvent", function(_, eventName, ...)
    if eventName == "UNIT_SPELLCAST_SENT" then
      local _, _, _, spellID = ...
      local costs = C_Spell.GetSpellPowerCost(spellID)
      if costs and #costs > 0 then
        sentSpellID = spellID
        frame:SetScript("OnUpdate", function()
          addonTable.CallbackRegistry:TriggerEvent("Update.SpellQueued", spellID, costs)
          frame:SetScript("OnUpdate", nil)
        end)
      end
    elseif eventName == "UNIT_SPELLCAST_SUCCEEDED" then
      local _, _, spellID = ...
      frame:SetScript("OnUpdate", function()
        addonTable.CallbackRegistry:TriggerEvent("Update.SpellQueued", spellID)
        frame:SetScript("OnUpdate", nil)
      end)
    else
      local _, _, spellID = ...
      if spellID == sentSpellID then
        sentSpellID = nil
        frame:SetScript("OnUpdate", function()
          addonTable.CallbackRegistry:TriggerEvent("Update.SpellQueued", nil)
          frame:SetScript("OnUpdate", nil)
        end)
      end
    end
  end)
end

function addonTable.Display.ModPadding(padding, step)
  if padding == 0 then
    return 0
  end

  return math.max(2, Round(padding / 2 / step)) * 2 * step
end
