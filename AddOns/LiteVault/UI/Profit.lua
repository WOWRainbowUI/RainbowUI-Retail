-- UI/Profit.lua
local addonName, lv = ...
local CreateFrame = lv.CreateFrame or CreateFrame -- flat Modern backdrops (Theme.lua)
local L = lv.L

-- Profit UI renders GoldTracker-backed transaction history and summaries.
-- Transaction capture and source classification live in GoldTracker.lua.
local function UIText(key, fallback)
    local v = L and L[key]
    if v and v ~= "" and v ~= key then
        return v
    end
    local enUS = lv.LocaleData and lv.LocaleData["enUS"]
    local baseValue = enUS and enUS[key]
    if baseValue and baseValue ~= "" then
        return baseValue
    end
    return fallback or key
end

local function FormatGoldAligned(copperAmount, iconSize)
    return lv.FormatGoldAligned(copperAmount, iconSize)
end

local LVWindow = lv.LVWindow
local WeeklyBox = lv.WeeklyBox
local weeklyUI = lv.weeklyUI
local GetCurrentWeeklyQuestList = lv.GetCurrentWeeklyQuestList
local BuildWeeklyWarningText = lv.BuildWeeklyWarningText
local UpdateWeeklyWarningLayout = lv.UpdateWeeklyWarningLayout
local RenderWeeklyQuestRows = lv.RenderWeeklyQuestRows

local GoldBox = CreateFrame("Frame", nil, LVWindow, "BackdropTemplate")
GoldBox:SetSize(360, 218) -- Width matched to WeeklyBox (360)
GoldBox:SetPoint("TOP", WeeklyBox, "BOTTOM", 0, -6) -- Perfectly aligned with WeeklyBox
GoldBox:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 14 })
lv.EnsureBorderStyle(GoldBox, "panelMedium")

-- Store reference for theming
lv.GoldBox = GoldBox

C_Timer.After(0, function()
    if lv.RegisterThemedElement then
        lv.RegisterThemedElement(GoldBox, function(f, theme)
            f:SetBackdropColor(unpack(theme.backgroundTransparent))
            lv.ApplyBorderStyle(f, "panel", theme)
        end)
        local t = lv.GetTheme()
        GoldBox:SetBackdropColor(unpack(t.backgroundTransparent))
        lv.ApplyBorderStyle(GoldBox, "panel", t)
    end
end)

local function CreateProfitPanel(parent, width, height)
    local panel = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    panel:SetSize(width, height)
    panel:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        edgeSize = 12,
        insets = { left = 3, right = 3, top = 3, bottom = 3 }
    })
    return panel
end

local function ApplyProfitPanelTheme(panel, theme)
    panel:SetBackdropColor(unpack(theme.buttonBgAlt or theme.backgroundTransparent or theme.background))
    panel:SetBackdropBorderColor(unpack(theme.borderSecondary or theme.borderPrimary))
end

local function ApplyProfitSummaryBoxTheme(panel, theme)
    panel:SetBackdropColor(unpack(theme.backgroundSolid or theme.buttonBg or theme.background))
    panel:SetBackdropBorderColor(unpack(theme.borderPrimary))
end

local function CreateProfitHeaderButton(parent, width, label)
    local button = CreateFrame("Button", nil, parent, "BackdropTemplate")
    button:SetSize(width, 22)
    button:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        edgeSize = 12,
        insets = { left = 3, right = 3, top = 3, bottom = 3 }
    })
    button.Text = button:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    button.Text:SetPoint("CENTER")
    button.Text:SetText(label or "")
    return button
end

local function FormatProfitGoalInputGold(copper)
    local gold = (tonumber(copper) or 0) / 10000
    local text = string.format("%.2f", gold)
    text = text:gsub("%.?0+$", "")
    return text
end

local function ParseProfitGoalGoldInput(text)
    if type(text) ~= "string" then
        return nil
    end

    local cleaned = text:gsub("[,%s]", ""):gsub("[gG]", "")
    if cleaned == "" then
        return 0
    end

    local amountGold = tonumber(cleaned)
    if not amountGold or amountGold < 0 then
        return nil
    end

    return math.floor((amountGold * 10000) + 0.5)
end

local function FormatProfitGoalPercentText(percent)
    local clamped = math.max(0, math.min(1, tonumber(percent) or 0))
    return string.format("%d%%", math.floor((clamped * 100) + 0.5))
end

local function CreateProfitEntryRow(parent, yOffset)
    local row = CreateProfitPanel(parent, 402, 54)
    row:SetPoint("TOPLEFT", 18, yOffset)

    row.name = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    row.name:SetPoint("TOPLEFT", 14, -11)
    row.name:SetJustifyH("LEFT")
    row.name:SetWidth(240)

    row.gold = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    row.gold:SetPoint("BOTTOMRIGHT", -14, 10)
    row.gold:SetWidth(144)
    row.gold:SetJustifyH("RIGHT")
    row.gold:SetWordWrap(false)
    if row.gold.SetNonSpaceWrap then
        row.gold:SetNonSpaceWrap(false)
    end

    return row
end

local function ConfigureProfitHiddenScroll(scrollFrame)
    scrollFrame:EnableMouseWheel(true)
    scrollFrame:SetScript("OnMouseWheel", function(self, delta)
        local current = self:GetVerticalScroll()
        local maxScroll = self:GetVerticalScrollRange()
        local step = 54
        local newScroll = current - (delta * step)
        self:SetVerticalScroll(math.max(0, math.min(newScroll, maxScroll)))
    end)
end

local function GetProfitListRow(pool, parent, index)
    if not pool[index] then
        local row = CreateProfitEntryRow(parent, 0)
        row:ClearAllPoints()
        if lv.RegisterThemedElement then
            lv.RegisterThemedElement(row, ApplyProfitPanelTheme)
        end
        local t = lv.GetTheme and lv.GetTheme()
        if t then
            ApplyProfitPanelTheme(row, t)
        end
        pool[index] = row
    end
    return pool[index]
end

local function GetStartOfDayTimestamp(timestamp)
    local d = date("*t", timestamp or time())
    d.hour, d.min, d.sec = 0, 0, 0
    return time(d)
end

local function GetCurrentProfitCharKey()
    return lv.PLAYER_KEY
end

local function GetCharacterRecord(charKey)
    if not (LiteVaultDB and charKey) then
        return nil
    end
    local data = LiteVaultDB[charKey]
    return type(data) == "table" and data or nil
end

local function GetCharacterDisplayName(charKey)
    -- WoW Forever keys are GUIDs, so the name comes from the character's record.
    if lv.GetCharacterName then
        return lv.GetCharacterName(charKey)
    end
    return (type(charKey) == "string" and charKey:match("^([^-]+)")) or charKey or "Unknown"
end

local function GetSourceDefinitions()
    return (lv.GetProfitSources and lv.GetProfitSources()) or {}
end

local function GetTransactionsForPeriod(period, opts)
    if not lv.GetProfitTransactions then
        return {}
    end
    local query = {}
    for key, value in pairs(opts or {}) do
        query[key] = value
    end
    query.period = period
    return lv.GetProfitTransactions(query) or {}
end

local function GetSummaryForPeriod(period, opts)
    if not lv.GetProfitSummary then
        return {
            period = period,
            count = 0,
            income = 0,
            expense = 0,
            net = 0,
            transactions = {},
        }
    end
    return lv.GetProfitSummary(period, opts) or {
        period = period,
        count = 0,
        income = 0,
        expense = 0,
        net = 0,
        transactions = {},
    }
end

local function BuildProfitGraphBuckets(transactions, labels)
    local points = {}
    local buckets = {}
    for _, tx in ipairs(transactions or {}) do
        if tx and tx.timestamp and tx.amount then
            local bucketKey = labels.bucketFn(tx.timestamp)
            buckets[bucketKey] = (buckets[bucketKey] or 0) + tx.amount
        end
    end

    for _, entry in ipairs(labels.order) do
        points[#points + 1] = {
            label = entry.label,
            tooltipLabel = entry.tooltipLabel,
            value = buckets[entry.bucketKey] or 0,
        }
    end

    return points
end

local function FormatProfitGraphAmount(amount)
    amount = amount or 0
    if amount > 0 then
        return "|cff00ff00+" .. FormatGoldAligned(amount, 14) .. "|r"
    elseif amount < 0 then
        return "|cffff0000-" .. FormatGoldAligned(math.abs(amount), 14) .. "|r"
    end
    return FormatGoldAligned(0, 14)
end

local function GetLineAngle(dx, dy)
    if math.atan2 then
        return math.atan2(dy, dx)
    end
    if dx == 0 then
        return (dy >= 0) and (math.pi / 2) or (-math.pi / 2)
    end
    local angle = math.atan(dy / dx)
    if dx < 0 then
        angle = angle + math.pi
    end
    return angle
end

local function BuildWeeklyProfitGraphSeries(charKey)
    local now = time()
    local todayStart = GetStartOfDayTimestamp(now)
    local resetStart = (lv.GetLastWeeklyReset and lv.GetLastWeeklyReset()) or (todayStart - (6 * 86400))
    local firstDay = GetStartOfDayTimestamp(resetStart)
    local dayCount = math.max(1, math.min(7, math.floor((todayStart - firstDay) / 86400) + 1))
    local transactions = GetTransactionsForPeriod("week", {
        charKey = charKey,
        includeIgnored = true,
        region = nil,
    })
    local labels = { order = {} }
    for i = 0, dayCount - 1 do
        local dayStart = firstDay + (i * 86400)
        labels.order[#labels.order + 1] = {
            bucketKey = dayStart,
            label = date("%a", dayStart):sub(1, 3),
            tooltipLabel = date("%b %d", dayStart),
        }
    end
    labels.bucketFn = GetStartOfDayTimestamp
    local points = BuildProfitGraphBuckets(transactions, labels)

    return {
        title = UIText("LABEL_WEEKLY_PROFIT"),
        subtitle = UIText("TEXT_PROFIT_WEEKLY_GRAPH_SUBTITLE"),
        emptyText = UIText("TEXT_PROFIT_GRAPH_EMPTY_WEEKLY"),
        points = points,
    }
end

local function BuildWarbandProfitGraphSeries()
    local now = time()
    local todayStart = GetStartOfDayTimestamp(now)
    local resetStart = (lv.GetLastWeeklyReset and lv.GetLastWeeklyReset()) or (todayStart - (6 * 86400))
    local firstDay = GetStartOfDayTimestamp(resetStart)
    local dayCount = math.max(1, math.min(7, math.floor((todayStart - firstDay) / 86400) + 1))
    local transactions = GetTransactionsForPeriod("week")
    local labels = { order = {} }
    for i = 0, dayCount - 1 do
        local dayStart = firstDay + (i * 86400)
        labels.order[#labels.order + 1] = {
            bucketKey = dayStart,
            label = date("%a", dayStart):sub(1, 3),
            tooltipLabel = date("%b %d", dayStart),
        }
    end
    labels.bucketFn = GetStartOfDayTimestamp
    local points = BuildProfitGraphBuckets(transactions, labels)

    return {
        title = UIText("LABEL_WARBAND_PROFIT"),
        subtitle = UIText("TEXT_PROFIT_WARBAND_GRAPH_SUBTITLE"),
        emptyText = UIText("TEXT_PROFIT_GRAPH_EMPTY_WARBAND"),
        points = points,
    }
end

local function BuildMonthlyProfitGraphSeries(charKey)
    local now = time()
    local today = date("*t", now)
    local transactions = GetTransactionsForPeriod("month", {
        charKey = charKey,
        includeIgnored = true,
        region = nil,
    })
    local dayCount = today.day
    local labels = { order = {} }
    for day = 1, dayCount do
        local label = ((day == 1) or (day == dayCount) or (day % 5 == 0)) and tostring(day) or ""
        labels.order[#labels.order + 1] = {
            bucketKey = day,
            label = label,
            tooltipLabel = string.format("%s %d", date("%b", now), day),
        }
    end
    labels.bucketFn = function(timestamp)
        return date("*t", timestamp).day
    end
    local points = BuildProfitGraphBuckets(transactions, labels)
    local hasHistory = false
    for _, point in ipairs(points) do
        if (point.value or 0) ~= 0 then
            hasHistory = true
            break
        end
    end

    return {
        title = UIText("LABEL_MONTHLY_PROFIT"),
        subtitle = UIText("TEXT_PROFIT_MONTHLY_GRAPH_SUBTITLE"),
        emptyText = hasHistory and UIText("TEXT_PROFIT_GRAPH_EMPTY_MONTHLY") or UIText("TEXT_PROFIT_GRAPH_PENDING_MONTHLY"),
        points = points,
    }
end

local function GetProfitLedgerSourceName(key)
    for _, source in ipairs(GetSourceDefinitions()) do
        if source.key == key then
            return source.label or key
        end
    end
    return key or ""
end

local function GetProfitTokenMonthlyText()
    local count = lv.GetCurrentMonthWowTokenPurchaseCount and lv.GetCurrentMonthWowTokenPurchaseCount() or 0
    return string.format(UIText("TEXT_PROFIT_TOKENS_THIS_MONTH_FMT", "Tokens This Month: %d"), count)
end

local function BuildGoalProgressFromSummary(period, summary)
    local goalEntry = lv.GetProfitGoal and lv.GetProfitGoal(period) or nil
    local goalAmount = goalEntry and tonumber(goalEntry.amount) or 0
    local current = summary and tonumber(summary.net) or 0
    return {
        period = period,
        goal = goalAmount,
        current = current,
        remaining = (goalAmount > 0) and math.max(0, goalAmount - current) or 0,
        percent = (goalAmount > 0) and math.min(1, current / goalAmount) or 0,
        met = (goalAmount > 0) and (current >= goalAmount) or false,
        scope = goalEntry and goalEntry.scope or "warband",
        updatedAt = goalEntry and goalEntry.updatedAt or nil,
    }
end

local function ShowProfitTokenMonthlyTooltip(owner)
    GameTooltip:SetOwner(owner, "ANCHOR_TOP")
    GameTooltip:AddLine(UIText("TITLE_PROFIT_WOW_TOKENS_THIS_MONTH", "WoW Tokens This Month"), 1, 0.82, 0)
    GameTooltip:AddLine(UIText("TOOLTIP_PROFIT_WOW_TOKENS_THIS_MONTH", "Counts WoW Tokens purchased during the current calendar month. Token purchases are excluded from profit totals."), 1, 1, 1, true)
    GameTooltip:Show()
end

local function IsProfitAuctionFeeTransaction(trans)
    return trans and (trans.source == "ahFee" or (trans.source == "auction" and trans.detailName == "Fee"))
end

local function GetProfitAuctionFeeQuantitySuffix(detailText)
    if type(detailText) ~= "string" then
        return ""
    end
    return detailText:match("( x%d+)$") or ""
end

local function GetProfitGenericDetailFallback(trans)
    if not trans or not trans.source then
        return ""
    end
    if trans.source == "ahFee" then
        return UIText("TEXT_PROFIT_FALLBACK_AUCTION_DEPOSIT")
    elseif trans.source == "upgrade" then
        return UIText("TEXT_PROFIT_FALLBACK_GEAR_UPGRADE")
    elseif trans.source == "quest" then
        return UIText("TEXT_PROFIT_FALLBACK_GOLD_REWARD")
    elseif trans.source == "worldQuest" then
        return UIText("TEXT_PROFIT_FALLBACK_GOLD_REWARD")
    elseif trans.source == "mail" then
        return (tonumber(trans.amount) or 0) < 0
            and UIText("TEXT_PROFIT_FALLBACK_GOLD_SENT")
            or UIText("TEXT_PROFIT_FALLBACK_GOLD_RECEIVED")
    elseif trans.source == "wowToken" then
        return UIText("TEXT_PROFIT_FALLBACK_WOW_TOKEN_PURCHASE", "WoW Token Purchase")
    elseif trans.source == "auction" then
        return (tonumber(trans.amount) or 0) < 0
            and UIText("TEXT_PROFIT_FALLBACK_AUCTION_PURCHASE")
            or UIText("TEXT_PROFIT_FALLBACK_AUCTION_SALE")
    elseif trans.source == "guildBank" then
        return (tonumber(trans.amount) or 0) < 0
            and UIText("TEXT_PROFIT_FALLBACK_GUILD_DEPOSIT")
            or UIText("TEXT_PROFIT_FALLBACK_GUILD_WITHDRAWAL")
    elseif trans.source == "trade" then
        return (tonumber(trans.amount) or 0) < 0
            and UIText("TEXT_PROFIT_FALLBACK_TRADE_PAYMENT")
            or UIText("TEXT_PROFIT_FALLBACK_TRADE_GAIN")
    elseif trans.source == "crafting" then
        return UIText("TEXT_PROFIT_FALLBACK_CRAFTING_ORDER")
    elseif trans.source == "loot" then
        return UIText("TEXT_PROFIT_FALLBACK_RAW_GOLD")
    elseif trans.source == "repair" then
        return UIText("TEXT_PROFIT_FALLBACK_SERVICE_COST")
    elseif trans.source == "training" then
        return UIText("TEXT_PROFIT_FALLBACK_TRAINING_COST")
    elseif trans.source == "transmog" then
        return UIText("TEXT_PROFIT_FALLBACK_APPEARANCE_COST")
    elseif trans.source == "flightpath" then
        return UIText("TEXT_PROFIT_FALLBACK_TRAVEL_COST")
    elseif trans.source == "barber" then
        return UIText("TEXT_PROFIT_FALLBACK_BARBER_COST")
    elseif trans.source == "blackMarket" then
        return UIText("TEXT_PROFIT_FALLBACK_BLACK_MARKET_PURCHASE")
    end
    return GetProfitLedgerSourceName(trans.source)
end

local function IsProfitGenericSourceDetail(trans, detailName, sourceName, genericFallback)
    if type(detailName) ~= "string" or detailName == "" then
        return true
    end
    if detailName == sourceName or detailName == genericFallback then
        return true
    end
    if trans and trans.source == "worldQuest" and detailName == GetProfitLedgerSourceName("loot") then
        return true
    end
    if trans and trans.source == "loot" and detailName == GetProfitLedgerSourceName("loot") then
        return true
    end
    if not trans or not trans.source then
        return false
    end

    local genericNames = {
        mail = { Mail = true },
        auction = { Auction = true, ["Auction House"] = true },
        guildBank = { ["Guild Bank"] = true },
        trade = { Trade = true },
        crafting = { Craft = true, Crafting = true },
    }

    local names = genericNames[trans.source]
    return names and names[detailName] or false
end

local GetProfitLedgerDetailText

local function GetProfitLedgerSourceTag(trans)
    if not trans or not trans.source then
        return ""
    end
    if IsProfitAuctionFeeTransaction(trans) then
        return "AH Fee"
    end
    if trans.source == "wowToken" then
        return "Token"
    end
    if trans.source == "auction" or trans.source == "ahFee" then
        return "AH"
    end
    return GetProfitLedgerSourceName(trans.source)
end

local function GetProfitLedgerDisplayTextFromLink(itemLink)
    if type(itemLink) ~= "string" or itemLink == "" then
        return nil
    end
    local itemName = itemLink:match("%[(.-)%]")
    if not itemName or itemName == "" then
        return nil
    end

    local itemID = tonumber(itemLink:match("|Hitem:(%d+)"))
    local suffix = itemLink:match("|h|r(.*)$") or ""
    if itemID and C_Item and C_Item.GetItemInfo and C_Item.GetItemQualityColor then
        local resolvedName, _, quality = C_Item.GetItemInfo(itemID)
        if resolvedName and quality then
            local _, _, _, qualityHex = C_Item.GetItemQualityColor(quality)
            if qualityHex and qualityHex ~= "" then
                return "|c" .. qualityHex .. "[" .. resolvedName .. "]|r" .. suffix
            end
        end
    end

    local colorCode = itemLink:match("(|c%x%x%x%x%x%x%x%x)")
    if colorCode then
        return colorCode .. "[" .. itemName .. "]|r" .. suffix
    end
    return "[" .. itemName .. "]" .. suffix
end

local function GetProfitLedgerResolvedItemLink(trans)
    if not trans then
        return nil
    end

    if type(trans.detailLink) == "string" and trans.detailLink:match("|Hitem:") then
        return trans.detailLink
    end

    local itemID = tonumber(trans.itemID)
    if itemID and itemID > 0 then
        local itemLink = nil
        if C_Item and C_Item.GetItemInfo then
            itemLink = select(2, C_Item.GetItemInfo(itemID))
        end
        if type(itemLink) == "string" and itemLink:match("|Hitem:") then
            return itemLink
        end
    end

    return nil
end

local function GetProfitVendorDetailDisplay(trans)
    if not trans then
        return ""
    end

    local itemLink = GetProfitLedgerResolvedItemLink(trans)
    local count = tonumber(trans.count) or 1
    if itemLink then
        local displayLink = GetProfitLedgerDisplayTextFromLink(itemLink) or itemLink
        return string.format("%dx %s", count, displayLink)
    end

    local detailName = trans.detailName
    if type(detailName) == "string" and detailName ~= "" then
        return string.format("%dx %s", count, detailName)
    end

    return GetProfitLedgerDetailText(trans)
end

local function GetProfitUpgradeDetailDisplay(trans)
    if not trans then
        return ""
    end
    return GetProfitGenericDetailFallback(trans)
end

