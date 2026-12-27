local addonName, ns = ...
local L = ns.L  -- grab the localization table
local CCS = ns.CCS  -- use the shared main addon table
local GlobalSlotWidth = 169
local option = function(key) return CCS:GetOptionValue(key) end
local LSM = LibStub("LibSharedMedia-3.0")
local frame = _G["CCS_Options"] or CreateFrame("Frame", "CCS_Options", UIParent, BackdropTemplateMixin and "BackdropTemplate")
-------------------------
-- Frame Creation
-------------------------
frame:SetSize(GlobalSlotWidth*4+224, 660)
frame:SetPoint("CENTER", UIParent,"CENTER")
frame:SetMovable(true)
frame:EnableMouse(true)
frame:RegisterForDrag("LeftButton")
frame:SetClampedToScreen(true)
frame:SetScript("OnDragStart", frame.StartMoving)
frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
frame:SetFrameStrata("HIGH")
frame:SetFrameLevel(0)
frame:Hide()
frame.name = addonName

frame:SetPropagateKeyboardInput(true)
frame:SetScript("OnKeyDown", function(self, key)
    if key == "ESCAPE" then
        frame:Hide()
        frame:SetPropagateKeyboardInput(false)
    end

end)

local chktex = frame:CreateTexture(nil, "ARTWORK") 
chktex:SetSize(96,96)
chktex:SetPoint("TOPLEFT", frame, "TOPLEFT", 5, -5)
chktex:SetTexture("Interface\\AddOns\\ChonkyCharacterSheet\\Media\\Textures\\chonky.png")

local chonkfont = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
chonkfont:SetFont(CCS:GetDefaultFontForLocale(), 12, CCS.textoutline)
if option("showfontshadow") == true then
    chonkfont:SetShadowColor(unpack(option("fontshadowcolor") or {0,0,0,1}))
    chonkfont:SetShadowOffset(option("fontshadowx") or 0, option("fontshadowy") or 0)
end	                                                

chonkfont:SetWordWrap(true)
chonkfont:SetSize(70, 64)
chonkfont:SetTextColor(1, 1, 1, 1) -- White
chonkfont:SetPoint("TOPLEFT", chktex, "TOPRIGHT", 3, 0)

chonkfont:SetText("Chonky Character Sheet".."\n\nv"..(C_AddOns.GetAddOnMetadata("ChonkyCharacterSheet", "Version") or ""))
chonkfont:SetJustifyH("LEFT")
chonkfont:SetJustifyV("TOP")

-- Close button
local closeBtn = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
closeBtn:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -10, -8)
CCS:SkinBlizzardButton(closeBtn, "x", 26)
closeBtn:SetSize(32, 32)
closeBtn:SetScale(.5)

closeBtn:HookScript("OnHide", function()
    if CCS.ActiveFontMenu then
        CCS.ActiveFontMenu:Hide()
        CCS.ActiveFontMenu = nil
    end
end)

local chkline = frame:CreateTexture(nil, "ARTWORK")
chkline:SetColorTexture(0.2, .05, 0.3, .6)
chkline:SetWidth(1)
chkline:SetHeight(frame:GetHeight()-10)
chkline:SetPoint("TOPLEFT", frame, "TOPLEFT", 195,-5)

-- Background (dark grey, 70% alpha)
local bg = frame:CreateTexture(nil, "BACKGROUND")
bg:SetAllPoints(frame)
bg:SetColorTexture(0.1, 0.1, 0.1, 0.9) -- RGB = dark grey, Alpha = 0.7

frame:SetBackdrop({
    bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background", -- optional background texture
    edgeFile = "Interface\\AddOns\\ChonkyCharacterSheet\\Media\\Textures\\UI-Tooltip-SquareBorder.blp",        -- thin edge texture
    edgeSize = 16,                                              -- thickness of the border
    insets = { left = 3, right = 3, top = 3, bottom = 3 },      -- inset so content doesn't overlap border
})
frame:SetBackdropColor(0.1, 0.1, 0.1, 0.7)  -- match dark grey background
frame:SetBackdropBorderColor(0.4, .1, 0.6, .6)   -- purple border

local fontests = _G["CCS_FONT_TEST"] or frame:CreateFontString("CCS_FONT_TEST", "OVERLAY", "GameFontNormalSmall")

local categoryScrollChildren = {}

local categoryList = {
    { name = "GENERAL",         ver=CCS.ALL},
    { name = "STYLE-COLOR",     ver=CCS.ALL },
    { name = "CHAR-SHEET",      ver=CCS.ALL },
    { name = "CHAR-FONT",       ver=CCS.ALL },
    { name = "CHAR-STATS",      ver=CCS.RETAIL},
    { name = "CHAR-STATS-FONT", ver=CCS.RETAIL},
    { name = "CHAR-STATS",      ver=CCS.FOREVER},
    { name = "CHAR-STATS-FONT", ver=CCS.FOREVER},
    { name = "CHAR-STATS",      ver=CCS.TBC},
    { name = "CHAR-STATS-FONT", ver=CCS.TBC},    
    { name = "CHAR-MPLUS",      ver = CCS.RETAIL },
    { name = "CHAR-REWARDS",    ver = CCS.RETAIL },
    { name = "CHAR-RAID",       ver = CCS.RETAIL },
    { name = "INSPECT-SHEET",   ver=CCS.ALL },
    { name = "INSPECT-FONT",    ver=CCS.ALL },
    { name = "GEAR-FINDER",    ver=CCS.RETAIL },  
}

-- Create scroll frame
local scrollFrame = CreateFrame("ScrollFrame", frame:GetName().."ScrollFrame", frame, "UIPanelScrollFrameTemplate")
scrollFrame:SetPoint("TOPLEFT", frame, "TOPLEFT", 200, -24)
scrollFrame:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -30, 3)
------------------------------------------------------------
-- Track background
------------------------------------------------------------
local osb = CCS_OptionsScrollFrameScrollBar
if not scrollFrame.TrackBG then
    osb.TrackBG = osb:CreateTexture(nil, "BACKGROUND")
    osb.TrackBG:SetTexture("Interface\\Masks\\SquareMask.BLP")
    osb.TrackBG:SetColorTexture(0.2, 0.2, 0.2, 1)
end
local osbname = osb:GetName()
osb:SetPoint("TOPLEFT", CCS_OptionsScrollFrame, "TOPRIGHT", 13, -20)
osb:SetPoint("BOTTOMLEFT", CCS_OptionsScrollFrame, "BOTTOMRIGHT", 13, 20)
osb:SetWidth(12)
-- Position the background so it fills the track area
osb.TrackBG:ClearAllPoints()
osb.TrackBG:SetPoint("TOPLEFT", osbname.."ScrollUpButton", "BOTTOMLEFT", 0, 0)
osb.TrackBG:SetPoint("BOTTOMRIGHT", osbname.."ScrollDownButton", "TOPRIGHT", 0, 0)
_G[osbname.."ScrollUpButton"]:SetWidth(12)
_G[osbname.."ScrollDownButton"]:SetWidth(12)
_G[osbname.."ThumbTexture"]:SetWidth(8)
osb.TrackBG:Show()


local currentVersion = CCS.GetCurrentVersion()

for _, catDef in ipairs(categoryList) do
    if bit.band(catDef.ver, currentVersion) ~= 0 then
        local child = CreateFrame("Frame", nil, scrollFrame)
        child:SetSize(600, 1000)
        child:Hide()
        categoryScrollChildren[catDef.name] = child
    end
end

local function UpdateScrollbarVisibility(scrollFrame)
    local range = scrollFrame:GetVerticalScrollRange()
    scrollFrame.ScrollBar:SetShown(range > 0)
end

-- Set initial scroll child (e.g., "GENERAL")
local initialChild = categoryScrollChildren["GENERAL"]
scrollFrame:SetScrollChild(initialChild)
initialChild:Show()

local categoryButtons = {}

local visibleCategories = {}
for _, catDef in ipairs(categoryList) do
    if bit.band(catDef.ver, currentVersion) ~= 0 then
        table.insert(visibleCategories, catDef.name)
    end
end

for i, cat in ipairs(visibleCategories) do
    local btn = CreateFrame("Button", nil, frame)
    btn:SetSize(190, 20)
    btn:SetPoint("TOPLEFT", 5, -((i - 1) * 23) - 150)

    btn.text = btn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    btn.text:SetFont(CCS:GetDefaultFontForLocale(), 12, CCS.textoutline)
    if option("showfontshadow") == true then
        btn.text:SetShadowColor(unpack(option("fontshadowcolor") or {0,0,0,1}))
        btn.text:SetShadowOffset(option("fontshadowx") or 0, option("fontshadowy") or 0)
    end	                                                
    
    btn.text:SetPoint("LEFT")
    btn.text:SetTextColor(1, 1, 1, 1) -- white
    btn.text:SetText(L["CATEGORY_" .. cat] or cat)

    btn.bg = btn:CreateTexture(nil, "BACKGROUND")
    btn.bg:SetAllPoints()
    if cat == "GENERAL" then
        btn.bg:SetColorTexture(0.2, 0, 0.3, 1) -- selected color
    else
        btn.bg:SetColorTexture(0.1, 0.1, 0.1, 1)    
    end
    categoryButtons[cat] = btn
end


local selectedCategory = "GENERAL"
for cat, btn in pairs(categoryButtons) do
    btn:SetScript("OnEnter", function()
        if cat ~= selectedCategory then
            btn.bg:SetColorTexture(0.78, 0.231, 1, .6) -- hover color
        end
    end)

    btn:SetScript("OnLeave", function()
        if cat ~= selectedCategory then
            btn.bg:SetColorTexture(0.1, 0.1, 0.1, 1) -- default
        end
    end)

    btn:SetScript("OnClick", function()
        selectedCategory = cat

        for _, child in pairs(categoryScrollChildren) do child:Hide() end
        local activeChild = categoryScrollChildren[cat]
        if activeChild then
            activeChild:Show()
            scrollFrame:SetScrollChild(activeChild)
            
            -- Update scrollbar visibility
            C_Timer.After(0, function()
                scrollFrame:UpdateScrollChildRect()
                UpdateScrollbarVisibility(scrollFrame)
            end)

        end

        for name, b in pairs(categoryButtons) do
            if name == selectedCategory then
                b.bg:SetColorTexture(0.2, 0, .3, 1) -- selected color
            else
                b.bg:SetColorTexture(0.1, 0.1, 0.1, 1) -- default
            end
        end
    end)
end

-------------------------
-- End of Basic Frame Creation
-------------------------
function CCS.GetSortedModules()
    local sorted = {}

    for name, module in pairs(CCS.Modules) do
        table.insert(sorted, { name = name, module = module })
    end

    table.sort(sorted, function(a, b)
        return a.name < b.name
    end)

    return sorted
end

