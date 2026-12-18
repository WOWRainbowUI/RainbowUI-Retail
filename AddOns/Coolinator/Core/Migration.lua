---@class addonTableCoolinator
local addonTable = select(2, ...)

local function GetColor(rgb, a)
  local color = CreateColorFromRGBHexString(rgb)
  return {r = color.r, g = color.g, b = color.b, a = a}
end

local function AddAlignment(group)
  if group.kind == "group" then
    if group.layout ~= "standalone" then
      group.alignment = "CENTER"
    end
    for _, entry in ipairs(group.entries) do
      AddAlignment(entry)
    end
  end
end

function addonTable.Core.RemoveDeadGroups(group)
  for i = #group.entries, 1, -1 do
    local entry = group.entries[i]
    if entry.kind == "group" then
      addonTable.Core.RemoveDeadGroups(entry)
      if #entry.entries == 0 then
        table.remove(group.entries, i)
      end
    end
  end
end

local function AddStylev3(group)
  for i = #group.entries, 1, -1 do
    local entry = group.entries[i]
    if entry.kind == "group" then
      AddStylev3(entry)
    elseif entry.kind == "icon" then
      entry.style = "blizzard"
    end
  end
end

local function UseBaseSpellsv4(group)
  for i = #group.entries, 1, -1 do
    local entry = group.entries[i]
    if entry.kind == "group" then
      UseBaseSpellsv4(entry)
    elseif entry.kind == "icon" and entry.resource.kind == "ability" then
      entry.resource.spellID = C_Spell.GetBaseSpell(entry.resource.spellID)
    elseif entry.kind == "icon" and entry.resource.kind == "aura" then
      entry.resource.spellID = C_Spell.GetBaseSpell(entry.resource.spellID)
    end
  end
end

local function Textsv6(group)
  for i = #group.entries, 1, -1 do
    local entry = group.entries[i]
    if entry.kind == "group" then
      Textsv6(entry)
    elseif entry.kind == "icon" then
      entry.showTooltips = true
      entry.texts = {
        cooldown = {
          anchor = {},
          scale = Round(14/12 * 100) / 100,
          color = GetColor("FFFFFF"),
          visible = true,
          showFractions = false,
        },
        count = {
          anchor = {"BOTTOMLEFT", -2, -2},
          scale = Round(11/12 * 100) / 100,
          color = GetColor("FFFFFF"),
          visible = true,
        }
      }
    end
  end
end

local function Textsv7(group)
  for i = #group.entries, 1, -1 do
    local entry = group.entries[i]
    if entry.kind == "group" then
      Textsv7(entry)
    elseif entry.kind == "icon" then
      entry.showTooltips = nil
      entry.texts.keybinding = {
        anchor = {"TOPRIGHT", 18, 18},
        scale = Round(13/12 * 100) / 100,
        color = GetColor("b3b3b3"),
        visible = true,
        widthLimit = 0.8,
      }
      entry.texts.count = {
        anchor = {"BOTTOMRIGHT", 18, -18},
        scale = 1,
        color = GetColor("ffffff"),
        visible = true,
        widthLimit = 0.8,
      }
      entry.texts.cooldown = {
        anchor = {},
        scale = Round(20/12 * 100) / 100,
        color = GetColor("FFFFFF"),
        visible = true,
        showFractions = false,
        widthLimit = 0.9,
      }
    end
  end
end

local function Iconsv9(group)
  for i = #group.entries, 1, -1 do
    local entry = group.entries[i]
    if entry.kind == "group" then
      Iconsv9(entry)
    elseif entry.kind == "icon" then
      if entry.resource.kind == "ability" then
        entry.desaturateCooldown = false
      end
      entry.showSwipe = true
    end
  end
end

local function Iconsv10(group)
  for i = #group.entries, 1, -1 do
    local entry = group.entries[i]
    if entry.kind == "group" then
      Iconsv10(entry)
    elseif entry.kind == "icon" then
      entry.showIcon = not entry.textsOnly
      entry.showSwipe = not entry.textsOnly
      entry.textsOnly = nil
    end
  end
end

