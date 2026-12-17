--[[-------------------------------------------------------------------
--  Clique - Copyright 2006-2024 - James N. Whitehead II
-------------------------------------------------------------------]] ---

---@class CliqueAddon: AddonCore
local addon = select(2, ...)
local L = addon.L

local libSpellbook = addon.spellbookCatalog
local libMacros = addon.macroCatalog

---@class BindingConfig
local config = addon:GetBindingConfig()

local page = {}

-- Globals used in this file
local CreateAnchor = CreateAnchor
local CreateScrollBoxListGridView = CreateScrollBoxListGridView
local GetMacroIcons = GetMacroIcons
local GetMacroItemIcons = GetMacroItemIcons
local GetLooseMacroIcons = GetLooseMacroIcons
local GetLooseMacroItemIcons = GetLooseMacroItemIcons
local GetInventoryItemID = GetInventoryItemID
local GetInventoryItemTexture = GetInventoryItemTexture
local SearchBoxTemplate_OnTextChanged = SearchBoxTemplate_OnTextChanged

local DEFAULT_ICON = 4635266

function config:GetEditMacroPage()
    return page
end

function config:EditMacroPageShown()
    return page.frame:IsShown()
end

function page:Show()
    page.frame:Show()
end

function page:Hide()
    page.recipePanel:Close()
    page.frame:Hide()
end

local function RecipeMenuTooltip(tooltip, description)
    GameTooltip_SetTitle(tooltip, MenuUtil.GetElementText(description))
    GameTooltip_AddNormalLine(tooltip, description:GetData())
end

local function SetupRecipeMenu(_, rootDescription)
    for _, recipe in ipairs(addon.macroRecipes) do
        local button = rootDescription:CreateButton(recipe.name, function()
            page:OpenRecipe(recipe)
        end, recipe.tooltip)
        button:SetTooltip(RecipeMenuTooltip)
    end
end

function page:Initialize()
    if page.initialized then
        return
    end

    page.initialized = true

    page.frame = CreateFrame("Frame", "CliqueConfigUIBindingFrameEditMacroPage", config.ui)
    local frame = page.frame

    frame:SetAllPoints()
    frame:Hide()

    frame.SaveButton = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
    frame.SaveButton:SetText(L["Okay"])
    frame.SaveButton:SetHeight(23)
    frame.SaveButton:SetWidth(120)
    frame.SaveButton:ClearAllPoints()
    frame.SaveButton:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -6, 5)
    frame.SaveButton:SetScript("OnClick", function(self, button)
        local macrotext, icon = page:GetMacrotextIcon()
        config:SendEditMacroToEditPage(macrotext, icon)
        config:CloseToEditPage()
    end)
    frame.SaveButton:SetMotionScriptsWhileDisabled(true)
    frame.SaveButton:HookScript("OnEnter", function(self)
        if self:IsEnabled() then
            return
        end
        local tooltip = config.ui.tooltip
        tooltip:SetOwner(self, "ANCHOR_TOP")
        tooltip:AddLine(L["This macro is too long to save. A macro can have at most %d characters."]:format(addon.MACRO_MAX_LETTERS), 1, 1, 1, true)
        tooltip:Show()
    end)
    frame.SaveButton:HookScript("OnLeave", function()
        config:HideTooltip()
    end)

    frame.CancelButton = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
    frame.CancelButton:SetText(L["Cancel"])
    frame.CancelButton:SetHeight(23)
    frame.CancelButton:SetWidth(120)
    frame.CancelButton:ClearAllPoints()
    frame.CancelButton:SetPoint("RIGHT", frame.SaveButton, "LEFT", 0, 0)
    frame.CancelButton:SetScript("OnClick", function()
        config:CloseToEditPage()
    end)

    frame.bindSummary = CreateFrame("Button", nil, frame, "CliqueBindingSummaryTemplate")
    frame.bindSummary:SetWidth(200)
    frame.bindSummary:SetHeight(46)
    frame.bindSummary.Icon:SetTexture(DEFAULT_ICON)
    frame.bindSummary.Name:SetText(L["Run custom macro"])
    frame.bindSummary.Name:SetPoint("LEFT", frame.bindSummary.Icon, "RIGHT", 5, 0)
    frame.bindSummary.Text:Hide()
    frame.bindSummary.BindingText:SetText("")

    frame.bindSummary:ClearAllPoints()
    frame.bindSummary:SetPoint("TOPLEFT", frame, "TOPLEFT", 15, -65)
    frame.bindSummary:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -15, -65)

    page:InitializeRecipes(frame)
    page:InitializeEditBox(frame)
    page:InitializeIconGrid(frame)
