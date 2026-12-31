local addonName, lv = ...

-- When the character levels up, a banner shows its portrait, name, new level and
-- how long that level took, over its class painting and between two statues of its
-- faction: gryphons for the Alliance, wyverns for the Horde. As the game's own fanfare fades, a voice of its race
-- and gender says one of the game's "congratulations" lines.
-- Shared by Retail and WoW Forever. The switch and Test button are in Options
-- (List.lua); LiteVaultDB.disableLevelUpVoice turns off both voice and banner.
-- A screenshot is taken too, with its own switch: LiteVaultDB.disableLevelUpScreenshot.
-- An emote can tell players nearby ("Dragon reached level 12 in 12 min (LiteVault)"). Other
-- players see it, so it is on by default only on Forever; LiteVaultDB.enableLevelUpEmote
-- is the player's own choice, nil until they use the switch.

lv.LevelUpVoice = lv.LevelUpVoice or {}
local M = lv.LevelUpVoice

-- The game's level-up fanfare lasts 4.36 seconds on both games, but is
-- loudest for the first 2. The voice starts as it drops; at 1 it was not heard.
local VOICE_DELAY = 2
-- Seconds the banner fades in, stays and fades out. It outlasts the longest line (2.3).
local FADE_IN, HOLD, FADE_OUT = 0.4, 7, 1.2
-- The screenshot waits until the banner has fully faded in.
local SCREENSHOT_DELAY = 1

-- Sound file IDs by UnitRace's file name (with "_DEMONHUNTER" for that class's
-- own voices), then by UnitSex: 2 = male, 3 = female. From the game's table for
-- the /congratulate emote (EmotesTextSound), builds 1.60.1.71619 and
-- 12.1.7.71586. The files are part of the game; none come with LiteVault.
local VOICES = {
    Human = { [2] = { 540703, 540676, 540712 }, [3] = { 540654, 540640, 540655 } },
    Orc = { [2] = { 541396, 541401, 541423 }, [3] = { 541317, 541358, 541332 } },
    Dwarf = { [2] = { 540065, 540058, 540039, 540042, 540063 }, [3] = { 539981, 539994, 539965, 540008 } },
    NightElf = { [2] = { 541085, 541103, 541136 }, [3] = { 541045, 541031, 541033 } },
    Scourge = { [2] = { 542747, 542775, 542735 }, [3] = { 542684, 542694, 542724, 542726 } },
    Tauren = { [2] = { 543038, 543070, 543027 }, [3] = { 542997, 542981, 542995 } },
    Gnome = { [2] = { 540476, 540501, 540512 }, [3] = { 540432, 540449, 540420, 540415 } },
    Troll = { [2] = { 543307, 543291, 543336 }, [3] = { 543273, 543233, 543243 } },
    Skyborne = { [2] = { 7997833, 7997836 }, [3] = { 7997839, 7997842 } },
    BloodElf = { [2] = { 539179, 539400, 539356 }, [3] = { 539399, 539286, 539175 } },
    Draenei = { [2] = { 539486, 539661, 539716 }, [3] = { 539720, 539497, 539676 } },
    Goblin = { [2] = { 542005, 541935, 542000 }, [3] = { 541735, 541819, 541781 } },
    Worgen = { [2] = { 542228, 542281, 542227 }, [3] = { 542028, 542030, 542042 } },
    Pandaren = { [2] = { 630068, 630070, 630072 }, [3] = { 636417, 636419, 636421 } },
    BloodElf_DEMONHUNTER = { [2] = { 1306477, 1306478, 1306479 }, [3] = { 1284733, 1284734, 1284735 } },
    NightElf_DEMONHUNTER = { [2] = { 1304873, 1304874, 1304875 }, [3] = { 1304577, 1304578, 1304579 } },
    VoidElf = { [2] = { 1732995, 1732996, 1732997 }, [3] = { 1732617, 1732618, 1732619 } },
    HighmountainTauren = { [2] = { 1730742, 1730743, 1730744 }, [3] = { 1730368, 1730369, 1730370 } },
    LightforgedDraenei = { [2] = { 1731490, 1731491, 1731492 }, [3] = { 1731116, 1731117, 1731118 } },
    Nightborne = { [2] = { 1732238, 1732239, 1732240 }, [3] = { 1731864, 1731865, 1731866 } },
    DarkIronDwarf = { [2] = { 1902486, 1902484, 1902485 }, [3] = { 1901973, 1901972, 1901971 } },
    MagharOrc = { [2] = { 1951234, 1951236, 1951238 }, [3] = { 1951233, 1951235, 1951237 } },
    KulTiran = { [2] = { 2531810, 2531809, 2531808 }, [3] = { 2531539, 2531540, 2531541 } },
    ZandalariTroll = { [2] = { 1903528, 1903527, 1903526 }, [3] = { 1902997, 1902998, 1902999 } },
    Mechagnome = { [2] = { 3107137, 3107138, 3107139 }, [3] = { 3107606, 3107607, 3107608 } },
    Vulpera = { [2] = { 3106672, 3106673, 3106674 }, [3] = { 3106207, 3106208, 3106209 } },
    Dracthyr = { [2] = { 4758433, 4758434, 4758435 }, [3] = { 4758719, 4758720, 4758721 } },
    EarthenDwarf = { [2] = { 5705988, 5715388, 5715459 }, [3] = { 5705985, 5715385, 5715456 } },
    Harronir = { [2] = { 7325076, 7325078, 7325080 }, [3] = { 7325075, 7325077, 7325079 } },
}
M.VOICES = VOICES

