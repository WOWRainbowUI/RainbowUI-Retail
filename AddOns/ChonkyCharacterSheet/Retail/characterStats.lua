local addonName, ns = ...
local CCS = ns.CCS

if CCS.CurrentVersion ~= CCS.RETAIL and CCS.CurrentVersion ~= CCS.FOREVER then
    return
end

local option = function(key) return CCS:GetOptionValue(key) end
local L = ns.L  -- grab the localization table
local module = {
    Name = "characterStats",
    CompatibleVersions = { CCS.RETAIL, CCS.FOREVER },
}

CCS.Modules[module.Name] = module

local rowWidth, rowHeight, rowSpacing = 234, 23, 2
local fontsize = 10

function CCS.UpdateMoveSpeed() 
	local rowFrame = _G["CCS_Row_general_movespeed"]
	local fallback = "|cffffd100<" .. L["Secret"] .. ">|r"
    if not rowFrame or not option("showcharacterstats") then return end

	if CCS.AreSecretsDisabled() then 
		if CCS.CurrentVersion == CCS.FOREVER then
			local targetValue = CCS.GetBlizzardStatValue(STAT_MOVEMENT_SPEED)
			rowFrame.rightText:SetText(targetValue or fallback)
		else
			rowFrame.rightText:SetText(fallback)
		end
		return 
	else
		local currentSpeed, runSpeed, flightSpeed, swimSpeed = GetUnitSpeed("player");
		runSpeed = runSpeed/BASE_MOVEMENT_SPEED*100;
		flightSpeed = flightSpeed/BASE_MOVEMENT_SPEED*100;
		swimSpeed = swimSpeed/BASE_MOVEMENT_SPEED*100;
		currentSpeed = currentSpeed/BASE_MOVEMENT_SPEED*100;
		local speed = runSpeed;
		
		if (UnitInVehicle("player")) then
			local vehicleSpeed = GetUnitSpeed("Vehicle")/BASE_MOVEMENT_SPEED*100;
			speed = vehicleSpeed
		elseif IsSwimming("player") then speed = swimSpeed;
		elseif UnitOnTaxi("player") then speed = currentSpeed;
		elseif IsFlying("player") then speed = flightSpeed;
		end

		local speedtext = string.format("%.0f%%", speed)
		rowFrame.rightText:SetText(speedtext)

		return speedtext
	end
end

-- Blizzard's official DR brackets (percent caps + multipliers)  This is from Blizzard and wowhead.
-- https://www.wowhead.com/guide/diminishing-returns-on-secondary-stats-in-world-of-warcraft
local DR_BRACKETS = {
    {30, 1.00},  -- 0% penalty
    {39, 0.90},  -- 10% penalty
    {47, 0.80},  -- 20% penalty
    {54, 0.70},  -- 30% penalty
    {66, 0.60},  -- 40% penalty
    {126, 0.50}, -- 50% penalty
}

local DR_BRACKET_COLORS = {
    { 0.20, 0.80, 0.25, 1.00 }, -- 0-30: green
    { 0.80, 0.80, 0.20, 1.00 }, -- 30-39: yellow-green
    { 1.00, 0.65, 0.10, 1.00 }, -- 39-47: orange
    { 1.00, 0.35, 0.10, 1.00 }, -- 47-54: red-orange
    { 0.90, 0.15, 0.15, 1.00 }, -- 54-66: red
    { 0.65, 0.25, 0.85, 1.00 }, -- 66-126: purple
}

local DR_BRACKET_LABELS = {
    "0-30",
    "30-39",
    "39-47",
    "47-54",
    "54-66",
    "66-126",
}

-- Apply diminishing returns to a raw percent value
local function ApplySecondaryDR(rawPercent)
    local remaining = rawPercent
    local effective = 0
    local lastCap = 0

    for _, bracket in ipairs(DR_BRACKETS) do
        if remaining <= 0 then break end

        local cap, mult = bracket[1], bracket[2]
        local slice = math.min(remaining, cap - lastCap)

        effective = effective + slice * mult
        remaining = remaining - slice
        lastCap = cap
    end

    local percentLost = rawPercent - effective
    return effective, percentLost
end

-- Main DR info function
local function GetStatDRInfo(ratingID)
    local rawRating = GetCombatRating(ratingID)

    -- If no rating, no DR applies
    if CCS.AreSecretsDisabled() or rawRating <= 0 then
        return {
            rawRating = 0,
            rawPercent1 = 0,
            rawPercent2 = 0,
            effectivePercent1 = 0,
            effectivePercent2 = 0,
            percentLost1 = 0,
            percentLost2 = 0,
            ratingLost = 0,
            effectiveRating = 0,
        }
    end

    local rawPercent1, rawPercent2 = 0, 0
    local ratingPercent1, ratingPercent2 = 0, 0
    local effectivePercent1, effectivePercent2 = 0, 0
    local percentLost1, percentLost2 = 0, 0

    -- Versatility: two bonuses
    if ratingID == CR_VERSATILITY_DAMAGE_DONE then
        -- Rating-derived %
        ratingPercent1 = GetCombatRatingBonus(CR_VERSATILITY_DAMAGE_DONE)
        ratingPercent2 = GetCombatRatingBonus(CR_VERSATILITY_DAMAGE_TAKEN)

        -- Total raw % (rating + buffs)
        rawPercent1 = ratingPercent1 + GetVersatilityBonus(CR_VERSATILITY_DAMAGE_DONE)
        rawPercent2 = ratingPercent2 + GetVersatilityBonus(CR_VERSATILITY_DAMAGE_TAKEN)

        -- Apply DR to raw %
        effectivePercent1, percentLost1 = ApplySecondaryDR(rawPercent1)
        effectivePercent2, percentLost2 = ApplySecondaryDR(rawPercent2)

    else
        -- Normal secondary stat
        ratingPercent1 = GetCombatRatingBonus(ratingID)
        rawPercent1 = ratingPercent1

        effectivePercent1, percentLost1 = ApplySecondaryDR(rawPercent1)
    end

    -- Convert % lost → rating lost (must use rating-derived % only)
    local percentPerRating = ratingPercent1 / rawRating
    local ratingLost = percentLost1 / percentPerRating
    local effectiveRating = rawRating - ratingLost

    return {
        rawRating = rawRating,
        rawPercent1 = rawPercent1,
        rawPercent2 = rawPercent2,
        effectivePercent1 = effectivePercent1,
        effectivePercent2 = effectivePercent2,
        percentLost1 = percentLost1,
        percentLost2 = percentLost2,
        ratingLost = ratingLost,
        effectiveRating = effectiveRating,
    }
end

local function GetDRBracketProgress(rawPercent, ratingPerPercent)
    local lastCap = 0
    for _, bracket in ipairs(DR_BRACKETS) do
        local cap = bracket[1]
        if rawPercent <= cap then
            local startP = lastCap
            local endP = cap

            local startR = startP * ratingPerPercent
            local endR   = endP * ratingPerPercent
            local currentR = rawPercent * ratingPerPercent

            return {
                bracketStartPercent = startP,
                bracketEndPercent   = endP,
                bracketStartRating  = startR,
                bracketEndRating    = endR,
                ratingIntoBracket   = currentR - startR,
                ratingRemaining     = endR - currentR,
            }
        end
        lastCap = cap
    end
end

-------------------------------------------------
-- DIMINISHING RETURNS TOOLTIP VISUAL
-------------------------------------------------

local DR_VISUAL_WIDTH   = 340
local DR_VISUAL_HEIGHT  = 122
local DR_VISUAL_INSET   = 7
local DR_BAR_HEIGHT     = 12
local DR_SEGMENT_GAP    = 1

local function GetDRBracketVisualInfo(rawPercent)
    rawPercent = math.max(0, math.min(rawPercent or 0, 126))

    local previousCap = 0

    for index, bracket in ipairs(DR_BRACKETS) do
        local cap = bracket[1]
        local multiplier = bracket[2]

        if rawPercent <= cap then
            local bracketSize = cap - previousCap
            local intoBracket = rawPercent - previousCap
            local progress = 0

            if bracketSize > 0 then
                progress = intoBracket / bracketSize
            end

            return {
                index            = index,
                startPercent     = previousCap,
                endPercent       = cap,
                progress         = math.max(0,math.min(progress, 1)),
                penaltyPercent   = (1 - multiplier) * 100,
                efficiency       = multiplier * 100,
            }
        end

        previousCap = cap
    end

    return {
        index            = #DR_BRACKETS,
        startPercent     = DR_BRACKETS[#DR_BRACKETS - 1][1],
        endPercent       = DR_BRACKETS[#DR_BRACKETS][1],
        progress         = 1,
        penaltyPercent   = 50,
        efficiency       = 50,
    }
end


local function CreateDRTooltipVisual()
    local frame = _G["CCS_DRTooltipVisual"]

    if frame then
        return frame
    end

    frame = CreateFrame("Frame", "CCS_DRTooltipVisual", GameTooltip, "BackdropTemplate")
    frame:SetSize(DR_VISUAL_WIDTH, DR_VISUAL_HEIGHT)
    frame:SetFrameStrata("TOOLTIP")
    frame:SetFrameLevel(GameTooltip:GetFrameLevel() + 10)
    frame:EnableMouse(false)
    frame:Hide()

    frame:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        edgeSize = 10,
        insets = { left = 3, right = 3, top = 3, bottom = 3 },
    })
    frame:SetBackdropColor(0.025, 0.025, 0.025, 0.96)
    frame:SetBackdropBorderColor(0.45, 0.45, 0.45, 1)

    -------------------------------------------------
    -- Title
    -------------------------------------------------
    frame.title = frame:CreateFontString(nil, "OVERLAY", "GameTooltipText")
    frame.title:SetPoint("TOPLEFT", frame, "TOPLEFT", DR_VISUAL_INSET, -7)
    frame.title:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -DR_VISUAL_INSET, -7)
    frame.title:SetHeight(14)
    frame.title:SetJustifyH("LEFT")
    frame.title:SetJustifyV("MIDDLE")
    frame.title:SetWordWrap(false)
    frame.title:SetTextColor(1.00, 0.82, 0.00, 1.00)
    frame.title:SetDrawLayer("OVERLAY", 7)

    -------------------------------------------------
    -- Current bracket and penalty
    -------------------------------------------------
    frame.bracketText = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    frame.bracketText:SetPoint("TOPLEFT", frame.title, "BOTTOMLEFT", 0, -2)
    frame.bracketText:SetPoint("TOPRIGHT", frame.title, "BOTTOMRIGHT", 0, -2)
    frame.bracketText:SetHeight(12)
    frame.bracketText:SetJustifyH("LEFT")
    frame.bracketText:SetJustifyV("MIDDLE")
    frame.bracketText:SetWordWrap(false)
    frame.bracketText:SetTextColor(0.78, 0.78, 0.78, 1.00)
    frame.bracketText:SetDrawLayer("OVERLAY", 7)

    -------------------------------------------------
    -- Rating range
    -------------------------------------------------
    frame.ratingRangeText = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    frame.ratingRangeText:SetPoint("TOPLEFT", frame.bracketText, "BOTTOMLEFT", 0, -1)
    frame.ratingRangeText:SetPoint("TOPRIGHT", frame.bracketText, "BOTTOMRIGHT", 0, -1)
    frame.ratingRangeText:SetHeight(12)
    frame.ratingRangeText:SetJustifyH("LEFT")
    frame.ratingRangeText:SetJustifyV("MIDDLE")
    frame.ratingRangeText:SetWordWrap(false)
    frame.ratingRangeText:SetTextColor(0.64, 0.64, 0.64, 1.00)
    frame.ratingRangeText:SetDrawLayer("OVERLAY", 7)

    -------------------------------------------------
    -- Bar container
    -------------------------------------------------
    frame.bar = CreateFrame("Frame", nil, frame)
    frame.bar:SetPoint("TOPLEFT", frame, "TOPLEFT", DR_VISUAL_INSET, -57)
    frame.bar:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -DR_VISUAL_INSET, -57)
    frame.bar:SetHeight(DR_BAR_HEIGHT)
    frame.bar:SetFrameLevel(frame:GetFrameLevel() + 1)

    frame.bar.background = frame.bar:CreateTexture(nil, "BACKGROUND")
    frame.bar.background:SetAllPoints()
    frame.bar.background:SetColorTexture(0.04, 0.04, 0.04, 1)

    -------------------------------------------------
    -- Previous, current, and next bracket slots
    -------------------------------------------------
    frame.slots = {}

    for slotIndex = 1, 3 do
        local slot = CreateFrame("Frame", nil, frame.bar)
        frame.slots[slotIndex] = slot

        ---------------------------------------------
        -- Dim bracket background
        ---------------------------------------------
        slot.background = slot:CreateTexture(nil, "BACKGROUND")
        slot.background:SetAllPoints()

        ---------------------------------------------
        -- Bracket progress fill
        ---------------------------------------------
        slot.fill = slot:CreateTexture(nil, "ARTWORK")
        slot.fill:SetPoint("TOPLEFT", slot, "TOPLEFT", 0, 0)
        slot.fill:SetPoint("BOTTOMLEFT", slot, "BOTTOMLEFT", 0, 0)

        ---------------------------------------------
        -- Current bracket highlight
        ---------------------------------------------
        slot.highlight = slot:CreateTexture(nil, "OVERLAY")
        slot.highlight:SetAllPoints()
        slot.highlight:SetColorTexture(1, 1, 1, 0.12)
        slot.highlight:Hide()

        ---------------------------------------------
        -- Divider between brackets
        ---------------------------------------------
        slot.divider = slot:CreateTexture(nil, "OVERLAY")
        slot.divider:SetColorTexture(0, 0, 0, 0.90)
        slot.divider:SetWidth(DR_SEGMENT_GAP)
        slot.divider:SetPoint("TOPRIGHT", slot, "TOPRIGHT", 0, 0)
        slot.divider:SetPoint("BOTTOMRIGHT", slot, "BOTTOMRIGHT", 0, 0)

        ---------------------------------------------
        -- Bracket label below segment
        ---------------------------------------------
        slot.label = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        slot.label:SetJustifyH("CENTER")
        slot.label:SetJustifyV("MIDDLE")
        slot.label:SetWordWrap(false)
        slot.label:SetTextColor(0.72, 0.72, 0.72, 1)

        slot:Hide()
        slot.label:Hide()
    end

    -------------------------------------------------
    -- Current-position marker
    -------------------------------------------------
    frame.marker = frame.bar:CreateTexture(nil, "OVERLAY", nil, 7)
    frame.marker:SetTexture("Interface\\Buttons\\WHITE8X8")
    frame.marker:SetColorTexture(1, 1, 1, 1)
    frame.marker:SetSize(2, DR_BAR_HEIGHT + 6)
    frame.marker:Hide()

    -------------------------------------------------
    -- Marker glow
    -------------------------------------------------
    frame.markerGlow = frame.bar:CreateTexture(nil, "OVERLAY", nil, 6)
    frame.markerGlow:SetTexture("Interface\\Buttons\\WHITE8X8")
    frame.markerGlow:SetColorTexture(1, 0.82, 0, 0.35)
    frame.markerGlow:SetSize(6, DR_BAR_HEIGHT + 4)
    frame.markerGlow:Hide()

    -------------------------------------------------
    -- Raw percentage and rating
    -------------------------------------------------
    frame.currentValue = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    frame.currentValue:SetPoint("TOPLEFT", frame.bar, "BOTTOMLEFT", 0, -17)
    frame.currentValue:SetPoint("TOPRIGHT", frame.bar, "BOTTOMRIGHT", 0, -17)
    frame.currentValue:SetHeight(12)
    frame.currentValue:SetJustifyH("CENTER")
    frame.currentValue:SetJustifyV("MIDDLE")
    frame.currentValue:SetWordWrap(false)
    frame.currentValue:SetTextColor(1, 1, 1, 1)
    frame.currentValue:SetDrawLayer("OVERLAY", 7)

    -------------------------------------------------
    -- Progress through current bracket
    -------------------------------------------------
    frame.progressValue = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    frame.progressValue:SetPoint("TOPLEFT", frame.currentValue, "BOTTOMLEFT", 0, -2)
    frame.progressValue:SetPoint("TOPRIGHT", frame.currentValue, "BOTTOMRIGHT", 0, -2)
    frame.progressValue:SetHeight(12)
    frame.progressValue:SetJustifyH("CENTER")
    frame.progressValue:SetJustifyV("MIDDLE")
    frame.progressValue:SetWordWrap(false)
    frame.progressValue:SetDrawLayer("OVERLAY", 7)

    -------------------------------------------------
    -- Effective percentage, rating, and loss
    -------------------------------------------------
    frame.effectiveValue = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    frame.effectiveValue:SetPoint("TOPLEFT", frame.progressValue, "BOTTOMLEFT", 0, -12)
    frame.effectiveValue:SetPoint("TOPRIGHT", frame.progressValue, "BOTTOMRIGHT", 0, -12)
    frame.effectiveValue:SetHeight(12)
    frame.effectiveValue:SetJustifyH("CENTER")
    frame.effectiveValue:SetJustifyV("MIDDLE")
    frame.effectiveValue:SetWordWrap(false)
    frame.effectiveValue:SetDrawLayer("OVERLAY", 7)
    frame.effectiveValue:Hide()

    return frame
end

