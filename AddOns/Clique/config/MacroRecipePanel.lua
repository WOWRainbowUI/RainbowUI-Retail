--[[-------------------------------------------------------------------
--  Clique - Copyright 2006-2026 - James N. Whitehead II
-------------------------------------------------------------------]] ---

---@class CliqueAddon: AddonCore
local addon = select(2, ...)
local L = addon.L

local libCatalog = addon.catalog
local libSpellbook = addon.spellbookCatalog
local libActions = addon.actionCatalog

---@class BindingConfig
local config = addon:GetBindingConfig()

-- The inline panel on the macro page where a recipe's spell and item slots
-- are filled by clicking or dragging. Nothing here is saved.
local panel = {}

-- Globals used in this file
local GetCursorInfo = GetCursorInfo
local GetCursorPosition = GetCursorPosition
local ClearCursor = ClearCursor
local GetInventoryItemID = GetInventoryItemID
local GetInventoryItemTexture = GetInventoryItemTexture
local GetMouseFoci = GetMouseFoci
local GetMouseFocus = GetMouseFocus

local SLOT_SIZE = 36
local EMPTY_SLOT_TEXTURE = "Interface\\Paperdoll\\UI-Backpack-EmptySlot"
local MAX_SLOTS = 2

function config:GetMacroRecipePanel()
    return panel
end

local function findEquippedSlot(itemID)
    for slot = INVSLOT_FIRST_EQUIPPED, INVSLOT_LAST_EQUIPPED do
        if GetInventoryItemID("player", slot) == itemID then
            return slot
        end
    end
end

---@class MacroRecipeSlotValue
---@field text string what the recipe writes
---@field name string shown in the tooltip
---@field icon number|string
---@field spellID number|nil
---@field itemID number|nil

---@return MacroRecipeSlotValue|nil
local function spellValue(spellID)
    if not spellID then
        return nil
    end
    local name, icon = libSpellbook:GetSpellNameTexture(spellID)
    if name then
        return { text = name, name = name, icon = icon, spellID = spellID }
    end
end

---@return MacroRecipeSlotValue|nil
local function itemValue(itemID, equippedSlot)
    equippedSlot = equippedSlot or findEquippedSlot(itemID)
    local icon = (equippedSlot and GetInventoryItemTexture("player", equippedSlot)) or C_Item.GetItemIconByID(itemID)
    local name = C_Item.GetItemNameByID(itemID) or addon:GetMacroItemText(itemID, nil)
    return { text = addon:GetMacroItemText(itemID, equippedSlot), name = name, icon = icon, itemID = itemID }
end

--[[-------------------------------------------------------------------
--  Slot buttons
-------------------------------------------------------------------]] ---

local function Slot_OnEnter(button)
    local value = panel:GetSlotValue(button.index)
    local tooltip = config.ui.tooltip
    tooltip:SetOwner(button, "ANCHOR_TOPLEFT")
    if value then
        button.clear:Show()
        if value.spellID then
            tooltip:SetSpellByID(value.spellID)
        elseif value.itemID then
            tooltip:SetItemByID(value.itemID)
        else
            tooltip:AddLine(value.name, 1, 1, 1)
        end
        tooltip:AddLine(L["Click to clear this slot."], 1, 0.3, 0.3)
    else
        tooltip:AddLine(button.slot.label, 1, 1, 1)
        if button.slot.kind == "item" then
            tooltip:AddLine(L["Drag an item here from your bags or character pane, or click a trinket in the spell list."], nil, nil, nil, true)
        else
            tooltip:AddLine(L["Click or drag a spell from the spell list, or drag one from your spellbook."], nil, nil, nil, true)
        end
    end
    tooltip:Show()
end

local function Slot_OnLeave(button)
    button.clear:Hide()
    config:HideTooltip()
end

local function Slot_OnReceiveDrag(button)
    panel:DropCursorOnSlot(button.index)
end

local function Slot_OnClick(button)
    if GetCursorInfo() then
        panel:DropCursorOnSlot(button.index)
    elseif panel:GetSlotValue(button.index) then
        panel:SetSlotValue(button.index, nil)
    end
end