-- The game cannot play a file louder than it was recorded, and these recordings
-- differ by some 17 decibels, most far quieter than the level-up fanfare. So a
-- quiet line plays as several copies at once (two are 6 dB louder than one). Copies
-- for each line, from its measured loudness, to come out near the fanfare's;
-- lines not listed need two.
local COPIES = {}
for count, clips in pairs({
    [1] = { 539179, 539286, 539356, 539400, 539486, 539497, 539661, 539676, 539720 },
    [3] = { 539981, 540042, 540432, 540476, 540501, 540654, 540712, 541031, 541103, 541819, 542000, 542281,
        542995, 542997, 543233, 543243, 543291, 543307, 630068, 630070, 630072, 636417, 636419, 1304577,
        1304578, 1304873, 1306477, 1306478, 1730368, 1730744, 1731116, 1731117, 1731490, 1731491, 1731492,
        1731865, 1732618, 1732995, 1732997, 1901971, 1901972, 1902997, 1903527, 2531539, 2531808, 2531809,
        3106207, 3106208, 3106209, 3106672, 3107137, 3107139, 3107606, 3107607, 3107608, 4758720, 7325076,
        7325078 },
    [4] = { 540058, 540063, 540415, 540449, 540512, 540676, 540703, 541033, 541045, 541317, 541401, 541935,
        542684, 542694, 542724, 543273, 543336, 1304579, 1304874, 1304875 },
    [5] = { 540065, 540640, 541085, 541332, 541358, 541396, 542005, 542726, 542735, 542747, 542775, 542981,
        543038, 543070 },
    [6] = { 540420, 541136, 541423, 543027 },
}) do
    for _, clip in ipairs(clips) do COPIES[clip] = count end
end

local L = lv.L
local bags = {}           -- clip list -> { left = clips not yet played, last = clip }

