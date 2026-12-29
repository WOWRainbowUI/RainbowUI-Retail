---@class addonTableChattynator
local addonTable = select(2, ...)

local playerPattern = "|Hplayer:[^|]+|h%[?|?c?[^-]-|?r?[^|]*|?r?%]?|h"
local roleToIcon = {
  ["simple"] = {
    ["TANK"] = "|A:roleicon-tiny-tank:TextHeight:TextHeight:0:-1|a",
    ["HEALER"] = "|A:roleicon-tiny-healer:TextHeight:TextHeight:0:-1|a",
    ["DAMAGER"] = "|A:roleicon-tiny-dps:TextHeight:TextHeight:0:-1|a",
    ["NONE"] = "",
  },
  ["classic"] = {
    ["TANK"] = "|A:UI-Frame-TankIcon:TextHeight:TextHeight:0:-1|a",
    ["HEALER"] = "|A:UI-Frame-HealerIcon:TextHeight:TextHeight:0:-1|a",
    ["DAMAGER"] = "|A:UI-Frame-DpsIcon:TextHeight:TextHeight:0:-1|a",
    ["NONE"] = "",
  },
  ["modern"] = {
    ["TANK"] = "|A:UI-LFG-RoleIcon-tank:TextHeight:TextHeight:0:-1|a",
    ["HEALER"] = "|A:UI-LFG-RoleIcon-healer:TextHeight:TextHeight:0:-1|a",
    ["DAMAGER"] = "|A:UI-LFG-RoleIcon-dps:TextHeight:TextHeight:0:-1|a",
    ["NONE"] = "",
  },
  ["elvui"] = {
    ["TANK"] = "|TInterface/AddOns/ElvUI/Game/Shared/Media/Textures/Tank:TextHeight:TextHeight:0:0:64:64:4:60:4:60|t",
    ["HEALER"] = "|TInterface/AddOns/ElvUI/Game/Shared/Media/Textures/Healer:TextHeight:TextHeight:0:0:64:64:4:60:4:60|t",
    ["DAMAGER"] = "|TInterface/AddOns/ElvUI/Game/Shared/Media/Textures/DPS:TextHeight:TextHeight:0:0:64:64:4:60:4:60|t",
    ["NONE"] = "",
  },
}

addonTable.Modifiers.roleToIcon = roleToIcon

local chatTypesToShow = {
  ["PARTY"] = true,
  ["PARTY_LEADER"] = true,
  ["RAID"] = true,
  ["RAID_LEADER"] = true,
  ["INSTANCE_CHAT"] = true,
  ["INSTANCE_CHAT_LEADER"] = true,
}

local iconStyle
local function RoleIcons(data)
  if data.typeInfo.player and data.typeInfo.player.name and chatTypesToShow[data.typeInfo.type] then
    local roleIcon = UnitGroupRolesAssigned(data.typeInfo.player.name) or "NONE"
    data.text = data.text:gsub(playerPattern, function(x1)
      return roleToIcon[iconStyle][roleIcon]..x1
    end, 1)
  end
end

function addonTable.Modifiers.InitializeRoleIcons()
  iconStyle = addonTable.Config.Get(addonTable.Config.Options.SHOW_ROLE_ICONS)
  if iconStyle ~= "none" then
    local elvUIStyle = addonTable.Skins.IsAddOnLoading("ElvUI") and addonTable.Config.Get("skins.elvui.elvui_style_role_icons")
    iconStyle = not elvUIStyle and iconStyle or "elvui"
    addonTable.Messages:AddLiveModifier(RoleIcons)
  end
  
  addonTable.CallbackRegistry:RegisterCallback("SettingChanged", function(_, settingName)
    if settingName == addonTable.Config.Options.SHOW_ROLE_ICONS or settingName == "skins.elvui.elvui_style_role_icons" then
      addonTable.Messages:RemoveLiveModifier(RoleIcons)

      iconStyle = addonTable.Config.Get(addonTable.Config.Options.SHOW_ROLE_ICONS)
      if iconStyle ~= "none" then
        local elvUIStyle = addonTable.Skins.IsAddOnLoading("ElvUI") and addonTable.Config.Get("skins.elvui.elvui_style_role_icons")
        iconStyle = not elvUIStyle and iconStyle or "elvui"
        addonTable.Messages:AddLiveModifier(RoleIcons)
      end
    end
  end)
end
