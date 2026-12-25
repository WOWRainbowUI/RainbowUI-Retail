-- Forever/UpdateAlert.lua - says in chat when another player has a newer LiteVault.
-- Copies of LiteVault tell each other their version number, and nothing else,
-- through the addon channel of the guild and the group.
local addonName, lv = ...

local PREFIX = "LiteVaultForever"
local LOGIN_DELAY, GROUP_DELAY = 10, 3
local REPLY_PAUSE = 60 -- seconds between two answers on one channel

local TEXTS = {
    enUS = "A newer version of LiteVault (%s) is available. You have %s.",
    deDE = "Eine neuere Version von LiteVault (%s) ist verfügbar. Du hast %s.",
    frFR = "Une version plus récente de LiteVault (%s) est disponible. Vous avez la %s.",
    esES = "Hay una versión más reciente de LiteVault (%s). Tienes la %s.",
    ptBR = "Há uma versão mais recente do LiteVault (%s). Você tem a %s.",
    ruRU = "Доступна новая версия LiteVault (%s). У вас установлена %s.",
    zhCN = "LiteVault 有新版本（%s）可用。你的版本是 %s。",
    zhTW = "LiteVault 有新版本（%s）可用。你的版本是 %s。",
    koKR = "LiteVault 새 버전(%s)이 있습니다. 현재 버전은 %s입니다.",
}
for locale, data in pairs(lv.LocaleData or {}) do data.MSG_UPDATE_AVAILABLE = TEXTS[locale] or TEXTS.enUS end
if lv.ReloadLocales then lv.ReloadLocales() end

-- ============================================================
-- VERSION NUMBERS
-- The game's version, then LiteVault's own number: 1.60.1 < 1.60.1.1 < 1.60.1.2.
-- ============================================================

local function Parse(version)
    if type(version) ~= "string" or #version > 15 then return nil end
    local a, b, c, own = version:match("^(%d+)%.(%d+)%.(%d+)%.?(%d*)$")
    if not a then return nil end
    return { tonumber(a), tonumber(b), tonumber(c), tonumber(own) or 0 }
end

-- Below 0 when a is older than b, 0 when equal, above 0 when newer.
local function Compare(a, b, parts)
    for i = 1, parts or 4 do
        if a[i] ~= b[i] then return a[i] - b[i] end
    end
    return 0
end

local ownText = lv.GetAddonVersion()
local own = Parse(ownText)

-- What other players send can be anything. A LiteVault made for a later game
-- version than the one running cannot be real.
local function IsBelievable(version)
    local game = Parse((GetBuildInfo()))
    return version[4] < 100 and (not game or Compare(version, game, 3) <= 0)
end

-- ============================================================
-- MESSAGES
-- ============================================================

local function Send(channel)
    -- The game refuses these at times, such as during some fights. Nothing is lost.
    pcall(C_ChatInfo.SendAddonMessage, PREFIX, ownText, channel)
end

local function SendToGroup()
    if LE_PARTY_CATEGORY_INSTANCE and IsInGroup(LE_PARTY_CATEGORY_INSTANCE) then
        Send("INSTANCE_CHAT")
    elseif IsInRaid() then
        Send("RAID")
    elseif IsInGroup() then
        Send("PARTY")
    end
end

local announced -- the newest version already shown in chat
local answering, lastAnswer = {}, {} -- by channel

local ANSWER_CHANNELS = { GUILD = true, PARTY = true, RAID = true, INSTANCE_CHAT = true }

local function OnVersion(text, channel)
    local version = Parse(text)
    if not (version and ANSWER_CHANNELS[channel] and IsBelievable(version)) then return end
    local difference = Compare(version, own)
    if difference >= 0 then
        answering[channel] = nil -- this player has told the channel already
        if difference > 0 and (not announced or Compare(version, announced) > 0) then
            announced = version
            print("|cff9933ffLiteVault:|r " .. string.format(lv.L["MSG_UPDATE_AVAILABLE"], text, ownText))
        end
    elseif not answering[channel] and GetTime() - (lastAnswer[channel] or -REPLY_PAUSE) >= REPLY_PAUSE then
        -- An older copy: answer after a random wait, so that a whole guild does not.
        local token = {}
        answering[channel] = token
        C_Timer.After(math.random(2, 10), function()
            if answering[channel] ~= token then return end
            answering[channel], lastAnswer[channel] = nil, GetTime()
            Send(channel)
        end)
    end
end

if own and C_ChatInfo and C_ChatInfo.SendAddonMessage then
    C_ChatInfo.RegisterAddonMessagePrefix(PREFIX)
    local frame = CreateFrame("Frame")
    for _, event in ipairs({ "PLAYER_LOGIN", "GROUP_JOINED", "CHAT_MSG_ADDON" }) do frame:RegisterEvent(event) end
    frame:SetScript("OnEvent", function(_, event, prefix, text, channel)
        if event == "CHAT_MSG_ADDON" then
            if issecretvalue and (issecretvalue(prefix) or issecretvalue(text) or issecretvalue(channel)) then return end
            if prefix == PREFIX then OnVersion(text, channel) end
        elseif event == "GROUP_JOINED" then
            C_Timer.After(GROUP_DELAY, SendToGroup)
        else
            C_Timer.After(LOGIN_DELAY, function()
                if IsInGuild() then Send("GUILD") end
                SendToGroup()
            end)
        end
    end)
end
