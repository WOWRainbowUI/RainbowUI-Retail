local module = {}
local moduleName = "Media"
MikSBT[moduleName] = module

local DEFAULT_SOUND_FILES = {
	["MSBT Cooldown"] = "Interface\\Addons\\MikScrollingBattleText\\Sounds\\Cooldown.ogg",
}

local client = MikSBT.Compatibility and MikSBT.Compatibility.Client
local optionalFontPath
if client and client.isForever then
	optionalFontPath = "Interface\\AddOns\\MikScrollingBattleText\\Fonts\\pepsi.otf"
end

local registry = MikSBT.Configuration.MediaRegistry:New({
	sharedMedia = LibStub("LibSharedMedia-3.0"),
	defaultFonts = MikSBT.translations.FONT_FILES,
	defaultSounds = DEFAULT_SOUND_FILES,
	optionalFontPath = optionalFontPath,
})
registry:Initialize()

if optionalFontPath then
	-- Players can supply this optional font in the addon's Fonts folder.
	registry:RegisterFont("MSBT Pepsi", optionalFontPath)
end

local function OnVariablesInitialized()
	registry:LoadSavedMedia(MikSBT.Profiles.savedMedia)
end

module.fonts = registry.fonts
module.sounds = registry.sounds
module.RegisterSound = function(name, file)
	return registry:RegisterSound(name, file)
end
module.IterateSounds = function()
	return registry:IterateSounds()
end
module.PlaySound = function(reference)
	return registry:PlaySound(reference)
end
module.RegisterFont = function(name, path)
	return registry:RegisterFont(name, path)
end
module.IterateFonts = function()
	return registry:IterateFonts()
end
module.OnVariablesInitialized = OnVariablesInitialized
module.StageImportedMedia = function(additions)
	registry:StageImportedMedia(additions)
end
module.HasImportedMedia = function()
	return registry.importedMedia ~= nil
end
module.FinishImportedMedia = function(keep, savedMedia)
	registry:FinishImportedMedia(keep, savedMedia)
end