-- Random, but every line plays once before any repeats, and never twice in a row.
local function NextClip(clips)
    local bag = bags[clips]
    if not bag then
        bag = { left = {} }
        bags[clips] = bag
    end
    local fresh = #bag.left == 0
    if fresh then
        for i, clip in ipairs(clips) do bag.left[i] = clip end
    end
    local pick = math.random(#bag.left)
    if fresh and #bag.left > 1 and bag.left[pick] == bag.last then
        pick = pick % #bag.left + 1
    end
    bag.last = table.remove(bag.left, pick)
    return bag.last
end

function M.GetClips()
    local _, race = UnitRace("player")
    local _, class = UnitClass("player")
    if not race then return nil end
    local voices = VOICES[race .. "_" .. tostring(class)] or VOICES[race]
    return voices and voices[UnitSex("player")]
end

function M.PlayVoice()
    local clips = M.GetClips()
    if not clips then return end
    local clip = NextClip(clips)
    -- At a high master volume the copies would add up past full scale and
    -- distort, and one is loud enough there: 6 fit at 15%, 2 at 50%, 1 at 100%.
    local master = tonumber((GetCVar("Sound_MasterVolume"))) or 1
    local fit = math.max(1, math.floor(1 / math.max(master, 0.01) + 0.001))
    for _ = 1, math.min(COPIES[clip] or 2, fit) do PlaySoundFile(clip, "Master") end
end

-- ---------------------------------------------------------------------------
-- Time played: the game sends it at login; from then on LiteVault counts
-- ---------------------------------------------------------------------------

-- Seconds played in all and at this level, as of the time `at`; nil until known.
local clock

local function PlayedNow()
    if not clock then return nil end
    local since = math.max(0, time() - clock.at)
    return clock.total and clock.total + since, clock.level + since
end

local function PlayerRecord()
    local db = LiteVaultDB and lv.PLAYER_KEY and LiteVaultDB[lv.PLAYER_KEY]
    return type(db) == "table" and db or nil
end

-- The game's own wording for a length of time, never in seconds.
local function Duration(seconds)
    return SecondsToTime(math.max(60, seconds), true)
end

function M.IsEmoteEnabled()
    local choice = LiteVaultDB and LiteVaultDB.enableLevelUpEmote
    if choice == nil then return lv.IsForever and true or false end
    return choice
end

-- The game lets an addon send an emote only while it handles a real key press or
-- click (seen on Forever: ADDON_ACTION_BLOCKED when sent from the level-up itself).
-- So the emote waits for the player's next one, and is dropped after this many seconds.
local EMOTE_WAIT = 60
local waitingEmote -- { text, time it was made }
local keys = CreateFrame("Frame", nil, UIParent)
keys:Hide() -- shown, and so hearing keys, only while an emote waits

local function SendWaitingEmote()
    if not waitingEmote then return end
    if time() - waitingEmote.at <= EMOTE_WAIT and M.IsEmoteEnabled() then
        -- Retail blocks addon chat during some fights: try again at the next press.
        if C_ChatInfo and C_ChatInfo.InChatMessagingLockdown and C_ChatInfo.InChatMessagingLockdown() then return end
        local send = C_ChatInfo and C_ChatInfo.SendChatMessage or SendChatMessage
        local text = waitingEmote.text
        waitingEmote = nil
        if send then send(text, "EMOTE") end
    end
    waitingEmote = nil
    -- Not at once: the key still has to reach the game.
    C_Timer.After(0, function() if not waitingEmote then keys:Hide() end end)
end

-- Without this setting the frame would swallow every key. It cannot be changed in
-- combat, so it is set once here; if that is not possible, only clicks send the emote.
if keys.SetPropagateKeyboardInput and not InCombatLockdown() then
    keys:SetPropagateKeyboardInput(true)
    keys:SetScript("OnKeyDown", SendWaitingEmote)
end
WorldFrame:HookScript("OnMouseDown", SendWaitingEmote)

-- The emote needs its own wording: the game's lengths of time can hold "|4" plural
-- codes, which it refuses in a chat message.
local function EmoteText(level, took)
    local minutes = math.max(1, math.floor(took / 60))
    local length = minutes < 60 and L["TEXT_EMOTE_MINUTES_FMT"]:format(minutes)
        or L["TEXT_EMOTE_HOURS_MINUTES_FMT"]:format(math.floor(minutes / 60), minutes % 60)
    return L["TEXT_LEVEL_UP_EMOTE_FMT"]:format(level, length) .. " (LiteVault)"
end

local function QueueEmote(level, took)
    if not took then return end
    waitingEmote = { text = EmoteText(level, took), at = time() }
    keys:Show()
end

-- Forever characters have last names, which LiteVault already keeps.
local function CharacterName()
    return lv.IsForever and lv.PLAYER_KEY and lv.GetCharacterName(lv.PLAYER_KEY) or (UnitName("player"))
end

-- ---------------------------------------------------------------------------
-- Banner: all of its art is part of both games
-- ---------------------------------------------------------------------------

local WIDTH, HEIGHT = 560, 150
-- The part of the class painting shown (0 to 1): the figure on its right side.
local LEFT, RIGHT, TOP, BOTTOM = 0.31, 0.99, 0.025, 0.405
local EDGES = { { 0, 0 }, { 0.22, 1 }, { 0.78, 1 }, { 1, 0 } } -- both ends fade out
local banner

-- One layer across the banner whose opacity runs through the given stops, each
-- { place from 0 to 1, opacity }. A texture blends only two, so one for each gap.
local function AddLayer(sublevel, stops, shade, setTexture)
    for i = 1, #stops - 1 do
        local from, to = stops[i], stops[i + 1]
        local part = banner:CreateTexture(nil, "BACKGROUND", nil, sublevel)
        part:SetPoint("TOPLEFT", banner, "TOPLEFT", WIDTH * from[1], 0)
        part:SetSize(WIDTH * (to[1] - from[1]), HEIGHT)
        setTexture(part, from[1], to[1])
        part:SetGradient("HORIZONTAL", CreateColor(shade, shade, shade, from[2]), CreateColor(shade, shade, shade, to[2]))
    end
end

local function AddArt(atlas, layer, sublevel, width, height, x, y)
    local art = banner:CreateTexture(nil, layer, nil, sublevel)
    art:SetAtlas(atlas)
    art:SetSize(width, height)
    art:SetPoint("CENTER", banner, "LEFT", x, y)
    return art
end

local function AddText(font, r, g, b)
    local text = banner:CreateFontString(nil, "OVERLAY", font)
    text:SetWidth(300)
    text:SetWordWrap(false)
    text:SetTextColor(r, g, b)
    return text
end

local function AddFade(group, order, from, to, delay, duration)
    local alpha = group:CreateAnimation("Alpha")
    alpha:SetOrder(order)
    alpha:SetFromAlpha(from)
    alpha:SetToAlpha(to)
    alpha:SetStartDelay(delay)
    alpha:SetDuration(duration)
end

local function BuildBanner()
    banner = CreateFrame("Frame", nil, UIParent)
    M.banner = banner
    banner:SetSize(WIDTH, HEIGHT)
    -- Over the game's own level-up message (418 wide, at least 72 high, top at -190,
    -- strata HIGH), which it covers.
    banner:SetPoint("TOP", UIParent, "TOP", 0, -178)
    banner:SetFrameStrata("DIALOG")
    banner:EnableMouse(false)

    local function Solid(part) part:SetColorTexture(1, 1, 1, 1) end
    AddLayer(-8, EDGES, 0.03, Solid)
    local _, class = UnitClass("player")
    local info = lv.GetClassPainting and lv.GetClassPainting(class)
    if info then
        local left, width = info.leftTexCoord, info.rightTexCoord - info.leftTexCoord
        local top, height = info.topTexCoord, info.bottomTexCoord - info.topTexCoord
        AddLayer(-7, EDGES, 1, function(part, from, to)
            part:SetTexture(info.file)
            part:SetTexCoord(left + width * (LEFT + (RIGHT - LEFT) * from), left + width * (LEFT + (RIGHT - LEFT) * to),
                top + height * TOP, top + height * BOTTOM)
        end)
    end
    -- Darker behind the portrait and texts.
    AddLayer(-6, { { 0, 0 }, { 0.22, 0.6 }, { 0.6, 0.45 }, { 0.85, 0 } }, 0, Solid)

    AddArt("levelup-glow-gold", "BACKGROUND", -5, 260, 115, 307, -17):SetBlendMode("ADD")
    AddArt("levelup-bar-gold", "BORDER", 0, 520, 7, WIDTH / 2, HEIGHT / 2)
    AddArt("levelup-bar-gold", "BORDER", 0, 520, 7, WIDTH / 2, -HEIGHT / 2)

    local rays = AddArt("LegendaryToast-OrangeStarglow", "BORDER", 1, 220, 220, 106, 0)
    rays:SetBlendMode("ADD")
    banner.spin = rays:CreateAnimationGroup()
    banner.spin:SetLooping("REPEAT")
    local turn = banner.spin:CreateAnimation("Rotation")
    turn:SetDegrees(-360)
    turn:SetDuration(40)

    banner.statues = {}
    for _, side in ipairs({ "left", "right" }) do
        for copy = 1, 2 do
            local statue = banner:CreateTexture(nil, "BORDER", nil, 1 + copy)
            if copy == 2 then statue:SetBlendMode("ADD") end
            table.insert(banner.statues, { art = statue, side = side, copy = copy })
        end
    end

    banner.face = banner:CreateTexture(nil, "ARTWORK")
    banner.face:SetSize(88, 88)
    banner.face:SetPoint("CENTER", banner, "LEFT", 106, 0)
    local mask = banner:CreateMaskTexture()
    mask:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    mask:SetAllPoints(banner.face)
    banner.face:AddMaskTexture(mask)
    local ring = AddArt("covenantchoice-celebration-content-ring", "ARTWORK", 1, 112, 112, 106, 0)
    ring:SetDesaturated(true)
    ring:SetVertexColor(1, 0.8, 0.35)

    banner.name = AddText("GameFontNormalLarge", 1, 0.82, 0)
    banner.level = AddText("GameFont_Gigantic", 1, 0.94, 0.75)
    banner.detail = AddText("GameFontHighlight", 0.87, 0.89, 0.92)
    banner.took = AddText("GameFontHighlight", 1, 0.82, 0)
    banner.total = AddText("GameFontHighlight", 0.87, 0.89, 0.92)

    banner.show = banner:CreateAnimationGroup()
    AddFade(banner.show, 1, 0, 1, 0, FADE_IN)
    AddFade(banner.show, 2, 1, 0, HOLD, FADE_OUT)
    banner.show:SetScript("OnFinished", function()
        banner.spin:Stop()
        banner:Hide()
    end)
