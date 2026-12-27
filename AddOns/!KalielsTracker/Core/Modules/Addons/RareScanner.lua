--- Kaliel's Tracker
--- Copyright (c) 2012-2026, Marouan Sabbagh <mar.sabbagh@gmail.com>
--- All Rights Reserved.
---
--- This file is part of addon Kaliel's Tracker.

---@type KT
local addonName, KT = ...

---@class AddonRareScanner : KTmodule
local M = KT:NewModule("AddonRareScanner")
M.COMPATIBLE_VERSION = "12.1.7.5"
M.MIN_COMPATIBLE_VERSION = "11.2.0.11"
KT.AddonRareScanner = M

local _DBG = function(...) if _DBG then _DBG("KT", ...) end end

local db, dbChar
local RareScanner = RareScanner
local RSbutton = RARESCANNER_BUTTON
local L

local content
local contentHeight = 80
local lootNumItems = 14
local lootNumItemsPerRow = 7

local ICON = {
    WantedHeartOn = CreateTextureMarkup("Interface\\AddOns\\RareScanner\\Media\\Textures\\WantedHeartOn", 64, 64, 12, 12, 0, 1, 0, 1, -3)
}

local settings = {
	headerText = "RareScanner",
	blockOffsetX = 0
}
KT_RareScannerObjectiveTrackerMixin = CreateFromMixins(KT_ObjectiveTrackerModuleMixin, settings)

-- Internal ------------------------------------------------------------------------------------------------------------

local function SetupOptions(versionText)
	if not KT:Addon_IsModule(KT.Options) then return end

	KT.Options.AddAddonOption("general", {
		addonRareScanner = {
			name = "RareScanner",
			desc = "Version: "..versionText,
			descStyle = "inline",
			type = "toggle",
			width = 1.05,
			disabled = function()
				return not C_AddOns.IsAddOnLoaded("RareScanner")
			end,
			order = 1,
		},
		addonRareScannerDesc = {
			name = "Enables display of detected Rare NPCs inside the tracker.",
			type = "description",
			width = "double",
			order = 2,
		}
	})
end

local function RS_SetOptions()
	local profile = RareScanner.db.profile
	profile.display.displayMiniature = true
	profile.display.displayButtonContainers = false
	profile.display.enableNavigation = true
	if RSbutton.OnStyleApplied then
		-- Forever
		profile.display.buttonTooltipsScale = 1
	else
		-- Retail
		profile.loot.numItems = lootNumItems
		profile.loot.numItemsPerRow = lootNumItemsPerRow
	end
end

local function RS_Setup()
	L = LibStub("AceLocale-3.0"):GetLocale("RareScanner")

	RS_SetOptions()
	RareScanner.db.RegisterCallback(addonName, "OnProfileChanged", RS_SetOptions)
	RareScanner.db.RegisterCallback(addonName, "OnProfileCopied", RS_SetOptions)
	RareScanner.db.RegisterCallback(addonName, "OnProfileReset", RS_SetOptions)
end

local function RS_HideButton()
	RSbutton.ModelView:Hide()
	RSbutton:SetAlpha(0)

	KT:Prot("ClearAllPoints", RSbutton)
	KT:Prot("SetPoint", RSbutton, "TOPLEFT", -10000, 10000)
end

local function RS_SetLootBarStyle()
	if RSbutton.OnStyleApplied then
		-- Forever
		content.style = RSbutton.style
		content.style.lootCounter.show = false

		local loot = content.style.loot
		loot.layout = "rows"
		loot.perRow = lootNumItemsPerRow
		loot.max = lootNumItems
		loot.iconSize = 20
		loot.spacing = 1
		loot.background.type = "none"
		loot.border.type = "none"
	end

	local lootBar = RSbutton.LootBar
	lootBar:ClearAllPoints()
	lootBar:SetPoint("TOPLEFT", content.title, "BOTTOMLEFT", 1, -10)
end

local function Rare_UpdateNavigation(button)
	content.nextButton:SetShown(button.NextButton:EnableNextButton())
	content.prevButton:SetShown(button.PreviousButton:EnablePreviousButton())