end

function page:InitializeIconGrid(frame)
    frame.background = CreateFrame("Frame", "CliqueConfigUIEditMacroIconBackground", frame, "TooltipBackdropTemplate")
    frame.iconSearch = CreateFrame("EditBox", "CliqueConfigUIEditMacroIconSearch", frame, "SearchBoxTemplate")
    frame.iconSearch:SetHeight(22)
    frame.iconSearch:SetPoint("TOPLEFT", frame.EditBox, "BOTTOMLEFT", 6, -8)
    frame.iconSearch:SetPoint("TOPRIGHT", frame.EditBox, "BOTTOMRIGHT", 0, -8)

    frame.background:SetPoint("TOPLEFT", frame.iconSearch, "BOTTOMLEFT", -6, -4)
    frame.background:SetPoint("BOTTOMRIGHT", -31, 40)
    frame.iconSearch.Instructions:SetText(L["Search icons by spell, item or macro name, or by ID"])
    frame.iconSearch:SetScript("OnTextChanged", function(me)
        SearchBoxTemplate_OnTextChanged(me)
        page:SetIconSearchText(me:GetText())
    end)

    frame.iconScrollFrame = CreateFrame("Frame", nil, frame.background, "WowScrollBoxList")
    local scrollFrame = frame.iconScrollFrame
    scrollFrame:ClearAllPoints()
    scrollFrame:SetPoint("TOPLEFT", 5, -5)
    scrollFrame:SetPoint("BOTTOMRIGHT", -5, 5)

    scrollFrame.scrollbar = CreateFrame("EventFrame", nil, frame, "MinimalScrollBar")
    scrollFrame.scrollbar:ClearAllPoints()
    scrollFrame.scrollbar:SetPoint("TOPLEFT", frame.background, "TOPRIGHT", 10, 0)
    scrollFrame.scrollbar:SetPoint("BOTTOMLEFT", frame.background, "BOTTOMRIGHT", 10, 0)

    local stride = 11
    local top = 5
    local bottom = 5
    local left = 5
    local right = 5
    local horizontalSpacing = 10
    local verticalSpacing = 10
    local scrollView = CreateScrollBoxListGridView(stride, top, bottom, left, right, horizontalSpacing, verticalSpacing)

    scrollView:SetElementInitializer("CliqueMacroIconTemplate", function(button, data)
        page:MacroIconButton_Initializer(button, data)
    end)
    ScrollUtil.InitScrollBoxListWithScrollBar(scrollFrame, scrollFrame.scrollbar, scrollView)
    frame.iconScrollView = scrollView

    frame.noIconMatches = frame.background:CreateFontString(nil, "ARTWORK", "GameFontDisable")
    frame.noIconMatches:SetPoint("CENTER")
    frame.noIconMatches:SetText(L["No icons match your search"])
    frame.noIconMatches:Hide()
end

function page:InitializeEditBox(frame)
    frame.EditBox = CreateFrame("Frame", nil, frame, "CliqueScrollingEditBoxTemplate")
    local editBox = frame.EditBox

    editBox:SetHeight(109)
    editBox.ScrollingEditBox:SetDefaultText(L["Macro text here..."])

    frame.recipeButton = CreateFrame("DropdownButton", nil, frame, "WowStyle1FilterDropdownTemplate")
    frame.recipeButton:SetPoint("BOTTOMLEFT", editBox, "TOPLEFT", 0, 4)
    frame.recipeButton:SetHeight(22)
    frame.recipeButton:SetText(L["Insert recipe"])
    frame.recipeButton:SetupMenu(SetupRecipeMenu)

    -- On the recipe button's row, so it stays beside the text it counts
    frame.letterCount = frame:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    frame.letterCount:SetPoint("RIGHT", editBox, "TOPRIGHT", -4, 15)

    page:UpdateRecipeLayout(false)

    local function OnTextChanged(_, box, userChanged)
        if userChanged then
            page:UpdateText(box:GetText())
        end
    end

    editBox.ScrollingEditBox:RegisterCallback("OnTextChanged", OnTextChanged, editBox)

    local scrollBox = editBox.ScrollingEditBox:GetScrollBox()
    ScrollUtil.RegisterScrollBoxWithScrollBar(scrollBox, editBox.ScrollBar)

    local scrollBoxAnchorsWithBar = {
        CreateAnchor("TOPLEFT", editBox.ScrollingEditBox, "TOPLEFT", 0, 0),
        CreateAnchor("BOTTOMRIGHT", editBox.ScrollingEditBox, "BOTTOMRIGHT", -18, -1),
    }
    local scrollBoxAnchorsWithoutBar = {
        scrollBoxAnchorsWithBar[1],
        CreateAnchor("BOTTOMRIGHT", editBox.ScrollingEditBox, "BOTTOMRIGHT", -2, -1),
    }
    ScrollUtil.AddManagedScrollBarVisibilityBehavior(scrollBox, editBox.ScrollBar, scrollBoxAnchorsWithBar, scrollBoxAnchorsWithoutBar)