end

-- Heights of the name, level, race and class, and the two times.
local WITH_TIMES, WITHOUT_TIMES = { 54, 21, -14, -37, -55 }, { 42, 3, -44, 0, 0 }

-- The action bar's statues at the banner's ends, partly outside it. Forever's own are
-- bronze and wide, and sit on the lower trim. Retail's are gray stone: they take the
-- ring's gold, and a second copy brightens them, as the color alone would darken them.
-- The game picks the high-resolution art itself; names ending in "-2x" draw nothing.
local function ShowStatues()
    local animal = UnitFactionGroup("player") == "Horde" and "wyvern" or "gryphon"
    for _, statue in ipairs(banner.statues) do
        local art, atlas = statue.art, "ui-hud-actionbar-" .. animal .. "-" .. statue.side
        local info = C_Texture.GetAtlasInfo(atlas)
        local bronze = info and info.width > info.height * 1.4
        local width, height, outside, y = 176, 165, 24, 0
        if bronze then width, height, outside, y = 240, 140, 60, -7 end
        art:SetAtlas(atlas)
        art:SetSize(width, height)
        art:SetPoint("CENTER", banner, "LEFT", statue.side == "left" and -outside or WIDTH + outside, y)
        if bronze then art:SetVertexColor(1, 1, 1, 1) else art:SetVertexColor(1, 0.8, 0.35, statue.copy == 1 and 1 or 0.5) end
        art:SetShown(info ~= nil and (statue.copy == 1 or not bronze))
    end