local function GetProfitLedgerDetailDisplay(trans)
    if not trans then
        return ""
    end
    if trans.source == "vendor" then
        return GetProfitVendorDetailDisplay(trans)
    end
    if trans.source == "upgrade" then
        return GetProfitUpgradeDetailDisplay(trans)
    end
    if IsProfitAuctionFeeTransaction(trans) then
        return GetProfitLedgerDetailText(trans)
    end
    if trans.cacheItemLink and trans.cacheItemLink ~= "" then
        return GetProfitLedgerDisplayTextFromLink(trans.cacheItemLink) or GetProfitLedgerDetailText(trans)
    end
    if trans.detailLink and trans.detailLink ~= "" then
        return GetProfitLedgerDisplayTextFromLink(trans.detailLink) or GetProfitLedgerDetailText(trans)
    end
    return GetProfitLedgerDetailText(trans)
end

GetProfitLedgerDetailText = function(trans)
    if not trans then
        return ""
    end
    if IsProfitAuctionFeeTransaction(trans) then
        local feeName = trans.detailLink and GetProfitLedgerDisplayTextFromLink(trans.detailLink)
            or trans.detailText
            or ((trans.detailName and trans.detailName ~= trans.sourceLabel) and trans.detailName)
        if not feeName or feeName == "" or feeName == "Auction House" then
            return GetProfitGenericDetailFallback(trans)
        end
        return string.format("%s%s", feeName, GetProfitAuctionFeeQuantitySuffix(trans.detailText))
    end
    if trans.source == "cache" and trans.cacheName and trans.cacheName ~= "" then
        return trans.cacheName
    end
    if trans.source == "upgrade" then
        return GetProfitGenericDetailFallback(trans)
    end
    local sourceName = GetProfitLedgerSourceName(trans.source)
    local genericFallback = GetProfitGenericDetailFallback(trans)
    local detailName = trans.detailName
    if type(detailName) == "string" then
        if IsProfitGenericSourceDetail(trans, detailName, sourceName, genericFallback) then
            detailName = nil
        end
    end
    if detailName and detailName ~= "" then
        return detailName
    end
    return genericFallback
end

local function GetProfitLedgerTooltipLink(trans)
    if trans and trans.source == "upgrade" then
        return nil
    end
    return trans and (trans.cacheItemLink or trans.detailLink) or nil
end

local function FormatProfitLedgerAmount(amount)
    amount = amount or 0
    local color = amount >= 0 and "00ff00" or "ff4444"
    local sign = amount >= 0 and "+" or "-"
    return string.format("|cff%s%s%s|r", color, sign, FormatGoldAligned(math.abs(amount), 14))
end

local PROFIT_BREAKDOWN_SOURCE_COLORS = {
    auction = { 1.00, 0.65, 0.00, 1 },      -- WGT Auction House orange
    wowToken = { 0.00, 0.80, 1.00, 1 },     -- LiteVault WoW Token cyan
    ahFee = { 1.00, 0.65, 0.00, 1 },        -- WGT AH Fee orange
    blackMarket = { 1.00, 0.65, 0.00, 1 },  -- WGT Black Market orange
    vendor = { 0.27, 1.00, 0.27, 1 },       -- WGT Vendor green
    quest = { 1.00, 1.00, 0.00, 1 },        -- WGT Quest yellow
    worldQuest = { 0.00, 0.80, 1.00, 1 },   -- WGT World Quest cyan
    loot = { 1.00, 1.00, 1.00, 1 },         -- WGT Looted white
    flightpath = { 1.00, 1.00, 1.00, 1 },   -- WGT Flight Path white
    trade = { 0.00, 1.00, 1.00, 1 },        -- WGT Trade cyan
    mail = { 1.00, 0.87, 0.68, 1 },         -- WGT Mail parchment
    warbandBank = { 0.27, 0.53, 1.00, 1 },  -- WGT Warband Bank blue
    guildBank = { 0.69, 0.28, 0.97, 1 },    -- WGT Guild Bank purple
    crafting = { 0.67, 0.83, 0.45, 1 },     -- WGT Craft green
    repair = { 1.00, 0.42, 0.42, 1 },       -- WGT Repair salmon
    transmog = { 0.80, 0.60, 1.00, 1 },     -- WGT Transmog lavender
    training = { 0.85, 0.65, 0.13, 1 },     -- WGT Training goldenrod
    cache = { 0.33, 0.78, 0.96, 1 },        -- LiteVault-only cache accent
    upgrade = { 0.98, 0.45, 0.28, 1 },      -- LiteVault-only upgrade accent
    other = { 0.72, 0.74, 0.78, 1 },
}

local function GetProfitBreakdownSourceColor(source)
    local color = PROFIT_BREAKDOWN_SOURCE_COLORS[source or "other"] or PROFIT_BREAKDOWN_SOURCE_COLORS.other
    return color[1], color[2], color[3], color[4]
end

local function WrapProfitSourceText(source, text)
    if not text or text == "" then
        return ""
    end

    local r, g, b = GetProfitBreakdownSourceColor(source)
    return CreateColor(r, g, b):WrapTextInColorCode(tostring(text))
end

local function GetProfitBreakdownSourceLabel(source)
    return GetProfitLedgerSourceName(source)
end

local function BuildWarbandSourceBreakdown(transactions)
    local function ApplyRoundedDisplayPercents(entries)
        local remainders = {}
        local assigned = 0

        for index, entry in ipairs(entries) do
            local exact = math.max(0, (entry.share or 0) * 100)
            local base = math.floor(exact)
            entry.displayPercent = base
            assigned = assigned + base
            remainders[#remainders + 1] = {
                index = index,
                remainder = exact - base,
                amount = entry.amount or 0,
            }
        end

        table.sort(remainders, function(a, b)
            if a.remainder == b.remainder then
                return (a.amount or 0) > (b.amount or 0)
            end
            return (a.remainder or 0) > (b.remainder or 0)
        end)

        local remaining = math.max(0, 100 - assigned)
        local cursor = 1
        while remaining > 0 and remainders[cursor] do
            local target = entries[remainders[cursor].index]
            if target then
                target.displayPercent = (target.displayPercent or 0) + 1
                remaining = remaining - 1
            end
            cursor = cursor + 1
            if cursor > #remainders then
                cursor = 1
            end
        end
    end

    local function Flatten(entries, total, key)
        local flattened = {}
        for _, entry in ipairs(entries or {}) do
            local amount = entry and entry[key] or 0
            if amount and amount > 0 then
                local source = entry.source or "other"
                flattened[#flattened + 1] = {
                    source = source,
                    label = entry.sourceLabel or GetProfitBreakdownSourceLabel(source),
                    amount = amount,
                    share = (total > 0) and (amount / total) or 0,
                }
            end
        end

        if total > 0 and #flattened > 0 then
            ApplyRoundedDisplayPercents(flattened)
        end

        table.sort(flattened, function(a, b)
            if a.amount == b.amount then
                return tostring(a.label or "") < tostring(b.label or "")
            end
            return (a.amount or 0) > (b.amount or 0)
        end)
        return flattened
    end

    if lv.GetProfitSourceBreakdown then
        local breakdown = lv.GetProfitSourceBreakdown("week") or {}
        local entries = breakdown.entries or {}
        return {
            incomeEntries = Flatten(entries, breakdown.income or 0, "income"),
            expenseEntries = Flatten(entries, breakdown.expense or 0, "expense"),
            totalIncome = breakdown.income or 0,
            totalExpense = breakdown.expense or 0,
        }
    end

    local incomeBySource, expenseBySource = {}, {}
    local totalIncome, totalExpense = 0, 0
    for _, tx in ipairs(transactions or {}) do
        if tx and tx.source and tx.source ~= "warbandBank" then
            local amount = tx.amount or 0
            if amount > 0 then
                incomeBySource[tx.source] = (incomeBySource[tx.source] or 0) + amount
                totalIncome = totalIncome + amount
            elseif amount < 0 then
                expenseBySource[tx.source] = (expenseBySource[tx.source] or 0) + math.abs(amount)
                totalExpense = totalExpense + math.abs(amount)
            end
        end
    end

    local function FlattenFallback(map, total)
        local entries = {}
        for source, amount in pairs(map) do
            entries[#entries + 1] = {
                source = source,
                label = GetProfitBreakdownSourceLabel(source),
                amount = amount,
                share = (total > 0) and (amount / total) or 0,
            }
        end
        table.sort(entries, function(a, b)
            if a.amount == b.amount then
                return tostring(a.label or "") < tostring(b.label or "")
            end
            return (a.amount or 0) > (b.amount or 0)
        end)
        if total > 0 and #entries > 0 then
            ApplyRoundedDisplayPercents(entries)
        end
        return entries
    end

    return {
        incomeEntries = FlattenFallback(incomeBySource, totalIncome),
        expenseEntries = FlattenFallback(expenseBySource, totalExpense),
        totalIncome = totalIncome,
        totalExpense = totalExpense,
    }
end

local function FormatProfitBreakdownShare(value)
    if type(value) == "table" then
        if value.displayPercent ~= nil then
            return string.format("%d%%", value.displayPercent)
        end
        value = value.share
    end
    return string.format("%d%%", math.floor(((value or 0) * 100) + 0.5))
end

local RenderProfitLedger
local RenderWarbandProfitBreakdown

-- Filters are explicit booleans so new sources can default on without
-- overwriting sources the user intentionally unchecked.
local function ProfitLedgerMatchesSourceFilter(trans, activeFilters)
    if type(activeFilters) ~= "table" or not next(activeFilters) then
        return true
    end
    return trans and trans.source and activeFilters[trans.source] == true
end

local function BuildProfitLedgerFilterOptions(transactions)
    local options = {}

    for _, source in ipairs(GetSourceDefinitions()) do
        if source.key ~= "wowToken" then
            options[#options + 1] = {
                key = source.key,
                label = (source.key == "auction") and "AH" or GetProfitLedgerSourceName(source.key),
            }
        end
    end

    return options
end

local function CountProfitLedgerSelectedFilters(activeFilters)
    local count = 0
    if type(activeFilters) ~= "table" then
        return 0
    end
    for _, enabled in pairs(activeFilters) do
        if enabled == true then
            count = count + 1
        end
    end
    return count
end

local function SetProfitLedgerFiltersFromOptions(frame, options, checked)
    frame.activeSourceFilters = {}
    for _, option in ipairs(options or {}) do
        frame.activeSourceFilters[option.key] = checked and true or false
    end
end

local function UpdateProfitLedgerFilterButtonLabel(frame)
    if not (frame and frame.filterToggle and frame.filterToggle.Text) then
        return
    end

    local totalCount = #(frame.currentFilterOptions or {})
    local selectedCount = CountProfitLedgerSelectedFilters(frame.activeSourceFilters)
    local label = UIText("BUTTON_FILTER")
    if totalCount > 0 and selectedCount < totalCount then
        label = string.format("%s (%d)", label, selectedCount)
    end
    frame.filterToggle.Text:SetText(label)
end

local function StyleProfitLedgerFilterButton(button, active)
    local t = lv.GetTheme and lv.GetTheme()
    if not button or not t then
        return
    end
    if active then
        button:SetBackdropColor(unpack(t.tabActive or t.buttonBgHover or t.buttonBg))
        button:SetBackdropBorderColor(unpack(t.tabActiveBorder or t.borderPrimary))
        if button.Text then
            button.Text:SetTextColor(unpack(t.textPrimary))
        end
    else
        button:SetBackdropColor(unpack(t.buttonBgAlt or t.buttonBg))
        button:SetBackdropBorderColor(unpack(t.borderPrimary))
        if button.Text then
            button.Text:SetTextColor(unpack(t.textSecondary or t.textPrimary))
        end
    end
end

local function ApplyProfitLedgerFilterMenuTheme(frame, theme)
    if not (frame and theme) then
        return
    end

    if frame.filterMenu then
        frame.filterMenu:SetBackdropColor(unpack(theme.background))
        frame.filterMenu:SetBackdropBorderColor(unpack(theme.borderPrimary))
        if frame.filterMenu.title then
            frame.filterMenu.title:SetTextColor(unpack(theme.textPrimary))
        end
        if frame.filterMenu.close then
            StyleProfitLedgerFilterButton(frame.filterMenu.close, false)
        end
        if frame.filterMenu.allBtn then
            StyleProfitLedgerFilterButton(frame.filterMenu.allBtn, false)
        end
        if frame.filterMenu.noneBtn then
            StyleProfitLedgerFilterButton(frame.filterMenu.noneBtn, false)
        end
    end

    if frame.filterToggle then
        StyleProfitLedgerFilterButton(frame.filterToggle, frame.filterMenu and frame.filterMenu:IsShown())
    end

    if frame.modeToggle then
        StyleProfitLedgerFilterButton(frame.modeToggle, false)
    end

    if frame.filterChecks then
        for _, cb in ipairs(frame.filterChecks) do
            if cb and cb.Text then
                cb.Text:SetTextColor(unpack(theme.textSecondary or theme.textPrimary))
            end
        end
    end
end

local function CreateProfitLedgerFilterButton(parent, width, label)
    local button = CreateFrame("Button", nil, parent, "BackdropTemplate")
    button:SetSize(width, 20)
    button:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        edgeSize = 12,
        insets = { left = 3, right = 3, top = 3, bottom = 3 }
    })
    button.Text = button:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    button.Text:SetPoint("CENTER")
    button.Text:SetText(label)
    StyleProfitLedgerFilterButton(button, false)
    return button
end

local function GetProfitLedgerFilterCheck(frame, index)
    frame.filterChecks = frame.filterChecks or {}
    if not frame.filterChecks[index] then
        local cb = CreateFrame("CheckButton", nil, frame.filterMenu,
            lv.IsForever and "UICheckButtonTemplate" or "InterfaceOptionsCheckButtonTemplate")
        if lv.IsForever then
            cb:SetSize(24, 24)
            cb.Text = cb:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
            cb.Text:SetPoint("LEFT", cb, "RIGHT", 2, 0)
        end
        cb:SetScript("OnClick", function(self)
            local parent = self.ownerFrame
            if not parent then
                return
            end
            parent.activeSourceFilters = parent.activeSourceFilters or {}
            if self:GetChecked() then
                parent.activeSourceFilters[self.filterKey] = true
            else
                parent.activeSourceFilters[self.filterKey] = false
            end
            UpdateProfitLedgerFilterButtonLabel(parent)
            if parent.currentLedgerSeries then
                RenderProfitLedger(parent.currentLedgerSeries)
            end
        end)
        local t = lv.GetTheme and lv.GetTheme()
        if t and cb.Text then
            cb.Text:SetTextColor(unpack(t.textSecondary or t.textPrimary))
        end
        frame.filterChecks[index] = cb
    end
    return frame.filterChecks[index]
end