local function CreateSlot(parent, index)
    local button = CreateFrame("Button", nil, parent)
    button:SetSize(SLOT_SIZE, SLOT_SIZE)
    button.index = index
    button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    button:RegisterForDrag("LeftButton")

    button.empty = button:CreateTexture(nil, "BACKGROUND")
    button.empty:SetAllPoints()
    button.empty:SetTexture(EMPTY_SLOT_TEXTURE)

    button.icon = button:CreateTexture(nil, "ARTWORK")
    button.icon:SetAllPoints()

    button:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")

    -- The panel's close button art, shown on mouseover of a filled slot
    button.clear = CreateFrame("Button", nil, button, "UIPanelCloseButtonNoScripts")
    button.clear:SetSize(16, 16)
    button.clear:SetPoint("TOPRIGHT", 5, 5)
    button.clear:EnableMouse(false)
    button.clear:Hide()

    button.label = parent:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    button.label:SetPoint("LEFT", button, "RIGHT", 6, 0)
    button.label:SetWidth(90)
    button.label:SetJustifyH("LEFT")
    button.label:SetMaxLines(2)

    button:SetScript("OnEnter", Slot_OnEnter)
    button:SetScript("OnLeave", Slot_OnLeave)
    button:SetScript("OnReceiveDrag", Slot_OnReceiveDrag)
    button:SetScript("OnClick", Slot_OnClick)
    return button
end

--[[-------------------------------------------------------------------
--  Panel
-------------------------------------------------------------------]] ---

local function CreateTargetRadio(parent, text, target)
    local radio = CreateFrame("CheckButton", nil, parent, "UIRadioButtonTemplate")
    radio:SetSize(16, 16)
    radio.text:SetFontObject("GameFontHighlightSmall")
    radio.text:SetText(text)
    radio:SetHitRectInsets(0, -(radio.text:GetStringWidth() + 5), 0, 0)
    radio.target = target
    radio:SetScript("OnClick", function()
        PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
        panel:SetTarget(target)
    end)
    return radio
end

---@class MacroRecipePanelCallbacks
---@field onInsert fun(text: string)
---@field onClose fun()

---@param parent table
---@param callbacks MacroRecipePanelCallbacks
function panel:Initialize(parent, callbacks)
    panel.callbacks = callbacks

    local frame = CreateFrame("Frame", nil, parent, "TooltipBackdropTemplate")
    panel.frame = frame
    frame:SetHeight(124)
    frame:Hide()

    frame.close = CreateFrame("Button", nil, frame, "UIPanelCloseButtonNoScripts")
    frame.close:SetPoint("TOPRIGHT", -5, -5)
    frame.close:SetScript("OnClick", function()
        panel:Close()
    end)

    frame.title = frame:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    frame.title:SetPoint("TOPLEFT", 12, -12)
    frame.title:SetPoint("RIGHT", frame.close, "LEFT", -4, 0)
    frame.title:SetJustifyH("LEFT")
    frame.title:SetMaxLines(1)

    frame.slots = {}
    for index = 1, MAX_SLOTS do
        local slot = CreateSlot(frame, index)
        if index == 1 then
            slot:SetPoint("TOPLEFT", frame.title, "BOTTOMLEFT", 0, -12)
        else
            slot:SetPoint("LEFT", frame.slots[index - 1].label, "RIGHT", 8, 0)
        end
        frame.slots[index] = slot
    end

    -- Stacked beside the slots, so long recipe names fit on the title row
    frame.unitRadio = CreateTargetRadio(frame, L["On the mouseover unit"], "unit")
    frame.unitRadio:SetPoint("TOPLEFT", frame.slots[1], "TOPLEFT", 290, 0)
    frame.buttonRadio = CreateTargetRadio(frame, L["Like an action button"], "button")
    frame.buttonRadio:SetPoint("TOPLEFT", frame.unitRadio, "BOTTOMLEFT", 0, -4)

    frame.insert = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
    frame.insert:SetText(L["Insert"])
    frame.insert:SetHeight(22)
    config:FitButtonToText(frame.insert, 80)
    frame.insert:SetPoint("BOTTOMRIGHT", -10, 10)
    frame.insert:SetScript("OnClick", function()
        panel:Insert()
    end)

    frame.preview = frame:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    frame.preview:SetPoint("BOTTOMLEFT", 12, 14)
    frame.preview:SetPoint("RIGHT", frame.insert, "LEFT", -8, 0)
    frame.preview:SetJustifyH("LEFT")
    frame.preview:SetMaxLines(2)

    -- Same help box pattern as the edit page's "Add binding" box
    frame.helpBox = CreateFrame("Frame", nil, frame, "GlowBoxTemplate")
    frame.helpBox:SetSize(300, 75)
    frame.helpBox:SetPoint("TOPLEFT", config.ui, "TOPRIGHT", 10, -5)
    frame.helpBox:SetFrameStrata("HIGH")
    frame.helpBox.Text = frame.helpBox:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    frame.helpBox.Text:SetJustifyH("LEFT")
    frame.helpBox.Text:SetJustifyV("MIDDLE")
    frame.helpBox.Text:SetPoint("TOPLEFT", 10, -5)
    frame.helpBox.Text:SetPoint("BOTTOMRIGHT", -10, 5)
    frame.helpBox.Text:SetText(L["Click or drag spells from the window to the right into the recipe slots. Drag items from your bags or character pane."])

    -- Remember where each game cursor pickup came from, see DropCursorOnSlot
    frame:SetScript("OnShow", function(self)
        self:RegisterEvent("CURSOR_CHANGED")
    end)
    frame:SetScript("OnHide", function(self)
        self:UnregisterEvent("CURSOR_CHANGED")
        panel:CancelCatalogDrag()
    end)
    frame:SetScript("OnEvent", function()
        panel:RecordCursorSource()
    end)

    panel.dragIcon = CreateFrame("Frame", nil, UIParent)
    panel.dragIcon:SetSize(SLOT_SIZE, SLOT_SIZE)
    panel.dragIcon:SetFrameStrata("TOOLTIP")
    panel.dragIcon.texture = panel.dragIcon:CreateTexture(nil, "ARTWORK")
    panel.dragIcon.texture:SetAllPoints()
    panel.dragIcon:Hide()
    panel.dragIcon:SetScript("OnUpdate", function(self)
        local x, y = GetCursorPosition()
        local scale = UIParent:GetEffectiveScale()
        self:ClearAllPoints()
        self:SetPoint("CENTER", UIParent, "BOTTOMLEFT", x / scale, y / scale)
    end)
