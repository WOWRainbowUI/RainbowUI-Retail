---@class addonTableBaganator
local addonTable = select(2, ...)

addonTable.ItemViewCommon.LockItemsManagerMixin = {}

function addonTable.ItemViewCommon.LockItemsManagerMixin:OnLoad()
  self:SetScript("OnEvent", self.OnEvent)
  self:RegisterEvent("PLAYER_ENTERING_WORLD")

  addonTable.CallbackRegistry:RegisterCallback("LockItemsModeStart", function()
    if InCombatLockdown() then
      UIErrorsFrame:AddMessage(addonTable.Locales.CANNOT_YOU_ARE_IN_COMBAT, 1.0, 0.1, 0.1, 1.0)
      addonTable.CallbackRegistry:TriggerEvent("LockItemsModeFinish")
      return
    end

    self:SetScript("OnUpdate", self.OnUpdate)
    self:RegisterEvent("GLOBAL_MOUSE_DOWN")
    self:RegisterEvent("PLAYER_REGEN_DISABLED")
    if addonTable.Constants.IsGamepadInUse then
      self:SetScript("OnGamePadButtonDown", self.OnGamepadButtonDown)
    end
    self:SetScript("OnKeyDown", self.OnKeyDown)
  end)

  self.firstStart = true

  self.guidsAffected = {}
  addonTable.Utilities.SetSV("BAGANATOR_LOCKED_SLOTS",
    addonTable.Utilities.GetSV("BAGANATOR_LOCKED_SLOTS") or {bags = {}, equipped = {}}
  )
  local sv = addonTable.Utilities.GetSV("BAGANATOR_LOCKED_SLOTS")
  self.slots = sv.bags
  self.equipped = sv.equipped
  Syndicator.CallbackRegistry:RegisterCallback("BagCacheUpdate", function(_, character, updatedBags)
    if next(self.slots) == nil and next(self.guidsAffected) == nil then
      return
    end
    local bags = updatedBags.bags
    local characterData = Syndicator.API.GetCharacter(character)

    for bagID in pairs(bags) do
      local bagIndex = tIndexOf(Syndicator.Constants.AllBagIndexes, bagID)
      for index, slot in ipairs(characterData.bags[bagIndex]) do
        local location = {bagID = bagID, slotIndex = index}
        if C_Item.DoesItemExist(location) then
          local guid = C_Item.GetItemGUID(location)
          if self.guidsAffected[guid] then
            self.slots[bagID] = self.slots[bagID] or {}
            self.slots[bagID][index] = true
          elseif self.slots[bagID] and self.slots[bagID][index] then
            if self.firstStart then
              self.guidsAffected[guid] = C_Item.GetItemGUID(location)
            else
              self.slots[bagID][index] = nil
              if next(self.slots[bagID]) == nil then
                self.slots[bagID] = nil
              end
            end
          end
        elseif not self.firstStart and self.slots[bagID] and self.slots[bagID][index] then
          self.slots[bagID][index] = nil
          if next(self.slots[bagID]) == nil then
            self.slots[bagID] = nil
          end
        end
      end
    end

    self:FirstStartTimer()
  end)

  Syndicator.CallbackRegistry:RegisterCallback("EquippedCacheUpdate", function(_, character)
    local characterData = Syndicator.API.GetCharacter(character)
    for index, data in pairs(characterData.equipped) do
      local slot = index - Syndicator.Constants.EquippedInventorySlotOffset
      local location = {equipmentSlotIndex = slot}
      if C_Item.DoesItemExist(location) then
        local guid = C_Item.GetItemGUID(location)
        if self.guidsAffected[guid] then
          self.equipped[slot] = true
        elseif self.firstStart and self.equipped[slot] then
          self.guidsAffected[guid] = true
        else
          self.equipped[slot] = nil
        end
      elseif not self.firstStart then
        self.equipped[slot] = nil
      end
    end
  end)
end

function addonTable.ItemViewCommon.LockItemsManagerMixin:FirstStartTimer()
  if not self.startupCooldown and self.seenInventoryChanged then
    self.startupCooldown = true
    -- Cooldown for further "first start" events to fire on login
    C_Timer.After(3, function()
      self.firstStart = false
    end)
  end
end

function addonTable.ItemViewCommon.LockItemsManagerMixin:OnUpdate()
  SetCursorByMode(Enum.Cursormode.CastCursor)
  if addonTable.Constants.IsGamepadInUse then
    local color = GAMEPAD_SMARTNAV_TARGETING_CURSOR_COLOR
    SmartNavigation.Pointer.Icon.Cursor:SetVertexColor(color:GetRGBA());
  end
end