end

function page:InitializeRecipes(frame)
    frame.helpText = frame:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    frame.helpText:SetPoint("TOPLEFT", frame.bindSummary, "BOTTOMLEFT", 0, -10)
    frame.helpText:SetPoint("TOPRIGHT", frame.bindSummary, "BOTTOMRIGHT", -16, -10)
    frame.helpText:SetJustifyH("LEFT")
    frame.helpText:SetWordWrap(true)
    frame.helpText:SetText(L["Clique runs this macro when you use the binding. Use [@mouseover] to act on the unit you click. Click a spell in the spell list to add its name, or insert a recipe."])

    page.recipePanel = config:GetMacroRecipePanel()
    page.recipePanel:Initialize(frame, {
        onInsert = function(text)
            page:AppendLines(text)
        end,
        onClose = function()
            page:UpdateRecipeLayout(false)
            config.CatalogWindow:SetDragAndClickOnRelease(false)
        end,
    })

    local recipeFrame = page.recipePanel.frame
    recipeFrame:SetPoint("TOPLEFT", frame.helpText, "BOTTOMLEFT", 0, -8)
    recipeFrame:SetPoint("TOPRIGHT", frame.helpText, "BOTTOMRIGHT", 0, -8)
end

-- The text box sits under the open recipe panel, or under the help text; the
-- icon grid's bottom is fixed, so it grows upward into a closed panel's space
function page:UpdateRecipeLayout(open)
    local frame = page.frame
    local editBox = frame.EditBox
    frame.recipeButton:SetShown(not open)

    editBox:ClearAllPoints()
    if open then
        editBox:SetPoint("TOPLEFT", page.recipePanel.frame, "BOTTOMLEFT", 0, -26)
        editBox:SetPoint("TOPRIGHT", page.recipePanel.frame, "BOTTOMRIGHT", 0, -26)
    else
        editBox:SetPoint("TOPLEFT", frame.helpText, "BOTTOMLEFT", 0, -34)
        editBox:SetPoint("TOPRIGHT", frame.helpText, "BOTTOMRIGHT", 0, -34)
    end
end

---@param recipe MacroRecipe
function page:OpenRecipe(recipe)
    page:UpdateRecipeLayout(true)
    config.CatalogWindow:SetDragAndClickOnRelease(true)
    page.recipePanel:Open(recipe)
end

--[[-------------------------------------------------------------------
--  Macro text
-------------------------------------------------------------------]] ---

function page:ResetPage()
    page.draft = {}
    page.selectedButtonId = nil
    page.searchCandidates = nil

    page.frame.EditBox.ScrollingEditBox:ClearText()
    page.frame.iconSearch:SetText("")
    page.recipePanel:Close()
    page:UpdatePage()
end

function page:GetMacrotextIcon()
    local macrotext = page.draft.text
    local icon = page.draft.icon

    return macrotext, icon
end

-- Setting text moves the cursor to the start, so put it at the end, where
-- a clicked spell name is expected to go
function page:SetEditBoxText(text)
    local scrollingEditBox = page.frame.EditBox.ScrollingEditBox
    if text and text ~= "" then
        scrollingEditBox:SetText(text)
        scrollingEditBox:GetEditBox():SetCursorPosition(strlen(text))
    else
        scrollingEditBox:ClearText()
    end
end

function page:UpdateEditBox(text)
    page:SetEditBoxText(text)
end

function page:UpdateText(text)
    if not page.draft then
        page.draft = {}
    end
    page.draft.text = text
    page:UpdatePage()
end

function page:UpdateIcon(icon)
    if not page.draft then
        page.draft = {}
    end
    page.draft.icon = icon
    page.selectedButtonId = icon
    page:UpdatePage()
    page.frame.iconScrollFrame:ForEachFrame(function(button)
        button.SelectedTexture:SetShown(button.id == icon)
    end)
end