local function Iconsv11(group)
  for i = #group.entries, 1, -1 do
    local entry = group.entries[i]
    if entry.kind == "group" then
      Iconsv11(entry)
    elseif entry.kind == "bar" and entry.resource.kind == "class" then
      entry.icon = nil
    end
  end
end

local function FuryPainv12(group)
  for i = #group.entries, 1, -1 do
    local entry = group.entries[i]
    if entry.kind == "group" and entry.entries then
      FuryPainv12(entry)
    elseif entry.kind == "bar" and entry.resource and entry.resource.kind == "class" and entry.resource.resource == "pain" then
      entry.resource.resource = "fury"
    end
  end
end

local function BarTextsv13(group)
  local barTexts = {
    name = {
      anchor = {"LEFT", 8, 0},
      scale = Round(10/12 * 100) / 100,
      color = GetColor("cfcfcf"),
      visible = true,
      widthLimit = 0.6,
      display = {"elapsed", "duration"}, -- elapsed/remaining and duration, with duration being optional
    },
    duration = {
      anchor = {"RIGHT", -8, 0},
      scale = Round(10/12 * 100) / 100,
      color = GetColor("cfcfcf"),
      visible = true,
      showFractions = false,
      widthLimit = 0.4,
    }
  }

  for i = #group.entries, 1, -1 do
    local entry = group.entries[i]
    if entry.kind == "group" then
      BarTextsv13(entry)
    elseif entry.kind == "bar" and (entry.resource.kind == "ability" or entry.resource.kind == "aura") and not entry.texts then
      entry.texts = CopyTable(barTexts)
    end
  end
end

local function Iconsv14(group)
  for i = #group.entries, 1, -1 do
    local entry = group.entries[i]
    if entry.kind == "group" then
      Iconsv14(entry)
    elseif entry.kind == "icon" then
      if entry.resource.kind == "ability" then
        entry.hideCooldown = false
      end
    end
  end
end

local function Runesv15(group)
  for i = #group.entries, 1, -1 do
    local entry = group.entries[i]
    if entry.kind == "group" then
      Runesv15(entry)
    elseif entry.kind == "bar" and entry.resource.kind == "class" and entry.resource.resource == "runes" then
      entry.foreground.readyColor = CopyTable(entry.foreground.color)
    end
  end
end

local function ClassValuev16(group)
  local resources = {
    ["energy"] = true,
    ["mana"] = true,
    ["rage"] = true,
    ["runic-power"] = true,
    ["fury"] = true,
    ["focus"] = true,
    ["insanity"] = true,
    ["lunar-power"] = true,
    ["maelstrom"] = true,
  }
  local valueBarTexts = {
    value = {
      anchor = {"CENTER", 0, 0},
      scale = 1.1,
      color = GetColor("b3b3b3"),
      visible = false,
      widthLimit = 0.8,
    },
  }

  for i = #group.entries, 1, -1 do
    local entry = group.entries[i]
    if entry.kind == "group" then
      ClassValuev16(entry)
    elseif entry.kind == "bar" and entry.resource.kind == "class" and resources[entry.resource.resource] then
      entry.texts = CopyTable(valueBarTexts)
    end
  end
end

local function Swipev18(group)
  for i = #group.entries, 1, -1 do
    local entry = group.entries[i]
    if entry.kind == "group" or entry.kind == "stack" then
      Swipev18(entry)
    elseif entry.kind == "icon" then
      entry.swipeColor = GetColor("000000", 0.8)
      entry.reverse = false
    end
  end
end

local function Hidev19(group)
  for i = #group.entries, 1, -1 do
    local entry = group.entries[i]
    if entry.kind == "group" or entry.kind == "stack" then
      Hidev19(entry)
    elseif entry.kind == "icon" and (entry.resource.kind ~= "aura") then
      entry.hideReady = false
      entry.hideCooldown = entry.hideCooldown or false
      entry.desaturateCooldown = entry.desaturateCooldown or false
    end
  end
end

