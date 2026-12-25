--- Kaliel's Tracker
--- Copyright (c) 2012-2026, Marouan Sabbagh <mar.sabbagh@gmail.com>
--- All Rights Reserved.
---
--- This file is part of addon Kaliel's Tracker.

---@type KT
local _, KT = ...

---@class AddonNarcissus : KTmodule
local M = KT:NewModule("AddonNarcissus")
M.COMPATIBLE_VERSION = "1.8.7 d"
KT.AddonNarcissus = M

local _DBG = function(...) if _DBG then _DBG("KT", ...) end end

local db

-- Internal ------------------------------------------------------------------------------------------------------------

local function SetupOptions(versionText)
    if not KT:Addon_IsModule(KT.Options) then return end

    KT.Options.AddAddonOption("general", {
        addonNarcissus = {
            name = "Narcissus",
            desc = "Version: "..versionText,
            descStyle = "inline",
            type = "toggle",
            width = 1.05,
            disabled = function()
                return not C_AddOns.IsAddOnLoaded("Narcissus")
            end,
            order = 1,
        },
        addonNarcissusDesc = {
            name = "Opens achievements from the tracker in the Narcissus window.",
            type = "description",
            width = "double",
            order = 2,
        }
    })
end

local function ToggleAchievementFrame()
    if Narci_AchievementFrame then
        Narci_AchievementFrame:SetShown(not Narci_AchievementFrame:IsShown())
    else
        Narci.LoadAchievementPanel()
    end
end

local function AttemptToOpenAchievement(achievementID, clickAgainToClose)
    if Narci_AchievementFrame then
        Narci_AchievementFrame:LocateAchievement(achievementID, clickAgainToClose)
    else
        Narci.LoadAchievementPanel(achievementID, clickAgainToClose)
    end
end

local function SetupAchievementsButton()
    if not KT.frame.AchievementsButton then return end

    KT.frame.AchievementsButton:SetScript("OnEnter", function(self)
        self:GetNormalTexture():SetVertexColor(1, 1, 1)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:AddLine(MicroButtonTooltipText(ACHIEVEMENT_BUTTON, "CLICK Narci_Achievement_MinimapButton:LeftButton"), 1, 1, 1)
        GameTooltip:AddLine("via Narcissus", 0.57, 0.57, 0.57)
        GameTooltip:Show()
    end)
end

-- External ------------------------------------------------------------------------------------------------------------

function M:OnInitialize()
    _DBG("|cffffff00Init|r - "..self:GetName(), true)
    db = KT.db.profile
    self.isAvailable = true

    if self.isAvailable then
        local defaults = KT.MergeTables({
            profile = {
                addonNarcissus = false,
            }
        }, KT.db.defaults)
        KT.db:RegisterDefaults(defaults)
    end
end

function M:OnEnable()
    _DBG("|cff00ff00Enable|r - "..self:GetName(), true)
    local loaded, versionText = KT.CheckAddOn("Narcissus", self.COMPATIBLE_VERSION)

    SetupOptions(versionText)
    if loaded and db.addonNarcissus then
        KT.OpenService_Override("achievements", ToggleAchievementFrame)
        KT.OpenService_Override("achievement", AttemptToOpenAchievement)

        KT:RegSignal("OPTIONS_CHANGED", SetupAchievementsButton, self)
    end
end