function addonTable.ItemViewCommon.LockItemsManagerMixin:Stop()
  self:StopGamepad()
  self:SetScript("OnUpdate", nil)
  self:SetScript("OnKeyDown", nil)
  self:UnregisterEvent("GLOBAL_MOUSE_DOWN")
  self:UnregisterEvent("PLAYER_REGEN_DISABLED")
  SetCursorByMode(Enum.Cursormode.PointCursor)

  addonTable.CallbackRegistry:TriggerEvent("LockItemsModeFinish")
end

function addonTable.ItemViewCommon.LockItemsManagerMixin:StopGamepad()
  if not addonTable.Constants.IsGamepadInUse then
    return
  end

  local color = GAMEPAD_SMARTNAV_CURSOR_COLOR;
  SmartNavigation.Pointer.Icon.Cursor:SetVertexColor(color:GetRGBA());
  self:SetPropagateKeyboardInput(false)
  self:SetScript("OnGamepadButtonUp", nil)
  self:SetScript("OnGamepadButtonDown", nil)
end

function addonTable.ItemViewCommon.LockItemsManagerMixin:OnKeyDown(key)
  if key == "ESCAPE" then
    self:SetPropagateKeyboardInput(false)
    self:Stop()
  else
    self:SetPropagateKeyboardInput(true)
  end
end

function addonTable.ItemViewCommon.LockItemsManagerMixin:OnGamepadButtonDown(button)
  if button == addonTable.Gamepad.ButtonMapping["A"] then
    --self:SetScript("OnGamepadButtonUp", self.Stop)
    local f = SmartNavigation:GetCurrentButton()
    if f.BGRisLive and f.SetItemButtonTexture then
      self:ToggleLock(f)
    else
      self:SetScript("OnGamepadButtonUp", self.Stop)
    end
    self:SetPropagateKeyboardInput(false)
  elseif button == addonTable.Gamepad.ButtonMapping["B"] then
    self:SetScript("OnGamepadButtonUp", self.Stop)
    self:SetPropagateKeyboardInput(false)
  else
    self:SetPropagateKeyboardInput(true)
  end
end

function addonTable.ItemViewCommon.LockItemsManagerMixin:OnEvent(eventName, ...)
  if eventName == "GLOBAL_MOUSE_DOWN" then
    local button = ...
    self:RegisterEvent("GLOBAL_MOUSE_UP")
    if button == "RightButton" then
      self.stopping = true
    else
      local foci = GetMouseFoci()

      local found = false
      for _, f in ipairs(foci) do
        if f.BGRisLive and f.SetItemButtonTexture then
          self:ToggleLock(f)
          found = true
          break
        end
      end

      if not found then
        self.stopping = true
      end
    end
  elseif eventName == "GLOBAL_MOUSE_UP" then
    if self.stopping then
      self.stopping = nil
      self:Stop()
    else
      self:UnregisterEvent("GLOBAL_MOUSE_UP")
      ClearCursor()
    end

  elseif eventName == "UNIT_INVENTORY_CHANGED" then
    self:UnregisterEvent("PLAYER_ENTERING_WORLD")
    self:UnregisterEvent("UNIT_INVENTORY_CHANGED")
    self.seenInventoryChanged = true
  elseif eventName == "PLAYER_ENTERING_WORLD" then
    self:UnregisterEvent("PLAYER_ENTERING_WORLD")
    local _, isReload = ...
    self.seenInventoryChanged = self.seenInventoryChanged or isReload
    if self.seenInventoryChanged then
      self:UnregisterEvent("UNIT_INVENTORY_CHANGED")
    else
      self:RegisterUnitEvent("UNIT_INVENTORY_CHANGED", "player")
    end
    self:FirstStartTimer()
  elseif eventName == "PLAYER_REGEN_DISABLED" then
    self:Stop()
  end
end

function addonTable.ItemViewCommon.LockItemsManagerMixin:ToggleLock(itemButton)
  local index, bagID = itemButton:GetID(), itemButton:GetParent():GetID()
  local location = {bagID = bagID, slotIndex = index}

  self.firstStart = false

  if self.slots[bagID] and self.slots[bagID][index] then
    itemButton.SlotLock:Hide()
    itemButton:Enable()
    self.slots[bagID][index] = nil
    if next(self.slots[bagID]) == nil then
      self.slots[bagID] = nil
    end
    if C_Item.DoesItemExist(location) then
      self.guidsAffected[C_Item.GetItemGUID(location)] = nil
    end
  elseif C_Item.DoesItemExist(location) then
    itemButton.SlotLock:Show()
    itemButton:Disable()
    self.slots[bagID] = self.slots[bagID] or {}
    self.slots[bagID][index] = true
    self.guidsAffected[C_Item.GetItemGUID(location)] = true
  end
end