local function RefreshProfitLedgerFilterMenu(frame, options)
    if not (frame and frame.filterMenu) then
        return
    end

    frame.currentFilterOptions = options or {}
    frame.activeSourceFilters = frame.activeSourceFilters or {}

    local columns = 2
    for index, option in ipairs(frame.currentFilterOptions) do
        local cb = GetProfitLedgerFilterCheck(frame, index)
        cb.ownerFrame = frame
        cb.filterKey = option.key
        cb.Text:SetText(option.label)
        cb:SetChecked(frame.activeSourceFilters[option.key] == true)
        cb:ClearAllPoints()
        local column = (index - 1) % columns
        local row = math.floor((index - 1) / columns)
        cb:SetPoint("TOPLEFT", 14 + (column * 170), -56 - (row * 24))
        cb:Show()
    end
    if frame.filterChecks then
        for index = #frame.currentFilterOptions + 1, #frame.filterChecks do
            frame.filterChecks[index]:Hide()
        end
    end

    frame.filterMenu:SetWidth(360)
    frame.filterMenu:SetHeight(math.max(92, 64 + (math.ceil(#frame.currentFilterOptions / columns) * 24)))
    UpdateProfitLedgerFilterButtonLabel(frame)
end

local function EnsureProfitLedgerFilterSelection(frame, options)
    if frame.activeSourceFilters == nil then
        SetProfitLedgerFiltersFromOptions(frame, options, true)
    end

    local available = {}
    for _, option in ipairs(options or {}) do
        available[option.key] = true
        if frame.activeSourceFilters[option.key] == nil then
            frame.activeSourceFilters[option.key] = true
        end
    end

    for key in pairs(frame.activeSourceFilters) do
        if not available[key] then
            frame.activeSourceFilters[key] = nil
        end
    end
end

local function EnsureProfitLedgerFilterControls(frame)
    if frame.filterToggle then
        return
    end

    frame.filterToggle = CreateProfitLedgerFilterButton(frame.filterBar, 82, UIText("BUTTON_FILTER"))
    frame.filterToggle.ownerFrame = frame
    frame.filterToggle:SetPoint("LEFT", frame.filterBar, "LEFT", 0, 0)
    frame.filterToggle:SetScript("OnClick", function(self)
        local menu = self.ownerFrame and self.ownerFrame.filterMenu
        if not menu then
            return
        end
        if menu:IsShown() then
            menu:Hide()
        else
            menu:ClearAllPoints()
            menu:SetPoint("TOPRIGHT", self.ownerFrame, "TOPLEFT", -8, -62)
            menu:Show()
        end
        StyleProfitLedgerFilterButton(self, menu:IsShown())
    end)

    frame.filterMenu = CreateFrame("Frame", nil, frame, "BackdropTemplate")
    frame.filterMenu:SetSize(220, 140)
    frame.filterMenu:SetFrameStrata("DIALOG")
    frame.filterMenu:SetFrameLevel(frame:GetFrameLevel() + 10)
    frame.filterMenu:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        edgeSize = 14,
        insets = { left = 4, right = 4, top = 4, bottom = 4 }
    })
    frame.filterMenu:Hide()
    frame.filterMenu.ownerFrame = frame
    frame.filterMenu:SetScript("OnHide", function(self)
        if self.ownerFrame and self.ownerFrame.filterToggle then
            StyleProfitLedgerFilterButton(self.ownerFrame.filterToggle, false)
        end
    end)

    frame.filterMenu.title = frame.filterMenu:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    frame.filterMenu.title:SetPoint("TOPLEFT", 12, -12)
    frame.filterMenu.title:SetText(UIText("BUTTON_FILTER"))

    frame.filterMenu.close = CreateProfitLedgerFilterButton(frame.filterMenu, 54, UIText("BUTTON_CLOSE"))
    frame.filterMenu.close:SetPoint("TOPRIGHT", -8, -8)
    frame.filterMenu.close:SetScript("OnClick", function(self)
        self:GetParent():Hide()
    end)

    frame.filterMenu.allBtn = CreateProfitLedgerFilterButton(frame.filterMenu, 64, UIText("BUTTON_ALL"))
    frame.filterMenu.allBtn:SetPoint("TOPLEFT", 12, -32)
    frame.filterMenu.allBtn:SetScript("OnClick", function(self)
        local owner = self:GetParent() and self:GetParent().ownerFrame
        if not owner then
            return
        end
        SetProfitLedgerFiltersFromOptions(owner, owner.currentFilterOptions, true)
        RefreshProfitLedgerFilterMenu(owner, owner.currentFilterOptions)
        if owner.currentLedgerSeries then
            RenderProfitLedger(owner.currentLedgerSeries)
        end
    end)

    frame.filterMenu.noneBtn = CreateProfitLedgerFilterButton(frame.filterMenu, 64, UIText("BUTTON_NONE"))
    frame.filterMenu.noneBtn:SetPoint("LEFT", frame.filterMenu.allBtn, "RIGHT", 6, 0)
    frame.filterMenu.noneBtn:SetScript("OnClick", function(self)
        local owner = self:GetParent() and self:GetParent().ownerFrame
        if not owner then
            return
        end
        SetProfitLedgerFiltersFromOptions(owner, owner.currentFilterOptions, false)
        RefreshProfitLedgerFilterMenu(owner, owner.currentFilterOptions)
        if owner.currentLedgerSeries then
            RenderProfitLedger(owner.currentLedgerSeries)
        end
    end)
end

local function BuildWeeklyProfitLedgerSeries(charKey)
    local summary = GetSummaryForPeriod("week", {
        charKey = charKey,
        includeIgnored = true,
        region = nil,
    })
    local transactions = GetTransactionsForPeriod("week", {
        charKey = charKey,
        includeIgnored = true,
        region = nil,
    })
    local charData = GetCharacterRecord(charKey)

    return {
        title = UIText("LABEL_WEEKLY_PROFIT"),
        subtitle = UIText("TEXT_PROFIT_WEEKLY_LEDGER_SUBTITLE"),
        emptyText = UIText("TEXT_PROFIT_LEDGER_EMPTY_WEEKLY"),
        transactions = transactions,
        earned = summary.income or 0,
        net = summary.net or 0,
        spent = summary.expense or 0,
        showCharacter = true,
        charName = GetCharacterDisplayName(charKey),
        class = charData and charData.class or nil,
        wide = true,
    }
end

local function BuildMonthlyProfitLedgerSeries(charKey)
    local summary = GetSummaryForPeriod("month", {
        charKey = charKey,
        includeIgnored = true,
        region = nil,
    })
    local transactions = GetTransactionsForPeriod("month", {
        charKey = charKey,
        includeIgnored = true,
        region = nil,
    })
    local charData = GetCharacterRecord(charKey)

    return {
        title = UIText("LABEL_MONTHLY_PROFIT"),
        subtitle = UIText("TEXT_PROFIT_MONTHLY_LEDGER_SUBTITLE"),
        emptyText = UIText("TEXT_PROFIT_LEDGER_EMPTY_MONTHLY"),
        transactions = transactions,
        earned = summary.income or 0,
        net = summary.net or 0,
        spent = summary.expense or 0,
        showCharacter = true,
        charName = GetCharacterDisplayName(charKey),
        class = charData and charData.class or nil,
        wide = true,
    }
end

local function BuildWarbandProfitLedgerSeries()
    local summary = GetSummaryForPeriod("week")
    local sourceTransactions = GetTransactionsForPeriod("week")
    local transactions = {}
    for _, tx in ipairs(sourceTransactions) do
        local copy = {}
        for key, value in pairs(tx) do
            copy[key] = value
        end
        local charData = GetCharacterRecord(copy.charKey)
        copy._sourceTx = tx
        copy.charName = GetCharacterDisplayName(copy.charKey)
        copy.class = charData and charData.class or nil
        transactions[#transactions + 1] = copy
    end

    return {
        title = UIText("LABEL_WARBAND_PROFIT"),
        subtitle = UIText("TEXT_PROFIT_WARBAND_LEDGER_WEEKLY_SUBTITLE"),
        emptyText = UIText("TEXT_PROFIT_LEDGER_EMPTY_WARBAND"),
        transactions = transactions,
        earned = summary.income or 0,
        net = summary.net or 0,
        spent = summary.expense or 0,
        showCharacter = true,
        isWarband = true,
        wide = true,
    }
end

local function EnsureProfitBreakdownCard(parent, index)
    parent.breakdownCards = parent.breakdownCards or {}
    if parent.breakdownCards[index] then
        return parent.breakdownCards[index]
    end

    local card = CreateProfitPanel(parent, 318, 414)
    if index == 1 then
        card:SetPoint("TOPLEFT", 56, 0)
    else
        card:SetPoint("TOPRIGHT", -56, 0)
    end

    card.title = card:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    card.title:SetPoint("TOPLEFT", 16, -14)
    card.title:SetWidth(280)
    card.title:SetJustifyH("LEFT")

    card.subtitle = card:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    card.subtitle:SetPoint("TOPLEFT", card.title, "BOTTOMLEFT", 0, -4)
    card.subtitle:SetWidth(280)
    card.subtitle:SetJustifyH("LEFT")
    card.subtitle:SetJustifyV("TOP")

    card.circle = CreateFrame("Frame", nil, card)
    card.circle:SetSize(184, 184)
    card.circle:SetPoint("TOP", 0, -54)

    card.ringSegments = {}
    local ringCount = 20
    local radius = 74
    for i = 1, ringCount do
        local segment = CreateFrame("Frame", nil, card.circle)
        segment:SetSize(10, 10)
        segment:EnableMouse(true)
        if segment.SetMouseMotionEnabled then
            segment:SetMouseMotionEnabled(true)
        end
        segment.texture = segment:CreateTexture(nil, "ARTWORK")
        segment.texture:SetAllPoints()
        segment.mask = segment:CreateMaskTexture()
        segment.mask:SetAllPoints(segment.texture)
        segment.mask:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
        segment.texture:AddMaskTexture(segment.mask)
        local angle = (((i - 1) / ringCount) * (math.pi * 2)) - (math.pi / 2)
        segment:SetPoint("CENTER", card.circle, "CENTER", math.cos(angle) * radius, math.sin(angle) * radius)
        segment.tooltipTitle = nil
        segment.tooltipAmount = nil
        segment.tooltipShare = nil
        segment:SetScript("OnEnter", function(self)
            if not self.tooltipTitle then
                return
            end
            GameTooltip:SetOwner(self, "ANCHOR_TOP")
            GameTooltip:SetText(self.tooltipTitle, 1, 0.82, 0)
            if self.tooltipAmount then
                GameTooltip:AddLine(self.tooltipAmount, 1, 1, 1)
            end
            if self.tooltipShare then
                GameTooltip:AddLine(self.tooltipShare, 0.82, 0.82, 0.82)
            end
            GameTooltip:Show()
        end)
        segment:SetScript("OnLeave", function()
            GameTooltip:Hide()
        end)
        card.ringSegments[i] = segment
    end

    card.percent = card.circle:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    card.percent:SetPoint("CENTER", card.circle, "CENTER", 0, 16)

    card.centerLabel = card.circle:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    card.centerLabel:SetPoint("TOP", card.percent, "BOTTOM", 0, -5)
    card.centerLabel:SetWidth(176)
    card.centerLabel:SetJustifyH("CENTER")

    card.centerAmount = card.circle:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    card.centerAmount:SetPoint("TOP", card.centerLabel, "BOTTOM", 0, -4)
    card.centerAmount:SetWidth(176)
    card.centerAmount:SetJustifyH("CENTER")

    card.sourcesBox = CreateProfitPanel(card, 282, 142)
    card.sourcesBox:SetPoint("TOPLEFT", 18, -252)

    card.legendTitle = card.sourcesBox:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    card.legendTitle:SetPoint("TOPLEFT", 12, -10)
    card.legendTitle:SetWidth(252)
    card.legendTitle:SetJustifyH("LEFT")

    card.rows = {}

    C_Timer.After(0, function()
        if lv.RegisterThemedElement then
            lv.RegisterThemedElement(card, ApplyProfitPanelTheme)
            lv.RegisterThemedElement(card.sourcesBox, ApplyProfitPanelTheme)
            lv.RegisterThemedElement(card.title, function(label, theme)
                label:SetTextColor(unpack(theme.textPrimary))
            end)
            lv.RegisterThemedElement(card.subtitle, function(label, theme)
                label:SetTextColor(unpack(theme.textMuted or theme.textSecondary or theme.textPrimary))
            end)
            lv.RegisterThemedElement(card.percent, function(label, theme)
                label:SetTextColor(unpack(theme.textPrimary))
            end)
            lv.RegisterThemedElement(card.centerLabel, function(label, theme)
                label:SetTextColor(unpack(theme.textSecondary or theme.textPrimary))
            end)
            lv.RegisterThemedElement(card.centerAmount, function(label, theme)
                label:SetTextColor(unpack(theme.textSecondary or theme.textPrimary))
            end)
            lv.RegisterThemedElement(card.legendTitle, function(label, theme)
                label:SetTextColor(unpack(theme.textMuted or theme.textSecondary or theme.textPrimary))
            end)
            for _, row in ipairs(card.rows) do
                lv.RegisterThemedElement(row.label, function(label, theme)
                    label:SetTextColor(unpack(theme.textSecondary or theme.textPrimary))
                end)
                lv.RegisterThemedElement(row.share, function(label, theme)
                    label:SetTextColor(unpack(theme.textMuted or theme.textSecondary or theme.textPrimary))
                end)
            end
        end
        local t = lv.GetTheme and lv.GetTheme()
        if t then
            ApplyProfitPanelTheme(card, t)
            ApplyProfitPanelTheme(card.sourcesBox, t)
            card.title:SetTextColor(unpack(t.textPrimary))
            card.subtitle:SetTextColor(unpack(t.textMuted or t.textSecondary or t.textPrimary))
            card.percent:SetTextColor(unpack(t.textPrimary))
            card.centerLabel:SetTextColor(unpack(t.textSecondary or t.textPrimary))
            card.centerAmount:SetTextColor(unpack(t.textSecondary or t.textPrimary))
            card.legendTitle:SetTextColor(unpack(t.textMuted or t.textSecondary or t.textPrimary))
            for _, row in ipairs(card.rows) do
                row.label:SetTextColor(unpack(t.textSecondary or t.textPrimary))
                row.share:SetTextColor(unpack(t.textMuted or t.textSecondary or t.textPrimary))
            end
        end
    end)

    parent.breakdownCards[index] = card
    return card
end

local ResizeProfitBreakdownCard

ResizeProfitBreakdownCard = function(card, rowCount)
    rowCount = math.max(5, tonumber(rowCount) or 0)
    local extraRows = math.max(0, rowCount - 5)
    local extraHeight = extraRows * 22

    card:SetSize(318, 414 + extraHeight)
    card.sourcesBox:SetSize(282, 142 + extraHeight)
end

local function BuildProfitExportState(frame)
    if not frame or not frame.currentProfitMode then
        return nil
    end

    local mode = frame.currentProfitMode
    if mode ~= "weekly" and mode ~= "monthly" and mode ~= "warband" then
        return nil
    end

    local period = (mode == "monthly") and "month" or "week"
    local opts = {}
    if mode ~= "warband" and frame.currentCharKey then
        opts.charKey = frame.currentCharKey
    end

    local title
    if mode == "warband" then
        title = UIText("BUTTON_WARBAND_PROFIT_EXPORT")
    elseif mode == "monthly" then
        title = UIText("BUTTON_MONTHLY_PROFIT_EXPORT")
    else
        title = UIText("BUTTON_WEEKLY_PROFIT_EXPORT")
    end

    return {
        period = period,
        opts = opts,
        title = title,
    }
end

local function EnsureProfitExportWindow()
    if lv.ProfitExportWindow then
        return lv.ProfitExportWindow
    end

    local frame = CreateFrame("Frame", "LiteVaultProfitExportWindow", LVWindow, "BackdropTemplate")
    frame:SetSize(760, 500)
    frame:SetPoint("CENTER")
    frame:SetFrameStrata("DIALOG")
    frame:SetFrameLevel(LVWindow:GetFrameLevel() + 40)
    frame:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        edgeSize = 16,
        insets = { left = 4, right = 4, top = 4, bottom = 4 }
    })
    lv.EnsureBorderStyle(frame, "panel")
    frame:Hide()

    frame.title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    frame.title:SetPoint("TOPLEFT", 18, -16)
    frame.subtitle = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    frame.subtitle:SetPoint("TOPLEFT", frame.title, "BOTTOMLEFT", 0, -6)
    frame.subtitle:SetText(UIText("TEXT_PROFIT_EXPORT_SUBTITLE"))

    frame.close = CreateProfitHeaderButton(frame, 62, L["BUTTON_CLOSE"])
    frame.close:SetPoint("TOPRIGHT", -12, -12)
    frame.close:SetScript("OnClick", function() frame:Hide() end)

    frame.copyHint = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    frame.copyHint:SetPoint("TOPLEFT", 18, -54)
    frame.copyHint:SetPoint("TOPRIGHT", -18, -54)
    frame.copyHint:SetJustifyH("LEFT")
    frame.copyHint:SetText(UIText("TEXT_PROFIT_EXPORT_HINT"))

    frame.editPanel = CreateProfitPanel(frame, 724, 388)
    frame.editPanel:SetPoint("TOPLEFT", 18, -76)
    frame.editPanel:SetPoint("BOTTOMRIGHT", -18, 52)

    frame.scroll = CreateFrame("ScrollFrame", nil, frame.editPanel, "UIPanelScrollFrameTemplate")
    frame.scroll:SetPoint("TOPLEFT", 8, -8)
    frame.scroll:SetPoint("BOTTOMRIGHT", -30, 8)

    frame.editBox = CreateFrame("EditBox", nil, frame.scroll)
    frame.editBox:SetMultiLine(true)
    frame.editBox:SetFontObject(ChatFontNormal)
    frame.editBox:SetAutoFocus(false)
    frame.editBox:SetWidth(668)
    frame.editBox:SetHeight(360)
    frame.editBox:SetScript("OnEscapePressed", function() frame:Hide() end)
    frame.editBox:SetScript("OnEditFocusGained", function(self)
        self:HighlightText()
    end)
    frame.editBox:SetScript("OnTextChanged", function(self)
        local lineHeight = select(2, self:GetFont()) or 14
        local numLines = self:GetNumLines() or 1
        self:SetHeight(math.max(360, (numLines * lineHeight) + 24))
    end)
    frame.scroll:SetScrollChild(frame.editBox)

    frame.selectAll = CreateProfitHeaderButton(frame, 92, UIText("BUTTON_SELECT_ALL"))
    frame.selectAll:SetPoint("BOTTOMRIGHT", -82, 14)
    frame.selectAll:SetScript("OnClick", function()
        frame.editBox:SetFocus()
        frame.editBox:HighlightText()
    end)

    C_Timer.After(0, function()
        if lv.RegisterThemedElement then
            lv.RegisterThemedElement(frame, function(f, theme)
                f:SetBackdropColor(unpack(theme.background))
                lv.ApplyBorderStyle(f, "panel", theme)
            end)
            lv.RegisterThemedElement(frame.editPanel, ApplyProfitPanelTheme)
            lv.RegisterThemedElement(frame.close, function(btn, theme)
                btn:SetBackdropColor(unpack(theme.buttonBg))
                btn:SetBackdropBorderColor(unpack(theme.borderPrimary))
                btn.Text:SetTextColor(unpack(theme.textSecondary))
            end)
            lv.RegisterThemedElement(frame.selectAll, function(btn, theme)
                btn:SetBackdropColor(unpack(theme.buttonBgAlt or theme.buttonBg))
                btn:SetBackdropBorderColor(unpack(theme.borderPrimary))
                btn.Text:SetTextColor(unpack(theme.textSecondary or theme.textPrimary))
            end)
            lv.RegisterThemedElement(frame.title, function(label, theme)
                label:SetTextColor(unpack(theme.textPrimary))
            end)
            lv.RegisterThemedElement(frame.subtitle, function(label, theme)
                label:SetTextColor(unpack(theme.textMuted or theme.textSecondary or theme.textPrimary))
            end)
            lv.RegisterThemedElement(frame.copyHint, function(label, theme)
                label:SetTextColor(unpack(theme.textMuted or theme.textSecondary or theme.textPrimary))
            end)
        end
        local t = lv.GetTheme and lv.GetTheme()
        if t then
            frame:SetBackdropColor(unpack(t.background))
            lv.ApplyBorderStyle(frame, "panel", t)
            ApplyProfitPanelTheme(frame.editPanel, t)
            frame.close:SetBackdropColor(unpack(t.buttonBg))
            frame.close:SetBackdropBorderColor(unpack(t.borderPrimary))
            frame.close.Text:SetTextColor(unpack(t.textSecondary))
            frame.selectAll:SetBackdropColor(unpack(t.buttonBgAlt or t.buttonBg))
            frame.selectAll:SetBackdropBorderColor(unpack(t.borderPrimary))
            frame.selectAll.Text:SetTextColor(unpack(t.textSecondary or t.textPrimary))
            frame.title:SetTextColor(unpack(t.textPrimary))
            frame.subtitle:SetTextColor(unpack(t.textMuted or t.textSecondary or t.textPrimary))
            frame.copyHint:SetTextColor(unpack(t.textMuted or t.textSecondary or t.textPrimary))
        end
    end)

    lv.ProfitExportWindow = frame
    return frame
end

local function ShowProfitExportWindow(exportState)
    if not exportState or not lv.ExportProfitCSV then
        return
    end

    local frame = EnsureProfitExportWindow()
    local csv = lv.ExportProfitCSV(exportState.period, exportState.opts or {}) or ""
    frame.title:SetText(exportState.title or UIText("BUTTON_EXPORT_CSV"))
    frame.editBox:SetText(csv)
    frame.editBox:SetCursorPosition(0)
    frame.scroll:SetVerticalScroll(0)
    frame:Show()
    frame.editBox:SetFocus()
    frame.editBox:HighlightText()
end

local function UpdateProfitExportButton(frame)
    if not frame or not frame.exportButton then
        return
    end

    local exportState = nil
    if frame.currentProfitView == "ledger" or frame.currentProfitView == "breakdown" then
        exportState = BuildProfitExportState(frame)
    end

    frame.exportState = exportState
    if exportState then
        frame.exportButton:Show()
    else
        frame.exportButton:Hide()
    end
end

local function EnsureProfitGoalEditorWindow()
    if lv.ProfitGoalEditorWindow then
        return lv.ProfitGoalEditorWindow
    end

    local frame = CreateFrame("Frame", "LiteVaultProfitGoalEditorWindow", LVWindow, "BackdropTemplate")
    frame:SetSize(360, 180)
    frame:SetPoint("CENTER")
    frame:SetFrameStrata("DIALOG")
    frame:SetFrameLevel(LVWindow:GetFrameLevel() + 45)
    frame:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        edgeSize = 16,
        insets = { left = 4, right = 4, top = 4, bottom = 4 }
    })
    lv.EnsureBorderStyle(frame, "panelCompact")
    frame:Hide()

    frame.title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    frame.title:SetPoint("TOPLEFT", 18, -16)
    frame.subtitle = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    frame.subtitle:SetPoint("TOPLEFT", frame.title, "BOTTOMLEFT", 0, -6)
    frame.subtitle:SetWidth(320)
    frame.subtitle:SetJustifyH("LEFT")
    frame.subtitle:SetText(UIText("TEXT_PROFIT_GOAL_EDITOR_HINT"))

    frame.inputLabel = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    frame.inputLabel:SetPoint("TOPLEFT", frame.subtitle, "BOTTOMLEFT", 0, -16)
    frame.inputLabel:SetText(UIText("LABEL_GOAL_AMOUNT"))

    frame.input = CreateFrame("EditBox", nil, frame, "InputBoxTemplate")
    frame.input:SetSize(200, 24)
    frame.input:SetPoint("TOPLEFT", frame.inputLabel, "BOTTOMLEFT", 0, -8)
    frame.input:SetAutoFocus(false)
    frame.input:SetScript("OnEscapePressed", function() frame:Hide() end)

    frame.errorText = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    frame.errorText:SetPoint("TOPLEFT", frame.input, "BOTTOMLEFT", 0, -8)
    frame.errorText:SetWidth(300)
    frame.errorText:SetJustifyH("LEFT")
    frame.errorText:SetText("")

    frame.save = CreateProfitHeaderButton(frame, 72, UIText("BUTTON_SAVE"))
    frame.save:SetPoint("BOTTOMRIGHT", -94, 16)
    frame.cancel = CreateProfitHeaderButton(frame, 72, UIText("BUTTON_CANCEL"))
    frame.cancel:SetPoint("RIGHT", frame.save, "LEFT", -8, 0)
    frame.cancel:SetScript("OnClick", function() frame:Hide() end)

    frame.save:SetScript("OnClick", function()
        local amountCopper = ParseProfitGoalGoldInput(frame.input:GetText() or "")
        if amountCopper == nil then
            frame.errorText:SetText("|cffff6666" .. UIText("MSG_PROFIT_GOAL_INVALID") .. "|r")
            return
        end

        if lv.SetProfitGoal then
            lv.SetProfitGoal(frame.goalPeriod, amountCopper)
        end
        frame.errorText:SetText("")
        frame:Hide()
        if lv.UpdateTrackingDisplays then
            lv.UpdateTrackingDisplays()
        end
    end)

    frame.input:SetScript("OnEnterPressed", function()
        frame.save:Click()
    end)

    C_Timer.After(0, function()
        if lv.RegisterThemedElement then
            lv.RegisterThemedElement(frame, function(f, theme)
                f:SetBackdropColor(unpack(theme.background))
                lv.ApplyBorderStyle(f, "panel", theme)
            end)
            lv.RegisterThemedElement(frame.save, function(btn, theme)
                btn:SetBackdropColor(unpack(theme.buttonBg))
                btn:SetBackdropBorderColor(unpack(theme.borderPrimary))
                btn.Text:SetTextColor(unpack(theme.textSecondary))
            end)
            lv.RegisterThemedElement(frame.cancel, function(btn, theme)
                btn:SetBackdropColor(unpack(theme.buttonBgAlt or theme.buttonBg))
                btn:SetBackdropBorderColor(unpack(theme.borderPrimary))
                btn.Text:SetTextColor(unpack(theme.textSecondary or theme.textPrimary))
            end)
            lv.RegisterThemedElement(frame.title, function(label, theme)
                label:SetTextColor(unpack(theme.textPrimary))
            end)
            lv.RegisterThemedElement(frame.subtitle, function(label, theme)
                label:SetTextColor(unpack(theme.textMuted or theme.textSecondary or theme.textPrimary))
            end)
            lv.RegisterThemedElement(frame.inputLabel, function(label, theme)
                label:SetTextColor(unpack(theme.textSecondary or theme.textPrimary))
            end)
        end
        local t = lv.GetTheme and lv.GetTheme()
        if t then
            frame:SetBackdropColor(unpack(t.background))
            lv.ApplyBorderStyle(frame, "panel", t)
            frame.save:SetBackdropColor(unpack(t.buttonBg))
            frame.save:SetBackdropBorderColor(unpack(t.borderPrimary))
            frame.save.Text:SetTextColor(unpack(t.textSecondary))
            frame.cancel:SetBackdropColor(unpack(t.buttonBgAlt or t.buttonBg))
            frame.cancel:SetBackdropBorderColor(unpack(t.borderPrimary))
            frame.cancel.Text:SetTextColor(unpack(t.textSecondary or t.textPrimary))
            frame.title:SetTextColor(unpack(t.textPrimary))
            frame.subtitle:SetTextColor(unpack(t.textMuted or t.textSecondary or t.textPrimary))
            frame.inputLabel:SetTextColor(unpack(t.textSecondary or t.textPrimary))
        end
    end)

    lv.ProfitGoalEditorWindow = frame
    return frame
end

local function ShowProfitGoalEditor(period)
    local frame = EnsureProfitGoalEditorWindow()
    local goalEntry = lv.GetProfitGoal and lv.GetProfitGoal(period) or nil
    frame.goalPeriod = period
    frame.title:SetText((period == "month") and UIText("BUTTON_EDIT_MONTHLY_GOAL") or UIText("BUTTON_EDIT_WEEKLY_GOAL"))
    frame.input:SetText(goalEntry and FormatProfitGoalInputGold(goalEntry.amount) or "")
    frame.input:HighlightText()
    frame.errorText:SetText("")
    frame:Show()
    frame.input:SetFocus()
end

