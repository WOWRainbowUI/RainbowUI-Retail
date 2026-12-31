-- Forever/Main.lua - Last file on WoW Forever: hides the parts of Retail's window
-- that Forever has no use for, then adds the slash command and minimap button.
local addonName, lv = ...

-- No weekly quest box: the calendar keeps Retail's height with the totals under
-- it, and the character list runs to the bottom (Retail has a strip there).
lv.CALENDAR_PANEL_HEIGHT = 484 -- fits a six-week month
lv.GoldBox:Hide() -- opened by the Profit tab
lv.WeeklyBox:Hide()
lv.WeeklyBox = nil
lv.charBg:SetPoint("BOTTOMLEFT", 35, 26)

lv.InitForeverFactions()

-- Calendar filter: no Timewalking or dungeon events.
for i, key in ipairs({ "darkmoon", "pvp", "bonus" }) do
    lv.filterChecks[key]:ClearAllPoints()
    lv.filterChecks[key]:SetPoint("TOPLEFT", 15, -60 - (i - 1) * 28)
end
lv.filterChecks.timewalking:Hide()
lv.filterChecks.dungeon:Hide()
lv.FilterFrame:SetHeight(156)

-- Options: only those that do something here.
local HAS_VOLUME_FOG = GetCVar and GetCVar("VolumeFog") ~= nil
local sections = lv.OptionsModern.SECTIONS
sections[2].rows = HAS_VOLUME_FOG and { "timePlayed", "volumeFog", "levelUpVoice", "levelUpScreenshot", "levelUpEmote" }
    or { "timePlayed", "levelUpVoice", "levelUpScreenshot", "levelUpEmote" }
sections[3].rows = { "calendarHighlights", "clock24", "classArt" }
sections[4].rows = { "bagViewing", "overlay" }
for _, region in ipairs({ lv.disableTeleportsCB, lv.disableTeleportsDesc, lv.miniFolioEnabledCB, lv.miniFolioEnabledDesc,
    lv.disableRunestonePinsCB, lv.disableRunestonePinsDesc }) do
    region:Hide()
end
if not HAS_VOLUME_FOG then
    lv.disableVolumeFogCB:Hide()
    lv.disableVolumeFogDesc:Hide()
end

-- UI/Profit.lua's own version also redraws Retail's weekly quest box, which does
-- not exist here. The goal editor calls this after saving a goal.
function lv.UpdateTrackingDisplays()
    if not lv.LVWindow:IsShown() then return end
    if lv.IsProfitViewVisible() then lv.UpdateProfitDisplays() end
    if lv.WorldEventsFrame:IsShown() then lv.UpdateWorldEventsFrame() end
end

local function ToggleWindow()
    lv.LVWindow:SetShown(not lv.LVWindow:IsShown())
end

SLASH_LITEVAULT1 = "/lv"
SLASH_LITEVAULT2 = "/litevault"
SlashCmdList["LITEVAULT"] = ToggleWindow

local loader = CreateFrame("Frame")
loader:RegisterEvent("ADDON_LOADED")
loader:SetScript("OnEvent", function(self, _, name)
    if name ~= addonName then return end
    self:UnregisterEvent("ADDON_LOADED")
    LibStub("LibDBIcon-1.0"):Register("LiteVault", LibStub("LibDataBroker-1.1"):NewDataObject("LiteVault", {
        type = "data source",
        text = "LiteVault",
        icon = "Interface\\AddOns\\LiteVault\\button.png",
        OnClick = ToggleWindow,
        OnTooltipShow = function(tooltip)
            tooltip:AddLine("LiteVault")
            tooltip:AddLine("|cff9933ffv" .. lv.GetAddonVersion() .. "|r")
        end,
    }), LiteVaultMinimapDB)
end)