end

-- took and total are in seconds, or nil when the game has not sent them.
local function ShowBanner(level, took, total)
    if not banner then BuildBanner() end
    local race, raceFile = UnitRace("player")
    local portrait = lv.GetRacePortrait and lv.GetRacePortrait(raceFile, UnitSex("player"))
    if portrait then
        banner.face:SetAtlas(portrait)
    else
        SetPortraitTexture(banner.face, "player")
    end
    ShowStatues()
    banner.name:SetText(CharacterName())
    banner.level:SetText(L["TITLE_LEVEL_UP_FMT"]:format(level))
    banner.detail:SetText((race or "") .. " " .. ((UnitClass("player")) or ""))
    banner.took:SetText(took and L["TEXT_LEVEL_TOOK_FMT"]:format(Duration(took)) or "")
    banner.total:SetText(total and L["TEXT_TOTAL_PLAYED_FMT"]:format(Duration(total)) or "")
    local heights = took and WITH_TIMES or WITHOUT_TIMES
    for i, text in ipairs({ banner.name, banner.level, banner.detail, banner.took, banner.total }) do
        text:SetPoint("CENTER", banner, "LEFT", 307, heights[i])
    end
    banner.show:Stop()
    banner:Show()
    banner.show:Play()
    banner.spin:Play()
