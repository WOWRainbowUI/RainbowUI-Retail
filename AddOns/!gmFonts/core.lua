-- it was a small addon for adding my preferred fonts in LibSharedMedia
-- now is also an addon to change your UI default fonts.

-- the most important parts of the code (and probably the well written ones :) is taken by "tekticles" http://www.wowinterface.com/downloads/info8786-tekticles.html

-- gmFonts: change default UI fonts and/or add SharedMedia fonts
local ADDON = ...
local TITLE = "字體"
local FONT_PATH = "Interface\\AddOns\\" .. ADDON .. "\\fonts\\"
local LSM = LibStub and LibStub("LibSharedMedia-3.0", true)

-- SavedVariables: { family = "Ubuntu", lsm = nil, delta = 0 }
GMFONTS = GMFONTS or {}

local function RainbowDefaults()
    local path = "Interface\\Addons\\SharedMedia_Rainbow\\fonts\\bHEI00M\\bHEI00M.ttf"
    for _, key in ipairs({"N", "B", "BI", "I", "NR"}) do GMFONTS[key] = path end
    GMFONTS.delta = 2
    GMFONTS.rainbowInitialized = true
end
local function ClearLegacyPaths()
    for _, key in ipairs({"N", "B", "BI", "I", "NR"}) do GMFONTS[key] = nil end
    GMFONTS.rainbowInitialized = true
end


-- Built-in font families: N = normal, B = bold, BI = bold italic, I = italic
local FAMILIES = {
	["Ubuntu"]       = { N = "Ubuntu-R.ttf",            B = "Ubuntu-B.ttf",          BI = "Ubuntu-BI.ttf",             I = "Ubuntu-RI.ttf" },
	["Ubuntu Mono"]  = { N = "UbuntuMono-R.ttf",        B = "UbuntuMono-B.ttf",      BI = "UbuntuMono-BI.ttf",         I = "UbuntuMono-RI.ttf" },
	["Ubuntu Light"] = { N = "Ubuntu-L.ttf",            B = "Ubuntu-M.ttf",          BI = "Ubuntu-MI.ttf",             I = "Ubuntu-LI.ttf" },
	["Carlito"]      = { N = "Carlito-Regular.ttf",     B = "Carlito-Bold.ttf",      BI = "Carlito-BoldItalic.ttf",    I = "Carlito-Italic.ttf" },
	["PT Sans"]      = { N = "PT_Sans-Web-Regular.ttf", B = "PT_Sans-Web-Bold.ttf",  BI = "PT_Sans-Web-BoldItalic.ttf", I = "PT_Sans-Web-Italic.ttf" },
	["ComicNeue"]    = { N = "ComicNeue-Regular.ttf",   B = "ComicNeue-Bold.ttf",    BI = "ComicNeue-Bold.ttf",        I = "ComicNeue-Regular.ttf" },
	["Candara"]      = { N = "Candara.ttf",             B = "Candarab.ttf",          BI = "Candaraz.ttf",              I = "Candarai.ttf" },
	["Verdana"]      = { N = "Verdana.TTF",             B = "Verdanab.TTF",          BI = "Verdanaz.TTF",              I = "Verdanai.TTF" },
	["Laurel"]       = { N = "lauren-normal.ttf",       B = "lauren-bold.ttf",       BI = "lauren-bold-italic.ttf",    I = "lauren-italic.ttf" },
	["Lato"]         = { N = "Lato-Regular.ttf",        B = "Lato-Bold.ttf",         BI = "Lato-BoldItalic.ttf",       I = "Lato-Italic.ttf" },
	["Noto Serif"]   = { N = "NotoSerif-Regular.ttf",   B = "NotoSerif-Bold.ttf",    BI = "NotoSerif-BoldItalic.ttf",  I = "NotoSerif-Italic.ttf" },
	["Noto Sans"]    = { N = "NotoSans-Regular.ttf",    B = "NotoSans-Bold.ttf",     BI = "NotoSans-BoldItalic.ttf",   I = "NotoSans-Italic.ttf" },
	["Roboto"]       = { N = "Roboto-Regular.ttf",      B = "Roboto-Bold.ttf",       BI = "Roboto-BoldItalic.ttf",     I = "Roboto-Italic.ttf" },
	["OpenDyslexic"] = { N = "OpenDyslexic-Regular.otf", B = "OpenDyslexic-Bold.otf", BI = "OpenDyslexic-Bold-Italic.otf", I = "OpenDyslexic-Italic.otf" },
}

