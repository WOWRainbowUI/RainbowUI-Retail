---@class addonTableCoolinator
local addonTable = select(2, ...)

local function GetColor(rgb, a)
  local color = CreateColorFromRGBHexString(rgb)
  return {r = color.r, g = color.g, b = color.b, a = a}
end

function addonTable.Core.GenerateStackOfAurasFromCDMInfo(info)
  local cdmIDs = {}
  local ids = {}
  if info.linkedSpellID then
    for _, linkedSpellID in ipairs(info.linkedSpellID) do
      local x = addonTable.State.CDM.auraMap[linkedSpellID]
      if x and not cdmIDs[x] then
        cdmIDs[x] = true
        table.insert(ids, linkedSpellID)
      end
    end
  end
  if info.selfAura then
    local originalSpell = addonTable.Core.GetSpellFromCDMInfo(info)
    local baseSpellID = C_Spell.GetBaseSpell(originalSpell)
    local x = addonTable.State.CDM.auraMap[originalSpell]
    if x and not cdmIDs[x] then
      table.insert(ids, originalSpell)
      cdmIDs[x] = true
    end
    x = addonTable.State.CDM.auraMap[baseSpellID]
    if x and not cdmIDs[x] then
      table.insert(ids, baseSpellID)
      cdmIDs[x] = true
    end
  end

  local tmp = {}
  for _, spellID in ipairs(ids) do
    local entry = CopyTable(addonTable.Designer.Defaults.AuraIconActionBar)
    entry.resource.spellID = spellID
    entry.showIcon = true
    entry.preset = "AURA_STACKS"

    table.insert(tmp, entry)
  end

  if #tmp > 0 then
    local entry = CopyTable(addonTable.Designer.Defaults.Stack)
    entry.entries = tmp

    return entry
  end

  return nil
end