end

-- The Options tab's Test button: works with the switch off too. Its time is the
-- time spent at the current level so far. The emote only prints in the player's own
-- chat, in the game's color for emotes.
function M.Test()
    local total, took = PlayedNow()
    ShowBanner(UnitLevel("player"), took, total)
    M.PlayVoice()
    if took then
        local emote = "|cffff8040" .. CharacterName() .. " " .. EmoteText(UnitLevel("player"), took) .. "|r"
        print("|cff9933ff" .. L["MSG_PREFIX"] .. "|r " .. L["MSG_LEVEL_UP_EMOTE_PREVIEW_FMT"]:format(emote))
    end
end

local voicePending, screenshotPending = false, false
local events = CreateFrame("Frame")
for _, event in ipairs({ "PLAYER_LEVEL_UP", "TIME_PLAYED_MSG", "PLAYER_ENTERING_WORLD", "PLAYER_LOGOUT" }) do
    events:RegisterEvent(event)
end

local function OnLevelUp(level)
    local total, took = PlayedNow()
    clock = { total = total, level = 0, at = time() } -- the new level starts now
    if not LiteVaultDB then return end
    lv.SaveLevelTime(PlayerRecord(), level, took)
    if M.IsEmoteEnabled() then QueueEmote(level, took) end
    if not LiteVaultDB.disableLevelUpScreenshot and not screenshotPending then -- two levels at once: one picture
        screenshotPending = true
        C_Timer.After(SCREENSHOT_DELAY, function()
            screenshotPending = false
            Screenshot()
        end)
    end
    if LiteVaultDB.disableLevelUpVoice then return end
    ShowBanner(level, took, total)
    if voicePending then return end -- two levels at once: one voice
    voicePending = true
    C_Timer.After(VOICE_DELAY, function()
        voicePending = false
        M.PlayVoice()
    end)
end

events:SetScript("OnEvent", function(_, event, arg1, arg2)
    if event == "PLAYER_LEVEL_UP" then
        OnLevelUp(arg1)
    elseif event == "TIME_PLAYED_MSG" then
        if type(arg1) == "number" and type(arg2) == "number" then
            clock = { total = arg1, level = arg2, at = time() }
        end
    elseif event == "PLAYER_LOGOUT" then
        -- Also fires on /reload, after which the game may not send the time again.
        local db = PlayerRecord()
        if db then db.levelClock = clock end
    elseif arg2 and not clock then -- PLAYER_ENTERING_WORLD after a /reload
        local db = PlayerRecord()
        clock = db and db.levelClock
    end
end)
