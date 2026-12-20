---@class addonTableBaganator
local addonTable = select(2, ...)
local disenchant = 13262

addonTable.Compatibility.LockingContext = {}

local frame = CreateFrame("Frame")
frame:RegisterUnitEvent("CURRENT_SPELL_CAST_CHANGED")
frame:RegisterUnitEvent("DELETE_ITEM_CONFIRM")

local contexts = {
  [Enum.PlayerInteractionType.Auctioneer] = "Auctioneer",
  [Enum.PlayerInteractionType.Merchant] = "Merchant",
  [Enum.PlayerInteractionType.MailInfo] = "MailInfo",
  [Enum.PlayerInteractionType.GuildBanker] = "GuildBanker",
  [Enum.PlayerInteractionType.ScrappingMachine] = "ScrappingMachine",
  [Enum.PlayerInteractionType.Banker] = "Banker",
  [Enum.PlayerInteractionType.AccountBanker] = "WarbandBankStandalone",
  [Enum.PlayerInteractionType.TradePartner] = "Trade",
  [Enum.PlayerInteractionType.Vendor] = "Vendor",
}

frame:RegisterEvent("PLAYER_INTERACTION_MANAGER_FRAME_SHOW")
frame:RegisterEvent("PLAYER_INTERACTION_MANAGER_FRAME_HIDE")

frame:SetScript("OnEvent", function(_, eventName, data, _, spellID)
  if eventName == "CURRENT_SPELL_CAST_CHANGED" then
    if data or not SpellCanTargetItem() and addonTable.Compatibility.LockingContext["Disenchant"] then
      addonTable.Compatibility.LockingContext["Disenchant"] = nil
      addonTable.CallbackRegistry:TriggerEvent("ItemLockUpdate")
    elseif C_Spell.GetTargetSpellID and C_Spell.GetTargetSpellID() == disenchant then
      addonTable.Compatibility.LockingContext["Disenchant"] = true
      addonTable.CallbackRegistry:TriggerEvent("ItemLockUpdate")
    end
  elseif eventName == "UNIT_SPELLCAST_SUCCEEDED" or eventName == "UNIT_SPELLCAST_FAILED" or eventName == "UNIT_SPELLCAST_FAILED_QUIET" then
    if addonTable.Compatibility.LockingContext["Disenchanting"] then
      addonTable.Compatibility.LockingContext["Disenchanting"] = nil
      addonTable.CallbackRegistry:TriggerEvent("ItemLockUpdate")
    end
  elseif eventName == "PLAYER_INTERACTION_MANAGER_FRAME_SHOW" and contexts[data] then
    addonTable.Compatibility.LockingContext[contexts[data]] = true
    addonTable.CallbackRegistry:TriggerEvent("ItemLockUpdate")
  elseif eventName == "PLAYER_INTERACTION_MANAGER_FRAME_HIDE" and contexts[data] then
    if addonTable.Compatibility.LockingContext[contexts[data]] then
      addonTable.Compatibility.LockingContext[contexts[data]] = nil
      addonTable.CallbackRegistry:TriggerEvent("ItemLockUpdate")
    end
  elseif eventName == "DELETE_ITEM_CONFIRM" then
    local location = C_Cursor.GetCursorItem()
    if C_Item.DoesItemExist(location) then
      local guid = C_Item.GetItemGUID(location)
      if addonTable.LockItemsManager.guidsAffected[guid] then
        ClearCursor()
        UIErrorsFrame:AddMessage(addonTable.Locales.ITEM_IS_LOCKED, 1.0, 0.1, 0.1, 1.0)
      end
    end
  end
end)

addonTable.CallbackRegistry:RegisterCallback("LockItemsModeStart", function()
  addonTable.Compatibility.LockingContext["LockButton"] = true
  addonTable.CallbackRegistry:TriggerEvent("ItemLockUpdate")
end)

addonTable.CallbackRegistry:RegisterCallback("LockItemsModeFinish", function()
  addonTable.Compatibility.LockingContext["LockButton"] = nil
  C_Timer.After(0.5, function()
    addonTable.CallbackRegistry:TriggerEvent("ItemLockUpdate")
  end)
end)
