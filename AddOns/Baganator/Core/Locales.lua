---@class addonTableBaganator
local addonTable = select(2, ...)
addonTable.Locales = addonTable.AllLocales[GetLocale()]
for key, translation in pairs(addonTable.AllLocales.enUS) do
  if not addonTable.Locales[key] then
    addonTable.Locales[key] = translation
  end
end
for key, translation in pairs(addonTable.Locales) do
  _G["BAGANATOR_L_" .. key] = translation

  if key:match("^BINDING") then
    _G["BINDING_NAME_BAGANATOR_" .. key:match("BINDING_(.*)")] = translation
  end
end