end

local function Rare_Show(button)
	RS_HideButton()

	content.button:SetAttribute("macrotext1", button:GetAttribute("macrotext"))

	if button.displayID then
		content.model:SetDisplayInfo(button.displayID)
	else
		content.model:ClearModel()
	end

	local text = button.preEvent and string.format(L["PRE_EVENT"], button.name) or button.name
	content:SetStringText(content.title, text, KT_OBJECTIVE_TRACKER_COLOR["Header"], content.isHighlighted)

	Rare_UpdateNavigation(button)

	KT_RareScannerObjectiveTracker.RShasContent = true
	KT_RareScannerObjectiveTracker:MarkDirty()

	KT:SendSignal("VISIBILITY_FLAG", "rare", true)
end

local function Rare_UpdateBodyHeight()
	local height = content.title:GetHeight()

	local numItems = RSbutton.LootBar.itemFramesPool:GetNumActive()
	if RareScanner.db.profile.loot.displayLoot and numItems > 0 then
		height = height + (numItems > lootNumItemsPerRow and 42 or 21) + 10
	end

	content.button.wrapper:SetHeight(height)

	height = max(contentHeight, height)
	content.body:SetHeight(height)

	return height
end

local function Rare_UpdateDescText()
	local text
	if RSbutton.wantedOffer then
		text = ICON.WantedHeartOn..RSbutton.Description_text:GetText()
	end
	local show = (text ~= nil and text ~= "")

	local height = content:SetStringText(content.description, text, nil, content.isHighlighted)
	content.description:SetShown(show)

	return show and height + 4 or 0
end

local function SetFrames()
	RSbutton:SetMovable(false)
	RSbutton:RegisterForDrag()
	RSbutton:SetClampedToScreen(false)
	RSbutton.LootBar.LootBarToolTip:SetScale(1)
	RSbutton.LootBar.LootBarToolTipComp1:SetScale(0.55)
	RSbutton.LootBar.LootBarToolTipComp2:SetScale(0.55)

	content = CreateFrame("Frame")
	Mixin(content, KT_RareScannerBlockMixin)
	content:Hide()

	local button = CreateFrame("Button", nil, content, "InsecureActionButtonTemplate")
	button:SetPoint("TOPLEFT", 3, 0)
	button:SetPoint("BOTTOMRIGHT", -6, 0)
	button:SetScript("OnEnter", function() content:OnEnter() end)
	button:SetScript("OnLeave", function() content:OnLeave() end)
	button:RegisterForClicks("AnyUp")
	button:SetAttribute("useOnKeyDown", false)
	button:SetAttribute("type1", "macro")
	button:SetAttribute("type2", "closebutton")
	button:SetScript("PostClick", function(_, btn)
		KT.InCombatBlocked()
		if not IsModifierKeyDown() then
			RSbutton:GetScript("PostClick")(RSbutton, btn)
		end
	end)
	button.closebutton = function()
		RSbutton.CloseButton:Click()
	end
	content.button = button

    local body = CreateFrame("Frame", nil, button)
    body:SetHeight(contentHeight)
    body:SetPoint("TOPLEFT")
    body:SetPoint("TOPRIGHT")
    content.body = body

	local model = CreateFrame("PlayerModel", nil, body)
	model:SetSize(100, contentHeight)
	model:SetPoint("LEFT", -2, 0)
	model:SetScript("OnModelLoaded", function(self)
		self:RefreshCamera()
		self:SetScript("OnModelLoaded", nil)
	end)
	content.model = model

	local halo = model:CreateTexture(nil, "BACKGROUND", nil, -1)
	halo:SetTexture("Interface\\Map\\MapFogOfWar.blp")
	halo:SetPoint("CENTER")
	halo:SetSize(256, 256)
	halo:SetBlendMode("ADD")
	halo:SetAlpha(0.4)

	local wrapper = CreateFrame("Frame", nil, body)
	wrapper:SetPoint("LEFT", model, "RIGHT")
	wrapper:SetPoint("RIGHT")
	button.wrapper = wrapper

	local title = wrapper:CreateFontString(nil, "ARTWORK", "GameFontNormal")
	title:SetPoint("TOPLEFT")
	title:SetPoint("RIGHT")
	title:SetJustifyH("LEFT")
	content.title = title

	local lootBar = RSbutton.LootBar
	lootBar:SetParent(content)
	RS_SetLootBarStyle()

	local description = button:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
	description:SetPoint("TOP", body, "BOTTOM", 0, -4)
	description:SetPoint("LEFT")
	description:SetPoint("RIGHT")
	description:Hide()
	content.description = description

	local prevButton = CreateFrame("Frame", nil, content)
	prevButton.texture = prevButton:CreateTexture(nil, "ARTWORK")
	KT.SetSprite(prevButton.texture, "arrow-left", true)
	prevButton.texture:SetPoint("TOPLEFT")
	prevButton:SetSize(10, 22)
	prevButton:SetPoint("RIGHT", button, "LEFT")
	prevButton:SetScript("OnMouseUp", function()
		if not KT.InCombatBlocked() then
			RSbutton.PreviousButton:OnPreviousMouseDown()
		end
	end)
	prevButton:SetScript("OnEnter", function(self)
		self.texture:SetVertexColor(1, 1, 1)
	end)
	prevButton:SetScript("OnLeave", function(self)
		self.texture:SetVertexColor(self.color.r, self.color.g, self.color.b)
	end)
	prevButton:Hide()
	content.prevButton = prevButton

	local nextButton = CreateFrame("Frame", nil, content)
	nextButton.texture = nextButton:CreateTexture(nil, "ARTWORK")
	KT.SetSprite(nextButton.texture, "arrow-right", true)
	nextButton.texture:SetPoint("TOPRIGHT")
	nextButton:SetSize(10, 22)
	nextButton:SetPoint("LEFT", button, "RIGHT")
	nextButton:SetScript("OnMouseUp", function()
		if not KT.InCombatBlocked() then
			RSbutton.NextButton:OnNextMouseDown()
		end
	end)
	nextButton:SetScript("OnEnter", function(self)
		self.texture:SetVertexColor(1, 1, 1)
	end)
	nextButton:SetScript("OnLeave", function(self)
		self.texture:SetVertexColor(self.color.r, self.color.g, self.color.b)
	end)
	nextButton:Hide()
	content.nextButton = nextButton