local function UpdateDRTooltipVisual(tooltip, DRtable)
    local frame = CreateDRTooltipVisual()

    if not tooltip
        or not DRtable
        or option("show_diminishing_returns") ~= true
        or CCS.AreSecretsDisabled()
        or not DRtable.rawPercent1
        or not DRtable.rawRating
        or DRtable.rawRating <= 0
    then
        frame:Hide()
        return
    end

    -------------------------------------------------
    -- Clamp percentage to DR cap
    -------------------------------------------------
    local rawPercent = math.max(0, math.min(DRtable.rawPercent1, 126))
    local visualInfo = GetDRBracketVisualInfo(rawPercent)

    if not visualInfo then
        frame:Hide()
        return
    end

    -------------------------------------------------
    -- Rounded rating values
    -------------------------------------------------
    local rawRating = math.floor((DRtable.rawRating or 0) + 0.5)
    local effectiveRating = math.floor((DRtable.effectiveRating or 0) + 0.5)
    local ratingLost = math.floor((DRtable.ratingLost or 0) + 0.5)
    local effectivePercent = DRtable.effectivePercent1 or rawPercent
    local showEffectiveLine = ratingLost > 0

    -------------------------------------------------
    -- Calculate rating per raw percentage point
    -------------------------------------------------
    local ratingPerPercent = 0

    if rawPercent > 0 then
        ratingPerPercent = DRtable.rawRating / rawPercent
    end

    -------------------------------------------------
    -- Determine rating range and progress
    -------------------------------------------------
    local bracketProgress

    if ratingPerPercent > 0 and ratingPerPercent < math.huge then
        bracketProgress = GetDRBracketProgress(rawPercent, ratingPerPercent)
    end

    -------------------------------------------------
    -- Build displayed text
    -------------------------------------------------
    local titleText = L["Diminishing Returns Bracket"] or "Diminishing Returns Bracket"

    local bracketText = string.format(
        "%s: %.0f%% - %.0f%% (%.0f%% %s)",
        L["Current bracket"] or "Current bracket",
        visualInfo.startPercent,
        visualInfo.endPercent,
        visualInfo.penaltyPercent,
        L["Penalty"] or "Penalty"
    )

    local ratingRangeText = L["Rating range"] or "Rating range"
    local progressText = ""
    local currentValueText
    local effectiveValueText = ""

    if bracketProgress then
        local startRating = math.floor(bracketProgress.bracketStartRating + 0.5)
        local endRating = math.floor(bracketProgress.bracketEndRating + 0.5)
        local ratingIntoBracket = math.max(0, math.floor(bracketProgress.ratingIntoBracket + 0.5))
        local ratingRemaining = math.max(0, math.floor(bracketProgress.ratingRemaining + 0.5))

        ratingRangeText = string.format(
            "%s: %s - %s",
            L["Rating range"] or "Rating range",
            BreakUpLargeNumbers(startRating),
            BreakUpLargeNumbers(endRating)
        )

        progressText = string.format(
            "|cff00d100%s %s|r  " .. "|cffaaaaaa - |r  " .. "|cffffa040%s %s|r",
            BreakUpLargeNumbers(ratingIntoBracket),
            L["Into bracket"] or "into bracket",
            BreakUpLargeNumbers(ratingRemaining),
            L["to next"] or "to next"
        )
    end

    currentValueText = string.format(
        "|cffffffff%.2f%%|r  |cffaaaaaa(%s %s)|r",
        rawPercent,
        BreakUpLargeNumbers(rawRating),
        L["rating"] or "rating"
    )

    if showEffectiveLine then
        effectiveValueText = string.format(
            "|cff68ccef%s: %.2f%% (%s %s)|r  " .. "|cffff5555(-%s %s)|r",
            L["STAT_DR_EFFECTIVE"] or "Effective",
            effectivePercent,
            BreakUpLargeNumbers(effectiveRating),
            L["rating"] or "rating",
            BreakUpLargeNumbers(ratingLost),
            L["rating"] or "rating"
        )
    end

    -------------------------------------------------
    -- Attach beneath tooltip with fixed width
    -------------------------------------------------
    frame:ClearAllPoints()
    frame:SetPoint("TOPLEFT", tooltip, "BOTTOMLEFT", 0, 0)
    frame:SetWidth(DR_VISUAL_WIDTH)

    if showEffectiveLine then
        frame:SetHeight(DR_VISUAL_HEIGHT + 20)
    else
        frame:SetHeight(DR_VISUAL_HEIGHT)
    end

    -------------------------------------------------
    -- Apply text
    -------------------------------------------------
    frame.title:SetText(titleText)
    frame.bracketText:SetText(bracketText)
    frame.ratingRangeText:SetText(ratingRangeText)
    frame.currentValue:SetText(currentValueText)
    frame.progressValue:SetText(progressText)

    if showEffectiveLine then
        frame.effectiveValue:SetText(effectiveValueText)
        frame.effectiveValue:Show()
    else
        frame.effectiveValue:SetText("")
        frame.effectiveValue:Hide()
    end

    -------------------------------------------------
    -- Determine visible brackets
    -------------------------------------------------
    local currentIndex = visualInfo.index
    local visibleBrackets

    if currentIndex == 1 then
        ---------------------------------------------
        -- First bracket:
        -- 75% current, 25% next
        ---------------------------------------------
        visibleBrackets = {
            { bracketIndex = currentIndex,     role = "current", widthRatio = 0.75 },
            { bracketIndex = currentIndex + 1, role = "next",    widthRatio = 0.25 },
        }

    elseif currentIndex == #DR_BRACKETS then
        ---------------------------------------------
        -- Final bracket:
        -- 25% previous, 75% current
        ---------------------------------------------
        visibleBrackets = {
            { bracketIndex = currentIndex - 1, role = "previous", widthRatio = 0.25 },
            { bracketIndex = currentIndex,     role = "current",  widthRatio = 0.75 },
        }

    else
        ---------------------------------------------
        -- Middle bracket:
        -- 20% previous, 60% current, 20% next
        ---------------------------------------------
        visibleBrackets = {
            { bracketIndex = currentIndex - 1, role = "previous", widthRatio = 0.20 },
            { bracketIndex = currentIndex,     role = "current",  widthRatio = 0.60 },
            { bracketIndex = currentIndex + 1, role = "next",     widthRatio = 0.20 },
        }
    end

    -------------------------------------------------
    -- Reset reusable slots
    -------------------------------------------------
    for _, slot in ipairs(frame.slots) do
        slot:Hide()
        slot.label:Hide()
        slot.highlight:Hide()
        slot.divider:Show()
        slot.fill:SetWidth(0.001)
    end

    -------------------------------------------------
    -- Lay out visible brackets
    -------------------------------------------------
    local availableWidth = DR_VISUAL_WIDTH - (DR_VISUAL_INSET * 2)
    local xOffset = 0
    local currentSlot
    local currentSlotWidth = 0

    for slotIndex, slotInfo in ipairs(visibleBrackets) do
        local slot = frame.slots[slotIndex]
        local bracketIndex = slotInfo.bracketIndex
        local slotWidth = availableWidth * slotInfo.widthRatio
        local color = DR_BRACKET_COLORS[bracketIndex]
        local bracketEnd = DR_BRACKETS[bracketIndex][1]
        local bracketStart = 0

        if bracketIndex > 1 then
            bracketStart = DR_BRACKETS[bracketIndex - 1][1]
        end

        ---------------------------------------------
        -- Position and size slot
        ---------------------------------------------
        slot:ClearAllPoints()
        slot:SetPoint("TOPLEFT", frame.bar, "TOPLEFT", xOffset, 0)
        slot:SetSize(slotWidth, DR_BAR_HEIGHT)
        slot:Show()

        ---------------------------------------------
        -- Apply bracket colors
        ---------------------------------------------
        slot.background:SetColorTexture(color[1] * 0.22, color[2] * 0.22, color[3] * 0.22, 0.95)
        slot.fill:SetColorTexture(color[1], color[2], color[3], color[4])

        ---------------------------------------------
        -- Set bracket fill
        ---------------------------------------------
        if slotInfo.role == "previous" then
            slot.fill:SetWidth(slotWidth)

        elseif slotInfo.role == "current" then
            slot.fill:SetWidth(math.max(1, slotWidth * visualInfo.progress))
            slot.highlight:Show()

            currentSlot = slot
            currentSlotWidth = slotWidth
        else
            slot.fill:SetWidth(0.001)
        end

        ---------------------------------------------
        -- Position bracket label
        ---------------------------------------------
        slot.label:ClearAllPoints()
        slot.label:SetPoint("TOP", slot, "BOTTOM", 0, -3)
        slot.label:SetWidth(slotWidth)
        slot.label:SetHeight(12)
        slot.label:SetText(string.format("%.0f-%.0f%%", bracketStart, bracketEnd))

        if slotInfo.role == "current" then
            slot.label:SetTextColor(1, 1, 1, 1)
        else
            slot.label:SetTextColor(0.55, 0.55, 0.55, 1)
        end

        slot.label:Show()

        xOffset = xOffset + slotWidth
    end

    -------------------------------------------------
    -- Remove divider from final visible bracket
    -------------------------------------------------
    local finalVisibleSlot = frame.slots[#visibleBrackets]

    if finalVisibleSlot then
        finalVisibleSlot.divider:Hide()
    end

    -------------------------------------------------
    -- Position marker within current bracket
    -------------------------------------------------
    if currentSlot then
        local markerOffset = currentSlotWidth * visualInfo.progress
        markerOffset = math.max(1, math.min(markerOffset, currentSlotWidth - 1))

        frame.marker:ClearAllPoints()
        frame.marker:SetPoint("CENTER", currentSlot, "LEFT", markerOffset, 0)

        frame.markerGlow:ClearAllPoints()
        frame.markerGlow:SetPoint("CENTER", frame.marker, "CENTER", 0, 0)

        frame.marker:Show()
        frame.markerGlow:Show()
    else
        frame.marker:Hide()
        frame.markerGlow:Hide()
    end

    frame:Show()
end

local function HideDRTooltipVisual()
    local frame = _G["CCS_DRTooltipVisual"]

    if frame then
        frame:Hide()
    end
end

function CCS:RestoreCharacterStatsPane()
	if CCS.CurrentVersion ~= CCS.FOREVER then
		CharacterStatsPane.ItemLevelCategory:SetPoint("TOP", CharacterStatsPane, "TOP", -3, 2)
		CharacterStatsPane.ClassBackground:SetAlpha(1)
	elseif CCS.CurrentVersion == CCS.FOREVER then
        CharacterStatsPaneScrollBox:ClearAllPoints()
        CharacterStatsPaneScrollBox:SetPoint("TOPLEFT", CharacterFrameRightPaneHostStoneBg, "BOTTOMLEFT", 0, 0)
        CharacterStatsPaneScrollBox:SetPoint("BOTTOMRIGHT", CharacterFrameRightPaneHost, "BOTTOMRIGHT", 0, 0)
	end
    -- Re-register default events
    CharacterStatsPane:RegisterUnitEvent("UNIT_STATS", "player")
    CharacterStatsPane:RegisterUnitEvent("UNIT_RESISTANCES", "player")
    CharacterStatsPane:RegisterUnitEvent("UNIT_ATTACK_POWER", "player")
    CharacterStatsPane:RegisterUnitEvent("UNIT_RANGED_ATTACK_POWER", "player")
    CharacterStatsPane:RegisterUnitEvent("UNIT_DAMAGE", "player")
    CharacterStatsPane:RegisterUnitEvent("UNIT_ATTACK_SPEED", "player")
    CharacterStatsPane:RegisterUnitEvent("UNIT_MAXHEALTH", "player")
    CharacterStatsPane:RegisterUnitEvent("UNIT_AURA", "player")
    CharacterStatsPane:RegisterUnitEvent("UNIT_POWER_UPDATE", "player")

    CharacterStatsPane:RegisterEvent("PLAYER_LEVEL_UP")
    CharacterStatsPane:RegisterEvent("PLAYER_ENTERING_WORLD")
    CharacterStatsPane:RegisterEvent("COMBAT_RATING_UPDATE")
    CharacterStatsPane:RegisterEvent("MASTERY_UPDATE")
    CharacterStatsPane:RegisterEvent("SPEED_UPDATE")
    CharacterStatsPane:RegisterEvent("LIFESTEAL_UPDATE")
    CharacterStatsPane:RegisterEvent("AVOIDANCE_UPDATE")
    CharacterStatsPane:RegisterEvent("PLAYER_TALENT_UPDATE")
    CharacterStatsPane:RegisterEvent("PLAYER_EQUIPMENT_CHANGED")
    CharacterStatsPane:RegisterEvent("PLAYER_DAMAGE_DONE_MODS")
    CharacterStatsPane:RegisterEvent("ACTIVE_TALENT_GROUP_CHANGED")
    CharacterStatsPane:RegisterEvent("UNIT_MODEL_CHANGED")
    if _G["CCS_stat_sf"] then _G["CCS_stat_sf"]:Hide() end
end

local StatOrder = {"CriticalStrike","Haste","Mastery","Versatility"}

local StatMap = {
    Mastery       = {name=ITEM_MOD_MASTERY_RATING_SHORT, rating=CR_MASTERY},
    CriticalStrike= {name=ITEM_MOD_CRIT_RATING_SHORT,    rating=CR_CRIT_SPELL},
    Haste         = {name=ITEM_MOD_HASTE_RATING_SHORT,   rating=CR_HASTE_SPELL},
    Versatility   = {name=STAT_VERSATILITY,              rating=CR_VERSATILITY_DAMAGE_DONE},
}

local cachedPriorityLookup = {
    Mastery = 1,
    CriticalStrike = 2,
    Haste = 3,
    Versatility = 4,
}

-- Returns the key used to store/read the active mode for the current spec.
local function GetActiveModeKey()
    local specIdx = GetSpecialization() or 1
    return "spec_" .. specIdx .. "_priority_mode"
end

-- Returns the priority_slots array for the current context.
-- When use_per_spec_priority is ON each spec has its own independent slot list
-- stored as spec_N_priority_slots.  On first access for a spec the global
-- priority_slots array is deep-copied as the starting point so the user
-- doesn't begin with an empty list.
local function GetActiveSlots()
    if not CCS.CurrentProfile then return {} end
    if not CCS.CurrentProfile.priority_slots then
        CCS.CurrentProfile.priority_slots = {}
    end
    local specIdx = GetSpecialization() or 1
    local key     = "spec_" .. specIdx .. "_priority_slots"
    if not CCS.CurrentProfile[key] then
        local copy = {}
        for _, s in ipairs(CCS.CurrentProfile.priority_slots) do
            table.insert(copy, {
                name    = s.name,
                enabled = s.enabled,
                s1      = s.s1,
                s2      = s.s2,
                s3      = s.s3,
                s4      = s.s4,
            })
        end
        CCS.CurrentProfile[key] = copy
    end
    return CCS.CurrentProfile[key]
end

-- Returns the canonical active priority mode.
-- Modes: "slot_N" (N = 1-based index into priority_slots), "wowhead", or "none".
-- Handles migration from legacy flat option keys, and per-spec storage.
local function GetActiveMode()
    if not CCS.CurrentProfile or UnitLevel("player") < 80 then return "none" end
	if option("show_secondarypriority") then return "wowhead" end
	
    -- One-time migration from legacy "mythic"/"raid" flat option keys -> priority_slots array
    if not CCS.CurrentProfile._priority_slots_migrated then
        -- Step 1: migrate old mythic/raid keys to custom_priority_slot_N_* flat keys
        if CCS.CurrentProfile.use_custom_priority_mythic then
            CCS.CurrentProfile.custom_priority_slot_1_enabled = true
            for i = 1, 4 do
                local v = CCS.CurrentProfile["custom_priority_mythic_" .. i]
                if v then CCS.CurrentProfile["custom_priority_slot_1_" .. i] = v end
            end
        end
        if CCS.CurrentProfile.use_custom_priority_raid then
            CCS.CurrentProfile.custom_priority_slot_2_enabled = true
            for i = 1, 4 do
                local v = CCS.CurrentProfile["custom_priority_raid_" .. i]
                if v then CCS.CurrentProfile["custom_priority_slot_2_" .. i] = v end
            end
        end
        CCS.CurrentProfile._priority_slots_migrated = true
    end

    -- Step 2: migrate flat custom_priority_slot_N_* keys → priority_slots array
    if not CCS.CurrentProfile.priority_slots then
        CCS.CurrentProfile.priority_slots = {}
        for n = 1, 8 do
            local k = "custom_priority_slot_" .. n
            if CCS.CurrentProfile[k .. "_enabled"] ~= nil then
                table.insert(CCS.CurrentProfile.priority_slots, {
                    name    = CCS.CurrentProfile[k .. "_name"] or ("Slot " .. n),
                    enabled = CCS.CurrentProfile[k .. "_enabled"] == true,
                    s1      = CCS.CurrentProfile[k .. "_1"] or "Mastery",
                    s2      = CCS.CurrentProfile[k .. "_2"] or "CriticalStrike",
                    s3      = CCS.CurrentProfile[k .. "_3"] or "Haste",
                    s4      = CCS.CurrentProfile[k .. "_4"] or "Versatility",
                })
            end
        end
    end

    local slots   = GetActiveSlots()
    local modeKey = GetActiveModeKey()
    local mode    = CCS.CurrentProfile[modeKey] or "wowhead"
    -- Migrate old literal mode names to slot names
    if mode == "mythic" then mode = "slot_1" end
    if mode == "raid"   then mode = "slot_2" end

    local hw = option("show_secondarypriority")

    -- Check if any priority option is enabled
    local anyEnabled = hw
    if not anyEnabled then
        for n = 1, #slots do
            if slots[n].enabled then anyEnabled = true; break end
        end
    end
    if not anyEnabled then
        CCS.CurrentProfile[modeKey] = "none"
        return "none"
    end

    -- If the stored mode's slot is now disabled, snap to the next valid mode
    local slotNum = mode:match("^slot_(%d+)$")
    if slotNum then
        local n = tonumber(slotNum)
        if not slots[n] or not slots[n].enabled then
            mode = nil
            for i = 1, #slots do
                if slots[i].enabled then mode = "slot_" .. i; break end
            end
            mode = mode or (hw and "wowhead") or "none"
        end
    elseif (mode == "wowhead" or mode == "none") and not hw then
        mode = nil
        for i = 1, #slots do
            if slots[i].enabled then mode = "slot_" .. i; break end
        end
        mode = mode or "none"
    end

    CCS.CurrentProfile[modeKey] = mode
    return mode
end

-- Returns a short display name for the current active mode, e.g. "Secondary (PvP Prio)".
local function GetActiveModeDisplayName()
    local mode = GetActiveMode()
    if mode == "none" then return L["Secondary"] or "Secondary" end
    if mode == "wowhead" then return (L["Secondary"] or "Secondary") .. " (Wowhead)" end
    local n = mode:match("^slot_(%d+)$")
    if n then
        local slots = GetActiveSlots()
        local slot  = slots[tonumber(n)]
        local name  = (slot and slot.name) or ("Slot " .. n)
        return L["Secondary"] .. " (" .. name .. ")"
    end
    return L["Secondary"] or "Secondary"
end

local function ShouldShowPriority()
    return GetActiveMode() ~= "none"
end

local function GetSortedStats(classID, specID, heroID)
    local mode = GetActiveMode()
    local slotNum = mode:match("^slot_(%d+)$")
    local priorities = nil

    if slotNum then
        local n    = tonumber(slotNum)
        local slots = GetActiveSlots()
        local slot  = slots[n]
        if slot then
            local mapping = {
                [slot.s1 or "Mastery"]        = 1,
                [slot.s2 or "CriticalStrike"] = 2,
                [slot.s3 or "Haste"]          = 3,
                [slot.s4 or "Versatility"]    = 4,
            }
            priorities = {mapping["Mastery"] or 5, mapping["CriticalStrike"] or 5, mapping["Haste"] or 5, mapping["Versatility"] or 5}
        end
    end

    if not priorities then
        if not classID or not specID or not heroID or not option("show_secondarypriority") then
            local fallback = {}
            for i,stat in ipairs(StatOrder) do
                table.insert(fallback, {
                    stat   = stat,
                    prio   = i,
                    tie    = i,
                    name   = StatMap[stat].name,
                    rating = StatMap[stat].rating,
                })
            end
            return fallback
        end

        local classTable = CCS.ClassSpecStatPriority[classID]
        local specTable = classTable and classTable[specID]
        priorities = specTable and specTable[heroID]
    end

    if not priorities then
        local fallback = {}
        for i,stat in ipairs(StatOrder) do
            table.insert(fallback, {
                stat   = stat,
                prio   = i,
                tie    = i,
                name   = StatMap[stat].name,
                rating = StatMap[stat].rating,
            })
        end
        return fallback
    end

    -- build array of {statName, priority, tieIndex, localized name, rating constant}
    local stats = {
        {stat="Mastery",        prio=priorities[1], tie=1, name=StatMap.Mastery.name,        rating=StatMap.Mastery.rating},
        {stat="CriticalStrike", prio=priorities[2], tie=2, name=StatMap.CriticalStrike.name, rating=StatMap.CriticalStrike.rating},
        {stat="Haste",          prio=priorities[3], tie=3, name=StatMap.Haste.name,          rating=StatMap.Haste.rating},
        {stat="Versatility",    prio=priorities[4], tie=4, name=StatMap.Versatility.name,    rating=StatMap.Versatility.rating},
    }

    table.sort(stats, function(a,b)
        if a.prio == b.prio then
            return a.tie < b.tie
        else
            return a.prio < b.prio
        end
    end)

    -- update the cached lookup table using sorted RANK (position 1-4), not raw prio value
    for rank, statInfo in ipairs(stats) do
			cachedPriorityLookup[statInfo.stat] = rank
    end

    return stats
end

-------------------------------------------------
-- ATTRIBUTE STAT FUNCTIONS
-------------------------------------------------
local function GetStatPrimary() 
	local leftText, rightText, tt_name, tt_desc, isZero, isApplicable = "","|cffffd100<" .. L["Secret"] .. ">|r","","",false,true
	local link = nil
	local spec = GetSpecialization()
	local _, _, _, _, _, primaryStat = GetSpecializationInfo(spec)
	local role = GetSpecializationRole(spec);
	local tmp_stat_name = {ITEM_MOD_STRENGTH_SHORT, ITEM_MOD_AGILITY_SHORT, ITEM_MOD_STAMINA_SHORT, ITEM_MOD_INTELLECT_SHORT, ITEM_MOD_SPIRIT_SHORT};
	local tmp_stat_value= 0
	local statIndex
	local stat, effectiveStat, posBuff, negBuff
	
	if primaryStat == 1 then 
		tmp_stat_value, effectiveStat, posBuff, negBuff = UnitStat("player", 1);
		tt_desc = DEFAULT_STAT1_TOOLTIP;
	elseif primaryStat == 2 then 
		tmp_stat_value, effectiveStat, posBuff, negBuff = UnitStat("player", 2);
		tt_desc = DEFAULT_STAT2_TOOLTIP;
	else 
		tmp_stat_value, effectiveStat, posBuff, negBuff = UnitStat("player", 4);
		tt_desc = DEFAULT_STAT4_TOOLTIP;
	end

	if CCS.AreSecretsDisabled() then
		isZero = false
	else
		isZero = (tmp_stat_value == 0)
	end
	
	leftText=tmp_stat_name[primaryStat]
	rightText=BreakUpLargeNumbers(tmp_stat_value)
	
	stat = tmp_stat_value;
	
	local effectiveStatDisplay = BreakUpLargeNumbers(effectiveStat);
	statIndex = primaryStat;
	-- Set the tooltip text
	
	local tooltipText = ""

	-- Strength
	if ( statIndex == LE_UNIT_STAT_STRENGTH ) then
		local attackPower = tmp_stat_value --GetAttackPowerForStat(statIndex,tmp_stat_value);
		if (HasAPEffectsSpellPower()) then
			tt_desc = STAT_TOOLTIP_BONUS_AP_SP;
		end
		if (not primaryStat or primaryStat == LE_UNIT_STAT_STRENGTH) then
			tt_desc = format(tt_desc, BreakUpLargeNumbers(attackPower));
			if ( role == "TANK" ) and not CCS.AreSecretsDisabled() then
				local increasedParryChance = GetParryChanceFromAttribute();
				if ( increasedParryChance > 0 ) then
					tt_desc = tt_desc.."|n|n"..format(CR_PARRY_BASE_STAT_TOOLTIP, increasedParryChance);
				end
			end
		else
			tt_desc = STAT_NO_BENEFIT_TOOLTIP;
		end
		tt_name = HIGHLIGHT_FONT_COLOR_CODE..format(PAPERDOLLFRAME_TOOLTIP_FORMAT, tmp_stat_name[primaryStat]).." "..tt_name;
	-- Agility
	elseif ( statIndex == LE_UNIT_STAT_AGILITY ) then
		local attackPower = tmp_stat_value -- GetAttackPowerForStat(statIndex,tmp_stat_value);
		local tooltip4 = STAT_TOOLTIP_BONUS_AP;
		if (HasAPEffectsSpellPower()) then
			tooltip4 = STAT_TOOLTIP_BONUS_AP_SP;
		end
		if (not primaryStat or primaryStat == LE_UNIT_STAT_AGILITY) then
			tt_desc = format(tooltip4, BreakUpLargeNumbers(attackPower));
			if ( role == "TANK" ) and not CCS.AreSecretsDisabled() then
				local increasedDodgeChance = GetDodgeChanceFromAttribute();
				if ( increasedDodgeChance > 0 ) then
					tt_desc = tt_desc.."|n|n"..format(CR_DODGE_BASE_STAT_TOOLTIP, increasedDodgeChance);
				end
			end
		else
			tt_desc = STAT_NO_BENEFIT_TOOLTIP;
		end
		tt_name = HIGHLIGHT_FONT_COLOR_CODE..format(PAPERDOLLFRAME_TOOLTIP_FORMAT, tmp_stat_name[primaryStat]).." "..tt_name;
	-- Intellect
	elseif ( statIndex == LE_UNIT_STAT_INTELLECT ) then
		if ( CCS.UnitHasMana("player") ) then
			if (HasAPEffectsSpellPower()) then
				tt_desc = STAT_NO_BENEFIT_TOOLTIP;
			else
				local result, druid = HasSPEffectsAttackPower();
				if (result and druid) then
					tt_desc = format(STAT_TOOLTIP_SP_AP_DRUID, effectiveStat, effectiveStat);
				elseif (result) then
					tt_desc = format(STAT_TOOLTIP_BONUS_AP_SP, effectiveStat);
				elseif (not primaryStat or primaryStat == LE_UNIT_STAT_INTELLECT) then
					tt_desc = format(tt_desc, effectiveStat);
				else
					tt_desc = STAT_NO_BENEFIT_TOOLTIP;
				end
			end
		else
			tt_desc = STAT_NO_BENEFIT_TOOLTIP;
		end
		tt_name = HIGHLIGHT_FONT_COLOR_CODE..format(PAPERDOLLFRAME_TOOLTIP_FORMAT, tmp_stat_name[primaryStat]).." "..tt_name;
	end

	return leftText, rightText, tt_name, tt_desc, link, isZero, isApplicable 
end

local function GetStatStamina() 
	local leftText, rightText, tt_name, tt_desc, isZero, isApplicable = "","|cffffd100<" .. L["Secret"] .. ">|r","","",false,true
	local link = nil
	local statIndex = 3 -- Stamina
	local tmp_stat_value, effectiveStat = UnitStat("player", statIndex);

	leftText=format("%s", ITEM_MOD_STAMINA_SHORT)
	rightText=BreakUpLargeNumbers(tmp_stat_value)
	
	local statName = _G["SPELL_STAT"..statIndex.."_NAME"];
	local hpperstam = 20
	local maxhealthmod = 1
	
	tt_name = HIGHLIGHT_FONT_COLOR_CODE..format(PAPERDOLLFRAME_TOOLTIP_FORMAT, statName).." "..tt_name;

	if not CCS.AreSecretsDisabled() then
		isZero = (tmp_stat_value == 0)
		tt_desc = tt_desc .. format(_G["DEFAULT_STAT"..statIndex.."_TOOLTIP"], BreakUpLargeNumbers(((effectiveStat*hpperstam))*maxhealthmod));                
	end
	
	return leftText, rightText, tt_name, tt_desc, link, isZero, isApplicable 
end

local function GetStatHealth() 
	local leftText, rightText, tt_name, tt_desc, isZero, isApplicable = "","|cffffd100<" .. L["Secret"] .. ">|r","","",false,true
	local link = nil
	local health = UnitHealthMax("player");
	local healthText = BreakUpLargeNumbers(health);

	if not CCS.AreSecretsDisabled() then
		isZero = (health == 0)
	end

	leftText=HEALTH
	rightText=healthText
		
	tt_name = HIGHLIGHT_FONT_COLOR_CODE..format(PAPERDOLLFRAME_TOOLTIP_FORMAT, HEALTH).." "..healthText..FONT_COLOR_CODE_CLOSE;
	tt_desc = STAT_HEALTH_TOOLTIP;

	return leftText, rightText, tt_name, tt_desc, link, isZero, isApplicable 
end

local function GetStatPower()
	local leftText, rightText, tt_name, tt_desc, isZero, isApplicable = "","|cffffd100<" .. L["Secret"] .. ">|r","","",false,true
	local link = nil
	local powerType, powerToken, altR, altG, altB = UnitPowerType("player")
	local power = UnitPowerMax("player") or 0;
	local powerText = BreakUpLargeNumbers(power);

	if not CCS.AreSecretsDisabled() then
		isZero = (power == 0)
	end

	leftText=CCS.POWER_TYPES_TABLE[powerType]
	rightText=powerText
	
	tt_name = HIGHLIGHT_FONT_COLOR_CODE..format(PAPERDOLLFRAME_TOOLTIP_FORMAT, (leftText or "")).." "..(powerText or "") .. FONT_COLOR_CODE_CLOSE;
	tt_desc = _G["STAT_"..(powerToken or "") .."_TOOLTIP"];
	
	return leftText, rightText, tt_name, tt_desc, link, isZero, isApplicable 
end

local function GetStatGCD()
	local leftText, rightText, tt_name, tt_desc, isZero, isApplicable = "","|cffffd100<" .. L["Secret"] .. ">|r","","",false,true
	local link = nil

	if CCS.AreSecretsDisabled() then return leftText, rightText, tt_name, tt_desc, link, isZero, isApplicable end

	local _, class = UnitClass("player")
	local gcd = max(0.75, 1.5 * 100 / (100+GetHaste()))
			
	if ((class == "DRUID") and GetShapeshiftFormID() == 1) or (class == "ROGUE") then 
		gcd = 1 
	end

	leftText = "GCD"
	rightText = format("%.2fs", gcd)
	
	return leftText, rightText, tt_name, tt_desc, link, isZero, isApplicable 
end

-------------------------------------------------
-- SECONDARY STAT FUNCTIONS
-------------------------------------------------
local function GetStatCrit() 
	local leftText, rightText, tt_name, tt_desc, isZero, isApplicable = "","|cffffd100<" .. L["Secret"] .. ">|r","","",false,true
	local link = nil	
	local extraCritChance = GetCombatRatingBonus(CR_CRIT_SPELL)
	local extraCritRating = GetCombatRating(CR_CRIT_SPELL)
	local prio = cachedPriorityLookup["CriticalStrike"]

	if not CCS.AreSecretsDisabled() then
		isZero = (extraCritRating == 0)
	end

	if option("show_secondarypriority") == true and UnitLevel("player") >= CCS.HeroLevel then
		leftText=prio.." "..ITEM_MOD_CRIT_RATING_SHORT
	else
		leftText=ITEM_MOD_CRIT_RATING_SHORT	
	end

	rightText=format('(%s%%) %6.6s',
		CCS.round(GetSpellCritChance('player')),
		BreakUpLargeNumbers(GetCombatRating(CR_CRIT_SPELL)))
	
	tt_name = HIGHLIGHT_FONT_COLOR_CODE..format(PAPERDOLLFRAME_TOOLTIP_FORMAT, STAT_CRITICAL_STRIKE)..FONT_COLOR_CODE_CLOSE
	
	if GetCritChanceProvidesParryEffect() and not CCS.AreSecretsDisabled() then
		tt_desc = format(CR_CRIT_PARRY_RATING_TOOLTIP,
			BreakUpLargeNumbers(extraCritRating),
			extraCritChance,
			GetCombatRatingBonusForCombatRatingValue(CR_PARRY, extraCritRating)) .. "\n\n"
	end

	tt_desc = tt_desc..format(CR_CRIT_TOOLTIP, BreakUpLargeNumbers(extraCritRating), extraCritChance)

    local DRtable = GetStatDRInfo(CR_CRIT_SPELL)

	if option("show_stathighlights") then
		tt_desc = tt_desc.."\n\n".."|cffffffff("..L["STATS_TOGGLE"]..")|r"
	end

	return leftText, rightText, tt_name, tt_desc, link, isZero, isApplicable, DRtable	
end

local function GetStatHaste()  
	local leftText, rightText, tt_name, tt_desc, isZero, isApplicable = "","|cffffd100<" .. L["Secret"] .. ">|r","","",false,true
	local link = nil	
	local _, class = UnitClass("player")
	local prio = cachedPriorityLookup["Haste"]
	local hasteRating = GetCombatRating(CR_HASTE_SPELL)
	local hasteBonus = UnitSpellHaste('player')

	if not CCS.AreSecretsDisabled() then
		isZero = (hasteRating == 0)
	end

	if option("show_secondarypriority") == true and UnitLevel("player") >= CCS.HeroLevel then
		leftText=prio.." "..ITEM_MOD_HASTE_RATING_SHORT
	else
		leftText=ITEM_MOD_HASTE_RATING_SHORT	
	end	

	rightText=format('(%s%%) %6.6s',
		CCS.round(hasteBonus),
		BreakUpLargeNumbers(hasteRating))
	tt_name = HIGHLIGHT_FONT_COLOR_CODE..format(PAPERDOLLFRAME_TOOLTIP_FORMAT, STAT_HASTE)..FONT_COLOR_CODE_CLOSE

	tt_desc = _G["STAT_HASTE_"..class.."_TOOLTIP"] or STAT_HASTE_TOOLTIP
	tt_desc = tt_desc .. format(STAT_HASTE_BASE_TOOLTIP,
		BreakUpLargeNumbers(hasteRating),
		GetCombatRatingBonus(CR_HASTE_SPELL))
		
	local DRtable = GetStatDRInfo(CR_HASTE_SPELL)

	if option("show_stathighlights") then
		tt_desc = tt_desc.."\n\n".."|cffffffff("..L["STATS_TOGGLE"]..")|r"
	end
	return leftText, rightText, tt_name, tt_desc, link, isZero, isApplicable, DRtable	
end

local function GetStatMastery()  
	local leftText, rightText, tt_name, tt_desc, isZero, isApplicable = "","|cffffd100<" .. L["Secret"] .. ">|r","","",false,true
	local link = nil
	local _, class = UnitClass("player")
	local mastery, bonusCoeff = GetMasteryEffect()
	local masteryRating = GetCombatRating(CR_MASTERY)
	local masteryBonus = GetCombatRatingBonus(CR_MASTERY)
	local primaryTalentTree = GetSpecialization()
	local prio = cachedPriorityLookup["Mastery"]

	if not CCS.AreSecretsDisabled() then
		isZero = (masteryRating == 0)
		masteryBonus = GetCombatRatingBonus(CR_MASTERY) * bonusCoeff
	end

	if option("show_secondarypriority") == true and UnitLevel("player") >= CCS.HeroLevel then
		leftText=prio.." "..ITEM_MOD_MASTERY_RATING_SHORT
	else
		leftText=ITEM_MOD_MASTERY_RATING_SHORT	
	end	

	rightText=format('(%s%%) %6.6s',
		CCS.round(GetMasteryEffect('player')),
		BreakUpLargeNumbers(masteryRating))

	tt_name = HIGHLIGHT_FONT_COLOR_CODE..format(PAPERDOLLFRAME_TOOLTIP_FORMAT, STAT_MASTERY)..FONT_COLOR_CODE_CLOSE

	if primaryTalentTree then
		local masterySpell, masterySpell2 = GetSpecializationMasterySpells(primaryTalentTree)
		if masterySpell then
			tt_desc = (C_Spell.GetSpellDescription(masterySpell) or "\n")
		end
		if masterySpell2 then
			tt_desc = (tt_desc or "") .. "\n" .. (C_Spell.GetSpellDescription(masterySpell2) or "\n")
		end
		tt_desc = (tt_desc or "") .. "\n" .. format(STAT_MASTERY_TOOLTIP,
			BreakUpLargeNumbers(masteryRating),
			masteryBonus)
	else
		tt_desc = format(STAT_MASTERY_TOOLTIP,
			BreakUpLargeNumbers(masteryRating),
			masteryBonus) .. "\n" .. STAT_MASTERY_TOOLTIP_NO_TALENT_SPEC
	end

	local DRtable = GetStatDRInfo(CR_MASTERY)

	if option("show_stathighlights") then
		tt_desc = tt_desc.."\n\n".."|cffffffff("..L["STATS_TOGGLE"]..")|r"
	end
	return leftText, rightText, tt_name, tt_desc, link, isZero, isApplicable, DRtable	
end
local function GetStatVersatility()  
	local leftText, rightText, tt_name, tt_desc, isZero, isApplicable = "","|cffffd100<" .. L["Secret"] .. ">|r","","",false,true
	local link = nil
	local versatility = GetCombatRating(CR_VERSATILITY_DAMAGE_DONE)
	local versatilityDamageBonus = GetCombatRatingBonus(CR_VERSATILITY_DAMAGE_DONE)
	local versatilityDamageTakenReduction = GetCombatRatingBonus(CR_VERSATILITY_DAMAGE_TAKEN)
	local prio = cachedPriorityLookup["Versatility"]

	if not CCS.AreSecretsDisabled() then
		isZero = (versatility == 0)
		versatilityDamageBonus = GetCombatRatingBonus(CR_VERSATILITY_DAMAGE_DONE) + GetVersatilityBonus(CR_VERSATILITY_DAMAGE_DONE)
		versatilityDamageTakenReduction = GetCombatRatingBonus(CR_VERSATILITY_DAMAGE_TAKEN) + GetVersatilityBonus(CR_VERSATILITY_DAMAGE_TAKEN)
	end

	if option("show_secondarypriority") == true and UnitLevel("player") >= CCS.HeroLevel then
		leftText=prio.." "..STAT_VERSATILITY
	else
		leftText=STAT_VERSATILITY	
	end	

	if option("secondary_versatility_display") == "All" then
		rightText=format('(%s%% / %s%%) %6.6s',	CCS.round(versatilityDamageBonus),	CCS.round(versatilityDamageTakenReduction),	BreakUpLargeNumbers(versatility))
	elseif option("secondary_versatility_display") == "Damage/Healing" then
		rightText=format('(%s%%) %6.6s', CCS.round(versatilityDamageBonus),	BreakUpLargeNumbers(versatility))
	else
		rightText=format('(%s%%) %6.6s', CCS.round(versatilityDamageTakenReduction), BreakUpLargeNumbers(versatility))	
	end
	
	tt_name = HIGHLIGHT_FONT_COLOR_CODE..format(PAPERDOLLFRAME_TOOLTIP_FORMAT, STAT_VERSATILITY)..FONT_COLOR_CODE_CLOSE
	tt_desc = format(CR_VERSATILITY_TOOLTIP,
		versatilityDamageBonus,
		versatilityDamageTakenReduction,
		BreakUpLargeNumbers(versatility),
		versatilityDamageBonus,
		versatilityDamageTakenReduction)
		
	local DRtable = GetStatDRInfo(CR_VERSATILITY_DAMAGE_DONE)
                  
	if option("show_stathighlights") then
		tt_desc = tt_desc.."\n\n".."|cffffffff("..L["STATS_TOGGLE"]..")|r"
	end
	return leftText, rightText, tt_name, tt_desc, link, isZero, isApplicable, DRtable	
end

-------------------------------------------------
-- ATTACK STAT FUNCTIONS
-------------------------------------------------
local function GetStatAttackPower()  
	local leftText, rightText, tt_name, tt_desc, isZero, isApplicable = "","|cffffd100<" .. L["Secret"] .. ">|r","","",false,true
	local link = nil

	-- Attack Power
	local base, posBuff, negBuff;
	local tag, tooltip4;
	
	leftText = format("%s", STAT_ATTACK_POWER)
	
	if IsRangedWeapon() then 
		base, posBuff, negBuff = UnitRangedAttackPower("player");
		tag, tooltip4 = RANGED_ATTACK_POWER, RANGED_ATTACK_POWER_TOOLTIP;
	else
		base, posBuff, negBuff = UnitAttackPower("player");
		tag, tooltip4 = MELEE_ATTACK_POWER, MELEE_ATTACK_POWER_TOOLTIP;
	end


	rightText = BreakUpLargeNumbers(base)

	if not CCS.AreSecretsDisabled() then
		isZero = (base == 0)
	else
		return leftText, rightText, tt_name, tt_desc, link, isZero, isApplicable 
	end
	
	local damageBonus =  BreakUpLargeNumbers(max((base+posBuff+negBuff), 0)/ATTACK_POWER_MAGIC_NUMBER);
	local spellPower = 0;
	local value, valueText, tooltipText;
	
	if (GetOverrideAPBySpellPower() ~= nil) then
		local holySchool = 2;
		-- Start at 2 to skip physical damage
		spellPower = GetSpellBonusDamage(holySchool);
		for i=(holySchool+1), MAX_SPELL_SCHOOLS do
			spellPower = min(spellPower, GetSpellBonusDamage(i));
		end
		spellPower = min(spellPower, GetSpellBonusHealing()) * GetOverrideAPBySpellPower();
		
		value = spellPower;
		valueText, tooltipText = PaperDollFormatStat(tag, spellPower, 0, 0);
		damageBonus = BreakUpLargeNumbers(spellPower / ATTACK_POWER_MAGIC_NUMBER);
	else
		value = base;
		valueText, tooltipText = PaperDollFormatStat(tag, base, posBuff, negBuff);
	end
	
	tt_name = tooltipText;
	
	local effectiveAP = max(0,base + posBuff + negBuff);

	if (GetOverrideSpellPowerByAP() ~= nil) then
		tt_desc = format(MELEE_ATTACK_POWER_SPELL_POWER_TOOLTIP, damageBonus, BreakUpLargeNumbers(effectiveAP * GetOverrideSpellPowerByAP() + 0.5));
	else
		tt_desc = format(tooltip4, damageBonus);
	end

	return leftText, rightText, tt_name, tt_desc, link, isZero, isApplicable 
end

local function GetStatAttackSpeed()  
	local leftText, rightText, tt_name, tt_desc, isZero, isApplicable = "","|cffffd100<" .. L["Secret"] .. ">|r","","",false,true
	local link = nil
	local meleeHaste = GetMeleeHaste();
	local speed, offhandSpeed = UnitAttackSpeed("player");
	local displaySpeed = format("%.2fs", speed);

	if not CCS.AreSecretsDisabled() then
		isZero = (speed == 0)
	end
	
	if offhandSpeed then displaySpeed = format("%s / %.2fs", displaySpeed , offhandSpeed); end
	
	leftText = format("%s", STAT_ATTACK_SPEED)
	rightText = displaySpeed
	
	tt_name = HIGHLIGHT_FONT_COLOR_CODE..format(PAPERDOLLFRAME_TOOLTIP_FORMAT, ATTACK_SPEED).." "..displaySpeed..FONT_COLOR_CODE_CLOSE;
	tt_desc = format(STAT_ATTACK_SPEED_BASE_TOOLTIP, BreakUpLargeNumbers(meleeHaste));	
	
	return leftText, rightText, tt_name, tt_desc, link, isZero, isApplicable 
end

local function GetStatSpellPower()  
	local leftText, rightText, tt_name, tt_desc, isZero, isApplicable = "","|cffffd100<" .. L["Secret"] .. ">|r","","",false,true
	local link = nil
	local spellPower = GetSpellBonusDamage(2)

	if not CCS.AreSecretsDisabled() then
		isZero = (spellPower == 0)
	end
	
	leftText = format("%s", ITEM_MOD_SPELL_POWER_SHORT)
	rightText = BreakUpLargeNumbers(spellPower)
	
	tt_name = STAT_SPELLPOWER;
	tt_desc = STAT_SPELLPOWER_TOOLTIP;
	
	return leftText, rightText, tt_name, tt_desc, link, isZero, isApplicable 
end

-------------------------------------------------
-- DEFENSE STAT FUNCTIONS
-------------------------------------------------
local function GetStatArmor()  
	local leftText, rightText, tt_name, tt_desc, isZero, isApplicable = "","|cffffd100<" .. L["Secret"] .. ">|r","","",false,true
	local link = nil
	local baselineArmor, effectiveArmor, armor, bonusArmor = UnitArmor("player");
	local armorReduction = 0
	local armorReductionAgainstTarget = 0

	if not CCS.AreSecretsDisabled() then
		isZero = (effectiveArmor == 0)
		armorReduction = PaperDollFrame_GetArmorReduction(effectiveArmor, UnitEffectiveLevel("player"));
		armorReductionAgainstTarget = PaperDollFrame_GetArmorReductionAgainstTarget(effectiveArmor);

	end
	
	leftText=format("%s", ARMOR)
	rightText=BreakUpLargeNumbers(armor)
	
	tt_name = HIGHLIGHT_FONT_COLOR_CODE..format(PAPERDOLLFRAME_TOOLTIP_FORMAT, ARMOR).." "..BreakUpLargeNumbers(effectiveArmor)..FONT_COLOR_CODE_CLOSE;
	tt_desc = format(STAT_ARMOR_TOOLTIP, armorReduction);
	
	if (armorReductionAgainstTarget) then
		tt_desc = tt_desc .. "\n" .. format(STAT_ARMOR_TARGET_TOOLTIP, armorReductionAgainstTarget);
	end

	return leftText, rightText, tt_name, tt_desc, link, isZero, isApplicable 
end

local function GetStatDodge()  
	local leftText, rightText, tt_name, tt_desc, isZero, isApplicable = "","|cffffd100<" .. L["Secret"] .. ">|r","","",false,true
	local link = nil
	local chance = GetDodgeChance();

	if not CCS.AreSecretsDisabled() then
		isZero = (chance == 0)
	end
	
	leftText=format("%s", ITEM_MOD_DODGE_RATING_SHORT)
	rightText=format("%s%%", CCS.round(chance))
	
	tt_name = HIGHLIGHT_FONT_COLOR_CODE..format(PAPERDOLLFRAME_TOOLTIP_FORMAT, DODGE_CHANCE).." "..string.format("%.2F", chance).."%"..FONT_COLOR_CODE_CLOSE;
	tt_desc = format(CR_DODGE_TOOLTIP, GetCombatRating(CR_DODGE), GetCombatRatingBonus(CR_DODGE));
	
	return leftText, rightText, tt_name, tt_desc, link, isZero, isApplicable 
end

local function GetStatParry()  
	local leftText, rightText, tt_name, tt_desc, isZero, isApplicable = "","|cffffd100<" .. L["Secret"] .. ">|r","","",false,true
	local link = nil
	local chance = GetParryChance();

	if not CCS.AreSecretsDisabled() then
		isZero = (chance == 0)
	end
	
	leftText=format("%s", ITEM_MOD_PARRY_RATING_SHORT)
	rightText=format("%s%%", CCS.round(chance))

	tt_name = HIGHLIGHT_FONT_COLOR_CODE..format(PAPERDOLLFRAME_TOOLTIP_FORMAT, PARRY_CHANCE).." "..string.format("%.2F", chance).."%"..FONT_COLOR_CODE_CLOSE;
	tt_desc = format(CR_PARRY_TOOLTIP, GetCombatRating(CR_PARRY), GetCombatRatingBonus(CR_PARRY));
	
	return leftText, rightText, tt_name, tt_desc, link, isZero, isApplicable 
end

local function GetStatBlock()  
	local leftText, rightText, tt_name, tt_desc, isZero, isApplicable = "","|cffffd100<" .. L["Secret"] .. ">|r","","",false,true
	local link = nil
	local chance = GetBlockChance();
	local shieldBlockArmor = GetShieldBlock();
	local blockArmorReduction = 0
	local blockArmorReductionAgainstTarget = 0

	if not CCS.AreSecretsDisabled() then
		isZero = (chance == 0)
		blockArmorReduction = PaperDollFrame_GetArmorReduction(shieldBlockArmor, UnitEffectiveLevel("player"));
		blockArmorReductionAgainstTarget = PaperDollFrame_GetArmorReductionAgainstTarget(shieldBlockArmor);		
	end
	
	leftText=format("%s", BLOCK)
	rightText=format("%s%%", CCS.round(chance))
	
	tt_name = HIGHLIGHT_FONT_COLOR_CODE..format(PAPERDOLLFRAME_TOOLTIP_FORMAT, BLOCK_CHANCE).." "..string.format("%.2F", chance).."%"..FONT_COLOR_CODE_CLOSE;
	tt_desc = CR_BLOCK_TOOLTIP:format(blockArmorReduction);
	if (blockArmorReductionAgainstTarget) then
		tt_desc = tt_desc .. "\n" .. format(STAT_BLOCK_TARGET_TOOLTIP, blockArmorReductionAgainstTarget);
	end                	
	
	return leftText, rightText, tt_name, tt_desc, link, isZero, isApplicable 
end

local function GetStatStagger()  
	local leftText, rightText, tt_name, tt_desc, isZero, isApplicable = "","|cffffd100<" .. L["Secret"] .. ">|r","","",false,true
	local link = nil
	local stagger, staggerAgainstTarget = C_PaperDollInfo.GetStaggerPercentage("player");

	if not CCS.AreSecretsDisabled() then
		isZero = (stagger == 0)
	end
	
	leftText=format("%s", STAGGER)
	rightText=format("%s%%", CCS.round(stagger))
	
	tt_name = HIGHLIGHT_FONT_COLOR_CODE..format(PAPERDOLLFRAME_TOOLTIP_FORMAT, STAGGER).." "..string.format("%.2F%%",stagger)..FONT_COLOR_CODE_CLOSE;
	tt_desc = format(STAT_STAGGER_TOOLTIP, stagger);

	if (staggerAgainstTarget) then
		tt_desc = tt_desc .. "\n" .. format(STAT_STAGGER_TARGET_TOOLTIP, staggerAgainstTarget);
	end
	
	return leftText, rightText, tt_name, tt_desc, link, isZero, isApplicable 
end

-------------------------------------------------
-- GENERAL STAT FUNCTIONS
-------------------------------------------------
local function GetTotalDurabilityAndRepairCost()
    local totalCur, totalMax, totalCost = 0, 0, 0

    for slot = 1, 17 do
        -- Durability
        local cur, max = GetInventoryItemDurability(slot)
        if cur and max then
            totalCur = totalCur + cur
            totalMax = totalMax + max
        end

        -- Tooltip repair cost (only present in some contexts)
        local tip = C_TooltipInfo.GetInventoryItem("player", slot)
        if tip and tip.repairCost then
            totalCost = totalCost + tip.repairCost
        end
    end

    local percent = totalMax > 0 and (totalCur / totalMax) * 100 or 0
    return percent, totalCost
end

local function FormatRepairCost(cost)
    if not cost or cost <= 0 then
        return ""
    end

    local gold   = floor(cost / 10000)
    local silver = floor((cost % 10000) / 100)
    local copper = cost % 100

    local out = {}

    -- Gold: Blizzard gold color (|cffffd700)
    if gold > 0 then
        table.insert(out, string.format("|cffffd700%d|r|TInterface\\MoneyFrame\\UI-GoldIcon:0:0:0:0|t", gold))
    end

    -- Silver: keep white (|cffffffff)
    if silver > 0 then
        table.insert(out, string.format("|cffffffff%d|r|TInterface\\MoneyFrame\\UI-SilverIcon:0:0:0:0|t", silver))
    end

    -- Copper: copper color (|cffeda55f)
    if copper > 0 then
        table.insert(out, string.format("|cffeda55f%d|r|TInterface\\MoneyFrame\\UI-CopperIcon:0:0:0:0|t", copper))
    end

    return table.concat(out, " ")
end

local function GetStatDurability(rowData)
    local leftText, rightText, tt_name, tt_desc, isZero, isApplicable = "","|cffffd100<" .. L["Secret"] .. ">|r","","",false,true
    local link = nil

    local percent, totalCost = GetTotalDurabilityAndRepairCost()
	isZero = (percent == 100)

    leftText = DURABILITY
	if totalCost > 0 then
		rightText = string.format("(%.0f%%) : %s", percent, FormatRepairCost(totalCost))
	else
		rightText = string.format("(%.0f%%)", percent)
	end
	
	return leftText, rightText, tt_name, tt_desc, link, isZero, isApplicable 
end

local function GetStatLeech()  
	local leftText, rightText, tt_name, tt_desc, isZero, isApplicable = "","|cffffd100<" .. L["Secret"] .. ">|r","","",false,true
	local link = nil
	local leechRating = GetCombatRating(CR_LIFESTEAL)
	local lifesteal = GetLifesteal();

	if not CCS.AreSecretsDisabled() then
		isZero = (lifesteal == 0)
	end
	
	leftText=format("%s", ITEM_MOD_CR_LIFESTEAL_SHORT)
	rightText=format('(%s%%) %6.6s',CCS.round(GetLifesteal()), BreakUpLargeNumbers(leechRating))
	
	tt_name = HIGHLIGHT_FONT_COLOR_CODE .. format(PAPERDOLLFRAME_TOOLTIP_FORMAT, STAT_LIFESTEAL) .. " " .. format("%.2F%%", lifesteal) .. FONT_COLOR_CODE_CLOSE;
	tt_desc = format(CR_LIFESTEAL_TOOLTIP, BreakUpLargeNumbers(leechRating), GetCombatRatingBonus(CR_LIFESTEAL));
	local DRtable = GetStatDRInfo(CR_LIFESTEAL)

	return leftText, rightText, tt_name, tt_desc, link, isZero, isApplicable, DRtable
end

local function GetStatAvoidance()  
	local leftText, rightText, tt_name, tt_desc, isZero, isApplicable = "","|cffffd100<" .. L["Secret"] .. ">|r","","",false,true
	local link = nil
	local avoidance = GetAvoidance();
	local avoidRating = GetCombatRating(CR_AVOIDANCE)

	if not CCS.AreSecretsDisabled() then
		isZero = (avoidRating == 0)
	end
	
	leftText=format("%s", ITEM_MOD_CR_AVOIDANCE_SHORT)
	rightText=format('(%s%%) %6.6s',CCS.round(GetCombatRatingBonus(CR_AVOIDANCE)), BreakUpLargeNumbers(avoidRating))
	
	tt_name = HIGHLIGHT_FONT_COLOR_CODE .. format(PAPERDOLLFRAME_TOOLTIP_FORMAT, STAT_AVOIDANCE) .. " " .. format("%.2F%%", avoidance) .. FONT_COLOR_CODE_CLOSE;
	tt_desc = format(CR_AVOIDANCE_TOOLTIP, BreakUpLargeNumbers(avoidRating), GetCombatRatingBonus(CR_AVOIDANCE));
	local DRtable = GetStatDRInfo(CR_AVOIDANCE)
	
	return leftText, rightText, tt_name, tt_desc, link, isZero, isApplicable, DRtable
end

local function GetStatSpeed()  
	local leftText, rightText, tt_name, tt_desc, isZero, isApplicable = "","|cffffd100<" .. L["Secret"] .. ">|r","","",false,true
	local link = nil
	local speedRating = GetCombatRating(CR_SPEED)
	local speed = GetSpeed();

	if not CCS.AreSecretsDisabled() then
		isZero = (speedRating == 0)
	end

	leftText=format("%s", ITEM_MOD_CR_SPEED_SHORT)
	rightText=format('(%s%%) %6.6s',CCS.round(GetCombatRatingBonus(CR_SPEED)), BreakUpLargeNumbers(speedRating))
	tt_name = HIGHLIGHT_FONT_COLOR_CODE .. format(PAPERDOLLFRAME_TOOLTIP_FORMAT, STAT_SPEED) .. " " .. format("%.2F%%", speed) .. FONT_COLOR_CODE_CLOSE;
	tt_desc = format(CR_SPEED_TOOLTIP, BreakUpLargeNumbers(speedRating), GetCombatRatingBonus(CR_SPEED));
	local DRtable = GetStatDRInfo(CR_SPEED)
	
	return leftText, rightText, tt_name, tt_desc, link, isZero, isApplicable, DRtable
end

local function GetStatMovespeed()  
	local leftText, rightText, tt_name, tt_desc, isZero, isApplicable = "","|cffffd100<" .. L["Secret"] .. ">|r","","",false,true
	local link = nil

	leftText=format("%s", L["Movement"])
	local targetValue = CCS.GetBlizzardStatValue(STAT_MOVEMENT_SPEED)

	if not CCS.AreSecretsDisabled() then
		rightText = CCS.UpdateMoveSpeed()
	elseif CCS.CurrentVersion == CCS.FOREVER then
		rightText = targetValue or ("|cffffd100<" .. L["Secret"] .. ">|r")
	end
	
	return leftText, rightText, tt_name, tt_desc, link, isZero, isApplicable 
end

-------------------------------------------------
-- CURRENCY STAT FUNCTION (CRESTS + PVP)
-------------------------------------------------
CCS.CRESTS = {
    crests_myth = {
        { id = 3347, tocinfo = {120000, 120009} },
        { id = 3446, tocinfo = {120100, 120199} },
    },

    crests_hero = {
        { id = 3345, tocinfo = {120000, 120009} },
        { id = 3445, tocinfo = {120100, 120199} },
    },

    crests_champion = {
        { id = 3343, tocinfo = {120000, 120009} },
        { id = 3444, tocinfo = {120100, 120199} },
    },

    crests_veteran = {
        { id = 3341, tocinfo = {120000, 120009} },
        { id = 3443, tocinfo = {120100, 120199} },
    },

    crests_adventurer = {
        { id = 3383, tocinfo = {120000, 120009} },
        { id = 3442, tocinfo = {120100, 120199} },
    },

    crests_catalyst = {
        { id = 3378, tocinfo = {120000, 120009} },
        { id = 3465, tocinfo = {120100, 120199} },
    },

    crests_voidcore = {
        { id = 3418, tocinfo = {120000, 120009} },
        { id = 3418, tocinfo = {120100, 120199} }, -- same ID, new icon?
    },
	
    crests_valorstone = {
        { id = 3448, tocinfo = {120000, 120009} },
        { id = 3448, tocinfo = {120100, 120199} }, -- same ID, new icon?
    },	
}

local function GetCrestIDForRow(rowKey)
    local versions = CCS.CRESTS and CCS.CRESTS[rowKey]
    if not versions then
        return nil
    end

    local currentTOC = select(4, GetBuildInfo())
    local bestID = nil
    local bestMin = -1

    for idx, v in ipairs(versions) do
        local minTOC, maxTOC = v.tocinfo[1], v.tocinfo[2]
        minTOC = tonumber(minTOC)
        maxTOC = tonumber(maxTOC)

        if currentTOC >= minTOC and currentTOC <= maxTOC then
            if minTOC > bestMin then
                bestMin = minTOC
                bestID = v.id
            end
        end
    end

    return bestID
end


local function GetStatCurrency(rowData)
    local leftText, rightText, tt_name, tt_desc, isZero, isApplicable =
        "", "|cffffd100<" .. L["Secret"] .. ">|r", "", "", false
    local link = nil

    ---------------------------------------------------------
    -- Determine the correct currency ID
    ---------------------------------------------------------
    local id = rowData.id

    if id == -1 then
        id = GetCrestIDForRow(rowData.key)
        if not id then
            return rowData.name, "0", tt_name, tt_desc, nil, true
        end
    end

    ---------------------------------------------------------
    -- Fetch currency info
    ---------------------------------------------------------
    local currencyData
    if C_CurrencyInfo then
        currencyData = C_CurrencyInfo.GetCurrencyInfo(id)
        link = C_CurrencyInfo.GetCurrencyLink(id)
    else
        currencyData = GetCurrencyInfo(id)
        link = GetCurrencyLink(id)
    end

    if not currencyData then
        return rowData.name, "0", tt_name, tt_desc, nil, true
    end

    ---------------------------------------------------------
    -- Left text (label)
    ---------------------------------------------------------
    if id == 1586 or id == 1792 or id == 1602 then
        leftText = currencyData.name
    else
        leftText = rowData.name
    end

    ---------------------------------------------------------
    -- Right text (value formatting)
    ---------------------------------------------------------
    local qty = currencyData.quantity or 0
    local maxQty = currencyData.maxQuantity or 0
    local totalEarned = currencyData.totalEarned or 0

    if id == 1586 or id == 1602 or id == 2123 or id == 2797 then
        rightText = format("%8.8s", BreakUpLargeNumbers(qty))
    elseif id == 3008 or id == 1792 or id == 3378 then
        rightText = format("%s/%s",
            BreakUpLargeNumbers(qty),
            BreakUpLargeNumbers(maxQty))
    elseif maxQty == 0 then
        rightText = BreakUpLargeNumbers(qty)
    else
        rightText = format("%s (%s/%s)",
            BreakUpLargeNumbers(qty),
            BreakUpLargeNumbers(totalEarned),
            BreakUpLargeNumbers(maxQty))
    end

    return leftText, rightText, tt_name, tt_desc, link, isZero, isApplicable 
end

local STAT_SECTIONS = {
	-------------------------------------------------
	-- ATTRIBUTES
	-------------------------------------------------
	{
		key         = "ATTRIBUTES",
		title       = L["Attributes"],
		ver         = bit.bor(CCS.RETAIL),
		showKey     = "show_attributes",
		collapseKey = "collapse_attributes",
		colorKey    = "attribute_color",
		color       = { r = 0.90, g = 0.70, b = 0.20 },

		rows = {
			{ key="attribute_primary",	name=L["Primary Stat"]	or "Primary Stat",	ver=bit.bor(CCS.RETAIL),	id=10000,	statFunc=GetStatPrimary,	icon="Interface\\AddOns\\ChonkyCharacterSheet\\Media\\Textures\\intellect.png", isAtlas=false },
			{ key="attribute_stamina",	name=L["Stamina"]		or "Stamina",		ver=bit.bor(CCS.RETAIL),	id=10000,	statFunc=GetStatStamina,	icon="Interface\\AddOns\\ChonkyCharacterSheet\\Media\\Textures\\stamina.png", isAtlas=false },
			{ key="attribute_health",	name=L["Health"]		or "Health",		ver=bit.bor(CCS.RETAIL),	id=10000,	statFunc=GetStatHealth,		icon="Interface\\Icons\\inv_potion_54", isAtlas=false },
			{ key="attribute_power",	name=L["Power/Mana"]	or "Power/Mana",	ver=bit.bor(CCS.RETAIL),	id=10000,	statFunc=GetStatPower,		icon="Interface\\Icons\\inv_misc_gem_pearl_03", isAtlas=false },
			{ key="attribute_gcd",		name=L["GCD"]			or "GCD",			ver=bit.bor(CCS.RETAIL),	id=10000,	statFunc=GetStatGCD,		icon="Interface\\Icons\\inv_misc_pocketwatch_02.blp", isAtlas=false },
		},
	},

	-------------------------------------------------
	-- SECONDARY
	-------------------------------------------------
	{
		key         = "SECONDARY",
		title       = L["Secondary"],
		ver         = bit.bor(CCS.RETAIL),
		showKey     = "show_secondary",
		collapseKey = "collapse_secondary",
		colorKey    = "secondary_stats_color",
		color       = { r = 0.40, g = 0.80, b = 0.40 },

		rows = {
			{ key="secondary_crit",			name=L["Critical Strike"]	or "Critical Strike",	ver=bit.bor(CCS.RETAIL),	id=10000,	statFunc=GetStatCrit,			icon="Interface\\AddOns\\ChonkyCharacterSheet\\Media\\Textures\\crit.png", isAtlas=false },
			{ key="secondary_haste",		name=L["Haste"]				or "Haste",				ver=bit.bor(CCS.RETAIL),	id=10000,	statFunc=GetStatHaste,			icon="Interface\\AddOns\\ChonkyCharacterSheet\\Media\\Textures\\haste.png", isAtlas=false },
			{ key="secondary_mastery",		name=L["Mastery"]			or "Mastery",			ver=bit.bor(CCS.RETAIL),	id=10000,	statFunc=GetStatMastery,		icon="Interface\\AddOns\\ChonkyCharacterSheet\\Media\\Textures\\mastery.png", isAtlas=false },
			{ key="secondary_versatility",	name=L["Versatility"]		or "Versatility",		ver=bit.bor(CCS.RETAIL),	id=10000,	statFunc=GetStatVersatility,	icon="Interface\\AddOns\\ChonkyCharacterSheet\\Media\\Textures\\versatility.png", isAtlas=false },
		},
	},

	-------------------------------------------------
	-- ATTACK
	-------------------------------------------------
	{
		key         = "ATTACK",
		title       = L["Attack"],
		ver         = bit.bor(CCS.RETAIL),
		showKey     = "show_attack",
		collapseKey = "collapse_attack",
		colorKey    = "attack_stats_color",
		color       = { r = 0.80, g = 0.30, b = 0.30 },

		rows = {
			{ key="attack_power",	name=L["Attack Power"]	or "Attack Power",	ver=bit.bor(CCS.RETAIL),	id=10000,	statFunc=GetStatAttackPower,	icon="Interface\\Icons\\ability_warrior_offensivestance", isAtlas=false },
			{ key="attack_speed",	name=L["Attack Speed"]	or "Attack Speed",	ver=bit.bor(CCS.RETAIL),	id=10000,	statFunc=GetStatAttackSpeed,	icon="Interface\\Icons\\inv_gauntlets_04", isAtlas=false },
			{ key="attack_spell",	name=L["Spell Power"]	or "Spell Power",	ver=bit.bor(CCS.RETAIL),	id=10000,	statFunc=GetStatSpellPower,		icon="Interface\\Icons\\spell_fire_flamebolt", isAtlas=false },
		},
	},

	-------------------------------------------------
	-- DEFENSE
	-------------------------------------------------
	{
		key         = "DEFENSE",
		title       = L["Defense"],
		ver         = bit.bor(CCS.RETAIL),
		showKey     = "show_defense",
		collapseKey = "collapse_defense",
		colorKey    = "defense_stats_color",
		color       = { r = 0.29, g = 0.46, b = 0.90 },

		rows = {
			{ key="defense_armor",		name=L["Armor"]		or "Armor",		ver=bit.bor(CCS.RETAIL),	id=10000,	statFunc=GetStatArmor,		icon="Interface\\Icons\\inv_chest_chain", isAtlas=false },
			{ key="defense_dodge",		name=L["Dodge"]		or "Dodge",		ver=bit.bor(CCS.RETAIL),	id=10000,	statFunc=GetStatDodge,		icon="Interface\\Icons\\rogue_burstofspeed", isAtlas=false },
			{ key="defense_parry",		name=L["Parry"]		or "Parry",		ver=bit.bor(CCS.RETAIL),	id=10000,	statFunc=GetStatParry,		icon="Interface\\Icons\\ability_parry", isAtlas=false },
			{ key="defense_block",		name=L["Block"]		or "Block",		ver=bit.bor(CCS.RETAIL),	id=10000,	statFunc=GetStatBlock,		icon="Interface\\Icons\\ability_defend", isAtlas=false },
			{ key="defense_stagger",	name=L["Stagger"]	or "Stagger",	ver=bit.bor(CCS.RETAIL),	id=10000,	statFunc=GetStatStagger,	icon="Interface\\Icons\\monk_stance_drunkenox", isAtlas=false },
		},
	},

	-------------------------------------------------
	-- GENERAL
	-------------------------------------------------
	{
		key         = "GENERAL",
		title       = L["General"],
		ver         = bit.bor(CCS.RETAIL),
		showKey     = "show_general",
		collapseKey = "collapse_general",
		colorKey    = "general_color",
		color       = { r = 0.70, g = 0.70, b = 0.70 },

		rows = {
			{ key="general_durability",	name=L["Durability"]		or "Durability",		ver=bit.bor(CCS.RETAIL),	id=10000,	statFunc=GetStatDurability,	icon="Interface\\Cursor\\repairnpc", isAtlas=false },
			{ key="general_leech",		name=L["Leech"]			or "Leech",					ver=bit.bor(CCS.RETAIL),	id=10000,	statFunc=GetStatLeech,		icon="Interface\\Icons\\spell_shadow_lifedrain02", isAtlas=false },
			{ key="general_avoidance",	name=L["Avoidance"]		or "Avoidance",				ver=bit.bor(CCS.RETAIL),	id=10000,	statFunc=GetStatAvoidance,	icon="Interface\\Icons\\ability_rogue_quickrecovery", isAtlas=false },
			{ key="general_speed",		name=L["Speed"]			or "Speed",					ver=bit.bor(CCS.RETAIL),	id=10000,	statFunc=GetStatSpeed,		icon="Interface\\Icons\\ability_rogue_sprint", isAtlas=false },
			{ key="general_movespeed",	name=L["Movement Speed"]	or "Movement Speed",	ver=bit.bor(CCS.RETAIL),	id=10000,	statFunc=GetStatMovespeed,	icon="Interface\\Icons\\ability_mount_nightmarehorse", isAtlas=false },
		},
	},

	-------------------------------------------------
	-- CRESTS
	-------------------------------------------------
	{
		key         = "CRESTS",
		title       = L["Crests"],
		ver         = bit.bor(CCS.RETAIL),
		showKey     = "show_crests",
		collapseKey = "collapse_crests",
		colorKey    = "crests_color",
		color       = { r = 0.85, g = 0.55, b = 1.00 },

		rows = {
			{ key="crests_myth",			name=L["Myth"]			or "Myth",			ver=bit.bor(CCS.RETAIL),	id=-1,	statFunc=GetStatCurrency,	icon="Interface\\Icons\\inv_120_crest_myth", isAtlas=false },
			{ key="crests_hero",			name=L["Hero"]			or "Hero",			ver=bit.bor(CCS.RETAIL),	id=-1,	statFunc=GetStatCurrency,	icon="Interface\\Icons\\inv_120_crest_hero", isAtlas=false },
			{ key="crests_champion",		name=L["Champion"]		or "Champion",		ver=bit.bor(CCS.RETAIL),	id=-1,	statFunc=GetStatCurrency,	icon="Interface\\Icons\\inv_120_crest_champion", isAtlas=false },
			{ key="crests_veteran",			name=L["Veteran"]		or "Veteran",		ver=bit.bor(CCS.RETAIL),	id=-1,	statFunc=GetStatCurrency,	icon="Interface\\Icons\\inv_120_crest_veteran", isAtlas=false },
			{ key="crests_adventurer",		name=L["Adventurer"]	or "Adventurer",	ver=bit.bor(CCS.RETAIL),	id=-1,	statFunc=GetStatCurrency,	icon="Interface\\Icons\\inv_120_crest_adventurer", isAtlas=false },
			{ key="crests_catalyst",		name=L["Catalyst"]		or "Catalyst",		ver=bit.bor(CCS.RETAIL),	id=-1,	statFunc=GetStatCurrency,	icon="Interface\\Icons\\inv_120_crest_adventurer", isAtlas=false },
			{ key="crests_voidcore",		name=BONUS_LOOT_LABEL	or "Bonus Loot",	ver=bit.bor(CCS.RETAIL),	id=-1,	statFunc=GetStatCurrency,	icon="Interface\\Icons\\inv_120_crest_adventurer", isAtlas=false },
			--{ key="crests_valorstone",	name=BONUS_ROLL_REWARD_COIN or "Valorstones", ver=bit.bor(CCS.RETAIL), id=-1, statFunc=GetStatCurrency, icon="Interface\\Icons\\inv_valorstone_base", isAtlas=false },
		},
	},

	-------------------------------------------------
	-- PVP
	-------------------------------------------------
	{
		key         = "PVP",
		title       = L["PvP"],
		ver         = bit.bor(CCS.RETAIL),
		showKey     = "show_pvp",
		collapseKey = "collapse_pvp",
		colorKey    = "pvp_color",
		color       = { r = 0.95, g = 0.25, b = 0.60 },

		rows = {
			{ key="pvp_honorlevel",	name=L["Honor Level"]	or "Honor Level",	ver=bit.bor(CCS.RETAIL),	id=1586,	statFunc=GetStatCurrency,	icon="Interface\\Icons\\achievement_legionpvptier1", isAtlas=false },
			{ key="pvp_honor",		name=L["Honor"]			or "Honor",			ver=bit.bor(CCS.RETAIL),	id=1792,	statFunc=GetStatCurrency,	icon="Interface\\Icons\\achievement_legionpvptier4", isAtlas=false },
			{ key="pvp_conquest",	name=L["Conquest"]		or "Conquest",		ver=bit.bor(CCS.RETAIL),	id=1602,	statFunc=GetStatCurrency,	icon="Interface\\Icons\\achievement_legionpvp2tier3", isAtlas=false },
			--{ key="pvp_bloodtokens",	name=L["Bloody Tokens"]	or "Bloody Tokens",	ver=bit.bor(CCS.RETAIL),	id=2123,	statFunc=GetStatCurrency,	icon="Interface\\Icons\\inv_10_dungeonjewelry_titan_trinket_2_color2", isAtlas=false },
			--{ key="pvp_trophy",		name=L["Trophy of Strife"]	or "Trophy of Strife",	ver=bit.bor(CCS.RETAIL),	id=2797,	statFunc=GetStatCurrency,	icon="Interface\\Icons\\ability_bossfelorcs_necromancer_orange", isAtlas=false },
		},
	},

--===============================================
-- FOREVER STATS START
--===============================================
	-------------------------------------------------
	-- GENERAL - FOREVER
	-------------------------------------------------
	{
		key         = "GENERAL_FOREVER",
		title       = STAT_CATEGORY_GENERAL,
		ver         = bit.bor(CCS.FOREVER),
		showKey     = "show_general_forever",
		collapseKey = "collapse_general_forever",
		colorKey    = "general_color_forever",
		color       = { r = 0.70, g = 0.70, b = 0.70 },

		rows = {
			{ key="general_health",		name=L["Health"]			or "Health",			ver=bit.bor(CCS.FOREVER),	id=10000,	statFunc=GetStatHealth,			icon="Interface\\Icons\\inv_potion_54", isAtlas=false },
			{ key="general_power",		name=L["Power/Mana"]		or "Power/Mana",		ver=bit.bor(CCS.FOREVER),	id=10000,	statFunc=GetStatPower,			icon="Interface\\Icons\\inv_misc_gem_pearl_03", isAtlas=false },
			--{ key="general_healthregen",	name=L["Health Regen"]		or "Health Regen",		ver=bit.bor(CCS.FOREVER),	id=10000,	statFunc=CCS.GetStatHealthRegenForever,			icon="Interface\\Icons\\Spell_Holy_Renew", isAtlas=false },
			{ key="general_manaregen",		name=L["Mana Regen"]		or "Mana Regen",		ver=bit.bor(CCS.FOREVER),	id=10000,	statFunc=CCS.GetStatManaRegenForever,			icon="Interface\\Icons\\spell_nature_manaregentotem", isAtlas=false },
			{ key="general_energyregen",	name=L["Energy Regen"]		or "Energy Regen",		ver=bit.bor(CCS.FOREVER),	id=10000,	statFunc=CCS.GetStatEnergyRegenForever,			icon="Interface\\Icons\\INV_Trinket_Maldraxxus_02_Yellow", isAtlas=false },
			--{ key="general_gcd",		name=L["GCD"]			or "GCD",			    ver=bit.bor(CCS.FOREVER),	id=10000,	statFunc=GetStatGCD,		icon="Interface\\Icons\\inv_misc_pocketwatch_02.blp", isAtlas=false },
			{ key="general_movespeed",	    name=L["Movement Speed"]	or "Movement Speed",	ver=bit.bor(CCS.FOREVER),	id=10000,	statFunc=GetStatMovespeed,	icon="Interface\\Icons\\ability_mount_nightmarehorse", isAtlas=false },
			{ key="general_durability",	    name=L["Durability"]		or "Durability",		ver=bit.bor(CCS.FOREVER),	id=10000,	statFunc=GetStatDurability,	icon="Interface\\Cursor\\repairnpc", isAtlas=false },
		},
	},

	-------------------------------------------------
	-- PRIMARY STATS - FOREVER
	-------------------------------------------------
	{
		key         = "ATTRIBUTES_FOREVER",
		title       = STAT_CATEGORY_ATTRIBUTES,
		ver         = bit.bor(CCS.FOREVER),
		showKey     = "show_attributes_forever",
		collapseKey = "collapse_attributes_forever",
		colorKey    = "attributes_color_forever",
		color       = { r = 0.90, g = 0.70, b = 0.20 },

		rows = {
			{ key="attributes_strength",	name=L["Strength"]		or "Strength",		ver=bit.bor(CCS.FOREVER),	id=10000,	statFunc=function() return CCS.GetStatPrimaryClassic(LE_UNIT_STAT_STRENGTH) end,	icon="Interface\\AddOns\\ChonkyCharacterSheet\\Media\\Textures\\strength.png", isAtlas=false },
			{ key="attributes_agility",	    name=L["Agility"]		or "Agility",		ver=bit.bor(CCS.FOREVER),	id=10000,	statFunc=function() return CCS.GetStatPrimaryClassic(LE_UNIT_STAT_AGILITY) end,		icon="Interface\\AddOns\\ChonkyCharacterSheet\\Media\\Textures\\agility.png", isAtlas=false },
			{ key="attributes_stamina",	    name=L["Stamina"]		or "Stamina",		ver=bit.bor(CCS.FOREVER),	id=10000,	statFunc=function() return CCS.GetStatPrimaryClassic(LE_UNIT_STAT_STAMINA) end,		icon="Interface\\AddOns\\ChonkyCharacterSheet\\Media\\Textures\\stamina.png", isAtlas=false },
			{ key="attributes_intellect",	name=L["Intellect"]		or "Intellect",		ver=bit.bor(CCS.FOREVER),	id=10000,	statFunc=function() return CCS.GetStatPrimaryClassic(LE_UNIT_STAT_INTELLECT) end,	icon="Interface\\AddOns\\ChonkyCharacterSheet\\Media\\Textures\\intellect.png", isAtlas=false },
			{ key="attributes_spirit",		name=L["Spirit"]		or "Spirit",		ver=bit.bor(CCS.FOREVER),	id=10000,	statFunc=function() return CCS.GetStatPrimaryClassic(LE_UNIT_STAT_SPIRIT) end,		icon="Interface\\AddOns\\ChonkyCharacterSheet\\Media\\Textures\\spirit.png", isAtlas=false },
		},
	},

	-------------------------------------------------
	-- MODIFIERS - FOREVER
	-------------------------------------------------
	{
		key         = "MODIFIERS",
		title       = STAT_CATEGORY_MODIFIERS,
		ver         = bit.bor(CCS.FOREVER),
		showKey     = "show_modifiers_forever",
		collapseKey = "collapse_modifiers_forever",
		colorKey    = "modifiers_stats_color_forever",
		color       = { r = 0.40, g = 0.80, b = 0.40 },

		rows = {
			{ key="modifiers_spellpower",		name=L["Spell Power"]		or "Spell Power",		ver=bit.bor(CCS.FOREVER),	id=10000,	statFunc=CCS.GetStatSpellPowerForever,			icon="Interface\\Icons\\spell_fire_flamebolt", isAtlas=false },
			{ key="modifiers_healing",			name=L["Spell Healing"]		or "Spell Healing",		ver=bit.bor(CCS.FOREVER),	id=10000,	statFunc=CCS.GetStatSpellHealingForever,		icon="Interface\\Icons\\spell_holy_heal", isAtlas=false },
			{ key="modifiers_attackpower",		name=L["Attack Power"]		or "Attack Power",		ver=bit.bor(CCS.FOREVER),	id=10000,	statFunc=function() return CCS.GetStatAttackPowerForever(false) end,	icon="Interface\\Icons\\ability_warrior_offensivestance", isAtlas=false },
			{ key="modifiers_rangedpower",    	name=L["Ranged Attack Power"]or "Ranged Attack Power",ver=bit.bor(CCS.FOREVER),	id=10000,	statFunc=function() return CCS.GetStatAttackPowerForever(true) end,	icon="Interface\\Icons\\INV_Weapon_Bow_05", isAtlas=false },
			{ key="modifiers_crit",			    name=L["Critical Strike"]	or "Critical Strike",	ver=bit.bor(CCS.FOREVER),	id=10000,	statFunc=CCS.GetStatCritForever,			icon="Interface\\AddOns\\ChonkyCharacterSheet\\Media\\Textures\\crit.png", isAtlas=false },
			{ key="modifiers_haste",		    name=L["Haste"]				or "Haste",				ver=bit.bor(CCS.FOREVER),	id=10000,	statFunc=CCS.GetStatHasteForever,			icon="Interface\\AddOns\\ChonkyCharacterSheet\\Media\\Textures\\haste.png", isAtlas=false },
			{ key="modifiers_hit",		    	name=L["Hit Chance"]		or "Hit Chance",		ver=bit.bor(CCS.FOREVER),	id=10000,	statFunc=CCS.GetStatHitChanceForever,			icon="Interface\\Icons\\Ability_Marksmanship", isAtlas=false },
			{ key="modifiers_expertise",	    name=L["Expertise"]			or "Expertise",			ver=bit.bor(CCS.FOREVER),	id=10000,	statFunc=CCS.GetStatExpertiseForever,			icon="Interface\\Icons\\ability_warrior_weaponmastery", isAtlas=false },
			{ key="modifiers_armorpen",	    name=L["Armor Penetration"]		or "Armor Penetration",		ver=bit.bor(CCS.FOREVER),	id=10000,	statFunc=CCS.GetStatArmorPenetrationForever,icon="Interface\\Icons\\ability_warrior_sunder", isAtlas=false },
			{ key="modifiers_spellpen",	    name=L["Spell Penetration"]	or "Spell Penetration",	ver=bit.bor(CCS.FOREVER),	id=10000,	statFunc=CCS.GetStatSpellPenetrationForever,	icon="Interface\\Icons\\spell_holy_dispelmagic", isAtlas=false },
		},
	},

	-------------------------------------------------
	-- WEAPONS - FOREVER
	-------------------------------------------------
	{
		key         = "WEAPONS_FOREVER",
		title       = STAT_CATEGORY_WEAPONS,
		ver         = bit.bor(CCS.FOREVER),
		showKey     = "show_weapons_forever",
		collapseKey = "collapse_weapons_forever",
		colorKey    = "weapons_stats_color_forever",
		color       = { r = 0.80, g = 0.30, b = 0.30 },

		rows = {
			{ key="weapons_speed",			name=L["Attack Speed"]		or "Attack Speed",		ver=bit.bor(CCS.FOREVER),	id=10000,	statFunc=CCS.GetStatAttackSpeedForever,			icon="Interface\\Icons\\inv_gauntlets_04", isAtlas=false },
			{ key="weapons_mainhanddamage",	name=L["Main Hand Damage"]	or "Main Hand Damage",	ver=bit.bor(CCS.FOREVER),	id=10000,	statFunc=CCS.GetStatMainhandDamageForever,		icon="Interface\\Icons\\inv_sword_04", isAtlas=false },
			{ key="weapons_offhanddamage",	name=L["Off Hand Damage"]	or "Off Hand Damage",	ver=bit.bor(CCS.FOREVER),	id=10000,	statFunc=CCS.GetStatOffhandDamageForever,		icon="Interface\\Icons\\inv_sword_04", isAtlas=false },
			{ key="weapons_rangeddamage",	name=L["Ranged Damage"]		or "Ranged Damage",		ver=bit.bor(CCS.FOREVER),	id=10000,	statFunc=CCS.GetStatRangedDamageForever,		icon="Interface\\Icons\\inv_weapon_bow_07", isAtlas=false },
			--{ key="weapons_skill",	name=L["Weapon Skill"] or "Weapon Skill",	ver=bit.bor(CCS.FOREVER),	id=10000,	statFunc=CCS.GetStatWeaponSkillForever,	icon="Interface\\Icons\\inv_sword_04" },		
		},
	},

	-------------------------------------------------
	-- DEFENSE - FOREVER
	-------------------------------------------------
	{
		key         = "DEFENSE_FOREVER",
		title       = STAT_CATEGORY_DEFENSE,
		ver         = bit.bor(CCS.FOREVER),
		showKey     = "show_defense_forever",
		collapseKey = "collapse_defense_forever",
		colorKey    = "defense_color_forever",
		color       = { r = 0.29, g = 0.46, b = 0.90 },

		rows = {
			{ key="defense_defense",	name=L["Defense"]	or "Defense",	ver=bit.bor(CCS.FOREVER),	id=10000,	statFunc=CCS.GetStatDefenseForever,	icon="Interface\\Icons\\Ability_Warrior_ShieldMastery", isAtlas=false },
			{ key="defense_armor",		name=L["Armor"]		or "Armor",		ver=bit.bor(CCS.FOREVER),	id=10000,	statFunc=CCS.GetStatArmorForever,	icon="Interface\\Icons\\inv_chest_chain", isAtlas=false },
			{ key="defense_dodge",		name=L["Dodge"]		or "Dodge",		ver=bit.bor(CCS.FOREVER),	id=10000,	statFunc=CCS.GetStatDodgeForever,	icon="Interface\\Icons\\rogue_burstofspeed", isAtlas=false },
			{ key="defense_parry",		name=L["Parry"]		or "Parry",		ver=bit.bor(CCS.FOREVER),	id=10000,	statFunc=CCS.GetStatParryForever,	icon="Interface\\Icons\\ability_parry", isAtlas=false },
			{ key="defense_block",		name=L["Block"]		or "Block",		ver=bit.bor(CCS.FOREVER),	id=10000,	statFunc=CCS.GetStatBlockForever,	icon="Interface\\Icons\\ability_defend", isAtlas=false },
			{ key="resistance_arcane",	name=DAMAGE_SCHOOL7	or "Arcane",	ver=bit.bor(CCS.FOREVER),	id=10000,	statFunc=function() return CCS.GetResistance(Enum.Damageclass.Arcane) end,	icon="UI-Character-Info-Resistance-Arcane", isAtlas=true },
			{ key="resistance_fire",	name=DAMAGE_SCHOOL3 or "Fire",		ver=bit.bor(CCS.FOREVER),	id=10000,	statFunc=function() return CCS.GetResistance(Enum.Damageclass.Fire) end,	icon="UI-Character-Info-Resistance-Fire", isAtlas=true },
			{ key="resistance_frost",	name=DAMAGE_SCHOOL5 or "Frost",		ver=bit.bor(CCS.FOREVER),	id=10000,	statFunc=function() return CCS.GetResistance(Enum.Damageclass.Frost) end,	icon="UI-Character-Info-Resistance-Frost", isAtlas=true },
			{ key="resistance_nature",	name=DAMAGE_SCHOOL4 or "Nature",	ver=bit.bor(CCS.FOREVER),	id=10000,	statFunc=function() return CCS.GetResistance(Enum.Damageclass.Nature) end,	icon="UI-Character-Info-Resistance-Nature", isAtlas=true },
			{ key="resistance_shadow",	name=DAMAGE_SCHOOL6 or "Shadow",	ver=bit.bor(CCS.FOREVER),	id=10000,	statFunc=function() return CCS.GetResistance(Enum.Damageclass.Shadow) end,	icon="UI-Character-Info-Resistance-Shadow", isAtlas=true },
		},
	},

}

STAT_SECTIONS_BY_KEY = {}
for _, sec in ipairs(STAT_SECTIONS) do
	if bit.band(sec.ver, CCS.CurrentVersion) ~= 0 then
		STAT_SECTIONS_BY_KEY[sec.key] = sec
	end
end

local SecondaryKeyToStat = {
    secondary_crit        = "CriticalStrike",
    secondary_haste       = "Haste",
    secondary_mastery     = "Mastery",
    secondary_versatility = "Versatility",
}

local function GetSortedSecondaryRows(section)
    if not ShouldShowPriority() then
        return section.rows
    end

	local _, _, classID = UnitClass("player")
	local specID = GetSpecialization()
	local heroID = (C_ClassTalents and C_ClassTalents.GetActiveHeroTalentSpec and C_ClassTalents.GetActiveHeroTalentSpec()) or nil
	
    local sortedStats = GetSortedStats(classID, specID, heroID)

    -- Build lookup
    local rowByStat = {}
    for _, rowData in ipairs(section.rows) do
        local statName = SecondaryKeyToStat[rowData.key]
        if statName then
            rowByStat[statName] = rowData
        end
    end

    -- Build new ordered list
    local newRows = {}
    for _, statInfo in ipairs(sortedStats) do
        local row = rowByStat[statInfo.stat]
        if row then
            table.insert(newRows, row)
        end
    end

    return newRows
end

local function UpdateStatsScrollRange(scrollFrame)
    local sb    = scrollFrame.scrollBar
    local child = scrollFrame.scrollChild
    if not sb or not child then return end

    local frameH = scrollFrame:GetHeight() or 0
    local childH = child:GetHeight() or 0
    local range  = math.max(childH - frameH, 0)

    sb:SetMinMaxValues(0, range)

	local thumb = sb:GetThumbTexture()

	if range > 0 then
        sb:Show()
		thumb:Show()		
    else
        sb:Hide()
        sb:SetValue(0)
        scrollFrame:SetVerticalScroll(0)
		thumb:Hide()		
    end

end

local function UpdateLayout()

	if CCS.initall == true then
		return
	end

	local previousSection = nil
	local sectionSpacing = 7
	local rowSpacing = 2
	local scrollFrame = _G["CCS_stat_sf"]
	local scrollChild = _G["CCS_stat_sc"]

	-------------------------------------------------
	-- We accumulate scrollable height as we lay out
	-------------------------------------------------
	local contentHeight = 0
	local firstVisible = true
	local orderedKeys = CCS:GetOrderedSections(STAT_SECTIONS)

	for _, key in ipairs(orderedKeys) do
		local section = STAT_SECTIONS_BY_KEY[key]

		if section and bit.band(section.ver, CCS.CurrentVersion) ~= 0 then
			local sectionFrame = _G["CCS_Section_" .. section.key]
			local header = _G["CCS_Header_" .. section.key]

			if sectionFrame and header then
				-------------------------------------------------
				-- SECTION HIDDEN ENTIRELY
				-------------------------------------------------
				if not option(section.showKey) then
					sectionFrame:Hide()

				else
					sectionFrame:Show()

					-------------------------------------------------
					-- ANCHOR SECTION IN VERTICAL CHAIN
					-------------------------------------------------
					sectionFrame:ClearAllPoints()
					if not previousSection then
						sectionFrame:SetPoint("TOPLEFT", scrollChild, "TOPLEFT", 0, -sectionSpacing)
					else
						sectionFrame:SetPoint("TOPLEFT", previousSection, "BOTTOMLEFT", 0, -sectionSpacing)
					end

					-------------------------------------------------
					-- COLLAPSE STATE
					-------------------------------------------------
					local isCollapsed = header.isCollapsed == true
					local showHeader = isCollapsed or option("show_headers") ~= false

					local previousRow
					local totalHeight

					-------------------------------------------------
					-- HEADER VISIBILITY
					-------------------------------------------------
					if showHeader then
						header:Show()
						header:ClearAllPoints()
						header:SetPoint("TOPLEFT", sectionFrame, "TOPLEFT", 0, 0)
						previousRow = header
						totalHeight = header:GetHeight()
					else
						header:Hide()
						previousRow = nil
						totalHeight = 0
					end

					-------------------------------------------------
					-- ROW ORDER (SECONDARY STAT PRIORITY)
					-------------------------------------------------
					local rows = section.rows
					if section.key == "SECONDARY" then
						rows = GetSortedSecondaryRows(section)

						-- Refresh header text + toggle visibility
						if header.headerText then
							header.headerText:SetText(GetActiveModeDisplayName())
						end
						if header.prioToggle then
							local numOpts = option("show_secondarypriority") and 1 or 0
							local _sl = GetActiveSlots()
							for _n = 1, #_sl do
								if _sl[_n].enabled then numOpts = numOpts + 1 end
							end
							header.prioToggle:SetShown(numOpts > 1 and option("show_secondarypriority") == false)
						end
					end

					-------------------------------------------------
					-- COLLAPSED SECTION
					-------------------------------------------------
					if isCollapsed then
						for _, rowData in ipairs(rows) do
							if bit.band(rowData.ver, CCS.CurrentVersion) ~= 0 then
								local row = _G["CCS_Row_" .. rowData.key]
								if row then row:Hide() end
							end
						end

						sectionFrame:SetHeight(totalHeight + 3)

					-------------------------------------------------
					-- EXPANDED SECTION
					-------------------------------------------------
					else
						for _, rowData in ipairs(rows) do
							if bit.band(rowData.ver, CCS.CurrentVersion) ~= 0 then
								local row = _G["CCS_Row_" .. rowData.key]

								if row then
									local shouldHide = ((option("show_hide_zero_stats") == true) and (row.isZero == true)) or row.isApplicable == false

									-------------------------------------------------
									-- ICON VISIBILITY
									-------------------------------------------------
									if option("show_stat_icons") == true then
										row.leftText:SetPoint("LEFT", row.icon, "RIGHT", 6, 0)
										row.icon:Show()
									else
										row.leftText:SetPoint("LEFT", row, "LEFT", 2, 0)
										row.icon:Hide()
									end

									-------------------------------------------------
									-- ROW VISIBILITY
									-------------------------------------------------
									if option(rowData.key) ~= false and not shouldHide then
										row:Show()
										row:ClearAllPoints()

										if previousRow then
											row:SetPoint("TOPLEFT", previousRow, "BOTTOMLEFT", 0, -rowSpacing)
										else
											row:SetPoint("TOPLEFT", sectionFrame, "TOPLEFT", 0, 0)
										end

										previousRow = row
										totalHeight = totalHeight + row:GetHeight() + rowSpacing
									else
										row:Hide()
									end
								end
							end
						end

						sectionFrame:SetHeight(totalHeight + 3)
					end

					-------------------------------------------------
					-- ACCUMULATE SCROLL HEIGHT
					-------------------------------------------------
					if not firstVisible then
						contentHeight = contentHeight + sectionSpacing
					end

					contentHeight = contentHeight + sectionFrame:GetHeight() + 7
					firstVisible = false

					previousSection = sectionFrame
				end
			end
		end
	end

	-------------------------------------------------
	-- APPLY HEIGHT TO SCROLL CHILD
	-------------------------------------------------
	if scrollChild then
		scrollChild:SetHeight(contentHeight)
	end

	-------------------------------------------------
	-- UPDATE SCROLLBAR RANGE
	-------------------------------------------------
	if scrollFrame then
		UpdateStatsScrollRange(scrollFrame)
	end
end

CCS.UpdateAllStats = nil

local function CreateHeaderRow(parent, frameName, section)
    -- Reuse if it already exists
    local row = _G[frameName] or CreateFrame("Frame", frameName, parent, "BackdropTemplate")
	local title = section.title
	local color = section.color
	local secColor_r, secColor_g, secColor_b, secColor_a = unpack(option(section.colorKey) or {1,1,1,1})

	if option("stataddoncolor") then
		local ncolor = CCS.StyleColor.normal
		secColor_r = ncolor[1]
		secColor_g = ncolor[2]
		secColor_b = ncolor[3] 
		secColor_a = ncolor[4]
	end
	
	color.r = secColor_r or color.r
	color.g = secColor_g or color.g
	color.b = secColor_b or color.b
	
    -- Extract section key from "CCS_Header_<key>"
    if not row.sectionKey then
        row.sectionKey = frameName:match("CCS_Header_(.+)")
    end

    -------------------------------------------------
    -- Collapse state
    -------------------------------------------------
    if row.isCollapsed == nil then
        row.isCollapsed = false   -- default expanded
    end

	row.isCollapsed = option(section.collapseKey)

    row:EnableMouse(true)

	-- Drag state.  Dress in Drag and do the Hula! Pumba style!
	row.isDragging = false
	row.dragGhost = nil
	row.dragTarget = nil
	row.dragInsertIndex = nil

    if not row.initializedClick then
		row:SetScript("OnMouseDown", function(self, button)

			-------------------------------------------------
			-- SHIFT + LEFT = begin drag
			-------------------------------------------------
			if IsShiftKeyDown() and button == "LeftButton" then
				self.isDragging = true

				-- Create ghost frame (outline only)
				if not self.dragGhost then
					local ghost = CreateFrame("Frame", nil, UIParent, "BackdropTemplate")
					ghost:SetSize(self:GetWidth(), self:GetHeight())
					ghost:SetBackdrop({
						edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
						edgeSize = 12,
					})
					ghost:SetBackdropBorderColor(1, 1, 0, 1) -- yellow outline
					ghost:SetFrameStrata("TOOLTIP")
					ghost:SetAlpha(0.8)
					self.dragGhost = ghost
				end

				-- Position ghost at cursor
				local x, y = GetCursorPosition()
				local scale = UIParent:GetEffectiveScale()
				self.dragGhost:SetPoint("CENTER", UIParent, "BOTTOMLEFT", x/scale, y/scale)
				self.dragGhost:Show()

				-- Start tracking movement
				self:SetScript("OnUpdate", function(header)
					if not header.isDragging then return end

					-- Move ghost
					local cx, cy = GetCursorPosition()
					local scale = UIParent:GetEffectiveScale()
					header.dragGhost:SetPoint("CENTER", UIParent, "BOTTOMLEFT", cx/scale, cy/scale)

					-------------------------------------------------
					-- Determine insertion index based on Y position
					-------------------------------------------------
					local orderedKeys = CCS:GetOrderedSections(STAT_SECTIONS)
					local headerList = {}

					for _, key in ipairs(orderedKeys) do
						local h = _G["CCS_Header_" .. key]
						if h then
							table.insert(headerList, { key = key, frame = h })
						end
					end

					-- Clear all highlights
					for _, info in ipairs(headerList) do
						info.frame.highlight:Hide()
					end

					-- Ghost Y
					local gx, gy = header.dragGhost:GetCenter()

					-- Default: insert at bottom
					local insertIndex = #headerList + 1

					-- Find first header below ghost
					for i, info in ipairs(headerList) do
						local hx, hy = info.frame:GetCenter()
						if gy > hy then
							insertIndex = i
							break
						end
					end

					header.dragInsertIndex = insertIndex

					-- Highlight the target header
					if headerList[insertIndex] then
						headerList[insertIndex].frame.highlight:Show()
					end
				end)

				return
			end

			-------------------------------------------------
			-- CTRL + LEFT = save collapse state
			-------------------------------------------------
			if IsControlKeyDown() and button == "LeftButton" then
				local def = CCS:GetOptionDefByKey(section.collapseKey)
				if def then
					CCS:UpdateOption(def, self.isCollapsed)
					C_Timer.After(.1, function() CCS:LoadOptions() end)
				end
				PlaySound(SOUNDKIT.GS_LOGIN_CHANGE_REALM_OK)
				UpdateLayout()
				return
			end

			-------------------------------------------------
			-- NORMAL CLICK = collapse/expand
			-------------------------------------------------
			self.isCollapsed = not self.isCollapsed

			if self.chevron then
				if self.isCollapsed then
					self.chevron:SetTexCoord(0, 0.5, 0, 0.5)
					self.chevron:SetAlpha(1)
				else
					self.chevron:SetTexCoord(0.5, 1, 0, 0.5)
					self.chevron:SetAlpha(.3)
				end
			end

			PlaySound(SOUNDKIT.GS_LOGIN_CHANGE_REALM_OK)
			UpdateLayout()
		end)

		row:SetScript("OnMouseUp", function(self, button)
			if self.isDragging then
				self.isDragging = false

				-- Hide ghost
				if self.dragGhost then
					self.dragGhost:Hide()
				end

				-- Clear highlights
				local orderedKeys = CCS:GetOrderedSections(STAT_SECTIONS)
				for _, key in ipairs(orderedKeys) do
					local h = _G["CCS_Header_" .. key]
					if h and h.highlight then
						h.highlight:Hide()
					end
				end

				-- Perform reorder
				if self.dragInsertIndex then
					local headerList = {}
					for _, key in ipairs(orderedKeys) do
						table.insert(headerList, key)
					end

					local dropKey = headerList[self.dragInsertIndex]
					CCS:ReorderSections(self.sectionKey, dropKey)
					UpdateLayout()
				end

				-- Stop tracking movement
				self:SetScript("OnUpdate", nil)
				return
			end
		end)

		-------------------------------------------------
		-- Tooltip Instructions
		-------------------------------------------------
		row:SetScript("OnEnter", function(self)
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			GameTooltip_SetTitle(GameTooltip, L["INSTRUCTIONS"]) -- don't really need a title

			-- Instructional lines
			GameTooltip_AddNormalLine(GameTooltip, "1) ".. L["CLICK_COL_EXP"].."\n\n")
			GameTooltip_AddNormalLine(GameTooltip, "2) "..L["CTRL_CLICK_COL_EXP"].."\n\n")
			GameTooltip_AddNormalLine(GameTooltip, "3) "..L["SHIFT_DRAG"])

			GameTooltip:Show()
		end)

		row:SetScript("OnLeave", function(self)
			GameTooltip:Hide()
		end)

        row.initializedClick = true
    end

    -------------------------------------------------
    -- Size
    -------------------------------------------------
	local header_fontsize = option("fontsize_statheaders") or 14
    local rowH = (rowHeight+2) * (header_fontsize / 14)
    row:SetSize(rowWidth, rowH)
    row:SetSize(parent:GetWidth()+2, rowH)

    -------------------------------------------------
    -- Expand/Collapse + Indicator
    -------------------------------------------------
    if not row.chevron then
        row.chevron = row:CreateTexture(nil, "ARTWORK")
        row.chevron:SetTexture("Interface\\Buttons\\UI-PlusMinus-Buttons")
        row.chevron:SetSize(8, 8)
        row.chevron:SetPoint("LEFT", row, "LEFT", 2, 0)
		row.chevron:SetAlpha(.3)
    end

    -- Set collapse state
    if row.isCollapsed then
        row.chevron:SetTexCoord(0, 0.5, 0, 0.5)   -- right arrow
    else
        row.chevron:SetTexCoord(0.5, 1, 0, 0.5)   -- down arrow
    end

    -------------------------------------------------
    -- Header Text
    -------------------------------------------------
    if not row.headerText then
        row.headerText = row:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    end
	row.headerText:SetPoint("CENTER",0,1)
	row.headerText:SetFont(option("fontname_statheaders") or "Fonts\\FRIZQT__.TTF", header_fontsize, CCS.textoutline)
	row.headerText:SetTextColor(
	option("fontcolor_statheaders")[1] or 1,
	option("fontcolor_statheaders")[2] or 1,
	option("fontcolor_statheaders")[3] or 1,
	option("fontcolor_statheaders")[4] or 1)
	
	if section.key == "SECONDARY" then
        -- Count enabled priority options for toggle visibility
        local numOptions = option("show_secondarypriority") and 1 or 0
        local _slots = GetActiveSlots()
        for n = 1, #_slots do
            if _slots[n].enabled then numOptions = numOptions + 1 end
        end

        if not row.prioToggle then
            row.prioToggle = CreateFrame("Button", nil, row)
            row.prioToggle:SetSize(16, 16)
            row.prioToggle:SetPoint("RIGHT", row, "RIGHT", 3, 0)

            row.prioToggle:SetNormalTexture("Interface\\Buttons\\UI-SpellbookIcon-NextPage-Up")
            row.prioToggle:SetPushedTexture("Interface\\Buttons\\UI-SpellbookIcon-NextPage-Down")
            row.prioToggle:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight", "ADD")

            row.prioToggle:SetScript("OnClick", function()
                if not CCS.CurrentProfile then return end
                local mode = GetActiveMode()
                local modeKey = GetActiveModeKey()

                -- Build ordered list of enabled modes from this spec's slots then wowhead
                local enabledModes = {}
                local _pslots = GetActiveSlots()
                for n = 1, #_pslots do
                    if _pslots[n].enabled then
                        table.insert(enabledModes, "slot_" .. n)
                    end
                end
				if option("show_secondarypriority") == true and UnitLevel("player") >= CCS.HeroLevel then
                    table.insert(enabledModes, "wowhead")
                end

                if #enabledModes > 1 then
                    -- Find current position and advance to next, wrapping around
                    local nextMode = enabledModes[1]
                    for i, m in ipairs(enabledModes) do
                        if m == mode then
                            nextMode = enabledModes[(i % #enabledModes) + 1]
                            break
                        end
                    end
                    CCS.CurrentProfile[modeKey] = nextMode
                end

                -- Refresh stats, layout, and header text
                if _G["CCS_stat_sc"] then
                    CCS.UpdateAllStats(_G["CCS_stat_sc"])
                    UpdateLayout()
                    local hrow = _G["CCS_Header_SECONDARY"]
                    if hrow then
                        hrow.headerText:SetText(GetActiveModeDisplayName())
                    end
                end
            end)
        end
		row.prioToggle:Hide()
		if option("show_secondarypriority") == true and UnitLevel("player") >= CCS.HeroLevel then
			row.prioToggle:Hide()
		elseif numOptions > 1 then
            row.prioToggle:Show()
        else
            row.prioToggle:Hide()
        end

        row.headerText:SetText(GetActiveModeDisplayName())
	else
        if row.prioToggle then row.prioToggle:Hide() end
		row.headerText:SetText(title or "HEADER")
	end

    -------------------------------------------------
    -- Gradient Colors
    -------------------------------------------------
    local r = color and color.r or 0.29
    local g = color and color.g or 0.46
    local b = color and color.b or 0.90

    local leftStart  = CreateColor(r, g, b, 0.20)
    local leftEnd    = CreateColor(r, g, b, 1.00)
    local rightStart = CreateColor(r, g, b, 1.00)
    local rightEnd   = CreateColor(r, g, b, 0.20)

    -------------------------------------------------
    -- Left Gradient Bar
    -------------------------------------------------
    if not row.leftTex then
        row.leftTex = row:CreateTexture(nil, "ARTWORK")
        row.leftTex:SetTexture("Interface\\Masks\\SquareMask.BLP")
        row.leftTex:SetTexCoord(1, 0, 0, 1)
        row.leftTex:SetHeight(1.3)
        row.leftTex:SetPoint("RIGHT", row.headerText, "LEFT", -6, 0)
        row.leftTex:SetPoint("LEFT", row, "LEFT", 0, 0)
    end
    row.leftTex:SetGradient("HORIZONTAL", leftStart, leftEnd)
	row.leftTex:Hide()
    -------------------------------------------------
    -- Right Gradient Bar
    -------------------------------------------------
    if not row.rightTex then
        row.rightTex = row:CreateTexture(nil, "ARTWORK")
        row.rightTex:SetTexture("Interface\\Masks\\SquareMask.BLP")
        row.rightTex:SetHeight(1.3)
        row.rightTex:SetPoint("LEFT", row.headerText, "RIGHT", 6, 0)
        row.rightTex:SetPoint("RIGHT", row, "RIGHT", 0, 0)
    end
    row.rightTex:SetGradient("HORIZONTAL", rightStart, rightEnd)
	row.rightTex:Hide()

    -------------------------------------------------
    -- Header Background
    -------------------------------------------------
	--local entry = CCS.headertexture[3]
	local entry = CCS:GetHeaderTextureByName(option("statheadertex"))
	local ncolor = CCS.StyleColor.normal
	local theme = CCS.CurrentTheme	
	
    if not row.bg then
        row.bg = row:CreateTexture(nil, "BACKGROUND")
        row.bg:SetAllPoints()

    end
	if CCS.CurrentTheme ~= nil and CCS.Themes.enabled ~= false and option("theme") ~= "None" then
		local themeatlas = theme.path .. theme.stats_header.texture
		row.bg:SetTexture(themeatlas)
		row.bg:SetTexCoord(0,1,0,1);
		row.bg:SetVertexColor(1,1,1,1)
	elseif entry ~= nil then
		local texWidth, texHeight, uMin, uMax, vMin, vMax = unpack(entry.map)

		row.bg:SetTexture(entry.texture)
		row.bg:SetTexCoord(uMin, uMax, vMin, vMax);
		row.bg:SetVertexColor(color.r, color.g, color.b, 1)
	else
		row.bg:SetTexture("Interface\\Masks\\SquareMask.BLP")
		row.bg:SetVertexColor(0.07, 0.07, 0.07, 0)
		row.leftTex:Show()
		row.rightTex:Show()		
	end

	-- Highlight overlay (for drag target)
	if not row.highlight then
		row.highlight = row:CreateTexture(nil, "OVERLAY")
		row.highlight:SetColorTexture(1, 1, 0, 0.25) -- yellow tint
		row.highlight:SetAllPoints()
		row.highlight:Hide()
	end

    return row
end

local function TruncateWithEllipsis(fontString, text, maxWidth)
    fontString:SetText(text)

    if fontString:GetStringWidth() <= maxWidth then
        return text
    end

    local ellipsis = "..."
    local low, high = 1, #text

    -- Binary search for the longest substring that fits
    while low < high do
        local mid = math.floor((low + high) / 2)
        local candidate = text:sub(1, mid) .. ellipsis
        fontString:SetText(candidate)

        if fontString:GetStringWidth() > maxWidth then
            high = mid - 1
        else
            low = mid + 1
        end
    end

    return text:sub(1, high) .. ellipsis
end

local function CreateContentRow(parent, frameName, rowName, iconPath, isAtlas, color)
    -- Reuse if it already exists
    local row = _G[frameName] or CreateFrame("Frame", frameName, parent, "BackdropTemplate")

	local left_fontname = option("fontname_statname")
	local left_fontsize = option("fontsize_statname")
	local left_fontcolor = option("fontcolor_statname")
	local right_fontname = option("fontname_stats")
	local right_fontsize = option("fontsize_stats")
	local right_fontcolor = option("fontcolor_stats")

    local rowH = rowHeight / 1.5 * (math.max(left_fontsize, right_fontsize)) / 10
    row:SetSize(rowWidth, rowH)

    -------------------------------------------------
    -- Icon
    -------------------------------------------------
    if not row.icon then
        row.icon = row:CreateTexture(nil, "ARTWORK")
        row.icon:SetPoint("LEFT", row, "LEFT", 2, 0)
    end
    
	if isAtlas then
		row.icon:SetSize(rowH * 1.4, rowH * 1.4)
		row.icon:SetAtlas(iconPath)
	else
		row.icon:SetSize(rowH, rowH)
		row.icon:SetTexture(iconPath)
	end	

    -------------------------------------------------
    -- Compute MAX_LABEL_WIDTH
    -------------------------------------------------
    local RESERVED_RIGHT_WIDTH = 60 -- safe space for rightText
    local MAX_LABEL_WIDTH = rowWidth - rowH - 2 - 6 - RESERVED_RIGHT_WIDTH - 6
    row.MAX_LABEL_WIDTH = MAX_LABEL_WIDTH  -- store for update logic

    -------------------------------------------------
    -- Left text (label)
    -------------------------------------------------
    if not row.leftText then
        row.leftText = row:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    end
	row.leftText:SetPoint("LEFT", row.icon, "RIGHT", 6, 0)
	row.leftText:SetFont(left_fontname or "Fonts\\FRIZQT__.TTF", left_fontsize or 10, CCS.textoutline)
	row.leftText:SetTextColor(
	option("fontcolor_statname")[1] or 1,
	option("fontcolor_statname")[2] or 1,
	option("fontcolor_statname")[3] or 1,
	option("fontcolor_statname")[4] or 1)
    row.leftText:SetWidth(MAX_LABEL_WIDTH)
	row.leftText:SetJustifyH("LEFT")
	row.leftText:SetJustifyV("MIDDLE")
    row.leftText:SetWordWrap(false)
    row.leftText:SetMaxLines(1)
    row.leftText:SetText(rowName or "")

    -------------------------------------------------
    -- Right text (value)
    -------------------------------------------------
    if not row.rightText then
        row.rightText = row:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    end
    -- Placeholder until stat update logic runs
	row.rightText:SetPoint("RIGHT", -6, 0)
	row.rightText:SetFont(right_fontname or "Fonts\\FRIZQT__.TTF", right_fontsize or 10, CCS.textoutline)
	row.rightText:SetTextColor(
	option("fontcolor_stats")[1] or 1,
	option("fontcolor_stats")[2] or 1,
	option("fontcolor_stats")[3] or 1,
	option("fontcolor_stats")[4] or 1)
    row.rightText:SetText("Default")

    -------------------------------------------------
    -- Background
    -------------------------------------------------
    if not row.bg then
        row.bg = row:CreateTexture(nil, "BACKGROUND")
        row.bg:SetAllPoints()
    end
    row.bg:SetColorTexture(.05, .05, .05, 0.6)

    -------------------------------------------------
    -- Highlight
    -------------------------------------------------
    if not row.highlight then
        row.highlight = row:CreateTexture(nil, "OVERLAY")
        row.highlight:SetAllPoints()
        row.highlight:Hide()

    end
	
    row.highlight:SetColorTexture(color.r, color.g, color.b, 0.3)
	row.isZero=false
    return row
end

local function CreateAndUpdateiLvlframe(parent)
	local btn = _G["CSPilvl"] or CreateFrame("Button", "CSPilvl", parent)
	local btnfont1
	local btnfontilvl = _G["CSPilvlfs1"] or btn:CreateFontString("CSPilvlfs1")
	local btntex = _G["CSPilvltex"] or btn:CreateTexture("CSPilvltex", "BACKGROUND", nil, 1)
	local avgItemLevel, avgItemLevelEquipped, avgItemLevelPvP = GetAverageItemLevel();
	local Color = "a336ed"
	local tt_name = ""
	local tt_desc = ""

	btn.fontString = btnfontilvl
	btn.texture = btntex
	
	btn:SetParent(parent)
	btn:ClearAllPoints()
	btn:SetSize(rowWidth, rowHeight*(option("fontsize_cilvl") or 20) /20)
	btn:SetPoint("TOPLEFT", parent, "TOPLEFT", 9, -3)
	btn:SetPoint("RIGHT", parent, "RIGHT", 0, 0)	
	btn:SetFrameStrata("HIGH")
	btn:SetFrameLevel(1)
	btn.throttle = 0;
	btn:Show()       
	
	btntex:ClearAllPoints()
	btntex:SetAllPoints()
	btntex:SetTexture("Interface\\Masks\\SquareMask.BLP")
	btntex:SetGradient("Vertical", CreateColor(0, 0, 0, .7), CreateColor(.1, .1, .1, .4)) -- Dark Gray
	btnfontilvl:SetPoint("CENTER", btn, "CENTER", 0 ,0)
	btnfontilvl:SetFont(option("fontname_cilvl") or CCS.fontname, (option("fontsize_cilvl") or 20), CCS.textoutline)
	if option("showfontshadow") == true then
		btnfontilvl:SetShadowColor(unpack(option("fontshadowcolor") or {0,0,0,1}))
		btnfontilvl:SetShadowOffset(option("fontshadowx") or 0, option("fontshadowy") or 0)
	end	                                                
	
	CCS.PreloadEquippedItemInfo("player")
	CCS.WaitForItemInfoReady("player", function()
		local color = CCS:GetAverageEquippedRarityHex("player")
		Color = color

		avgItemLevelEquipped = format("%s", CCS.round(avgItemLevelEquipped))
		avgItemLevelEquipped = format("%s", CCS.round(avgItemLevelEquipped))
		avgItemLevel = format("%s", CCS.round(avgItemLevel))
		avgItemLevelPvP = format("%s", CCS.round(avgItemLevelPvP))

	if option("show_inbag_ilvl") == true then
		btnfontilvl:SetText(format("|cFF%s%s / %s|r", Color, avgItemLevelEquipped, avgItemLevel))
	else
		btnfontilvl:SetText(format("|cFF%s%s|r", Color, avgItemLevelEquipped))            
	end
		tt_name = HIGHLIGHT_FONT_COLOR_CODE..format(PAPERDOLLFRAME_TOOLTIP_FORMAT, STAT_AVERAGE_ITEM_LEVEL).." "..avgItemLevel
		tt_name = tt_name .. "  " .. format(STAT_AVERAGE_ITEM_LEVEL_EQUIPPED, avgItemLevelEquipped)
		tt_name = tt_name .. FONT_COLOR_CODE_CLOSE

		tt_desc = STAT_AVERAGE_ITEM_LEVEL_TOOLTIP
		tt_desc = tt_desc.."\n\n"..STAT_AVERAGE_PVP_ITEM_LEVEL:format(avgItemLevelPvP)

		btn:SetScript("OnEnter", function(self)
			CCS.tooltip:SetOwner(self, "ANCHOR_RIGHT")
			CCS.tooltip:AddDoubleLine(tt_name, nil, 1, 1, 1, 1, 1, 1)
			CCS.tooltip:AddLine(tt_desc, nil, nil, nil, true)
			CCS.tooltip:Show()
		end)
		btn:SetScript("OnLeave", function() CCS.tooltip:Hide() end)

	end)
	return btn
end

local function TruncateToWidth(fs, text, maxWidth)
    fs:SetText(text)
    if fs:GetStringWidth() <= maxWidth then
        return text
    end

    local ellipsis = "…"
    local len = #text

    while len > 1 do
        len = len - 1
        local candidate = text:sub(1, len) .. ellipsis
        fs:SetText(candidate)
        if fs:GetStringWidth() <= maxWidth then
            return candidate
        end
    end

    return ellipsis
end

CCS.UpdateAllStats = function(parent)
	if CCS.initall == true then return end
	
	if CCS.CurrentVersion ~= CCS.FOREVER then
		CreateAndUpdateiLvlframe(CharacterStatsPane)
	else
		-- Since we cannot do calculations due to "secrets", we will just steal the information directly from Blizzard's frame.
		-- This just builds a frame lookup table so we can grab the value that Blizzard has already computed.
		CCS.BuildBlizzardStatFrameLookup()
	end

	if ShouldShowPriority() then
		local _, _, classID = UnitClass("player")
		local specID = GetSpecialization()
		local heroID = (C_ClassTalents and C_ClassTalents.GetActiveHeroTalentSpec and C_ClassTalents.GetActiveHeroTalentSpec()) or nil
		GetSortedStats(classID, specID, heroID)  -- side-effect: updates cachedPriorityLookup
	end

	local mode = option("long_text_handling")  -- "Full Text", "Truncate", "Wrap Text"
	local orderedKeys = CCS:GetOrderedSections(STAT_SECTIONS)

	for _, key in ipairs(orderedKeys) do
		local sectionData = STAT_SECTIONS_BY_KEY[key]

		if sectionData and bit.band(sectionData.ver, CCS.CurrentVersion) ~= 0 then
			local sectionFrame = _G["CCS_Section_" .. sectionData.key]

			if sectionFrame ~= nil then

				for _, rowData in ipairs(sectionData.rows) do
					if bit.band(rowData.ver, CCS.CurrentVersion) ~= 0 then
						local rowFrame = _G["CCS_Row_" .. rowData.key]

						if rowFrame ~= nil then

							-------------------------------------------------
							-- Get stat values
							-------------------------------------------------
							local leftText, rightText, tt_name, tt_desc, link, isZero, isApplicable, DRtable = rowData.statFunc(rowData)

							rowFrame.isZero = isZero
							rowFrame.isApplicable = isApplicable

							-------------------------------------------------
							-- DR Info (background)
							-------------------------------------------------
							rowFrame.DRtable = DRtable
							if DRtable and DRtable.rawPercent1 and rowData.key:find("^secondary_") and option("show_diminishing_returns") and option("show_dr_row_colors") then
								local visualInfo = GetDRBracketVisualInfo(DRtable.rawPercent1)

								if visualInfo and visualInfo.index > 1 then
									local color = DR_BRACKET_COLORS[visualInfo.index]
									rowFrame.bg:SetColorTexture(color[1], color[2], color[3], 0.35)
								else
									rowFrame.bg:SetColorTexture(0.05, 0.05, 0.05, 0.60)
								end

							else
								rowFrame.bg:SetColorTexture(0.05, 0.05, 0.05, 0.60)
							end

							-------------------------------------------------
							-- Update icon for currencies
							-------------------------------------------------
							if rowData.statFunc == GetStatCurrency then
								-- Resolve crest ID if needed
								local id = rowData.id
								if id == -1 then
									id = GetCrestIDForRow(rowData.key)
								end

								local currencyData
								if id and C_CurrencyInfo then
									currencyData = C_CurrencyInfo.GetCurrencyInfo(id)
									link = C_CurrencyInfo.GetCurrencyLink(id)
								elseif id then
									currencyData = GetCurrencyInfo(id)
									link = GetCurrencyLink(id)
								end

								if currencyData and currencyData.iconFileID then
									rowFrame.icon:SetTexture(currencyData.iconFileID)
								end
							end

							-------------------------------------------------
							-- Update power color for attributes
							-------------------------------------------------
							if rowData.key == "attribute_power" or rowData.key == "general_power" then
								local _, powerToken = UnitPowerType("player")
								local info = PowerBarColor[powerToken]
								local r, g, b = 1, 1, 1
								if info then r, g, b = info.r, info.g, info.b end
								rowFrame.icon:SetVertexColor(r, g, b)
							end

							-------------------------------------------------
							-- Update right text
							-------------------------------------------------
							if rowFrame.rightText then
								rowFrame.rightText:SetText(rightText or "")
							end

							-------------------------------------------------
							-- LEFT TEXT HANDLING
							-------------------------------------------------
							if rowFrame.leftText ~= nil then
								local fs = rowFrame.leftText
								local text = leftText or ""

								fs:SetText(text)

								-- Compute max label width
								local reservedRightWidth
								local MAX_LABEL_WIDTH

								if rowFrame.reservedRightWidth == nil then
									reservedRightWidth = 110
									MAX_LABEL_WIDTH =
										rowFrame:GetWidth()
										- rowFrame.icon:GetWidth()
										- 2 - 6 - reservedRightWidth - 6
									rowFrame.reservedRightWidth = MAX_LABEL_WIDTH
								end

								local naturalWidth = fs:GetStringWidth()
								
								-- ALWAYS set width + justification first
								fs:SetWidth(rowWidth - (rowFrame.reservedRightWidth+6))
								fs:SetJustifyH("LEFT")
								fs:SetJustifyV("MIDDLE")
								fs:SetNonSpaceWrap(true)

								if mode == "Full Text" then
									fs:SetWidth(0)
									fs:SetWordWrap(false)
									fs:SetMaxLines(1)
									fs:SetText(text)

								elseif mode == "Truncate" then
									fs:SetWidth(rowWidth - (rowFrame.reservedRightWidth+6))
									fs:SetWordWrap(false)
									fs:SetMaxLines(1)

									if naturalWidth > rowFrame.reservedRightWidth then
										fs:SetText(TruncateToWidth(fs, text, rowFrame.reservedRightWidth))
									end

								elseif mode == "Wrap Text" then
									fs:SetWidth(rowWidth - (rowFrame.reservedRightWidth+6))
									fs:SetWordWrap(true)
									fs:SetMaxLines(2)
									fs:SetText(text)

									-- Increase row height for wrapped text
									local baseH = rowFrame:GetHeight()
									local neededH = fs:GetStringHeight() + 4
									rowFrame:SetHeight(math.max(baseH, neededH))
								end

								fs:SetJustifyH("LEFT")
								fs:SetJustifyV("MIDDLE")
								fs:SetNonSpaceWrap(true)
							end

							-------------------------------------------------
							-- Tooltip
							-------------------------------------------------
							if not CCS.AreSecretsDisabled() then
								rowFrame:SetScript("OnEnter", function(self)
									local rd = rowData

									GameTooltip:SetOwner(self, "ANCHOR_RIGHT")

									if link ~= nil then
										GameTooltip:SetHyperlink(link)
									elseif not CCS.AreSecretsDisabled() then
										if tt_name and tt_name ~= "" then
											GameTooltip:AddLine(tt_name, 1, 1, 1, false)
										end
										
										if type(tt_desc) == "function" then
											tt_desc()
										elseif tt_desc and tt_desc ~= "" then
											GameTooltip:AddLine(tt_desc, nil, nil, nil, true)
										end
										
									end

									-- Only show hover highlights if NO stat row is currently clicked
									if not CCS.activeClickedRow and option("show_stathighlights") then
										if CCS.statKeyMap[rd.key] then
											CCS:ShowStatHighlights(rd)
										end
									end

									self.highlight:Show()
									GameTooltip:Show()

									-- Run after GameTooltip:Show() so its final width and height
									-- have already been calculated.
									if self.DRtable then
										UpdateDRTooltipVisual(GameTooltip, self.DRtable)
									else
										HideDRTooltipVisual()
									end
								end)

								rowFrame:SetScript("OnMouseDown", function(self)
									local rd = rowData

									if option("show_stathighlights") ~= true or not CCS.statKeyMap[rd.key] then return end

									-- If clicking the already-active row → unselect it
									if CCS.activeClickedRow == self then
										self.clicked = false
										CCS.activeClickedRow = nil
										self.highlight:Hide()
										CCS:HideAllStatHighlights()
										return
									end

									-- If another row was previously clicked, clear it
									if CCS.activeClickedRow then
										CCS.activeClickedRow.clicked = false
										CCS.activeClickedRow.highlight:Hide()
									end

									-- Activate this row
									self.clicked = true
									CCS.activeClickedRow = self

									-- Show highlight + stat overlays
									self.highlight:Show()
									CCS:ShowStatHighlights(rd)
								end)

								rowFrame:SetScript("OnLeave", function(self)
									-- Only hide the row highlight if this row is NOT the active clicked row
									if CCS.activeClickedRow ~= self then
										self.highlight:Hide()
									end

									HideDRTooltipVisual()
									GameTooltip:Hide()

									-- Only hide overlays if nothing is locked in
									if not CCS.activeClickedRow then
										CCS:HideAllStatHighlights()
									end
								end)
							end
						end
					end
				end
			end
		end
	end
end

-- Make this into a minimal scroll bar; like blizzard's since that is what we are mimic'ing.
function CCS.SetupScrollBar()
    local sb = _G["CCS_stat_sfScrollBar"]
    if not sb then return end

    local up   = sb.ScrollUpButton
    local down = sb.ScrollDownButton

    -- thumb
    local thumb = sb:GetThumbTexture()
    thumb:SetTexture("Interface\\Buttons\\WHITE8x8")
    thumb:SetColorTexture(.4, .4, .4, 0.7)
    thumb:SetSize(8, 24)

    -- UP BUTTON
    up:SetSize(12, 11)
    up.Normal:SetAllPoints()
    up.Normal:SetAtlas("minimal-scrollbar-arrow-top", true)
    up.Highlight:SetAllPoints()
    up.Highlight:SetAtlas("minimal-scrollbar-arrow-top-over", true)
    up.Pushed:SetAllPoints()
    up.Pushed:SetAtlas("minimal-scrollbar-arrow-top-down", true)
    up.Disabled:SetAllPoints()
    up.Disabled:SetAtlas("minimal-scrollbar-arrow-top", true)

    -- DOWN BUTTON
    down:SetSize(12, 11)
    down.Normal:SetAllPoints()
    down.Normal:SetAtlas("minimal-scrollbar-arrow-bottom", true)
    down.Highlight:SetAllPoints()
    down.Highlight:SetAtlas("minimal-scrollbar-arrow-bottom-over", true)
    down.Pushed:SetAllPoints()
    down.Pushed:SetAtlas("minimal-scrollbar-arrow-bottom-down", true)
    down.Disabled:SetAllPoints()
    down.Disabled:SetAtlas("minimal-scrollbar-arrow-bottom", true)
end

local function CreateStatsScrollFrame(rowWidth)
    local scrollFrame = CCS_stat_sf
	
	CharacterStatsPane:SetFrameLevel(2)
	CharacterStatsPane:SetFrameStrata("HIGH")	
	
    if not scrollFrame then
		if CCS.CurrentVersion == CCS.FOREVER then
			--scrollFrame = CreateFrame("ScrollFrame", "CCS_stat_sf", CharacterStatsPaneScrollBox, "BackdropTemplate")
			scrollFrame = CreateFrame("ScrollFrame", "CCS_stat_sf", CharacterStatsPane, "BackdropTemplate")		
		else
			scrollFrame = CreateFrame("ScrollFrame", "CCS_stat_sf", CharacterStatsPane, "BackdropTemplate")		
		end
        scrollFrame:EnableMouse(true)
        scrollFrame:EnableMouseWheel(true)
        scrollFrame:SetClipsChildren(true)
    end
	scrollFrame:SetFrameStrata("HIGH")	
	scrollFrame:SetFrameLevel(3)
    scrollFrame:ClearAllPoints()
    scrollFrame:SetPoint("TOPLEFT", CharacterStatsPane, "TOPLEFT", 10, -32)
    scrollFrame:SetPoint("BOTTOMRIGHT", CharacterStatsPane, "BOTTOMRIGHT", -12, 15)
    scrollFrame:Show()
	CCS.CreateChonkyNineSlice(CharacterStatsPane)
    local scrollChild = CCS_stat_sc
    if not scrollChild then
        scrollChild = CreateFrame("Frame", "CCS_stat_sc", scrollFrame)
        scrollFrame:SetScrollChild(scrollChild)
    end
	
    scrollChild:ClearAllPoints()
    scrollChild:SetPoint("TOPLEFT", scrollFrame, "TOPLEFT", 0, 0)
    scrollChild:SetWidth(rowWidth or scrollFrame:GetWidth())
    scrollChild:SetHeight(1) 
	scrollChild:SetFrameLevel(5)

    scrollFrame.scrollChild = scrollChild
    return scrollFrame, scrollChild
end

local function CreateStatsScrollBar(scrollFrame)
    local sb = CCS_stat_sfScrollBar
    if not sb then
        sb = CreateFrame("Slider", "CCS_stat_sfScrollBar", CharacterStatsPane, "BackdropTemplate")
        sb:SetOrientation("VERTICAL")
        sb:SetMinMaxValues(0, 0)
        sb:SetValueStep(1)
        sb:SetObeyStepOnDrag(false)

        sb:SetWidth(12)
        sb:SetPoint("TOPLEFT", scrollFrame, "TOPRIGHT", 0, -42)
        sb:SetPoint("BOTTOMLEFT", scrollFrame, "BOTTOMRIGHT", 0, 6)

        -- Border frame
        sb.Border = CreateFrame("Frame", nil, sb, "BackdropTemplate")
        sb.Border:SetAllPoints()
        sb.Border:SetBackdrop({
            edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
            edgeSize = 12,
        })
        sb.Border:SetBackdropBorderColor(0.3, 0.3, 0.3, 1)

        -- Track background
        sb.Track = sb:CreateTexture(nil, "BACKGROUND")
        sb.Track:SetAllPoints()
        sb.Track:SetColorTexture(0, 0, 0, 0.25)

        -- UP button
        local up = CreateFrame("Button", "CCS_stat_sfScrollBarScrollUpButton", sb)
        up:SetPoint("BOTTOM", sb, "TOP", 0, 0)
        up:SetSize(12, 11)

        up.Normal    = up:CreateTexture(nil, "ARTWORK")
        up.Highlight = up:CreateTexture(nil, "HIGHLIGHT")
        up.Pushed    = up:CreateTexture(nil, "ARTWORK")
        up.Disabled  = up:CreateTexture(nil, "ARTWORK")

        up:SetNormalTexture(up.Normal)
        up:SetHighlightTexture(up.Highlight)
        up:SetPushedTexture(up.Pushed)
        up:SetDisabledTexture(up.Disabled)

        -- DOWN button
        local down = CreateFrame("Button", "CCS_stat_sfScrollBarScrollDownButton", sb)
        down:SetPoint("TOP", sb, "BOTTOM", 0, 0)
        down:SetSize(12, 11)

        down.Normal    = down:CreateTexture(nil, "ARTWORK")
        down.Highlight = down:CreateTexture(nil, "HIGHLIGHT")
        down.Pushed    = down:CreateTexture(nil, "ARTWORK")
        down.Disabled  = down:CreateTexture(nil, "ARTWORK")

        down:SetNormalTexture(down.Normal)
        down:SetHighlightTexture(down.Highlight)
        down:SetPushedTexture(down.Pushed)
        down:SetDisabledTexture(down.Disabled)

		up:SetScript("OnClick", function()
			local min, max = sb:GetMinMaxValues()
			local current = sb:GetValue()
			sb:SetValue(math.max(current - 20, min))
		end)

		down:SetScript("OnClick", function()
			local min, max = sb:GetMinMaxValues()
			local current = sb:GetValue()
			sb:SetValue(math.min(current + 20, max))
		end)

        -- Assign to scrollbar fields (required)
        sb.ScrollUpButton = up
        sb.ScrollDownButton = down

        -- Thumb
        local thumb = sb:GetThumbTexture() or sb:CreateTexture(nil, "OVERLAY")
        sb:SetThumbTexture(thumb)
        thumb:SetTexture("Interface\\Buttons\\WHITE8x8")
        thumb:SetColorTexture(.8, .8, .8, 0.9)
        thumb:SetSize(6, 24)  -- minimum thumb height

        -- Scroll logic
        sb:SetScript("OnValueChanged", function(self, value)
            scrollFrame:SetVerticalScroll(value)
        end)

        scrollFrame:SetScript("OnMouseWheel", function(self, delta)
            local min, max = sb:GetMinMaxValues()
            local current = sb:GetValue()
            local step = 20

            if delta > 0 then current = current - step
            else current = current + step end

            if current < min then current = min end
            if current > max then current = max end
            sb:SetValue(current)
        end)
    end

    scrollFrame.scrollBar = sb

    -- Apply minimal skin
    CCS.SetupScrollBar()

    return sb
end

local function ApplyStyle(self)
    -------------------------------------------------
    -- iLvl Frame
    -------------------------------------------------

    local btn = self.iLvlFrame
    if btn and btn.fontString then
        local fs = btn.fontString
        fs:SetFont(option("fontname_cilvl") or CCS.fontname,
                   option("fontsize_cilvl") or 20,
                   CCS.textoutline)

        if option("showfontshadow") then
            fs:SetShadowColor(unpack(option("fontshadowcolor") or {0,0,0,1}))
            fs:SetShadowOffset(option("fontshadowx") or 0, option("fontshadowy") or 0)
        else
            fs:SetShadowColor(0,0,0,0)
        end
    end
	-- Border Texture for the stats panel
	
	if CharacterStatsPane.ChonkyNS then CharacterStatsPane.ChonkyNS:SetShown(option("showstatborder")) end
	if CharacterStatsPane.BG ~= nil then CharacterStatsPane.BG:SetShown(option("show_stats_background")) end        

    -------------------------------------------------
    -- Sections
    -------------------------------------------------
    for key, section in pairs(self.sections or {}) do
        local frame  = section.frame
        local header = section.header
        local rows   = section.rows

        -------------------------------------------------
        -- Section background
        -------------------------------------------------
        --local secColor = CCS.DarkenColor(option(section.colorKey), .2)
        local secColor = option(section.colorKey) or {1,1,1}
		
        if frame and frame.bg and secColor then
			if option("stataddoncolor") then
				frame.bg:SetColorTexture(.15, .15, .15, 1)
			else
				frame.bg:SetColorTexture(secColor[1], secColor[2], secColor[3], 0.2)
			end
        end

        -------------------------------------------------
        -- Header styling
        -------------------------------------------------
        if header then
            local headerFont = option("fontname_statheaders") or "Fonts\\FRIZQT__.TTF"
            local headerSize = option("fontsize_statheaders") or 14
            local headerColor = option("fontcolor_statheaders")

            header.headerText:SetFont(headerFont, headerSize, CCS.textoutline)
            header.headerText:SetTextColor(headerColor[1], headerColor[2], headerColor[3], headerColor[4])

            -- Gradient bars
            local r = secColor[1]
            local g = secColor[2]
            local b = secColor[3]

            local leftStart  = CreateColor(r, g, b, 0.20)
            local leftEnd    = CreateColor(r, g, b, 1.00)
            local rightStart = CreateColor(r, g, b, 1.00)
            local rightEnd   = CreateColor(r, g, b, 0.20)

            if header.leftTex then
                --header.leftTex:SetGradient("HORIZONTAL", leftStart, leftEnd)
            end
            if header.rightTex then
                --header.rightTex:SetGradient("HORIZONTAL", rightStart, rightEnd)
            end
        end

        -------------------------------------------------
        -- Content rows
        -------------------------------------------------
        for _, row in pairs(rows or {}) do
            -- Left text
            local lf = option("fontname_statname")
            local ls = option("fontsize_statname")
            local lc = option("fontcolor_statname")

            row.leftText:SetFont(lf, ls, CCS.textoutline)
            row.leftText:SetTextColor(lc[1], lc[2], lc[3], lc[4])

            -- Right text
            local rf = option("fontname_stats")
            local rs = option("fontsize_stats")
            local rc = option("fontcolor_stats")

            row.rightText:SetFont(rf, rs, CCS.textoutline)
            row.rightText:SetTextColor(rc[1], rc[2], rc[3], rc[4])

            -- Background
            row.bg:SetColorTexture(.05, .05, .05, 0.6)

            -- Highlight color (based on section color)
            if row.highlight then
                row.highlight:SetColorTexture(secColor[1], secColor[2], secColor[3], 0.3)
            end
        end
    end
end

function module:Initialize(onlyStyle)

	if CCS.AreSecretsDisabled() then
		CCS.initall = true
		return
	end
	
	--if UnitLevel("player") < 10 and CCS.CurrentVersion == CCS.RETAIL then return end
	
	-------------------------------------------------
	-- STYLE-ONLY UPDATE
	-------------------------------------------------
	if onlyStyle == true and _G["CCS_stat_sf"] ~= nil then
		ApplyStyle(self)
		UpdateLayout()
		return
	end

	-------------------------------------------------
	-- FULL INITIALIZATION
	-------------------------------------------------
	if option("showcharacterstats") then

		-- Prepare cache tables
		self.sections = self.sections or {}
		self.iLvlFrame = self.iLvlFrame or nil

		if CCS.CurrentVersion == CCS.RETAIL then
			CharacterStatsPane.ItemLevelCategory:SetPoint("TOP", CharacterStatsPane, "TOP", -3, -7000)
			CharacterStatsPane.AttributesCategory:SetPoint("TOP", CharacterStatsPane, "TOP", -3, -7000)
			CharacterStatsPane.EnhancementsCategory:SetPoint("TOP", CharacterStatsPane, "TOP", -3, -7000)
			CharacterStatsPane.ClassBackground:SetAlpha(0)
			CharacterStatsPane:UnregisterAllEvents()
		end

		if CCS.CurrentVersion == CCS.FOREVER then
			CharacterStatsPane:Show()
			CharacterStatsPane:SetParent(PaperDollFrame)
			CharacterStatsPane.AttributesCategory:Hide()
			CharacterStatsPane.EnhancementsCategory:Hide()
			CharacterStatsPane.ItemLevelCategory:Hide()
			CharacterStatsPane.ItemLevelFrame:Hide()
			select(1, CharacterFrameRightPaneHost:GetRegions()):Hide()
			CharacterStatsPane:SetPoint("TOPLEFT", CharacterFrameRightPaneHostStoneBg, "BOTTOMLEFT", 0,35)
			CharacterStatsPane:SetPoint("BOTTOMRIGHT", CharacterFrameRightPaneHost, "BOTTOMRIGHT", 0,0)	
		end

		if PaperDollSidebarTabs ~= nil and PaperDollSidebarTabs.DecorLeft ~= nil then
			PaperDollSidebarTabs.DecorLeft:Hide()
			PaperDollSidebarTabs.DecorRight:Hide()
		end

		-------------------------------------------------
		-- Scroll Frame
		-------------------------------------------------
		local scrollFrame, scrollChild = CreateStatsScrollFrame(rowWidth)
		local sb = CreateStatsScrollBar(scrollFrame)

		self.scrollFrame = scrollFrame
		self.scrollChild = scrollChild

		-------------------------------------------------
		-- iLvl Frame
		-------------------------------------------------
		local btn = CreateAndUpdateiLvlframe(CharacterStatsPane)
		self.iLvlFrame = btn
		self.iLvlFrame.fontString = btn.fontString

		-------------------------------------------------
		-- Build Sections
		-------------------------------------------------
		local previousSection = nil
		local sectionSpacing = 7

		local orderedKeys = CCS:GetOrderedSections(STAT_SECTIONS)

		for _, key in ipairs(orderedKeys) do
			local section = STAT_SECTIONS_BY_KEY[key]

			if section and bit.band(section.ver, CCS.CurrentVersion) ~= 0 then
				-------------------------------------------------
				-- Section Frame 
				-------------------------------------------------
				local sectionFrameName = "CCS_Section_" .. section.key
				local sectionFrame = _G[sectionFrameName] or CreateFrame("Frame", sectionFrameName, scrollChild, "BackdropTemplate")
				
				-- Cache section entry
				self.sections[section.key] = self.sections[section.key] or {}
				self.sections[section.key].frame = sectionFrame
				self.sections[section.key].rows = self.sections[section.key].rows or {}
				self.sections[section.key].colorKey = section.colorKey

				local secColor_r, secColor_g, secColor_b = unpack(option(section.colorKey) or {1,1,1})
				sectionFrame:SetWidth(rowWidth + 4)

				if not previousSection then
					sectionFrame:SetPoint("TOPLEFT", scrollChild, "TOPLEFT", 0, -sectionSpacing)
				else
					sectionFrame:SetPoint("TOPLEFT", previousSection, "BOTTOMLEFT", 0, -sectionSpacing)
				end

				if not sectionFrame.bg then
					sectionFrame.bg = sectionFrame:CreateTexture(nil, "BACKGROUND")
					sectionFrame.bg:SetAllPoints()
				end

				sectionFrame:SetBackdrop({
					edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
					edgeSize = 6,
					insets = { left = 2, right = 2, top = 2, bottom = 2 }
				})
				sectionFrame:SetBackdropBorderColor(.6, .6, .6, 1)

				-------------------------------------------------
				-- Header Row
				-------------------------------------------------
				local headerName = "CCS_Header_" .. section.key
				local header = CreateHeaderRow(sectionFrame, headerName, section)
				header:SetPoint("TOPLEFT", sectionFrame, "TOPLEFT", 0, 0)

				-- Cache header
				self.sections[section.key].header = header

				-------------------------------------------------
				-- Content Rows
				-------------------------------------------------
				local previousRow = header
				local totalHeight = header:GetHeight()

				for _, rowData in ipairs(section.rows) do
					if bit.band(rowData.ver, CCS.CurrentVersion) ~= 0 then
						local rowFrameName = "CCS_Row_" .. rowData.key
						local row = CreateContentRow(sectionFrame, rowFrameName, rowData.name, rowData.icon, rowData.isAtlas, {
							r = secColor_r or section.color.r,
							g = secColor_g or section.color.g,
							b = secColor_b or section.color.b,
						})

						row:SetPoint("TOPLEFT", previousRow, "BOTTOMLEFT", 0, -rowSpacing)
						previousRow = row
						totalHeight = totalHeight + row:GetHeight() + rowSpacing

						-- Cache row
						self.sections[section.key].rows[rowData.key] = row
					end
				end

				sectionFrame:SetHeight(totalHeight + 3)
				previousSection = sectionFrame
			end
		end

		-------------------------------------------------
		-- Data + Layout
		-------------------------------------------------
		scrollChild:Show()
		CCS.UpdateAllStats(scrollChild)
		ApplyStyle(self)
		UpdateLayout()
	end
end

-- Event handler for character stats
function CCS.CharacterStatsEventHandler(event, ...)
    local arg1 = ...

    if CCS.CurrentVersion ~= CCS.RETAIL and CCS.CurrentVersion ~= CCS.FOREVER then return end
	

    if CCS.initall == true then return end

    if UnitLevel("player") == 10 and CCS.CurrentVersion == CCS.RETAIL and InCombatLockdown() and event == "PLAYER_LEVEL_UP" then CCS.incombat = true return end

    if (event == "UNIT_DAMAGE" or event == "UNIT_ATTACK_SPEED" or event == "UNIT_MAXHEALTH") and arg1 ~= "player" then return end

    if event == "CCS_EVENT_OPTIONS" then
        if not option("showcharacterstats") then
            CCS:RestoreCharacterStatsPane()

			if CCS.CurrentVersion == CCS.FOREVER then
				CharacterStatsPane:Hide()
				if CharacterStatsPane.ChonkyNS then
					CharacterStatsPane.ChonkyNS:Hide()
					CharacterStatsPane.BG:Hide()
				end
			end

			CharacterStatsPane.ChonkyNS:Hide()
			CharacterStatsPane.BG:Hide()
			
			return
        end

		if CCS.CurrentVersion == CCS.FOREVER then

			CharacterStatsPane:Show()
			if CharacterStatsPane.ChonkyNS then
					
				if option("showcharacterstats") then
					CharacterStatsPaneScrollBox:ClearAllPoints()
					CharacterStatsPaneScrollBox:SetPoint("TOPLEFT", CharacterFrameBgbg, "TOPRIGHT", 40, -10000)
					CharacterStatsPaneScrollBox:SetPoint("BOTTOMRIGHT", CharacterFrameBgbg, "BOTTOMRIGHT", 300, -10000)
				else
					CharacterStatsPaneScrollBox:SetPoint("TOPLEFT", CharacterFrameRightPaneHostStoneBg, "BOTTOMLEFT", 0, 0)
					CharacterStatsPaneScrollBox:SetPoint("BOTTOMRIGHT", CharacterFrameRightPaneHost, "BOTTOMRIGHT", 0, 0)
				end

				if option("showstatborder") then
					CharacterStatsPane.ChonkyNS:Show()
				end
				
				if option("show_stats_background") then
					CharacterStatsPane.BG:Show()
				end
			end
		end
		
        module:Initialize()
		CCS.UpdateAllStats()
        return true
    end

    if CharacterFrame and not CharacterFrame:IsVisible() 
        and event ~= "PLAYER_LOOT_SPEC_UPDATED" and event ~= "PLAYER_SPECIALIZATION_CHANGED" and event ~= "PLAYER_LOOT_SPEC_UPDATED" and event ~= "CCS_EVENT_CSHOW"
    then return end

	if not option("showcharacterstats") then return end

	if UnitLevel("player") < 10 and CCS.CurrentVersion == CCS.RETAIL then 
		CharacterStatsPane.AttributesCategory:SetPoint("TOP", CharacterStatsPane, "TOP", -3, -7000)
	end
    
    if event == "PLAYER_STARTED_LOOKING" or event == "PLAYER_STARTED_TURNING" or 
       event == "PLAYER_STOPPED_LOOKING" or event == "PLAYER_STOPPED_TURNING" then
        if CharacterFrame:IsVisible() then
            CCS.UpdateMoveSpeed()
        end
        return
    end

	-- This should only occur in Forever, but the form data is a bit sluggish and if we want to get the shapeshift form we need to wait for it.
	if event == "UPDATE_SHAPESHIFT_FORMS" or event == "UPDATE_SHAPESHIFT_FORM" then 
        C_Timer.After(0, function()
			if _G["CCS_stat_sf"] == nil then
			   module:Initialize()
			end
			
			CCS.UpdateAllStats(_G["CCS_stat_sc"])
			UpdateLayout()
        end)
	end
	
    if not CCS.statsUpdatePending then
        CCS.statsUpdatePending = true
        C_Timer.After(0, function()
            CCS.statsUpdatePending = false
			if _G["CCS_stat_sf"] == nil then
			   module:Initialize()
			end
			CCS.UpdateAllStats(_G["CCS_stat_sc"])
			UpdateLayout()
            -- Rebuild the options panel priority slots section for the new spec.
            if event == "PLAYER_SPECIALIZATION_CHANGED" then
                local optFrame = _G["CCS_Options"]
                if optFrame and optFrame:IsShown() then
                    CCS:RefreshOptionsUI()
                end
            end
        end)
    end
end