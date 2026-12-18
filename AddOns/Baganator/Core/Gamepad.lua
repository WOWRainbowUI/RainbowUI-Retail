local addonTable = select(2, ...)

addonTable.Gamepad.ButtonMapping = {
  ["A"] = "PAD1",
  ["B"] = "PAD2",
  ["X"] = "PAD3",
  ["Y"] = "PAD4",
  ["MENU"] = "PADFORWARD",
  ["D-LEFT"] = "PADDLEFT",
  ["D-RIGHT"] = "PADDRIGHT",
  ["D-DOWN"] = "PADDDDOWN",
  ["D-UP"] = "PADDUP",
}
if addonTable.Constants.IsGamepadInUse then
  local directions = {
    ["Left"] = SMART_NAV_INPUT_DIRECTION.LEFT,
    ["Right"] = SMART_NAV_INPUT_DIRECTION.RIGHT,
    ["Up"] = SMART_NAV_INPUT_DIRECTION.UP,
    ["Down"] = SMART_NAV_INPUT_DIRECTION.DOWN,
  }

  local visibleFrames = {}

  function addonTable.Gamepad.LinkButtons(button1, direction, button2)
    if InCombatLockdown() then
      return
    end
    SmartNavigation_AddBidirectionalJumpNavigationOverride(button1, directions[direction], button2)
  end
  function addonTable.Gamepad.OneWayLink(button1, direction, button2)
    if InCombatLockdown() then
      return
    end
    SmartNavigation_AddJumpNavigationOverride(button1, directions[direction], button2)
  end
  function addonTable.Gamepad.ResetAssociations(button)
    if InCombatLockdown() then
      return
    end
    SmartNavigation_ClearJumpNavigationOverrides(button)
  end
  function addonTable.Gamepad.AnnounceShow(frame, isPopup, shouldFocus)
    C_Timer.After(0, function()
      if InCombatLockdown() then
        return
      end
      visibleFrames[frame] = true
      GamepadMode.FrameControlsManager:FrameShown(frame, isPopup, shouldFocus)
    end)
  end
  function addonTable.Gamepad.AnnounceHide(frame)
    if InCombatLockdown() then
      return
    end
    visibleFrames[frame] = nil
    GamepadMode.FrameControlsManager:FrameHidden(frame)
  end

  function addonTable.Gamepad.SetTargetButton(frame, target)
    if InCombatLockdown() then
      return
    end
    SmartNavigation:SetTargetButtonForFrame(frame, target)
  end
  function addonTable.Gamepad.SetScrollBox(frame, scrollBox)
    if InCombatLockdown() then
      return
    end
    SmartNavigation:SetScrollFrameForFrame(frame, scrollBox)
  end
  function addonTable.Gamepad.SelectFirstButton(frame)
    if InCombatLockdown() then
      return
    end
    SmartNavigation:SelectFirstButton(frame, true)
  end

  function addonTable.Gamepad.AllowFocus(frame)
    if InCombatLockdown() then
      return
    end
    SmartNavigation_MarkFrameFocusable(frame)
  end

  function addonTable.Gamepad.GetBindingsFooter(bindings, parent, offsetX, offsetY)
    local gamepadFooter = GamepadSharedUtility.CreatePromptedBindingFooter(parent);
    for _, b in ipairs(bindings) do
      if b.isBack then
        gamepadFooter:AddStandardBackPrompt(b.label);
      else
        local widget = GamepadSharedUtility.CreatePromptedBinding(b.button, nil, b.label)
        widget:SetVisibilityType(b.visibility == "auto" and PromptedBindingMixin.VISIBILITY_TYPE.ONLY_IF_USABLE or PromptedBindingMixin.VISIBILITY_TYPE.ALWAYS)
        if b.condition then
          widget:AddCondition(b.condition)
        end
        gamepadFooter:AddPromptedBinding(widget);
      end
    end
    function gamepadFooter:Refresh()
      self:RefreshPromptedBindingsActive();
      self:RefreshInputLegend();
    end
    gamepadFooter:SetAnchorOffsets(offsetX or 10, offsetY or 6);
    gamepadFooter:Finalize();

    return gamepadFooter
  end

  local frame = CreateFrame("Frame")
  frame:RegisterEvent("PLAYER_REGEN_DISABLED")
  frame:RegisterEvent("PLAYER_REGEN_ENABLED")
  frame:SetScript("OnEvent", function(_, eventName)
    if eventName == "PLAYER_REGEN_DISABLED" then
      local list = GetKeysArray(visibleFrames)
      for _, f in ipairs(list) do
        addonTable.Gamepad.AnnounceHide(f)
      end
    else
      addonTable.CallbackRegistry:TriggerEvent("RefreshStateChange", {[addonTable.Constants.RefreshReason.Layout] = true})
    end
  end)

else
  function addonTable.Gamepad.LinkButtons(button1, direction, button2)
  end
  function addonTable.Gamepad.OneWayLink(button1, direction, button2)
  end
  function addonTable.Gamepad.ResetAssociations(button)
  end
  function addonTable.Gamepad.AnnounceShow(frame)
  end
  function addonTable.Gamepad.AnnounceHide(frame)
  end
  function addonTable.Gamepad.SetTargetButton(frame, target)
  end
  function addonTable.Gamepad.SetScrollBox(frame, scrollBox)
  end
  function addonTable.Gamepad.SelectFirstButton(frame)
  end
  function addonTable.Gamepad.AllowFocus(frame)
  end
end