function CCS.GetTheme()
    -- If we are not using a Custom theme, then return the current Theme or "Darkmoon Faire" as the fallback
    if option("theme") ~= "Custom" then
        return CCS.Themes[option("theme")] or CCS.Themes["Darkmoon Faire"]
    end

    local CustomTheme = {
        enabled = true,
        path = "Interface\\AddOns\\ChonkyCharacterSheet\\Themes\\",
        statbgcolor = {0.3843, 0.2627, 0.1961, 1.0}, -- Color behind the stats scrollframe 
        bcolor = {0.2863, 0.1961, 0.1451, 1.0}, -- Border Color
        hcolor = {0.7137, 0.4941, 0.3569, 1.0}, -- Highlight Color (for buttons/etc)
        ncolor = {0.4863, 0.3333, 0.2431, 1.0}, -- Normal Color (for buttons/etc)
        bncolor = {0.184, 0.310, 0.620, 1.0}, -- Banner Color (for Rewards)
        -- Character Frame Borders (8 slices)
        -- Width, Height, Left, Right, Top, Bottom  
        frame_tl      = { texture = "Explorer\\char_frame_border.png", cx=-27,cy=33, map = {63, 63, 0, 0.179, 0, 0.181} },  -- top-left
        frame_t       = { texture = "Explorer\\char_frame_border.png", cx=0,cy=0, map = {450, 125, 0.179, 0.821, 0, 0.181} },  -- top
        frame_tr      = { texture = "Explorer\\char_frame_border.png", cx=27,cy=33, map = {125, 125, 0.821, 1, 0, 0.181} },  -- top-right
        frame_r       = { texture = "Explorer\\char_frame_border.png", cx=0,cy=0, map = {125, 441, 0.821, 1, 0.181, 0.819} },  -- right
        frame_br      = { texture = "Explorer\\char_frame_border.png", cx=27,cy=-30, map = {125, 125, 0.821, 1, 0.819, 1} },  -- bottom-right
        frame_b       = { texture = "Explorer\\char_frame_border.png", cx=0,cy=0, map = {450, 125, 0.179, 0.821, 0.819, 1} },  -- bottom
        frame_bl      = { texture = "Explorer\\char_frame_border.png", cx=-27,cy=-30, map = {125, 125, 0, 0.179, 0.819, 1} },  -- bottom-left
        frame_l       = { texture = "Explorer\\char_frame_border.png", cx=0,cy=0, map = {125, 441, 0, 0.179, 0.181, 0.819} },  -- left

        -- Character Frame Images
        frame_top_img =  { texture = "Explorer\\frame_top_img.png", w = 400, h = 93.65, cx = 0, cy = -15 },
        frame_left_img = { texture = "Explorer\\frame_left_img.png", w = 60, h = 331.2329, cx = 0, cy = 0 },
        frame_right_img ={ texture = "Explorer\\frame_right_img.png", w = 60, h = 331.2329, cx = 0, cy = 0 },
        frame_bg       = { texture = "Explorer\\frame_bg.png", map = {720, 480, 0,1,0,1} },
        frame_item     = { texture = "Explorer\\frame_item.png", map = nil },
        frame_check     = { texture = "Explorer\\check.png", map = nil },
        frame_lock     = { texture = "Explorer\\lock.png", map = nil },

        -- Stats Borders (8 slices)
        -- Width, Height, Left, Right, Top, Bottom        
        stats_tl       = { texture = "Explorer\\stats_border.png", cx=-3, cy=0, map = {15, 15, 0, 0.083, 0, 0.084} },
        stats_t        = { texture = "Explorer\\stats_border.png", cx=0, cy=0, map = {322, 32, 0.083, 0.917, 0, 0.084} },
        stats_tr       = { texture = "Explorer\\stats_border.png", cx=0, cy=0, map = {32, 32, 0.917, 1, 0, 0.084} },
        stats_r        = { texture = "Explorer\\stats_border.png", cx=0, cy=0, map = {32, 317, 0.917, 1, 0.084, 0.916} },
        stats_br       = { texture = "Explorer\\stats_border.png", cx=0, cy=0, map = {32, 32, 0.917, 1, 0.916, 1} },
        stats_b        = { texture = "Explorer\\stats_border.png", cx=0, cy=0, map = {322, 32, 0.083, 0.917, 0.916, 1} },
        stats_bl       = { texture = "Explorer\\stats_border.png", cx=-3, cy=0, map = {32, 32, 0, 0.083, 0.916, 1} },
        stats_l        = { texture = "Explorer\\stats_border.png", cx=0, cy=0, map = {32, 317, 0, 0.083, 0.084, 0.916} },

        -- Stats Textures
        stats_header   = { texture = "Explorer\\stats_header.png", map = nil },

        -- Paperdoll Borders (8 slices)
        -- Width, Height, Left, Right, Top, Bottom        
        paper_tl       = { texture = "Explorer\\paperdoll_border.png", cx=-7, cy=6, map = {20, 20, 0, 0.084, 0, 0.088} },
        paper_t        = { texture = "Explorer\\paperdoll_border.png", cx=0, cy=0, map = {394, 40, 0.084, 0.916, 0, 0.088} },
        paper_tr       = { texture = "Explorer\\paperdoll_border.png", cx=4, cy=6, map = {40, 40, 0.916, 1, 0, 0.088}},
        paper_r        = { texture = "Explorer\\paperdoll_border.png", cx=0, cy=0, map = {40, 372, 0.916, 1, 0.088, 0.912} },
        paper_br       = { texture = "Explorer\\paperdoll_border.png", cx=4, cy=-3, map = {40, 40, 0.916, 1, 0.912, 1} },
        paper_b        = { texture = "Explorer\\paperdoll_border.png", cx=0, cy=0, map = {394, 40, 0.084, 0.916, 0.912, 1} },
        paper_bl       = { texture = "Explorer\\paperdoll_border.png", cx=-7, cy=-3, map = {40, 40, 0, 0.084, 0.912, 1} },
        paper_l        = { texture = "Explorer\\paperdoll_border.png", cx=0, cy=0, map = {40, 372, 0, 0.084, 0.088, 0.912} },

        -- Reputation + Token (shared)
        rep_header     = { texture = nil, map = nil },
        rep_bar_header = { texture = nil, map = nil },
        rep_bar_main   = { texture = nil, map = nil },
        rep_bar_rep    = { texture = nil, map = nil },
    }
    ------------------------------------
    -- Now we start to pull the Custom Settings from the Options values
    -- CCS.CurrentTheme
    ------------------------------------
    local frameTheme = CCS.Themes[option("char_frame_theme")] or CCS.Themes["Explorer"]
    local colorsTheme = CCS.Themes[option("color_theme")] or CCS.Themes["Explorer"]
    local topTheme = CCS.Themes[option("top_tex_theme")] or CCS.Themes["Explorer"]
    local leftTheme = CCS.Themes[option("left_tex_theme")] or CCS.Themes["Explorer"]
    local rightTheme = CCS.Themes[option("right_tex_theme")] or CCS.Themes["Explorer"]
    local itemTheme = CCS.Themes[option("item_frame_theme")] or CCS.Themes["Explorer"]
    local statsTheme = CCS.Themes[option("stats_frame_theme")] or CCS.Themes["Explorer"]
    local modelTheme = CCS.Themes[option("char_model_theme")] or CCS.Themes["Explorer"]
    local lockTheme = CCS.Themes[option("lock_theme")] or CCS.Themes["Explorer"]
    
    CustomTheme.statbgcolor = statsTheme.statbgcolor
    CustomTheme.bcolor = colorsTheme.bcolor 
    CustomTheme.hcolor = colorsTheme.hcolor 
    CustomTheme.ncolor = colorsTheme.ncolor 
    CustomTheme.bncolor = colorsTheme.bncolor 
    -- Character Frame Borders (8 slices)
    -- Width, Height, Left, Right, Top, Bottom  
    CustomTheme.frame_tl      = frameTheme.frame_tl
    CustomTheme.frame_t       = frameTheme.frame_t
    CustomTheme.frame_tr      = frameTheme.frame_tr
    CustomTheme.frame_r       = frameTheme.frame_r
    CustomTheme.frame_br      = frameTheme.frame_br
    CustomTheme.frame_b       = frameTheme.frame_b
    CustomTheme.frame_bl      = frameTheme.frame_bl
    CustomTheme.frame_l       = frameTheme.frame_l

    -- Character Frame Images
    CustomTheme.frame_top_img   = topTheme.frame_top_img
    CustomTheme.frame_left_img  = leftTheme.frame_left_img
    CustomTheme.frame_right_img = rightTheme.frame_right_img
    CustomTheme.frame_item      = itemTheme.frame_item
    CustomTheme.frame_check     = lockTheme.frame_check
    CustomTheme.frame_lock      = lockTheme.frame_lock

    -- Stats Borders (8 slices)
    -- Width, Height, Left, Right, Top, Bottom        
    CustomTheme.stats_tl       = statsTheme.stats_tl
    CustomTheme.stats_t        = statsTheme.stats_t
    CustomTheme.stats_tr       = statsTheme.stats_tr
    CustomTheme.stats_r        = statsTheme.stats_r
    CustomTheme.stats_br       = statsTheme.stats_br
    CustomTheme.stats_b        = statsTheme.stats_b
    CustomTheme.stats_bl       = statsTheme.stats_bl
    CustomTheme.stats_l        = statsTheme.stats_l

    -- Stats Textures
    CustomTheme.stats_header   = statsTheme.stats_header

    -- Paperdoll Borders (8 slices)
    -- Width, Height, Left, Right, Top, Bottom        
    CustomTheme.paper_tl       = modelTheme.paper_tl
    CustomTheme.paper_t        = modelTheme.paper_t
    CustomTheme.paper_tr       = modelTheme.paper_tr
    CustomTheme.paper_r        = modelTheme.paper_r
    CustomTheme.paper_br       = modelTheme.paper_br
    CustomTheme.paper_b        = modelTheme.paper_b
    CustomTheme.paper_bl       = modelTheme.paper_bl
    CustomTheme.paper_l        = modelTheme.paper_l

    return CustomTheme
end

function CCS.InitializeModules()
    if CCS.AreSecretsDisabled() then 
        CCS.initall = true
        return 
    end
    
    if CCS:GetOptionValue("textoutline") == "Thin Outline" then
        CCS.textoutline = "OUTLINE"
    elseif CCS:GetOptionValue("textoutline") == "Thick Outline" then
        CCS.textoutline = "THICKOUTLINE"
    else
        CCS.textoutline = ""
    end
    if CCS:GetOptionValue("font_slug") == true then
        if CCS.textoutline == "" then
            CCS.textoutline = CCS.textoutline .. "SLUG"
        else
            CCS.textoutline = CCS.textoutline .. ", SLUG"
        end
    end
    -----------------
    -- Update the selected theme prior to doing any other updates
    -----------------

    CCS.CurrentTheme = CCS.GetTheme() 
    CCS.RefreshStyleColors()

---------------------------
-- Test code for isolating module updates
---------------------------
--local sorted = CCS.GetSortedModules()
--if type(sorted[1].module.Initialize) == "function" then sorted[1].module:Initialize(true) end -- Classic
--if type(sorted[2].module.Initialize) == "function" then sorted[2].module:Initialize(true) end -- Character Sheet
--if type(sorted[3].module.Initialize) == "function" then sorted[3].module:Initialize(true) end -- Character Stats
--if type(sorted[4].module.Initialize) == "function" then sorted[7].module:Initialize(true) end -- gearfinder
--if type(sorted[5].module.Initialize) == "function" then sorted[4].module:Initialize(true) end -- Inspect Sheet
--if type(sorted[6].module.Initialize) == "function" then sorted[5].module:Initialize(true) end -- M+
--if type(sorted[7].module.Initialize) == "function" then sorted[6].module:Initialize(true) end -- Raid

    for _, module in pairs(CCS.Modules) do
        if type(module.Initialize) == "function" then
            module:Initialize(true)
        end
    end
    CCS:FireEvent("CCS_EVENT_OPTIONS")       

    if CCS.lastChangedOption == "optionsheetscale" or
       CCS.lastChangedOption == "button_color" or
       CCS.lastChangedOption == "hightlight_color" or
       CCS.lastChangedOption == "border_color" or
       CCS.lastChangedOption == "style_class_color" or
       CCS.lastChangedOption == "theme"        
    then
        frame:SetScale(option("optionsheetscale") or 1)
        CCS.UpdateOptionsFrame()
    end
end

-------------------------------
-- Create the confirmation dialog 
-------------------------------
StaticPopupDialogs["CCS_RESET_OPTIONS_CONFIRM"] = {
    text = L["OPTION_DEFAULT"],
    button1 = YES,
    button2 = NO,
    OnAccept = function()
        CCS:ResetOptionsToDefaults()
        CCS.fontname = CCS:GetDefaultFontForLocale() or CCS:GetOptionValue("default_font") or "Fonts\\FRIZQT__.TTF"
        print(L["OPTIONS_RESET"])
        CCS.InitializeModules()
        ReloadUI()
    end,
    timeout = 0,
    whileDead = true,
    hideOnEscape = true,
    OnShow = function(self)
        -- Set custom position: bottom center of options frame
        self:ClearAllPoints()
        self:SetPoint("CENTER", CCS_Options, "CENTER", 0, 0)
    end,    
}

-- Custom-styled button
local defaultsBtn = CreateFrame("Button", nil, frame, "BackdropTemplate")
defaultsBtn:SetSize(190, 25)
defaultsBtn:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 5, 5)
defaultsBtn:SetText(L["RESET_PROFILE"])

-- Apply skin
CCS.SkinButton(defaultsBtn)

-- OnClick behavior
defaultsBtn:SetScript("OnClick", function()
    StaticPopup_Show("CCS_RESET_OPTIONS_CONFIRM")
end)

if CCS.GetCurrentVersion() == CCS.TBC or CCS.GetCurrentVersion() == CCS.CLASSIC or CCS.GetCurrentVersion() == CCS.MOP then
--    defaultsBtn:Hide()
end


-------------------------------
-- PROFILE MANAGEMENT: COPY FROM & DELETE, plus Export/Import buttons
-------------------------------
local copyFromDropdown, deleteProfileDropdown
local exportBtn, importBtn

