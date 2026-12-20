---@class addonTableBaganator
local addonTable = select(2, ...)
function addonTable.ItemViewCommon.Initialize()
  addonTable.ItemButtonUtil.UpdateSettings()

  xpcall(function()
    addonTable.InitializeOpenClose()
  end, CallErrorHandler)

  addonTable.NewItems = addonTable.Utilities.InitFrameWithMixin(nil, BaganatorItemViewCommonNewItemsTrackingMixin)
  addonTable.NewItems:SetScript("OnEvent", addonTable.NewItems.OnEvent)

  addonTable.BankTransferManager = addonTable.Utilities.InitFrameWithMixin(nil, addonTable.BankTransferManagerMixin)
  addonTable.BankTransferManager:SetScript("OnEvent", addonTable.BankTransferManager.OnEvent)

  addonTable.LockItemsManager = addonTable.Utilities.InitFrameWithMixin(UIParent, addonTable.ItemViewCommon.LockItemsManagerMixin)
end
