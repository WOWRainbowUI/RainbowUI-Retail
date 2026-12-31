-- GoldTracker/AltMail.lua - gold mailed between the player's own characters is a
-- transfer, not profit. Shared by Retail and WoW Forever; loaded before GoldTracker.lua,
-- which asks MatchMoneyChange about each money change. A transfer is recorded under its
-- own source ("altTransfer"), which no profit total counts; postage stays a mail expense.
local addonName, lv = ...

lv.AltMail = lv.AltMail or {}
local M = lv.AltMail

local POSTAGE, MAX_POSTAGE = 30, 30 * 12 -- copper for each attachment, and for the most of them
local TAKE_SECONDS = 30                  -- for the server to deliver gold taken from a mail
local SEND_SECONDS = 120                 -- the game may first ask the player to confirm
local MAIL_LIFETIME = 31 * 86400

local taken = {}    -- mail money on its way: { index, amount (negative for cash on delivery), at }
local sent          -- the last mail sent: { money, own, at }
local sendMoney = 0

local function IsSecret(value)
    return issecretvalue ~= nil and issecretvalue(value)
end

local function IsPostage(copper)
    return copper >= 0 and copper <= MAX_POSTAGE and copper % POSTAGE == 0
end

-- ============================================================
-- WHOSE NAME IS IT
-- ============================================================

local function OtherCharacters(visit)
    for charKey, data in pairs(LiteVaultDB or {}) do
        if type(data) == "table" and data.class and data.class ~= "Bank" and charKey ~= lv.PLAYER_KEY
            and not (data.region and lv.REGION and data.region ~= lv.REGION) and visit(charKey, data) then
            return true
        end
    end
    return false
end

local function PlainRealm(realm)
    return ((realm or ""):lower():gsub("[%s%-']", ""))
end

-- Retail: "Name" on the player's own realm, else "Name-Realm" with the realm's spaces left out.
local function IsOwnRetailName(who)
    local name, realm = who:match("^([^%-]+)%-(.+)$")
    name, realm = (name or who):lower(), PlainRealm(realm or (GetRealmName and GetRealmName()))
    return OtherCharacters(function(charKey)
        local ownName, ownRealm = tostring(charKey):match("^([^%-]+)%-(.+)$")
        return ownName and ownName:lower() == name and PlainRealm(ownRealm) == realm
    end)
end

-- Whether a character mailed exactly this much to another own character lately.
local function HasSent(charKey, amount)
    local history = LiteVaultDB.goldHistory
    for _, tx in ipairs(history and history.transactions or {}) do
        if (tx.timestamp or 0) < time() - MAIL_LIFETIME then return false end
        if tx.charKey == charKey and tx.source == "altTransfer" and tx.amount == -amount then return true end
    end
    return false
end