do
    local selectedCopyKey, selectedDeleteKey = nil, nil

    -- Refresh "Copy From" Dropdown
    local function RefreshCopyFromDropdown()
        if not ChonkyCharacterSheetDB then return end
        UIDropDownMenu_Initialize(copyFromDropdown, function(self, level, menuList)
            local info = UIDropDownMenu_CreateInfo()
            info.func = function(self)
                selectedCopyKey = self.value
                UIDropDownMenu_SetSelectedID(copyFromDropdown, self:GetID())

                StaticPopupDialogs["CCS_COPY_PROFILE_CONFIRM"] = {
                    text = L["COPY_SETTINGS"],
                    button1 = YES,
                    button2 = NO,
                    OnAccept = function()
                        local sourceProfile = ChonkyCharacterSheetDB.profiles[selectedCopyKey]
                        if sourceProfile then
                            for k,v in pairs(sourceProfile) do
                                if k ~= "profileName" then
                                    CCS.CurrentProfile[k] = v
                                end
                            end
                            CCS:RefreshOptionsUI()
                            print("|cff00ff00"..L["PROFILE_COPIED"].."|r")
                        end
                        selectedCopyKey = nil
                        UIDropDownMenu_SetText(copyFromDropdown, L["COPY_PROFILE_FROM"])
                    end,
                    timeout = 0,
                    whileDead = true,
                    OnShow = function(self)
                        self:ClearAllPoints()
                        self:SetPoint("CENTER", _G["CCS_Options"], "CENTER")
                    end,
                    hideOnEscape = true
                }
                StaticPopup_Show("CCS_COPY_PROFILE_CONFIRM")
            end

            for key, _ in pairs(ChonkyCharacterSheetDB.profiles or {}) do
                if key ~= CCS:GetProfileName() and key ~= "default" then
                    info.text = key
                    info.value = key
                    info.checked = (key == selectedCopyKey)
                    UIDropDownMenu_AddButton(info, level)
                end
            end
        end)

        UIDropDownMenu_SetText(copyFromDropdown, L["COPY_PROFILE_FROM"])
    end

    -- Refresh "Delete a Profile" Dropdown
    local function RefreshDeleteDropdown()
        if not ChonkyCharacterSheetDB then return end
        UIDropDownMenu_Initialize(deleteProfileDropdown, function(self, level, menuList)
            local info = UIDropDownMenu_CreateInfo()
            info.func = function(self)
                selectedDeleteKey = self.value
                UIDropDownMenu_SetSelectedID(deleteProfileDropdown, self:GetID())

                StaticPopupDialogs["CCS_DELETE_PROFILE_CONFIRM"] = {
                    text = L["CONFIRM_DELETE_PROFILE"],
                    button1 = YES,
                    button2 = NO,
                    OnAccept = function()
                        ChonkyCharacterSheetDB.profiles[selectedDeleteKey] = nil
                        print("|cffff0000"..L["PROFILE_DELETED"].."|r")
                        selectedDeleteKey = nil
                        RefreshDeleteDropdown()
                        RefreshCopyFromDropdown()
                    end,
                    timeout = 0,
                    whileDead = true,
                    OnShow = function(self)
                        self:ClearAllPoints()
                        self:SetPoint("CENTER", _G["CCS_Options"], "CENTER")
                    end,                    
                    hideOnEscape = true
                }
                StaticPopup_Show("CCS_DELETE_PROFILE_CONFIRM")
            end

            for key, _ in pairs(ChonkyCharacterSheetDB.profiles or {}) do
                if key ~= CCS:GetProfileName() and key ~= "default" then
                    info.text = key
                    info.value = key
                    info.checked = (key == selectedDeleteKey)
                    UIDropDownMenu_AddButton(info, level)
                end
            end
        end)

        UIDropDownMenu_SetText(deleteProfileDropdown, L["DELETE_PROFILE"])
    end

    -- Event handling
    frame:RegisterEvent("ADDON_LOADED")
    frame:SetScript("OnEvent", function(self, event, addonNameParam)
        if event == "ADDON_LOADED" and addonNameParam == "ChonkyCharacterSheet" then
            -- Ensure DB exists
            ChonkyCharacterSheetDB = ChonkyCharacterSheetDB or { default = {}, profiles = {} }
            ChonkyCharacterSheetDB.profiles = ChonkyCharacterSheetDB.profiles or {}

            -- Export Button
            exportBtn = CreateFrame("Button", nil, frame, "BackdropTemplate")
            exportBtn:SetSize(190, 25)
            exportBtn:SetPoint("BOTTOMLEFT", defaultsBtn, "TOPLEFT", 0, 10)

            -- Apply skin
            exportBtn:SetText(L["EXPORT_PROFILE"])
            CCS.SkinButton(exportBtn)

            exportBtn:SetScript("OnClick", function()
                local exportStr = CCS.ExportProfile(CCS.CurrentProfile)
                if not exportStr or exportStr == "" then return end
                CCS:ShowExportFrame(exportStr)
            end)

            -- Import Button
            importBtn = CreateFrame("Button", nil, frame, "BackdropTemplate")
            importBtn:SetSize(190, 25)
            importBtn:SetPoint("BOTTOMLEFT", exportBtn, "TOPLEFT", 0, 10)
            importBtn:SetText(L["IMPORT_PROFILE"])
            CCS.SkinButton(importBtn)

            importBtn:SetScript("OnClick", function()
                CCS:ShowImportFrame()
            end)

            -- Delete Profile Dropdown
            deleteProfileDropdown = CreateFrame("Frame", "CCS_DeleteProfileDropdown", frame, "UIDropDownMenuTemplate, BackdropTemplate")
            CCS.SkinDropdown(deleteProfileDropdown, "CCS_DeleteProfileDropdown")
            deleteProfileDropdown:SetPoint("BOTTOMLEFT", importBtn, "TOPLEFT", 0, 30)
            UIDropDownMenu_SetWidth(deleteProfileDropdown, 140)
            RefreshDeleteDropdown()


            -- Copy From Dropdown
            copyFromDropdown = CreateFrame("Frame", "CCS_CopyFromDropdown", frame, "UIDropDownMenuTemplate, BackdropTemplate")
            CCS.SkinDropdown(copyFromDropdown, "CCS_CopyFromDropdown")

            
            copyFromDropdown:SetPoint("BOTTOMLEFT", deleteProfileDropdown, "TOPLEFT", 0, 10)
            UIDropDownMenu_SetWidth(copyFromDropdown, 140)
            RefreshCopyFromDropdown()

            -- Create the Discordlabel
            local discordLabel = frame:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
            discordLabel:SetPoint("TOPRIGHT", frame, "TOP", -10, -8)
            discordLabel:SetText("|cff3399ffhttps://discord.gg/bSyqqa7RC4|r")
            discordLabel:SetFont(CCS.GetDefaultFontForLocale(), 10, CCS.textoutline)
            discordLabel:SetJustifyH("CENTER")
            discordLabel:SetWidth(300)
            discordLabel:SetWordWrap(true)

            -- Create the hidden EditBox
            local discordEditBox = CreateFrame("EditBox", nil, frame, "InputBoxTemplate")
            discordEditBox:SetSize(280, 20)
            discordEditBox:SetAutoFocus(true)
            discordEditBox:SetPoint("TOP", discordLabel, "BOTTOM", 0, -5)
            discordEditBox:SetText("https://discord.gg/bSyqqa7RC4")
            discordEditBox:Hide()

            -- Behavior: show EditBox on label click
            discordLabel:EnableMouse(true)
            discordLabel:SetScript("OnMouseUp", function()
                discordEditBox:Show()
                discordEditBox:SetFocus()
                discordEditBox:HighlightText()
            end)

            -- Hide EditBox when it loses focus
            discordEditBox:SetScript("OnEditFocusLost", function(self)
                self:Hide()
            end)



        end
    end)
end
-- End of Profile Options Handling
function CCS:RefreshOptionsUI()
    local profile = CCS.CurrentProfile
    if not profile or not ns.optionDefs then return end

    -- Rebuild the dynamic priority slots panel when the profile changes,
    -- syncing the viewed spec tab to whichever spec is currently active.
    local charStatsChild = categoryScrollChildren and categoryScrollChildren["CHAR-STATS"]
    local psc = charStatsChild and charStatsChild._prioritySlotsContainer
    if psc then
        if psc._syncActiveSpec then
            psc._syncActiveSpec()
        elseif psc._rebuildSlots then
            psc._rebuildSlots()
        end
    end

    for _, def in ipairs(ns.optionDefs) do
        local value = profile[def.key]
        if value == nil then
            value = def.default or def.value or (def.values and def.values[1])
        end

        if def.frame then
            if def.type == "slider" and def.frame.updateThumbPosition then
                local numVal = tonumber(string.format("%.2f", tonumber(value) or 0))
                def.frame.updateThumbPosition(numVal)

            elseif def.type == "checkbox" and def.frame.SetChecked then
                def.frame:SetChecked(value == true)

            elseif def.type == "dropdown" or def.type == "font" then
                -- normalize empty values
                if value == nil or value == "" then
                    value = def.default or def.value or (def.values and def.values[1])
                end

                if def.frame.isCCSScrollDropdown and def.frame.SetSelectedValue then
                    -- custom scroll dropdown: let its shim handle both value and display name
                    def.frame:SetSelectedValue(value)
                else
                    -- native Blizzard dropdown
                    UIDropDownMenu_SetSelectedValue(def.frame, value)
                    local display = CCS.fontPathsLocalized[value] or L[value] or value
                    UIDropDownMenu_SetText(def.frame, display)
                end

            elseif def.type == "color" and def.frame.texture and type(value) == "table" then
                def.frame.texture:SetColorTexture(value[1], value[2], value[3], value[4] or 1)
            end
        end
    end
end

function CCS:OnGlobalProfileToggle(newVal)
    local newKey = CCS:GetProfileName(newVal)

    if newVal == false then
        -- Capture current profile values (should be from 'default')
        local sourceProfile = ChonkyCharacterSheetDB.profiles["default"]
        if not sourceProfile then
            return
        end

        -- Create new profile and copy values from 'default'
        ChonkyCharacterSheetDB.profiles[newKey] = {}
        local targetProfile = ChonkyCharacterSheetDB.profiles[newKey]

        for key, value in pairs(sourceProfile) do
            -- Do NOT copy the globalprofile flag
            if key ~= "globalprofile" then
                targetProfile[key] = value
            end
        end

        -- Set the globalprofile flag in the new profile
        targetProfile["globalprofile"] = false

        -- Switch runtime context
        CCS.CurrentProfile = targetProfile
    else
        -- Ensure the global profile exists
        ChonkyCharacterSheetDB.profiles["default"] = ChonkyCharacterSheetDB.profiles["default"] or {}
        CCS.CurrentProfile = ChonkyCharacterSheetDB.profiles["default"]

        -- Optionally set the flag (harmless)
        CCS.CurrentProfile["globalprofile"] = true
    end

    CCS:RefreshOptionsUI()
end

-- Controls Creation Code
local function newHeader(def, parent, rowHeight)
    local fs = parent:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    
    -- Set text/color/font size/options
    fs:SetText(def.label)
    fs:SetTextColor(unpack(def.color or {1,1,1}))
    fs:SetWidth(GlobalSlotWidth * def.slots)
    local fontSize = def.fontSize or 20

    local outline = def.fontOutline or "NONE"  -- "NONE", "THIN", or "THICK"
    fs:SetFont(CCS:GetDefaultFontForLocale(), fontSize, outline)
    if option("showfontshadow") == true then
        fs:SetShadowColor(unpack(option("fontshadowcolor") or {0,0,0,1}))
        fs:SetShadowOffset(option("fontshadowx") or 0, option("fontshadowy") or 0)
    end	                                                
    fs:SetJustifyH(def.justify or "CENTER")
    
    return fs
end

local function newButton(def, parent, rowHeight)
    local key = 1
    if parent.btncount ~= nil then 
        key = parent.btncount + 1
    else
        parent.btncount = key
    end
    
    local btn = CreateFrame("Button", "CCSbtn" .. key, parent, "BackdropTemplate")
    local slotWidth = (def.slots or 2) * GlobalSlotWidth
    
    -- Size
    btn:SetSize(slotWidth-4, 22)
    CCS.SkinButton(btn)
    -- Label
    local label = btn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    label:SetText(def.label or "")
    label:SetAllPoints(btn) -- checkboxWidth + padding
    label:SetWordWrap(true)
    label:SetJustifyH("CENTER")

    -- OnClick handler
    if def.onClick then
        btn:SetScript("OnClick", def.onClick)
    end

    return btn
end

local function newCheckbox(def, parent, rowHeight)
    local slotWidth = (def.slots or 1) * GlobalSlotWidth
    local key = def.key or def.label

    -- Row container (this becomes ctrl.container)
    local container = CreateFrame("Frame", nil, parent)
    container:SetSize(slotWidth, rowHeight)

    -- Checkbox inside the row
    local check = CreateFrame("CheckButton", "CCScb" .. key, container, "BackdropTemplate")
    check:SetSize(24, 24)
    CCS.SkinCheckbox(check)

    -- Vertically center checkbox in the row
    check:ClearAllPoints()
    check:SetPoint("LEFT", container, "LEFT", 0, 0)
    check:SetPoint("CENTER", container, "CENTER", 0, 0)

    -- Initialize or retrieve value
    local value = CCS.CurrentProfile[key]
    if value == nil then
        value = def.value or false
        CCS.CurrentProfile[key] = value
    end
    check:SetChecked(value)

    -- Label anchored to checkbox, constrained to row width
    local label = container:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    label:SetText(def.label)
    label:SetWordWrap(true)
    label:SetJustifyH("LEFT")
    label:SetPoint("LEFT", check, "RIGHT", 6, 0)
    label:SetPoint("RIGHT", container, "RIGHT", -4, 0)

    check.Text = label

    -- Click handler
    check:SetScript("OnClick", function(self)
        local newVal = self:GetChecked()

        if key ~= "globalprofile" then
            CCS.CurrentProfile[key] = newVal
        end

        if key == "globalprofile" then
            CCS:OnGlobalProfileToggle(newVal)
        end

        if def.onChange then
            def.onChange(newVal)
        end
        CCS.lastChangedOption = def.key
        CCS.InitializeModules()
    end)

    return container, check
end

local function DisableDropDown(dd)
    if not dd then return end
    
    dd.Button:Disable()
    dd.Button:SetAlpha(0.3)
    local text = _G[dd:GetName().."Text"]
    text:SetAlpha(0.3)

end

local function EnableDropDown(dd)
    if not dd then return end

    dd.Button:Enable()
    dd.Button:SetAlpha(1)
    local text = _G[dd:GetName().."Text"]
    text:SetAlpha(1)

end

