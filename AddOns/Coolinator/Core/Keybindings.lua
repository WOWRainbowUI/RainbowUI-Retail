---@class addonTableCoolinator
local addonTable = select(2, ...)

local actionButtons = addonTable.Constants.ActionButtons
local bonusActionButtons = addonTable.Constants.BonusActionButtons

local function GenerateSlots()
  local tbl = CopyTable(actionButtons)
  local _, class = UnitClass("player")
  if class == "WARRIOR" then
    table.insert(tbl, bonusActionButtons[GetShapeshiftForm()])
  elseif class == "DRUID" then
    local form = GetShapeshiftForm()
    if form == 1 then
      table.insert(tbl, 1, bonusActionButtons[3])
    elseif form == 2 then
      table.insert(tbl, 1, bonusActionButtons[1])
    elseif form == 3 then
      table.insert(tbl, bonusActionButtons[2])
    elseif form >= 4 then
      table.insert(tbl, 1, bonusActionButtons[4])
    end
  elseif class == "ROGUE" then
    table.insert(tbl, bonusActionButtons[GetShapeshiftForm()])
  elseif class == "PRIEST" then
    if GetShapeshiftForm() == 1 then
      table.insert(tbl, bonusActionButtons[1])
    end
  end

  return tbl
end

function addonTable.Core.StoreKeyBindings()
  local spellMap = {}
  local itemMap = {}
  local seenBinding = {}
  for _, details in ipairs(GenerateSlots()) do
    for i = 1, details.count do
      local action = details.start + i - 1
      local key1 = GetBindingKey(details.bindingPrefix:format(details.noOffset and action or i))
      if key1 then
        local actionType, id, subType = GetActionInfo(action)
        if subType == "spell" then
          id = C_Spell.GetBaseSpell(id)
        end
        local text
        if key1:match("^BUTTON") then
          text = addonTable.Locales.MOUSE_BUTTON_X:format(key1:match("^BUTTON(.*)"))
        elseif key1:match("^NUMPAD") then
          text = addonTable.Locales.NUMBER_PAD_X:format(key1:match("^NUMPAD(.*)"))
        else
          text = GetBindingText(key1, 1)
        end
        if not seenBinding[text] and actionType then
          if (actionType == "spell" or actionType == "macro" and subType == "spell") and spellMap[id] == nil then
            spellMap[id] = {binding = text, action = action}
          elseif (actionType == "item" or actionType == "macro" and subType == "item") and itemMap[id] == nil then
            itemMap[id] = {binding = text, action = action}
          end
          seenBinding[text] = true
        end
      end
    end
  end

  return {spells = spellMap, items = itemMap}
end