function page:UpdatePage()
    local macrotext = page.draft and page.draft.text or ""
    local icon = page.draft and page.draft.icon or DEFAULT_ICON
    local bindSummary = page.frame.bindSummary

    -- The box takes any length so a long paste can be edited down; saving cannot
    local letters = strlenutf8(macrotext)
    local fits = letters <= addon.MACRO_MAX_LETTERS
    local counter = L["%d/%d characters used"]:format(letters, addon.MACRO_MAX_LETTERS)
    if not fits then
        counter = RED_FONT_COLOR:WrapTextInColorCode(counter)
    end
    bindSummary.Icon:SetTexture(icon)
    page.frame.letterCount:SetText(counter)
    page.frame.SaveButton:SetEnabled(fits)

    page:RefreshIcons()
end

-- Text arrives from code here, so OnTextChanged reports it as not user input
local function syncDraftFromEditBox()
    page:UpdateText(page.frame.EditBox.ScrollingEditBox:GetInputText())
end

-- An empty box holds its placeholder as real text, so Insert would add to it
function page:InsertAtCursor(text)
    local scrollingEditBox = page.frame.EditBox.ScrollingEditBox
    if scrollingEditBox:GetInputText() == "" then
        page:SetEditBoxText(text)
    else
        scrollingEditBox:Insert(text)
    end
    syncDraftFromEditBox()
end

function page:AppendLines(text)
    local current = page.frame.EditBox.ScrollingEditBox:GetInputText()
    page:SetEditBoxText(addon:AppendMacroLines(current, text))
    syncDraftFromEditBox()
end

-- A click on the spell list while this page is open
function page:ReceiveCatalogAction(entryType, entryId)
    if page.recipePanel:ReceiveCatalogAction(entryType, entryId) then
        return
    end

    local name = config:IsSpellEntryType(entryType) and entryId and libSpellbook:GetSpellNameTexture(entryId)
    if name then
        page:InsertAtCursor(name)
    end
end

function page:BeginCatalogDrag(entryType, entryId)
    page.recipePanel:BeginCatalogDrag(entryType, entryId)
end

function page:EndCatalogDrag()
    page.recipePanel:EndCatalogDrag()
end

--[[-------------------------------------------------------------------
--  Icons
-------------------------------------------------------------------]] ---

-- Icon lists can hold file IDs or bare file names; match IconDataProvider.lua
local function normalizeIcon(texture)
    local fileID = tonumber(texture)
    if fileID then
        return fileID
    end
    return [[INTERFACE\ICONS\]] .. texture
end

local function iconOf(data)
    if type(data) == "table" then
        return data.icon
    end
    return data
end

local function MacroIconButton_OnClick(button)
    page:UpdateIcon(button.id)
end

local function MacroIconButton_OnEnter(button)
    if not button.label then
        return
    end
    local tooltip = config.ui.tooltip
    tooltip:SetOwner(button, "ANCHOR_TOPLEFT")
    tooltip:AddLine(button.label, 1, 1, 1)
    tooltip:Show()
end

local function MacroIconButton_OnLeave()
    config:HideTooltip()
end

function page:MacroIconButton_Initializer(button, data)
    if not button.created then
        button.created = true

        button:SetScript("OnClick", MacroIconButton_OnClick)
        button:SetScript("OnEnter", MacroIconButton_OnEnter)
        button:SetScript("OnLeave", MacroIconButton_OnLeave)
    end

    local icon = iconOf(data)
    button:SetNormalTexture(icon)
    button.id = icon
    button.label = type(data) == "table" and data.name or nil
    button.SelectedTexture:SetShown(page.selectedButtonId == icon)
end