local function CastBarDurationv20(group)
  for i = #group.entries, 1, -1 do
    local entry = group.entries[i]
    if entry.kind == "group" or entry.kind == "stack" then
      CastBarDurationv20(entry)
    elseif entry.kind == "bar" and entry.resource.kind == "cast" then
      entry.texts.duration.display = {"elapsed"}
      entry.texts.duration.showFractions = true
    elseif entry.kind == "bar" and (entry.resource.kind == "aura" or entry.resource.kind == "ability") then
      entry.texts.duration.display = {"remaining"}
      entry.texts.duration.showFractions = false
    end
  end
end

local function GroupVisibilityv21(group)
  for i = #group.entries, 1, -1 do
    local entry = group.entries[i]
    if entry.kind == "group" then
      entry.visibility = {}
      GroupVisibilityv21(entry)
    end
  end
end

local function Iconsv22(group)
  for i = #group.entries, 1, -1 do
    local entry = group.entries[i]
    if entry.kind == "group" or entry.kind == "stack" then
      Iconsv22(entry)
    elseif entry.kind == "icon" then
      if entry.resource.kind == "ability" then
        if entry.hideCooldown then
          entry.whenCooldown = "hide"
        elseif entry.desaturateCooldown then
          entry.whenCooldown = "desaturate"
        else
          entry.whenCooldown = "none"
        end
        entry.hideCooldown = nil
        entry.desaturateCooldown = nil

        if entry.hideReady then
          entry.whenReady = "hide"
        else
          entry.whenReady = "none"
        end
        entry.hideReady = nil
        entry.glowColor = GetColor("ffe114")
        entry.glowReverse = false
      elseif entry.resource.kind == "aura" then
        entry.whenActive = "none"
        entry.whenInactive = "hide"
        entry.glowColor = GetColor("ffe114")
        entry.glowReverse = false
      end
    end
  end
end

local function Iconsv23(group)
  for i = #group.entries, 1, -1 do
    local entry = group.entries[i]
    if entry.kind == "group" or entry.kind == "stack" then
      Iconsv23(entry)
    elseif entry.kind == "icon" then
      if entry.resource.kind == "equipment" or entry.resource.kind == "item" then
        if entry.hideCooldown then
          entry.whenCooldown = "hide"
        elseif entry.desaturateCooldown then
          entry.whenCooldown = "desaturate"
        else
          entry.whenCooldown = "none"
        end
        entry.hideCooldown = nil
        entry.desaturateCooldown = nil

        if entry.hideReady then
          entry.whenReady = "hide"
        else
          entry.whenReady = "none"
        end
        entry.hideReady = nil
        entry.glowColor = GetColor("ffe114")
        entry.glowReverse = false
      elseif entry.resource.kind == "aura" then
        entry.whenActive = "none"
        entry.whenInactive = "hide"
        entry.glowColor = GetColor("ffe114")
        entry.glowReverse = false
      end
    end
  end
end

local function Iconsv24(group)
  for i = #group.entries, 1, -1 do
    local entry = group.entries[i]
    if entry.kind == "group" or entry.kind == "stack" then
      Iconsv24(entry)
    elseif entry.kind == "icon" then
      if entry.resource.kind == "ability" then
        entry.showRange = true
      end
    end
  end
end

local function Iconsv25(group)
  for i = #group.entries, 1, -1 do
    local entry = group.entries[i]
    if entry.kind == "group" or entry.kind == "stack" then
      Iconsv25(entry)
    elseif entry.kind == "icon" then
      if entry.resource.kind == "aura" then
        entry.showPandemic = true
        entry.pandemicColor = GetColor("ff3030")
      end
    end
  end
end

local function Combov26(group)
  for i = #group.entries, 1, -1 do
    local entry = group.entries[i]
    if entry.kind == "group" or entry.kind == "stack" then
      Combov26(entry)
    elseif entry.kind == "bar" then
      if entry.resource.kind == "class" and entry.resource.resource == "combo-points" then
        entry.foreground.chargedColor = GetColor("55aaff")
        entry.border.chargedColor = CopyTable(entry.border.readyColor)
      end
    end
  end
end

local function Iconsv27(group)
  for i = #group.entries, 1, -1 do
    local entry = group.entries[i]
    if entry.kind == "group" or entry.kind == "stack" then
      Iconsv27(entry)
    elseif entry.kind == "icon" and (entry.resource.kind == "aura" or entry.resource.kind == "auraMissing") then
      entry.playerSourced = true
    elseif entry.kind == "bar" and (entry.resource.kind == "aura" or entry.resource.kind == "auraStacks" or entry.resource.kind == "auraStackPip") then
      entry.playerSourced = true
    end
  end
