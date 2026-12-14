--=====================================================================================
-- RGX-Framework | RGXLoot
-- Loot and currency acquisition event library for any RGX-Framework addon.
--
-- Usage:
--   local Loot = RGX:GetLoot()
--
--   -- Fire once per bag update for the first newly acquired item of any quality
--   Loot:OnItemLooted(function(bag, slot, quality) ... end)
--
--   -- Fire when a Rare+ quality item appears in bags (quality >= 3)
--   Loot:OnRareLoot(function(bag, slot, quality) ... end)
--
--   -- Fire when a newly acquired item is a recipe (Enum.ItemClass.Recipe)
--   Loot:OnRecipeLooted(function(bag, slot, quality, itemID) ... end)
--
--   -- Fire when a tracked currency quantity increases
--   Loot:OnCurrencyGained(function(currencyID, gained, newAmount) ... end)
--
-- Item quality thresholds (Enum.ItemQuality):
--   Poor=0  Common=1  Uncommon=2  Rare=3  Epic=4  Legendary=5
--
-- All callbacks fire-and-forget; multiple addons can register independently.
-- Errors in callbacks are caught and do not break other callbacks.
--=====================================================================================

local addonName, RGX = ...

local Loot = {}

-- ── State ─────────────────────────────────────────────────────────────────────

Loot._eventsInit      = false
Loot._onItemLooted    = {}
Loot._onRareLoot      = {}
Loot._onRecipeLooted  = {}
Loot._seenNewItems    = {}
Loot._onCurrencyGained = {}
Loot._currencyCache   = {}

local RARE_QUALITY_THRESHOLD = 3

-- ── Callback helpers ──────────────────────────────────────────────────────────

local StartItems, StopItems, StartCurrency, StopCurrency

local function AddCb(list, fn, start, stop)
    if type(fn) ~= "function" then return nil end
    table.insert(list, fn)
    start()
    local disposed = false
    return function()
        if disposed then return end
        disposed = true
        for i = #list, 1, -1 do
            if list[i] == fn then
                table.remove(list, i)
                break
            end
        end
        if #list == 0 then stop() end
    end
end

local function Fire(list, ...)
    for _, fn in ipairs(list) do
        local ok, err = pcall(fn, ...)
        if not ok then RGX:Debug("[RGXLoot] Callback error: " .. tostring(err)) end
    end
end

-- ── Public callback registration ─────────────────────────────────────────────

-- Fired once per bag update for the first newly acquired item of any quality.
-- "Looted" means it newly arrived in the bags (drops, vendors, mail and crafting all count).
-- fn(bag, slot, quality)   quality may be nil on clients that do not report it
function Loot:OnItemLooted(fn)     return AddCb(self._onItemLooted,     fn, StartItems, StopItems) end

-- Fired when a new Rare+ item appears in bags.
-- fn(bag, slot, quality)
function Loot:OnRareLoot(fn)       return AddCb(self._onRareLoot,       fn, StartItems, StopItems) end

-- Fired when a newly acquired item's class is Recipe. This is independent of
-- the first generic item reported for the same bag update, so a recipe never
-- gets lost behind another item in the stack.
-- fn(bag, slot, quality, itemID)
function Loot:OnRecipeLooted(fn)   return AddCb(self._onRecipeLooted,   fn, StartItems, StopItems) end

-- Fired when a tracked currency quantity increases.
-- fn(currencyID, gained, newAmount)
function Loot:OnCurrencyGained(fn) return AddCb(self._onCurrencyGained, fn, StartCurrency, StopCurrency) end

-- ── Internal helpers ──────────────────────────────────────────────────────────

local function LastEquippedBag()
    -- Some clients define BagIndex.ReagentBag without an equipped reagent slot.
    if NUM_TOTAL_EQUIPPED_BAG_SLOTS then return NUM_TOTAL_EQUIPPED_BAG_SLOTS end
    local inventory = Constants and Constants.InventoryConstants
    return (NUM_BAG_SLOTS or (inventory and inventory.NumBagSlots) or 4)
        + (NUM_REAGENTBAG_SLOTS or (inventory and inventory.NumReagentBagSlots) or 0)
end

local function ReadItemGUID(scan, bag, slot)
    -- Reuse one location across flagged slots. An item can move during a scan.
    if scan.location and type(scan.location.SetBagAndSlot) == "function" then
        scan.location:SetBagAndSlot(bag, slot)
    else
        scan.location = ItemLocation:CreateFromBagAndSlot(bag, slot)
    end
    return C_Item.GetItemGUID(scan.location)
end

local function IsNewAcquisition(scan, bag, slot)
    local key = bag .. ":" .. slot
    local previous = Loot._seenNewItems[key]
    if C_Item and type(C_Item.GetItemGUID) == "function"
        and ItemLocation and type(ItemLocation.CreateFromBagAndSlot) == "function" then
        local ok, guid = pcall(ReadItemGUID, scan, bag, slot)
        if ok and type(guid) == "string" and RGX.API.CanAccessValue(guid) and guid ~= "" then
            -- A slot first reported without an identity must not fire again
            -- merely because its GUID became readable while still flagged.
            local seen = scan.guids[guid] or previous == true
            scan.guids[guid] = true
            scan[key] = guid
            return not seen
        end
    end

    -- Without an instance identity, re-arm only when the new flag clears.
    scan[key] = previous or true
    return previous == nil
end

