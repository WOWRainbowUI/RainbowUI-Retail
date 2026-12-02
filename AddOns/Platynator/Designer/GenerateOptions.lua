---@class addonTablePlatynator
local addonTable = select(2, ...)

local LSM = LibStub("LibSharedMedia-3.0")

local function GetAutomaticColors(rootParent, lockedElements, addAlpha)
  local selectedValue = ""
  local UpdateSelected

  local container = CreateFrame("Frame", nil, rootParent)
  container:SetAllPoints()

  local colorsListContainer = CreateFrame("Frame", nil, container)

  local inset = CreateFrame("Frame", nil, colorsListContainer, "InsetFrameTemplate")
  inset:SetPoint("TOPLEFT")
  inset:SetPoint("BOTTOMRIGHT", -15, 0)
  addonTable.Skins.AddFrame("InsetFrame", inset)
  colorsListContainer.ScrollBox = CreateFrame("Frame", nil, colorsListContainer, "WowScrollBoxList")
  colorsListContainer.ScrollBox:SetPoint("TOPLEFT", 1, -3)
  colorsListContainer.ScrollBox:SetPoint("BOTTOMRIGHT", -15, 3)

  local scrollView = CreateScrollBoxListLinearView()
  scrollView:SetElementExtent(40)
  scrollView:SetElementInitializer("Button", function(frame, elementData)
    if not frame.initialized then
      frame.initialized = true
      frame:SetNormalFontObject(GameFontHighlight)
      frame:SetHighlightAtlas("Options_List_Hover")
      frame.selectedTexture = frame:CreateTexture(nil, "ARTWORK")
      frame.selectedTexture:SetAllPoints(true)
      frame.selectedTexture:Hide()
      frame.selectedTexture:SetAtlas("Options_List_Active")
      frame:SetScript("OnClick", function(self, button)
        UpdateSelected(self.value)
      end)
      frame:SetText(" ")
      frame:GetFontString():SetWordWrap(false)
      frame.shiftUp = CreateFrame("Button", nil, frame)
      frame.shiftUp:SetSize(16, 20)
      frame.shiftUp:SetNormalAtlas("bag-arrow")
      frame.shiftUp:GetNormalTexture():SetRotation(- math.pi / 2)
      frame.shiftUp:GetNormalTexture():SetSize(16, 10)
      frame.shiftUp:SetScript("OnEnter", function()
        frame.shiftUp:GetNormalTexture():SetAlpha(0.5)
      end)
      frame.shiftUp:SetScript("OnLeave", function()
        frame.shiftUp:GetNormalTexture():SetAlpha(1)
      end)
      frame.shiftDown = CreateFrame("Button", nil, frame)
      frame.shiftDown:SetSize(16, 20)
      frame.shiftDown:SetNormalAtlas("bag-arrow")
      frame.shiftDown:GetNormalTexture():SetRotation(math.pi / 2)
      frame.shiftDown:GetNormalTexture():SetSize(16, 10)
      frame.shiftDown:SetPoint("RIGHT", -5, 2)
      frame.shiftDown:SetScript("OnEnter", function()
        frame.shiftDown:GetNormalTexture():SetAlpha(0.5)
      end)
      frame.shiftDown:SetScript("OnLeave", function()
        frame.shiftDown:GetNormalTexture():SetAlpha(1)
      end)
      frame.shiftUp:SetPoint("RIGHT", frame.shiftDown, "LEFT", -2, 0)

      frame.shiftUp:SetScript("OnClick", function()
        UpdateSelected(frame.value)
        if frame.index > 1 then
          local old = container.details[frame.index - 1]
          if lockedElements[old.kind] then
            return
          end
          container.details[frame.index - 1] = container.details[frame.index]
          container.details[frame.index] = old
          addonTable.Designer.Announce()
        end
      end)

      frame.shiftDown:SetScript("OnClick", function()
        UpdateSelected(frame.value)
        if frame.index < #container.details then
          local old = container.details[frame.index + 1]
          if lockedElements[old.kind] then
            return
          end
          container.details[frame.index + 1] = container.details[frame.index]
          container.details[frame.index] = old
          addonTable.Designer.Announce()
        end
      end)
    end
    frame.value = elementData.value
    frame.index = elementData.index
    frame.selectedTexture:SetShown(frame.value == selectedValue)
    frame.shiftUp:SetShown(not lockedElements[frame.value] and frame.index > 1 and not lockedElements[container.details[frame.index - 1].kind])
    frame.shiftDown:SetShown(not lockedElements[frame.value] and frame.index < #container.details and not lockedElements[container.details[frame.index + 1].kind])
    frame:SetText(elementData.label)
    frame:GetFontString():SetPoint("RIGHT", -8, 0)
    frame:GetFontString():SetPoint("LEFT", 20, 0)
    frame:GetFontString():SetJustifyH("LEFT")
  end)

  local colorsDropdown = CreateFrame("DropdownButton", nil, colorsListContainer, "WowStyle1DropdownTemplate")
  colorsDropdown:SetWidth(250)
  colorsDropdown:SetPoint("LEFT")
  colorsDropdown:SetPoint("RIGHT")
  colorsDropdown:SetPoint("TOP", colorsListContainer, "BOTTOM", 0, -5)
  colorsDropdown:SetupMenu(function(menu, rootDescription)
    if not container.details then
      return
    end
    local seen = {}
    for _, entry in ipairs(container.details) do
      seen[entry.kind] = true
    end
    for _, kind in ipairs(addonTable.Designer.ColorsConfigOrder) do
      if not seen[kind] then
        local details = addonTable.Designer.ColorsConfig[kind]
        rootDescription:CreateButton(details.label, function()
          if addAlpha then
            table.insert(container.details, 1, addonTable.CustomiseDialog.AddAlphaToColors(CopyTable(details.default)))
          else
            table.insert(container.details, 1, CopyTable(details.default))
          end
          addonTable.Designer.Announce()
          UpdateSelected(details.default.kind)
        end)
      end
    end
  end)
  colorsDropdown:SetDefaultText(addonTable.Locales.ADD_COLORS)
  addonTable.Skins.AddFrame("Dropdown", colorsDropdown)

  colorsListContainer.ScrollBar = CreateFrame("EventFrame", nil, colorsListContainer, "MinimalScrollBar")
  colorsListContainer.ScrollBar:SetPoint("TOPRIGHT")
  colorsListContainer.ScrollBar:SetPoint("BOTTOMRIGHT")
  ScrollUtil.InitScrollBoxListWithScrollBar(colorsListContainer.ScrollBox, colorsListContainer.ScrollBar, scrollView)
  addonTable.Skins.AddFrame("TrimScrollBar", colorsListContainer.ScrollBar)

  colorsListContainer:SetPoint("TOPLEFT", 20, 0)
  colorsListContainer:SetSize(200, 350)

  local optionsContainer = CreateFrame("Frame", nil, container)
  optionsContainer:SetPoint("TOPLEFT", colorsListContainer, "TOPRIGHT", 10, 0)
  optionsContainer:SetPoint("BOTTOMRIGHT", container)

  local configsByKind = {}
  for kind, colorDetails in pairs(addonTable.Designer.ColorsConfig) do
    local yOffset = 0
    local parent = CreateFrame("Frame", nil, optionsContainer)
    parent:SetAllPoints()

    local allFrames = addonTable.Designer.GenerateOptions(parent, yOffset, -40, colorDetails.entries)

    if not lockedElements[kind] then
      local deleteButton = CreateFrame("Button", nil, parent, "UIPanelDynamicResizeButtonTemplate")
      deleteButton:SetText(DELETE)
      DynamicResizeButton_Resize(deleteButton)
      if #allFrames > 0 then
        deleteButton:SetPoint("BOTTOMRIGHT", -15, -20)
      else
        deleteButton:SetPoint("TOP", 0, -15)
      end
      deleteButton:SetScript("OnClick", function()
        table.remove(container.details, tIndexOf(container.details, parent.details))
        parent:Hide()
        addonTable.Designer.Announce()
      end)
    end

    function parent:UpdateOptions(details)
      parent.details = nil
      for _, e in ipairs(details) do
        if e.kind == kind then
          parent.details = e
          break
        end
      end
      if not parent.details then
        parent:Hide()
        return
      end
      for _, f in ipairs(allFrames) do
        f:SetValue(f.Getter())
      end
    end
    parent:Hide()
    configsByKind[kind] = parent
  end

  local function GetListing()
    local listing = {}
    for index, e in ipairs(container.details) do
      table.insert(listing, {
        label = addonTable.Designer.ColorsConfig[e.kind].label,
        value = e.kind,
        index = index,
      })
    end

    return listing
  end

  function container:SetValue(details)
    container.details = details
    colorsDropdown:GenerateMenu()

    colorsListContainer.ScrollBox:SetDataProvider(CreateDataProvider(GetListing()))

    for _, c in pairs(configsByKind) do
      if c:IsShown() then
        c:UpdateOptions(container.details)
      end
    end
  end

  UpdateSelected = function(value)
    selectedValue = value
    for kind, c in pairs(configsByKind) do
      if kind == value then
        c:Show()
        c:UpdateOptions(container.details)
      else
        c:Hide()
      end
    end
    colorsListContainer.ScrollBox:SetDataProvider(CreateDataProvider(GetListing()))
  end

  return container
end

local function GetAurasTextPositioning(rootParent, iconID)
  local container = CreateFrame("Frame", nil, rootParent)
  container:SetPoint("LEFT")
  container:SetPoint("RIGHT")
  container:SetHeight(300)
  local previewInset = CreateFrame("Frame", nil, container, "InsetFrameTemplate")
  previewInset:SetSize(160, 120)
  previewInset:SetPoint("TOP")
  addonTable.Skins.AddFrame("InsetFrame", previewInset)

  local preview = CreateFrame("Frame", nil, previewInset)

  preview:SetPoint("TOP")

  preview:SetAllPoints()
  preview:SetFlattensRenderLayers(true)
  preview:SetScale(3)

  preview:SetSize(40, 40)

  local wrapper = CreateFrame("Frame", nil, preview)
  wrapper:SetSize(20, 20)
  wrapper:SetPoint("CENTER")
  wrapper.Icon = wrapper:CreateTexture(nil, "ARTWORK")
  wrapper.Icon:SetTexture(iconID)
  wrapper.Icon:SetPoint("CENTER")
  wrapper.Icon:SetAllPoints()
  local asset = LSM:Fetch("nineslice", "MM: 1px")
  assert(asset)
  wrapper.Border = wrapper:CreateTexture(nil, "OVERLAY")
  wrapper.Border:SetAllPoints()
  wrapper.Border:SetScale(asset.scaleModifier)
  wrapper.Border:SetTexture(asset.file)
  wrapper.Border:SetTextureSliceMargins(asset.margins.left, asset.margins.top, asset.margins.right, asset.margins.bottom)
  wrapper.Border:SetVertexColor(0, 0, 0)
  wrapper.Border:SetAllPoints()

  local expectedTexts = {"countdown", "stacks"}

  local widgetOptions = {}
  for _, kind in ipairs(expectedTexts) do
    local optionsContainer = CreateFrame("Frame", nil, container)
    optionsContainer:SetPoint("TOP", preview, "BOTTOM", 0, -30)
    optionsContainer:SetPoint("LEFT")
    optionsContainer:SetPoint("RIGHT")
    optionsContainer:SetHeight(10)
    optionsContainer.allFrames = addonTable.Designer.GenerateOptions(optionsContainer, 0, 0, addonTable.CustomiseDialog.AurasTextsConfig[kind])

    widgetOptions[kind] = optionsContainer
  end

  local titleText = container:CreateFontString(nil, nil, "GameFontHighlightLarge")
  titleText:SetPoint("TOP", previewInset, "BOTTOM", 0, -10)
  titleText:SetJustifyH("RIGHT")
  titleText:SetPoint("RIGHT", -20, 0)
  titleText:SetShadowOffset(1, -1)

  local titleMap = {
    countdown = addonTable.Locales.COUNTDOWN,
    stacks = addonTable.Locales.STACKS,
  }

  local selectedMarker = addonTable.Designer.GetSelectorMarker(CreateFrame("Frame", nil, container), false)
  local hoverMarker = addonTable.Designer.GetSelectorMarker(CreateFrame("Frame", nil, container), true)
  local selection = nil

  local keyboardTrap = CreateFrame("Frame", nil, container)
  keyboardTrap:Hide()

  local function OffsetWidgets(x, y)
    addonTable.Designer.UpdateWidgetPoints(preview, selection, 0.4, x, y)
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
      selection.details.visible = false
      addonTable.Designer.Announce()
    else
      keyboardTrap:SetPropagateKeyboardInput(true)
    end
  end)
  keyboardTrap:RegisterEvent("PLAYER_REGEN_ENABLED")
  keyboardTrap:RegisterEvent("PLAYER_REGEN_DISABLED")
  keyboardTrap:SetScript("OnEvent", function(_, event)
    keyboardTrap:SetShown(event == "PLAYER_REGEN_ENABLED" and selection)
  end)

  local function UpdateSelection()
    if selection then
      selectedMarker:Show()
      selectedMarker:SetFrameStrata("HIGH")
      selectedMarker:ClearAllPoints()
      selectedMarker:SetPoint("TOPLEFT", selection, "TOPLEFT", -2, 2)
      selectedMarker:SetPoint("BOTTOMRIGHT", selection, "BOTTOMRIGHT", 2, -2)

      for kind, optionsContainer in pairs(widgetOptions) do
        if kind == selection.kind then
          optionsContainer:Show()
          optionsContainer.details = selection.details
          for _, f in ipairs(optionsContainer.allFrames) do
            if f.getInitData then
              f:Init(f.getInitData(selection.details))
            end
            f:SetValue(f.Getter())
          end
        else
          optionsContainer:Hide()
        end
      end

      titleText:Show()
      titleText:SetText(titleMap[selection.kind])
      keyboardTrap:SetShown(not InCombatLockdown())
    else
      titleText:Hide()
      for _, optionsContainer in pairs(widgetOptions) do
        optionsContainer:Hide()
      end
      selectedMarker:Hide()
      keyboardTrap:Hide()
    end
  end

  local function ToggleSelection(w)
    if selection == w then
      selection = nil
    else
      selection = w
    end
    UpdateSelection()
  end
  local function ForceSelection(w)
    selection = w
    UpdateSelection()
  end

  preview.widgets = {}

  for _, key in ipairs(expectedTexts) do
    local w = CreateFrame("Frame", nil, wrapper)
    w:SetSize(1, 1)
    preview.widgets[key] = w
    w.text = w:CreateFontString(nil, nil, "GameFontNormal")
    w.kind = key
    w:SetMovable(true)
    w:EnableMouse(true)
    w:RegisterForDrag("LeftButton")
    w:SetScript("OnEnter", function()
      hoverMarker:Show()
      hoverMarker:SetFrameStrata("HIGH")
      hoverMarker:ClearAllPoints()
      hoverMarker:SetPoint("TOPLEFT", w, "TOPLEFT", -2, 2)
      hoverMarker:SetPoint("BOTTOMRIGHT", w, "BOTTOMRIGHT", 2, -2)
    end)
    w:SetScript("OnLeave", function()
      hoverMarker:Hide()
    end)
    w:SetScript("OnDragStart", function()
      w:StartMoving()
      ForceSelection(w)
    end)
    w:SetScript("OnDragStop", function()
      w:StopMovingOrSizing()
      addonTable.Designer.UpdateWidgetPoints(preview, w, 1)
      ForceSelection(w)
      addonTable.Designer.Announce()
    end)
    w:SetScript("OnMouseUp", function()
      ToggleSelection(w)
    end)
  end

  preview.widgets.countdown.text:SetText(3)
  preview.widgets.stacks.text:SetText(2)

  function container:SetValue(details)
    container.details = details.texts

    for key, textDetails in pairs(details.texts) do
      local text = preview.widgets[key].text
      text:ClearAllPoints()
      text:SetFontObject(addonTable.CurrentFont)
      text:SetSmoothScaling(addonTable.CurrentFontUsesSmoothing)
      if addonTable.CurrentFontUsesSmoothing then
        text:SetTextScale(1)
        text:SetScale(textDetails.scale)
      else
        text:SetTextScale(textDetails.scale)
        text:SetScale(1)
      end
      text:SetPoint(textDetails.anchor[1] or "CENTER")
      text:SetTextColor(textDetails.color.r, textDetails.color.g, textDetails.color.b)
      if key == "countdown" then
        if textDetails.showFractions then
          text:SetText("2.9")
        else
          text:SetText("3")
        end
      end
      if textDetails.visible then
        preview.widgets[key]:SetAlpha(1)
      else
        preview.widgets[key]:SetAlpha(0.5)
      end
      local w, h = text:GetSize()
      preview.widgets[key]:SetSize(w * text:GetScale(), h * text:GetScale())
      preview.widgets[key].details = textDetails

      addonTable.Display.ApplyAnchor(preview.widgets[key], textDetails.anchor)
    end

    wrapper:SetHeight(20 * details.height)
    wrapper.Icon:SetHeight(20 * details.height)
    wrapper.Border:SetHeight(20 * details.height)
    local texBase = 0.95 * (1 - details.height) / 2
    wrapper.Icon:SetTexCoord(0.05, 0.95, 0.05 + texBase, 0.95 - texBase)

    UpdateSelection()
  end

  return container
