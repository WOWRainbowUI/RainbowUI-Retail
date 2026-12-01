---@class addonTablePlatynator
local addonTable = select(2, ...)

local LSM = LibStub("LibSharedMedia-3.0")

function addonTable.Designer.CreateAuraContainers(preview, SetHover, NotifyMouseDown, ForceSelection, ToggleSelection, StartMovingSelection)
  local auraContainers = {
    buffs = CreateFrame("Frame", nil, preview, "PlatynatorPropagateMouseTemplate"),
    debuffs = CreateFrame("Frame", nil, preview, "PlatynatorPropagateMouseTemplate"),
    crowdControl = CreateFrame("Frame", nil, preview, "PlatynatorPropagateMouseTemplate"),
  }
  do
    local textures = {
      buffs = {132117},
      debuffs = {135959},
      crowdControl = {135860},
    }
    local asset = LSM:Fetch("nineslice", "MM: 1px")
    assert(asset)
    local dispelAsset = LSM:Fetch("nineslice", "MM: 4px")
    local dispelColor = CreateColorFromHexString("fffc982f")
    assert(dispelAsset and dispelColor)
    for kind, w in pairs(auraContainers) do
      w:SetSize(10, 10)
      w.Wrapper = CreateFrame("Frame", nil, w)
      w.Wrapper:SetSize(10, 20)
      w.Wrapper:SetPoint("BOTTOMLEFT")
      w:SetFrameStrata("MEDIUM")
      w.count = #textures[kind]
      w.auras = {}
      for index, tex in ipairs(textures[kind]) do
        local buff = CreateFrame("Frame", nil, w.Wrapper, "PlatynatorNameplateBuffButtonTemplate")
        buff.Border = buff:CreateTexture(nil, "OVERLAY")
        buff.Border:SetAllPoints()
        buff.Border:SetScale(asset.scaleModifier)
        buff.Border:SetTexture(asset.file)
        buff.Border:SetTextureSliceMargins(asset.margins.left, asset.margins.top, asset.margins.right, asset.margins.bottom)
        buff.Border:SetVertexColor(0, 0, 0)
        buff.Dispel = CreateFrame("Frame", nil, buff)
        buff.Dispel:SetAllPoints()
        buff.DispelBorder = buff.Dispel:CreateTexture(nil, "OVERLAY")
        buff.DispelBorder:SetAllPoints()
        buff.DispelBorder:SetScale(dispelAsset.scaleModifier)
        buff.DispelBorder:SetTexture(dispelAsset.file)
        buff.DispelBorder:SetTextureSliceMargins(dispelAsset.margins.left, dispelAsset.margins.top, dispelAsset.margins.right, dispelAsset.margins.bottom)
        buff.DispelBorder:SetVertexColor(dispelColor.r, dispelColor.g, dispelColor.b)
        buff:Show()
        buff.Icon:SetTexture(tex)
        buff:SetPoint("LEFT", (index - 1) * 22, 0)
        table.insert(w.auras, buff)
      end
      w.kind = "auras"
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
        if addonTable.Utilities.IsChangesRestricted() then
          addonTable.Dialogs.ShowAcknowledge(addonTable.Locales.CANNOT_ALTER_AURAS_IN_COMBAT)
        else
          ForceSelection(fociOnDown)
          StartMovingSelection()
        end
      end)
      w:SetScript("OnMouseUp", function(_, button)
        if addonTable.Utilities.IsChangesRestricted() then
          addonTable.Dialogs.ShowAcknowledge(addonTable.Locales.CANNOT_ALTER_AURAS_IN_COMBAT)
        else
          ToggleSelection(GetMouseFoci(), button)
        end
      end)
    end
  end

  return auraContainers
end

function addonTable.Designer.CreateRegions(preview, SetHover, NotifyMouseDown, ForceSelection, ToggleSelection, StartMovingSelection)
  local regionWidgets = {
    click = CreateFrame("Frame", nil, preview, "PlatynatorPropagateMouseTemplate"),
    stack = CreateFrame("Frame", nil, preview, "PlatynatorPropagateMouseTemplate"),
  }
  for _, w in pairs(regionWidgets) do
    w.kind = "regions"
    w.visual = w:CreateTexture()
    w.visual:SetAllPoints()
    w.border = w:CreateTexture()
    w.border:SetAllPoints()
    local borderSliceDetails = LSM:Fetch("nineslice", "MM: 4px")
    assert(borderSliceDetails)
    w.border:SetTexture(borderSliceDetails.file)
    w.border:SetScale(borderSliceDetails.scaleModifier)
    w.border:SetTextureSliceMargins(borderSliceDetails.margins.left, borderSliceDetails.margins.top, borderSliceDetails.margins.right, borderSliceDetails.margins.bottom)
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
      ForceSelection(fociOnDown)
      w.details.autoSized = false
      StartMovingSelection()
    end)
    w:SetScript("OnMouseUp", function(_, button)
      ToggleSelection(GetMouseFoci(), button)
    end)
  end
  regionWidgets.click.visual:SetColorTexture(addonTable.Constants.ClickRegionColor.r, addonTable.Constants.ClickRegionColor.g, addonTable.Constants.ClickRegionColor.b, addonTable.Constants.ClickRegionColor.a)
  regionWidgets.click.border:SetVertexColor(addonTable.Constants.ClickRegionBorderColor.r, addonTable.Constants.ClickRegionBorderColor.g, addonTable.Constants.ClickRegionBorderColor.b)
  regionWidgets.stack.visual:SetColorTexture(addonTable.Constants.StackRegionColor.r, addonTable.Constants.StackRegionColor.g, addonTable.Constants.StackRegionColor.b, addonTable.Constants.StackRegionColor.a)
  regionWidgets.stack.border:SetVertexColor(addonTable.Constants.StackRegionBorderColor.r, addonTable.Constants.StackRegionBorderColor.g, addonTable.Constants.StackRegionBorderColor.b)

  return regionWidgets
end
