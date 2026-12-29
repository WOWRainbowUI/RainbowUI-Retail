---@class addonTablePlatynator
local addonTable = select(2, ...)

local LSM = LibStub("LibSharedMedia-3.0")

function addonTable.Designer.Announce()
  if addonTable.Config.Get(addonTable.Config.Options.STYLE):match("^_") then
    addonTable.Config.Set(addonTable.Config.Options.STYLE, addonTable.Constants.CustomName)
  end
  local design = addonTable.CustomiseDialog.GetCurrentDesign()
  local click, stack = addonTable.Utilities.GenerateRects(design)
  if design.regions.click.autoSized then
    design.regions.click = addonTable.Utilities.ConvertRectToWidget(click)
  end
  if design.regions.stack.autoSized then
    design.regions.stack = addonTable.Utilities.ConvertRectToWidget(stack)
  end
  addonTable.CallbackRegistry:TriggerEvent("RefreshStateChange", {[addonTable.Constants.RefreshReason.Design] = true})
end

local pixelStep = 0.5

function addonTable.Designer.GetSelectorMarker(frame, isHover)
  local texture = frame:CreateTexture()
  texture:SetTexture("Interface/AddOns/Platynator/Assets/selection-outline.png")
  texture:SetVertexColor(78/255, 165/255, 252/255, isHover and 0.45 or 0.8)
  texture:SetTextureSliceMargins(45, 45, 45, 45)
  texture:SetTextureSliceMode(Enum.UITextureSliceMode.Tiled)
  texture:SetScale(0.25)
  texture:SetAllPoints()

  return frame
end