function page:BuildAllIcons()
    local spellIcons, itemIcons = {}, {}
    if GetLooseMacroIcons then
        GetLooseMacroIcons(spellIcons)
        GetLooseMacroItemIcons(itemIcons)
    end
    GetMacroIcons(spellIcons)
    GetMacroItemIcons(itemIcons)

    local icons = {}
    for _, list in ipairs({ spellIcons, itemIcons }) do
        for _, texture in ipairs(list) do
            icons[#icons + 1] = normalizeIcon(texture)
        end
    end
    return icons
end

local function lookupNamedIcon(name)
    local spellIcon = C_Spell.GetSpellTexture(name)
    if spellIcon then
        return spellIcon
    end
    return C_Item.GetItemIconByID(name)
end

-- Icons for the spells and items that the macro text names
function page:GetSuggestedIcons()
    local results = {}
    for _, name in ipairs(addon:GetMacroActionNames(page.draft and page.draft.text)) do
        local isSlot = type(name) == "number"
        local icon
        if isSlot then
            icon = GetInventoryItemTexture("player", name)
        else
            icon = lookupNamedIcon(name)
        end

        if icon then
            local label = name
            if isSlot then
                label = L["Inventory slot %d"]:format(name)
            end
            results[#results + 1] = { icon = icon, name = label }
        end
    end
    return results
end

-- Everything with a name and an icon that the search box can match
function page:GetSearchCandidates()
    if page.searchCandidates then
        return page.searchCandidates
    end

    local candidates = {}
    local function add(name, icon)
        if name and icon then
            candidates[#candidates + 1] = { name = name, icon = icon }
        end
    end

    for _, entry in ipairs(libSpellbook:GetSpellCatalogEntries(0)) do
        add(entry.name, entry.icon)
    end

    for _, entry in ipairs(libMacros:GetMacroCatalogEntries(0)) do
        add(entry.name, entry.icon)
    end

    for slot = INVSLOT_FIRST_EQUIPPED, INVSLOT_LAST_EQUIPPED do
        local itemID = GetInventoryItemID("player", slot)
        if itemID then
            add(C_Item.GetItemNameByID(itemID), GetInventoryItemTexture("player", slot))
        end
    end

    for bag = 0, NUM_TOTAL_EQUIPPED_BAG_SLOTS or NUM_BAG_SLOTS do
        for slot = 1, C_Container.GetContainerNumSlots(bag) do
            local info = C_Container.GetContainerItemInfo(bag, slot)
            if info then
                add(info.itemName, info.iconFileID)
            end
        end
    end

    page.searchCandidates = candidates
    return candidates
end

function page:GetSearchResults(query)
    local results = {}

    local id = tonumber(query)
    if id then
        local spellIcon = C_Spell.GetSpellTexture(id)
        if spellIcon then
            results[#results + 1] = { icon = spellIcon, name = C_Spell.GetSpellName(id) or L["Spell ID %d"]:format(id) }
        end
        local itemIcon = C_Item.GetItemIconByID(id)
        if itemIcon then
            results[#results + 1] = { icon = itemIcon, name = C_Item.GetItemNameByID(id) or L["Item ID %d"]:format(id) }
        end
    end

    for _, candidate in ipairs(page:GetSearchCandidates()) do
        if addon:MacroSearchMatches(query, candidate.name) then
            results[#results + 1] = candidate
        end
    end

    return results
end

local function appendUniqueIcons(dest, seen, entries)
    for _, entry in ipairs(entries) do
        local icon = iconOf(entry)
        if not seen[icon] then
            seen[icon] = true
            dest[#dest + 1] = entry
        end
    end
end

function page:SetIconSearchText(text)
    local query = strtrim(text or "")
    if query == "" then
        query = nil
        page.searchCandidates = nil
    end
    page.searchText = query
    page:RefreshIcons()
end

-- Two copies of the full list. The copy not on screen gets the new suggested
-- icons at its start with no listeners, then one swap redraws the grid once.
function page:GetSpareIconsProvider()
    if not page.iconProviders then
        local icons = page:BuildAllIcons()
        page.iconProviders = { CreateDataProvider(icons), CreateDataProvider(icons) }
        page.numSuggestedIcons = { 0, 0 }
    end
    local shown = page.frame.iconScrollView:GetDataProvider()
    local index = (shown == page.iconProviders[1]) and 2 or 1
    return page.iconProviders[index], index
end

function page:RefreshIcons()
    if not (page.frame and page.frame:IsShown()) then
        return
    end

    local suggested = page:GetSuggestedIcons()
    local keyParts = { page.searchText or "" }
    for _, entry in ipairs(suggested) do
        keyParts[#keyParts + 1] = tostring(entry.icon)
    end
    local key = table.concat(keyParts, "\001")
    if key == page.iconsKey then
        return
    end
    page.iconsKey = key

    local scrollView = page.frame.iconScrollView
    if page.searchText then
        local entries, seen = {}, {}
        appendUniqueIcons(entries, seen, suggested)
        appendUniqueIcons(entries, seen, page:GetSearchResults(page.searchText))
        page.frame.noIconMatches:SetShown(#entries == 0)
        scrollView:SetDataProvider(CreateDataProvider(entries))
        return
    end

    local provider, index = page:GetSpareIconsProvider()
    local numOld = page.numSuggestedIcons[index]
    if numOld > 0 then
        provider:RemoveIndexRange(1, numOld)
    end
    for position, entry in ipairs(suggested) do
        provider:InsertAtIndex(entry, position)
    end
    page.numSuggestedIcons[index] = #suggested

    page.frame.noIconMatches:Hide()
    scrollView:SetDataProvider(provider, ScrollBoxConstants.RetainScrollPosition)
end