local function EnsureProfitGraphWindow()
    if lv.ProfitGraphWindow then
        return lv.ProfitGraphWindow
    end

    local frame = CreateFrame("Frame", "LiteVaultProfitGraphWindow", LVWindow, "BackdropTemplate")
    frame:SetSize(560, 360)
    frame:SetPoint("CENTER")
    frame:SetFrameStrata("DIALOG")
    frame:SetFrameLevel(LVWindow:GetFrameLevel() + 30)
    frame:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        edgeSize = 16,
        insets = { left = 4, right = 4, top = 4, bottom = 4 }
    })
    lv.EnsureBorderStyle(frame, "panelMedium")
    frame:Hide()

    frame.title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    frame.title:SetPoint("TOPLEFT", 18, -16)
    frame.subtitle = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    frame.subtitle:SetPoint("TOPLEFT", frame.title, "BOTTOMLEFT", 0, -6)

    frame.close = CreateFrame("Button", nil, frame, "BackdropTemplate")
    frame.close:SetSize(62, 22)
    frame.close:SetPoint("TOPRIGHT", -12, -12)
    frame.close:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        edgeSize = 12,
        insets = { left = 3, right = 3, top = 3, bottom = 3 }
    })
    frame.close.Text = frame.close:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    frame.close.Text:SetPoint("CENTER")
    frame.close.Text:SetText(L["BUTTON_CLOSE"])
    frame.close:SetScript("OnClick", function() frame:Hide() end)

    frame.exportButton = CreateProfitHeaderButton(frame, 88, UIText("BUTTON_EXPORT_CSV"))
    frame.exportButton:SetPoint("RIGHT", frame.close, "LEFT", -8, 0)
    frame.exportButton:Hide()
    frame.exportButton:SetScript("OnClick", function(self)
        ShowProfitExportWindow(self:GetParent().exportState)
    end)

    frame.graphPanel = CreateProfitPanel(frame, 524, 250)
    frame.graphPanel:SetPoint("TOPLEFT", 18, -62)
    frame.graphPanel:SetPoint("BOTTOMRIGHT", -18, 50)

    frame.emptyText = frame.graphPanel:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    frame.emptyText:SetPoint("CENTER")
    frame.emptyText:SetWidth(430)
    frame.emptyText:SetJustifyH("CENTER")
    frame.emptyText:SetJustifyV("MIDDLE")
    frame.emptyText:Hide()

    frame.graphArea = CreateFrame("Frame", nil, frame.graphPanel)
    frame.graphArea:SetPoint("TOPLEFT", 12, -12)
    frame.graphArea:SetPoint("BOTTOMRIGHT", -12, 28)

    frame.detailHeader = CreateFrame("Frame", nil, frame.graphPanel)
    frame.detailHeader:SetPoint("TOPLEFT", 10, -36)
    frame.detailHeader:SetPoint("TOPRIGHT", -10, -36)
    frame.detailHeader:SetHeight(18)
    frame.detailHeader:Hide()

    frame.filterBar = CreateFrame("Frame", nil, frame.graphPanel)
    frame.filterBar:SetPoint("TOPLEFT", 8, -8)
    frame.filterBar:SetPoint("TOPRIGHT", -8, -8)
    frame.filterBar:SetHeight(24)
    frame.filterBar:Hide()
    EnsureProfitLedgerFilterControls(frame)

    frame.modeToggle = CreateProfitLedgerFilterButton(frame.filterBar, 96, UIText("BUTTON_BREAKDOWN"))
    frame.modeToggle:SetPoint("RIGHT", frame.filterBar, "RIGHT", 0, 0)
    frame.modeToggle:Hide()

    frame.detailHeader.source = frame.detailHeader:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    frame.detailHeader.source:SetPoint("LEFT", 10, 0)
    frame.detailHeader.source:SetWidth(80)
    frame.detailHeader.source:SetJustifyH("LEFT")

    frame.detailHeader.detail = frame.detailHeader:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    frame.detailHeader.detail:SetPoint("LEFT", 102, 0)
    frame.detailHeader.detail:SetJustifyH("LEFT")

    frame.detailHeader.amount = frame.detailHeader:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    frame.detailHeader.amount:SetPoint("RIGHT", -10, 0)
    frame.detailHeader.amount:SetWidth(172)
    frame.detailHeader.amount:SetJustifyH("RIGHT")

    frame.detailHeader.meta = frame.detailHeader:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    frame.detailHeader.meta:SetPoint("RIGHT", frame.detailHeader.amount, "LEFT", -10, 0)
    frame.detailHeader.meta:SetWidth(150)
    frame.detailHeader.meta:SetJustifyH("LEFT")

    frame.detailHeader.detail:SetPoint("RIGHT", frame.detailHeader.meta, "LEFT", -10, 0)

    frame.detailHeader.divider = frame.detailHeader:CreateTexture(nil, "ARTWORK")
    frame.detailHeader.divider:SetPoint("BOTTOMLEFT", 0, -3)
    frame.detailHeader.divider:SetPoint("BOTTOMRIGHT", 0, -3)
    frame.detailHeader.divider:SetHeight(1)

    frame.detailScroll = CreateFrame("ScrollFrame", nil, frame.graphPanel)
    frame.detailScroll:SetPoint("TOPLEFT", 8, -58)
    frame.detailScroll:SetPoint("BOTTOMRIGHT", -8, 8)
    frame.detailScroll:Hide()
    frame.detailScroll:EnableMouseWheel(true)
    frame.detailScroll:SetScript("OnMouseWheel", function(self, delta)
        local current = self:GetVerticalScroll()
        local maxScroll = self:GetVerticalScrollRange()
        local step = 44
        local newScroll = current - (delta * step)
        self:SetVerticalScroll(math.max(0, math.min(newScroll, maxScroll)))
    end)

    frame.detailContent = CreateFrame("Frame", nil, frame.detailScroll)
    frame.detailContent:SetSize(500, 1)
    frame.detailScroll:SetScrollChild(frame.detailContent)

    frame.breakdownPanel = CreateFrame("Frame", nil, frame.graphPanel)
    frame.breakdownPanel:SetPoint("TOPLEFT", 8, -40)
    frame.breakdownPanel:SetPoint("BOTTOMRIGHT", -8, -8)
    frame.breakdownPanel:Hide()

    frame.breakdownCards = {}
    EnsureProfitBreakdownCard(frame.breakdownPanel, 1)
    EnsureProfitBreakdownCard(frame.breakdownPanel, 2)

    frame.baseline = frame.graphArea:CreateTexture(nil, "BORDER")
    frame.baseline:SetColorTexture(0.55, 0.58, 0.62, 0.8)

    frame.summaryBox = CreateProfitPanel(frame, 800, 34)
    frame.summaryBox:SetPoint("BOTTOMLEFT", 18, 12)
    frame.summaryBox:SetPoint("BOTTOMRIGHT", -18, 12)

    frame.summary = frame.summaryBox:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    frame.summary:SetPoint("LEFT", frame.summaryBox, "LEFT", 14, 1)
    frame.summary:SetPoint("RIGHT", frame.summaryBox, "RIGHT", -12, 0)
    frame.summary:SetPoint("CENTER", frame.summaryBox, "CENTER", 0, 1)
    frame.summary:SetJustifyH("LEFT")

    frame.points = {}
    for i = 1, 31 do
        local point = CreateFrame("Frame", nil, frame.graphArea)
        point:SetSize(10, 10)
        point:Hide()
        point.texture = point:CreateTexture(nil, "ARTWORK")
        point.texture:SetAllPoints()
        point.label = frame.graphArea:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        point.label:SetJustifyH("CENTER")
        point.value = 0
        point.tooltipLabel = ""
        point:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_TOP")
            GameTooltip:SetText(self.tooltipLabel or "", 1, 0.82, 0)
            GameTooltip:AddLine(FormatProfitGraphAmount(self.value or 0), 1, 1, 1)
            GameTooltip:Show()
        end)
        point:SetScript("OnLeave", function()
            GameTooltip:Hide()
        end)
        frame.points[i] = point
    end

    frame.segments = {}
    for i = 1, 30 do
        local segment = frame.graphArea:CreateTexture(nil, "ARTWORK")
        segment:Hide()
        segment:SetTexture("Interface\\Buttons\\WHITE8X8")
        frame.segments[i] = segment
    end

    frame.ledgerRows = {}

    C_Timer.After(0, function()
        if lv.RegisterThemedElement then
            lv.RegisterThemedElement(frame.filterMenu, function()
                ApplyProfitLedgerFilterMenuTheme(frame, lv.GetTheme and lv.GetTheme() or nil)
            end)
            lv.RegisterThemedElement(frame.filterToggle, function()
                ApplyProfitLedgerFilterMenuTheme(frame, lv.GetTheme and lv.GetTheme() or nil)
            end)
            lv.RegisterThemedElement(frame, function(f, theme)
                f:SetBackdropColor(unpack(theme.background))
                lv.ApplyBorderStyle(f, "panel", theme)
            end)
            lv.RegisterThemedElement(frame.graphPanel, ApplyProfitPanelTheme)
            lv.RegisterThemedElement(frame.summaryBox, ApplyProfitSummaryBoxTheme)
            lv.RegisterThemedElement(frame.close, function(btn, theme)
                btn:SetBackdropColor(unpack(theme.buttonBg))
                btn:SetBackdropBorderColor(unpack(theme.borderPrimary))
                btn.Text:SetTextColor(unpack(theme.textSecondary))
            end)
            lv.RegisterThemedElement(frame.exportButton, function(btn, theme)
                btn:SetBackdropColor(unpack(theme.buttonBgAlt or theme.buttonBg))
                btn:SetBackdropBorderColor(unpack(theme.borderPrimary))
                btn.Text:SetTextColor(unpack(theme.textSecondary or theme.textPrimary))
            end)
            lv.RegisterThemedElement(frame.modeToggle, function(btn, theme)
                btn:SetBackdropColor(unpack(theme.buttonBgAlt or theme.buttonBg))
                btn:SetBackdropBorderColor(unpack(theme.borderPrimary))
                btn.Text:SetTextColor(unpack(theme.textSecondary or theme.textPrimary))
            end)
            lv.RegisterThemedElement(frame.title, function(label, theme)
                label:SetTextColor(unpack(theme.textPrimary))
            end)
            lv.RegisterThemedElement(frame.subtitle, function(label, theme)
                label:SetTextColor(unpack(theme.textMuted or theme.textSecondary or theme.textPrimary))
            end)
            lv.RegisterThemedElement(frame.summary, function(label, theme)
                label:SetTextColor(unpack(theme.textPrimary))
            end)
            lv.RegisterThemedElement(frame.emptyText, function(label, theme)
                label:SetTextColor(unpack(theme.textMuted or theme.textSecondary or theme.textPrimary))
            end)
            lv.RegisterThemedElement(frame.detailHeader.source, function(label, theme)
                label:SetTextColor(unpack(theme.textMuted or theme.textSecondary or theme.textPrimary))
            end)
            lv.RegisterThemedElement(frame.detailHeader.detail, function(label, theme)
                label:SetTextColor(unpack(theme.textMuted or theme.textSecondary or theme.textPrimary))
            end)
            lv.RegisterThemedElement(frame.detailHeader.meta, function(label, theme)
                label:SetTextColor(unpack(theme.textMuted or theme.textSecondary or theme.textPrimary))
            end)
            lv.RegisterThemedElement(frame.detailHeader.amount, function(label, theme)
                label:SetTextColor(unpack(theme.textMuted or theme.textSecondary or theme.textPrimary))
            end)
        end
        local t = lv.GetTheme and lv.GetTheme()
        if t then
            frame:SetBackdropColor(unpack(t.background))
            lv.ApplyBorderStyle(frame, "panel", t)
            ApplyProfitPanelTheme(frame.graphPanel, t)
            ApplyProfitSummaryBoxTheme(frame.summaryBox, t)
            frame.close:SetBackdropColor(unpack(t.buttonBg))
            frame.close:SetBackdropBorderColor(unpack(t.borderPrimary))
            frame.close.Text:SetTextColor(unpack(t.textSecondary))
            frame.exportButton:SetBackdropColor(unpack(t.buttonBgAlt or t.buttonBg))
            frame.exportButton:SetBackdropBorderColor(unpack(t.borderPrimary))
            frame.exportButton.Text:SetTextColor(unpack(t.textSecondary or t.textPrimary))
            frame.modeToggle:SetBackdropColor(unpack(t.buttonBgAlt or t.buttonBg))
            frame.modeToggle:SetBackdropBorderColor(unpack(t.borderPrimary))
            frame.modeToggle.Text:SetTextColor(unpack(t.textSecondary or t.textPrimary))
            frame.title:SetTextColor(unpack(t.textPrimary))
            frame.subtitle:SetTextColor(unpack(t.textMuted or t.textSecondary or t.textPrimary))
            frame.summary:SetTextColor(unpack(t.textPrimary))
            frame.emptyText:SetTextColor(unpack(t.textMuted or t.textSecondary or t.textPrimary))
            frame.detailHeader.source:SetTextColor(unpack(t.textMuted or t.textSecondary or t.textPrimary))
            frame.detailHeader.detail:SetTextColor(unpack(t.textMuted or t.textSecondary or t.textPrimary))
            frame.detailHeader.meta:SetTextColor(unpack(t.textMuted or t.textSecondary or t.textPrimary))
            frame.detailHeader.amount:SetTextColor(unpack(t.textMuted or t.textSecondary or t.textPrimary))
            frame.detailHeader.divider:SetColorTexture(unpack(t.borderSecondary or t.borderPrimary))
            ApplyProfitLedgerFilterMenuTheme(frame, t)
        end
    end)

    lv.ProfitGraphWindow = frame
    return frame
end