end

local function Iconsv28(group)
  for i = #group.entries, 1, -1 do
    local entry = group.entries[i]
    if entry.kind == "group" or entry.kind == "stack" then
      Iconsv27(entry)
    elseif entry.kind == "icon" and (entry.resource.kind == "ability" or entry.resource.kind == "item" or entry.resource.kind == "equipment") then
      entry.whenResources = "none"
    end
  end
end

local function MouseMediav29(group)
  local function Convert(asset)
    return asset:gsub("^Platy: ", "MM: "):gsub("^Cooli: ", "MM: ")
  end
  for i = #group.entries, 1, -1 do
    local entry = group.entries[i]
    if entry.kind == "group" or entry.kind == "stack" then
      MouseMediav29(entry)
    elseif entry.kind == "bar" then
      entry.background.asset = Convert(entry.background.asset)
      entry.foreground.asset = Convert(entry.foreground.asset)
      entry.border.asset = Convert(entry.border.asset)
    end
  end
end

local function Iconsv30(group)
  for i = #group.entries, 1, -1 do
    local entry = group.entries[i]
    if entry.kind == "group" or entry.kind == "stack" then
      Iconsv27(entry)
    elseif entry.kind == "icon" and (entry.resource.kind == "aura") then
      entry.harmfulTypeBorder = true
    end
  end
end

local function IndexMissingv32(group)
  for i = #group.entries, 1, -1 do
    local entry = group.entries[i]
    if entry.kind == "group" or entry.kind == "stack" then
      IndexMissingv32(entry)
    elseif entry.resource and entry.resource.kind:match("^aura") then
      entry.index = entry.index or 1
    end
  end
end

local function Iconsv33(group)
  for i = #group.entries, 1, -1 do
    local entry = group.entries[i]
    if entry.kind == "group" or entry.kind == "stack" then
      Iconsv27(entry)
    elseif entry.kind == "icon" then
      if entry.resource.kind == "ability" or entry.resource.kind == "auraMissing" or entry.resource.kind == "equipment" or entry.resource.kind == "item" then
        entry.tintColor = GetColor("000000", 0.5)
      end
      if entry.resource.kind == "ability" and entry.whenResources == "none" then
        entry.whenResources = "tint"
      end
    end
  end
end

local function ClassCostOverlayv34(group)
  local compatible = {
    ["rage"] = true,
    ["energy"] = true,
    ["mana"] = true,
    ["runic-power"] = true,
    ["fury"] = true,
    ["focus"] = true,
    ["insanity"] = true,
    ["lunar-power"] = true,
    ["maelstrom"] = true,
    ["astral-power"] = true,
  }
  for i = #group.entries, 1, -1 do
    local entry = group.entries[i]
    if entry.kind == "group" or entry.kind == "stack" then
      ClassCostOverlayv34(entry)
    elseif entry.kind == "bar" and entry.resource.kind == "class" and compatible[entry.resource.resource] then
      entry.costOverlay = entry.costOverlay or {
        color = {r = 0.2, g = 0.2, b = 0.2, a = 0.6},
        show = true,
      }
    end
  end
end

local function ClassTicksOverlayv35(group)
  local compatible = {
    ["rage"] = true,
    ["energy"] = true,
    ["mana"] = true,
    ["runic-power"] = true,
    ["fury"] = true,
    ["focus"] = true,
    ["insanity"] = true,
    ["lunar-power"] = true,
    ["maelstrom"] = true,
    ["astral-power"] = true,
  }
  for i = #group.entries, 1, -1 do
    local entry = group.entries[i]
    if entry.kind == "group" or entry.kind == "stack" then
      ClassTicksOverlayv35(entry)
    elseif entry.kind == "bar" and entry.resource.kind == "class" and compatible[entry.resource.resource] then
      local borderColor = CopyTable(entry.border.color)
      borderColor.a = 0.8
      entry.resource.ticks = {
        {spellID = nil},
        {spellID = nil},
        {spellID = nil},
      }
      entry.ticksOverlay = {
        {
          show = false,
          color = CopyTable(borderColor),
          width = 2,
        },
        {
          show = false,
          color = CopyTable(borderColor),
          width = 2,
        },
        {
          show = false,
          color = CopyTable(borderColor),
          width = 2,
        },
      }
    end
  end