end

---@param recipe MacroRecipe
function panel:Open(recipe)
    panel.state = { recipe = recipe, target = "unit", values = {} }
    panel.cursorSource = nil

    local frame = panel.frame
    frame.title:SetText(L["Insert recipe: %s"]:format(recipe.name))
    frame.unitRadio:SetShown(recipe.targeted)
    frame.buttonRadio:SetShown(recipe.targeted)

    for index, button in ipairs(frame.slots) do
        local slot = recipe.slots[index]
        button.slot = slot
        button:SetShown(slot ~= nil)
        button.label:SetShown(slot ~= nil)
        if slot then
            button.label:SetText(slot.label)
        end
    end

    frame:Show()
    panel:Update()
end

function panel:Close()
    if not panel.state then
        return
    end
    panel:CancelCatalogDrag()
    panel.state = nil
    panel.frame:Hide()
    panel.callbacks.onClose()
end

function panel:SetTarget(target)
    panel.state.target = target
    panel:Update()
end

function panel:GetSlotValue(index)
    return panel.state and panel.state.values[index]
end

local function showError(message)
    UIErrorsFrame:AddMessage(message, RED_FONT_COLOR:GetRGB())
end

-- Returns false when the slot refuses the value
function panel:SetSlotValue(index, value)
    ---@type MacroRecipeSlot
    local slot = panel.state.recipe.slots[index]
    if value and slot.accepts and not slot.accepts(value) then
        showError(slot.refusal)
        return false
    end

    panel.state.values[index] = value
    panel:Update()

    local button = panel.frame.slots[index]
    if button:IsMouseOver() then
        Slot_OnLeave(button)
        Slot_OnEnter(button)
    end
    return true
end

-- The macro text, with each empty slot shown as its label
function panel:GetText()
    local state = panel.state
    local values, complete = {}, true
    for index, slot in ipairs(state.recipe.slots) do
        local value = state.values[index]
        if value then
            values[slot.key] = value.text
        else
            values[slot.key] = "<" .. slot.label .. ">"
            complete = false
        end
    end
    return addon:BuildMacroRecipeText(state.recipe, values, state.target), complete
end

function panel:Update()
    local state = panel.state
    local frame = panel.frame

    frame.unitRadio:SetChecked(state.target == "unit")
    frame.buttonRadio:SetChecked(state.target == "button")

    for index, button in ipairs(frame.slots) do
        local value = state.values[index]
        button.icon:SetTexture(value and value.icon or nil)
        button.icon:SetShown(value ~= nil)
    end

    local text, complete = panel:GetText()
    local oneLine = text:gsub("\n", "  |cff808080//|r  ")
    frame.preview:SetText(oneLine)
    frame.insert:SetEnabled(complete)
    frame.helpBox:SetShown(not complete)