--- Copies default CDM layout for current spec
function addonTable.Core.GenerateDefaultCDMLayout()
  local spellEssential = C_CooldownViewer.GetCooldownViewerCategorySet(Enum.CooldownViewerCategory.Essential, true)
  local spellUtility = C_CooldownViewer.GetCooldownViewerCategorySet(Enum.CooldownViewerCategory.Utility, true)

  local auraTracked = C_CooldownViewer.GetCooldownViewerCategorySet(Enum.CooldownViewerCategory.TrackedBuff, true)
  local auraBars = C_CooldownViewer.GetCooldownViewerCategorySet(Enum.CooldownViewerCategory.TrackedBar, true)

  spellEssential = tFilter(spellEssential, function(id) return C_CooldownViewer.GetCooldownViewerCooldownInfo(id).flags ~= Enum.CooldownSetSpellFlags.HideByDefault end, true)
  spellUtility = tFilter(spellUtility, function(id) return C_CooldownViewer.GetCooldownViewerCooldownInfo(id).flags ~= Enum.CooldownSetSpellFlags.HideByDefault end, true)

  auraTracked = tFilter(auraTracked, function(id)
    local flags = C_CooldownViewer.GetCooldownViewerCooldownInfo(id).flags
    return bit.band(Enum.CooldownSetSpellFlags.HideByDefault, flags) == 0
  end, true)
  auraBars = tFilter(auraBars, function(id)
    local flags = C_CooldownViewer.GetCooldownViewerCooldownInfo(id).flags
    return bit.band(Enum.CooldownSetSpellFlags.HideByDefault, flags) == 0
  end, true)

  local result = {
    kind = "group",
    layout = "vertical",
    anchor = {"BOTTOM", "UIParent", "BOTTOM", 0, 200},
    preset = "DEFAULT",
    padding = 0.2,
    alpha = 1,
    scale = 1,
    alignment = "CENTER",
    visibility = {},
    entries = {
      {
        kind = "group",
        layout = "horizontal",
        direction = "right",
        padding = 0.1,
        alpha = 1,
        scale = 0.8,
        preset = "UTILITY",
        alignment = "CENTER",
        entries = {},
        visibility = {},
      },
      {
        kind = "group",
        layout = "horizontal",
        direction = "right",
        padding = 0.1,
        alpha = 1,
        scale = 1.25,
        preset = "ESSENTIAL",
        alignment = "CENTER",
        entries = {},
        visibility = {},
      },
      {
        kind = "group",
        layout = "horizontal",
        direction = "right",
        padding = 0.1,
        alpha = 1,
        scale = 1,
        preset = "AURAS",
        alignment = "CENTER",
        entries = {},
        visibility = {},
      },
    }
  }

  local seen = {}

  if addonTable.Constants.IsForever then
    local rankData = addonTable.Data.Spells[UnitClassBase("player")]
    for _, entry in ipairs(rankData) do
      for index, spellID in ipairs(entry.spells) do
        if index ~= 1 then
          seen[spellID] = true
        end
      end
    end
  end
  local auraSeen = CopyTable(seen)

  for _, id in ipairs(spellUtility) do
    local info = C_CooldownViewer.GetCooldownViewerCooldownInfo(id)
    local spellID = addonTable.Core.GetSpellFromCDMInfo(info)
    spellID = spellID and C_Spell.GetBaseSpell(spellID)
    if spellID and not seen[spellID] then
      local auras = addonTable.Core.GenerateStackOfAurasFromCDMInfo(info)
      local entry = CopyTable(addonTable.Designer.Defaults.AbilityIcon)
      entry.preset = "UTILITY"
      entry.resource.spellID = spellID
      if auras then
        table.insert(auras.entries, 1, entry)
        entry = auras
      end
      table.insert(result.entries[1].entries, entry)
      seen[spellID] = true
    end
  end

  for _, id in ipairs(spellEssential) do
    local info = C_CooldownViewer.GetCooldownViewerCooldownInfo(id)
    local spellID = addonTable.Core.GetSpellFromCDMInfo(info)
    spellID = spellID and C_Spell.GetBaseSpell(spellID)
    if spellID and not seen[spellID] then
      local auras = addonTable.Core.GenerateStackOfAurasFromCDMInfo(info)
      local entry = CopyTable(addonTable.Designer.Defaults.AbilityIcon)
      entry.preset = "ESSENTIAL"
      entry.resource.spellID = spellID
      if auras then
        table.insert(auras.entries, 1, entry)
        entry = auras
      end
      table.insert(result.entries[2].entries, entry)
      seen[spellID] = true
    end
  end

  for _, id in ipairs(auraTracked) do
    local entry = CopyTable(addonTable.Designer.Defaults.AuraIcon)
    entry.preset = "AURA"
    local spellID = addonTable.Core.GetSpellFromCDMInfo(C_CooldownViewer.GetCooldownViewerCooldownInfo(id))
    if spellID and not auraSeen[spellID] then
      entry.resource.spellID = spellID
      table.insert(result.entries[3].entries, entry)
    end
  end

  local barGroups = {
    kind = "group",
    layout = "vertical",
    padding = 0.2,
    alpha = 1,
    alignment = "CENTER",
    scale = 1,
    preset = "AURA_BARS",
    entries = {
    },
    visibility = {},
  }
  for _, id in ipairs(auraBars) do
    local entry = CopyTable(addonTable.Designer.Defaults.AuraBar)
    entry.preset = "DEFAULT"
    local spellID = addonTable.Core.GetSpellFromCDMInfo(C_CooldownViewer.GetCooldownViewerCooldownInfo(id))
    if spellID and not auraSeen[spellID] then
      entry.resource.spellID = spellID
      table.insert(barGroups.entries, entry)
    end
  end

  table.insert(result.entries, barGroups)

  local final = {
    kind = "group",
    version = addonTable.Constants.CurrentLayoutVersion,
    layout = "standalone",
    entries = {
      result
    },
  }
  addonTable.Core.GeneratePresetsFromDesign(final, false)
  addonTable.Core.RemoveDeadGroups(final)
  return final