end

local function SetHooks()
	hooksecurefunc(RSbutton, "ShowButton", Rare_Show)

	RSbutton:HookScript("OnHide", function(self)
		content.model:ClearModel()

		KT_RareScannerObjectiveTracker.RShasContent = false
		KT_RareScannerObjectiveTracker:MarkDirty()

		KT:SendSignal("VISIBILITY_FLAG", "rare", false)
	end)

	hooksecurefunc(RSbutton.LootBar.itemFramesPool, "ShowIfReady", function(self)
		Rare_UpdateBodyHeight()
		KT_RareScannerObjectiveTracker:MarkDirty()
	end)

	local function LootItem_OnMouseDown(self, button)
		if not InCombatLockdown() or not IsControlKeyDown() then
			RSLootMixin.OnMouseDown(self, button)
		end
		if IsModifiedClick("CHATLINK") and ChatFrameUtil.GetActiveWindow() then
			ChatFrameUtil.InsertLink(self.itemLink)
		end
	end

	local function LootItem_OnUpdate(self)
		self:SetMouseClickEnabled(IsModifierKeyDown())
	end

	hooksecurefunc(RSLootMixin, "AddItem", function(self, itemID, numActive, dropChance, isUpgrade)
		self:SetMouseClickEnabled(IsModifierKeyDown())
		self:SetMouseMotionEnabled(true)

		if not self.KThooked then
			self:SetScript("OnMouseDown", LootItem_OnMouseDown)
			self:HookScript("OnUpdate", LootItem_OnUpdate)
			self.KThooked = true
		end
	end)

	hooksecurefunc(RSLootMixin, "OnEnter", function(self)
		if not InCombatLockdown() then
			self:SetMouseClickEnabled(IsModifierKeyDown())
		end

		if not self:CanPropagateMouseMotion() then
			content:OnEnter()
		end
		local tooltip = self:GetParent().LootBarToolTip
		tooltip:SetParent(UIParent)
		tooltip:SetFrameStrata("TOOLTIP")
		tooltip:ClearAllPoints()
		if KT.frame.anchorLeft then
			tooltip:SetPoint("TOPLEFT", content, "TOPRIGHT", db.frameScale * 19, 0)
		else
			tooltip:SetPoint("TOPRIGHT", content, "TOPLEFT", db.frameScale * -22, 0)
		end
	end)

	hooksecurefunc(RSLootMixin, "OnLeave", function(self)
		if not self:CanPropagateMouseMotion() then
			content:OnLeave()
		end
	end)

	local Noop = function() end
	RareScanner.ResetPosition = Noop

	if RSbutton.UpdateNavigationArrows then
		-- Forever
		hooksecurefunc(RSbutton, "UpdateNavigationArrows", Rare_UpdateNavigation)
	else
		-- Retail
		hooksecurefunc(RSbutton.NextButton, "AddNext", function()
			if RSbutton:IsShown() and RareScanner.db.profile.display.navigationLockEntity then
				Rare_UpdateNavigation(RSbutton)
			end
		end)
	end

	-- Forever
	if RSbutton.OnStyleApplied then
		local bck_RSbutton_OnStyleApplied = RSbutton.OnStyleApplied
		function RSbutton:OnStyleApplied()
			RS_SetLootBarStyle()
			bck_RSbutton_OnStyleApplied(self)

			if KT_RareScannerObjectiveTracker.RShasContent and not self.style.loot.show then
				KT_RareScannerObjectiveTracker:MarkDirty()
			end
		end
	end

	if RSbutton.ShowWantedOffer then
		hooksecurefunc(RSbutton, "ShowWantedOffer", function(self, offer)
			if not self.wantedOffer then return end
			Rare_Show(self)
		end)

		hooksecurefunc(RSbutton, "SetWantedText", function(self, text)
			KT_RareScannerObjectiveTracker:MarkDirty()
		end)
	end

	if RareScanner.ApplyButtonStyle then
		hooksecurefunc(RareScanner, "ApplyButtonStyle", RS_SetOptions)
	end

	if RSSettingsFrame then
		RSSettingsFrame.HideSelected = Noop
	end