function addonTable.Designer.GetDesignerForCustomise(parent)
  local container = CreateFrame("Frame", nil, parent)

  local allFrames = {}

  local styleDropdown = addonTable.CustomiseDialog.GetStyleDropdown(container)
  styleDropdown:SetPoint("TOP")
  table.insert(allFrames, styleDropdown)

  local designScale = addonTable.CustomiseDialog.Components.GetSlider(container, addonTable.Locales.STYLE_SCALE, 1, 300, function(val) return ("%d%%"):format(val) end, function(value)
    local design = addonTable.CustomiseDialog.GetCurrentDesign()
    local oldScale = design.scale
    design.scale = value / 100
    if oldScale ~= design.scale then
      addonTable.Designer.Announce()
    end
  end)
  designScale:SetValue(addonTable.CustomiseDialog.GetCurrentDesign().scale * 100)
  designScale.noAuto = true

  designScale:SetPoint("TOP", allFrames[#allFrames], "BOTTOM", 0, 0)
  table.insert(allFrames, designScale)

  local UpdateSelection
  local widgets, mapping
  local selectionIndexes = {}
  local hiddenIndexes = {}
  local fociOnDown = {}
  local autoSelectedDetails
  local shouldShowRegions = false
  local UpdateHiding
  local GenerateWidgets

  local titleMap = {}

  local lastHeader
  for _, entry in ipairs(addonTable.Designer.DesignWidgets) do
    if entry.special == "header" then
      lastHeader = entry.name
    else
      if not titleMap[entry.kind] then
        titleMap[entry.kind] = {}
      end
      titleMap[entry.kind][entry.default.kind] = lastHeader .. ": " .. entry.name
    end
  end

  local previewInset = CreateFrame("Frame", nil, container, "InsetFrameTemplate")
  previewInset:EnableMouse(true)
  previewInset:SetFrameStrata("HIGH")
  addonTable.Skins.AddFrame("InsetFrame", previewInset)
  local maximizeButton = CreateFrame("Frame", nil, previewInset, "MaximizeMinimizeButtonFrameTemplate")
  local isMaximized = false

  local preview = CreateFrame("Frame", nil, previewInset)

  preview:SetPoint("TOP", 0, -15)

  preview:SetAllPoints()
  preview:SetFlattensRenderLayers(true)

  local function SetPreviewMaximised(state)
    previewInset:ClearAllPoints()
    isMaximized = state
    if state then
      maximizeButton:SetMinimizedLook()
      previewInset:SetPoint("CENTER", container, 0, 30)
      previewInset:SetSize(math.min(UIParent:GetWidth() * 0.8, container:GetHeight() * 2), container:GetHeight() * 0.95)
      preview:SetScale(4)
      preview:SetPoint("TOP", 0, 0)
      GenerateWidgets()
      UpdateSelection()
    else
      maximizeButton:SetMaximizedLook()
      previewInset:SetPoint("TOP", allFrames[2], "BOTTOM", 0, -15)
      previewInset:SetPoint("LEFT", 20, 0)
      previewInset:SetPoint("RIGHT", -20, 0)
      previewInset:SetHeight(235)
      preview:SetPoint("TOP", 0, -15)
      preview:SetScale(2)
      GenerateWidgets()
      UpdateSelection()
    end
  end

  addonTable.Skins.AddFrame("MinMaxFrame", maximizeButton)

  maximizeButton:SetPoint("BOTTOMRIGHT", previewInset)
  function maximizeButton.maximizedCallback()
    SetPreviewMaximised(true)
  end
  function maximizeButton.minimizedCallback()
    SetPreviewMaximised(false)
  end

  local contextHoverMarker = addonTable.Designer.GetSelectorMarker(CreateFrame("Frame", nil, container), false)

  local function ToggleSelection(rawFoci, rawButton)
    local foci = tFilter(rawFoci, function(w) return w:GetParent() == preview end, true)
    local ApplyIndex
    if IsShiftKeyDown() then
      ApplyIndex = function(index)
        local selectionIndex = tIndexOf(selectionIndexes, index)
        if selectionIndex ~= nil then
          table.remove(selectionIndexes, selectionIndex)
        else
          table.insert(selectionIndexes, index)
        end
        UpdateSelection()
      end
    elseif rawButton == "MiddleButton" then
      ApplyIndex = function(index)
        hiddenIndexes[index] = true
        UpdateHiding()
      end
    else
      ApplyIndex = function(index)
        if #selectionIndexes > 1 or #selectionIndexes == 0 or selectionIndexes[1] ~= index then
          selectionIndexes = {index}
        else
          selectionIndexes = {}
        end
        UpdateSelection()
      end
    end
    if #foci > 1 then
      MenuUtil.CreateContextMenu(foci[1], function(_, rootDescription)
        rootDescription:SetMinimumWidth(1)
        for _, w in ipairs(foci) do
          local index = tIndexOf(widgets, w)
          local isSelected = tIndexOf(selectionIndexes, index)
          local label = titleMap[w.kind][w.details.kind]
          if isSelected then
            label = LIGHTBLUE_FONT_COLOR:WrapTextInColorCode(label)
          end
          local button = rootDescription:CreateButton(label, function()
            index = tIndexOf(widgets, w)
            ApplyIndex(index)
          end)
          button:SetOnEnter(function()
            contextHoverMarker:Show()
            contextHoverMarker:SetFrameStrata("HIGH")
            contextHoverMarker:ClearAllPoints()
            contextHoverMarker:SetPoint("TOPLEFT", w, "TOPLEFT", -2, 2)
            contextHoverMarker:SetPoint("BOTTOMRIGHT", w, "BOTTOMRIGHT", 2, -2)
          end)
          button:SetOnLeave(function()
            contextHoverMarker:Hide()
          end)
        end
        rootDescription:CreateDivider()
        rootDescription:CreateButton(addonTable.Locales.CLEAR_SELECTION, function()
          selectionIndexes = {}
          UpdateSelection()
        end)
      end)
    else
      local index = tIndexOf(widgets, foci[1])
      ApplyIndex(index)
    end
  end
  local function ForceSelection()
    local foci = tFilter(fociOnDown, function(w) return w:GetParent() == preview end, true)
    local any = false
    for _, w in ipairs(foci) do
      local index = tIndexOf(widgets, w)
      if tIndexOf(selectionIndexes, index) ~= nil then
        any = true
      end
    end
    if not any then
      local index = tIndexOf(widgets, foci[1])
      selectionIndexes = {index}
      UpdateSelection()
    end
  end

  local function AlignForRelativePoints(offsets, snappingAmount)
    snappingAmount = snappingAmount or 3
    local snapped = true
    local iteration = 0
    -- Shift items around until we reach a happy medium where everything is approximately in the same
    -- relative place to the other items as it was before moving, complex because of allowing widgets to snap to center points
    while snapped and
      -- Capped iterations to a reasonably high number that it isn't expected to reach (unless dozens of items are selected)
      iteration < 200
      do

      iteration = iteration + 1
      snapped = false
      local snapX, snapY, xLock, yLock = 0, 0, nil, nil
      for indexIndex, index in ipairs(selectionIndexes) do
        local w = widgets[index]
        snapX, snapY, xLock, yLock = addonTable.Designer.UpdateWidgetPoints(preview, w, snappingAmount, offsets[indexIndex].x, offsets[indexIndex].y)
        local o = offsets[indexIndex]
        if math.abs(snapX) >= pixelStep/2 and not o.xLock or math.abs(snapY) >= pixelStep/2 and not o.yLock then
          -- See UpdateWidgetPoints for usage of xLock/yLock
          o.xLock = o.xLock or xLock
          o.yLock = o.yLock or yLock
          if o.xLock then
            o.x = o.x + snapX
          end
          if o.yLock then
            o.y = o.y + snapY
          end
          snapped = true
          break
        else
          offsets[indexIndex] = {x = offsets[indexIndex].x + snapX, y = offsets[indexIndex].y + snapY}
        end
      end

      if snapped then
        for indexIndex, index in ipairs(selectionIndexes) do
          local o = offsets[indexIndex]
          if not o.xLock then
            o.x = o.x + snapX
          end
          if not o.yLock then
            o.y = o.y + snapY
          end
        end
      end
    end
  end

  local function SnapToWidgets()
    if IsShiftKeyDown() or #selectionIndexes > 1 then
      return
    end
    for _, index in ipairs(selectionIndexes) do
      local newAnchor = addonTable.Designer.DetermineSnapPoint(preview, widgets, mapping, index)
      if newAnchor then
        widgets[index].details.anchor = newAnchor
      end
    end
  end

  local movingMonitor = CreateFrame("Frame")
  movingMonitor:RegisterEvent("GLOBAL_MOUSE_UP")
  local cursorX, cursorY = GetCursorPosition()
  local function NotifyMouseDown()
    fociOnDown = GetMouseFoci()
    cursorX, cursorY = GetCursorPosition()
    cursorX = cursorX / preview:GetEffectiveScale()
    cursorY = cursorY / preview:GetEffectiveScale()
  end
  local snapArrowMarker = CreateFrame("Frame", nil, previewInset)
  snapArrowMarker.arrow = snapArrowMarker:CreateTexture()
  snapArrowMarker.arrow:SetVertexColor(123/255, 255/255, 0/255, 0.9)
  snapArrowMarker.outline = snapArrowMarker:CreateTexture()
  snapArrowMarker.outline:SetTexture("Interface/AddOns/Platynator/Assets/selection-outline.png")
  snapArrowMarker.outline:SetVertexColor(123/255, 255/255, 0/255, 0.45)
  snapArrowMarker.outline:SetTextureSliceMargins(45, 45, 45, 45)
  snapArrowMarker.outline:SetTextureSliceMode(Enum.UITextureSliceMode.Tiled)
  snapArrowMarker.outline:SetScale(0.25)
  local function StartMovingSelection()
    local backupSelectionIndexes = CopyTable(selectionIndexes)

    movingMonitor:SetScript("OnUpdate", function()
      local newCursorX, newCursorY = GetCursorPosition()
      newCursorX = newCursorX / preview:GetEffectiveScale()
      newCursorY = newCursorY / preview:GetEffectiveScale()
      for _, index in ipairs(backupSelectionIndexes) do
        local w = widgets[index]
        w:AdjustPointsOffset(newCursorX - cursorX, newCursorY - cursorY)
      end
      cursorX = newCursorX
      cursorY = newCursorY

      if #backupSelectionIndexes == 1 and not IsShiftKeyDown() then
        local newAnchor = addonTable.Designer.DetermineSnapPoint(preview, widgets, mapping, backupSelectionIndexes[1])
        if newAnchor then
          snapArrowMarker:Show()
          snapArrowMarker:SetSize(10, 10)
          snapArrowMarker:SetPoint("CENTER")
          snapArrowMarker.arrow:ClearAllPoints()
          snapArrowMarker.arrow:SetTexture("Interface/AddOns/Platynator/Assets/Connectors/" .. newAnchor[1]:lower() .. ".png")
          snapArrowMarker.arrow:SetScale(1/4)
          if newAnchor[1] == "LEFT" then
            snapArrowMarker.arrow:SetHeight(120)
            snapArrowMarker.arrow:SetTextureSliceMargins(34, 60, 17, 60)
          elseif newAnchor[1] == "RIGHT" then
            snapArrowMarker.arrow:SetHeight(120)
            snapArrowMarker.arrow:SetTextureSliceMargins(17, 60, 34, 60)
          elseif newAnchor[1] == "TOP" then
            snapArrowMarker.arrow:SetWidth(120)
            snapArrowMarker.arrow:SetTextureSliceMargins(60, 34, 60, 17)
          elseif newAnchor[1] == "BOTTOM" then
            snapArrowMarker.arrow:SetWidth(120)
            snapArrowMarker.arrow:SetTextureSliceMargins(60, 17, 60, 34)
          elseif newAnchor[1] == "CENTER" then
            snapArrowMarker.arrow:ClearTextureSlice()
            snapArrowMarker.arrow:SetSize(107, 102)
          end
          local target = mapping[newAnchor.relativeKind][newAnchor.relativeIndex]
          local w = widgets[backupSelectionIndexes[1]]
          snapArrowMarker.arrow:SetPoint(newAnchor[1], target, newAnchor[2], 0, 0)
          snapArrowMarker.arrow:SetPoint(newAnchor[2], w, newAnchor[1], 0, 0)
          if newAnchor[1] == "LEFT" and snapArrowMarker.arrow:GetWidth() < 59 then
            snapArrowMarker.arrow:ClearAllPoints()
            snapArrowMarker.arrow:SetWidth(59)
            snapArrowMarker.arrow:SetPoint(newAnchor[1], target, newAnchor[2], 0, 0)
          elseif newAnchor[1] == "RIGHT" and snapArrowMarker.arrow:GetWidth() < 59 then
            snapArrowMarker.arrow:ClearAllPoints()
            snapArrowMarker.arrow:SetWidth(59)
            snapArrowMarker.arrow:SetPoint(newAnchor[1], target, newAnchor[2], 0, 0)
          elseif newAnchor[1] == "BOTTOM" and snapArrowMarker.arrow:GetHeight() < 59 then
            snapArrowMarker.arrow:ClearAllPoints()
            snapArrowMarker.arrow:SetHeight(59)
            snapArrowMarker.arrow:SetPoint(newAnchor[1], target, newAnchor[2], 0, 0)
          elseif newAnchor[1] == "TOP" and snapArrowMarker.arrow:GetHeight() < 59 then
            snapArrowMarker.arrow:ClearAllPoints()
            snapArrowMarker.arrow:SetHeight(59)
            snapArrowMarker.arrow:SetPoint(newAnchor[1], target, newAnchor[2], 0, 0)
          elseif newAnchor[1] == "CENTER" then
            snapArrowMarker.arrow:ClearAllPoints()
            snapArrowMarker.arrow:SetPoint("CENTER", target)
          end
          snapArrowMarker.outline:SetAllPoints(target)
        else
          snapArrowMarker:Hide()
        end
      else
        snapArrowMarker:Hide()
      end
    end)
    movingMonitor:SetScript("OnEvent", function()
      movingMonitor:SetScript("OnUpdate", nil)
      movingMonitor:SetScript("OnEvent", nil)
      snapArrowMarker:Hide()
      selectionIndexes = backupSelectionIndexes
      local offsets = {}
      for _, index in ipairs(selectionIndexes) do
        table.insert(offsets, {x = 0, y = 0, xLock = false, yLock = false})
      end
      AlignForRelativePoints(offsets)
      SnapToWidgets()
      addonTable.Designer.Announce()
    end)
  end

  local function DeleteCurrentWidget()
    table.sort(selectionIndexes, function(a, b) return a > b end)
    for _, index in ipairs(selectionIndexes) do
      local kind = widgets[index].kind
      if kind == "regions" then
        widgets[index].details.autoSized = true
      else
        local details = widgets[index].details
        local design = addonTable.CustomiseDialog.GetCurrentDesign()
        local deletionIndex = tIndexOf(design[kind], details)
        table.remove(design[kind], deletionIndex)
        local kindIndex = widgets[index].kindIndex

        for _, k in ipairs(addonTable.Constants.WidgetsTypes) do
          for altIndex, d in ipairs(design[k]) do
            if d.anchor.relativeKind == widgets[index].kind then
              if d.anchor.relativeIndex == kindIndex then
                addonTable.Designer.UpdateWidgetPoints(preview, mapping[k][altIndex], 0.4, 0, 0)
              elseif d.anchor.relativeIndex > kindIndex then
                d.anchor.relativeIndex = d.anchor.relativeIndex - 1
              end
            end
          end
        end

        -- Update hidden widget indexes
        local keys = GetKeysArray(hiddenIndexes)
        hiddenIndexes = {}
        for _, k in ipairs(keys) do
          if k > index then
            hiddenIndexes[k - 1] = true
          elseif k ~= index then
            hiddenIndexes[k] = true
          end
        end
      end
    end
    selectionIndexes = {}
    addonTable.Designer.Announce()
  end

  local selectorPool = CreateFramePool("Frame", previewInset, nil, nil, false, addonTable.Designer.GetSelectorMarker)
  local keyboardTrap = CreateFrame("Frame", nil, container)
  keyboardTrap:Hide()

  local hoverMarker = addonTable.Designer.GetSelectorMarker(CreateFrame("Frame", nil, previewInset), true)

  local titleText = container:CreateFontString(nil, nil, "GameFontHighlightLarge")
  titleText:SetPoint("TOP", previewInset, "BOTTOM", 0, -15)
  titleText:SetJustifyH("RIGHT")
  titleText:SetPoint("RIGHT", -20, 0)
  titleText:SetShadowOffset(1, -1)

  local suggestionToClick = container:CreateFontString(nil, nil, "GameFontHighlightLarge")
  suggestionToClick:SetText(addonTable.Locales.CLICK_ON_A_WIDGET)
  suggestionToClick:SetPoint("TOP", previewInset, "BOTTOM", 0, -15)

  local function OffsetWidgets(x, y)
    local offsets = {}
    for _ in ipairs(selectionIndexes) do
      table.insert(offsets, {x = x, y = y, xLock = x == 0, yLock = y == 0})
    end
    AlignForRelativePoints(offsets, 0.4)
    addonTable.Designer.Announce()
  end

  keyboardTrap:SetScript("OnKeyDown", function(_, key)
    keyboardTrap:SetPropagateKeyboardInput(false)
    local amount = pixelStep
    if IsShiftKeyDown() then
      amount = amount * 4
    end
    if key == "LEFT" then
      OffsetWidgets(-amount, 0)
    elseif key == "RIGHT" then
      OffsetWidgets(amount, 0)
    elseif key == "UP" then
      OffsetWidgets(0, amount)
    elseif key == "DOWN" then
      OffsetWidgets(0, -amount)
    elseif key == "DELETE" then
      DeleteCurrentWidget()
    else
      keyboardTrap:SetPropagateKeyboardInput(true)
    end
  end)
  keyboardTrap:RegisterEvent("PLAYER_REGEN_ENABLED")
  keyboardTrap:RegisterEvent("PLAYER_REGEN_DISABLED")
  keyboardTrap:SetScript("OnEvent", function(_, event)
    keyboardTrap:SetShown(event == "PLAYER_REGEN_ENABLED" and #selectionIndexes > 0)
  end)

  local addButton = CreateFrame("DropdownButton", nil, previewInset, "UIPanelDynamicResizeButtonTemplate")
  addButton:SetText(addonTable.Locales.ADD)
  DynamicResizeButton_Resize(addButton)
  addButton:SetPoint("TOPLEFT", 1, -1)
  addButton:SetupMenu(function(menu, rootDescription)
    local design = addonTable.CustomiseDialog.GetCurrentDesign()
    for _, details in ipairs(addonTable.Designer.DesignWidgets) do
      if details.special == "header" then
        rootDescription:CreateTitle(details.name)
      else
        local skip = false
        if details.noDuplicates then
          if design[details.kind][details.default.kind] then
            skip = true
          end
          for _, entry in ipairs(design[details.kind]) do
            if entry.kind == details.default.kind then
              skip = true
              break
            end
          end
        end
        if not skip then
          rootDescription:CreateButton(details.name, function()
            table.insert(design[details.kind], CopyTable(details.default))
            autoSelectedDetails = design[details.kind][#design[details.kind]]
            addonTable.Designer.Announce()
          end)
        else
          rootDescription:CreateTitle(GRAY_FONT_COLOR:WrapTextInColorCode(details.name))
        end
      end
    end
    rootDescription:SetScrollMode(30 * 20)
  end)
  addonTable.Skins.AddFrame("Button", addButton)

  local deleteButton = CreateFrame("Button", nil, previewInset, "UIPanelDynamicResizeButtonTemplate")
  deleteButton:SetText(addonTable.Locales.DELETE)
  DynamicResizeButton_Resize(deleteButton)
  deleteButton:SetPoint("TOPRIGHT", -1, -1)
  deleteButton:SetScript("OnClick", function()
    DeleteCurrentWidget()
  end)
  addonTable.Skins.AddFrame("Button", deleteButton)

  local showAllButton = CreateFrame("Button", nil, previewInset, "UIPanelDynamicResizeButtonTemplate")
  showAllButton:SetText(addonTable.Locales.SHOW_ALL)
  DynamicResizeButton_Resize(showAllButton)
  showAllButton:SetPoint("TOP", 0, -1)
  showAllButton:SetScript("OnClick", function()
    hiddenIndexes = {}
    UpdateHiding()
  end)
  addonTable.Skins.AddFrame("Button", showAllButton)

  local showRegionsButton = CreateFrame("Button", nil, previewInset, "UIPanelDynamicResizeButtonTemplate")
  showRegionsButton:SetText(addonTable.Locales.REGIONS)
  DynamicResizeButton_Resize(showRegionsButton)
  showRegionsButton:SetPoint("BOTTOMLEFT", 1, 1)
  showRegionsButton:SetScript("OnClick", function()
    shouldShowRegions = not shouldShowRegions
    UpdateHiding()
    if not shouldShowRegions then
      addonTable.CallbackRegistry:TriggerEvent("ShowRegion", "click", false)
      addonTable.CallbackRegistry:TriggerEvent("ShowRegion", "stack", false)
    else
      addonTable.CallbackRegistry:TriggerEvent("ShowRegion", "click", addonTable.CustomiseDialog.GetCurrentDesign().regions.click.autoSized)
    end
  end)
  addonTable.Skins.AddFrame("Button", showRegionsButton)

  UpdateHiding = function()
    for index, w in ipairs(widgets) do
      w:SetShown(hiddenIndexes[index] ~= true and (w.kind ~= "regions" or shouldShowRegions))
    end
    showAllButton:SetShown(next(hiddenIndexes) ~= nil)
    DynamicResizeButton_Resize(showRegionsButton)
    local oldSize = #selectionIndexes
    selectionIndexes = tFilter(selectionIndexes, function(i) return widgets[i] and not hiddenIndexes[i] and (widgets[i].kind ~= "regions" or shouldShowRegions) end, true)
    if #selectionIndexes ~= oldSize then
      UpdateSelection()
    end
  end

  local function SetHover(w, state)
    if state then
      hoverMarker:Show()
      hoverMarker:SetFrameStrata("HIGH")
      hoverMarker:ClearAllPoints()
      hoverMarker:SetPoint("TOPLEFT", w, "TOPLEFT", -2, 2)
      hoverMarker:SetPoint("BOTTOMRIGHT", w, "BOTTOMRIGHT", 2, -2)
    else
      hoverMarker:Hide()
    end
  end

  local auraContainers = addonTable.Designer.CreateAuraContainers(preview, SetHover, NotifyMouseDown, ForceSelection, ToggleSelection, StartMovingSelection)
  local regionWidgets = addonTable.Designer.CreateRegions(preview, SetHover, NotifyMouseDown, ForceSelection, ToggleSelection, StartMovingSelection)

  GenerateWidgets = function()
    if widgets then
      addonTable.Display.ReleaseWidgets(tFilter(widgets, function(w) return w.Strip end, true), true)
    end

    widgets, mapping = addonTable.Designer.GenerateWidgets(preview, auraContainers, SetHover, NotifyMouseDown, ForceSelection, ToggleSelection, StartMovingSelection)

    addonTable.Designer.UpdateAuras(auraContainers, widgets, mapping)
    addonTable.Designer.UpdateRegions(regionWidgets, widgets, shouldShowRegions)

    UpdateHiding()
  end

  local previousDesign = addonTable.Config.Get(addonTable.Config.Options.STYLE)

  addonTable.CallbackRegistry:RegisterCallback("RefreshStateChange", function(_, state)
    if state[addonTable.Constants.RefreshReason.Design] then
      local currentDesign = addonTable.Config.Get(addonTable.Config.Options.STYLE)
      if previousDesign ~= currentDesign and (not previousDesign:match("^_") or currentDesign ~= addonTable.Constants.CustomName) then
        hiddenIndexes = {}
      end
      local design = addonTable.CustomiseDialog.GetCurrentDesign()
      addonTable.CurrentFont = addonTable.Core.GetFontByDesign(design)
      designScale:SetValue(design.scale * 100)
      GenerateWidgets()
      if autoSelectedDetails then
        for index, w in ipairs(widgets) do
          if w.details == autoSelectedDetails then
            selectionIndexes = {index}

            -- Update hidden widget indexes
            local keys = GetKeysArray(hiddenIndexes)
            hiddenIndexes = {}
            for _, k in ipairs(keys) do
              if k >= index then
                hiddenIndexes[k + 1] = true
              elseif k ~= index then
                hiddenIndexes[k] = true
              end
            end
            UpdateHiding()

            break
          end
        end
        autoSelectedDetails = nil
      end
      UpdateSelection()
    end
  end)

  table.insert(allFrames, previewInset)

  local settingsFrames = {}


  if C_Secrets and C_Secrets.HasSecretRestrictions() then
    local noAurasInCombat = CreateFrame("Frame")
    noAurasInCombat:RegisterEvent("ADDON_RESTRICTION_STATE_CHANGED")
    noAurasInCombat:SetScript("OnEvent", function(_, event)
      C_Timer.After(0, function()
        if addonTable.Utilities.IsChangesRestricted() then
          for _, index in ipairs(selectionIndexes) do
            if widgets[index].kind == "auras" then
              selectionIndexes = {}
              break
            end
          end
          if container:IsVisible() then
            UpdateSelection()
          end
        end
      end)
    end)
  end

  UpdateSelection = function()
    selectionIndexes = tFilter(selectionIndexes, function(i) return i <= #widgets end, true)

    if shouldShowRegions then
      local stackSelected = tIndexOf(selectionIndexes, tIndexOf(widgets, regionWidgets.stack)) ~= nil
      local clickSelected = tIndexOf(selectionIndexes, tIndexOf(widgets, regionWidgets.click)) ~= nil
      addonTable.CallbackRegistry:TriggerEvent("ShowRegion", "click", regionWidgets.click.details.autoSized and not stackSelected or clickSelected)
      addonTable.CallbackRegistry:TriggerEvent("ShowRegion", "stack", stackSelected)
    end

    if #selectionIndexes == 0 then
      keyboardTrap:Hide()
      deleteButton:Disable()
      for _, frame in ipairs(settingsFrames) do
        frame:Hide()
      end
      selectorPool:ReleaseAll()
      titleText:SetText("")
      suggestionToClick:Show()
      return
    end
    suggestionToClick:Hide()
    deleteButton:Enable()

    if #selectionIndexes > 1 then
      titleText:SetText(addonTable.Locales.MULTIPLE_SELECTED)

      for _, frame in ipairs(settingsFrames) do
        frame:Hide()
      end
    else
      local w = widgets[selectionIndexes[1]]
      titleText:SetText(titleMap[w.kind] and titleMap[w.kind][w.details.kind] or UNKNOWN)

      if not isMaximized then
        for _, frame in ipairs(settingsFrames) do
          if not frame:IsFor(w.kind, w.details) then
            frame:Hide()
          end
        end

        for _, frame in ipairs(settingsFrames) do
          if frame:IsFor(w.kind, w.details) then
            frame.details = nil
            frame:Show()
            frame:Set(w.details)
          end
        end
      else
        for _, frame in ipairs(settingsFrames) do
          frame:Hide()
        end
      end
    end

    selectorPool:ReleaseAll()
    for _, index in ipairs(selectionIndexes) do
      local w = widgets[index]
      local selector = selectorPool:Acquire()
      selector:Show()
      selector:SetFrameStrata("HIGH")
      selector:SetPoint("TOPLEFT", w, "TOPLEFT", -2, 2)
      selector:SetPoint("BOTTOMRIGHT", w, "BOTTOMRIGHT", 2, -2)
    end

    keyboardTrap:SetShown(not InCombatLockdown())
  end

  container:SetScript("OnShow", function()
    for _, f in ipairs(allFrames) do
      if f.SetValue and f.scale then
        f:SetValue(addonTable.Config.Get(f.option) * f.scale)
      elseif f.SetValue and f.option then
        f:SetValue(addonTable.Config.Get(f.option))
      elseif f.SetValue and not f.noAuto then
        f:SetValue()
      end
    end

    designScale:SetValue(addonTable.CustomiseDialog.GetCurrentDesign().scale * 100)

    selectionIndexes = {}
    SetPreviewMaximised(false)

    GenerateWidgets()
    if not next(settingsFrames) then
      settingsFrames = addonTable.Designer.GenerateOptionsTree(container, previewInset, titleText, titleMap)
    end
  end)
  container:SetScript("OnHide", function()
    shouldShowRegions = false
    addonTable.CallbackRegistry:TriggerEvent("ShowRegion", "click", false)
    addonTable.CallbackRegistry:TriggerEvent("ShowRegion", "stack", false)
  end)

  return container
end
