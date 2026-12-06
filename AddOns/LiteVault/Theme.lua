-- Theme.lua - LiteVault Theme System
local addonName, lv = ...

-- ============================================================
-- THEME DEFINITIONS
-- ============================================================

local LITEVAULT_PALETTE = {
        name = "Steel Slate",

        -- Main window backgrounds
        background = {0.208, 0.251, 0.294, 0.985},
        backgroundSolid = {0.208, 0.251, 0.294, 1.0},
        backgroundTransparent = {0.208, 0.251, 0.294, 0.92},
        backgroundAlt = {0.251, 0.298, 0.341, 1.0},

        -- Borders
        borderPrimary = {0.110, 0.133, 0.161, 1},
        borderSecondary = {0.376, 0.424, 0.475, 1},
        borderHover = {0.376, 0.424, 0.475, 1},
        borderSubdued = {0.376, 0.424, 0.475, 0.72},
        borderMuted = {0.376, 0.424, 0.475, 0.88},

        -- Button backgrounds
        buttonBg = {0.251, 0.298, 0.341, 1.0},
        buttonBgHover = {0.290, 0.341, 0.388, 1.0},
        buttonBgAlt = {0.208, 0.251, 0.294, 1.0},
        buttonBgActive = {0.208, 0.251, 0.294, 1.0},

        -- Data box backgrounds
        dataBoxBg = {0.251, 0.298, 0.341, 0.98},
        dataBoxBgAlt = {0.208, 0.251, 0.294, 0.98},
        dataBoxBgVault = {0.290, 0.341, 0.388, 0.98},

        -- Text colors
        textPrimary = {0.925, 0.937, 0.949, 1},
        textSecondary = {0.710, 0.741, 0.776, 1},
        textMuted = {0.710, 0.741, 0.776, 0.82},
        textGold = {1, 0.82, 0, 1},
        textAccent = {0.710, 0.741, 0.776, 1},
        textSubtitle = {0.710, 0.741, 0.776, 1},

        -- Calendar specific
        calendarDayBg = {0.251, 0.298, 0.341, 0.98},
        calendarDayHighlight = {0.337, 0.388, 0.435, 0.34},
        calendarDayHighlightTransition = {0.337, 0.388, 0.435, 0.16},
        calendarDayLowerShade = {0, 0, 0, 0.20},
        calendarProfitPositive = {0.086, 0.227, 0.153, 0.98},
        calendarProfitPositiveBest = {0.110, 0.270, 0.180, 0.98},
        calendarProfitPositiveHighlight = {0.165, 0.349, 0.231, 0.42},
        calendarProfitPositiveHighlightTransition = {0.165, 0.349, 0.231, 0.20},
        calendarProfitNegative = {0.290, 0.125, 0.157, 0.98},
        calendarProfitNegativeWorst = {0.335, 0.145, 0.175, 0.98},
        calendarProfitNegativeHighlight = {0.408, 0.188, 0.224, 0.40},
        calendarProfitNegativeHighlightTransition = {0.408, 0.188, 0.224, 0.19},
        calendarDayBorder = {0.376, 0.424, 0.475, 0.95},
        calendarTodayTint = {1, 0.82, 0, 0.07},
        calendarTodayTintTransition = {1, 0.82, 0, 0.03},
        calendarTodayBorder = {1, 0.82, 0, 1},
        calendarHoverLift = 0.035,
        calendarHeaderBg = {0.208, 0.251, 0.294, 0.98},

        -- Dashboard Weekly Quests interior rows
        weeklyQuestRowBg = {0.251, 0.298, 0.341, 0.98},
        weeklyQuestRowBorder = {0.235, 0.270, 0.310, 0.82},
        weeklyQuestSummaryText = {0.78, 0.81, 0.84, 0.92},
        weeklyQuestCompleteText = {0.45, 0.90, 0.55, 1},
        weeklyQuestNotStartedText = {1, 0.42, 0.42, 1},

        -- Row striping
        rowStripeEven = {1, 1, 1, 0.05},
        rowStripeOdd = {0.02, 0.03, 0.08, 0.18},
        rowTotal = {0.290, 0.341, 0.388, 0.30},
        rowNet = {0.110, 0.133, 0.161, 0.28},

        -- Dividers/separators
        divider = {0.376, 0.424, 0.475, 0.38},
        dividerBright = {0.376, 0.424, 0.475, 0.72},

        -- Tab colors
        tabActive = {0.290, 0.341, 0.388, 1},
        tabActiveBorder = {0.376, 0.424, 0.475, 1},
        tabInactive = {0.251, 0.298, 0.341, 0.96},
        tabInactiveBorder = {0.110, 0.133, 0.161, 1},

        -- Portrait frame
        portraitBorder = {0.376, 0.424, 0.475, 1},

        -- Modern style: the single 1px edge that replaces layered panel borders
        modernBorder = {0.067, 0.086, 0.106, 0.85},
}

