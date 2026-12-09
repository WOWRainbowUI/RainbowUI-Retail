---@class addonTableSyndicator
local addonTable = select(2, ...)

addonTable.Locales = addonTable.AllLocales[GetLocale()]
for key, translation in pairs(addonTable.AllLocales.enUS) do
  if not addonTable.Locales[key] then
    addonTable.Locales[key] = translation
  end
end

Syndicator.Locales = addonTable.Locales
table.freeze(addonTable.Locales)
