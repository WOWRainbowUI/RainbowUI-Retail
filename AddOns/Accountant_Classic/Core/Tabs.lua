-----------------------------------------------------------------------------------------------------
-- Description: Creates and manages the tab buttons for the Accountant Classic frame.
-- This file is used to build the tab UI and handle tab switching behavior within the main window.
-----------------------------------------------------------------------------------------------------

local _G = getfenv(0)
local LibStub = _G.LibStub
---@class ACNamespace
local private = select(2, ...)

local Client = private.Client

---Builds the retail tab textures (no XML template on mainline).
---@param tab ACTab
local function createRetailTabTextures(tab)
	local left = tab:CreateTexture(nil, "BACKGROUND")
	left:SetAtlas("uiframe-tab-left", true)
	left:SetPoint("TOPLEFT", tab, "TOPLEFT", -3, 0)
	tab.Left = left

	local right = tab:CreateTexture(nil, "BACKGROUND")
	right:SetAtlas("uiframe-tab-right", true)
	right:SetPoint("TOPRIGHT", tab, "TOPRIGHT", 7, 0)
	tab.Right = right

	local middle = tab:CreateTexture(nil, "BACKGROUND")
	middle:SetAtlas("_uiframe-tab-center", true)
	middle:SetHorizTile(true)
	middle:SetPoint("LEFT", left, "RIGHT")
	middle:SetPoint("RIGHT", right, "LEFT")
	tab.Middle = middle

	local leftActive = tab:CreateTexture(nil, "BACKGROUND")
	leftActive:SetAtlas("uiframe-activetab-left", true)
	leftActive:SetPoint("TOPLEFT", tab, "TOPLEFT", -1, 0)
	tab.LeftActive = leftActive

	local rightActive = tab:CreateTexture(nil, "BACKGROUND")
	rightActive:SetAtlas("uiframe-activetab-right", true)
	rightActive:SetPoint("TOPRIGHT", tab, "TOPRIGHT", 8, 0)
	tab.RightActive = rightActive

	local middleActive = tab:CreateTexture(nil, "BACKGROUND")
	middleActive:SetAtlas("_uiframe-activetab-center", true)
	middleActive:SetHorizTile(true)
	middleActive:SetPoint("LEFT", leftActive, "RIGHT")
	middleActive:SetPoint("RIGHT", rightActive, "LEFT")
	tab.MiddleActive = middleActive

	local text = tab:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
	text:SetPoint("CENTER", tab, "CENTER", 0, 2)
	tab.Text = text
end

---Creates a bottom tab button styled for the running client: CharacterFrameTabButtonTemplate
---on Classic clients, the uiframe-tab atlases on Retail. Used by the main window and the
---currency window.
---@param parent Frame
---@param name string Global name
---@param id integer
---@param text string?
---@return ACTab
function AccountantClassic_CreateTabButton(parent, name, id, text)
	local template
	if Client.isAnyClassic then
		template = "CharacterFrameTabButtonTemplate"
	end

	local tab = CreateFrame("Button", name, parent, template) --[[@as ACTab]]
	tab:SetID(id)
	tab:SetSize(10, 32)
	if not template then
		createRetailTabTextures(tab)
	else
		tab.Text = tab.Text or _G[name.."Text"]
	end
	if text then
		tab.Text:SetText(text)
	end
	return tab
end

---@param parent ACMainFrame
---@param index integer
---@param text string
---@return ACTab
local function createTab(parent, index, text)
	local tab = AccountantClassic_CreateTabButton(parent, parent:GetName().."Tab"..index, index, text)
	tab:SetScript("OnEnter", AccountantClassicTabButtonMixin.OnEnter)
	tab:SetScript("OnLeave", AccountantClassicTabButtonMixin.OnLeave)
	tab:SetScript("OnClick", AccountantClassicTabButtonMixin.OnClick)
	tab:SetScript("OnShow", AccountantClassicTabButtonMixin.OnShow)
	tab:RegisterEvent("DISPLAY_SIZE_CHANGED")
	tab:SetScript("OnEvent", AccountantClassicTabButtonMixin.OnEvent)
	AccountantClassicTabButtonMixin.OnLoad(tab)
	return tab
end

---Creates and anchors the bottom tabs.
---@param parent ACMainFrame
---@return ACTab[]
function AccountantClassic_CreateTabs(parent)
	local tabText = private.constants.tabText
	local tabs = {}
	for index = 1, #tabText do
		tabs[index] = createTab(parent, index, tabText[index])
	end

	local firstTab = tabs[1]
	firstTab:SetPoint("BOTTOMLEFT", parent, "BOTTOMLEFT", Client.isAnyClassic and 5 or 15, -20)
	for index = 2, 10 do
		local previous = tabs[index == 2 and 1 or index - 2]
		local offset = Client.isAnyClassic and -20 or 5
		local y = index == 3 and (Client.isAnyClassic and -26 or -32) or 0
		tabs[index]:SetPoint("LEFT", previous, "RIGHT", offset, y)
	end
	tabs[11]:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", Client.isAnyClassic and 0 or -5, -20)
	return tabs
end

AccountantClassicTabButtonMixin = {};

function AccountantClassicTabButtonMixin:OnLoad()
	local TabText = private.constants.tabText
	local i = self:GetID()
	
	self:SetFrameLevel(self:GetFrameLevel() + 4);
	self:RegisterEvent("DISPLAY_SIZE_CHANGED");
	self.Text:SetText(TabText[i]);
end

---@param self ACTab
local function updateTabResize(self)
	if (Client.isAnyClassic) then
		PanelTemplates_TabResize(self, 0, nil, 36, 88);
	else
		local parent = self:GetParent() --[[@as ACMainFrame]]
		PanelTemplates_TabResize(self, parent.tabPadding, nil, parent.minTabWidth, parent.maxTabWidth);
	end
end

---@param event string
---@param ... any
function AccountantClassicTabButtonMixin:OnEvent(event, ...)
	if self:IsVisible() then
		updateTabResize(self)
	end
end

function AccountantClassicTabButtonMixin:OnShow()
	updateTabResize(self)
end

function AccountantClassicTabButtonMixin:OnEnter()
	local TabTooltipText = private.constants.tabTooltipText
	local i = self:GetID()
	
	GameTooltip:SetOwner(self, "ANCHOR_RIGHT");
	GameTooltip:SetText(TabTooltipText[i], 1.0, 0.82, 0);
end

function AccountantClassicTabButtonMixin:OnLeave()
	GameTooltip_Hide();
end

function AccountantClassicTabButtonMixin:OnClick()
	private.SelectTab(self:GetID())
end