end

function addonTable.Designer.GenerateOptions(parent, yOffset, xOffset, entries)
  local allFrames = {}

  for _, e in ipairs(entries) do
    local frame
    local function Setter(value)
      if not parent.details then
        return
      end
      local oldValue = e.getter(parent.details)
      e.setter(parent.details, value)
      if type(oldValue) == "table" then
        if not tCompare(oldValue, e.getter(parent.details), 5) then
          addonTable.Designer.Announce()
        end
      elseif oldValue ~= e.getter(parent.details) then
        addonTable.Designer.Announce()
      end
    end
    local function Getter()
      if not parent.details then
        return
      end
      return e.getter(parent.details)
    end
    if e.hide then
      frame = nil
    elseif e.kind == "slider" then
      if e.valuePattern then
        frame = addonTable.CustomiseDialog.Components.GetSlider(parent, e.label, e.min, e.max, function(val) return e.valuePattern:format(val) end, Setter)
      else
        frame = addonTable.CustomiseDialog.Components.GetSlider(parent, e.label, e.min, e.max, e.formatter, Setter)
      end
    elseif e.kind == "dropdown" then
      frame = addonTable.CustomiseDialog.Components.GetBasicDropdown(parent, e.label, function(value)
        if not parent.details then
          return false
        end
        if type(value) == "table" then
          return tCompare(value, e.getter(parent.details))
        else
          return value == e.getter(parent.details)
        end
      end, Setter)
    elseif e.kind == "checkbox" then
      frame = addonTable.CustomiseDialog.Components.GetCheckbox(parent, e.label, 28 + xOffset, Setter)
    elseif e.kind == "colorPicker" then
      frame = addonTable.CustomiseDialog.Components.GetColorPicker(parent, e.label, 28 + xOffset, Setter)
    elseif e.kind == "colorPickerWithCheckbox" then
      frame = addonTable.CustomiseDialog.Components.GetColorPickerWithCheckbox(parent, e.label, 28 + xOffset, Setter)
    elseif e.kind == "autoColors" then
      frame = GetAutomaticColors(parent, e.lockedElements, e.addAlpha)
    elseif e.kind == "auraTextsPositioner" then
      frame = GetAurasTextPositioning(parent, e.icon)
    end

    if frame then
      frame.kind = e.kind
      frame.getInitData = e.getInitData
      frame.Getter = Getter
      if #allFrames == 0 then
        frame:SetPoint("TOP", 0, yOffset)
      else
        frame:SetPoint("TOP", allFrames[#allFrames], "BOTTOM", 0, yOffset)
      end
      table.insert(allFrames, frame)
      yOffset = 0
    elseif e.kind == "spacer" then
      yOffset = -30
    end
  end

  return allFrames
end

function addonTable.Designer.GenerateOptionsTree(container, previewInset, titleText, titleMap)
  local settingsFrames = {}
  local function AddToTab(tab, entries, kind)
    local parent, yOffset = nil, -40
    if kind == "*" then
      parent = tab
    else
      parent = CreateFrame("Frame", nil, tab)
      if tab.lastOption then
        parent:SetPoint("TOP", tab.lastOption, "BOTTOM", 0, -30)
      else
        parent:SetPoint("TOP", 0, yOffset)
      end
      yOffset = 0
      parent:SetPoint("LEFT")
      parent:SetPoint("RIGHT")
      parent:SetHeight(350)
      parent:Hide()
      tab.kindSpecificSettings[kind] = parent
    end

    local allFrames = addonTable.Designer.GenerateOptions(parent, yOffset, 0, entries)

    if parent == tab then
      tab.lastOption = allFrames[#allFrames]
    end

    function parent:UpdateOptions(details)
      parent.details = details
      for _, f in ipairs(allFrames) do
        if f.getInitData then
          f:Init(f.getInitData(details))
        end
        f:SetValue(f.Getter())
      end
    end
  end
  for kind, details in pairs(addonTable.Designer.WidgetsConfig) do
    local settingsContainer = CreateFrame("Frame", nil, container)
    settingsContainer:SetPoint("TOP", previewInset, "BOTTOM")
    settingsContainer:SetPoint("LEFT")
    settingsContainer:SetPoint("RIGHT")
    settingsContainer:SetHeight(300)
    settingsContainer:Hide()
    table.insert(settingsFrames, settingsContainer)

    local tabs = {}
    local tabMap = {}
    local function InitTab(tab, tabButton, label)
      tab:SetPoint("LEFT")
      tab:SetPoint("RIGHT")
      tab:SetHeight(300)
      tab.button = tabButton
      tabButton.kind = label
      tabButton.label = label
      tabButton:SetScript("OnClick", function()
        tabButton:GetParent():SetTab(tabButton.label)
      end)
      tab.kindSpecificSettings = {}

      tabMap[label] = tab
      table.insert(tabs, tab)
      function tab:Set(details)
        if tab.UpdateOptions then
          tab:UpdateOptions(details)
        end
        for subKind, nestedContainer in pairs(self.kindSpecificSettings) do
          if subKind == details.kind then
            nestedContainer.details = nil
            nestedContainer:Show()
            nestedContainer:UpdateOptions(details)
          else
            nestedContainer:Hide()
          end
        end
      end
      function tab:IsFor(details)
        if tab.UpdateOptions then
          return true
        end
        for subKind, nestedContainer in pairs(self.kindSpecificSettings) do
          if subKind == details.kind then
            return true
          end
        end
        return false
      end
    end

    function settingsContainer:IsFor(newKind, details)
      return newKind == kind
    end

    settingsContainer.tabIndex = 1
    local tabManager = CreateFrame("Frame", nil, settingsContainer)
    tabManager:SetPoint("TOP", 0, -5)
    tabManager:SetPoint("LEFT")
    tabManager:SetPoint("RIGHT")
    tabManager:SetHeight(30)
    function tabManager:SetTab(label)
      local currentTab
      local visibleTab
      for index, t in ipairs(tabs) do
        if t.button.label ~= label then
          PanelTemplates_DeselectTab(t.button)
          t:Hide()
        else
          currentTab = t
          settingsContainer.tabIndex = index
        end
        if t.button:IsShown() and not visibleTab then
          visibleTab = t
        end
      end
      if not currentTab.button:IsShown() then
        currentTab:Hide()
        PanelTemplates_DeselectTab(currentTab.button)
        settingsContainer.tabIndex = tIndexOf(tabs, visibleTab)
        currentTab = visibleTab
      end
      PanelTemplates_SelectTab(currentTab.button)
      currentTab.details = nil
      currentTab:Show()
      currentTab:Set(settingsContainer.details)
    end
    function settingsContainer:Set(details)
      settingsContainer.details = details
      local lastTab
      for index, t in ipairs(tabs) do
        local tabButton = t.button
        if t:IsFor(details) then
          tabButton:Show()
          if not lastTab then
            tabButton:SetPoint("TOPLEFT", 20, 0)
          else
            tabButton:SetPoint("TOPLEFT", lastTab, "TOPRIGHT", 5, 0)
          end
          lastTab = t.button
        else
          tabButton:Hide()
        end
      end
      titleText:SetPoint("LEFT", lastTab, "RIGHT", 5, 0)
      tabManager:SetTab(tabs[settingsContainer.tabIndex].button.label)
    end
    if details["*"] then
      for _, tabDetails in ipairs(details["*"]) do
        local tabContainer = CreateFrame("Frame", nil, settingsContainer)
        local tabButton = addonTable.CustomiseDialog.Components.GetTab(tabManager, tabDetails.label)
        InitTab(tabContainer, tabButton, tabDetails.label)
        if #tabDetails.entries > 0 then
          AddToTab(tabContainer, tabDetails.entries, "*")
        end
      end
    end
    for key in pairs(details) do
      if key ~= "*" then
        for _, tabDetails in ipairs(details[key]) do
          if not tabMap[tabDetails.label] then
            local tabContainer = CreateFrame("Frame", nil, settingsContainer)
            local tabButton = addonTable.CustomiseDialog.Components.GetTab(tabManager, tabDetails.label)
            InitTab(tabContainer, tabButton, tabDetails.label)
          end
          AddToTab(tabMap[tabDetails.label], tabDetails.entries, key)
        end
      end
    end

    tabManager.Tabs = {}
    for _, tabContainer in ipairs(tabs) do
      table.insert(tabManager.Tabs, tabContainer.button)
    end
  end

  return settingsFrames
end