-- Blizzard font objects to change, with their style key
local FONT_OBJECTS = {
	{"AchievementFont_Small","B"}, {"FriendsFont_Large","N"}, {"FriendsFont_Normal","N"},
	{"FriendsFont_Small","N"}, {"FriendsFont_UserText","NR"}, {"GameTooltipHeader","B"},
	{"GameFont_Gigantic","B"}, {"GameNormalNumberFont","B"}, {"InvoiceFont_Med","I"},
	{"InvoiceFont_Small","I"}, {"MailFont_Large","I"}, {"NumberFont_OutlineThick_Mono_Small","NR"},
	{"NumberFont_Outline_Huge","NR"}, {"NumberFont_Outline_Large","NR"}, {"NumberFont_Outline_Med","NR"},
	{"NumberFont_Shadow_Med","N"}, {"NumberFont_Shadow_Small","N"}, {"QuestFont_Shadow_Small","N"},
	{"QuestFont_Large","N"}, {"QuestFont_Shadow_Huge","B"}, {"QuestFont_Super_Huge","B"},
	{"ReputationDetailFont","B"}, {"SpellFont_Small","B"}, {"SystemFont_InverseShadow_Small","B"},
	{"SystemFont_Large","N"}, {"SystemFont_Med1","N"}, {"SystemFont_Med2","I"}, {"SystemFont_Med3","N"},
	{"SystemFont_OutlineThick_Huge2","N"}, {"SystemFont_OutlineThick_Huge4","BI"},
	{"SystemFont_OutlineThick_WTF","BI"}, {"SystemFont_Outline_Small","NR"},
	{"SystemFont_Shadow_Huge1","B"}, {"SystemFont_Shadow_Huge3","B"}, {"SystemFont_Shadow_Large","N"},
	{"SystemFont_Shadow_Med1","N"}, {"SystemFont_Shadow_Med2","N"}, {"SystemFont_Shadow_Med3","N"},
	{"SystemFont_Shadow_Outline_Huge2","N"}, {"SystemFont_Shadow_Small","B"}, {"SystemFont_Small","N"},
	{"SystemFont_Tiny","N"}, {"Tooltip_Med","N"}, {"Tooltip_Small","B"}, {"WhiteNormalNumberFont","B"},
	{"BossEmoteNormalHuge","BI"}, {"CombatTextFont","N"}, {"ErrorFont","I"},
	{"QuestFontNormalSmall","B"}, {"WorldMapTextFont","BI"}, {"ChatBubbleFont","N"},
	{"CoreAbilityFont","B"}, {"DestinyFontHuge","B"}, {"DestinyFontLarge","B"},
	{"Game18Font","N"}, {"Game24Font","N"}, {"Game27Font","N"}, {"Game30Font","N"}, {"Game32Font","N"},
	{"NumberFont_GameNormal","N"}, {"NumberFont_Normal_Med","NR"}, {"QuestFont_Enormous","B"},
	{"QuestFont_Huge","B"}, {"QuestFont_Super_Huge_Outline","B"}, {"SplashHeaderFont","B"},
	{"SystemFont_Huge1","N"}, {"SystemFont_Huge1_Outline","N"}, {"SystemFont_Outline","NR"},
	{"SystemFont_Shadow_Huge2","B"}, {"SystemFont_Shadow_Large2","N"},
	{"SystemFont_Shadow_Large_Outline","N"}, {"SystemFont_Shadow_Med1_Outline","N"},
	{"SystemFont_Shadow_Small2","N"}, {"SystemFont_Small2","N"},
}