local function ItemQuality(bag, slot)
    if C_Container and C_Container.GetContainerItemInfo then
        local info = C_Container.GetContainerItemInfo(bag, slot)
        return info and info.quality
    elseif GetContainerItemInfo then
        local _, _, q = GetContainerItemInfo(bag, slot)
        return q
    end
end

-- Item identity comes from the bag slot, never localized item-name text.
-- Forever 1.60.1.71139 (forever@d9c22e32cb24), ItemDocumentation.lua:659-678:
-- GetItemInfoInstant returns classID as its sixth value. The Forever API dump
-- (forever@bac27281b3ee, LuaEnum.lua:4653-4674) defines ItemClass.Recipe = 9.
local function RecipeItemID(bag, slot)
    if not (C_Item and type(C_Item.GetItemInfoInstant) == "function") then return nil end
    local itemID, itemLink
    if C_Container and C_Container.GetContainerItemInfo then
        local info = C_Container.GetContainerItemInfo(bag, slot)
        itemID = info and info.itemID
        itemLink = info and info.hyperlink
    elseif type(GetContainerItemLink) == "function" then
        itemLink = GetContainerItemLink(bag, slot)
    end
    if not itemID and not itemLink then return nil end
    local resolvedID, _, _, _, _, classID = C_Item.GetItemInfoInstant(itemLink or itemID)
    local recipeClass = Enum and Enum.ItemClass and Enum.ItemClass.Recipe or 9
    if classID == recipeClass then return resolvedID or itemID end
    return nil
end

-- C_NewItems keeps an item flagged new until the player clears it, so a later bag update
-- still sees it. Keep instance history across moves and glow resets, but only
-- carry slot fallbacks forward while flagged. Neither survives a UI reload.
local function ScanBagsForNewLoot()
    local numBags = LastEquippedBag()
    local stillNew = {}
    local first, rare, recipe

    stillNew.guids = Loot._seenNewItems.guids or {}
    for bag = 0, numBags do
        local numSlots = 0
        if C_Container and C_Container.GetContainerNumSlots then
            numSlots = C_Container.GetContainerNumSlots(bag) or 0
        elseif GetContainerNumSlots then
            numSlots = GetContainerNumSlots(bag) or 0
        end

        for slot = 1, numSlots do
            local isNew = C_NewItems and C_NewItems.IsNewItem and C_NewItems.IsNewItem(bag, slot)
            if isNew then
                if IsNewAcquisition(stillNew, bag, slot) then
                    local quality = ItemQuality(bag, slot)
                    first = first or { bag, slot, quality }
                    if not rare and quality and quality >= RARE_QUALITY_THRESHOLD then
                        rare = { bag, slot, quality }
                    end
                    if not recipe then
                        local itemID = RecipeItemID(bag, slot)
                        if itemID then recipe = { bag, slot, quality, itemID } end
                    end
                end
            end
        end
    end

    Loot._seenNewItems = stillNew
    -- One notification per bag update is enough for each callback list.
    if first then Fire(Loot._onItemLooted, first[1], first[2], first[3]) end
    if rare then Fire(Loot._onRareLoot, rare[1], rare[2], rare[3]) end
    if recipe then Fire(Loot._onRecipeLooted, recipe[1], recipe[2], recipe[3], recipe[4]) end
end

-- ── Framework event wiring ────────────────────────────────────────────────────

StartItems = function()
    if Loot._itemsWatching then return end
    Loot._itemsWatching = true
    RGX:RegisterEvent("BAG_NEW_ITEMS_UPDATED", function()
        ScanBagsForNewLoot()
    end, "RGXLoot_Items")
end

StopItems = function()
    RGX:UnregisterEvent("BAG_NEW_ITEMS_UPDATED", "RGXLoot_Items")
    Loot._itemsWatching = false
    Loot._seenNewItems = {}
end

StartCurrency = function()
    if Loot._currencyWatching then return end
    Loot._currencyWatching = true
    RGX:RegisterEvent("CURRENCY_DISPLAY_UPDATE", function(_, currencyID, quantity, quantityChange)
        if not currencyID then return end

        local newAmount
        if type(quantity) == "number" then
            newAmount = quantity
        else
            local info = C_CurrencyInfo and C_CurrencyInfo.GetCurrencyInfo and C_CurrencyInfo.GetCurrencyInfo(currencyID)
            newAmount = (info and info.quantity) or 0
        end

        local oldAmount = Loot._currencyCache[currencyID]
        Loot._currencyCache[currencyID] = newAmount

        if type(quantityChange) == "number" and quantityChange > 0 then
            Fire(Loot._onCurrencyGained, currencyID, quantityChange, newAmount)
        elseif oldAmount ~= nil and newAmount > oldAmount then
            Fire(Loot._onCurrencyGained, currencyID, newAmount - oldAmount, newAmount)
        end
    end, "RGXLoot_Currency")
end

StopCurrency = function()
    RGX:UnregisterEvent("CURRENCY_DISPLAY_UPDATE", "RGXLoot_Currency")
    Loot._currencyWatching = false
    Loot._currencyCache = {}
end

-- Explicit legacy callers still acquire the groups they subscribed to.
function Loot:Init()
    if #self._onItemLooted > 0 or #self._onRareLoot > 0 or #self._onRecipeLooted > 0 then StartItems() end
    if #self._onCurrencyGained > 0 then StartCurrency() end
end
-- ── Wire into framework ───────────────────────────────────────────────────────

_G.RGXLoot = Loot
RGX:RegisterModule("loot", Loot, { category = "game" })