local function RenderProfitGraph(series)
    local frame = EnsureProfitGraphWindow()
    local points = (series and series.points) or {}
    local hasData = false
    local maxAbs = 0
    local total = 0
    local hasNegative = false
    local isMonthlyView = #points > 14

    if isMonthlyView then
        frame:SetSize(720, 400)
    else
        frame:SetSize(560, 360)
    end

    frame.title:SetText(series.title or UIText("BUTTON_PROFIT"))
    frame.subtitle:SetText(series.subtitle or "")
    frame.currentLedgerSeries = nil
    UpdateProfitExportButton(frame)

    for _, point in ipairs(points) do
        local value = point.value or 0
        total = total + value
        if value ~= 0 then
            hasData = true
        end
        if value < 0 then
            hasNegative = true
        end
        maxAbs = math.max(maxAbs, math.abs(value))
    end

    frame:Show()
    frame.graphArea:Show()
    frame.filterBar:Hide()
    frame.breakdownPanel:Hide()
    if frame.modeToggle then
        frame.modeToggle:Hide()
    end
    if frame.filterMenu then frame.filterMenu:Hide() end
    frame.detailScroll:Hide()
    frame.detailHeader:Hide()
    frame.emptyText:SetShown(not hasData)
    frame.emptyText:SetText(series.emptyText or UIText("MSG_NO_TRANSACTIONS"))

    local leftPad = 4
    local bottomPad = 18
    local topPad = 10
    local areaWidth = frame.graphArea:GetWidth() - (leftPad * 2)
    local areaHeight = frame.graphArea:GetHeight()
    local count = math.max(1, #points)
    local gap = (count > 14) and 2 or 4
    local barWidth = math.max(8, math.floor((areaWidth - ((count - 1) * gap)) / count))
    local usedWidth = (barWidth * count) + ((count - 1) * gap)
    local startX = leftPad + math.max(0, math.floor((areaWidth - usedWidth) / 2))
    local plotHeight = areaHeight - bottomPad - topPad
    local baselineY = hasNegative and (bottomPad + math.floor(plotHeight / 2)) or bottomPad
    local positiveHeight = hasNegative and math.max(16, math.floor(plotHeight / 2) - 8) or math.max(16, plotHeight - 8)
    local negativeHeight = hasNegative and math.max(16, math.floor(plotHeight / 2) - 8) or 0

    frame.baseline:ClearAllPoints()
    frame.baseline:SetPoint("BOTTOMLEFT", frame.graphArea, "BOTTOMLEFT", startX, baselineY)
    frame.baseline:SetSize(usedWidth, 1)
    frame.baseline:SetShown(hasData)

    local t = lv.GetTheme and lv.GetTheme()
    local labelColor = t and (t.textMuted or t.textSecondary or t.textPrimary) or { 0.8, 0.8, 0.8, 1 }

    local renderedPoints = {}
    for i, pointFrame in ipairs(frame.points) do
        local point = points[i]
        if point and hasData then
            local value = point.value or 0
            local xOffset = startX + ((i - 1) * (barWidth + gap))
            local xCenter = xOffset + math.floor(barWidth / 2)
            local scaledHeight = 0
            if maxAbs > 0 and value ~= 0 then
                local scaleHeight = (value >= 0) and positiveHeight or negativeHeight
                scaledHeight = math.floor((math.abs(value) / maxAbs) * scaleHeight)
            end
            local yCenter = baselineY + ((value >= 0) and scaledHeight or -scaledHeight)

            pointFrame:ClearAllPoints()
            pointFrame:SetPoint("CENTER", frame.graphArea, "BOTTOMLEFT", xCenter, yCenter)
            pointFrame.tooltipLabel = point.tooltipLabel or point.label or ""
            pointFrame.value = value
            pointFrame:Show()
            if value > 0 then
                pointFrame.texture:SetColorTexture(0.14, 0.82, 0.34, 1)
            elseif value < 0 then
                pointFrame.texture:SetColorTexture(0.86, 0.25, 0.25, 1)
            else
                pointFrame.texture:SetColorTexture(0.72, 0.74, 0.78, 1)
            end

            pointFrame.label:ClearAllPoints()
            pointFrame.label:SetPoint("TOP", frame.graphArea, "BOTTOMLEFT", xCenter, -2)
            pointFrame.label:SetText(point.label or "")
            pointFrame.label:SetTextColor(unpack(labelColor))
            pointFrame.label:Show()

            renderedPoints[i] = { x = xCenter, y = yCenter, value = value }
        else
            pointFrame:Hide()
            pointFrame.label:Hide()
            renderedPoints[i] = nil
        end
    end

    for i, segment in ipairs(frame.segments) do
        local a = renderedPoints[i]
        local b = renderedPoints[i + 1]
        if a and b and hasData then
            local dx = b.x - a.x
            local dy = b.y - a.y
            local length = math.sqrt((dx * dx) + (dy * dy))
            local angle = GetLineAngle(dx, dy)
            segment:ClearAllPoints()
            segment:SetPoint("CENTER", frame.graphArea, "BOTTOMLEFT", a.x + (dx / 2), a.y + (dy / 2))
            segment:SetSize(length, 3)
            segment:SetRotation(angle)
            if a.value >= 0 and b.value >= 0 then
                segment:SetColorTexture(0.14, 0.82, 0.34, 0.95)
            elseif a.value < 0 and b.value < 0 then
                segment:SetColorTexture(0.86, 0.25, 0.25, 0.95)
            else
                segment:SetColorTexture(0.82, 0.78, 0.36, 0.95)
            end
            segment:Show()
        else
            segment:Hide()
        end
    end

    frame.summary:SetText(string.format("%s %s", UIText("LABEL_NET"), FormatProfitGraphAmount(total)))
end

RenderWarbandProfitBreakdown = function(series)
    local frame = EnsureProfitGraphWindow()
    local breakdown = BuildWarbandSourceBreakdown(series and series.transactions or {})
    local incomeCard = EnsureProfitBreakdownCard(frame.breakdownPanel, 1)
    local expenseCard = EnsureProfitBreakdownCard(frame.breakdownPanel, 2)
    local rowCount = math.max(#(breakdown.incomeEntries or {}), #(breakdown.expenseEntries or {}), 5)
    local extraRows = math.max(0, rowCount - 5)
    local extraHeight = extraRows * 22

    ResizeProfitBreakdownCard(incomeCard, rowCount)
    ResizeProfitBreakdownCard(expenseCard, rowCount)
    frame:SetSize(892, 628 + extraHeight)
    frame.title:SetText(UIText("BUTTON_WARBAND_PROFIT_BREAKDOWN"))
    frame.subtitle:SetText(UIText("TEXT_PROFIT_WARBAND_BREAKDOWN_SUBTITLE"))
    frame:Show()
    frame.currentLedgerSeries = series
    UpdateProfitExportButton(frame)

    if frame.filterMenu then
        frame.filterMenu:Hide()
    end
    frame.graphArea:Hide()
    frame.baseline:Hide()
    frame.detailHeader:Hide()
    frame.detailScroll:Hide()
    frame.emptyText:Hide()
    frame.breakdownPanel:Show()
    frame.filterBar:Hide()
    if frame.filterToggle then
        frame.filterToggle:Hide()
    end
    if frame.modeToggle then
        frame.modeToggle:Hide()
    end

    incomeCard:Hide()
    expenseCard:Hide()
    frame.summary:Hide()
    lv.RenderModernProfitBreakdown(frame, breakdown, {
        {
            title = UIText("LABEL_GAINED"),
            subtitle = UIText("TEXT_PROFIT_WARBAND_BREAKDOWN_GAINS"),
            entries = breakdown.incomeEntries,
            total = breakdown.totalIncome,
            emptyLabel = UIText("MSG_PROFIT_NO_INCOME"),
        },
        {
            title = UIText("LABEL_SPENT"),
            subtitle = UIText("TEXT_PROFIT_WARBAND_BREAKDOWN_SPEND"),
            entries = breakdown.expenseEntries,
            total = breakdown.totalExpense,
            emptyLabel = UIText("MSG_PROFIT_NO_SPENDING"),
        },
    })
end

local function GetProfitLedgerRow(frame, index)
    if not frame.ledgerRows[index] then
        local sourceColumnLeft = 10
        local sourceColumnWidth = 80
        local detailColumnLeft = 102
        local columnGap = 10
        local amountColumnRight = -10
        local amountColumnWidth = 172

        local row = CreateFrame("Button", nil, frame.detailContent)
        row:SetHeight(46)
        row:SetPoint("LEFT", 0, 0)
        row:SetPoint("RIGHT", 0, 0)
        row:EnableMouse(true)
        if row.SetMouseMotionEnabled then
            row:SetMouseMotionEnabled(true)
        end

        row.bg = row:CreateTexture(nil, "BACKGROUND")
        row.bg:SetAllPoints()

        row.source = row:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        row.source:SetPoint("TOPLEFT", sourceColumnLeft, -8)
        row.source:SetWidth(sourceColumnWidth)
        row.source:SetJustifyH("LEFT")

        row.primary = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        row.primary:SetPoint("TOPLEFT", detailColumnLeft, -7)
        row.primary:SetJustifyH("LEFT")

        row.secondary = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        row.secondary:SetPoint("BOTTOMLEFT", detailColumnLeft, 8)
        row.secondary:SetJustifyH("LEFT")

        row.amount = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        row.amount:SetPoint("RIGHT", amountColumnRight, 0)
        row.amount:SetWidth(amountColumnWidth)
        row.amount:SetJustifyH("RIGHT")
        row.amount:SetWordWrap(false)
        if row.amount.SetNonSpaceWrap then
            row.amount:SetNonSpaceWrap(false)
        end

        row.primary:SetPoint("RIGHT", row.amount, "LEFT", -columnGap, 0)
        row.secondary:SetPoint("RIGHT", row.amount, "LEFT", -columnGap, 0)

        row:SetScript("OnEnter", function(self)
            if self.tooltipLink then
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                GameTooltip:SetHyperlink(self.tooltipLink)
                GameTooltip:Show()
            end
        end)
        row:SetScript("OnLeave", function(self)
            GameTooltip:Hide()
        end)

        frame.ledgerRows[index] = row
    end
    return frame.ledgerRows[index]
end

RenderProfitLedger = function(series)
    local frame = EnsureProfitGraphWindow()
    local transactions = (series and series.transactions) or {}
    local filterOptions = BuildProfitLedgerFilterOptions(transactions)

    frame:SetSize(720, 430)
    frame.title:SetText(series.title or UIText("BUTTON_PROFIT"))
    frame.subtitle:SetText(series.subtitle or "")
    frame:Show()
    frame.currentLedgerSeries = series
    UpdateProfitExportButton(frame)
    EnsureProfitLedgerFilterSelection(frame, filterOptions)
    RefreshProfitLedgerFilterMenu(frame, filterOptions)
    if frame.filterToggle then
        frame.filterToggle:Show()
        StyleProfitLedgerFilterButton(frame.filterToggle, frame.filterMenu and frame.filterMenu:IsShown())
    end
    if frame.modeToggle then
        frame.modeToggle:Hide()
    end

    frame.graphArea:Hide()
    frame.baseline:Hide()
    frame.filterBar:Show()
    frame.detailHeader:Show()
    frame.detailScroll:Show()
    frame.breakdownPanel:Hide()
    frame.detailHeader.source:SetText(UIText("LABEL_SOURCE"))
    frame.detailHeader.detail:SetText(UIText("LABEL_DETAIL"))
    frame.detailHeader.meta:SetText(series.showCharacter and UIText("LABEL_CHARACTER_TIME") or "")
    frame.detailHeader.amount:SetText(UIText("LABEL_GOLD"))

    for _, point in ipairs(frame.points) do
        point:Hide()
        point.label:Hide()
    end
    for _, segment in ipairs(frame.segments) do
        segment:Hide()
    end

    for _, row in ipairs(frame.ledgerRows) do
        row:Hide()
    end

    local shown = 0
    local yOffset = 0
    for _, tx in ipairs(transactions) do
        if ProfitLedgerMatchesSourceFilter(tx, frame.activeSourceFilters) then
            shown = shown + 1
            local row = GetProfitLedgerRow(frame, shown)
            local sourceTag = GetProfitLedgerSourceTag(tx)
            local detailText = GetProfitLedgerDetailText(tx)
            local detailDisplay = GetProfitLedgerDetailDisplay(tx)
            local timeText = date("%m/%d %I:%M %p", tx.timestamp or time())
            local secondaryText = "|cff999999" .. timeText .. "|r"

            if series.showCharacter then
                local displayCharName = tx.charName or series.charName
                local displayClass = tx.class or series.class
                if displayCharName then
                    local charText = displayCharName
                    if displayClass then
                        local cc = C_ClassColor.GetClassColor(displayClass)
                        if cc then
                            charText = cc:WrapTextInColorCode(displayCharName)
                        end
                    end
                    secondaryText = charText .. "  |cff666666|  |r" .. secondaryText
                end
            end

            row.source:SetText(WrapProfitSourceText(tx.source, sourceTag or ""))
            row.primary:SetText(tostring(detailDisplay or detailText or ""))
            row.secondary:SetText(secondaryText)
            row.amount:SetText(FormatProfitLedgerAmount(tx.amount or 0))
            row.tooltipLink = GetProfitLedgerTooltipLink(tx)
            if tx.source == "vendor" then
                row.tooltipLink = GetProfitLedgerResolvedItemLink(tx)
            end
            row.transaction = tx._sourceTx or tx
            row.transactionCharKey = tx.charKey or lv.PLAYER_KEY

            if shown % 2 == 0 then
                row.bg:SetColorTexture(1, 1, 1, 0.04)
            else
                row.bg:SetColorTexture(0, 0, 0, 0.1)
            end

            row:ClearAllPoints()
            row:SetPoint("TOPLEFT", frame.detailContent, "TOPLEFT", 0, -yOffset)
            row:SetPoint("RIGHT", frame.detailContent, "RIGHT", 0, 0)
            row:Show()
            yOffset = yOffset + 48
        end
    end

    frame.detailContent:SetHeight(math.max(1, yOffset))
    frame.detailContent:SetWidth(math.max(1, frame.graphPanel:GetWidth() - 16))
    frame.detailScroll:SetVerticalScroll(0)
    frame.emptyText:SetShown(shown == 0)
    frame.emptyText:SetText(series.emptyText or UIText("MSG_NO_TRANSACTIONS"))
    frame.summary:SetText(string.format(
        "%s %s    %s |cffff6666-%s|r    %s %s",
        UIText("LABEL_EARNED"),
        FormatGoldAligned(series.earned or 0, 14),
        UIText("LABEL_SPENT"),
        FormatGoldAligned(series.spent or 0, 14),
        UIText("LABEL_NET"),
        FormatProfitGraphAmount(series.net or 0)
    ))
    frame.summary:Show()
end

local function ShowProfitGraph(mode, charKey)
    local frame = EnsureProfitGraphWindow()
    frame.currentProfitView = "graph"
    frame.currentProfitMode = mode
    frame.currentCharKey = charKey or GetCurrentProfitCharKey()
    if mode == "warband" then
        RenderProfitGraph(BuildWarbandProfitGraphSeries())
    elseif mode == "monthly" then
        RenderProfitGraph(BuildMonthlyProfitGraphSeries(frame.currentCharKey))
    else
        RenderProfitGraph(BuildWeeklyProfitGraphSeries(frame.currentCharKey))
    end
end

local function ShowProfitDetail(mode, charKey)
    local frame = EnsureProfitGraphWindow()
    frame.currentProfitMode = mode
    frame.currentCharKey = charKey or GetCurrentProfitCharKey()
    if mode == "weekly" then
        frame.currentProfitView = "ledger"
        RenderProfitLedger(BuildWeeklyProfitLedgerSeries(frame.currentCharKey))
    elseif mode == "warband" then
        frame.currentProfitView = "ledger"
        RenderProfitLedger(BuildWarbandProfitLedgerSeries())
    elseif mode == "monthly" then
        frame.currentProfitView = "ledger"
        RenderProfitLedger(BuildMonthlyProfitLedgerSeries(frame.currentCharKey))
    else
        frame.currentProfitView = "graph"
        ShowProfitGraph(mode, frame.currentCharKey)
    end
end

local function ShowWarbandProfitBreakdown()
    local frame = EnsureProfitGraphWindow()
    frame.currentProfitView = "breakdown"
    frame.currentProfitMode = "warband"
    RenderWarbandProfitBreakdown(BuildWarbandProfitLedgerSeries())
end

function lv.RefreshOpenProfitWindow()
    local frame = lv.ProfitGraphWindow
    if frame and frame:IsShown() then
        local mode = frame.currentProfitMode or "weekly"
        local charKey = frame.currentCharKey or GetCurrentProfitCharKey()
        if frame.currentProfitView == "breakdown" then
            ShowWarbandProfitBreakdown()
        elseif frame.currentProfitView == "ledger" then
            ShowProfitDetail(mode, charKey)
        else
            ShowProfitGraph(mode, charKey)
        end
    end
end

local goldUI = {}

goldUI.pageTitle = GoldBox:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
goldUI.pageTitle:SetPoint("TOPLEFT", 28, -22)
goldUI.pageTitle:SetText(UIText("BUTTON_PROFIT"))

goldUI.pageSubtitle = GoldBox:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
goldUI.pageSubtitle:SetPoint("TOPLEFT", goldUI.pageTitle, "BOTTOMLEFT", 0, -6)
goldUI.pageSubtitle:SetText(UIText("TEXT_PROFIT_SUBTITLE"))

goldUI.tokenCard = CreateProfitPanel(GoldBox, 212, 46)
goldUI.tokenCard:SetPoint("TOPRIGHT", GoldBox, "TOPRIGHT", -28, -22)
goldUI.tokenCard:EnableMouse(true)
goldUI.tokenCard:SetScript("OnEnter", function(self)
    ShowProfitTokenMonthlyTooltip(self)
end)
goldUI.tokenCard:SetScript("OnLeave", function()
    GameTooltip:Hide()
end)

goldUI.tokenTitle = goldUI.tokenCard:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
goldUI.tokenTitle:SetPoint("TOPLEFT", 14, -10)
goldUI.tokenTitle:SetText(UIText("TITLE_PROFIT_WOW_TOKENS_THIS_MONTH", "WoW Tokens This Month"))

goldUI.tokenValue = goldUI.tokenCard:CreateFontString(nil, "OVERLAY", "GameFontNormal")
goldUI.tokenValue:SetPoint("BOTTOMRIGHT", -14, 10)
goldUI.tokenValue:SetJustifyH("RIGHT")
goldUI.tokenValue:SetText(GetProfitTokenMonthlyText())

goldUI.summaryCards = {}
local summaryCardDefs = {
    { key = "weekly", titleKey = "LABEL_WEEKLY_PROFIT", titleFallback = "Weekly Profit" },
    { key = "monthly", titleKey = "LABEL_MONTHLY_PROFIT", titleFallback = "Monthly Profit" },
    { key = "warband", titleKey = "LABEL_WARBAND_WEEKLY_PROFIT", titleFallback = "Warband Weekly Profit" },
}

for i, def in ipairs(summaryCardDefs) do
    local card = CreateProfitPanel(GoldBox, 282, 104)
    if i == 1 then
        card:SetPoint("TOPLEFT", 28, -72)
    else
        card:SetPoint("LEFT", goldUI.summaryCards[i - 1], "RIGHT", 16, 0)
    end

    card.title = card:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    card.title:SetPoint("TOPLEFT", 16, -14)
    card.title:SetText(UIText(def.titleKey, def.titleFallback))

    card.meta = card:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    card.meta:SetPoint("TOPLEFT", card.title, "BOTTOMLEFT", 0, -8)
    card.meta:SetPoint("RIGHT", card, "RIGHT", -16, 0)
    card.meta:SetJustifyH("LEFT")
    card.meta:SetText("")
    card.meta:Hide()

    card.value = card:CreateFontString(nil, "OVERLAY", "GameFontHighlightLarge")
    card.value:SetPoint("BOTTOMRIGHT", -16, 16)
    card.value:SetJustifyH("RIGHT")
    card.value:SetText(FormatGoldAligned(0, 16))
    card.graphMode = def.key
    card.cardKey = def.key
    card.titleKey, card.titleFallback = def.titleKey, def.titleFallback
    card:EnableMouse(true)
    -- The cards are not clickable, so they get no hover highlight.

    goldUI.summaryCards[i] = card
    goldUI[def.key .. "Card"] = card
end

goldUI.title = goldUI.weeklyCard.title
goldUI.content = goldUI.weeklyCard.value
goldUI.warbandTitle = goldUI.warbandCard.title
goldUI.warbandContent = goldUI.warbandCard.value
goldUI.monthlyTitle = goldUI.monthlyCard.title
goldUI.monthlyContent = goldUI.monthlyCard.value

goldUI.tokenCard:ClearAllPoints()
goldUI.tokenCard:SetPoint("BOTTOM", goldUI.warbandCard, "TOP", 35, 4)

goldUI.goalPanel = CreateProfitPanel(GoldBox, 878, 94)
goldUI.goalPanel:SetPoint("TOPLEFT", goldUI.weeklyCard, "BOTTOMLEFT", 0, -14)

goldUI.goalTitle = goldUI.goalPanel:CreateFontString(nil, "OVERLAY", "GameFontNormal")
goldUI.goalTitle:SetPoint("TOPLEFT", 16, -12)
goldUI.goalTitle:SetText(UIText("LABEL_PROFIT_GOALS"))

goldUI.goalSubtitle = goldUI.goalPanel:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
goldUI.goalSubtitle:SetPoint("TOPLEFT", goldUI.goalTitle, "BOTTOMLEFT", 0, -4)
goldUI.goalSubtitle:SetText("")
goldUI.goalSubtitle:Hide()

goldUI.goalRows = {}

local function CreateProfitGoalRow(parent, period, labelText, yOffset)
    local row = CreateFrame("Frame", nil, parent)
    row.period = period
    row:SetSize(846, 22)
    row:SetPoint("TOPLEFT", 16, yOffset)

    row.label = row:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    row.label:SetPoint("LEFT", 0, 0)
    row.label:SetWidth(96)
    row.label:SetJustifyH("LEFT")
    row.label:SetText(labelText)

    row.status = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    row.status:SetPoint("LEFT", 110, 0)
    row.status:SetWidth(320)
    row.status:SetJustifyH("LEFT")

    row.remaining = row:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    row.remaining:SetPoint("LEFT", 0, 0)
    row.remaining:SetWidth(1)
    row.remaining:SetJustifyH("LEFT")
    row.remaining:Hide()

    row.barBg = row:CreateTexture(nil, "BACKGROUND")
    row.barBg:SetPoint("LEFT", 444, 0)
    row.barBg:SetSize(150, 8)
    row.barBg:SetColorTexture(0.28, 0.30, 0.34, 0.9)

    row.barFill = row:CreateTexture(nil, "ARTWORK")
    row.barFill:SetPoint("LEFT", row.barBg, "LEFT", 0, 0)
    row.barFill:SetHeight(8)
    row.barFill:Hide()

    row.percent = row:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    row.percent:SetPoint("LEFT", row.barBg, "RIGHT", 10, 0)
    row.percent:SetWidth(42)
    row.percent:SetJustifyH("RIGHT")

    row.button = CreateProfitHeaderButton(row, 56, UIText("BUTTON_SET"))
    row.button:SetPoint("RIGHT", 0, 0)
    row.button:SetScript("OnClick", function()
        ShowProfitGoalEditor(period)
    end)

    goldUI.goalRows[period] = row
    return row
end

CreateProfitGoalRow(goldUI.goalPanel, "week", UIText("LABEL_WEEKLY_GOAL"), -34)
CreateProfitGoalRow(goldUI.goalPanel, "month", UIText("LABEL_MONTHLY_GOAL"), -66)

goldUI.warbandHistoryBtn = CreateFrame("Button", nil, GoldBox, "BackdropTemplate")
goldUI.warbandHistoryBtn:SetSize(168, 20)
goldUI.warbandHistoryBtn:SetPoint("BOTTOM", GoldBox, "BOTTOM", -90, 18)
goldUI.warbandHistoryBtn:SetBackdrop({
    bgFile = "Interface\\Buttons\\WHITE8X8",
    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    edgeSize = 10,
    insets = { left = 2, right = 2, top = 2, bottom = 2 }
})
goldUI.warbandHistoryBtn.Text = goldUI.warbandHistoryBtn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
goldUI.warbandHistoryBtn.Text:SetPoint("CENTER")
goldUI.warbandHistoryBtn.Text:SetText(UIText("BUTTON_WARBAND_BANK_HISTORY"))
goldUI.warbandHistoryBtn:SetScript("OnClick", function()
    if lv.ShowWarbandLedger then
        lv.ShowWarbandLedger()
    end
end)
goldUI.warbandHistoryBtn:SetScript("OnEnter", function(self)
    local t = lv.GetTheme and lv.GetTheme()
    if t then
        self:SetBackdropBorderColor(unpack(t.borderHover or t.borderPrimary))
        self:SetBackdropColor(unpack(t.buttonBgHover or t.buttonBg))
        self.Text:SetTextColor(unpack(t.textPrimary))
    end
end)
goldUI.warbandHistoryBtn:SetScript("OnLeave", function(self)
    local t = lv.GetTheme and lv.GetTheme()
    if t then
        self:SetBackdropBorderColor(unpack(t.borderPrimary))
        self:SetBackdropColor(unpack(t.buttonBgAlt or t.buttonBg))
        self.Text:SetTextColor(unpack(t.textSecondary or t.textPrimary))
    end
end)

goldUI.warbandBreakdownBtn = CreateFrame("Button", nil, GoldBox, "BackdropTemplate")
goldUI.warbandBreakdownBtn:SetSize(168, 20)
goldUI.warbandBreakdownBtn:SetPoint("LEFT", goldUI.warbandHistoryBtn, "RIGHT", 12, 0)
goldUI.warbandBreakdownBtn:SetBackdrop({
    bgFile = "Interface\\Buttons\\WHITE8X8",
    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    edgeSize = 10,
    insets = { left = 3, right = 3, top = 3, bottom = 3 }
})
goldUI.warbandBreakdownBtn.Text = goldUI.warbandBreakdownBtn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
goldUI.warbandBreakdownBtn.Text:SetPoint("CENTER")
goldUI.warbandBreakdownBtn.Text:SetText(UIText("BUTTON_WARBAND_PROFIT_BREAKDOWN"))
goldUI.warbandBreakdownBtn:EnableMouse(false)
goldUI.warbandBreakdownBtn:SetScript("OnClick", nil)
goldUI.warbandBreakdownBtn:SetScript("OnEnter", function(self)
    local t = lv.GetTheme and lv.GetTheme()
    if t then
        self:SetBackdropBorderColor(unpack(t.borderHover or t.borderPrimary))
        self:SetBackdropColor(unpack(t.buttonBgHover or t.buttonBg))
        self.Text:SetTextColor(unpack(t.textPrimary))
    end
end)
goldUI.warbandBreakdownBtn:Hide()
goldUI.warbandBreakdownBtn:SetScript("OnLeave", function(self)
    local t = lv.GetTheme and lv.GetTheme()
    if t then
        self:SetBackdropBorderColor(unpack(t.borderPrimary))
        self:SetBackdropColor(unpack(t.buttonBgAlt or t.buttonBg))
        self.Text:SetTextColor(unpack(t.textSecondary or t.textPrimary))
    end
end)

goldUI.weeklyListPanel = CreateProfitPanel(GoldBox, 438, 356)
goldUI.weeklyListPanel:SetPoint("TOPLEFT", goldUI.goalPanel, "BOTTOMLEFT", 0, -12)
goldUI.monthlyListPanel = CreateProfitPanel(GoldBox, 438, 356)
goldUI.monthlyListPanel:SetPoint("TOPRIGHT", goldUI.goalPanel, "BOTTOMRIGHT", 0, -12)

goldUI.earnersTitle = goldUI.weeklyListPanel:CreateFontString(nil, "OVERLAY", "GameFontNormal")
goldUI.earnersTitle:SetPoint("TOPLEFT", 18, -16)
goldUI.earnersTitle:SetText(UIText("LABEL_TOP_WEEKLY_EARNERS"))

goldUI.earnersSubtitle = goldUI.weeklyListPanel:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
goldUI.earnersSubtitle:SetPoint("TOPLEFT", goldUI.earnersTitle, "BOTTOMLEFT", 0, -6)
goldUI.earnersSubtitle:SetText(UIText("TEXT_TOP_WEEKLY_EARNERS_SUBTITLE"))

goldUI.weeklyListScroll = CreateFrame("ScrollFrame", nil, goldUI.weeklyListPanel)
goldUI.weeklyListScroll:SetPoint("TOPLEFT", 8, -54)
goldUI.weeklyListScroll:SetPoint("BOTTOMRIGHT", -8, 8)
ConfigureProfitHiddenScroll(goldUI.weeklyListScroll)

goldUI.weeklyListContent = CreateFrame("Frame", nil, goldUI.weeklyListScroll)
goldUI.weeklyListContent:SetSize(420, 1)
goldUI.weeklyListScroll:SetScrollChild(goldUI.weeklyListContent)

goldUI.monthlyEarnersTitle = goldUI.monthlyListPanel:CreateFontString(nil, "OVERLAY", "GameFontNormal")
goldUI.monthlyEarnersTitle:SetPoint("TOPLEFT", 18, -16)
goldUI.monthlyEarnersTitle:SetText(UIText("LABEL_TOP_MONTHLY_EARNERS"))

goldUI.monthlyEarnersSubtitle = goldUI.monthlyListPanel:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
goldUI.monthlyEarnersSubtitle:SetPoint("TOPLEFT", goldUI.monthlyEarnersTitle, "BOTTOMLEFT", 0, -6)
goldUI.monthlyEarnersSubtitle:SetText(UIText("TEXT_TOP_MONTHLY_EARNERS_SUBTITLE"))

goldUI.monthlyListScroll = CreateFrame("ScrollFrame", nil, goldUI.monthlyListPanel)
goldUI.monthlyListScroll:SetPoint("TOPLEFT", 8, -54)
goldUI.monthlyListScroll:SetPoint("BOTTOMRIGHT", -8, 8)
ConfigureProfitHiddenScroll(goldUI.monthlyListScroll)

goldUI.monthlyListContent = CreateFrame("Frame", nil, goldUI.monthlyListScroll)
goldUI.monthlyListContent:SetSize(420, 1)
goldUI.monthlyListScroll:SetScrollChild(goldUI.monthlyListContent)

goldUI.earnRows = {}
lv.earnRows = goldUI.earnRows

goldUI.monthlyEarnRows = {}
lv.monthlyEarnRows = goldUI.monthlyEarnRows

C_Timer.After(0, function()
    if lv.RegisterThemedElement then
        for _, card in ipairs(goldUI.summaryCards) do
            lv.RegisterThemedElement(card, ApplyProfitPanelTheme)
        end
        lv.RegisterThemedElement(goldUI.tokenCard, ApplyProfitPanelTheme)
        lv.RegisterThemedElement(goldUI.goalPanel, ApplyProfitPanelTheme)
        lv.RegisterThemedElement(goldUI.warbandHistoryBtn, function(btn, theme)
            btn:SetBackdropColor(unpack(theme.buttonBgAlt or theme.buttonBg))
            btn:SetBackdropBorderColor(unpack(theme.borderPrimary))
            btn.Text:SetTextColor(unpack(theme.textSecondary or theme.textPrimary))
        end)
        lv.RegisterThemedElement(goldUI.warbandBreakdownBtn, function(btn, theme)
            btn:SetBackdropColor(unpack(theme.buttonBgAlt or theme.buttonBg))
            btn:SetBackdropBorderColor(unpack(theme.borderPrimary))
            btn.Text:SetTextColor(unpack(theme.textSecondary or theme.textPrimary))
        end)
        lv.RegisterThemedElement(goldUI.weeklyListPanel, ApplyProfitPanelTheme)
        lv.RegisterThemedElement(goldUI.monthlyListPanel, ApplyProfitPanelTheme)
        lv.RegisterThemedElement(goldUI.pageTitle, function(label, theme)
            label:SetTextColor(unpack(theme.textPrimary))
        end)
        lv.RegisterThemedElement(goldUI.pageSubtitle, function(label, theme)
            label:SetTextColor(unpack(theme.textMuted or theme.textSecondary or theme.textPrimary))
        end)
        lv.RegisterThemedElement(goldUI.goalTitle, function(label, theme)
            label:SetTextColor(unpack(theme.textPrimary))
        end)
        lv.RegisterThemedElement(goldUI.tokenTitle, function(label, theme)
            label:SetTextColor(unpack(theme.textSecondary or theme.textPrimary))
        end)
        lv.RegisterThemedElement(goldUI.tokenValue, function(label, theme)
            label:SetTextColor(unpack(theme.textPrimary))
        end)
        lv.RegisterThemedElement(goldUI.goalSubtitle, function(label, theme)
            label:SetTextColor(unpack(theme.textMuted or theme.textSecondary or theme.textPrimary))
        end)
        for _, card in ipairs(goldUI.summaryCards) do
            lv.RegisterThemedElement(card.title, function(label, theme)
                label:SetTextColor(unpack(theme.textSecondary or theme.textPrimary))
            end)
            lv.RegisterThemedElement(card.meta, function(label, theme)
                label:SetTextColor(unpack(theme.textMuted or theme.textSecondary or theme.textPrimary))
            end)
            lv.RegisterThemedElement(card.value, function(label, theme)
                label:SetTextColor(unpack(theme.textPrimary))
            end)
        end
        for _, row in pairs(goldUI.goalRows) do
            lv.RegisterThemedElement(row.label, function(label, theme)
                label:SetTextColor(unpack(theme.textSecondary or theme.textPrimary))
            end)
            lv.RegisterThemedElement(row.status, function(label, theme)
                label:SetTextColor(unpack(theme.textPrimary))
            end)
            lv.RegisterThemedElement(row.remaining, function(label, theme)
                label:SetTextColor(unpack(theme.textMuted or theme.textSecondary or theme.textPrimary))
            end)
            lv.RegisterThemedElement(row.button, function(btn, theme)
                btn:SetBackdropColor(unpack(theme.buttonBgAlt or theme.buttonBg))
                btn:SetBackdropBorderColor(unpack(theme.borderPrimary))
                btn.Text:SetTextColor(unpack(theme.textSecondary or theme.textPrimary))
            end)
        end
        lv.RegisterThemedElement(goldUI.earnersTitle, function(label, theme)
            label:SetTextColor(unpack(theme.textPrimary))
        end)
        lv.RegisterThemedElement(goldUI.earnersSubtitle, function(label, theme)
            label:SetTextColor(unpack(theme.textMuted or theme.textSecondary or theme.textPrimary))
        end)
        lv.RegisterThemedElement(goldUI.monthlyEarnersTitle, function(label, theme)
            label:SetTextColor(unpack(theme.textPrimary))
        end)
        lv.RegisterThemedElement(goldUI.monthlyEarnersSubtitle, function(label, theme)
            label:SetTextColor(unpack(theme.textMuted or theme.textSecondary or theme.textPrimary))
        end)
    end

    local t = lv.GetTheme and lv.GetTheme()
    if t then
        goldUI.pageTitle:SetTextColor(unpack(t.textPrimary))
        goldUI.pageSubtitle:SetTextColor(unpack(t.textMuted or t.textSecondary or t.textPrimary))
        for _, card in ipairs(goldUI.summaryCards) do
            ApplyProfitPanelTheme(card, t)
            card.title:SetTextColor(unpack(t.textSecondary or t.textPrimary))
            card.meta:SetTextColor(unpack(t.textMuted or t.textSecondary or t.textPrimary))
            card.value:SetTextColor(unpack(t.textPrimary))
        end
        ApplyProfitPanelTheme(goldUI.tokenCard, t)
        goldUI.tokenTitle:SetTextColor(unpack(t.textSecondary or t.textPrimary))
        goldUI.tokenValue:SetTextColor(unpack(t.textPrimary))
        ApplyProfitPanelTheme(goldUI.goalPanel, t)
        goldUI.goalTitle:SetTextColor(unpack(t.textPrimary))
        goldUI.goalSubtitle:SetTextColor(unpack(t.textMuted or t.textSecondary or t.textPrimary))
        for _, row in pairs(goldUI.goalRows) do
            row.label:SetTextColor(unpack(t.textSecondary or t.textPrimary))
            row.status:SetTextColor(unpack(t.textPrimary))
            row.remaining:SetTextColor(unpack(t.textMuted or t.textSecondary or t.textPrimary))
            row.button:SetBackdropColor(unpack(t.buttonBgAlt or t.buttonBg))
            row.button:SetBackdropBorderColor(unpack(t.borderPrimary))
            row.button.Text:SetTextColor(unpack(t.textSecondary or t.textPrimary))
            row.barBg:SetColorTexture(unpack(t.borderSecondary or t.borderPrimary))
        end
        goldUI.warbandHistoryBtn:SetBackdropColor(unpack(t.buttonBgAlt or t.buttonBg))
        goldUI.warbandHistoryBtn:SetBackdropBorderColor(unpack(t.borderPrimary))
        goldUI.warbandHistoryBtn.Text:SetTextColor(unpack(t.textSecondary or t.textPrimary))
        goldUI.warbandBreakdownBtn:SetBackdropColor(unpack(t.buttonBgAlt or t.buttonBg))
        goldUI.warbandBreakdownBtn:SetBackdropBorderColor(unpack(t.borderPrimary))
        goldUI.warbandBreakdownBtn.Text:SetTextColor(unpack(t.textSecondary or t.textPrimary))
        ApplyProfitPanelTheme(goldUI.weeklyListPanel, t)
        ApplyProfitPanelTheme(goldUI.monthlyListPanel, t)
        goldUI.earnersTitle:SetTextColor(unpack(t.textPrimary))
        goldUI.earnersSubtitle:SetTextColor(unpack(t.textMuted or t.textSecondary or t.textPrimary))
        goldUI.monthlyEarnersTitle:SetTextColor(unpack(t.textPrimary))
        goldUI.monthlyEarnersSubtitle:SetTextColor(unpack(t.textMuted or t.textSecondary or t.textPrimary))
    end
end)

-- 5. UPDATE FUNCTIONS
local function UpdateProfitGoalRow(row, progress)
    if not row then
        return
    end
    row.modernProgress = progress

    local goalAmount = progress and tonumber(progress.goal) or 0
    local currentAmount = progress and tonumber(progress.current) or 0
    local clampedPercent = math.max(0, math.min(1, progress and tonumber(progress.percent) or 0))

    if goalAmount > 0 then
        row.status:SetText(string.format("%s / %s", FormatProfitGraphAmount(currentAmount), FormatGoldAligned(goalAmount, 14)))
        row.percent:SetText(FormatProfitGoalPercentText(clampedPercent))
        row.button.Text:SetText(UIText("BUTTON_EDIT"))
    else
        row.status:SetText(UIText("MSG_PROFIT_GOAL_NOT_SET"))
        row.percent:SetText("0%")
        row.button.Text:SetText(UIText("BUTTON_SET"))
    end

    row.remaining:SetText("")
    local totalBarWidth = row.barBg:GetWidth() or 150
    local barWidth = totalBarWidth * clampedPercent
    row.barFill:ClearAllPoints()
    row.barFill:SetPoint("LEFT", row.barBg, "LEFT", 0, 0)
    row.barFill:SetWidth(math.max(0, barWidth))
    if progress and progress.met then
        row.barFill:SetColorTexture(0.14, 0.82, 0.34, 1)
    else
        row.barFill:SetColorTexture(0.93, 0.72, 0.22, 1)
    end
    row.barFill:SetShown(goalAmount > 0 and barWidth > 0)
end

local function UpdateSummaryCard(card, summary, mode)
    if not card then
        return
    end
    card.value:SetText(FormatProfitGraphAmount(summary.net or 0))
    if card.meta then
        card.meta:SetText("")
        card.meta:Hide()
    end
    card.graphMode = mode
end

-- ============================================================
-- MODERN PROFIT LAYOUT (the Profit mockup)
-- ============================================================
local PROFIT_CONTENT_WIDTH = 932
local PROFIT_CARD_WIDTH, PROFIT_CARD_HEIGHT, PROFIT_CARDS_TOP = 300, 132, -54
local PROFIT_GOALS_TOP, PROFIT_GOALS_HEIGHT = -200, 112
local PROFIT_LISTS_TOP, PROFIT_LIST_WIDTH, PROFIT_LIST_HEIGHT = -326, 458, 406
local PROFIT_CHART_WIDTH, PROFIT_CHART_HEIGHT = 272, 34
local PROFIT_EARNER_ROW_HEIGHT = 41
local PROFIT_GAIN = { 0.333, 0.780, 0.416 }
local PROFIT_LOSS = { 0.898, 0.325, 0.294 }
local GOLD_G = "|cffffd100g|r"


-- Whole gold with thousands separators; signed adds "+" for gains.
local function ProfitGold(copper, signed)
    copper = tonumber(copper) or 0
    local gold = math.floor(math.abs(copper) / 10000)
    local text = lv.FormatGoldThousands and lv.FormatGoldThousands(gold) or tostring(gold)
    if copper < 0 then
        return "-" .. text
    elseif signed and copper > 0 then
        return "+" .. text
    end
    return text
end

local function SetProfitFont(fontString, size)
    local font = fontString:GetFont()
    fontString:SetFont(lv.LocaleFont(font or STANDARD_TEXT_FONT), size, "")
end

local function SmallCapsLabel(fontString, text)
    SetProfitFont(fontString, 10)
    fontString:SetText(lv.ModernLabel and lv.ModernLabel(text) or text)
    fontString:SetTextColor(unpack(lv.GetTheme().textMuted))
end

-- A text-only button (the mockup's links). It is styled by lv.ApplyLinkButton.
local function CreateProfitLink(parent, onClick)
    local link = CreateFrame("Button", nil, parent)
    link:SetHeight(16)
    link.Text = link:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    link.Text:SetPoint("CENTER")
    link:SetScript("OnClick", onClick)
    return link
end

local function SizeLinkToText(link, text)
    link.Text:SetText(text)
    SetProfitFont(link.Text, 11)
    link:SetWidth(math.ceil(link.Text:GetStringWidth() or 40) + 4)
    if lv.ApplyLinkButton then lv.ApplyLinkButton(link) end
end

-- Pill button: no box, a rounded capsule that lightens on hover.
local function PaintPillButton(button, hovered)
    local t = lv.GetTheme()
    button:SetBackdropColor(0, 0, 0, 0)
    button:SetBackdropBorderColor(0, 0, 0, 0)
    lv.SetCapsule(button, hovered and (t.buttonBgHover or t.backgroundAlt) or (t.modernInset or t.backgroundSolid))
    if button.Text then
        button.Text:SetTextColor(unpack(hovered and t.textPrimary or t.textSecondary))
    end
end

local function ApplyPillButton(button)
    if not button.lvPillHooked then
        button.lvPillHooked = true
        -- After the button's own hover handlers, so the pill look wins.
        button:HookScript("OnEnter", function(self) PaintPillButton(self, true) end)
        button:HookScript("OnLeave", function(self) PaintPillButton(self, false) end)
    end
    PaintPillButton(button, false)
end

-- A rounded track or fill (capsule) that is its own small frame.
local function EnsureCapsuleFrame(owner, key, parent)
    local frame = owner[key]
    if not frame then
        frame = CreateFrame("Frame", nil, parent or owner)
        frame:EnableMouse(false)
        owner[key] = frame
    end
    return frame
end

-- Daily bars: green for a gain, red for a loss, a 2px gray stub for a day
-- with nothing recorded. Slots fix the bar width, so a week and a month keep
-- their own bar sizes however many days have passed.
local function DrawProfitChart(chart, values, slots, gap)
    chart.bars = chart.bars or {}
    local maxAbs = 0
    for _, value in ipairs(values) do
        maxAbs = math.max(maxAbs, math.abs(tonumber(value) or 0))
    end
    local barWidth = math.max(1, (PROFIT_CHART_WIDTH - gap * (slots - 1)) / slots)
    local t = lv.GetTheme()
    for i, value in ipairs(values) do
        if i > slots then break end
        local bar = chart.bars[i]
        if not bar then
            bar = chart:CreateTexture(nil, "ARTWORK")
            chart.bars[i] = bar
        end
        value = tonumber(value) or 0
        local height = 2
        local color = t.backgroundAlt
        if value ~= 0 and maxAbs > 0 then
            height = math.max(2, math.floor(math.abs(value) / maxAbs * (PROFIT_CHART_HEIGHT - 2) + 0.5))
            color = value > 0 and PROFIT_GAIN or PROFIT_LOSS
        end
        bar:ClearAllPoints()
        bar:SetSize(barWidth, height)
        bar:SetPoint("BOTTOMLEFT", chart, "BOTTOMLEFT", (i - 1) * (barWidth + gap), 1)
        bar:SetColorTexture(color[1], color[2], color[3], 0.85)
        bar:Show()
    end
    for i = #values + 1, #chart.bars do
        chart.bars[i]:Hide()
    end
end

local function SeriesValues(series)
    local values = {}
    for _, point in ipairs(series and series.points or {}) do
        values[#values + 1] = point.value or 0
    end
    return values
end

local function EnsureModernCardParts(card)
    if card.modernChart then return end
    card.modernWho = card:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    card.modernWho:SetPoint("TOPRIGHT", card, "TOPRIGHT", -14, -12)
    card.modernWho:SetJustifyH("RIGHT")
    card.modernChart = CreateFrame("Frame", nil, card)
    card.modernChart:SetSize(PROFIT_CHART_WIDTH, PROFIT_CHART_HEIGHT)
    card.modernChart:SetPoint("TOPLEFT", card, "TOPLEFT", 14, -62)
    card.modernChart:EnableMouse(false)
    card.modernChart.baseline = card.modernChart:CreateTexture(nil, "BORDER")
    card.modernChart.baseline:SetPoint("BOTTOMLEFT", 0, 0)
    card.modernChart.baseline:SetPoint("BOTTOMRIGHT", 0, 0)
    card.modernChart.baseline:SetHeight(1)
    card.modernSpan = card:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    card.modernSpan:SetPoint("BOTTOMLEFT", card, "BOTTOMLEFT", 14, 12)
end

local function SetModernCardPartsShown(card, shown)
    if not card.modernChart then return end
    card.modernWho:SetShown(shown)
    card.modernChart:SetShown(shown)
    card.modernSpan:SetShown(shown)
    if card.modernLink then card.modernLink:SetShown(shown) end
end

local function SetPanelFlat(panel, color)
    panel:SetBackdropColor(color[1], color[2], color[3], color[4] or 1)
    panel:SetBackdropBorderColor(0, 0, 0, 0)
end

-- ---------------------------------------------------------------------------
-- Modern Warband Breakdown: Gained / Spent / Net tiles, then a donut and a
-- ranked source list for each side.
-- ---------------------------------------------------------------------------
local BD_SLIVERS = 180          -- thin slivers that together read as one ring
local BD_RADIUS = 64            -- to the middle of the ring
local BD_THICKNESS = 16
local BD_THICKNESS_HOVER = 22
local BD_DONUT_SIZE = 176
local BD_ROW_HEIGHT = 26
local BD_TILE_HEIGHT = 56
local BD_GAP = 10
local BD_PANEL_TOP = 72         -- below the tiles
local BD_ROWS_TOP = 236         -- inside a panel, below the donut
local BD_MIN_ROWS = 5
local BD_WHITE = "Interface\\Buttons\\WHITE8X8"
local BD_CIRCLE_MASK = "Interface\\CharacterFrame\\TempPortraitAlphaMask"

-- One color per source in a chart. A source whose color is already used in the
-- same chart (Auction House and AH Fees are both orange) gets a darker shade,
-- so neighboring arcs stay apart.
local function BreakdownChartColors(entries)
    local colors, used = {}, {}
    for i, entry in ipairs(entries) do
        local r, g, b = GetProfitBreakdownSourceColor(entry.source)
        local key = string.format("%.2f,%.2f,%.2f", r, g, b)
        local seen = used[key] or 0
        used[key] = seen + 1
        local factor = math.max(0.4, 1 - 0.25 * seen)
        colors[i] = { r * factor, g * factor, b * factor }
    end
    return colors
end

local ApplyBreakdownHighlight

local function BreakdownFlatFrame(parent)
    local frame = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    frame:SetBackdrop({ bgFile = BD_WHITE })
    return frame
end

-- The source under the cursor on a donut (or nil), from angle and distance.
local function BreakdownSourceAtCursor(panel)
    local donut = panel.donut
    local cx, cy = donut:GetCenter()
    if not cx or not panel.entries or #panel.entries == 0 then return nil end
    local x, y = GetCursorPosition()
    local scale = donut:GetEffectiveScale()
    local dx, dy = x / scale - cx, y / scale - cy
    local distance = math.sqrt(dx * dx + dy * dy)
    if distance < BD_RADIUS - BD_THICKNESS_HOVER / 2 - 4 or distance > BD_RADIUS + BD_THICKNESS_HOVER / 2 + 4 then
        return nil
    end
    local angle = math.atan2(dx, dy) -- clockwise from the top
    if angle < 0 then angle = angle + math.pi * 2 end
    local fraction = angle / (math.pi * 2)
    local cumulative = 0
    for index, entry in ipairs(panel.entries) do
        cumulative = cumulative + (entry.share or 0)
        if fraction <= cumulative then return index end
    end
    return #panel.entries
end

local function CreateBreakdownSidePanel(parent)
    local panel = BreakdownFlatFrame(parent)
    panel.title = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    panel.title:SetPoint("TOPLEFT", panel, "TOPLEFT", 14, -12)
    panel.subtitle = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    panel.subtitle:SetPoint("TOPLEFT", panel.title, "BOTTOMLEFT", 0, -4)
    panel.subtitle:SetPoint("RIGHT", panel, "RIGHT", -14, 0)
    panel.subtitle:SetJustifyH("LEFT")

    local donut = CreateFrame("Frame", nil, panel)
    donut:SetSize(BD_DONUT_SIZE, BD_DONUT_SIZE)
    donut:SetPoint("TOP", panel, "TOP", 0, -54)
    donut:EnableMouse(true)
    panel.donut = donut
    -- Smooth edges: each sliver runs from the center out past the ring and is
    -- clipped by a circle mask (the outer edge); a disc in the panel color
    -- covers the middle (the inner edge). A hovered source swaps to a larger
    -- mask, so its arc grows outward.
    local function CircleMask(diameter)
        local mask = donut:CreateMaskTexture()
        mask:SetTexture(BD_CIRCLE_MASK, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
        mask:SetSize(diameter, diameter)
        mask:SetPoint("CENTER", donut, "CENTER", 0, 0)
        return mask
    end
    panel.outerMask = CircleMask(BD_RADIUS * 2 + BD_THICKNESS)
    panel.hoverMask = CircleMask(BD_RADIUS * 2 + BD_THICKNESS + (BD_THICKNESS_HOVER - BD_THICKNESS) * 2)
    local reach = BD_RADIUS + BD_THICKNESS_HOVER
    panel.slivers = {}
    for i = 1, BD_SLIVERS do
        local sliver = donut:CreateTexture(nil, "ARTWORK", nil, 1)
        local angle = ((i - 0.5) / BD_SLIVERS) * math.pi * 2
        sliver.angle = angle
        sliver:SetPoint("CENTER", donut, "CENTER", math.sin(angle) * reach / 2, math.cos(angle) * reach / 2)
        sliver:SetSize(3, reach)
        sliver:SetTexture(BD_WHITE)
        if sliver.SetRotation then sliver:SetRotation(-angle) end
        sliver:AddMaskTexture(panel.outerMask)
        sliver.mask = panel.outerMask
        panel.slivers[i] = sliver
    end
    local innerSize = BD_RADIUS * 2 - BD_THICKNESS
    panel.hole = donut:CreateTexture(nil, "ARTWORK", nil, 5)
    panel.hole:SetSize(innerSize, innerSize)
    panel.hole:SetPoint("CENTER", donut, "CENTER", 0, 0)
    panel.hole:SetTexture(BD_WHITE)
    panel.holeMask = CircleMask(innerSize)
    panel.hole:AddMaskTexture(panel.holeMask)
    panel.centerValue = donut:CreateFontString(nil, "OVERLAY", "GameFontHighlightLarge")
    panel.centerValue:SetPoint("CENTER", donut, "CENTER", 0, 7)
    panel.centerLabel = donut:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    panel.centerLabel:SetPoint("TOP", panel.centerValue, "BOTTOM", 0, -4)
    panel.centerLabel:SetWidth(BD_RADIUS * 2 - BD_THICKNESS * 2)
    panel.centerLabel:SetJustifyH("CENTER")

    donut:SetScript("OnEnter", function(self)
        self:SetScript("OnUpdate", function()
            local index = BreakdownSourceAtCursor(panel)
            if index ~= panel.hoverIndex then
                ApplyBreakdownHighlight(panel, index)
                local entry = index and panel.entries[index]
                if entry then
                    GameTooltip:SetOwner(self, "ANCHOR_TOP")
                    GameTooltip:SetText(entry.label or entry.source or UIText("LABEL_UNKNOWN"), 1, 0.82, 0)
                    GameTooltip:AddLine(ProfitGold(entry.amount or 0) .. GOLD_G, 1, 1, 1)
                    GameTooltip:AddLine(string.format("%s %s", UIText("LABEL_SHARE"), FormatProfitBreakdownShare(entry)), 0.82, 0.82, 0.82)
                    GameTooltip:Show()
                else
                    GameTooltip:Hide()
                end
            end
        end)
    end)
    donut:SetScript("OnLeave", function(self)
        self:SetScript("OnUpdate", nil)
        GameTooltip:Hide()
        ApplyBreakdownHighlight(panel, nil)
    end)
    panel.rows = {}
    return panel
end

local function GetBreakdownRow(panel, index)
    local row = panel.rows[index]
    if row then return row end
    row = CreateFrame("Frame", nil, panel)
    row:SetHeight(BD_ROW_HEIGHT)
    row:EnableMouse(true)
    row.highlight = row:CreateTexture(nil, "BACKGROUND")
    row.highlight:SetPoint("TOPLEFT", row, "TOPLEFT", -6, 0)
    row.highlight:SetPoint("BOTTOMRIGHT", row, "BOTTOMRIGHT", 6, 0)
    row.highlight:Hide()
    row.dot = row:CreateTexture(nil, "ARTWORK")
    row.dot:SetSize(8, 8)
    row.dot:SetPoint("LEFT", row, "LEFT", 0, 0)
    row.dot:SetTexture(BD_WHITE)
    row.dotMask = row:CreateMaskTexture()
    row.dotMask:SetAllPoints(row.dot)
    row.dotMask:SetTexture(BD_CIRCLE_MASK, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    row.dot:AddMaskTexture(row.dotMask)
    row.amount = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    row.amount:SetPoint("RIGHT", row, "RIGHT", 0, 0)
    row.amount:SetWidth(86)
    row.amount:SetJustifyH("RIGHT")
    row.percent = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    row.percent:SetPoint("RIGHT", row.amount, "LEFT", -8, 0)
    row.percent:SetWidth(36)
    row.percent:SetJustifyH("RIGHT")
    row.track = EnsureCapsuleFrame(row, "track")
    row.track:SetPoint("RIGHT", row.percent, "LEFT", -10, 0)
    row.track:SetSize(72, 4)
    row.fill = EnsureCapsuleFrame(row, "fill")
    row.fill:SetPoint("LEFT", row.track, "LEFT", 0, 0)
    row.fill:SetHeight(4)
    row.label = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    row.label:SetPoint("LEFT", row, "LEFT", 16, 0)
    row.label:SetPoint("RIGHT", row.track, "LEFT", -10, 0)
    row.label:SetJustifyH("LEFT")
    row.label:SetWordWrap(false)
    row:SetScript("OnEnter", function(self) ApplyBreakdownHighlight(panel, self.index) end)
    row:SetScript("OnLeave", function() ApplyBreakdownHighlight(panel, nil) end)
    panel.rows[index] = row
    return row
end

-- Draws the ring, center and rows for the hovered source (or none).
ApplyBreakdownHighlight = function(panel, index)
    panel.hoverIndex = index
    local t = lv.GetTheme()
    local entries = panel.entries or {}
    local track = t.modernInset or t.backgroundSolid
    local function UseMask(sliver, mask)
        if sliver.mask ~= mask then
            sliver:RemoveMaskTexture(sliver.mask)
            sliver:AddMaskTexture(mask)
            sliver.mask = mask
        end
    end
    for _, sliver in ipairs(panel.slivers) do
        local i = sliver.sourceIndex
        if #entries == 0 then
            sliver:SetVertexColor(track[1], track[2], track[3], 1)
            UseMask(sliver, panel.outerMask)
            sliver:Show()
        elseif i then
            local c = panel.colors[i]
            local dim = index and index ~= i
            sliver:SetVertexColor(c[1], c[2], c[3], dim and 0.3 or 1)
            UseMask(sliver, index == i and panel.hoverMask or panel.outerMask)
            sliver:Show()
        else
            sliver:Hide() -- the gap between two sources
        end
    end
    for i, row in ipairs(panel.rows) do
        row.highlight:SetShown(index == i and row:IsShown())
    end
    local entry = index and entries[index]
    if entry then
        local c = panel.colors[index]
        panel.centerValue:SetText(ProfitGold(entry.amount or 0) .. GOLD_G)
        panel.centerLabel:SetText(string.format("|cff%02x%02x%02x%s|r  %s", c[1] * 255, c[2] * 255, c[3] * 255,
            entry.label or entry.source or "", FormatProfitBreakdownShare(entry)))
    else
        panel.centerValue:SetText(ProfitGold(panel.total or 0) .. GOLD_G)
        panel.centerLabel:SetText(#entries == 0 and (panel.emptyLabel or "") or (panel.centerCaption or ""))
    end
end

local function RenderBreakdownSide(panel, cfg, width, t)
    local entries = cfg.entries or {}
    panel.entries, panel.total, panel.emptyLabel = entries, cfg.total or 0, cfg.emptyLabel
    panel.centerCaption = cfg.title
    panel.colors = BreakdownChartColors(entries)
    panel:SetBackdropColor(unpack(t.backgroundAlt))

    panel.title:SetText(cfg.title or "")
    SetProfitFont(panel.title, 13)
    panel.title:SetTextColor(unpack(t.textPrimary))
    panel.subtitle:SetText(cfg.subtitle or "")
    SetProfitFont(panel.subtitle, 11)
    panel.subtitle:SetTextColor(unpack(t.textMuted))
    SetProfitFont(panel.centerValue, 18)
    panel.centerValue:SetTextColor(unpack(t.textPrimary))
    SetProfitFont(panel.centerLabel, 11)
    panel.centerLabel:SetTextColor(unpack(t.textMuted))

    local holeColor = t.backgroundAlt
    panel.hole:SetVertexColor(holeColor[1], holeColor[2], holeColor[3], 1)

    -- Which source each sliver shows. At each boundary between two sources
    -- (including last-to-first at the top) two slivers are left out as a gap.
    local bounds, cumulative = {}, 0
    for i, entry in ipairs(entries) do
        cumulative = cumulative + (entry.share or 0)
        bounds[i] = cumulative
    end
    -- The gap is the sliver on each side of a boundary: boundary at sliver edge
    -- k hides slivers k and k + 1 (the top, edge 0, hides the last and first).
    local hidden = {}
    if #entries > 1 then
        hidden[BD_SLIVERS], hidden[1] = true, true
        for i = 1, #entries - 1 do
            local k = math.floor(bounds[i] * BD_SLIVERS + 0.5)
            if k >= 1 and k < BD_SLIVERS then
                hidden[k], hidden[k + 1] = true, true
            end
        end
    end
    for s, sliver in ipairs(panel.slivers) do
        local middle = (s - 0.5) / BD_SLIVERS
        local index = nil
        for i = 1, #entries do
            if middle <= bounds[i] + 1e-9 then index = i break end
        end
        if #entries > 0 and not index then index = #entries end
        if hidden[s] then index = nil end
        sliver.sourceIndex = index
    end

    local topAmount = entries[1] and entries[1].amount or 0
    local rowWidth = width - 28
    local inset = t.modernInset or t.backgroundSolid
    for i, entry in ipairs(entries) do
        local row = GetBreakdownRow(panel, i)
        row.index = i
        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", panel, "TOPLEFT", 14, -(BD_ROWS_TOP + (i - 1) * BD_ROW_HEIGHT))
        row:SetWidth(rowWidth)
        local c = panel.colors[i]
        row.dot:SetVertexColor(c[1], c[2], c[3], 1)
        row.label:SetText(entry.label or entry.source or UIText("LABEL_UNKNOWN"))
        SetProfitFont(row.label, 12)
        row.label:SetTextColor(unpack(t.textPrimary))
        row.percent:SetText(FormatProfitBreakdownShare(entry))
        SetProfitFont(row.percent, 11)
        row.percent:SetTextColor(unpack(t.textMuted))
        row.amount:SetText(ProfitGold(entry.amount or 0) .. GOLD_G)
        SetProfitFont(row.amount, 12)
        row.amount:SetTextColor(unpack(t.textPrimary))
        lv.SetCapsule(row.track, inset)
        local share = topAmount > 0 and (entry.amount or 0) / topAmount or 0
        -- A fill narrower than its height draws as a stray tick, so very small
        -- shares show the empty track.
        local fillWidth = 72 * share
        row.fill:SetWidth(math.max(6, fillWidth))
        lv.SetCapsule(row.fill, { c[1], c[2], c[3], 1 })
        row.fill:SetShown(fillWidth >= 3)
        local hover = t.buttonBgHover or t.backgroundAlt
        row.highlight:SetColorTexture(hover[1], hover[2], hover[3], 0.6)
        row:Show()
    end
    for i = #entries + 1, #panel.rows do panel.rows[i]:Hide() end
    ApplyBreakdownHighlight(panel, nil)
end

-- Shown in the Breakdown view in Modern; hidden with it by the other views.
function lv.RenderModernProfitBreakdown(frame, breakdown, cfgs)
    local container = frame.modernBreakdown
    if not container then
        container = BreakdownFlatFrame(frame.breakdownPanel)
        container:EnableMouse(true)
        container.tiles = {}
        for i = 1, 3 do
            local tile = BreakdownFlatFrame(container)
            tile.label = tile:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            tile.label:SetPoint("TOPLEFT", tile, "TOPLEFT", 12, -10)
            tile.value = tile:CreateFontString(nil, "OVERLAY", "GameFontHighlightLarge")
            tile.value:SetPoint("TOPLEFT", tile.label, "BOTTOMLEFT", 0, -5)
            container.tiles[i] = tile
        end
        container.sides = { CreateBreakdownSidePanel(container), CreateBreakdownSidePanel(container) }
        frame.modernBreakdown = container
    end
    local t = lv.GetTheme()
    local rows = math.max(BD_MIN_ROWS, #(cfgs[1].entries or {}), #(cfgs[2].entries or {}))
    local panelHeight = BD_ROWS_TOP + rows * BD_ROW_HEIGHT + 12
    local width = 892 - 36
    frame:SetSize(892, 62 + BD_PANEL_TOP + panelHeight + 18)

    -- Covers the base graph panel and summary line, in the window's color.
    container:ClearAllPoints()
    container:SetPoint("TOPLEFT", frame, "TOPLEFT", 18, -62)
    container:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -18, 8)
    container:SetFrameLevel((frame.summaryBox:GetFrameLevel() or 1) + 20)
    local bg = t.background
    container:SetBackdropColor(bg[1], bg[2], bg[3], 1)

    local income, expense = breakdown.totalIncome or 0, breakdown.totalExpense or 0
    local net = income - expense
    local tileData = {
        { UIText("LABEL_GAINED"), ProfitGold(income, true), PROFIT_GAIN },
        { UIText("LABEL_SPENT"), ProfitGold(-expense), PROFIT_LOSS },
        { UIText("LABEL_NET"), ProfitGold(net, true), net < 0 and PROFIT_LOSS or PROFIT_GAIN },
    }
    local tileWidth = (width - BD_GAP * 2) / 3
    for i, tile in ipairs(container.tiles) do
        tile:ClearAllPoints()
        tile:SetPoint("TOPLEFT", container, "TOPLEFT", (i - 1) * (tileWidth + BD_GAP), 0)
        tile:SetSize(tileWidth, BD_TILE_HEIGHT)
        tile:SetBackdropColor(unpack(t.backgroundAlt))
        SmallCapsLabel(tile.label, tileData[i][1])
        tile.value:SetText(tileData[i][2] .. GOLD_G)
        SetProfitFont(tile.value, 18)
        local c = tileData[i][3]
        tile.value:SetTextColor(c[1], c[2], c[3], 1)
    end

    local sideWidth = (width - BD_GAP) / 2
    for i, side in ipairs(container.sides) do
        side:ClearAllPoints()
        side:SetPoint("TOPLEFT", container, "TOPLEFT", (i - 1) * (sideWidth + BD_GAP), -BD_PANEL_TOP)
        side:SetSize(sideWidth, panelHeight)
        RenderBreakdownSide(side, cfgs[i], sideWidth, t)
    end
    container:Show()
end

-- Modern: a thin rounded scroll bar at the right of an earner list, shown only
-- when the list is longer than its panel. Mouse-wheel scrolling moves it.
local function UpdateEarnerScrollThumb(scrollFrame, contentHeight)
    local track, thumb = scrollFrame.modernTrack, scrollFrame.modernThumb
    if not track then
        track = scrollFrame:CreateTexture(nil, "OVERLAY")
        thumb = scrollFrame:CreateTexture(nil, "OVERLAY", nil, 1)
        scrollFrame.modernTrack, scrollFrame.modernThumb = track, thumb
        scrollFrame:HookScript("OnVerticalScroll", function(self)
            UpdateEarnerScrollThumb(self, self.modernContentHeight)
        end)
    end
    if contentHeight then scrollFrame.modernContentHeight = contentHeight end
    contentHeight = scrollFrame.modernContentHeight or 0
    local visible = scrollFrame:GetHeight() or 0
    local maxScroll = contentHeight - visible
    if visible <= 0 or maxScroll <= 1 then
        track:Hide()
        thumb:Hide()
        return
    end
    local t = lv.GetTheme()
    local inset = t.modernInset or t.backgroundSolid
    track:ClearAllPoints()
    track:SetPoint("TOPLEFT", scrollFrame, "TOPRIGHT", 6, 0)
    track:SetPoint("BOTTOMLEFT", scrollFrame, "BOTTOMRIGHT", 6, 0)
    track:SetWidth(3)
    track:SetColorTexture(inset[1], inset[2], inset[3], 1)
    track:Show()
    local thumbHeight = math.max(16, visible * visible / contentHeight)
    local scroll = math.max(0, math.min(maxScroll, scrollFrame:GetVerticalScroll() or 0))
    local offset = (visible - thumbHeight) * (scroll / maxScroll)
    local c = t.borderSecondary or t.textMuted
    thumb:ClearAllPoints()
    thumb:SetPoint("TOPLEFT", scrollFrame, "TOPRIGHT", 6, -offset)
    thumb:SetSize(3, thumbHeight)
    thumb:SetColorTexture(c[1], c[2], c[3], 1)
    thumb:Show()
end

local function PopulateTopEarnersList(pool, parent, scrollFrame, listContent, entries, period)
    for _, row in ipairs(pool) do
        row:Hide()
    end

    -- The lists hold only characters with a gain; say so when there are none.
    if not scrollFrame.emptyText then
        scrollFrame.emptyText = scrollFrame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        scrollFrame.emptyText:SetPoint("TOPLEFT", scrollFrame, "TOPLEFT", 0, -10)
        scrollFrame.emptyText:SetJustifyH("LEFT")
    end
    scrollFrame.emptyText:SetText(UIText("MSG_PROFIT_NO_INCOME", "No income recorded yet."))
    scrollFrame.emptyText:SetTextColor(unpack(lv.GetTheme().textMuted))
    scrollFrame.emptyText:SetShown(#(entries or {}) == 0)

    -- Mockup rows: rank, class stripe, name in class color with the realm in
    -- gray, the amount, and a share bar against the top earner. No boxes.
    local t = lv.GetTheme()
    local top = 0
    for _, entry in ipairs(entries or {}) do
        top = math.max(top, tonumber(entry.amount) or 0)
    end
    local width = math.max(1, scrollFrame:GetWidth())
    local yOffset = 0
    for index, entry in ipairs(entries or {}) do
        local row = GetProfitListRow(pool, parent, index)
        row:SetHeight(PROFIT_EARNER_ROW_HEIGHT)
        SetPanelFlat(row, { 0, 0, 0, 0 })
        row.name:Hide()
        row.gold:Hide()
        if not row.modernRank then
            row.modernRank = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            -- Wide enough for three-digit ranks (a 14px column cut "10" to "...").
            row.modernRank:SetPoint("TOPLEFT", row, "TOPLEFT", -6, -10)
            row.modernRank:SetWidth(26)
            row.modernRank:SetJustifyH("RIGHT")
            row.modernStripe = row:CreateTexture(nil, "ARTWORK")
            row.modernStripe:SetSize(3, 16)
            row.modernStripe:SetPoint("TOPLEFT", row, "TOPLEFT", 24, -8)
            row.modernName = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
            row.modernName:SetPoint("TOPLEFT", row, "TOPLEFT", 37, -9)
            row.modernName:SetJustifyH("LEFT")
            row.modernAmount = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
            row.modernAmount:SetPoint("TOPRIGHT", row, "TOPRIGHT", 0, -9)
            row.modernAmount:SetJustifyH("RIGHT")
            row.modernTrack = EnsureCapsuleFrame(row, "modernTrack")
            row.modernTrack:SetPoint("TOPLEFT", row, "TOPLEFT", 37, -29)
            row.modernTrack:SetPoint("RIGHT", row, "RIGHT", 0, 0)
            row.modernTrack:SetHeight(4)
            row.modernFill = EnsureCapsuleFrame(row, "modernFill")
            row.modernFill:SetPoint("TOPLEFT", row.modernTrack, "TOPLEFT", 0, 0)
            row.modernFill:SetHeight(4)
        end
        local charData = GetCharacterRecord(entry.charKey)
        local color = { 1, 1, 1 }
        if charData and charData.class and C_ClassColor and C_ClassColor.GetClassColor then
            local classColor = C_ClassColor.GetClassColor(charData.class)
            if classColor then color = { classColor.r, classColor.g, classColor.b } end
        end
        local name, realm = tostring(entry.charKey or ""):match("^([^-]+)%-(.+)$")
        if not name or lv.GetCharacterName then
            name, realm = GetCharacterDisplayName(entry.charKey), nil
        end
        row.modernRank:SetText(tostring(index))
        row.modernRank:SetTextColor(unpack(t.textMuted))
        row.modernStripe:SetColorTexture(color[1], color[2], color[3], 1)
        row.modernName:SetText(string.format("|cff%02x%02x%02x%s|r%s", color[1] * 255, color[2] * 255, color[3] * 255,
            name, realm and (" |cff8c97a3" .. realm .. "|r") or ""))
        local amount = tonumber(entry.amount) or 0
        row.modernAmount:SetText(ProfitGold(amount) .. GOLD_G)
        if amount < 0 then
            row.modernAmount:SetTextColor(unpack(PROFIT_LOSS))
        else
            row.modernAmount:SetTextColor(unpack(t.textPrimary))
        end
        lv.SetCapsule(row.modernTrack, t.modernInset or t.backgroundSolid)
        local share = (top > 0 and amount > 0) and (amount / top) or 0
        local trackWidth = width - 37
        if share > 0 then
            row.modernFill:SetWidth(math.max(4, trackWidth * share))
            lv.SetCapsule(row.modernFill, { color[1], color[2], color[3], 0.7 })
            row.modernFill:Show()
        else
            row.modernFill:Hide()
        end
        for _, part in ipairs({ row.modernRank, row.modernStripe, row.modernName, row.modernAmount, row.modernTrack }) do
            part:Show()
        end
        row:EnableMouse(true)
        row:SetScript("OnMouseUp", function()
            ShowProfitDetail(period, entry.charKey)
        end)
        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, -yOffset)
        row:SetPoint("RIGHT", parent, "RIGHT", 0, 0)
        row:Show()
        yOffset = yOffset + PROFIT_EARNER_ROW_HEIGHT
    end
    listContent:SetHeight(math.max(1, yOffset))
    listContent:SetWidth(width)
    scrollFrame:SetVerticalScroll(0)
    UpdateEarnerScrollThumb(scrollFrame, yOffset)
end

local function ApplyProfitLayout(snapshot)
    local t = lv.GetTheme()
    local cards = goldUI.summaryCards
    local listPanels = { goldUI.weeklyListPanel, goldUI.monthlyListPanel }
    local listTitles = { goldUI.earnersTitle, goldUI.monthlyEarnersTitle }
    local listSubtitles = { goldUI.earnersSubtitle, goldUI.monthlyEarnersSubtitle }
    local listScrolls = { goldUI.weeklyListScroll, goldUI.monthlyListScroll }
    local listContents = { goldUI.weeklyListContent, goldUI.monthlyListContent }
    local history, breakdown = goldUI.warbandHistoryBtn, goldUI.warbandBreakdownBtn

    -- Keep the Profit area's own position in step while the Profit tab is open.
    if GoldBox:IsShown() then
        GoldBox:ClearAllPoints()
        GoldBox:SetPoint("TOPLEFT", LVWindow, "TOPLEFT", 24, -68)
        GoldBox:SetPoint("BOTTOMRIGHT", LVWindow, "BOTTOMRIGHT", -24, 20)
    end

    -- Content straight on the window, flat panels.
    local panelColor = t.dataBoxBg
    GoldBox:SetBackdropColor(0, 0, 0, 0)
    GoldBox:SetBackdropBorderColor(0, 0, 0, 0)
    if GoldBox.lvBorderStyleInner then GoldBox.lvBorderStyleInner:Hide() end

    -- Title row: "Profit" with its one-line description, WoW Tokens at the right.
    goldUI.pageTitle:ClearAllPoints()
    goldUI.pageTitle:SetPoint("TOPLEFT", GoldBox, "TOPLEFT", 0, 0)
    SetProfitFont(goldUI.pageTitle, 20)
    goldUI.pageTitle:SetTextColor(unpack(t.textPrimary))
    SetProfitFont(goldUI.pageSubtitle, 12)
    goldUI.pageSubtitle:SetTextColor(unpack(t.textMuted))
    local tokenCount = lv.GetCurrentMonthWowTokenPurchaseCount and lv.GetCurrentMonthWowTokenPurchaseCount() or 0
    SmallCapsLabel(goldUI.tokenTitle, UIText("TITLE_PROFIT_WOW_TOKENS_THIS_MONTH", "WoW Tokens This Month"))
    goldUI.tokenTitle:ClearAllPoints()
    goldUI.tokenTitle:SetPoint("LEFT", goldUI.tokenCard, "LEFT", 14, 0)
    goldUI.tokenValue:SetText(tostring(tokenCount))
    SetProfitFont(goldUI.tokenValue, 18)
    goldUI.tokenValue:SetTextColor(unpack(t.textPrimary))
    goldUI.tokenValue:ClearAllPoints()
    goldUI.tokenValue:SetPoint("RIGHT", goldUI.tokenCard, "RIGHT", -14, 0)
    goldUI.tokenCard:ClearAllPoints()
    goldUI.tokenCard:SetPoint("TOPRIGHT", GoldBox, "TOPRIGHT", 0, -2)
    goldUI.tokenCard:SetSize(math.ceil((goldUI.tokenTitle:GetStringWidth() or 120) + (goldUI.tokenValue:GetStringWidth() or 10)) + 40, 34)
    -- A pill, like the status pills: no box, a rounded capsule.
    SetPanelFlat(goldUI.tokenCard, { 0, 0, 0, 0 })
    lv.SetCapsule(goldUI.tokenCard, panelColor)
    goldUI.tokenCard:SetShown(not lv.IsForever) -- no WoW Token tracking on Forever

    -- Three profit cards: label, whose profit, net value, daily bars, period, links.
    local charKey = GetCurrentProfitCharKey()
    local charName = GetCharacterDisplayName(charKey)
    local cardData = {
        weekly = { who = charName, series = BuildWeeklyProfitGraphSeries(charKey), slots = 7, gap = 6, span = UIText("LABEL_PROFIT_THIS_RESET", "This reset") },
        monthly = { who = charName, series = BuildMonthlyProfitGraphSeries(charKey), slots = 31, gap = 2, span = UIText("LABEL_PROFIT_THIS_MONTH", "This month") },
        warband = { who = UIText("LABEL_ALL_CHARACTERS", "All characters"), series = BuildWarbandProfitGraphSeries(), slots = 7, gap = 6, span = UIText("LABEL_PROFIT_THIS_RESET", "This reset") },
    }
    local summaries = {
        weekly = snapshot and snapshot.currentWeekly,
        monthly = snapshot and snapshot.currentMonthly,
        warband = snapshot and snapshot.warbandWeekly,
    }
    for i, card in ipairs(cards) do
        local key = card.cardKey
        local data = cardData[key]
        EnsureModernCardParts(card)
        card:ClearAllPoints()
        card:SetSize(PROFIT_CARD_WIDTH, PROFIT_CARD_HEIGHT)
        if i == 1 then
            card:SetPoint("TOPLEFT", GoldBox, "TOPLEFT", 0, PROFIT_CARDS_TOP)
        else
            card:SetPoint("LEFT", cards[i - 1], "RIGHT", 16, 0)
        end
        SetPanelFlat(card, panelColor)
        SmallCapsLabel(card.title, UIText(card.titleKey, card.titleFallback))
        card.title:ClearAllPoints()
        card.title:SetPoint("TOPLEFT", card, "TOPLEFT", 14, -12)
        SetProfitFont(card.modernWho, 11)
        card.modernWho:SetText(data.who)
        card.modernWho:SetTextColor(unpack(t.textMuted))
        local net = summaries[key] and tonumber(summaries[key].net) or 0
        card.value:SetFontObject("GameFontHighlightLarge")
        SetProfitFont(card.value, 22)
        card.value:ClearAllPoints()
        card.value:SetPoint("TOPLEFT", card, "TOPLEFT", 14, -28)
        card.value:SetJustifyH("LEFT")
        card.value:SetText(ProfitGold(net, true) .. GOLD_G)
        if net > 0 then
            card.value:SetTextColor(unpack(PROFIT_GAIN))
        elseif net < 0 then
            card.value:SetTextColor(unpack(PROFIT_LOSS))
        else
            card.value:SetTextColor(unpack(t.textPrimary))
        end
        local base = t.backgroundAlt
        card.modernChart.baseline:SetColorTexture(base[1], base[2], base[3], 1)
        DrawProfitChart(card.modernChart, SeriesValues(data.series), data.slots, data.gap)
        SetProfitFont(card.modernSpan, 11)
        card.modernSpan:SetText(data.span)
        card.modernSpan:SetTextColor(unpack(t.textMuted))
        SetModernCardPartsShown(card, true)

        if key == "warband" then
            -- History and Breakdown become links in the warband card's footer.
            for _, button in ipairs({ history, breakdown }) do
                button:SetFrameLevel(card:GetFrameLevel() + 5)
                button.Text:SetFontObject("GameFontHighlightSmall")
            end
            breakdown:ClearAllPoints()
            SizeLinkToText(breakdown, UIText("LINK_PROFIT_BREAKDOWN", "Breakdown"))
            breakdown:SetHeight(16)
            breakdown:SetPoint("BOTTOMRIGHT", card, "BOTTOMRIGHT", -14, 10)
            history:ClearAllPoints()
            SizeLinkToText(history, UIText("LINK_PROFIT_HISTORY", "History"))
            history:SetHeight(16)
            history:SetPoint("RIGHT", breakdown, "LEFT", -14, 0)
            history:SetShown(not lv.IsForever) -- Warband Bank history is Retail only
        else
            if not card.modernLink then
                card.modernLink = CreateProfitLink(card, function()
                    ShowProfitDetail(card.cardKey, GetCurrentProfitCharKey())
                end)
                card.modernLink:SetPoint("BOTTOMRIGHT", card, "BOTTOMRIGHT", -14, 10)
            end
            SizeLinkToText(card.modernLink, UIText("LINK_PROFIT_LEDGER", "Ledger"))
            card.modernLink:SetFrameLevel(card:GetFrameLevel() + 5)
            card.modernLink:Show()
        end
    end

    -- Warband goals: title and description, then one row per goal with a wide
    -- rounded progress track, the amounts, the percent and an outline button.
    goldUI.goalPanel:ClearAllPoints()
    goldUI.goalPanel:SetSize(PROFIT_CONTENT_WIDTH, PROFIT_GOALS_HEIGHT)
    goldUI.goalPanel:SetPoint("TOPLEFT", GoldBox, "TOPLEFT", 0, PROFIT_GOALS_TOP)
    SetPanelFlat(goldUI.goalPanel, panelColor)
    goldUI.goalTitle:ClearAllPoints()
    goldUI.goalTitle:SetPoint("TOPLEFT", goldUI.goalPanel, "TOPLEFT", 14, -12)
    SetProfitFont(goldUI.goalTitle, 15)
    goldUI.goalTitle:SetTextColor(unpack(t.textPrimary))
    goldUI.goalSubtitle:ClearAllPoints()
    goldUI.goalSubtitle:SetPoint("TOPRIGHT", goldUI.goalPanel, "TOPRIGHT", -14, -14)
    goldUI.goalSubtitle:SetText(UIText("TEXT_PROFIT_GOALS_SUBTITLE"))
    SetProfitFont(goldUI.goalSubtitle, 11)
    goldUI.goalSubtitle:SetTextColor(unpack(t.textMuted))
    goldUI.goalSubtitle:Show()
    local rowWidth = PROFIT_CONTENT_WIDTH - 28
    local trackLeft, amountWidth, percentWidth, buttonWidth = 124, 170, 40, 56
    local trackWidth = rowWidth - trackLeft - 14 - amountWidth - 14 - percentWidth - 14 - buttonWidth - 14
    local goalY = { week = -44, month = -74 }
    for period, row in pairs(goldUI.goalRows) do
        row:ClearAllPoints()
        row:SetSize(rowWidth, 26)
        row:SetPoint("TOPLEFT", goldUI.goalPanel, "TOPLEFT", 14, goalY[period])
        SetProfitFont(row.label, 12)
        row.label:SetWidth(110)
        row.label:SetTextColor(unpack(t.textPrimary))
        row.button:SetSize(buttonWidth, 24)
        ApplyPillButton(row.button)
        row.percent:ClearAllPoints()
        row.percent:SetPoint("RIGHT", row, "RIGHT", -(buttonWidth + 14), 0)
        row.percent:SetWidth(percentWidth)
        row.percent:SetJustifyH("RIGHT")
        row.status:ClearAllPoints()
        row.status:SetPoint("RIGHT", row, "RIGHT", -(buttonWidth + 14 + percentWidth + 14), 0)
        row.status:SetWidth(amountWidth)
        row.status:SetJustifyH("RIGHT")
        row.barBg:Hide()
        row.barFill:Hide()
        local track = EnsureCapsuleFrame(row, "modernTrack")
        track:ClearAllPoints()
        track:SetPoint("LEFT", row, "LEFT", trackLeft, 0)
        track:SetSize(trackWidth, 8)
        lv.SetCapsule(track, t.modernInset or t.backgroundSolid)
        track:Show()
        local fill = EnsureCapsuleFrame(row, "modernFill")
        fill:ClearAllPoints()
        fill:SetPoint("LEFT", track, "LEFT", 0, 0)
        fill:SetHeight(8)
        local progress = row.modernProgress
        local goal = progress and tonumber(progress.goal) or 0
        local percent = progress and math.max(0, math.min(1, tonumber(progress.percent) or 0)) or 0
        if goal > 0 then
            row.status:SetText(string.format("%s / %s%s", ProfitGold(progress.current or 0), ProfitGold(goal), GOLD_G))
            row.status:SetTextColor(unpack(t.textPrimary))
            row.percent:SetText(string.format("%d%%", math.floor(percent * 100 + 0.5)))
        else
            row.status:SetText(UIText("MSG_PROFIT_GOAL_NOT_SET"))
            row.status:SetTextColor(unpack(t.textMuted))
            row.percent:SetText("–")
        end
        SetProfitFont(row.status, 12)
        SetProfitFont(row.percent, 12)
        row.percent:SetTextColor(unpack(t.textSecondary))
        if goal > 0 and percent > 0 then
            fill:SetWidth(math.max(8, trackWidth * percent))
            local met = progress and progress.met
            lv.SetCapsule(fill, met and PROFIT_GAIN or t.textGold)
            fill:Show()
        else
            fill:Hide()
        end
    end

    -- Top earners: two flat panels, title and total in the header line.
    local totals = {
        snapshot and snapshot.weeklyTopEarners or {},
        snapshot and snapshot.monthlyTopEarners or {},
    }
    for i, panel in ipairs(listPanels) do
        panel:ClearAllPoints()
        panel:SetSize(PROFIT_LIST_WIDTH, PROFIT_LIST_HEIGHT)
        if i == 1 then
            panel:SetPoint("TOPLEFT", GoldBox, "TOPLEFT", 0, PROFIT_LISTS_TOP)
        else
            panel:SetPoint("TOPRIGHT", GoldBox, "TOPRIGHT", 0, PROFIT_LISTS_TOP)
        end
        SetPanelFlat(panel, panelColor)
        listTitles[i]:ClearAllPoints()
        listTitles[i]:SetPoint("TOPLEFT", panel, "TOPLEFT", 14, -12)
        SetProfitFont(listTitles[i], 15)
        listTitles[i]:SetTextColor(unpack(t.textPrimary))
        listSubtitles[i]:Hide()
        if not panel.modernTotal then
            panel.modernTotal = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            panel.modernTotal:SetPoint("TOPRIGHT", panel, "TOPRIGHT", -14, -14)
            panel.modernTotal:SetJustifyH("RIGHT")
        end
        local sum = 0
        for _, entry in ipairs(totals[i]) do sum = sum + (tonumber(entry.amount) or 0) end
        SetProfitFont(panel.modernTotal, 11)
        panel.modernTotal:SetText(string.format(UIText("TEXT_PROFIT_LIST_TOTAL_FMT", "%s total"), ProfitGold(sum) .. "g"))
        panel.modernTotal:SetTextColor(unpack(t.textMuted))
        panel.modernTotal:Show()
        listScrolls[i]:ClearAllPoints()
        listScrolls[i]:SetPoint("TOPLEFT", panel, "TOPLEFT", 14, -38)
        listScrolls[i]:SetPoint("BOTTOMRIGHT", panel, "BOTTOMRIGHT", -14, 8)
        listContents[i]:SetWidth(PROFIT_LIST_WIDTH - 28)
    end
end
lv.ApplyProfitLayout = ApplyProfitLayout

-- Opening the Profit view draws it in the current style straight away.
GoldBox:HookScript("OnShow", function()
    if lv.UpdateProfitDisplays then lv.UpdateProfitDisplays() end
end)

function lv.UpdateProfitDisplays()
    if not (goldUI and lv.GetProfitDashboardSnapshot) then return end
    local snapshot = lv.GetProfitDashboardSnapshot(GetCurrentProfitCharKey())
    local weeklySummary = snapshot.currentWeekly
    local monthlySummary = snapshot.currentMonthly
    local warbandSummary = snapshot.warbandWeekly
    local weeklyGoalProgress = BuildGoalProgressFromSummary("week", snapshot.warbandWeekly)
    local monthlyGoalProgress = BuildGoalProgressFromSummary("month", snapshot.warbandMonthly)
    local weeklyTopEarners = snapshot.weeklyTopEarners
    local monthlyTopEarners = snapshot.monthlyTopEarners
    local tokenText = string.format(UIText("TEXT_PROFIT_TOKENS_THIS_MONTH_FMT", "Tokens This Month: %d"), snapshot.tokenCount or 0)
    local theme = lv.GetTheme and lv.GetTheme() or nil

    UpdateSummaryCard(goldUI.weeklyCard, weeklySummary, "weekly")
    UpdateSummaryCard(goldUI.monthlyCard, monthlySummary, "monthly")
    UpdateSummaryCard(goldUI.warbandCard, warbandSummary, "warband")
    if goldUI.tokenValue then
        goldUI.tokenValue:SetText(tokenText or "")
        if theme then
            goldUI.tokenValue:SetTextColor(unpack(theme.textPrimary))
        end
    end

    -- The cards have their own Ledger / History / Breakdown links, so the card
    -- itself does nothing when clicked.

    goldUI.warbandBreakdownBtn:EnableMouse(true)
    goldUI.warbandBreakdownBtn:SetScript("OnClick", ShowWarbandProfitBreakdown)
    goldUI.warbandBreakdownBtn:Show()

    UpdateProfitGoalRow(goldUI.goalRows.week, weeklyGoalProgress)
    UpdateProfitGoalRow(goldUI.goalRows.month, monthlyGoalProgress)

    -- Lay out for the current style before filling the lists (they size their
    -- rows from the list width).
    ApplyProfitLayout(snapshot)

    PopulateTopEarnersList(lv.earnRows, goldUI.weeklyListContent, goldUI.weeklyListScroll, goldUI.weeklyListContent, weeklyTopEarners, "weekly")
    PopulateTopEarnersList(lv.monthlyEarnRows, goldUI.monthlyListContent, goldUI.monthlyListScroll, goldUI.monthlyListContent, monthlyTopEarners, "monthly")

    if lv.ProfitGraphWindow and lv.ProfitGraphWindow:IsShown() then
        lv.RefreshOpenProfitWindow()
    end
end


function lv.UpdateTrackingDisplays()
    if not LiteVaultDB or not LiteVaultDB[lv.PLAYER_KEY] then return end
    local data = LiteVaultDB[lv.PLAYER_KEY]
    local cCol = C_ClassColor.GetClassColor(data.class or "WARRIOR")
    weeklyUI.title:SetText(string.format(L["LABEL_WEEKLY_QUESTS"], "|c" .. cCol:GenerateHexColor() .. UnitName("player") .. "|r"))

    data.weeklyQuests = data.weeklyQuests or {}
    local questList = GetCurrentWeeklyQuestList()
    UpdateWeeklyWarningLayout(BuildWeeklyWarningText())
    RenderWeeklyQuestRows(data, questList)

    if lv.IsProfitViewVisible and lv.IsProfitViewVisible() then
        lv.UpdateProfitDisplays()
    end
end

function lv.UpdateProfitLocalizationText()
    if type(goldUI) ~= "table" then
        return
    end
    if not (goldUI.title and goldUI.warbandTitle and goldUI.earnersTitle) then
        return
    end

    goldUI.title:SetText(L["LABEL_WEEKLY_PROFIT"])
    goldUI.warbandTitle:SetText(L["LABEL_WARBAND_PROFIT"])
    if goldUI.warbandHistoryBtn and goldUI.warbandHistoryBtn.Text then
        goldUI.warbandHistoryBtn.Text:SetText(UIText("BUTTON_WARBAND_BANK_HISTORY"))
    end
    if goldUI.warbandBreakdownBtn and goldUI.warbandBreakdownBtn.Text then
        goldUI.warbandBreakdownBtn.Text:SetText(UIText("BUTTON_WARBAND_PROFIT_BREAKDOWN"))
    end
    if goldUI.goalTitle then
        goldUI.goalTitle:SetText(UIText("LABEL_PROFIT_GOALS"))
    end
    if goldUI.goalSubtitle then
        goldUI.goalSubtitle:SetText(UIText("TEXT_PROFIT_GOALS_SUBTITLE"))
    end
    if goldUI.goalRows and goldUI.goalRows.week and goldUI.goalRows.week.label then
        goldUI.goalRows.week.label:SetText(UIText("LABEL_WEEKLY_GOAL"))
    end
    if goldUI.goalRows and goldUI.goalRows.month and goldUI.goalRows.month.label then
        goldUI.goalRows.month.label:SetText(UIText("LABEL_MONTHLY_GOAL"))
    end
    if goldUI.pageTitle then
        goldUI.pageTitle:SetText(UIText("BUTTON_PROFIT"))
    end
    if goldUI.pageSubtitle then
        goldUI.pageSubtitle:SetText(UIText("TEXT_PROFIT_SUBTITLE"))
    end
    if goldUI.tokenTitle then
        goldUI.tokenTitle:SetText(UIText("TITLE_PROFIT_WOW_TOKENS_THIS_MONTH", "WoW Tokens This Month"))
    end
    if goldUI.monthlyTitle then
        goldUI.monthlyTitle:SetText((L["LABEL_MONTHLY_PROFIT"] ~= "LABEL_MONTHLY_PROFIT") and L["LABEL_MONTHLY_PROFIT"] or "Monthly Profit")
    end
    if goldUI.warbandTitle then
        goldUI.warbandTitle:SetText(UIText("LABEL_WARBAND_WEEKLY_PROFIT"))
    end
    goldUI.earnersTitle:SetText((L["LABEL_TOP_WEEKLY_EARNERS"] ~= "LABEL_TOP_WEEKLY_EARNERS") and L["LABEL_TOP_WEEKLY_EARNERS"] or "Top Weekly Earners")
    if goldUI.earnersSubtitle then
        goldUI.earnersSubtitle:SetText(UIText("TEXT_TOP_WEEKLY_EARNERS_SUBTITLE"))
    end
    if goldUI.monthlyEarnersTitle then
        goldUI.monthlyEarnersTitle:SetText((L["LABEL_TOP_MONTHLY_EARNERS"] ~= "LABEL_TOP_MONTHLY_EARNERS") and L["LABEL_TOP_MONTHLY_EARNERS"] or "Top Monthly Earners")
    end
    if goldUI.monthlyEarnersSubtitle then
        goldUI.monthlyEarnersSubtitle:SetText(UIText("TEXT_TOP_MONTHLY_EARNERS_SUBTITLE"))
    end
end
