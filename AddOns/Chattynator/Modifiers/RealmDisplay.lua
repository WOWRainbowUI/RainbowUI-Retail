---@class addonTableChattynator
local addonTable = select(2, ...)

local playerPattern = "(|Hplayer:[^|]+|h%[?)(|?c?)([^|]-)(|?r?)(%]?|h)"
local filterMode, colorSeparator

local function utf8sub(s, count)
  local endPos = 1
  local byte = string.byte
  for i = 1, count do
    local b = byte(s, endPos)
    if not b then
        break
    elseif b >= 240 then
        endPos = endPos + 4
    elseif b >= 224 then
        endPos = endPos + 3
    elseif b >= 192 then
        endPos = endPos + 2
    else
        endPos = endPos + 1
    end
  end
  return string.sub(s, 1, endPos - 1)
end

local function ShortenRealm(realm)
  if filterMode == "abbreviated" then
    local abbrev = utf8sub(realm, 3)
    local wordTwo, wordThree = realm:match("(%u)%l+(%u?)", 2)
    if not wordTwo then return "-" .. abbrev end
    
    local pattern = wordThree ~= "" and "%u" or "%l(%u%l)"
    for letter in realm:gmatch(pattern, 4) do
      abbrev = abbrev .. letter
    end
    realm = abbrev
  end

  local realmStyle = { 
    ["full"] = "-" .. realm,
    ["none"] = "",
    ["short"] = "-" .. utf8sub(realm, 3),
    ["abbreviated"] = "-" .. realm
  }
  return realmStyle[filterMode]
end

local function RealmDisplay(data)
  if (data.typeInfo.type == "EMOTE") or (data.typeInfo.type == "TEXT_EMOTE") then 
    return
  elseif data.typeInfo.player and data.typeInfo.player.realm and #data.typeInfo.player.realm > 0 then
    data.text = data.text:gsub(playerPattern, function(x1, x2, x3, x4, x5)
      local colorPattern = x2 == "|c" and "([fF][fF]%x%x%x%x%x%x" or "^("
      return x1 .. x2 .. x3:gsub(colorPattern .. "%d?%d?%d?:?[^-]+).*", "%1".. colorSeparator .. ShortenRealm(data.typeInfo.player.realm)) .. x4 .. x5
    end, 1)
  end
end

function addonTable.Modifiers.InitializeRealmDisplay()
  if addonTable.Constants.IsForever then
    return
  end
  filterMode = addonTable.Config.Get(addonTable.Config.Options.REALM_DISPLAY)
  local colorRealmByChatType = addonTable.Config.Get(addonTable.Config.Options.COLOR_REALM_BY_CHAT_TYPE)
  if filterMode ~= "full" or colorRealmByChatType then
    colorSeparator = colorRealmByChatType and "|r" or ""
    addonTable.Messages:AddLiveModifier(RealmDisplay)
  end
  addonTable.CallbackRegistry:RegisterCallback("SettingChanged", function(_, settingName)
    if settingName == addonTable.Config.Options.REALM_DISPLAY or addonTable.Config.Options.COLOR_REALM_BY_CHAT_TYPE then
      addonTable.Messages:RemoveLiveModifier(RealmDisplay)
      filterMode = addonTable.Config.Get(addonTable.Config.Options.REALM_DISPLAY)
      colorRealmByChatType = addonTable.Config.Get(addonTable.Config.Options.COLOR_REALM_BY_CHAT_TYPE)
      if filterMode ~= "full" or colorRealmByChatType then
        colorSeparator = colorRealmByChatType and "|r" or ""
        addonTable.Messages:AddLiveModifier(RealmDisplay)
      end
    end
  end)
end