end

-- External ------------------------------------------------------------------------------------------------------------

function KT_RareScannerObjectiveTrackerMixin:InitModule()
	local block = content
	block:SetParent(self.ContentsFrame)
	block.parentModule = self
	block:Init()
end

function KT_RareScannerObjectiveTrackerMixin:GetBlock(id)
	local block = content
	block.id = id
	block:Reset()

	self:AnchorBlock(block)

	return block
end

function KT_RareScannerObjectiveTrackerMixin:MarkBlocksUnused()
	content.used = nil
end

function KT_RareScannerObjectiveTrackerMixin:FreeUnusedBlocks()
	if not content.used then
		content:Hide()
	end
end

function KT_RareScannerObjectiveTrackerMixin:LayoutContents()
	if self.RShasContent then
		local block = self:GetBlock("rarescanner")

		local bodyHeight = Rare_UpdateBodyHeight()
		local descHeight = Rare_UpdateDescText()
		block.height = bodyHeight + descHeight

		self:LayoutBlock(block)
	end
end

KT_RareScannerBlockMixin = CreateFromMixins(KT_ObjectiveTrackerBlockMixin)

function KT_RareScannerBlockMixin:Init()
	self.usedLines = {}  -- unused, needed throughout KT_ObjectiveTrackerBlockMixin
end

function KT_RareScannerBlockMixin:OnLayout()
	self.model:RefreshCamera()
end

