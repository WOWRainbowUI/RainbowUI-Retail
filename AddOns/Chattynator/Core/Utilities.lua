---@class addonTableChattynator
local addonTable = select(2, ...)

function addonTable.Utilities.Message(text)
  addonTable.Messages:SetIncomingType({type = "ADDON", event = "NONE", source = "CHATTYNATOR"})
  addonTable.Messages:AddMessage("|cffea7ed8" .. addonTable.Locales.CHATTYNATOR .. "|r: " .. text)
end

function addonTable.Utilities.GetSV(key)
  return addonTable[key] or _G[key]
end

function addonTable.Utilities.SetSV(key, data)
  if addonTable[key] or addonTable.Constants.IsPrivateSVs then
    addonTable[key] = data
  else
    _G[key] = data
  end
end