-- Register SharedMedia fonts (add your own custom ones here with LSM:Register)
local function RegisterSharedMedia()
	if not LSM then return end
	for name, f in pairs(FAMILIES) do
		LSM:Register("font", name,                FONT_PATH .. f.N)
		LSM:Register("font", name .. " Bold",     FONT_PATH .. f.B)
		LSM:Register("font", name .. " Bold Italic", FONT_PATH .. f.BI)
		LSM:Register("font", name .. " Italic",   FONT_PATH .. f.I)
	end
end

-- Original font values captured at load time (file, size, flags)
local originals = {}
local targets = {}   -- { object, styleKey }

local function Snapshot(obj, key)
    if obj and obj.GetFontObjectForAlphabet then
        for _, alphabet in ipairs({"roman", "simplifiedchinese", "traditionalchinese"}) do
            local member = obj:GetFontObjectForAlphabet(alphabet)
            if member and member.GetFont and not originals[member] then
                local file, size, flags = member:GetFont()
                if file and size then originals[member] = {file, size, flags}; table.insert(targets, {member, key}) end
            end
        end
        return
    end
	if obj and obj.GetFont and not originals[obj] then
		local file, size, flags = obj:GetFont()
		if file and size then
			originals[obj] = { file, size, flags }
			table.insert(targets, { obj, key })
		end
	end
end

local function CollectTargets()
	for _, entry in ipairs(FONT_OBJECTS) do
		Snapshot(_G[entry[1]], entry[2])
	end
	for i = 1, (NUM_CHAT_WINDOWS or 10) do
		Snapshot(_G["ChatFrame" .. i], "N")
	end
end

-- Returns the font file per style key, or nil if default fonts are in use
local function GetPaths()
	if GMFONTS.N == "遊戲預設值" then return nil end
	if GMFONTS.N then return {N=GMFONTS.N, B=GMFONTS.B or GMFONTS.N, BI=GMFONTS.BI or GMFONTS.N, I=GMFONTS.I or GMFONTS.N, NR=GMFONTS.NR or GMFONTS.N} end
	if GMFONTS.lsm and LSM then
		local p = LSM:Fetch("font", GMFONTS.lsm, true)
		if p then return { N = p, B = p, BI = p, I = p, NR = p } end
	end
	local f = GMFONTS.family and FAMILIES[GMFONTS.family]
	if f then
		return {
			N  = FONT_PATH .. f.N,  B  = FONT_PATH .. f.B,
			BI = FONT_PATH .. f.BI, I  = FONT_PATH .. f.I,
			NR = FONT_PATH .. f.N,
		}
	end
	return nil
end

local function ApplyAll()
	local paths = GetPaths()
	local delta = GMFONTS.delta or 0
	for _, t in ipairs(targets) do
		local obj, key = t[1], t[2]
		local o = originals[obj]
		local file = (paths and paths[key]) or o[1]
		obj:SetFont(file, o[2] + delta, o[3])
	end
	if paths then
		UNIT_NAME_FONT     = paths.N
		DAMAGE_TEXT_FONT   = paths.NR
		STANDARD_TEXT_FONT = paths.N
		NAMEPLATE_FONT     = paths.B
	end
end

-- Options panel --------------------------------------------------------------

local category, panel, famDD, lsmDD, slider, sliderValue, preview