function KT_RareScannerBlockMixin:SetStringText(fontString, text, colorStyle, useHighlight)
	fontString:SetHeight(0)  -- force a clear of internals or GetHeight() might return an incorrect value
	fontString:SetText(text)

	colorStyle = colorStyle or KT_OBJECTIVE_TRACKER_COLOR["Normal"]
	if useHighlight and colorStyle.reverse then
		colorStyle = colorStyle.reverse
	end
	if fontString.colorStyle ~= colorStyle then
		fontString:SetTextColor(colorStyle.r, colorStyle.g, colorStyle.b)
		fontString.colorStyle = colorStyle
	end

	return fontString:GetHeight()
end

function KT_RareScannerBlockMixin:OnEnter()
	self.isHighlighted = true
	self:UpdateHighlight()
end

function KT_RareScannerBlockMixin:OnLeave()
	self.isHighlighted = false
	self:UpdateHighlight()
end

function KT_RareScannerBlockMixin:UpdateHighlight()
	local colorStyle = self.title.colorStyle.reverse
	if colorStyle then
		self.title:SetTextColor(colorStyle.r, colorStyle.g, colorStyle.b)
		self.title.colorStyle = colorStyle
	end

	colorStyle = self.description.colorStyle.reverse
	if colorStyle then
		self.description:SetTextColor(colorStyle.r, colorStyle.g, colorStyle.b)
		self.description.colorStyle = colorStyle
	end
end

function M.RS_PatchOptions()
	KT:Ace_RegisterOptionsPatch("RareScanner Display", function(options)
		local target = options.args
		target.displayMiniature.disabled = true
		target.displayButtonContainers.disabled = true
		target.scale.disabled = true
		target.lockPosition.disabled = true
		target.resetPosition.disabled = true
		target.enableNavigation.disabled = true
		target[addonName.."Warning"] = {
			name = " "..KT.TEXT.ADDON_IS_ACTIVE_DISABLED,
			type = "description",
			order = 0,
		}
	end)

	KT:Ace_RegisterOptionsPatch("RareScanner Loot Options", function(options)
		local target = options.args.display_options.args
		target.lootTooltipPosition.disabled = true
		target.itemsToShow.disabled = true
		target.itemsPerRow.disabled = true
		target[addonName.."Warning"] = {
			name = " "..KT.TEXT.ADDON_IS_ACTIVE_DISABLED.."\n\n",
			type = "description",
			order = 0,
		}
	end)
end

function M:SetOptions(forced)
	self:SetForced(forced)
	content.title:SetFont(KT.font, db.fontSize, db.fontFlag)
	content.title:SetShadowColor(0, 0, 0, db.fontShadow)

	content.description:SetFont(KT.font, db.fontSize - 2, db.fontFlag)
	content.description:SetShadowColor(0, 0, 0, db.fontShadow)

	local color = db.hdrBgrColorShare and KT.borderColor or db.hdrBgrColor
	content.prevButton.texture:SetVertexColor(color.r, color.g, color.b)
	content.prevButton.color = color
	content.nextButton.texture:SetVertexColor(color.r, color.g, color.b)
	content.nextButton.color = color
end

function M:OnInitialize()
	_DBG("|cffffff00Init|r - "..self:GetName(), true)
	db = KT.db.profile
	dbChar = KT.db.char
	self.isAvailable = true

	if self.isAvailable then
		local defaults = KT.MergeTables({
			profile = {
				addonRareScanner = false,
			}
		}, KT.db.defaults)
		KT.db:RegisterDefaults(defaults)
	end
end

function M:OnEnable()
	_DBG("|cff00ff00Enable|r - "..self:GetName(), true)
	local loaded, versionText = KT.CheckAddOn("RareScanner", self.COMPATIBLE_VERSION)

	SetupOptions(versionText)
	if loaded and db.addonRareScanner then
		KT:Alert_IncompatibleAddon("RareScanner", self.MIN_COMPATIBLE_VERSION)

		KT:Tracker_RegisterModule("KT_RareScannerObjectiveTracker", not self.isAvailable)

		self.RS_PatchOptions()
		RS_Setup()

		SetFrames()
		SetHooks()

		KT:RegSignal("OPTIONS_CHANGED", "SetOptions", self)
	end
end