end

--- Copies default CDM layout for current spec
function addonTable.Core.GenerateDefaultActionBarAuras()
  local allAbilities = C_CooldownViewer.GetCooldownViewerCategorySet(Enum.CooldownViewerCategory.Essential, true)
  tAppendAll(allAbilities, C_CooldownViewer.GetCooldownViewerCategorySet(Enum.CooldownViewerCategory.Utility, true))

  local allAuras = C_CooldownViewer.GetCooldownViewerCategorySet(Enum.CooldownViewerCategory.TrackedBar)
  tAppendAll(allAuras, C_CooldownViewer.GetCooldownViewerCategorySet(Enum.CooldownViewerCategory.TrackedBuff))

  local auraCheck = {}
  for _, id in ipairs(allAuras) do
    local spellID = addonTable.Core.GetSpellFromCDMInfo(C_CooldownViewer.GetCooldownViewerCooldownInfo(id))
    auraCheck[spellID] = id
    spellID = C_Spell.GetBaseSpell(spellID)
    auraCheck[spellID] = id
  end

  for _, id in ipairs(addonTable.Core.GetAllAuras()) do
    auraCheck[id] = true
  end

  local default = addonTable.Designer.Defaults.AuraIconActionBar
  local stack = addonTable.Designer.Defaults.Stack

  local result = {
    kind = "actionBars",
    version = addonTable.Constants.CurrentLayoutVersion,

    mapping ={
      ability = {},
      item = {},
      equipment = {},
    },
  }

  for _, id in ipairs(allAbilities) do
    local info = C_CooldownViewer.GetCooldownViewerCooldownInfo(id)
    if info.selfAura then
      local seen = {}
      local seenIDs = {}
      local applicableAuras = {}
      if info.linkedSpellIDs then
        for _, spellID in ipairs(info.linkedSpellIDs) do
          if auraCheck[spellID] and not seenIDs[auraCheck[spellID]] and not seen[spellID] then
            seen[spellID] = true
            seenIDs[auraCheck[spellID]] = true
            table.insert(applicableAuras, spellID)
            break
          end
        end
      end

      local originalSpell = addonTable.Core.GetSpellFromCDMInfo(info)
      local baseSpellID = C_Spell.GetBaseSpell(originalSpell)

      if auraCheck[baseSpellID] and tIndexOf(applicableAuras, baseSpellID) == nil and not seen[baseSpellID] then
        seen[baseSpellID] = true
        table.insert(applicableAuras, baseSpellID)
      end
      if auraCheck[originalSpell] and tIndexOf(applicableAuras, originalSpell) == nil and not seen[originalSpell] then
        seen[originalSpell] = true
        table.insert(applicableAuras, originalSpell)
      end

      if #applicableAuras > 1 then
        local details = CopyTable(stack)
        for _, spellID in ipairs(applicableAuras) do
          if not seen[spellID] then
            local auraDetails = CopyTable(default)
            auraDetails.resource.spellID = spellID
            table.insert(details.entries, auraDetails)
            seen[spellID] = true
            for _, auraID in ipairs(addonTable.Utilities.GetAltAuras(spellID) or {}) do
              seen[auraID] = true
            end
          end
        end
        result.mapping.ability[baseSpellID] = details
      elseif #applicableAuras == 1 then
        local details = CopyTable(default)
        details.resource.spellID = applicableAuras[1]
        result.mapping.ability[baseSpellID] = details
      end
    end
  end

  for key, mapping in pairs(result.mapping) do
    for _, details in pairs(mapping) do
      addonTable.Core.GeneratePresetsFromDesign({entries = {details}}, false)
      addonTable.Core.ApplyPresets({entries = {details}})
    end
  end

  return result
end