local function SortedKeys(t)
	local list = {}
	for k in pairs(t) do list[#list + 1] = k end
	table.sort(list)
	return list
end

local function RefreshPanel()
	if not panel then return end
	local paths = GetPaths()
	UIDropDownMenu_SetText(famDD, GMFONTS.family or "遊戲預設值")
	local retainedFont
    if GMFONTS.N and GMFONTS.N ~= "遊戲預設值" then
        retainedFont = GMFONTS.N
        if LSM then
            for _, name in ipairs(LSM:List("font")) do
                if LSM:Fetch("font", name, true) == GMFONTS.N then retainedFont = name; break end
            end
        end
    end
    if lsmDD then
        UIDropDownMenu_SetText(lsmDD, GMFONTS.lsm or (retainedFont and ("原有字體：" .. retainedFont)) or "（無）")
    end
	slider:SetValue(GMFONTS.delta or 0)
	sliderValue:SetText(GMFONTS.delta or 0)
	if paths then
		preview:SetFont(paths.N, 16, "")
	else
		preview:SetFontObject(GameFontHighlightLarge)
	end
end

local function BuildOptions()
	panel = CreateFrame("Frame", ADDON .. "OptionsPanel")
	panel.name = TITLE

	local title = panel:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
	title:SetPoint("TOPLEFT", 16, -16)
	title:SetText(TITLE)

	-- Built-in font families
	local famLabel = panel:CreateFontString(nil, "ARTWORK", "GameFontNormal")
	famLabel:SetPoint("TOPLEFT", 16, -50)
	famLabel:SetText("內建字體（整體介面文字）：")

	famDD = CreateFrame("Frame", ADDON .. "FamilyDropDown", panel, "UIDropDownMenuTemplate")
	famDD:SetPoint("TOPLEFT", 0, -68)
	UIDropDownMenu_SetWidth(famDD, 180)
	UIDropDownMenu_Initialize(famDD, function(self, level)
		local info = UIDropDownMenu_CreateInfo()
		info.text = "遊戲預設值"
		info.checked = GMFONTS.family == nil and GMFONTS.lsm == nil
		info.func = function()
			ClearLegacyPaths()
			GMFONTS.family, GMFONTS.lsm = nil, nil
			ApplyAll(); RefreshPanel()
		end
		UIDropDownMenu_AddButton(info, level)
		for _, name in ipairs(SortedKeys(FAMILIES)) do
			info = UIDropDownMenu_CreateInfo()
			info.text = name
			info.checked = GMFONTS.family == name and GMFONTS.lsm == nil
			info.func = function()
				ClearLegacyPaths()
				GMFONTS.family, GMFONTS.lsm = name, nil
				ApplyAll(); RefreshPanel()
			end
			UIDropDownMenu_AddButton(info, level)
		end
	end)

	-- SharedMedia font (overrides the family above)
	if LSM then
		local lsmLabel = panel:CreateFontString(nil, "ARTWORK", "GameFontNormal")
		lsmLabel:SetPoint("TOPLEFT", 260, -50)
		lsmLabel:SetText("共享媒體庫字體（優先於內建字體）：")

		lsmDD = CreateFrame("Frame", ADDON .. "LSMDropDown", panel, "UIDropDownMenuTemplate")
		lsmDD:SetPoint("TOPLEFT", 244, -68)
		UIDropDownMenu_SetWidth(lsmDD, 180)
		UIDropDownMenu_Initialize(lsmDD, function(self, level)
			local info = UIDropDownMenu_CreateInfo()
			info.text = "（無）"
			info.checked = GMFONTS.lsm == nil
			info.func = function()
				ClearLegacyPaths()
				GMFONTS.lsm = nil
				ApplyAll(); RefreshPanel()
			end
			UIDropDownMenu_AddButton(info, level)
			for _, name in ipairs(LSM:List("font")) do
				info = UIDropDownMenu_CreateInfo()
				info.text = name
				info.checked = GMFONTS.lsm == name
				info.func = function()
					ClearLegacyPaths()
					GMFONTS.lsm = name
					ApplyAll(); RefreshPanel()
				end
				UIDropDownMenu_AddButton(info, level)
			end
		end)
	end

	-- Size delta slider
	local sliderName = ADDON .. "DeltaSlider"
	local sliderLabel = panel:CreateFontString(nil, "ARTWORK", "GameFontNormal")
	sliderLabel:SetPoint("TOPLEFT", 16, -150)
	sliderLabel:SetText("文字大小調整（加到原本字級）：")

	slider = CreateFrame("Slider", sliderName, panel, "OptionsSliderTemplate")
	slider:SetPoint("TOPLEFT", 16, -175)
	slider:SetWidth(250)
	slider:SetMinMaxValues(-4, 4)
	slider:SetValueStep(1)
	slider:SetObeyStepOnDrag(true)
	_G[sliderName .. "Low"]:SetText(-4)
	_G[sliderName .. "High"]:SetText(4)
	_G[sliderName .. "Text"]:SetText("")

	sliderValue = slider:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
	sliderValue:SetPoint("TOP", slider, "BOTTOM", 0, -2)

	slider:SetScript("OnValueChanged", function(self, value)
		local v = math.floor(value + 0.5)
		sliderValue:SetText(v)
		if v ~= (GMFONTS.delta or 0) then
			GMFONTS.delta = v
			ApplyAll()
		end
	end)

	-- Preview
	preview = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlightLarge")
	preview:SetPoint("TOPLEFT", 16, -225)
	preview:SetText("彩虹介面字體預覽 ABC abc 0123456789")

	-- Buttons
	local resetBtn = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
	resetBtn:SetSize(150, 32)
	resetBtn:SetPoint("TOPLEFT", 16, -270)
	resetBtn:SetText("彩虹預設值")
	resetBtn:SetScript("OnClick", function()
		for k in pairs(GMFONTS) do GMFONTS[k] = nil end
		RainbowDefaults()
		ApplyAll(); RefreshPanel()
	end)

	local reloadBtn = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
	reloadBtn:SetSize(150, 32)
	reloadBtn:SetPoint("TOPLEFT", 180, -270)
	reloadBtn:SetText("重新載入介面")
	reloadBtn:SetScript("OnClick", ReloadUI)

	local hint = panel:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
	hint:SetPoint("TOPLEFT", 16, -315)
	hint:SetText("變更會立即套用；部分視窗尚未更新時，請重新載入介面。")

	local credits = panel:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
	credits:SetPoint("BOTTOMRIGHT", -16, 16)
	credits:SetText("字體引擎：gmFonts | 下拉選單：UIDropDownMenu")

	panel:SetScript("OnShow", RefreshPanel)

	category = Settings.RegisterCanvasLayoutCategory(panel, TITLE)
	category.ID = 862032892
	Settings.RegisterAddOnCategory(category)

	SLASH_GMFONTS1 = "/gmfonts"
	SlashCmdList["GMFONTS"] = function()
		Settings.OpenToCategory(category:GetID())
	end
end

-- Events ---------------------------------------------------------------------

local loader = CreateFrame("Frame")
loader:RegisterEvent("ADDON_LOADED")
loader:RegisterEvent("PLAYER_LOGIN")
loader:SetScript("OnEvent", function(self, event, arg1)
	if event == "ADDON_LOADED" and arg1 == ADDON then
		if not GMFONTS.rainbowInitialized and not GMFONTS.N and not GMFONTS.family and not GMFONTS.lsm then RainbowDefaults() end
		GMFONTS.rainbowInitialized = true
		GMFONTS.delta = tonumber(GMFONTS.delta) or 2
		CollectTargets()
		self:UnregisterEvent("ADDON_LOADED")
	elseif event == "PLAYER_LOGIN" then
		-- Shared libraries may load after !gmFonts; resolve them before building options.
		LSM = LibStub and LibStub("LibSharedMedia-3.0", true)
		RegisterSharedMedia()
		BuildOptions()
		ApplyAll()
	end
end)