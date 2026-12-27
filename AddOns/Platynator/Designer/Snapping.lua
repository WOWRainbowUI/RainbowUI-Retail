---@class addonTablePlatynator
local addonTable = select(2, ...)

local ignoredSource = {
  ["regions"] = true,
  ["bars"] = true,
}
local ignoredTarget = {
  ["regions"] = true,
}

local pixelStep = 0.5

local function RoundPixel(pixel)
  return Round(pixel / pixelStep) * pixelStep
end

local function NotCircular(mapping, from, to)
  if to == nil then
    return true
  elseif from == to then
    return false
  elseif from.details.anchor.isRelative then
    return NotCircular(mapping, mapping[from.details.anchor.relativeKind][from.details.anchor.relativeIndex], to)
  else
    return true
  end
end

local function HasCenterInList(centers, centerX, centerY, snappingAmount)
  for _, c in ipairs(centers) do
    if math.abs(c[1] - centerX) < snappingAmount and math.abs(c[2]-centerY) < snappingAmount then
      return true
    end
  end
  return false
end

function addonTable.Designer.DetermineSnapPoint(preview, widgets, mapping, sourceIndex, snappingAmount)
  snappingAmount = snappingAmount or 3

  local w = widgets[sourceIndex]
  if ignoredSource[w.kind] or (
    w.kind == "specialBars" and w.details.kind == "healthFillText" and mapping.bars[1] == nil or
    w.kind == "texts" and w.details.kind == "creatureName" and mapping.bars[1] == nil
  ) then
    return
  end

  local left, bottom, width, height = w:GetRect()
  local centerX = (left + width / 2) * w:GetScale()
  local centerY = (bottom + height / 2) * w:GetScale()

  local options = {}

  local barCenters = {}

  for _, target in ipairs(widgets) do
    local leftTarget, bottomTarget, widthTarget, heightTarget = target:GetRect()
    local centerTargetX, centerTargetY
    if leftTarget then
      centerTargetX = (leftTarget + widthTarget / 2) * target:GetScale()
      centerTargetY = (bottomTarget + heightTarget / 2) * target:GetScale()
    end
    if target ~= w and not ignoredTarget[target.kind] and NotCircular(mapping, target, w) and (not IsAltKeyDown() or target.kind == "bars") and (IsControlKeyDown() or not HasCenterInList(barCenters, centerTargetX, centerTargetY, snappingAmount)) then
      if math.abs(centerTargetX - centerX) <= snappingAmount and math.abs(centerTargetY - centerY) <= snappingAmount then
          table.insert(options, {isRelative = true, relativeKind = target.kind, relativeIndex = target.kindIndex, [1] = "CENTER", [2] = "CENTER", [3] = 0, [4] = 0 })
      elseif math.abs(centerTargetX - centerX) <= snappingAmount then
        if centerTargetY > centerY then
          table.insert(options, {isRelative = true, relativeKind = target.kind, relativeIndex = target.kindIndex, [1] = "TOP", [2] = "BOTTOM", [3] = 0, [4] = RoundPixel(centerY - centerTargetY + height/2 + heightTarget/2)  })
        else
          table.insert(options, {isRelative = true, relativeKind = target.kind, relativeIndex = target.kindIndex, [1] = "BOTTOM", [2] = "TOP", [3] = 0, [4] = RoundPixel(centerY - centerTargetY - height/2 - heightTarget/2) })
        end
      elseif math.abs(centerTargetY - centerY) <= snappingAmount then
        if centerTargetX > centerX then
          table.insert(options, {isRelative = true, relativeKind = target.kind, relativeIndex = target.kindIndex, [1] = "RIGHT", [2] = "LEFT", [3] = RoundPixel(centerX - centerTargetX + width/2 + widthTarget/2), [4] = 0 })
        else
          table.insert(options, {isRelative = true, relativeKind = target.kind, relativeIndex = target.kindIndex, [1] = "LEFT", [2] = "RIGHT", [3] = RoundPixel(centerX - centerTargetX - width/2 - widthTarget/2), [4] = 0 })
        end
      end

      if target.kind == "bars" then
        table.insert(barCenters, {centerTargetX, centerTargetY, widthTarget, heightTarget})
      end
    end
  end

  local minDist = math.huge
  local current
  for _, anchor in ipairs(options) do
    local dist = math.max(math.abs(anchor[3]), math.abs(anchor[4]))
    local pass = true
    local target = mapping[anchor.relativeKind][anchor.relativeIndex]
    if target:Intersects(w) and anchor.relativeKind == "bars" and not IsControlKeyDown() then
      dist = 0
    elseif anchor.relativeKind ~= "bars" then
      if anchor[1] == "TOP" then
        for _, bar in ipairs(barCenters) do
          if target:GetBottom() * target:GetScale() >= (bar[2] - bar[4] / 2) - snappingAmount
            and (left + width >= bar[1] - bar[3]/2 - snappingAmount and left <= bar[1] + bar[3]/2 + snappingAmount)
          then
            pass = false
            break
          end
        end
      elseif anchor[1] == "BOTTOM" then
        for _, bar in ipairs(barCenters) do
          if (target:GetBottom() + target:GetHeight()) * target:GetScale() <= (bar[2] + bar[4] / 2) + snappingAmount
            and (left + width >= bar[1] - bar[3]/2 - snappingAmount and left <= bar[1] + bar[3]/2 + snappingAmount)
          then
            pass = false
            break
          end
        end
      elseif anchor[1] == "RIGHT" then
        for _, bar in ipairs(barCenters) do
          if (target:GetLeft() + target:GetWidth()) * target:GetScale() <= (bar[1] + bar[3] / 2) + snappingAmount
            and (bottom + height >= bar[1] - bar[3]/2 - snappingAmount and bottom <= bar[1] + bar[3]/2 + snappingAmount)
          then
            pass = false
            break
          end
        end
      elseif anchor[1] == "LEFT" then
        for _, bar in ipairs(barCenters) do
          if target:GetLeft() * target:GetScale() >= (bar[1] - bar[3] / 2) + snappingAmount
            and (bottom + height >= bar[1] - bar[3]/2 - snappingAmount and bottom <= bar[1] + bar[3]/2 + snappingAmount)
          then
            pass = false
            break
          end
        end
      end
    end
    if pass and dist < minDist then
      minDist = dist
      current = anchor
    end
  end

  return current
end