end

function panel:Insert()
    if panel.frame.insert:IsEnabled() then
        local text = panel:GetText()
        panel.callbacks.onInsert(text)
        panel:Close()
    end
end

--[[-------------------------------------------------------------------
--  Filling slots
-------------------------------------------------------------------]] ---

function panel:FindFirstEmpty(kind)
    for index, slot in ipairs(panel.state.recipe.slots) do
        if slot.kind == kind and not panel.state.values[index] then
            return index
        end
    end
end

-- Drags from an action bar remove the action from the bar, so leave those
-- on the cursor for the player to put back
function panel:IsActionButtonUnderMouse()
    local focus
    if GetMouseFoci then
        focus = GetMouseFoci()[1]
    else
        focus = GetMouseFocus()
    end
    local hasAction = focus and (type(focus.action) == "number" or (focus.GetAttribute and focus:GetAttribute("action") ~= nil))
    return not not hasAction
end

-- nil until something is picked up while the recipe is open
function panel:RecordCursorSource()
    local hasCursor = GetCursorInfo() ~= nil
    local fromActionBar = hasCursor and panel:IsActionButtonUnderMouse()
    if fromActionBar then
        panel.cursorSource = "actionbar"
    elseif hasCursor then
        panel.cursorSource = "other"
    else
        panel.cursorSource = nil
    end
end

-- Only pickups made while the recipe is open are taken; anything picked up
-- earlier has an unknown source and stays on the cursor
function panel:DropCursorOnSlot(index)
    local slot = panel.state and panel.state.recipe.slots[index]
    local kind, id = addon:ParseCursorInfo(GetCursorInfo())
    if not slot or kind ~= slot.kind then
        return
    end
    if panel.cursorSource == "actionbar" then
        showError(L["Action bar buttons can't be used in a recipe. Drag from your spellbook or bags instead."])
        return
    end
    if panel.cursorSource ~= "other" then
        return
    end

    local value
    if kind == "spell" then
        value = spellValue(id)
    else
        value = itemValue(id)
    end
    if value and panel:SetSlotValue(index, value) then
        ClearCursor()
    end
end

-- The slot kind and value for a spell list entry, or nil
function panel:GetCatalogValue(entryType, entryId)
    if config:IsSpellEntryType(entryType) then
        local value = spellValue(entryId)
        return value and "spell", value
    end

    local trinketSlot = panel:GetTrinketSlot(entryType, entryId)
    local itemID = trinketSlot and GetInventoryItemID("player", trinketSlot)
    if itemID then
        return "item", itemValue(itemID, trinketSlot)
    end
end

-- A click on the spell list; returns true when the panel used it
function panel:ReceiveCatalogAction(entryType, entryId)
    if not panel.state then
        return false
    end

    local kind, value = panel:GetCatalogValue(entryType, entryId)
    local index = kind and panel:FindFirstEmpty(kind)
    if index then
        panel:SetSlotValue(index, value)
    elseif kind then
        showError(L["This recipe has no empty slot for that."])
    end
    return true
end

function panel:GetTrinketSlot(entryType, entryId)
    if entryType ~= libCatalog.entryType.Action then
        return nil
    end
    local _, _, actionType, _, payload = libActions:GetNameIconTypeUnit(entryId)
    if actionType == "item" then
        return tonumber(payload)
    end
end

-- Spell list drags use their own icon, not the game cursor, so nothing can
-- be dropped on an action bar or into the world
function panel:BeginCatalogDrag(entryType, entryId)
    local kind, value = panel:GetCatalogValue(entryType, entryId)
    if not (panel.state and kind) then
        return
    end
    panel.drag = { kind = kind, value = value }
    panel.dragIcon.texture:SetTexture(value.icon)
    panel.dragIcon:Show()
end

function panel:CancelCatalogDrag()
    panel.drag = nil
    panel.dragIcon:Hide()
end

function panel:EndCatalogDrag()
    local drag = panel.drag
    panel:CancelCatalogDrag()
    if not (drag and panel.state) then
        return
    end

    for index, button in ipairs(panel.frame.slots) do
        if button:IsVisible() and button:IsMouseOver() and button.slot.kind == drag.kind then
            panel:SetSlotValue(index, drag.value)
        end
    end
end