local function newDropdown(def, parent, rowHeight)
    local slotWidth = (def.slots or 2) * GlobalSlotWidth
    
    -- Container frame
    local frame = CreateFrame("Frame", nil, parent)
    frame:SetSize(slotWidth, rowHeight)

    -- Label
    local lbl = frame:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    lbl:SetText(def.label)
    lbl:SetPoint("TOPLEFT", frame, "TOPLEFT", 10, 3)

    -- Key for SavedVariables
    local key = def.key or def.label

    -- Ensure CurrentProfile value exists
    local currentValue = CCS.CurrentProfile[key]
    if currentValue == nil then
        currentValue = def.default or def.value or (def.values and def.values[1])
        CCS.CurrentProfile[key] = currentValue
    end

    local dd = CreateFrame("Frame", "CCSdd"..def.key, parent, "UIDropDownMenuTemplate")
    Mixin(dd, BackdropTemplateMixin)

    CCS.SkinDropdown(dd, "CCSdd"..def.key)

    UIDropDownMenu_SetWidth(dd, slotWidth - 75)
    dd:SetPoint("TOPLEFT", lbl, "BOTTOMLEFT", -10, -2)
    dd:SetScale(.75)
    _G[dd:GetName().."Text"]:SetFont(CCS:GetDefaultFontForLocale(), 14, CCS.textoutline)
    if option("showfontshadow") == true then
        _G[dd:GetName().."Text"]:SetShadowColor(unpack(option("fontshadowcolor") or {0,0,0,1}))
        _G[dd:GetName().."Text"]:SetShadowOffset(option("fontshadowx") or 0, option("fontshadowy") or 0)
    end	                                                
    
    UIDropDownMenu_Initialize(dd, function(self, level)
        local selected = CCS.CurrentProfile[key]

        -- Dynamic theme list
        if def.key == "theme" then
            def.values = CCS.GetEnabledThemeList(false)

            -- Ensure current value is valid
            if not tContains(def.values, currentValue) then
                currentValue = "None"
                CCS.CurrentProfile[key] = "None"
            end
           
        end

        -- Dynamic theme list for textures
        if  def.key == "char_frame_theme" or 
            def.key == "top_tex_theme" or 
            def.key == "left_tex_theme" or 
            def.key == "right_tex_theme" or 
            def.key == "item_frame_theme" or 
            def.key == "stats_frame_theme" or 
            def.key == "color_theme" or 
            def.key == "char_model_theme" then

            def.values = CCS.GetEnabledThemeList(true)

            -- Ensure current value is valid
            if not tContains(def.values, currentValue) then
                currentValue = "Explorer"
                CCS.CurrentProfile[key] = "Explorer"
            end
           
        end

        if def.key == "bgtype" then
            local SEPARATOR = "-----"

            if not def.baseValues then
                def.baseValues = {}
                for i, v in ipairs(def.values) do
                    def.baseValues[i] = v
                end
            end

            local themes = {}
            for _, name in ipairs(CCS.GetEnabledThemeList(true)) do
                themes[#themes + 1] = name
            end
            table.sort(themes, function(a, b) return a:lower() < b:lower() end)

            local values = {}
            for _, v in ipairs(def.baseValues) do
                values[#values + 1] = v
            end
            if #themes > 0 then
                values[#values + 1] = SEPARATOR
                for _, v in ipairs(themes) do
                    values[#values + 1] = v
                end
            end
            def.values = values

            -- Ensure current value is valid
            if currentValue == SEPARATOR or not tContains(def.values, currentValue) then
                currentValue = def.baseValues[1]
                CCS.CurrentProfile[key] = currentValue
            end
        end        

        for _, v in ipairs(def.values) do
            local info = UIDropDownMenu_CreateInfo()

            if v == "-----" then
                info.text = v
                info.isTitle = true
                info.disabled = true
                info.notCheckable = true
                UIDropDownMenu_AddButton(info, level)
            else
                info.text = L[v] or v
                info.value = v
                info.checked = (v == selected)   -- REQUIRED for radio dot
                info.func = function()
                    CCS.CurrentProfile[key] = v
                    UIDropDownMenu_SetSelectedValue(dd, v)
                    if def.onChange then def.onChange(v) end
                    CCS.lastChangedOption = def.key
                    CCS.InitializeModules()

                    -- Disable Theme Controls unless theme is set to Custom
                    if def.key == "theme" and option("theme") ~= "Custom" then
                        DisableDropDown(_G["CCSddchar_frame_theme"])
                        DisableDropDown(_G["CCSddtop_tex_theme"])
                        DisableDropDown(_G["CCSddleft_tex_theme"])
                        DisableDropDown(_G["CCSddright_tex_theme"])
                        DisableDropDown(_G["CCSdditem_frame_theme"])
                        DisableDropDown(_G["CCSddstats_frame_theme"])
                        DisableDropDown(_G["CCSddchar_model_theme"])
                        DisableDropDown(_G["CCSddcolor_theme"])
                    elseif def.key == "theme" then
                        EnableDropDown(_G["CCSddchar_frame_theme"])
                        EnableDropDown(_G["CCSddtop_tex_theme"])
                        EnableDropDown(_G["CCSddleft_tex_theme"])
                        EnableDropDown(_G["CCSddright_tex_theme"])
                        EnableDropDown(_G["CCSdditem_frame_theme"])
                        EnableDropDown(_G["CCSddstats_frame_theme"])
                        EnableDropDown(_G["CCSddchar_model_theme"])
                        EnableDropDown(_G["CCSddcolor_theme"])
                    end
                end
                UIDropDownMenu_AddButton(info, level)
            end
        end
    end)

    -- Set initial selected value
    UIDropDownMenu_SetSelectedValue(dd, currentValue)

    -- Disable Theme Controls unless theme is set to Custom
    if def.key == "char_frame_theme" or 
    def.key == "top_tex_theme" or 
    def.key == "left_tex_theme" or 
    def.key == "right_tex_theme" or 
    def.key == "item_frame_theme" or 
    def.key == "stats_frame_theme" or 
    def.key == "color_theme" or 
    def.key == "char_model_theme" then
        if option("theme") ~= "Custom" then
            DisableDropDown(_G["CCSddchar_frame_theme"]) 
            DisableDropDown(_G["CCSddtop_tex_theme"]) 
            DisableDropDown(_G["CCSddleft_tex_theme"]) 
            DisableDropDown(_G["CCSddright_tex_theme"]) 
            DisableDropDown(_G["CCSdditem_frame_theme"]) 
            DisableDropDown(_G["CCSddstats_frame_theme"]) 
            DisableDropDown(_G["CCSddchar_model_theme"]) 
            DisableDropDown(_G["CCSddcolor_theme"])
        elseif def.key == "theme" then
            EnableDropDown(_G["CCSddchar_frame_theme"]) 
            EnableDropDown(_G["CCSddtop_tex_theme"]) 
            EnableDropDown(_G["CCSddleft_tex_theme"]) 
            EnableDropDown(_G["CCSddright_tex_theme"]) 
            EnableDropDown(_G["CCSdditem_frame_theme"]) 
            EnableDropDown(_G["CCSddstats_frame_theme"]) 
            EnableDropDown(_G["CCSddchar_model_theme"]) 
            EnableDropDown(_G["CCSddcolor_theme"]) 
        end
    end
    return frame, dd
end

--Testing info
--locale = "enUS" --	English (United States) enGB clients return enUS
--locale = "koKR" --	Korean (Korea)
--locale = "frFR" --	French (France)
--locale = "deDE" --	German (Germany)
--locale = "zhCN" --	Chinese (Simplified, PRC)
--locale = "esES" --	Spanish (Spain)
--locale = "zhTW" --	Chinese (Traditional, Taiwan)
--locale = "esMX" --	Spanish (Mexico)
--locale = "ruRU" --	Russian (Russia)
--locale = "ptBR" --	Portuguese (Brazil)
--locale = "itIT" --	Italian (Italy)

local function newFontSelector(def, parent, rowHeight)
    local slotWidth = (def.slots or 2) * GlobalSlotWidth
    local locale = GetLocale()

    -- Container frame
    local frame = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    frame:SetSize(slotWidth, rowHeight)

    -- Label
    local lbl = frame:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    lbl:SetPoint("TOPLEFT", frame, "TOPLEFT", 10, 0)
    lbl:SetFont(CCS:GetDefaultFontForLocale(), 11, "OUTLINE")
    if option("showfontshadow") == true then
        lbl:SetShadowColor(unpack(option("fontshadowcolor") or {0,0,0,1}))
        lbl:SetShadowOffset(option("fontshadowx") or 0, option("fontshadowy") or 0)
    end	                                                
    
    lbl:SetText(def.label)

    -- Key for SavedVariables
    local key = def.key or def.label

    -- Reverse mapping: path -> name (seed with CCS fonts)
    local pathToName = {}
    for name, path in pairs(CCS.fonts or {}) do
        if type(path) == "string" then
            pathToName[path] = name
        end
    end

    -- Remove invalid fonts from CCS.fonts
    do
        local testFS = frame:CreateFontString(nil, "OVERLAY")
        for name, path in pairs(CCS.fonts or {}) do
            if type(path) ~= "string" or not pcall(testFS.SetFont, testFS, path, 12) then
                -- Remove invalid font
                CCS.fonts[name] = nil
                pathToName[path] = nil
                -- Optional debug:
                -- print("Removed invalid font:", name, path)
            end
        end
    end

    -- Remove invalid LSM fonts too
    if LSM and LSM.List then
        local testFS = frame:CreateFontString(nil, "OVERLAY")
        for _, fontName in ipairs(LSM:List("font")) do
            local p = LSM:Fetch("font", fontName, true)
            if type(p) ~= "string" or not pcall(testFS.SetFont, testFS, p, 12) then
                -- Mark as invalid
                pathToName[p] = nil
                CCS.invalidLSMFonts = CCS.invalidLSMFonts or {}
                CCS.invalidLSMFonts[fontName] = true
                --print("Removed invalid LSM font:", fontName, p)
            end
        end
    end

    -- Augment reverse map with LSM fonts (registered by other addons)
    local function BuildLSMReverseMap()
        if not LSM or not LSM.List then return end
        for _, fontName in ipairs(LSM:List("font")) do
            local p = LSM:Fetch("font", fontName, true) -- true = raw path if available
            if type(p) == "string" and p ~= "" then
                -- prefer existing mapping, but fill gaps from LSM
                if not pathToName[p] then
                    pathToName[p] = fontName
                end
            end
        end
    end
    BuildLSMReverseMap()

    -- Fallback resolver: try to find an LSM name by path match when map misses
    local function ResolveFontNameFromPath(path)
        if not path or path == "" then return nil end
        if pathToName[path] then return pathToName[path] end
        if LSM and LSM.List then
            for _, fontName in ipairs(LSM:List("font")) do
                local p = LSM:Fetch("font", fontName, true)
                if p == path then
                    pathToName[path] = fontName -- cache for future calls
                    return fontName
                end
            end
        end
        return nil
    end

    -- Initialize value (store path)
    local currentValue = CCS.CurrentProfile[key]
    if currentValue == nil or (type(currentValue) ~= "string") then
        currentValue = def.value or next(CCS.fonts)
        CCS.CurrentProfile[key] = currentValue
    end

    -- Dropdown button
    local dd = CreateFrame("Button", "CCSfdd"..(def.key or key), frame, "UIPanelButtonTemplate, BackdropTemplate")
    dd:SetSize(slotWidth - 20, rowHeight*.75)
    dd:SetPoint("TOPLEFT", lbl, "BOTTOMLEFT", -10, -2)
    dd:SetScale(.75)
    dd:SetText("Select font...")
    dd.isCCSScrollDropdown = true
    
    dd.Left:Hide()
    dd.Middle:Hide()
    dd.Right:Hide()
    dd:GetHighlightTexture():SetVertexColor(0.78, 0.14, 0.69, 0) -- Neon purple with transparency
    local BUTTON_HEIGHT = 20
    local BUTTON_DISPLAY_COUNT = 20    
    local BUTTON_WIDTH = slotWidth - 40
  
    -- Left-justify, resize, and recolor the text
    local fs = dd:GetFontString()
    if fs then
        fs:ClearAllPoints()
        fs:SetPoint("LEFT", dd, "LEFT", 6, 0)   -- anchor to the left edge with padding
        fs:SetJustifyH("LEFT")                  -- horizontal justification
        fs:SetFont(CCS:GetDefaultFontForLocale(), 14, "OUTLINE") -- adjust size and style
        if option("showfontshadow") == true then
            fs:SetShadowColor(unpack(option("fontshadowcolor") or {0,0,0,1}))
            fs:SetShadowOffset(option("fontshadowx") or 0, option("fontshadowy") or 0)
        end	                                                
        fs:SetTextColor(1, 1, 1, 1)
    end

    CCS.SkinDropdown(dd, "CCSfdd"..def.key)
    -- Style arrow

    local normalColor = CCS.StyleColor.normal
    local highlightColor = CCS.StyleColor.highlight
    local pushedColor = CCS.DarkenColor(normalColor, 0.25)

    local ddheight = dd:GetHeight()
    local arrowFrame = CreateFrame("Button", "CCSdd"..def.key.. "Button", dd, BackdropTemplateMixin and "BackdropTemplate")
    arrowFrame:SetSize(ddheight-8, ddheight-8)
    arrowFrame:SetPoint("RIGHT", dd, "RIGHT", -5, 0)

    arrowFrame.normalColor = normalColor
    arrowFrame.highlightColor = highlightColor
    arrowFrame.pushedColor = pushedColor

    arrowFrame:SetBackdrop({
       -- edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        --edgeSize = 12,
    })
    arrowFrame:SetBackdropBorderColor(1, 1, 1, 1) -- white border
    arrowFrame:SetNormalTexture("Interface\\AddOns\\ChonkyCharacterSheet\\Media\\Textures\\white_downarrow.png")
    arrowFrame:SetPushedTexture("Interface\\AddOns\\ChonkyCharacterSheet\\Media\\Textures\\white_downarrow.png")

    dd:EnableMouse(true)
    
    -- Menu frame with scroll
    local menu = CreateFrame("Frame", nil, UIParent, "BackdropTemplate")
    menu:SetFrameStrata("TOOLTIP")   -- draw above most UI
    menu:SetFrameLevel(1000)         -- ensure it's higher than parent panels
    menu:SetSize(slotWidth, BUTTON_HEIGHT*BUTTON_DISPLAY_COUNT+5) -- Make it longer but still scrollable
    menu:SetScale(dd:GetScale())
    menu:SetPoint("TOPLEFT", dd, "BOTTOMLEFT", 0, -2)
    menu:EnableMouse(true)
    menu:SetClampedToScreen(true)
    menu:SetBackdrop({
        bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile = true, tileSize = 16, edgeSize = 16,
        insets = { left = 4, right = 4, top = 4, bottom = 4 }
    })
    menu:SetBackdropColor(0, 0, 0, 1)   
    menu:Hide()
   
    local function HandleLeave()
        if not dd:IsMouseOver() and not menu:IsMouseOver() and not arrowFrame:IsMouseOver() then
            menu:Hide()
            if CCS.ActiveFontMenu == menu then
                CCS.ActiveFontMenu = nil
            end
        end
    end
    
    -- Auto-close when mouse leaves the menu
    dd:SetScript("OnLeave", function() 
                        --arrowFrame:GetNormalTexture():SetTexture("Interface\\AddOns\\ChonkyCharacterSheet\\Media\\Textures\\white_downarrow.png")
                        C_Timer.After(0.2, function() HandleLeave() end) 
    end)

    arrowFrame:SetScript("OnMouseDown", function(self)
        local tex = self:GetPushedTexture()
        if tex then
            tex:SetVertexColor(unpack(self.pushedColor))
        end
    end)

    arrowFrame:SetScript("OnMouseUp", function(self)
        local tex = self:GetNormalTexture()
        if tex then
            tex:SetVertexColor(unpack(self.normalColor))
        end
    end)

    arrowFrame:SetScript("OnEnter", function(self) 
                        self:GetNormalTexture():SetVertexColor(unpack(self.highlightColor))
                        C_Timer.After(0.2, function() HandleLeave() end) 
    end)

    arrowFrame:SetScript("OnLeave", function(self) 
                        self:GetNormalTexture():SetVertexColor(unpack(self.normalColor))
                        C_Timer.After(0.2, function() HandleLeave() end) 
    end)

    menu:SetScript("OnLeave", function() 
                        arrowFrame:GetNormalTexture():SetTexture("Interface\\AddOns\\ChonkyCharacterSheet\\Media\\Textures\\white_downarrow.png")
                        C_Timer.After(0.2, function() HandleLeave() end) 
    end)

    -- Optional: keep menu open while hovering
    menu:SetScript("OnEnter", function(self)
        -- do nothing, just prevents OnLeave firing immediately
    end)

    local scrollFrame = CreateFrame("ScrollFrame", nil, menu, "UIPanelScrollFrameTemplate, BackdropTemplate")
    scrollFrame:SetPoint("TOPLEFT", 4, -4)
    scrollFrame:SetPoint("BOTTOMRIGHT", -26, 4)
        scrollFrame:SetBackdrop({
        bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
        tile = true, tileSize = 16, edgeSize = 16,
        insets = { left = 4, right = 4, top = 4, bottom = 4 }
    })
    scrollFrame:SetBackdropColor(0, 0, 0, 1)   

    local content = CreateFrame("Frame", nil, scrollFrame)
    scrollFrame:SetScrollChild(content)

    -- Access the scrollbar

    local sb = scrollFrame.ScrollBar
    sb:ClearAllPoints()
    sb:SetPoint("TOPRIGHT", scrollFrame, "TOPRIGHT", 15, -16)
    sb:SetPoint("BOTTOMRIGHT", scrollFrame, "BOTTOMRIGHT", 15, 16)
    sb:SetWidth(30)   -- wider than default (try 20–24 for a chonkier bar)
    sb:GetThumbTexture():SetSize(20, 24)
    -- Resize the up/down buttons
    sb.ScrollUpButton:SetWidth(24)
    sb.ScrollDownButton:SetWidth(24)

    -- Build sorted font list: union of CCS + LSM
    local sortedNames = {}
    local seen = {}

    for fontName in pairs(CCS.fonts or {}) do
        if not seen[fontName] then
            sortedNames[#sortedNames+1] = fontName
            seen[fontName] = true
        end
    end

    if LSM and LSM.List then
        for _, fontName in ipairs(LSM:List("font")) do
            if not seen[fontName] and not (CCS.invalidLSMFonts and CCS.invalidLSMFonts[fontName]) then
                sortedNames[#sortedNames+1] = fontName
                seen[fontName] = true
            end
        end
    end

    table.sort(sortedNames, function(a, b)
        local la = CCS.fontLabels[a] and CCS.fontLabels[a][locale] or a
        local lb = CCS.fontLabels[b] and CCS.fontLabels[b][locale] or b
        return la < lb
    end)

    local function BuildMenu()
        -- Clear old children
        local children = { content:GetChildren() }
        for _, child in ipairs(children) do
            child:Hide()
            child:SetParent(nil)
        end

        local count = 0
        for _, fontName in ipairs(sortedNames) do
            local fontPath = (LSM and LSM:Fetch("font", fontName, true)) or (CCS.fonts and CCS.fonts[fontName])
            if fontPath then
                count = count + 1
                local displayName = (CCS.fontLabels[fontName] and CCS.fontLabels[fontName][locale]) or fontName

                local btn = CreateFrame("Button", nil, content, "UIPanelButtonTemplate")
                btn:SetSize(BUTTON_WIDTH, BUTTON_HEIGHT)
                btn:SetPoint("TOPLEFT", 0, -(count-1)*BUTTON_HEIGHT)
                btn:SetText(displayName)

                btn.Left:Hide()
                btn.Middle:Hide()
                btn.Right:Hide()
                btn:GetHighlightTexture():SetTexture("Interface\\Masks\\SquareMask.BLP")
                btn:GetHighlightTexture():SetVertexColor(0.3, 0.1, 0.4, 1) -- Neonneon purple with transparency
                
                -- Left-justify and resize the text
                local fs = btn:GetFontString()
                if fs then
                    fs:ClearAllPoints()
                    fs:SetPoint("LEFT", btn, "LEFT", 6, 0)   -- anchor to the left edge with padding
                    fs:SetJustifyH("LEFT")                  -- horizontal justification
                    fs:SetFont(CCS:GetDefaultFontForLocale(), 14, "OUTLINE") -- adjust size and style
                    if option("showfontshadow") == true then
                        fs:SetShadowColor(unpack(option("fontshadowcolor") or {0,0,0,1}))
                        fs:SetShadowOffset(option("fontshadowx") or 0, option("fontshadowy") or 0)
                    end	                                                            
                    fs:SetTextColor(1, 1, 1, 1)
                end

                btn:SetScript("OnClick", function()
                    dd:SetSelectedValue(fontPath) -- Let the shim handle label resolution
                    menu:Hide()
                    if def.onChange then def.onChange(fontPath) end
                    CCS.fontname = CCS:GetDefaultFontForLocale() or CCS:GetOptionValue("default_font") or "Fonts\\FRIZQT__.TTF"
                    CCS.lastChangedOption = def.key
                    CCS.InitializeModules()
                end)
            end
        end

        content:SetSize(BUTTON_WIDTH, count * BUTTON_HEIGHT)
    end

    BuildMenu()

    -- Toggle menu
    dd:SetScript("OnClick", function()
        if menu:IsShown() then
            menu:Hide()
            CCS.ActiveFontMenu = nil

        else
            if CCS.ActiveFontMenu and CCS.ActiveFontMenu ~= menu then
                CCS.ActiveFontMenu:Hide()
            end
            CCS.ActiveFontMenu = menu   -- record the active menu
            -- Refresh LSM reverse map on open (catch fonts registered late)
            BuildLSMReverseMap()
            menu:Show()
        end
    end)
    
    arrowFrame:SetScript("OnClick", function() dd:Click() end)

    -- Initial selection text
    dd.selectedValue = currentValue
    local fontNameInit = ResolveFontNameFromPath(currentValue) or pathToName[currentValue] or currentValue
    local displayInit = (CCS.fontLabels[fontNameInit] and CCS.fontLabels[fontNameInit][locale]) or fontNameInit
    dd:SetText(type(displayInit) == "string" and displayInit or "Select font...")

    -- Blizzard-like API shims
    function dd:GetValue() return self.selectedValue end
    function dd:SetValue(val)
        self.selectedValue = val
        CCS.CurrentProfile[key] = val

        local fontName = ResolveFontNameFromPath(val) or pathToName[val] or val
        local display = (CCS.fontLabels[fontName] and CCS.fontLabels[fontName][locale]) or fontName

        local fs = self:GetFontString()
        if fs then fs:SetText(display) end
    end
    function dd:GetSelectedValue() return self.selectedValue end
    function dd:SetSelectedValue(val) self:SetValue(val) end
    function dd:SetText(text)
        local fs = self:GetFontString()
        if fs then fs:SetText(text) end
    end
    function dd:GetText()
        local fs = self:GetFontString()
        return fs and fs:GetText() or ""
    end
    frame.dd = dd
    return frame, dd
end

local function newColorPicker(def, parent, rowHeight)
    local slotWidth = (def.slots or 2) * GlobalSlotWidth

    -- Container frame
    local frame = CreateFrame("Frame", nil, parent)
    frame:SetSize(slotWidth, rowHeight)

    -- Key for SavedVariables
    local key = def.key or def.label

    -- Initialize current color
    local currentColor = CCS.CurrentProfile[key]
    if not currentColor then
        currentColor = def.value or {1, 1, 1, 1}
        CCS.CurrentProfile[key] = {unpack(currentColor)}
    end
    local r, g, b, a = unpack(currentColor)

    -- Color swatch button
    local swatch = CreateFrame("Button", nil, frame, BackdropTemplateMixin and "BackdropTemplate")
    swatch:SetSize(24, 24)
    swatch:SetPoint("LEFT", frame, "LEFT", 3, 0)

    local tex = swatch:CreateTexture(nil, "BACKGROUND")
    tex:SetAllPoints()
    tex:SetColorTexture(r, g, b, a)
    swatch.texture = tex

    -- Border
    swatch:SetBackdrop({
        edgeFile = "Interface\\Buttons\\WHITE8X8",
        edgeSize = 1,
    })
    swatch:SetBackdropBorderColor(1, 1, 1, 1)

    -- Label
    local lbl = frame:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    lbl:SetPoint("LEFT", swatch, "RIGHT", 8, 0)
    lbl:SetPoint("RIGHT", frame, "RIGHT", -10, 0) -- constrain to frame width
    lbl:SetJustifyH("LEFT")
    lbl:SetJustifyV("MIDDLE")
    lbl:SetWidth(slotWidth - 24 - 16)
    lbl:SetWordWrap(true)
    lbl:SetText(def.label)

    -- Click handler to open ColorPicker
    swatch:SetScript("OnClick", function()
        if not ColorPickerFrame or not ColorPickerFrame.SetupColorPickerAndShow then
            LoadAddOn("Blizzard_ColorPicker")
        end

        local r0, g0, b0, a0 = unpack(CCS.CurrentProfile[key] or {r, g, b, a})

        local function OnColorChanged()
            local nr, ng, nb = ColorPickerFrame:GetColorRGB()
            local na = ColorPickerFrame:GetColorAlpha() or 1
            CCS.CurrentProfile[key] = {nr, ng, nb, na}
            tex:SetColorTexture(nr, ng, nb, na)
            if def.onChange then def.onChange(nr, ng, nb, na) end
            CCS.lastChangedOption = def.key
            CCS.InitializeModules()
        end

        local function OnCancel()
            local pr, pg, pb, pa = ColorPickerFrame:GetPreviousValues()
            pr, pg, pb, pa = pr or r0, pg or g0, pb or b0, pa or a0
            CCS.CurrentProfile[key] = {pr, pg, pb, pa}
            tex:SetColorTexture(pr, pg, pb, pa)
            if def.onChange then def.onChange(pr, pg, pb, pa) end
            CCS.lastChangedOption = def.key
            CCS.InitializeModules()
        end

        ColorPickerFrame:SetupColorPickerAndShow({
            swatchFunc  = OnColorChanged,
            opacityFunc = OnColorChanged,
            cancelFunc  = OnCancel,
            hasOpacity  = true,
            opacity     = a0,
            r           = r0,
            g           = g0,
            b           = b0,
        })
    end)

    return frame, swatch
end

local function newSlider(def, parent, rowHeight)
    local slotWidth = (def.slots or 2) * GlobalSlotWidth
    local trackHeight = 8
    local thumbWidth = 12

    -- Container frame
    local frame = CreateFrame("Frame", nil, parent)
    frame:SetSize(slotWidth, rowHeight)

    -- Key for SavedVariables
    local key = def.key or def.label
    local min, max = def.min, def.max
    local step = def.step or 1
    local range = max - min


    -- Initialize value
    local initialVal = CCS.CurrentProfile[key] or def.value or min
    CCS.CurrentProfile[key] = initialVal

    local function getDecimalPlaces(step)
        local s = tostring(step)
        local dot = string.find(s, ".", 1, true)
        if not dot then return 0 end
        return #s - dot
    end

    -- Track
    local track = CreateFrame("Frame", nil, frame, BackdropTemplateMixin and "BackdropTemplate")
    
    track:SetSize(slotWidth - 75, trackHeight)
    track:SetPoint("LEFT", frame, "LEFT", 0, 0)
    track:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8" })
    track:SetBackdropColor(0.3, 0.3, 0.3, 1)

    -- Thumb
    local thumb = CreateFrame("Button", nil, track, BackdropTemplateMixin and "BackdropTemplate")
    local highlightColor = CCS.StyleColor.highlight
    thumb:SetSize(thumbWidth, trackHeight + 4)
    thumb:SetHitRectInsets(-4, -4, -4, -4)
    thumb:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8" })
    thumb:SetBackdropColor(unpack(highlightColor))
    thumb:RegisterForClicks("LeftButtonDown", "LeftButtonUp")

    -- Label
    local label = frame:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    label:SetText(def.label)
    label:SetPoint("BOTTOMLEFT", track, "TOPLEFT", 0, 4)

    -- Value display
    local valueText = frame:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    --valueText:SetPoint("BOTTOM", track, "TOP", 0, 20)
    valueText:SetText(initialVal)

    -- Edit box
    --local edit = CreateFrame("EditBox", nil, frame, "InputBoxTemplate")
   
    local name = "CCSib"..def.key
    local edit = CreateFrame("EditBox", name, frame, "InputBoxTemplate, BackdropTemplate")

    edit.Left:Hide()
    edit.Middle:Hide()
    edit.Right:Hide()

    edit:SetBackdrop({
        bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
        edgeFile = "Interface\\AddOns\\ChonkyCharacterSheet\\Media\\Textures\\UI-Tooltip-SquareBorder.blp",
        tile = true, tileSize = 16, edgeSize = 16,
        insets = { left = 4, right = 4, top = 4, bottom = 4 }
    })

    edit:SetBackdropColor(0.1, 0.1, 0.1, 1)
    edit:SetBackdropBorderColor(0.3, 0.1, 0.4, 1) -- purple border
    
    edit:SetSize(50, 20)
    edit:SetAutoFocus(false)
    edit:SetText(initialVal)
    edit:SetJustifyH("CENTER")
    edit:SetPoint("LEFT", track, "RIGHT", 10, 0)
    frame.edit = edit
    
    -- Position thumb
    local function updateThumbPosition(val)
        local percent = (val - min) / range
        local xOffset = percent * track:GetWidth()
        thumb:ClearAllPoints()
        thumb:SetPoint("LEFT", track, "LEFT", xOffset - thumbWidth / 2, 0)

        local decimals = getDecimalPlaces(step)
        local formatted = string.format("%." .. decimals .. "f", val)
        if valueText then valueText:SetText(formatted) end
        edit:SetText(formatted)
    end

    updateThumbPosition(initialVal)

    -- Apply value
    local function applyValue(val)
        -- Snap to step
        val = math.floor(val / step + 0.5) * step
        val = math.max(min, math.min(max, val))
        frame.lastValue = val
        CCS.CurrentProfile[key] = val

        -- Format based on step precision
        local function getDecimalPlaces(s)
            local str = tostring(s)
            local dot = string.find(str, ".", 1, true)
            if not dot then return 0 end
            return #str - dot
        end

        local decimals = getDecimalPlaces(step)
        local formatted = string.format("%." .. decimals .. "f", val)

        -- Update UI
        if frame.editBox then
            frame.editBox:SetText(formatted)
        end
        if frame.Value then
            frame.Value:SetText(formatted)
        end

        updateThumbPosition(val)
        CCS:UpdateOption(def, val)
        if def.onChange then def.onChange(val) end
        CCS.lastChangedOption = def.key
        CCS.InitializeModules()
    end

    -- Drag logic
    thumb:SetScript("OnMouseDown", function(self)
        self:SetScript("OnUpdate", function()
            local cursorX = GetCursorPosition()
            local uiScale = thumb:GetEffectiveScale()
            local localX = (cursorX / uiScale) - track:GetLeft()
            local percent = math.max(0, math.min(1, localX / track:GetWidth()))
            local rawValue = min + percent * range

            local snapped = math.floor(rawValue / step + 0.5) * step
            updateThumbPosition(snapped)
        end)
    end)

    thumb:SetScript("OnMouseUp", function(self)
        self:SetScript("OnUpdate", nil)

        local cursorX = GetCursorPosition()
        local uiScale = thumb:GetEffectiveScale()
        local localX = (cursorX / uiScale) - track:GetLeft()
        local percent = math.max(0, math.min(1, localX / track:GetWidth()))
        local rawValue = min + percent * range
        applyValue(rawValue)

        ClearCursor()
    end)
    -- Edit box input
    edit:SetScript("OnEnterPressed", function(self)
        local val = tonumber(self:GetText())
        if val then applyValue(val) end
        self:ClearFocus()
    end)

    -- Safety net: persist last value if thumb release didn't fire cleanly
    frame:SetScript("OnHide", function()
        if frame.lastValue ~= nil then
            -- normalize once before persisting
            local decimals = getDecimalPlaces(step)
            local val = tonumber(string.format("%." .. decimals .. "f", frame.lastValue))
            CCS:UpdateOption(def, val)
        end
    end)

    -- Return container and control
    frame.Value = valueText
    frame.editBox = edit
    frame.updateThumbPosition = updateThumbPosition
    frame.thumb = thumb
    return frame, frame  -- frame acts as the control
end

local function newDivider(def, parent)
    local line = parent:CreateTexture(nil, "ARTWORK")
    line:SetColorTexture(0.4, .1, 0.6, .6)  -- white and semi-transparent
    line:SetHeight(2)
    -- Width will be based on slots * slotWidth
    local width = (def.slots or 1) * 200
    line:SetWidth(width)
    return line
end

-- Dynamic Priority Slots Section
-- Creates a self-managed container for unlimited custom stat priority profiles.
-- Data is stored in CCS.CurrentProfile.priority_slots = {{name, enabled, s1, s2, s3, s4}, ...}
local function newPrioritySlotsSection(def, parent)
    local STAT_OPTIONS = {"Mastery", "CriticalStrike", "Haste", "Versatility"}
    local PRIO_LABELS  = {
        L["1st Priority"] or "1st Priority",
        L["2nd Priority"] or "2nd Priority",
        L["3rd Priority"] or "3rd Priority",
        L["4th Priority"] or "4th Priority",
    }
    local slotW  = GlobalSlotWidth
    local totalW = slotW * 4
    local DIV_H  = 10   -- gap above each slot (divider line)
    local HDR_H  = 34   -- checkbox + name row height
    local STAT_H = 50   -- priority label + stat dropdown height (label ~14px + scaled dropdown ~36px)
    local SLOT_H = DIV_H + HDR_H + STAT_H  -- 94px per slot
    local ADD_H  = 40   -- add-button row height
    local TABS_H = 42   -- spec selector tabs row height (includes 10px top gap)

    -- Which spec's slots are currently shown in this panel. Defaults to the
    -- active spec; user can click tabs to switch to any other spec.
    local viewingSpecIdx = GetSpecialization and GetSpecialization() or 1

    -- Migrate from old flat option keys on first access
    local function ensureSlotsExist()
        if not CCS.CurrentProfile then return end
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
    end

    ensureSlotsExist()

    local function getSlots()
        ensureSlotsExist()
        if not CCS.CurrentProfile then return {} end
        local key = "spec_" .. viewingSpecIdx .. "_priority_slots"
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

    local function calcH()
        local s = getSlots()
        return TABS_H + #s * SLOT_H + ADD_H
    end

    -- Container frame
    local container = CreateFrame("Frame", "CCS_PrioSlotsContainer", parent)
    container:SetSize(totalW, calcH())
    -- Mark so the OnShow finalize loop can set _baseHeight and _initialized
    parent._prioritySlotsContainer = container

    -- Per-slot widget cache: slotWidgets[n] = {div, cb, lbl, eb, rm, dds={}, dlbls={}}
    local slotWidgets = {}
    container._slotWidgets = slotWidgets

    local function RebuildSlots()
        local slots = getSlots()
        local newH  = calcH()
        container:SetHeight(newH)

        if container._initialized then
            local sc = parent
            sc:SetHeight(container._baseHeight + newH)
            C_Timer.After(0, function()
                scrollFrame:UpdateScrollChildRect()
                UpdateScrollbarVisibility(scrollFrame)
            end)
        end

        local borderColor = CCS.StyleColor and CCS.StyleColor.border or {0.4, 0.1, 0.6, 0.6}

        -- Spec selector tabs
        do
            local numSpecs   = GetNumSpecializations and GetNumSpecializations() or 0
            local activeSpec = GetSpecialization and GetSpecialization() or 1
            if numSpecs > 0 then
                if not container._specTabs then container._specTabs = {} end
                local tabAreaW = totalW - 20   -- 10px left + right margin, matching slot content
                local tabW = tabAreaW / numSpecs
                for i = 1, numSpecs do
                    local specName, specIcon
                    if GetSpecializationInfo then
                        local _, n, _, icn = GetSpecializationInfo(i)
                        specName = n
                        specIcon = icn
                    end
                    specName = specName or ("Spec " .. i)
                    if i == activeSpec then specName = specName .. "  *" end

                    -- Create button on first pass
                    if not container._specTabs[i] then
                        local btn = CreateFrame("Button", "CCSbtn_spectab_" .. i, container, "BackdropTemplate")
                        btn:SetText(specName)
                        CCS.SkinButton(btn)
                        container._specTabs[i] = btn
                        -- Spec icon texture (left side of tab)
                        btn._icon = btn:CreateTexture(nil, "ARTWORK")
                        btn._icon:SetSize(22, 22)
                        btn._icon:SetPoint("LEFT", btn, "LEFT", 5, 0)
                        -- Offset the text label to sit after the icon
                        local fs = btn:GetFontString()
                        if fs then
                            fs:ClearAllPoints()
                            fs:SetPoint("LEFT", btn, "LEFT", 32, 0)
                            fs:SetPoint("RIGHT", btn, "RIGHT", -4, 0)
                        end
                        do
                            local ci = i
                            btn:SetScript("OnClick", function()
                                viewingSpecIdx = ci
                                RebuildSlots()
                            end)
                        end
                    else
                        -- Update text for existing button (active-spec marker may have moved)
                        local fs = container._specTabs[i]:GetFontString()
                        if fs then fs:SetText(specName) end
                        container._specTabs[i]:Show()
                    end

                    local btn = container._specTabs[i]
                    -- Update spec icon texture
                    if btn._icon then
                        if specIcon then
                            btn._icon:SetTexture(specIcon)
                            btn._icon:Show()
                        else
                            btn._icon:Hide()
                        end
                    end
                    btn:ClearAllPoints()
                    btn:SetPoint("TOPLEFT", container, "TOPLEFT", 10 + (i - 1) * tabW + 1, -10)
                    btn:SetSize(tabW - 2, TABS_H - 14)
                    if i == viewingSpecIdx then
                        btn:SetBackdropColor(unpack(CCS.StyleColor.normal))
                    else
                        btn:SetBackdropColor(0.17, 0.17, 0.17, 0.9)
                    end
                    btn._isActive = (i == viewingSpecIdx)
                end
                for i = numSpecs + 1, #container._specTabs do
                    container._specTabs[i]:Hide()
                end
            end
        end

        -- Hide widgets for slots that no longer exist
        for n = #slots + 1, #slotWidgets do
            local w = slotWidgets[n]
            if w then
                if w.div  then w.div:Hide()  end
                if w.cb   then w.cb:Hide()   end
                if w.lbl  then w.lbl:Hide()  end
                if w.eb   then w.eb:Hide()   end
                if w.rm   then w.rm:Hide()   end
                if w.dds  then for _, dd in ipairs(w.dds)   do dd:Hide() end end
                if w.dlbls then for _, dl in ipairs(w.dlbls) do dl:Hide() end end
            end
        end

        -- Create or update each slot
        for n, slot in ipairs(slots) do
            if not slotWidgets[n] then slotWidgets[n] = {} end
            local w    = slotWidgets[n]
            local yTop = -(n - 1) * SLOT_H - TABS_H   -- top of this slot's block (below tabs)
            local yHdr = yTop - DIV_H                 -- header row Y
            local yLbl = yHdr - HDR_H                 -- stat priority label Y (dropdowns anchor below)

            -- Divider line
            if not w.div then
                w.div = container:CreateTexture(nil, "ARTWORK")
                w.div:SetHeight(2)
                w.div:SetWidth(totalW - 20)
            end
            w.div:SetVertexColor(unpack(borderColor))
            w.div:ClearAllPoints()
            w.div:SetPoint("TOPLEFT", container, "TOPLEFT", 10, yTop)
            w.div:Show()

            -- Enabled checkbox
            local cbName = "CCScb_prio_" .. n
            if not w.cb then
                w.cb = _G[cbName] or CreateFrame("CheckButton", cbName, container, "BackdropTemplate")
                w.cb:SetSize(24, 24)
                CCS.SkinCheckbox(w.cb)
            end
            w.cb:SetParent(container)
            w.cb:ClearAllPoints()
            w.cb:SetPoint("TOPLEFT", container, "TOPLEFT", 6, yHdr - 5)
            w.cb:SetChecked(slot.enabled == true)
            w.cb:Show()
            do
                local capturedSlot = slot
                w.cb:SetScript("OnClick", function(self)
                    capturedSlot.enabled = self:GetChecked()
                    CCS.InitializeModules()
                end)
            end

            -- "Slot N:" label
            if not w.lbl then
                w.lbl = container:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
            end
            w.lbl:ClearAllPoints()
            w.lbl:SetPoint("LEFT", w.cb, "RIGHT", 4, 0)
            w.lbl:SetText((L["Slot"] or "Slot ").." " .. n .. ":")
            w.lbl:Show()

            -- Name EditBox (typed, no dropdown)
            local ebName = "CCSeb_prio_" .. n
            if not w.eb then
                w.eb = _G[ebName] or CreateFrame("EditBox", ebName, container, "InputBoxTemplate, BackdropTemplate")
                if w.eb.Left   then w.eb.Left:Hide()   end
                if w.eb.Middle then w.eb.Middle:Hide() end
                if w.eb.Right  then w.eb.Right:Hide()  end
                w.eb:SetBackdrop({
                    bgFile   = "Interface\\DialogFrame\\UI-DialogBox-Background",
                    edgeFile = "Interface\\AddOns\\ChonkyCharacterSheet\\Media\\Textures\\UI-Tooltip-SquareBorder.blp",
                    tile = true, tileSize = 16, edgeSize = 16,
                    insets = { left = 4, right = 4, top = 4, bottom = 4 }
                })
                w.eb:SetBackdropColor(0.1, 0.1, 0.1, 1)
                w.eb:SetSize(180, 22)
                w.eb:SetAutoFocus(false)
            end
            w.eb:SetParent(container)
            w.eb:SetBackdropBorderColor(unpack(borderColor))
            w.eb:ClearAllPoints()
            w.eb:SetPoint("LEFT", w.lbl, "RIGHT", 8, 0)
            w.eb:SetText(slot.name or ("Slot " .. n))
            w.eb:SetTextInsets(6, 6, 0, 0)
            w.eb:Show()
            do
                local capturedSlot = slot
                w.eb:SetScript("OnEnterPressed", function(self)
                    capturedSlot.name = self:GetText()
                    self:ClearFocus()
                    CCS.InitializeModules()
                end)
                w.eb:SetScript("OnEditFocusLost", function(self)
                    capturedSlot.name = self:GetText()
                    CCS.InitializeModules()
                end)
            end

            -- Remove button
            local rmName = "CCSbtn_priors_" .. n
            if not w.rm then
                w.rm = _G[rmName] or CreateFrame("Button", rmName, container, "BackdropTemplate")
                w.rm:SetSize(120, 22)
                w.rm:SetText(REMOVE or "Remove")  -- set text before skin so GetFontString() is non-nil
                CCS.SkinButton(w.rm)
            end
            w.rm:SetParent(container)
            w.rm:ClearAllPoints()
            w.rm:SetPoint("TOPRIGHT", container, "TOPRIGHT", -6, yHdr - 5)
            w.rm:Show()
            do
                local capturedIdx = n
                w.rm:SetScript("OnClick", function()
                    table.remove(getSlots(), capturedIdx)
                    RebuildSlots()
                end)
            end

            -- 4 Stat Dropdowns (label first, dropdown anchored below it — mirrors newDropdown pattern)
            if not w.dds   then w.dds   = {} end
            if not w.dlbls then w.dlbls = {} end

            for i = 1, 4 do
                local ddName = "CCSdd_prio_" .. n .. "_" .. i

                -- Priority label: positioned absolutely at yLbl within the container
                if not w.dlbls[i] then
                    w.dlbls[i] = container:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
                end
                w.dlbls[i]:ClearAllPoints()
                w.dlbls[i]:SetPoint("TOPLEFT", container, "TOPLEFT", (i - 1) * slotW + 10, yLbl)
                w.dlbls[i]:SetText(PRIO_LABELS[i])
                w.dlbls[i]:Show()

                -- Dropdown: anchored to its label's BOTTOMLEFT (same as newDropdown)
                if not w.dds[i] then
                    w.dds[i] = _G[ddName] or CreateFrame("Frame", ddName, container, "UIDropDownMenuTemplate, BackdropTemplate")
                    CCS.SkinDropdown(w.dds[i], ddName)
                    UIDropDownMenu_SetWidth(w.dds[i], slotW - 75)
                    w.dds[i]:SetScale(0.75)
                    _G[ddName .. "Text"]:SetFont(CCS:GetDefaultFontForLocale(), 14, CCS.textoutline)
                end
                w.dds[i]:SetParent(container)
                w.dds[i]:ClearAllPoints()
                w.dds[i]:SetPoint("TOPLEFT", w.dlbls[i], "BOTTOMLEFT", -10, -2)
                w.dds[i]:Show()

                do
                    local capturedSlot = slot
                    local capturedI    = i
                    local capturedDD   = w.dds[i]
                    UIDropDownMenu_Initialize(capturedDD, function()
                        for _, v in ipairs(STAT_OPTIONS) do
                            local info = UIDropDownMenu_CreateInfo()
                            info.text  = L[v] or v
                            info.value = v
                            info.func  = function()
                                capturedSlot["s" .. capturedI] = v
                                UIDropDownMenu_SetSelectedValue(capturedDD, v)
                                CCS.InitializeModules()
                            end
                            UIDropDownMenu_AddButton(info)
                        end
                    end)
                    UIDropDownMenu_SetSelectedValue(capturedDD, slot["s" .. i] or STAT_OPTIONS[i])
                end
            end
        end

        -- "Add Priority Slot" button (always at the bottom)
        local addName = "CCSbtn_prioradd"
        if not container._addBtn then
            container._addBtn = _G[addName] or CreateFrame("Button", addName, container, "BackdropTemplate")
            container._addBtn:SetSize(totalW - 20, 28)
            container._addBtn:SetText("+ ".. (L["Add Priority Slot"] or "Add Priority Slot"))  -- set text before skin
            CCS.SkinButton(container._addBtn)
            container._addBtn:SetScript("OnClick", function()
                table.insert(getSlots(), {
                    name    = CHANNEL_CATEGORY_CUSTOM or "Custom",
                    enabled = false,
                    s1      = "Mastery",
                    s2      = "CriticalStrike",
                    s3      = "Haste",
                    s4      = "Versatility",
                })
                RebuildSlots()
            end)
        end
        local addY = -(#slots * SLOT_H) - TABS_H - 6
        container._addBtn:ClearAllPoints()
        container._addBtn:SetPoint("TOPLEFT", container, "TOPLEFT", 10, addY)
        container._addBtn:Show()
    end

    -- Store rebuild function for external refresh (e.g. profile switches)
    container._rebuildSlots = RebuildSlots
    -- Sync viewed spec to the currently active spec, then rebuild.
    -- Called when the player changes spec in-game.
    container._syncActiveSpec = function()
        viewingSpecIdx = GetSpecialization and GetSpecialization() or 1
        RebuildSlots()
    end

    RebuildSlots()
    return container, container
end

function CCS:RefreshPrioritySlotColors()
    if not CCS_PrioSlotsContainer then return end

    local normalColor    = CCS.StyleColor.normal
    local highlightColor = CCS.StyleColor.highlight
    local borderColor    = CCS.StyleColor.border
    local pushedColor    = CCS.DarkenColor(normalColor, 0.25)

    local slotWidgets = CCS_PrioSlotsContainer._slotWidgets
    local specTabs    = CCS_PrioSlotsContainer._specTabs
    local addBtn      = CCS_PrioSlotsContainer._addBtn

    -- Update Slot widgets
    if slotWidgets then
        for _, w in ipairs(slotWidgets) do
            if w.div then
                w.div:SetVertexColor(unpack(borderColor))
            end
            if w.cb then
                CCS.SkinCheckbox(w.cb)
            end
            if w.lbl then
                w.lbl:SetTextColor(1, 1, 1, 1)
            end
            if w.eb then
                w.eb:SetBackdropBorderColor(unpack(borderColor))
            end
            if w.rm then
                CCS.SkinButton(w.rm)
            end
            if w.dlbls then
                for _, dl in ipairs(w.dlbls) do
                    dl:SetTextColor(1, 1, 1, 1)
                end
            end
            if w.dds then
                for _, dd in ipairs(w.dds) do
                    dd:SetBackdropBorderColor(unpack(borderColor))

                    -- Dropdown text
                    local fs = _G[dd:GetName() .. "Text"]
                    if fs then fs:SetTextColor(1, 1, 1, 1) end

                    -- Dropdown arrow
                    local arrow = _G[dd:GetName() .. "Button"]
                    if arrow then
                        local normalTex = arrow:GetNormalTexture()
                        if normalTex then
                            normalTex:SetVertexColor(unpack(normalColor))
                        end

                        arrow.normalColor    = normalColor
                        arrow.highlightColor = highlightColor
                        arrow.pushedColor    = pushedColor
                    end
                end
            end
        end
    end

    -- Update Spec Tabs
    if specTabs then
        for _, tab in ipairs(specTabs) do
        
            if tab:IsShown() then
                CCS.SkinButton(tab)
                if tab._isActive then
                    tab:SetBackdropColor(unpack(normalColor))
                else
                    tab:SetBackdropColor(0.17, 0.17, 0.17, 0.9)
                end
            end
        end
    end

    -- Update Priority Slot button
    if addBtn then
        CCS.SkinButton(addBtn)
    end
end

function CCS:RefreshOptionsSkins()
    local normalColor = CCS.StyleColor.normal
    local highlightColor = CCS.StyleColor.highlight
    local borderColor = CCS.StyleColor.border
    local pushedColor = CCS.DarkenColor(normalColor, 0.25)
	
    for _, def in ipairs(ns.optionDefs) do
        if def.frame then
            if def.type == "checkbox" then
                def.frame:SetBackdropBorderColor(unpack(borderColor))
                local hl = def.frame:GetHighlightTexture()
                if hl then
                    hl:SetVertexColor(unpack(highlightColor))
                end
			elseif def.type == "divider" then
				def.frame:SetColorTexture(unpack(borderColor))
			elseif def.type == "header" then
				-- future
            elseif def.type == "slider"then
				 if def.frame.thumb then def.frame.thumb:SetBackdropColor(unpack(highlightColor)) end
                 if def.frame.edit then def.frame.edit:SetBackdropBorderColor(unpack(borderColor)) end
            elseif def.type == "button" then
                    CCS.SkinButton(def.frame)
            elseif def.type == "dropdown" or def.type == "font" then
                def.frame:SetBackdropBorderColor(unpack(borderColor))
                local arrow = _G["CCSdd"..def.key.. "Button"]
                if arrow ~= nil then
                    local normal = arrow:GetNormalTexture()
                    normal:SetVertexColor(unpack(normalColor))
                    arrow.normalColor = normalColor
                    arrow.highlightColor = highlightColor
                    arrow.pushedColor = pushedColor
                end
            elseif def.type == "color" and def.frame.texture and type(value) == "table" then
                -- ignore at the moment.
            end
        end
    end

    -- Refresh the priority slot option colors
    if CCS_PrioSlotsContainer and CCS_PrioSlotsContainer._slotWidgets then
        CCS:RefreshPrioritySlotColors()
    end
end

function CCS:RefreshCategoryButtonColors()
    local normalColor    = {0.1, 0.1, 0.1, 1} -- This will be the backgroundColor in the future
    local highlightColor = CCS.StyleColor.highlight
    local selectedColor  = CCS.DarkenColor(CCS.StyleColor.normal, .5)

    for cat, btn in pairs(categoryButtons) do
        if cat == selectedCategory then
            btn.bg:SetColorTexture(unpack(selectedColor))
        else
            btn.bg:SetColorTexture(unpack(normalColor))
        end

        -- Update hover scripts to use new colors
        btn:SetScript("OnEnter", function(self)
            if cat ~= selectedCategory then
                self.bg:SetColorTexture(unpack(highlightColor))
            end
        end)

        btn:SetScript("OnLeave", function(self)
            if cat ~= selectedCategory then
                self.bg:SetColorTexture(unpack(normalColor))
            end
        end)

        btn:SetScript("OnClick", function()
            selectedCategory = cat

            for _, child in pairs(categoryScrollChildren) do child:Hide() end
            local activeChild = categoryScrollChildren[cat]
            if activeChild then
                activeChild:Show()
                scrollFrame:SetScrollChild(activeChild)
                
                -- Update scrollbar visibility
                C_Timer.After(0, function()
                    scrollFrame:UpdateScrollChildRect()
                    UpdateScrollbarVisibility(scrollFrame)
                end)

            end

            for name, b in pairs(categoryButtons) do
                if name == selectedCategory then
                    b.bg:SetColorTexture(unpack(selectedColor)) -- selected color
                else
                    b.bg:SetColorTexture(unpack(normalColor)) -- default
                end
            end
        end)

        
    end
end

function CCS.UpdateOptionsFrame()
    local borderColor = CCS.StyleColor.border
    CCS:SkinBlizzardButton(closeBtn, "x", 26)
    frame:SetBackdropBorderColor(unpack(borderColor))   -- purple border
    chkline:SetColorTexture(unpack(CCS.DarkenColor(borderColor, .5)))
    CCS.SkinButton(defaultsBtn)
    CCS.SkinButton(exportBtn)
    CCS.SkinButton(importBtn)
    CCS.SkinDropdown(deleteProfileDropdown, "CCS_DeleteProfileDropdown")
    CCS.SkinDropdown(copyFromDropdown, "CCS_CopyFromDropdown")
    CCS:RefreshOptionsSkins()
    CCS:RefreshCategoryButtonColors()
end


-- Build controls and populate UI elements with runtime profile settings
frame:SetScript("OnShow", function(self)
    if self.optionsLoaded then return end
    self.optionsLoaded = true
    self:SetScale(option("optionsheetscale") or 1)

    -- Ensure profile exists
    CCS.CurrentProfile = CCS.CurrentProfile or (function()
        local charKey = CCS:GetProfileName()
        ChonkyCharacterSheetDB.profiles[charKey] = ChonkyCharacterSheetDB.profiles[charKey] or {}
        return ChonkyCharacterSheetDB.profiles[charKey]
    end)()

    local fontPath = CCS:GetDefaultFontForLocale()
    _G["CCS_FONT_TEST"]:SetFont(fontPath, 30)

    local slotWidth = GlobalSlotWidth or 200
    local maxSlots = 4

    -- Control creators & default heights
    local controlCreators = {
        header = newHeader,
        button = newButton,
        divider = newDivider,
        checkbox = newCheckbox,
        dropdown = newDropdown,
        slider = newSlider,
        font = newFontSelector,  -- custom scroll dropdown
        color = newColorPicker,
    }
    local controlHeights = {
        header = 30, divider = 10, checkbox = 45, dropdown = 45,
        slider = 45, font = 45, color = 45
    }

    -- Dispatch wrappers: use control methods if present
    local function CCS_DD_SetSelectedValue(frame, value)
        if frame and frame.isCCSScrollDropdown and frame.SetSelectedValue then
            frame:SetSelectedValue(value)
        else
            UIDropDownMenu_SetSelectedValue(frame, value)
        end
    end

    local function CCS_DD_SetText(frame, text)
        if frame and frame.isCCSScrollDropdown and frame.SetText then
            frame:SetText(text)
        else
            UIDropDownMenu_SetText(frame, text)
        end
    end

    -- Layout state per category
    local layoutState = {}
    for cat, scrollChild in pairs(categoryScrollChildren) do
        layoutState[cat] = {
            currentX = 0,
            currentY = -20,
            rowControls = {},
            scrollChild = scrollChild
        }
    end

    local function placeRow(cat)
        local state = layoutState[cat]
        if #state.rowControls == 0 then return end
        local rowHeight = 0
        for _, ctrl in ipairs(state.rowControls) do
            rowHeight = math.max(rowHeight, ctrl.height)
        end
        for _, ctrl in ipairs(state.rowControls) do
            local yOffset = state.currentY - (rowHeight - ctrl.height)/2
            ctrl.container:SetPoint("TOPLEFT", state.scrollChild, "TOPLEFT", ctrl.x, yOffset)
        end
        state.currentY = state.currentY - rowHeight
        state.currentX = 0
        state.rowControls = {}
    end

    -- Iterate over optionDefs
    for _, def in ipairs(ns.optionDefs) do
        if def.ver and bit.band(def.ver, currentVersion) == 0 then
            -- skip this option
        else
            if def.cat == "IGNORE" then
                local frameContainer, ctrlWidget = controlCreators[def.type](def, _G["CCS_Options"], 12)
                def.container = frameContainer
                def.frame = ctrlWidget or frameContainer

                -- Mark custom font dropdown
                if def.type == "font" and def.frame then
                    def.frame.isCCSScrollDropdown = true
                end

                if def.key == "optionsheetscale" then
                    def.frame:SetPoint("TOPRIGHT", _G["CCS_Options"], "TOPRIGHT", -25, -9)
                    def.frame:Show()
                elseif def.key == "globalprofile" then
                    def.frame:SetPoint("TOPLEFT", _G["CCS_DeleteProfileDropdown"], "BOTTOMLEFT", 0, -2)
                    def.frame.Text:SetFont(CCS:GetDefaultFontForLocale(), 10, "OUTLINE")
                    if option("showfontshadow") == true then
                        def.frame.Text:SetShadowColor(unpack(option("fontshadowcolor") or {0,0,0,1}))
                        def.frame.Text:SetShadowOffset(option("fontshadowx") or 0, option("fontshadowy") or 0)
                    end	                                        
                    def.frame:Show()
                end
            else
                local cat = (def.cat and categoryScrollChildren[def.cat]) and def.cat or "GENERAL"
                local state = layoutState[cat]
                local scrollChild = state.scrollChild
                local wSlots = def.slots or 1

                 -- Special case: self-managed dynamic priority slots section
                if def.type == "priority_slots_section" then
                    placeRow(cat)  -- flush any pending row first
                    local container = newPrioritySlotsSection(def, scrollChild)
                    def.container = container
                    def.frame     = container
                    local containerY = state.currentY
                    container:SetPoint("TOPLEFT", scrollChild, "TOPLEFT", 0, containerY)
                    container._baseHeight = math.abs(containerY)
                    state.currentY = containerY - container:GetHeight()
                else
                
                    local controlHeight = controlHeights[def.type] or 50

                    if (def.type == "header" and def.slots == 4) or (def.type == "divider" and def.slots == 4) or state.currentX + wSlots > maxSlots then
                        placeRow(cat)
                    end

                    -- Create control
                    local frameContainer, ctrlWidget = controlCreators[def.type](def, scrollChild, controlHeight)
                    def.container = frameContainer

                    -- For dropdown/font, ensure def.frame is the actual interactive widget
                    if def.type == "dropdown" or def.type == "font" then
                        def.frame = ctrlWidget or frameContainer.dropdown or frameContainer
                    else
                        def.frame = ctrlWidget or frameContainer
                    end

                    -- Mark custom font dropdown
                    if def.type == "font" and def.frame then
                        def.frame.isCCSScrollDropdown = true
                    end

                    -- Load value from profile
                    local value = (CCS.CurrentProfile[def.key] == nil) and def.default or CCS.CurrentProfile[def.key]
                    if type(def.default) == "table" then
                        local defaultTbl = def.default
                        local savedTbl = type(value) == "table" and value or {}
                        local valueToUse = {}
                        for i = 1, #defaultTbl do
                            valueToUse[i] = savedTbl[i] ~= nil and savedTbl[i] or defaultTbl[i]
                        end
                        value = valueToUse
                        if def.type == "color" then
                            value[4] = value[4] or 1
                        end
                    elseif def.type == "dropdown" or def.type == "font" then
                        if value == nil or value == "" then
                            value = def.default
                        end
                    end

                    -- Update runtime profile
                    CCS:UpdateOption(def, value)

                    -- Populate control
                    if def.type == "slider" and ctrlWidget and ctrlWidget.updateThumbPosition then
                        local numVal = tonumber(string.format("%.2f", tonumber(value) or 0))
                        ctrlWidget.updateThumbPosition(numVal)

                    elseif def.type == "checkbox" and def.frame.SetChecked then
                        def.frame:SetChecked(CCS.CurrentProfile[def.key] == true)

                    elseif def.type == "dropdown" or def.type == "font" then
                        -- For font dropdowns, value is a font path; compute display name
                        local display = value
                        if def.type == "font" then
                            local name = CCS.fonts and CCS.fonts[value] and value or (CCS.fonts and next(CCS.fonts)) -- safety
                            local pathToName = CCS.fonts and (function()
                                local t = {}
                                for n, p in pairs(CCS.fonts) do t[p] = n end
                                return t
                            end)() or {}
                            local fontName = pathToName[value] or value
                            display = (CCS.fontLabels and CCS.fontLabels[fontName] and CCS.fontLabels[fontName][GetLocale()]) or fontName
                        end

                        CCS_DD_SetSelectedValue(def.frame, value)   -- routes to custom or Blizzard
                        CCS_DD_SetText(def.frame, display)

                    elseif def.type == "color" and def.frame.texture and type(value) == "table" then
                        def.frame.texture:SetColorTexture(value[1], value[2], value[3], value[4] or 1)
                    end

                    table.insert(state.rowControls, {
                        container = frameContainer,
                        height = controlHeight,
                        x = state.currentX * slotWidth
                    })
                    state.currentX = state.currentX + wSlots

                    if state.currentX >= maxSlots  or def.type == "divider" then -- or def.type == "header"
                        placeRow(cat)
                    end
                end -- end: priority_slots_section else
            end -- end: if def.cat == "IGNORE"
        end -- end: if def.ver
    end -- end: for loop

    -- Finalize each scrollChild
    for cat, state in pairs(layoutState) do
        placeRow(cat)
        state.scrollChild:SetHeight(math.abs(state.currentY))
        -- Allow priority slots container to resize scroll child dynamically
        if state.scrollChild._prioritySlotsContainer then
            state.scrollChild._prioritySlotsContainer._initialized = true
        end
    end

    CCS:RefreshOptionsUI()
    CCS.UpdateOptionsFrame() -- This just applies the skins/styles
    UpdateScrollbarVisibility(scrollFrame)
end)

frame:SetScript("OnHide", function(self)
    if not ns.optionDefs or not CCS.CurrentProfile then return end
    local CURRENT_VERSION = CCS.GetCurrentVersion() 

    for _, def in ipairs(ns.optionDefs) do
        if not def.key or (def.ver and bit.band(def.ver, CURRENT_VERSION) == 0) then
            -- skip options without a key or not for this version of wow.
        else
            local currentValue

            if def.type == "slider" then
                -- Custom slider: use lastValue or fallback to profile/default
                if def.frame and def.frame.lastValue then
                    currentValue = def.frame.lastValue
                else
                    currentValue = CCS.CurrentProfile[def.key] or def.default
                end

            elseif def.type == "checkbox" then
                -- Make sure def.frame exists and is a CheckButton
                if def.frame and def.frame.GetChecked then
                    currentValue = def.frame:GetChecked()
                else
                    currentValue = CCS.CurrentProfile[def.key] or false
                end

            elseif def.type == "dropdown" or def.type == "font" then
                if def.frame then
                    local val
                    if def.frame.isCCSScrollDropdown and def.frame.GetSelectedValue then
                        -- custom scroll dropdown: use its method
                        val = def.frame:GetSelectedValue()
                    else
                        -- native Blizzard dropdown
                        val = UIDropDownMenu_GetSelectedValue(def.frame)
                    end
                    currentValue = val ~= nil and val or def.default
                else
                    currentValue = def.value ~= nil and def.value or def.default
                end

            elseif def.type == "color" then
                currentValue = CCS.CurrentProfile[def.key] or {1, 1, 1, 1}
                for i = 1, 4 do
                    if not currentValue[i] then
                        currentValue[i] = (i == 4) and 1 or 1
                    end
                end

            else
                if type(def.default) == "table" then
                    currentValue = {}
                    for i = 1, #def.default do
                        currentValue[i] = def.value and def.value[i] or def.default[i]
                    end
                else
                    currentValue = def.value ~= nil and def.value or def.default
                end
            end

            CCS:UpdateOption(def, currentValue)
        end
    end

    if _G["ccsrf_sf"] ~= nil then
        ccsrf_sf:Hide()
    end

end)

-- Launcher frame for Blizzard Option AddOns panel
--[[
do
    local launcherFrame = CreateFrame("Frame")
    launcherFrame.name = addonName

    local desc = launcherFrame:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    desc:SetPoint("TOP", 16, -16)
    desc:SetText(L["CLICK_OPTIONS"])

    local cbtn = CreateFrame("Button", nil, launcherFrame)
    cbtn:SetSize(256,256)
    cbtn:SetPoint("TOP", launcherFrame, "TOP", 0, -35)

    local launchtex = cbtn:CreateTexture(nil, "ARTWORK") 
    launchtex:SetSize(256,256)
    launchtex:SetAllPoints(cbtn)
    launchtex:SetTexture("Interface\\AddOns\\ChonkyCharacterSheet\\Media\\Textures\\chonky.png")


    cbtn:SetScript("OnClick", function()
        -- Close Blizzard Interface Options
        if IsOptionFrameOpen() then
           ToggleFrame(SettingsPanel)
        end
        
        if not frame:IsShown() then
            frame:Show()
            frame:SetPropagateKeyboardInput(true)
        end
    end)

    local btn = CreateFrame("Button", nil, launcherFrame, "BackdropTemplate")
    btn:SetSize(190, 24)
    btn:SetPoint("TOP", launchtex, "BOTTOM", 0, -25)
    btn:SetText(L["OPEN_OPTIONS"])
    CCS.SkinButton(btn)
    btn:SetScript("OnClick", function()
        -- Close Blizzard Interface Options
        if IsOptionFrameOpen() then
           ToggleFrame(SettingsPanel)
        end
        
        if not frame:IsShown() then
            frame:Show()
            frame:SetPropagateKeyboardInput(true)
        end
    end)

    -- Create the label
    local discordLabel = launcherFrame:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    discordLabel:SetPoint("TOP", btn, "BOTTOM", 0, -25)
    discordLabel:SetText("|cff3399ffhttps://discord.gg/bSyqqa7RC4|r")
    discordLabel:SetJustifyH("CENTER")
    discordLabel:SetWidth(300)
    discordLabel:SetWordWrap(true)

    -- Create the hidden EditBox
    local discordEditBox = CreateFrame("EditBox", nil, launcherFrame, "InputBoxTemplate")
    discordEditBox:SetSize(280, 20)
    discordEditBox:SetAutoFocus(true)
    discordEditBox:SetPoint("TOP", discordLabel, "BOTTOM", 0, -5)
    discordEditBox:SetText("https://discord.gg/bSyqqa7RC4")
    discordEditBox:Hide()

    -- Behavior: show EditBox on label click
    discordLabel:EnableMouse(true)
    discordLabel:SetScript("OnMouseUp", function()
        discordEditBox:Show()
        discordEditBox:SetFocus()
        discordEditBox:HighlightText()
    end)

    -- Hide EditBox when it loses focus
    discordEditBox:SetScript("OnEditFocusLost", function(self)
        self:Hide()
    end)

    if InterfaceOptions_AddCategory then
        InterfaceOptions_AddCategory(launcherFrame)
    else
        local category, layout = Settings.RegisterCanvasLayoutCategory(launcherFrame, launcherFrame.name)
        Settings.RegisterAddOnCategory(category)
    end
end
--]]
