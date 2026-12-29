---@class addonTableChattynator
local addonTable = select(2, ...)

local playerPattern = "(|?[AT]?[^|]-|?[at]?)(|Hplayer:[^|]+|h%[?|?c?[^-]-|?r?[^|]*|?r?%]?|h)"

local genders = {"unknown", "male", "female"}
local raceCorrections = {
  ["scourge"] = "undead",
  ["zandalaritroll"] = "zandalari",
  ["highmountaintauren"] = "highmountain",
  ["lightforgeddraenei"] = "lightforged",
  ["earthendwarf"] = "earthen",
  ["harronir"] = "haranir"
}
local prefix
if addonTable.Constants.IsRetail then
  prefix = "raceicon128"
else
  prefix = "raceicon"
end

local function ClassRaceIcons(data)
  if (data.typeInfo.type == "EMOTE") or (data.typeInfo.type == "TEXT_EMOTE") then 
    return
  elseif data.typeInfo.player and data.typeInfo.player.class and data.typeInfo.player.race and data.typeInfo.player.sex then
    local classIcon = "|A:classicon-" .. data.typeInfo.player.class:lower() .. ":TextHeight:TextHeight:0:-1|a"
    local race = data.typeInfo.player.race
    local raceIcon = "|A:" .. prefix .. "-" .. (raceCorrections[race] or race) .. "-" .. genders[data.typeInfo.player.sex] .. ":TextHeight:TextHeight:0:-1|a"
    data.text = data.text:gsub(playerPattern, function(x1,x2)
      return x1 .. classIcon .. raceIcon .. x2
    end, 1)
  end
end

local function ClassIcons(data)
  if (data.typeInfo.type == "EMOTE") or (data.typeInfo.type == "TEXT_EMOTE") then 
    return
  elseif data.typeInfo.player and data.typeInfo.player.class then
    local classIcon = "|A:classicon-" .. data.typeInfo.player.class:lower() .. ":TextHeight:TextHeight:0:-1|a"
    data.text = data.text:gsub(playerPattern, function(x1,x2)
      return x1 .. classIcon .. x2
    end, 1)
  end
end

local function RaceIcons(data)
  if (data.typeInfo.type == "EMOTE") or (data.typeInfo.type == "TEXT_EMOTE") then 
    return
  elseif data.typeInfo.player and data.typeInfo.player.race and data.typeInfo.player.sex then
    local race = data.typeInfo.player.race:lower()
    local raceIcon = "|A:" .. prefix .. "-" .. (raceCorrections[race] or race) .. "-" .. genders[data.typeInfo.player.sex] .. ":TextHeight:TextHeight:0:-1|a"
    data.text = data.text:gsub(playerPattern, function(x1,x2)
      return x1 .. raceIcon .. x2
    end, 1)
  end
end

function addonTable.Modifiers.InitializeClassRaceIcons()
  local showClass =  addonTable.Config.Get(addonTable.Config.Options.CLASS_ICONS)
  local showRace = addonTable.Config.Get(addonTable.Config.Options.RACE_ICONS)
  --split for performance
  if showClass and showRace then
    addonTable.Messages:AddLiveModifier(ClassRaceIcons)
  elseif showClass then
    addonTable.Messages:AddLiveModifier(ClassIcons)
  elseif showRace then
    addonTable.Messages:AddLiveModifier(RaceIcons)
  end
  addonTable.CallbackRegistry:RegisterCallback("SettingChanged", function(_, settingName)
    if settingName == addonTable.Config.Options.CLASS_ICONS or settingName == addonTable.Config.Options.RACE_ICONS then
      addonTable.Messages:RemoveLiveModifier(ClassRaceIcons)
      addonTable.Messages:RemoveLiveModifier(ClassIcons)
      addonTable.Messages:RemoveLiveModifier(RaceIcons)

      showClass =  addonTable.Config.Get(addonTable.Config.Options.CLASS_ICONS)
      showRace = addonTable.Config.Get(addonTable.Config.Options.RACE_ICONS)
      if showClass and showRace then
        addonTable.Messages:AddLiveModifier(ClassRaceIcons)
      elseif showClass then
        addonTable.Messages:AddLiveModifier(ClassIcons)
      elseif showRace then
        addonTable.Messages:AddLiveModifier(RaceIcons)
      end
    end
  end)
end