end

local function ClassThresholdsMorev36(group)
  local compatible = {
    ["rage"] = true,
    ["energy"] = true,
    ["mana"] = true,
    ["runic-power"] = true,
    ["fury"] = true,
    ["focus"] = true,
    ["insanity"] = true,
    ["lunar-power"] = true,
    ["maelstrom"] = true,
    ["astral-power"] = true,
  }
  for i = #group.entries, 1, -1 do
    local entry = group.entries[i]
    if entry.kind == "group" or entry.kind == "stack" then
      ClassThresholdsMorev36(entry)
    elseif entry.kind == "bar" and entry.resource.kind == "class" and compatible[entry.resource.resource] then
      while #entry.thresholdColors < 6 do
        table.insert(entry.thresholdColors, {limit = 1, color = GetColor("FFFFFF")})
      end
    end
  end
end

local function MissingVisibilityv37(group)
  for i = #group.entries, 1, -1 do
    local entry = group.entries[i]
    if entry.kind == "group" then
      entry.visibility = entry.visibility or {}
    end
    if entry.kind == "group" or entry.kind == "stack" then
      MissingVisibilityv37(entry)
    end
  end
end

local function FixScalev38(group)
  if not group.actionBars and group.kind ~= "stack" then
    return
  end
  for i = #group.entries, 1, -1 do
    local entry = group.entries[i]
    if entry.kind == "icon" or entry.kind == "stack" then
      entry.scale = 1
    end
    if entry.kind == "stack" then
      FixScalev38(entry)
    end
  end
end

local function CastDelayedv39(group)
  for i = #group.entries, 1, -1 do
    local entry = group.entries[i]
    if entry.kind == "bar" and entry.resource.kind == "cast" then
      entry.colors.delayed = GetColor("a80f12")
      entry.showDelayedFlash = true
    end
    if entry.kind == "group" or entry.kind == "stack" then
      CastDelayedv39(entry)
    end
  end
end

local function GroupFadeAlphav40(group)
  for i = #group.entries, 1, -1 do
    local entry = group.entries[i]
    if entry.kind == "group" then
      entry.fadeAlpha = entry.fadeAlpha or 0.5
    end
    if entry.kind == "group" or entry.kind == "stack" then
      GroupFadeAlphav40(entry)
    end
  end
end

local function KeepAbilityBarv41(group)
  for i = #group.entries, 1, -1 do
    local entry = group.entries[i]
    if entry.kind == "bar" and entry.resource.kind == "ability" then
      entry.keepVisible = false
      entry.foreground.readyColor = GetColor("00e5e5")
    end
    if entry.kind == "group" or entry.kind == "stack" then
      KeepAbilityBarv41(entry)
    end
  end
end

local function ProgressStylev42(group)
  for i = #group.entries, 1, -1 do
    local entry = group.entries[i]
    if entry.kind == "bar" and (entry.resource.kind == "ability" or entry.resource.kind == "aura") then
      entry.progressStyle = "empty"
    elseif entry.kind == "bar" and (entry.resource.kind == "swing" or entry.resource.kind == "cast") then
      entry.progressStyle = "fill"
    end
    if entry.kind == "group" or entry.kind == "stack" then
      ProgressStylev42(entry)
    end
  end
end

local function ExactAurav43(group)
  for i = #group.entries, 1, -1 do
    local entry = group.entries[i]
    if entry.kind == "icon" and (entry.kind == "aura" or entry.kind == "auraMissing") then
      entry.resource.exact = false
    end
    if entry.kind == "bar" and (entry.kind == "aura" or entry.kind == "auraStacks" or entry.kind == "auraStackPip") then
      entry.resource.exact = false
    end
    if entry.kind == "group" or entry.kind == "stack" then
      ExactAurav43(entry)
    end
  end
