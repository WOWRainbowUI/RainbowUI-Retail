-- Forever/Items.lua - saves the current character's bags, bank, worn gear and
-- stats on WoW Forever, in the form Retail's Bags and Gear windows (Bags.lua and
-- Gear.lua) read. On Retail, Core.lua does this.
local addonName, lv = ...

local function CurrentRecord()
    local db = lv.PLAYER_KEY and LiteVaultDB[lv.PLAYER_KEY]
    return type(db) == "table" and db or nil
end

-- ============================================================
-- BAGS AND BANK
-- ============================================================

-- Adds a container's items to the list; returns its size and used slots.
local function ReadContainer(containerID, items)
    local size, used = C_Container.GetContainerNumSlots(containerID) or 0, 0
    for slot = 1, size do
        local info = C_Container.GetContainerItemInfo(containerID, slot)
        if info then
            used = used + 1
            items[#items + 1] = { name = info.itemName, count = info.stackCount, icon = info.iconFileID,
                quality = info.quality, link = info.hyperlink }
        end
    end
    return size, used
end

local function ReadContainers(containerIDs)
    local items, total, used = {}, 0, 0
    for _, containerID in ipairs(containerIDs) do
        local size, filled = ReadContainer(containerID, items)
        total, used = total + size, used + filled
    end
    return items, total, used
end

local BagIndex = Enum and Enum.BagIndex or {}
local BAGS = { 0, 1, 2, 3, 4 }
if BagIndex.ReagentBag then BAGS[#BAGS + 1] = BagIndex.ReagentBag end
local KEYRING = KEYRING_CONTAINER or BagIndex.Keyring

-- The bank's own slots are container 6; the bank bags follow.
local BANK = {}
for i = 1, 9 do BANK[i] = BagIndex["CharacterBankTab_" .. i] end
if #BANK == 0 then BANK = { 6, 7, 8, 9, 10, 11 } end

function lv.ScanBags()
    local db = CurrentRecord()
    if not db then return end
    local items, total, used = ReadContainers(BAGS)
    if total == 0 then return end -- still loading: keep what was saved
    -- Keys are listed last, without counting the keyring's slots as bag space.
    if KEYRING then ReadContainer(KEYRING, items) end
    db.bags, db.bagTotalSlots, db.bagUsedSlots, db.bagLastScanned = items, total, used, time()
end

-- Only possible while the bank is open.
function lv.ScanBank()
    local db = CurrentRecord()
    if not db then return end
    local items, total, used = ReadContainers(BANK)
    if total == 0 then return end
    db.bank, db.bankTotalSlots, db.bankUsedSlots, db.bankLastScanned = items, total, used, time()
end

-- ============================================================
-- GEAR AND STATS
-- ============================================================

local GEAR_SLOTS = { 1, 2, 3, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18 } -- 18: ranged weapon, wand or relic

function lv.ScanGear()
    local db = CurrentRecord()
    if not db then return end
    local gear = {}
    for _, slotID in ipairs(GEAR_SLOTS) do
        local link = GetInventoryItemLink("player", slotID)
        if link then
            local itemLevel = C_Item.GetDetailedItemLevelInfo and C_Item.GetDetailedItemLevelInfo(link)
            gear[#gear + 1] = { slotID = slotID, link = link, itemID = C_Item.GetItemInfoInstant(link),
                icon = GetInventoryItemTexture("player", slotID), quality = GetInventoryItemQuality("player", slotID),
                itemLevel = itemLevel }
        end
    end
    db.gear, db.gearLastScanned = gear, time()
end

-- The client can hide numbers from addons during combat.
local function Readable(value)
    if issecretvalue and issecretvalue(value) then return nil end
    return type(value) == "number" and value or nil
end

function lv.ScanStats()
    local db = CurrentRecord()
    if not db then return end
    local stats = {}
    for i = 1, 6 do
        local value
        if i == 6 then value = select(2, UnitArmor("player")) else value = select(2, UnitStat("player", i)) end
        stats[i] = Readable(value)
        if not stats[i] then return end -- hidden: keep the saved ones
    end
    db.stats = stats
end

local STAT_NAMES = { "Strength", "Agility", "Stamina", "Intellect", "Spirit" }

-- The stat rows of the Gear window. Forever's gear is about these, so they take
-- the place of Retail's crit, haste, mastery and versatility.
function lv.GetForeverStatRows(db)
    if not db.stats then return nil end
    local rows = {}
    for i, value in ipairs(db.stats) do
        local label = i == 6 and (ARMOR or "Armor") or _G["SPELL_STAT" .. i .. "_NAME"] or STAT_NAMES[i]
        rows[i] = { label = label, percent = BreakUpLargeNumbers(value) }
    end
    return rows
end

-- ============================================================
-- EVENTS
-- Looting or changing a whole set raises many events; they share one scan.
-- ============================================================

local bankOpen, queued = false, false

local function Scan()
    queued = false
    lv.ScanBags()
    lv.ScanGear()
    lv.ScanStats()
    if bankOpen then lv.ScanBank() end
    lv.RefreshBagPanelForCurrentChar(lv.PLAYER_KEY)
    lv.RefreshGearPanelForCurrentChar(lv.PLAYER_KEY)
    lv.RefreshCharacterOverlays() -- the numbers on the game's character window
end

local events = CreateFrame("Frame")
for _, event in ipairs({ "PLAYER_ENTERING_WORLD", "BAG_UPDATE_DELAYED", "PLAYER_EQUIPMENT_CHANGED", "PLAYER_LEVEL_UP",
    "PLAYER_AVG_ITEM_LEVEL_UPDATE", "BANKFRAME_OPENED", "BANKFRAME_CLOSED", "PLAYERBANKSLOTS_CHANGED", "PLAYERBANKBAGSLOTS_CHANGED" }) do
    pcall(events.RegisterEvent, events, event)
end
events:SetScript("OnEvent", function(_, event)
    if event == "BANKFRAME_CLOSED" then
        bankOpen = false
        return
    end
    if event == "BANKFRAME_OPENED" then bankOpen = true end
    if queued then return end
    queued = true
    C_Timer.After(0.3, Scan)
end)
