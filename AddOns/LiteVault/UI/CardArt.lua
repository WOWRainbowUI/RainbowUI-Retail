-- UI/CardArt.lua - Blizzard's own art on the character cards: a portrait for each
-- race and gender, and a faint class painting (the talent window's backgrounds) on
-- the right side. Used on Retail and WoW Forever.
local addonName, lv = ...

local function PlainValue(value)
    return value ~= nil and not (issecretvalue and issecretvalue(value))
end

local function AtlasInfo(name)
    return C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo(name)
end

-- ============================================================
-- PORTRAITS
-- ============================================================

local GENDERS = { [2] = "male", [3] = "female" }
-- Races whose art has another name and that GetRaceAtlas does not know about.
local ART_NAMES = { harronir = "haranir", earthendwarf = "earthen" }

-- The game's own picture for a race and gender, or nil when it has none. Art made
-- for Forever, such as the Skyborne's, ends in "-c60".
local function RacePortrait(raceFile, gender)
    if not (raceFile and GENDERS[gender] and GetRaceAtlas) then return nil end
    local race = raceFile:lower()
    local name = GetRaceAtlas(ART_NAMES[race] or race, GENDERS[gender], true)
    for _, atlas in ipairs({ name .. "-c60", name }) do
        if AtlasInfo(atlas) then return atlas end
    end
end

lv.GetRacePortrait = RacePortrait -- also for the level-up banner

-- Retail saved only the race's displayed name at first; this finds the race by it.
local raceFiles
local function RaceFileFromName(name)
    if not (C_CreatureInfo and C_CreatureInfo.GetRaceInfo) then return nil end
    if not raceFiles then
        raceFiles = {}
        for raceID = 1, 150 do
            local info = C_CreatureInfo.GetRaceInfo(raceID)
            if info and info.clientFileString then
                for _, key in ipairs({ info.raceName or info.clientFileString, info.clientFileString }) do
                    raceFiles[key] = raceFiles[key] or info.clientFileString
                end
            end
        end
    end
    return raceFiles[name]
end

-- In place of the class icon, which stays when there is no picture. The logged-in
-- character keeps the live portrait.
local function StyleFace(r, data)
    if r.charName == lv.PLAYER_KEY then return end
    if lv.IsForever and not (data.raceFile and data.gender) and GetPlayerInfoByGUID then
        -- Saved before LiteVault kept these; the client may still know the character.
        local ok, _, _, _, raceFile, gender = pcall(GetPlayerInfoByGUID, r.charName)
        if ok and PlainValue(raceFile) and raceFile ~= "" and PlainValue(gender) then
            data.raceFile, data.gender = raceFile, gender
        end
    end
    local raceFile = data.raceFile or (data.race and RaceFileFromName(data.race))
    local atlas = RacePortrait(raceFile, data.gender)
    -- The last argument drops the class icon's crop, which would zoom in on the face.
    if atlas then r.face:SetAtlas(atlas, false, nil, true) end
end

-- ============================================================
-- CLASS PAINTINGS
-- ============================================================

-- One per class, the one nearest its class color.
local PAINTINGS = {
    WARRIOR = "warrior-fury", PALADIN = "paladin-holy", HUNTER = "hunter-marksmanship", ROGUE = "rogue-assassination",
    PRIEST = "priest-holy", SHAMAN = "shaman-elemental", MAGE = "mage-frost", WARLOCK = "warlock-affliction",
    DRUID = "druid-guardian", DEATHKNIGHT = "deathknight-blood", DEMONHUNTER = "demonhunter-vengeance",
    MONK = "monk-mistweaver", EVOKER = "evoker-preservation",
}
-- Also for the level-up banner (Modules/LevelUpVoice.lua).
function lv.GetClassPainting(class)
    local name = PAINTINGS[class or ""]
    local info = name and AtlasInfo("talents-background-" .. name)
    return info and info.file and info or nil
end
local WIDTH, OPACITY = 400, 0.45
-- The part of the painting shown (0 to 1): the figure on its right side, without
-- the dark rim, in the card's shape.
local LEFT, RIGHT, TOP, BOTTOM = 0.31, 0.99, 0.026, 0.522

local function StylePainting(r, data)
    local info = not LiteVaultDB.disableClassArt and lv.GetClassPainting(data.class)
    if not info then
        if r.classArt then r.classArt:Hide() end
        return
    end
    if not r.classArt then
        -- Above the card's own background and inside its 1px edge.
        r.classArt = r.modernBg:CreateTexture(nil, "BACKGROUND", nil, 2)
        r.classArt:SetPoint("TOPRIGHT", r.modernBg, "TOPRIGHT", -1, -1)
        r.classArt:SetPoint("BOTTOMRIGHT", r.modernBg, "BOTTOMRIGHT", -1, 1)
        r.classArt:SetWidth(WIDTH)
    end
    -- The file holds two paintings, so the crop is worked out inside this one's area.
    local x, width = info.leftTexCoord, info.rightTexCoord - info.leftTexCoord
    local y, height = info.topTexCoord, info.bottomTexCoord - info.topTexCoord
    r.classArt:SetTexture(info.file)
    r.classArt:SetTexCoord(x + width * LEFT, x + width * RIGHT, y + height * TOP, y + height * BOTTOM)
    r.classArt:SetGradient("HORIZONTAL", CreateColor(1, 1, 1, 0), CreateColor(1, 1, 1, OPACITY))
    r.classArt:Show()

    -- The usual gray of the small texts gets lost on the figures.
    r.modernGoldSub:SetTextColor(0.87, 0.89, 0.92)
    r.modernVault.heading:SetTextColor(0.78, 0.81, 0.84)
    for _, column in ipairs(r.modernVault.columns) do column.label:SetTextColor(0.87, 0.89, 0.92) end
end

-- Called by List.lua at the end of a card's styling.
function lv.StyleCardArt(r, data)
    if data.class ~= "Bank" then StyleFace(r, data) end
    StylePainting(r, data)
end