-- Forever: "First Last" or "First-Last", maybe with "-Server" after it. Other players can
-- have the same first name, so that alone counts only if that character sent this amount.
local function IsOwnForeverName(who, amount)
    who = who:lower():gsub("%-", " ")
    return OtherCharacters(function(charKey, data)
        if not data.name then return false end
        local first = data.name:lower():gsub("%-", " ")
        if data.surname then
            local full = first .. " " .. data.surname:lower():gsub("%-", " ")
            if who == full or who:sub(1, #full + 1) == full .. " " then return true end
        end
        return who == first and amount ~= nil and HasSent(charKey, amount)
    end)
end

-- amount: copper received from this name, or nil when sending to it.
function M.IsOwnCharacter(who, amount)
    if IsSecret(who) or type(who) ~= "string" then return false end
    who = who:match("^%s*(.-)%s*$")
    if who == "" then return false end
    if lv.IsForever then return IsOwnForeverName(who, amount) end
    return IsOwnRetailName(who)
end

-- ============================================================
-- WHAT THE PLAYER DOES AT THE MAILBOX
-- ============================================================

local function OnTake(index)
    if not (index and GetInboxHeaderInfo) then return end
    local _, _, sender, _, money, cod = GetInboxHeaderInfo(index)
    if IsSecret(money) or IsSecret(cod) then return end
    money, cod = tonumber(money) or 0, tonumber(cod) or 0
    local amount = money > 0 and money or -cod
    if amount == 0 or not M.IsOwnCharacter(sender, amount > 0 and amount or nil) then return end
    for i = #taken, 1, -1 do -- the same mail clicked again
        if taken[i].index == index and taken[i].amount == amount then table.remove(taken, i) end
    end
    taken[#taken + 1] = { index = index, amount = amount, at = GetTime() }
end

if hooksecurefunc then
    for _, name in ipairs({ "TakeInboxMoney", "AutoLootMailItem", "TakeInboxItem" }) do
        if _G[name] then hooksecurefunc(name, OnTake) end
    end
    if SetSendMailMoney then
        hooksecurefunc("SetSendMailMoney", function(copper) sendMoney = tonumber(copper) or 0 end)
    end
    if SendMail then
        hooksecurefunc("SendMail", function(recipient)
            sent = { money = sendMoney, own = sendMoney > 0 and M.IsOwnCharacter(recipient), at = GetTime() }
        end)
    end
end

local events = CreateFrame("Frame")
events:RegisterEvent("MAIL_SHOW")
events:RegisterEvent("MAIL_FAILED")
events:SetScript("OnEvent", function(_, event)
    sent = nil
    if event == "MAIL_SHOW" then taken = {} end
end)

-- ============================================================
-- MONEY CHANGES
-- ============================================================

-- The part of a money change that is postage (0 or negative) when the rest is a transfer
-- between the player's own characters; nil when it is not one. Forgets the mail it matched.
function M.MatchMoneyChange(diff)
    local now = GetTime()
    for i = #taken, 1, -1 do
        if now - taken[i].at > TAKE_SECONDS then table.remove(taken, i) end
    end
    if sent and now - sent.at > SEND_SECONDS then sent = nil end

    local total = 0
    for i, mail in ipairs(taken) do
        if mail.amount == diff then
            table.remove(taken, i)
            return 0
        end
        total = total + mail.amount
    end
    if #taken > 1 and total == diff then -- several mails in one money change
        taken = {}
        return 0
    end
    if diff < 0 and sent and sent.own and IsPostage(-diff - sent.money) then
        local postage = diff + sent.money
        sent = nil
        return postage
    end
    return nil
end

-- ============================================================
-- HISTORY FROM BEFORE THIS FILE
-- ============================================================

-- Runs once. Mail was saved without a name, so a transfer is recognized by its two ends:
-- one character's mail expense is another's later mail income plus postage. Amounts that
-- postage alone could explain are left as they are.
function M.RepairHistory(storage)
    if storage.altMailRepaired then return end
    storage.altMailRepaired = true
    local transactions = storage.transactions
    local mails = {}
    for i, tx in ipairs(transactions) do
        if type(tx) == "table" and tx.source == "mail" and tx.charKey and tonumber(tx.amount) and tonumber(tx.timestamp) then
            mails[#mails + 1] = { tx = tx, index = i }
        end
    end
    local postage = {}
    for i = #mails, 1, -1 do -- newest first in the history, so this is oldest first
        local received = mails[i].tx
        if received.amount > MAX_POSTAGE and received.source == "mail" then
            local best
            for _, mail in ipairs(mails) do
                local tx = mail.tx
                local age, extra = received.timestamp - tx.timestamp, -tx.amount - received.amount
                if tx.source == "mail" and tx.charKey ~= received.charKey and age >= 0 and age <= MAIL_LIFETIME
                    and extra > 0 and IsPostage(extra) and not (best and best.tx.timestamp >= tx.timestamp) then
                    best = mail
                end
            end
            if best then
                local fee = {}
                for key, value in pairs(best.tx) do fee[key] = value end
                fee.amount = best.tx.amount + received.amount
                fee.flags = { generatedSplit = true }
                postage[#postage + 1] = { index = best.index, tx = fee }
                best.tx.amount = -received.amount
                best.tx.source, received.source = "altTransfer", "altTransfer"
            end
        end
    end
    -- Each postage goes right after its mail; from the end, so the indexes stay right.
    table.sort(postage, function(a, b) return a.index > b.index end)
    for _, fee in ipairs(postage) do table.insert(transactions, fee.index + 1, fee.tx) end
end