end

local function OutlineCooldownv44(group)
  for i = #group.entries, 1, -1 do
    local entry = group.entries[i]
    if entry.kind == "icon" and (entry.kind ~= "auraMissing") then
      entry.outline = entry.preset == "ACTION_BAR"
    end
    if entry.kind == "group" or entry.kind == "stack" then
      OutlineCooldownv44(entry)
    end
  end
end

local steps = {
  AddAlignment,
  addonTable.Core.RemoveDeadGroups,
  AddStylev3,
  UseBaseSpellsv4,
  UseBaseSpellsv4,
  Textsv6,
  Textsv7,
  Textsv7,
  Iconsv9,
  Iconsv10,
  Iconsv11,
  FuryPainv12,
  BarTextsv13,
  Iconsv14,
  Runesv15,
  Runesv15,
  ClassValuev16,
  BarTextsv13,
  Swipev18,
  Hidev19,
  CastBarDurationv20,
  GroupVisibilityv21,
  Iconsv22,
  Iconsv22,
  Iconsv23,
  Iconsv24,
  Iconsv24,
  Iconsv25,
  Combov26,
  Combov26,
  Iconsv27,
  Iconsv28,
  MouseMediav29,
  Iconsv30,
  IndexMissingv32,
  IndexMissingv32,
  IndexMissingv32,
  Iconsv33,
  Iconsv33,
  Iconsv33,
  IndexMissingv32,
  ClassCostOverlayv34,
  ClassTicksOverlayv35,
  ClassThresholdsMorev36,
  MissingVisibilityv37,
  ClassCostOverlayv34,
  FixScalev38,
  FixScalev38,
  CastDelayedv39,
  GroupFadeAlphav40,
  GroupFadeAlphav40,
  ClassThresholdsMorev36,
  KeepAbilityBarv41,
  ProgressStylev42,
  ExactAurav43,
  OutlineCooldownv44,
}
addonTable.Constants.CurrentLayoutVersion = #steps

function addonTable.Core.UpgradeDesign(design)
  if not design.version then
    design.version = 0
  end
  for index, callback in ipairs(steps) do
    if design.version < index then
      callback(design)
    end
  end
  design.version = #steps
end

function addonTable.Core.MigrateSettings()
  addonTable.Core.AutoGenerateLayout()
  addonTable.Core.AutoGenerateActionBarsLayout()

  for specID, specDetails in pairs(addonTable.Config.Get(addonTable.Config.Options.DESIGNS)) do
    for label, design in pairs(specDetails) do
      addonTable.Core.UpgradeDesign(design)
    end
  end

  for specID, specDetails in pairs(addonTable.Config.Get(addonTable.Config.Options.ACTION_BARS)) do
    for label, design in pairs(specDetails) do
      local group = CopyTable(addonTable.Designer.Defaults.Group)
      group.version = design.version
      group.actionBars = true
      for _, details in pairs(design.mapping.ability) do
        table.insert(group.entries, details)
      end
      for _, details in pairs(design.mapping.item) do
        table.insert(group.entries, details)
      end
      addonTable.Core.UpgradeDesign(group)
      design.version = group.version
    end
  end

  local presets = addonTable.Config.Get(addonTable.Config.Options.PRESETS)
  if presets.migrated == nil or presets.migrated < 2 then
    addonTable.Config.Set(addonTable.Config.Options.PRESETS, {})
    for specID, specDetails in pairs(addonTable.Config.Get(addonTable.Config.Options.DESIGNS)) do
      for label, design in pairs(specDetails) do
        addonTable.Core.GeneratePresetsFromDesign(design)
      end
    end
    presets = addonTable.Config.Get(addonTable.Config.Options.PRESETS)
    presets.migrated = 2
  end
  local presetsGrouped = addonTable.Core.GetPresetsGrouped(presets)
  if presetsGrouped.version < 48 and presets["icon"] and presets["aura"] and presets["aura"]["ACTION_BAR"] then
    presets["icon"]["aura"]["ACTION_BAR"].scale = 1
  end
  addonTable.Core.UpgradeDesign(presetsGrouped)
  presets.version = presetsGrouped.version
end