-- ============================================================
-- THEME API FUNCTIONS
-- ============================================================

-- ============================================================
-- MODERN PALETTE (LiteVault's only style)
-- ============================================================

-- A darker window, panels and cards one step lighter, and inset pieces (pills,
-- calendar cells, quest rows) back on the window shade. Anything not listed
-- falls back to the base palette above.
local MODERN_WINDOW = { 0.149, 0.180, 0.212 } -- #262E36
local MODERN_PANEL = { 0.184, 0.220, 0.259 }  -- #2F3842
local MODERN_RAISED = { 0.227, 0.271, 0.314 } -- #3A4550
local MODERN_HOVER = { 0.271, 0.318, 0.365 }
local function C(rgb, a) return { rgb[1], rgb[2], rgb[3], a or 1 } end

local MODERN_PALETTE = setmetatable({
    name = "Steel Slate Modern",
    background = C(MODERN_PANEL, 0.985),
    backgroundSolid = C(MODERN_PANEL),
    backgroundTransparent = C(MODERN_PANEL, 0.96),
    backgroundAlt = C(MODERN_RAISED),
    buttonBg = C(MODERN_RAISED),
    buttonBgHover = C(MODERN_HOVER),
    buttonBgAlt = C(MODERN_WINDOW),
    buttonBgActive = C(MODERN_WINDOW),
    dataBoxBg = C(MODERN_PANEL),
    dataBoxBgAlt = C(MODERN_WINDOW),
    dataBoxBgVault = C(MODERN_WINDOW),
    textMuted = { 0.549, 0.592, 0.639, 1 },
    calendarDayBg = C(MODERN_WINDOW),
    calendarHeaderBg = C(MODERN_PANEL),
    weeklyQuestRowBg = C(MODERN_WINDOW),
    tabActive = C(MODERN_RAISED),
    tabInactive = C(MODERN_PANEL),
    modernWindow = C(MODERN_WINDOW, 0.985),
    modernInset = C(MODERN_WINDOW),
    modernHeader = { 0.122, 0.149, 0.176, 1 }, -- #1F262D
}, { __index = LITEVAULT_PALETTE })

function lv.GetTheme()
    return MODERN_PALETTE
end

local function GetButtonText(button)
    if not button then return nil end
    for _, key in ipairs({ "Text", "text" }) do
        local region = rawget(button, key)
        if type(region) == "table" and region.SetTextColor then
            return region
        end
    end
    return nil
end

-- Top navigation tab: plain text in the window's header bar with no box. The
-- active tab has white text and a gold underline; hovering lightens a tab
-- slightly.
function lv.StyleTopTab(tab, active, hovered)
    if not tab then return end
    tab.lvTabActive = active and true or false
    local t = lv.GetTheme()
    if not tab.lvUnderline then
        local line = tab:CreateTexture(nil, "OVERLAY")
        line:SetHeight(2)
        line:SetPoint("BOTTOMLEFT", tab, "BOTTOMLEFT", 10, 3)
        line:SetPoint("BOTTOMRIGHT", tab, "BOTTOMRIGHT", -10, 3)
        tab.lvUnderline = line
    end
    if tab.SetBackdropBorderColor then
        tab:SetBackdropBorderColor(0, 0, 0, 0)
    end
    if tab.SetBackdropColor then
        if hovered and not active then
            local c = t.buttonBgHover
            tab:SetBackdropColor(c[1], c[2], c[3], 0.5)
        else
            tab:SetBackdropColor(0, 0, 0, 0)
        end
    end
    local text = GetButtonText(tab)
    if text then
        text:SetTextColor(unpack((active or hovered) and t.textPrimary or t.textSecondary))
    end
    local accent = t.textGold
    tab.lvUnderline:SetColorTexture(accent[1], accent[2], accent[3], 1)
    tab.lvUnderline:SetShown(active and true or false)
end

-- Modern label text, as in the mockup: no trailing colon, uppercase. Only
-- Latin letters change case; other scripts are left as they are.
function lv.ModernLabel(text)
    text = tostring(text or ""):gsub("[%s:：]+$", "")
    return text:upper()
end

-- Rounded capsule background (the mockup's pills), drawn from WoW's own circle
-- texture for the two ends and a plain fill between them. It sits behind the
-- frame's content and follows the frame's size.
local CAPSULE_CIRCLE = "Interface\\CharacterFrame\\TempPortraitAlphaMask"

function lv.SetCapsule(frame, color)
    if not frame then return end
    local capsule = frame.lvCapsule
    if not capsule then
        capsule = {}
        capsule.left = frame:CreateTexture(nil, "BACKGROUND", nil, -7)
        capsule.left:SetTexture(CAPSULE_CIRCLE)
        capsule.right = frame:CreateTexture(nil, "BACKGROUND", nil, -7)
        capsule.right:SetTexture(CAPSULE_CIRCLE)
        capsule.middle = frame:CreateTexture(nil, "BACKGROUND", nil, -7)
        capsule.middle:SetTexture("Interface\\Buttons\\WHITE8X8")
        frame.lvCapsule = capsule
    end
    if not color then
        capsule.left:Hide()
        capsule.right:Hide()
        capsule.middle:Hide()
        return
    end
    -- Half circles at the ends, so translucent colors never overlap themselves.
    local height = math.max(2, math.floor((frame:GetHeight() or 20) + 0.5))
    local radius = height / 2
    capsule.left:ClearAllPoints()
    capsule.left:SetSize(radius, height)
    capsule.left:SetTexCoord(0, 0.5, 0, 1)
    capsule.left:SetPoint("LEFT", frame, "LEFT", 0, 0)
    capsule.right:ClearAllPoints()
    capsule.right:SetSize(radius, height)
    capsule.right:SetTexCoord(0.5, 1, 0, 1)
    capsule.right:SetPoint("RIGHT", frame, "RIGHT", 0, 0)
    capsule.middle:ClearAllPoints()
    capsule.middle:SetPoint("TOPLEFT", frame, "TOPLEFT", radius, 0)
    capsule.middle:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -radius, 0)
    for _, part in pairs(capsule) do
        part:SetVertexColor(color[1], color[2], color[3], color[4] or 1)
        part:Show()
    end
end

-- Capsule drawn on `owner` but placed by its right edge against `anchor` (for
-- pills behind a text that belongs to the owner, such as a quest status).
-- Pass nil as color to hide it.
function lv.SetCapsuleBehind(owner, anchor, color, xOffset, width, height)
    if not owner then return end
    local capsule = owner.lvCapsuleBehind
    if not capsule then
        capsule = {}
        capsule.left = owner:CreateTexture(nil, "BORDER")
        capsule.left:SetTexture(CAPSULE_CIRCLE)
        capsule.left:SetTexCoord(0, 0.5, 0, 1)
        capsule.right = owner:CreateTexture(nil, "BORDER")
        capsule.right:SetTexture(CAPSULE_CIRCLE)
        capsule.right:SetTexCoord(0.5, 1, 0, 1)
        capsule.middle = owner:CreateTexture(nil, "BORDER")
        capsule.middle:SetTexture("Interface\\Buttons\\WHITE8X8")
        owner.lvCapsuleBehind = capsule
    end
    if not (color and anchor) then
        for _, part in pairs(capsule) do part:Hide() end
        return
    end
    height = height or 20
    width = math.max(height, width or height)
    local radius = height / 2
    local x = xOffset or 0
    capsule.right:ClearAllPoints()
    capsule.right:SetSize(radius, height)
    capsule.right:SetPoint("RIGHT", anchor, "RIGHT", x, 0)
    capsule.middle:ClearAllPoints()
    capsule.middle:SetSize(width - height, height)
    capsule.middle:SetPoint("RIGHT", anchor, "RIGHT", x - radius, 0)
    capsule.left:ClearAllPoints()
    capsule.left:SetSize(radius, height)
    capsule.left:SetPoint("RIGHT", capsule.middle, "LEFT", 0, 0)
    for _, part in pairs(capsule) do
        part:SetVertexColor(color[1], color[2], color[3], color[4] or 1)
        part:Show()
    end
end

-- Ghost button, Modern look (the mockup's Manage and Actions): no fill, a thin
-- subtle outline and gray text; hovering fills it lightly and brightens the text.
function lv.StyleGhostButton(button, hovered)
    if not button then return end
    local t = lv.GetTheme()
    if button.SetBackdropColor then
        if hovered then
            local c = t.buttonBgHover
            button:SetBackdropColor(c[1], c[2], c[3], 0.6)
        else
            button:SetBackdropColor(0, 0, 0, 0)
        end
    end
    if button.SetBackdropBorderColor then
        button:SetBackdropBorderColor(unpack(hovered and t.borderSecondary or t.backgroundAlt))
    end
    local text = GetButtonText(button)
    if text then
        text:SetTextColor(unpack(hovered and t.textPrimary or t.textSecondary))
    end
end

-- Keeps a button that has its own hover handlers in the ghost look. Safe to
-- call repeatedly.
function lv.ApplyGhostButton(button)
    if not button then return end
    if not button.lvGhostHooked and button.HookScript then
        button.lvGhostHooked = true
        button:HookScript("OnEnter", function(self) lv.StyleGhostButton(self, true) end)
        button:HookScript("OnLeave", function(self) lv.StyleGhostButton(self, false) end)
    end
    lv.StyleGhostButton(button, false)
end

-- Text-link button, Modern look (the mockup's "Planner"): no fill or edge,
-- gray text that turns gold on hover.
function lv.StyleLinkButton(button, hovered)
    if not button then return end
    local t = lv.GetTheme()
    if button.SetBackdropColor then button:SetBackdropColor(0, 0, 0, 0) end
    if button.SetBackdropBorderColor then button:SetBackdropBorderColor(0, 0, 0, 0) end
    local text = GetButtonText(button)
    if text then
        text:SetTextColor(unpack(hovered and t.textGold or t.textSecondary))
    end
end

function lv.ApplyLinkButton(button)
    if not button then return end
    if not button.lvLinkHooked and button.HookScript then
        button.lvLinkHooked = true
        button:HookScript("OnEnter", function(self) lv.StyleLinkButton(self, true) end)
        button:HookScript("OnLeave", function(self) lv.StyleLinkButton(self, false) end)
    end
    lv.StyleLinkButton(button, false)
end

-- One button of a segmented control, Modern look: no edges, the selected
-- segment filled, the others transparent on the shared track.
function lv.StyleSegment(button, active, hovered)
    if not button then return end
    local t = lv.GetTheme()
    if button.SetBackdropBorderColor then
        button:SetBackdropBorderColor(0, 0, 0, 0)
    end
    if button.SetBackdropColor then
        if active then
            button:SetBackdropColor(unpack(t.tabActive))
        elseif hovered then
            local c = t.buttonBgHover
            button:SetBackdropColor(c[1], c[2], c[3], 0.6)
        else
            button:SetBackdropColor(0, 0, 0, 0)
        end
    end
    local text = GetButtonText(button)
    if text then
        text:SetTextColor(unpack((active or hovered) and t.textPrimary or t.textSecondary))
    end
end

-- ============================================================
-- BORDER STYLES
-- Every structural panel draws one 1px edge in the theme's modern border color,
-- on a helper frame that fills the panel. The style name only sets how far above
-- the panel that helper sits.
-- ============================================================

local BORDER_STYLES = {
    window = { frameLevelOffset = 1 },
    panel = { frameLevelOffset = 1 },
    panelChassis = { frameLevelOffset = 1 },
    panelMedium = { frameLevelOffset = 1 },
    panelStructural = { frameLevelOffset = 2 },
    panelCalendar = { frameLevelOffset = 2 }, -- former name of panelStructural
    panelCompact = { frameLevelOffset = 1 },
    panelCompactChassis = { frameLevelOffset = 1 },
    panelCompactChassisOutward = { frameLevelOffset = 1 },
    panelTabbed = { frameLevelOffset = 1 },
}
local FLAT_EDGE = "Interface\\Buttons\\WHITE8X8"

function lv.EnsureBorderStyle(frame, styleName)
    local style = BORDER_STYLES[styleName]
    if not (frame and style) then return nil end

    frame.lvBorderStyle = styleName
    local edge = frame.lvBorderStyleInner
    if not edge then
        edge = CreateFrame("Frame", nil, frame, "BackdropTemplate")
        edge:EnableMouse(false)
        edge:SetFrameLevel(frame:GetFrameLevel() + style.frameLevelOffset)
        edge:SetAllPoints(frame)
        edge:SetBackdrop({ edgeFile = FLAT_EDGE, edgeSize = 1 })
        frame.lvBorderStyleInner = edge
    end
    edge:Show()
    return edge
end

function lv.ApplyBorderStyle(frame, styleName, theme)
    styleName = (frame and frame.lvBorderStyle) or styleName
    theme = theme or lv.GetTheme()
    if not (frame and BORDER_STYLES[styleName] and theme) then return end

    local edge = theme.modernBorder or theme.borderPrimary
    if frame.SetBackdropBorderColor then
        frame:SetBackdropBorderColor(unpack(edge))
    end
    if frame.lvBorderStyleInner then
        frame.lvBorderStyleInner:SetBackdropBorderColor(unpack(edge))
    end
end

-- ============================================================
-- BACKDROP ADAPTER
-- Every LiteVault file creates its backdrop frames through lv.CreateFrame.
-- A beveled Blizzard edge asked for by those frames is drawn as a 1px flat
-- edge instead. Border colors are never changed: the theme's colors are what
-- keep each edge visible against its background.
-- ============================================================

local BaseCreateFrame = CreateFrame
local BEVELED_EDGES = {
    ["Interface\\Tooltips\\UI-Tooltip-Border"] = true,
    ["Interface\\Buttons\\UI-SliderBar-Border"] = true,
    ["Interface\\DialogFrame\\UI-DialogBox-Border"] = true,
}
local flatBackdropCache = setmetatable({}, { __mode = "k" })

local function ResolveBackdrop(info)
    if not (type(info) == "table" and type(info.edgeFile) == "string" and BEVELED_EDGES[info.edgeFile]) then
        return info
    end
    local cached = flatBackdropCache[info]
    if cached then return cached end
    cached = {
        bgFile = info.bgFile,
        tile = info.tile,
        tileSize = info.tileSize,
        tileEdge = info.tileEdge,
        edgeFile = FLAT_EDGE,
        edgeSize = 1,
        insets = { left = 1, right = 1, top = 1, bottom = 1 },
    }
    flatBackdropCache[info] = cached
    return cached
end

local function AdaptedSetBackdrop(self, info, ...)
    return self.lvOrigSetBackdrop(self, ResolveBackdrop(info), ...)
end

-- Drop-in replacement for CreateFrame used by LiteVault's own files.
-- Secure templates are never touched.
function lv.CreateFrame(frameType, name, parent, template, id)
    local frame = BaseCreateFrame(frameType, name, parent, template, id)
    if type(template) == "string"
        and template:find("BackdropTemplate", 1, true)
        and not template:find("Secure", 1, true)
        and frame.SetBackdrop and not frame.lvOrigSetBackdrop then
        frame.lvOrigSetBackdrop = frame.SetBackdrop
        frame.SetBackdrop = AdaptedSetBackdrop
    end
    return frame
end

-- ============================================================
-- THEME APPLICATION SYSTEM
-- ============================================================

-- Registry of themed UI elements
lv.ThemedElements = {}

-- Register a frame for theme updates
function lv.RegisterThemedElement(element, updateFunc)
    if element and updateFunc then
        table.insert(lv.ThemedElements, {
            element = element,
            updateFunc = updateFunc
        })
    end
end

-- Recolor every registered element, without refreshing the whole UI.
function lv.ApplyThemeToElements()
    local theme = lv.GetTheme()
    for _, entry in ipairs(lv.ThemedElements) do
        if entry.element and entry.updateFunc then
            pcall(entry.updateFunc, entry.element, theme)
        end
    end
end

-- Recolor every registered element, then refresh the main UI.
function lv.ApplyTheme()
    lv.ApplyThemeToElements()
    if lv.UpdateUI then
        lv.UpdateUI()
    end
end
