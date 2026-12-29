---@class addonTablePlatynator
local addonTable = select(2, ...)

function addonTable.Designer.GenerateWidgets(preview, auras, SetHover, NotifyMouseDown, ForceSelection, ToggleSelection, StartMovingSelection)
  local design = addonTable.CustomiseDialog.GetCurrentDesign()

  for _, details in ipairs(design.auras) do
    local container = auras[details.kind]
    container:ClearAllPoints()
    container.details = details
  end

  local widgets, mapping = addonTable.Display.GetWidgets(design, preview, true, auras)
  addonTable.Display.LayerWidgets(widgets)
  for _, w in ipairs(widgets) do
    w:SetClampedToScreen(true)
    if w.kind == "bars" then
      local defaultColor
      if w.details.kind == "health" then
        for _, s in ipairs(w.details.autoColors) do
          if s.kind == "threat" then
            defaultColor = s.colors.warning
            break
          elseif s.kind == "reaction" then
            defaultColor = s.colors.hostile
            break
          end
        end
      elseif w.details.kind == "cast" then
        defaultColor = w.details.autoColors[#w.details.autoColors].colors.cast
      elseif w.details.kind == "energy" then
        defaultColor = w.details.autoColors[#w.details.autoColors].colors.energy
      end
      w.statusBar:SetMinMaxValues(0, 100)
      w.statusBar:SetValue(70)
      if w.details.kind == "cast" then
        if w.details.interruptMarker.asset ~= "MM: Transparency" and not addonTable.Constants.IsMidnightNext then
          w.interruptPositioner:SetMinMaxValues(0, 100)
          w.interruptPositioner:SetValue(0)
          w.interruptMarker:Show()
          w.interruptMarker:SetMinMaxValues(0, 100)
          w.interruptMarker:SetValue(80)
        else
          w.interruptMarker:Hide()
        end
      end
      w.statusBar:GetStatusBarTexture():SetVertexColor(defaultColor.r, defaultColor.g, defaultColor.b)
      if w.details.background.applyColor then
        local mod = w.details.background.color
        w.background:SetVertexColor(defaultColor.r * mod.r, defaultColor.g * mod.g, defaultColor.b * mod.b, mod.a)
      end
      if w.details.kind == "health" then
        w.statusBarAbsorb:SetMinMaxValues(0, 100)
        w.statusBarAbsorb:SetValue(10)
      end
      if w.details.marker.applyColor then
        w.marker:SetVertexColor(defaultColor.r, defaultColor.g, defaultColor.b)
      else
        local color = w.details.marker.color
        w.marker:SetVertexColor(color.r, color.g, color.b)
      end
    elseif w.kind == "texts" then
      local display
      if w.details.kind == "health" then
        local types = w.details.displayTypes
        local percentTail = w.details.showPercentSymbol and "%" or ""
        local values = {
          absolute = AbbreviateNumbers(71255),
          percentage = "71" .. percentTail
        }
        if w.details.significantFigures > 0 then
          values.percentage = (w.abbreviateCallback and w.abbreviateCallback(71.255) or w.abbreviateData and AbbreviateNumbers(71.255, w.abbreviateData)) .. percentTail
        end
        if #types == 2 then
          display = string.format(w.details.formatMultiple, values[types[1]], values[types[2]])
        elseif #types == 1 then
          display = string.format("%s", values[types[1]])
        else
          display = addonTable.Locales.NO_VALUE_UPPER
        end
      elseif w.details.kind == "damageAbsorb" then
        display = "+" .. AbbreviateNumbers(10290)
      elseif w.details.kind == "creatureName" or w.details.kind == "guild" or w.details.kind == "target" or w.details.kind == "castTarget" or w.details.kind == "castInterrupter" then
        if w.details.kind == "guild" then
          display = "Surge of Awesome"
        else
          display = "Cheesanator" .. (w.details.kind ~= "creatureName" and "2?" or "")
        end

        if w.details.applyClassColors then
          local c = RAID_CLASS_COLORS["MAGE"]
          w.text:SetTextColor(c.r, c.g, c.b)
        elseif w.details.autoColors then
          for _, s in ipairs(w.details.autoColors) do
            if s.kind == "classColors" then
              local c = RAID_CLASS_COLORS["MAGE"]
              w.text:SetTextColor(c.r, c.g, c.b)
              break
            elseif s.kind == "threat" then
              local c = s.colors.warning
              w.text:SetTextColor(c.r, c.g, c.b)
              break
            elseif s.kind == "reaction" then
              local c = s.colors.hostile
              w.text:SetTextColor(c.r, c.g, c.b)
              break
            elseif s.kind == "guild" then
              local c = s.colors.guild
              w.text:SetTextColor(c.r, c.g, c.b)
              break
            end
          end
        end
      elseif w.details.kind == "castTimeLeft" then
        display = "1.2"
      elseif w.details.kind == "castSpellName" then
        display = addonTable.Locales.ARCANE_FLURRY
      elseif w.details.kind == "level" then
        display = "60"
      elseif w.details.kind == "quest" then
        if w.details.value == "completed" then
          display = "3/7"
        elseif w.details.value == "remaining" then
          display = "4"
        end
      elseif w.details.kind == "mythicPlusForces" then
        local types = w.details.displayTypes
        local percentTail = w.details.showPercentSymbol and "%" or ""
        local values = {
          absolute = 16,
          percentage = "2.74" .. percentTail
        }
        if #types == 2 then
          display = string.format(w.details.formatMultiple, values[types[1]], values[types[2]])
        elseif #types == 1 then
          display = string.format("%s", values[types[1]])
        else
          display = addonTable.Locales.NO_VALUE_UPPER
        end
      elseif w.details.kind == "energy" or w.details.kind == "threat" then
        display = "50"
        if w.details.showPercentSymbol then
          display = display .. "%"
        end
      elseif w.details.kind == "threatDifferential" then
        display = "+597"
      end
      if display then
        w.text:SetText(display)
        local width, height = w.text:GetSize()
        w:SetSize(width*w.text:GetScale(), height*w.text:GetScale())
      end

    elseif w.kind == "specialBars" and w.details.kind == "power" then
      local points = {}
      local color = w.details.useSpecColors and CreateColor(234/255, 61/255, 247/255) or w.details.fixedColor
      for i = 1, 6 do
        table.insert(points, {set = i <= 4, color = color})
      end
      w:SetValue(points)
    elseif w.kind == "specialBars" and w.details.kind == "healthFillText" then
      local text = "Cheesanator"
      w.background:SetText(text)
      w.foreground:SetText(text)
      w.absorb:SetText(text)
      w.absorbPlacer:SetText(text)
      w.statusBar:SetMinMaxValues(0, 100)
      w.statusBar:SetValue(70)
      w.statusBarAbsorb:SetMinMaxValues(0, 100)
      w.statusBarAbsorb:SetValue(10)
      local width, height = w.foreground:GetSize()
      w:SetSize(width*w.foreground:GetScale(), height*w.foreground:GetScale())
      local defaultColor
      for _, s in ipairs(w.details.autoColors) do
        if s.kind == "classColors" then
          defaultColor = RAID_CLASS_COLORS["MAGE"]
          break
        elseif s.kind == "threat" then
          defaultColor = s.colors.warning
          break
        elseif s.kind == "reaction" then
          defaultColor = s.colors.hostile
          break
        end
      end
      w.foreground:SetTextColor(defaultColor.r, defaultColor.g, defaultColor.b)
      if w.details.background.applyColor then
        local mod = w.details.background.color
        w.background:SetTextColor(defaultColor.r * mod.r, defaultColor.g * mod.g, defaultColor.b * mod.b, mod.a)
      end
    elseif w.kind == "markers" and w.details.kind ~= "class" then
      local asset = addonTable.Assets.Markers[w.details.asset]
      if asset.preview then
        w.marker:SetTexture(asset.preview)
      end
      if w.details.kind == "castIcon" and w.details.square then
        w.background:Show()
      end
    elseif w.kind == "markers" and w.details.kind == "class" then
      w.marker:SetSpriteSheetCell(3, w.assetDetails.rows, w.assetDetails.columns)
    elseif w.kind == "highlights" then
      w:Show()
      if w.details.kind == "animatedBorder" or w.details.kind == "flashing" then
        w.Animation:Play()
      end
    end

    w:SetScript("OnEnter", function()
      if w == GetMouseFoci()[1] then
        SetHover(w, true)
      end
    end)
    w:SetScript("OnLeave", function()
      local foci = GetMouseFoci()
      if foci[1] and foci[1]:GetParent() == preview then
        foci[1]:GetScript("OnEnter")()
      else
        SetHover(w, false)
      end
    end)

    w:SetMovable(true)
    w:EnableMouse(true)
    w:RegisterForDrag("LeftButton")
    w:SetScript("OnMouseDown", function()
      NotifyMouseDown()
    end)
    w:SetScript("OnDragStart", function()
      ForceSelection()
      StartMovingSelection()
    end)
    w:SetScript("OnMouseUp", function(_, button)
      ToggleSelection(GetMouseFoci(), button)
    end)
  end

  return widgets, mapping
end

function addonTable.Designer.UpdateAuras(auraContainers, widgets, mapping)
  local design = addonTable.CustomiseDialog.GetCurrentDesign()
  for _, container in pairs(auraContainers) do
    container:Hide()
  end
  for _, details in ipairs(design.auras) do
    local container = auraContainers[details.kind]
    container:Show()
    if details.kind == "debuffs" then
      container:SetFrameLevel(addonTable.Constants.LayerFrameLevelStep * details.layer + 450)
    elseif details.kind == "buffs" then
      container:SetFrameLevel(addonTable.Constants.LayerFrameLevelStep * details.layer + 450 + 10)
    else
      container:SetFrameLevel(addonTable.Constants.LayerFrameLevelStep * details.layer + 450 + 20)
    end
    local cdText = container.auras[1].Cooldown:GetCountdownFontString()
    cdText:SetFontObject(addonTable.CurrentFont)
    if addonTable.CurrentFontUsesSmoothing then
      cdText:SetTextScale(1)
      cdText:SetScale(details.texts.countdown.scale)
    else
      cdText:SetTextScale(details.texts.countdown.scale)
      cdText:SetScale(1)
    end
    cdText:SetTextColor(details.texts.countdown.color.r, details.texts.countdown.color.g, details.texts.countdown.color.b)
    cdText:SetSmoothScaling(addonTable.CurrentFontUsesSmoothing)
    container.auras[1].Cooldown:SetCooldown(GetTime() - 2.1, 5)
    container.auras[1].Cooldown:Pause()
    if container.auras[1].Cooldown.SetCountdownFormatter then
      container.auras[1].Cooldown:SetCountdownFormatter(details.texts.countdown.showFractions and addonTable.Display.Utilities.GetAuraNumericFormatter() or nil)
    end
    container.auras[1].Cooldown:SetHideCountdownNumbers(not details.texts.countdown.visible)
    container.auras[1].Cooldown:SetDrawSwipe(details.showSwipe)
    container.auras[1].Cooldown:SetDrawEdge(details.showSwipe)
    addonTable.Display.ApplyAnchor(cdText, details.texts.countdown.anchor, addonTable.CurrentFontUsesSmoothing and 1/details.texts.countdown.scale or 1)
    container.auras[1].CountFrame.Count:SetText(2)
    container.auras[1].CountFrame.Count:SetFontObject(addonTable.CurrentFont)
    container.auras[1].CountFrame.Count:SetShown(details.texts.stacks.visible)
    container.auras[1].CountFrame.Count:SetSmoothScaling(addonTable.CurrentFontUsesSmoothing)
    if addonTable.CurrentFontUsesSmoothing then
      container.auras[1].CountFrame.Count:SetTextScale(1)
      container.auras[1].CountFrame.Count:SetScale(details.texts.stacks.scale)
    else
      container.auras[1].CountFrame.Count:SetTextScale(details.texts.stacks.scale)
      container.auras[1].CountFrame.Count:SetScale(1)
    end
    addonTable.Display.ApplyAnchor(container.auras[1].CountFrame.Count, details.texts.stacks.anchor, addonTable.CurrentFontUsesSmoothing and 1/details.texts.stacks.scale or 1)
    container.auras[1].CountFrame.Count:SetTextColor(details.texts.stacks.color.r, details.texts.stacks.color.g, details.texts.stacks.color.b)
    container.auras[1].DispelBorder:SetShown(details.showType)
    container:SetSize(22 * container.count * details.scale, 20 * details.height * details.scale)
    container.Wrapper:SetHeight(20 * details.height)
    container:SetSize(20 * details.scale, 20 * details.height * details.scale)
    container.Wrapper:SetScale(details.scale)
    local anchor = details.anchor[1] or "CENTER"
    container.Wrapper:SetPoint(anchor)
    container.details = details
    local texBase = 0.95 * (1 - details.height) / 2
    for index, aura in ipairs(container.auras) do
      aura:SetHeight(20 * details.height)
      aura.Icon:SetHeight(20 * details.height)
      aura.Border:SetHeight(20 * details.height)
      aura.Icon:SetTexCoord(0.05, 0.95, 0.05 + texBase, 0.95 - texBase)
      aura:SetPoint(anchor, (index - 1) * 22, 0)
    end
    table.insert(widgets, container)
    container:ClearAllPoints()
    addonTable.Display.ApplyAnchor(container, details.anchor, nil, mapping)
  end
end

function addonTable.Designer.UpdateRegions(regionWidgets, widgets, shouldShowRegions)
  local design = addonTable.CustomiseDialog.GetCurrentDesign()
  for _, key in pairs({"click", "stack"}) do
    local details = design.regions[key]
    local w = regionWidgets[key]
    w.details = details
    w.details.kind = key
    w:SetSize(details.width * addonTable.Assets.BarBordersSize.width, details.height * addonTable.Assets.BarBordersSize.height)
    w:SetFrameLevel(9000 + 10 * (key == "click" and 1 or 0))
    addonTable.Display.ApplyAnchor(w, details.anchor)
    w:SetShown(shouldShowRegions)
    table.insert(widgets, w)
  end
end
