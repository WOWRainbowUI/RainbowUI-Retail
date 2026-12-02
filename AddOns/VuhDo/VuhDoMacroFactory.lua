local _;

local ipairs = ipairs;
local twipe = table.wipe;
local format = format;
local gsub = gsub;
local strfind = strfind;
local strlower = string.lower;
local tonumber = tonumber;

local GetMacroIndexByName = GetMacroIndexByName;
local GetMacroInfo = GetMacroInfo;
local GetItemInfo = C_Item.GetItemInfo;
local GetSpellName = C_Spell.GetSpellName;
local InCombatLockdown = InCombatLockdown;
local IsUsableItem = IsUsableItem or C_Item.IsUsableItem;

VUHDO_IS_SFX_ENABLED = true;
VUHDO_IS_SOUND_ERRORSPEECH_ENABLED = true;

local VUHDO_RAID;
local VUHDO_SPELL_CONFIG;
local VUHDO_SPELLS;
local VUHDO_RAID_MACRO_CACHE = { };
local VUHDO_TARGET_MACRO_CACHE = { };

local VUHDO_replaceMacroTemplates;

local sEmpty = { };
local sIsAnyAutoFireConfigured;
local sFireText = nil;

CreateFrame("Button", "VDSTB", nil, "SecureActionButtonTemplate"):SetAttribute("type", "stop"); -- Calls SpellStopTargeting
local sStopTargetText = "/click VDSTB LeftButton\n";

local sKeyBindingPrefix = "VUHDO_KEY_ASSIGN_";

local sBattleRezListenerFrame = CreateFrame("Frame", "VuhDoBattleRezListener");
local sBattleRezItemsPending = 0;



--
function VUHDO_refreshItemBindings()

	VUHDO_resetMacroCaches();

	VUHDO_invalidateBindingCodeCache();

	if not InCombatLockdown() then
		VUHDO_updateBindingCodeAttributes();
	end

	VUHDO_timeReloadUI(1);

	VUHDO_rebuildKeyboardMacros();

	return;

end



--
local tNumPending;
local tName;
function VUHDO_battleRezListenerOnEvent(aFrame, anEvent, anItemID, anIsSuccess)

	if "GET_ITEM_INFO_RECEIVED" ~= anEvent then
		return;
	end

	if not anIsSuccess or not VUHDO_BATTLE_REZ_ITEM_LOOKUP[anItemID] then
		return;
	end

	VUHDO_refreshItemBindings();

	tNumPending = 0;

	for _, tItemID in ipairs(VUHDO_BATTLE_REZ_ITEM_IDS) do
		tName = GetItemInfo(tItemID);

		if tName == nil then
			tNumPending = tNumPending + 1;
		end
	end

	sBattleRezItemsPending = tNumPending;

	if sBattleRezItemsPending <= 0 then
		aFrame:UnregisterEvent("GET_ITEM_INFO_RECEIVED");
	end

	return;

end

sBattleRezListenerFrame:SetScript("OnEvent", VUHDO_battleRezListenerOnEvent);



--
function VUHDO_macroFactoryInitLocalOverrides()

	VUHDO_RAID = _G["VUHDO_RAID"];
	VUHDO_SPELL_CONFIG = _G["VUHDO_SPELL_CONFIG"];
	VUHDO_SPELLS = _G["VUHDO_SPELLS"];

	VUHDO_replaceMacroTemplates = _G["VUHDO_replaceMacroTemplates"];

	sIsAnyAutoFireConfigured = VUHDO_SPELL_CONFIG["IS_AUTO_FIRE"]	and (
		VUHDO_SPELL_CONFIG["IS_FIRE_TRINKET_1"]
		or VUHDO_SPELL_CONFIG["IS_FIRE_TRINKET_2"]
		or VUHDO_SPELL_CONFIG["IS_FIRE_GLOVES"]
		or (VUHDO_SPELL_CONFIG["IS_FIRE_CUSTOM_1"] and not VUHDO_strempty(VUHDO_SPELL_CONFIG["FIRE_CUSTOM_1_SPELL"]))
		or (VUHDO_SPELL_CONFIG["IS_FIRE_CUSTOM_2"] and not VUHDO_strempty(VUHDO_SPELL_CONFIG["FIRE_CUSTOM_2_SPELL"]))
	);

	tNumPending = 0;

	for _, tItemID in ipairs(VUHDO_BATTLE_REZ_ITEM_IDS) do
		tName = GetItemInfo(tItemID);

		if tName == nil then
			tNumPending = tNumPending + 1;
		end
	end

	sBattleRezItemsPending = tNumPending;

	if sBattleRezItemsPending > 0 then
		sBattleRezListenerFrame:RegisterEvent("GET_ITEM_INFO_RECEIVED");
	end

	return;

end



--
function VUHDO_resetMacroCaches()

	twipe(VUHDO_RAID_MACRO_CACHE);
	twipe(VUHDO_TARGET_MACRO_CACHE);

	sFireText = nil;

	return;

end



--
local function VUHDO_isFireSomething(anAction)

	return sIsAnyAutoFireConfigured and (VUHDO_SPELL_CONFIG["IS_FIRE_HOT"] or not (VUHDO_SPELLS[anAction] or sEmpty)["isHot"]);

end



--
local tInstant, tModi2, tCustomUnit;
local function VUHDO_getInstantFireText(aSlotNum)

	tInstant = VUHDO_SPELL_CONFIG["FIRE_CUSTOM_" .. aSlotNum .. "_SPELL"];

	if VUHDO_SPELL_CONFIG["IS_FIRE_CUSTOM_" .. aSlotNum] and not VUHDO_strempty(tInstant) then

		tCustomUnit = VUHDO_SPELL_CONFIG["custom" .. aSlotNum .. "Unit"] or ""

		if VUHDO_SPELL_CONFIG["IS_FIRE_OUT_FIGHT"] then
			if (VUHDO_SPELLS[tInstant] or sEmpty)["noselftarget"] then
				tModi2 = " ";
			else
				tModi2 = " " .. "[" .. tCustomUnit .. ",exists]" .. " ";
			end
		else
			if (VUHDO_SPELLS[tInstant] or sEmpty)["noselftarget"] then
				tModi2 = " [combat] ";
			else
				tModi2 = " " .. "[combat," .. tCustomUnit .. ",exists]" .. " ";
			end
		end

		return "/use" .. tModi2 .. tInstant .. "\n";
	else
		return "";
	end

end



--
local tModi;
local function VUHDO_getFireText(anAction)

	if VUHDO_isFireSomething(anAction) then
		if not sFireText then
			sFireText = "";

			-- FIXME: Patch 10.0.0 is causing game stutters when console commands are run
			if VUHDO_IS_SFX_ENABLED then
				--sFireText = sFireText .. "/console Sound_EnableSFX 0\n";
			end

			-- FIXME: Patch 10.0.0 is causing game stutters when console commands are run
			if VUHDO_IS_SOUND_ERRORSPEECH_ENABLED then
				--sFireText = sFireText .. "/console Sound_EnableErrorSpeech 0\n";
			end

			tModi = VUHDO_SPELL_CONFIG["IS_FIRE_OUT_FIGHT"] and " " or " [combat] ";

			if VUHDO_SPELL_CONFIG["IS_FIRE_GLOVES"] then
				sFireText = sFireText .. "/use".. tModi .."10\n";
			end

			if VUHDO_SPELL_CONFIG["IS_FIRE_TRINKET_1"] then
				sFireText = sFireText .. "/use".. tModi .."13\n";
			end

			if VUHDO_SPELL_CONFIG["IS_FIRE_TRINKET_2"] then
				sFireText = sFireText .. "/use".. tModi .."14\n";
			end

			-- Instant 1
			sFireText = sFireText .. VUHDO_getInstantFireText(1);
			-- Instant 2
			sFireText = sFireText .. VUHDO_getInstantFireText(2);

			-- Ton wieder an
			-- FIXME: Patch 10.0.0 is causing game stutters when console commands are run
			if VUHDO_IS_SOUND_ERRORSPEECH_ENABLED then
				--sFireText = sFireText .. "/console Sound_EnableErrorSpeech 1\n";
			end

			-- FIXME: Patch 10.0.0 is causing game stutters when console commands are run
			if VUHDO_IS_SFX_ENABLED then
				--sFireText = sFireText .. "/console Sound_EnableSFX 1\n";
			end

			sFireText = sFireText .. "/run UIErrorsFrame:Clear()\n";
		end

		return sFireText;
	else
		return "";
	end

end



--
local tStopText;
local function VUHDO_getMacroPreambleText(anAction)

	if VUHDO_SPELL_CONFIG["IS_CANCEL_CURRENT"] then
		tStopText = "/stopcasting\n";
	else
		tStopText = "";
	end

	return sStopTargetText .. tStopText .. VUHDO_getFireText(anAction);

end



--
local function VUHDO_getMacroPetUnit(aTarget)
	if VUHDO_RAID[aTarget] and not VUHDO_RAID[aTarget]["isPet"] then
		return VUHDO_RAID[aTarget]["petUnit"];
	else
		return nil;
	end
end



--
local function VUHDO_isUsableItemAction(anAction)

	if not anAction or anAction == "" then
		return false;
	end

	if VUHDO_isItemIdAction(anAction) then
		return true;
	end

	return IsUsableItem(anAction);

end



--
local tLowerHostile;
local function VUHDO_getEnemyActionText(aHostileAction)

	tLowerHostile = strlower(aHostileAction);

	if "target" == tLowerHostile then
		return "/tar [harm,@vuhdo]";
	elseif "focus" == tLowerHostile then
		return "/focus [harm,@vuhdo]";
	elseif "assist" == tLowerHostile then
		return "/assist [harm,@vuhdo]";
	elseif #aHostileAction > 0 and GetSpellName(aHostileAction) then
		return "/cast [harm,@vuhdo] " .. aHostileAction;
	elseif VUHDO_isUsableItemAction(aHostileAction) then
		return "/use [harm,@vuhdo] " .. aHostileAction;
	end

	return "";

end



--
local tFriendText;
local tEnemyText;
local tModiSpell;
local tMacroId, tMacroText;
local tLowerFriendly;
local tStopText;
local tIsNoHelp;
local function VUHDO_generateTargetMacroText(aTarget, aFriendlyAction, aHostileAction)
	if not aFriendlyAction or not aHostileAction then	return ""; end

	tMacroId = GetMacroIndexByName(aHostileAction);

	if tMacroId ~= 0 then
		_, _, tMacroText = GetMacroInfo(tMacroId);

		return tMacroText;
	end

	tMacroId = GetMacroIndexByName(aFriendlyAction);

	if tMacroId ~= 0 then
		_, _, tMacroText = GetMacroInfo(tMacroId);

		tEnemyText = VUHDO_getEnemyActionText(aHostileAction);

		if tEnemyText == "" then
			return tMacroText;
		end

		if VUHDO_SPELL_CONFIG["IS_CANCEL_CURRENT"] then
			tStopText = "/stopcasting\n";
		else
			tStopText = "";
		end

		return format("%s%s%s\n/stopmacro [harm,@vuhdo]\n%s", sStopTargetText, tStopText, tEnemyText, tMacroText);
	end

	tLowerFriendly = strlower(aFriendlyAction);
	tIsNoHelp = false;

	if "target" == tLowerFriendly then
		tFriendText = "/tar [noharm,@vuhdo]\n";
	elseif "focus" == tLowerFriendly then
		tFriendText = "/focus [noharm,@vuhdo]\n";
	elseif "assist" == tLowerFriendly then
		tFriendText = "/assist [noharm,@vuhdo]\n";
	elseif VUHDO_SPELL_KEY_PING == tLowerFriendly then
		tFriendText = "/ping [help,@vuhdo]Assist;[harm,@vuhdo]Attack;[exists,@vuhdo]Ping\n";
	elseif #aFriendlyAction > 0 and GetSpellName(aFriendlyAction) then
		if (VUHDO_SPELLS[aFriendlyAction] or sEmpty)["nohelp"] then
			tModiSpell = "[@vuhdo] ";
			tIsNoHelp = true;
		else
			tModiSpell = "[noharm,@vuhdo] ";
		end

		tFriendText = "/cast " .. tModiSpell .. aFriendlyAction .. "\n";

		if VUHDO_SPELL_CONFIG["IS_AUTO_TARGET"] then
			tFriendText = tFriendText .. "/tar [@vuhdo]\n";
		end
	elseif VUHDO_isUsableItemAction(aFriendlyAction) then
		tFriendText = "/use [noharm,@vuhdo] " .. aFriendlyAction .. "\n";

		if VUHDO_SPELL_CONFIG["IS_AUTO_TARGET"] then
			tFriendText = tFriendText .. "/tar [@vuhdo]\n";
		end
	else
		tFriendText = "";
	end

	if tIsNoHelp then
		tEnemyText = "";
	else
		tEnemyText = VUHDO_getEnemyActionText(aHostileAction);
	end

	return VUHDO_getMacroPreambleText(aFriendlyAction) .. tFriendText .. tEnemyText;
end



--
local tIndex;
function VUHDO_buildTargetButtonMacroText(aTarget, aFriendlyAction, aHostileAction)
	tIndex = aFriendlyAction .. "*" .. aHostileAction;

	if not VUHDO_TARGET_MACRO_CACHE[tIndex] then
		VUHDO_TARGET_MACRO_CACHE[tIndex] = VUHDO_generateTargetMacroText(aTarget, aFriendlyAction, aHostileAction);
	end

	return VUHDO_replaceMacroTemplates(VUHDO_TARGET_MACRO_CACHE[tIndex], aTarget);
end



--
local tPet;
function VUHDO_buildFocusMacroText(aTarget)
	tPet = VUHDO_getMacroPetUnit(aTarget);

	if tPet then
		return format("/focus [@%s,help][@%s,help][@%s]", aTarget, tPet, aTarget);
	else
		return "/focus [@" .. aTarget .. "]";
	end
end



--
local tPet;
function VUHDO_buildTargetMacroText(aTarget)
	tPet = VUHDO_getMacroPetUnit(aTarget);

	if tPet then
		return format("/tar [@%s,help][@%s,help][@%s]", aTarget, tPet, aTarget);
	else
		return "/tar [@" .. aTarget .. "]";
	end
end



--
local tPet;
function VUHDO_buildAssistMacroText(aTarget)
	tPet = VUHDO_getMacroPetUnit(aTarget);

	if tPet then
		return format("/assist [@%s,help][@%s,help][@%s]", aTarget, tPet, aTarget);
	else
		return "/assist [@" .. aTarget .. "]";
	end
end



--
function VUHDO_buildExtraActionButtonMacroText(aTarget)
	return "/tar [@" .. aTarget .. "]\n/click ExtraActionButton1 LeftButton\n/targetlasttarget";
end



--
function VUHDO_buildMouseLookMacroText()
	return "/run if IsMouselooking() then MouselookStop() else MouselookStart() end\n";
end



--
function VUHDO_buildPingMacroText(aTarget)

	return "/ping [@" .. aTarget .. ",harm] Attack;[@" .. aTarget .. ",help] Assist;[@" .. aTarget .. ",exists] Ping";

end



local VUHDO_PROHIBIT_HELP = {
	[VUHDO_SPELL_ID.REBIRTH] = true,
	[VUHDO_SPELL_ID.INTERCESSION] = true,
	[VUHDO_SPELL_ID.REDEMPTION] = true,
	[VUHDO_SPELL_ID.ABSOLUTION] = true,
	[VUHDO_SPELL_ID.ANCESTRAL_SPIRIT] = true,
	[VUHDO_SPELL_ID.ANCESTRAL_VISION] = true,
	[VUHDO_SPELL_ID.REVIVE] = true,
	[VUHDO_SPELL_ID.REVITALIZE] = true,
	[VUHDO_SPELL_ID.RESURRECTION] = true,
	[VUHDO_SPELL_ID.MASS_RESURRECTION] = true,
	[VUHDO_SPELL_ID.RESUSCITATE] = true,
	[VUHDO_SPELL_ID.REAWAKEN] = true,
	[VUHDO_SPELL_ID.RAISE_ALLY] = true,
	[VUHDO_SPELL_ID.RETURN] = true,
	[VUHDO_SPELL_ID.MASS_RETURN] = true,
	[VUHDO_SPELL_ID.SOULSTONE] = true,
}



--
local tRezText;
local tRezConditions;
local tItemName;
local tUnitRef;
local function VUHDO_getAutoBattleRezText(anIsKeyboard, anActionToSkip, aUnitToken)

	if not VUHDO_SPELL_CONFIG["autoBattleRez"] then
		return "";
	end

	if aUnitToken then
		tUnitRef = aUnitToken;
	elseif anIsKeyboard then
		tUnitRef = "mouseover";
	else
		tUnitRef = "vuhdo";
	end

	tRezConditions = "[dead,combat,@" .. tUnitRef;

	if VUHDO_SPELL_CONFIG["smartCastModi"] ~= "all" then
		tRezConditions = tRezConditions .. ",mod:" .. VUHDO_SPELL_CONFIG["smartCastModi"];
	end

	tRezConditions = tRezConditions .. "] ";
	tRezText = "";

	if "DRUID" == VUHDO_PLAYER_CLASS and anActionToSkip ~= VUHDO_SPELL_ID.REBIRTH then
		tRezText = tRezText .. "/cast " .. tRezConditions .. VUHDO_SPELL_ID.REBIRTH .. "\n";
	elseif "PALADIN" == VUHDO_PLAYER_CLASS and anActionToSkip ~= VUHDO_SPELL_ID.INTERCESSION then
		tRezText = tRezText .. "/cast " .. tRezConditions .. VUHDO_SPELL_ID.INTERCESSION .. "\n";
	elseif "DEATHKNIGHT" == VUHDO_PLAYER_CLASS and anActionToSkip ~= VUHDO_SPELL_ID.RAISE_ALLY then
		tRezText = tRezText .. "/cast " .. tRezConditions .. VUHDO_SPELL_ID.RAISE_ALLY .. "\n";
	elseif "WARLOCK" == VUHDO_PLAYER_CLASS and anActionToSkip ~= VUHDO_SPELL_ID.SOULSTONE then
		tRezText = tRezText .. "/cast " .. tRezConditions .. VUHDO_SPELL_ID.SOULSTONE .. "\n";
	end

	for _, tItemID in ipairs(VUHDO_BATTLE_REZ_ITEM_IDS) do
		tItemName = VUHDO_getItemNameSafe(tItemID);

		if tItemName then
			tRezText = tRezText .. "/use " .. tRezConditions .. tItemName .. "\n";
		end
	end

	return tRezText;

end



--
local tText;
local tModiSpell;
local tSpellPost;
local tVehicleCond;
local tSlashCommand;
local function VUHDO_generateRaidMacroTemplate(anAction, anIsKeyboard, aTarget, aPet)

	tText = VUHDO_getMacroPreambleText(anAction);

	if (VUHDO_SPELLS[anAction] or sEmpty)["nohelp"] or VUHDO_PROHIBIT_HELP[anAction] then
		tModiSpell = "";
	else
		tModiSpell = "help,nodead,";
	end

	tSpellPost = VUHDO_getAutoBattleRezText(anIsKeyboard);

	if VUHDO_isItemIdAction(anAction) or anAction == "13" or anAction == "14" then
		tSlashCommand = "/use ";
	else
		tSlashCommand = "/cast ";
	end

	if anIsKeyboard then
		tText = tText .. tSlashCommand .. "[" .. tModiSpell .. "@mouseover] " .. anAction .. "\n";
		tText = tText .. tSpellPost;
	else
		if aPet and VUHDO_SPELL_ID.REBIRTH ~= anAction and VUHDO_SPELL_ID.INTERCESSION ~= anAction then
			tVehicleCond = "[nodead,help,@vdpet]";
		else
			tVehicleCond = "";
		end
		-- Blizzard has broken the way vehicles work for the Antoran High Command encounter
		-- For now just disable vehicle support (note: this breaks encounters like Malygos)
		--tText = tText .. tSlashCommand .. "[" .. tModiSpell .. "nounithasvehicleui,@vuhdo]" .. tVehicleCond .. " " .. anAction .. "\n";
		tText = tText .. tSlashCommand .. "[" .. tModiSpell .. "@vuhdo]" .. tVehicleCond .. " " .. anAction .. "\n";
		tText = tText .. tSpellPost;
		if aPet then
			tText = tText .. "/tar [unithasvehicleui,@vdpet]\n";
		end

		if VUHDO_SPELL_CONFIG["IS_AUTO_TARGET"] then
			tText = tText .. "/tar [@vuhdo]\n";
		else
			tText = tText .. "/tar [harm,@vuhdo]\n";
		end
	end
	return tText;
end



--
local tUsesUnit;
local tUsesName;
local tUsesPet;
local tUsesTarget;
function VUHDO_analyzeMacroPlaceholders(aMacroText)

	if not aMacroText or aMacroText == "" then
		return false, false, false, false;
	end

	tUsesUnit = strfind(aMacroText, "[Vv][Uu][Hh][Dd][Oo]") ~= nil;
	tUsesName = strfind(aMacroText, "[Vv][Dd][Nn][Aa][Mm][Ee]") ~= nil;
	tUsesPet = strfind(aMacroText, "[Vv][Dd][Pp][Ee][Tt]") ~= nil;
	tUsesTarget = strfind(aMacroText, "[Vv][Dd][Tt][Aa][Rr][Gg][Ee][Tt]") ~= nil;

	return tUsesUnit, tUsesName, tUsesPet, tUsesTarget;

end



--
local tTemplate;
function VUHDO_buildSecureMacroTemplate(anAction, anIsKeyboard)

	tTemplate = VUHDO_generateRaidMacroTemplate(anAction, anIsKeyboard, nil, nil);

	tTemplate = gsub(tTemplate, "[Vv][Uu][Hh][Dd][Oo]", "SECURE_UNIT");
	tTemplate = gsub(tTemplate, "[Vv][Dd][Nn][Aa][Mm][Ee]", "SECURE_NAME");
	tTemplate = gsub(tTemplate, "[Vv][Dd][Pp][Ee][Tt]", "SECURE_PET");
	tTemplate = gsub(tTemplate, "[Vv][Dd][Tt][Aa][Rr][Gg][Ee][Tt]", "SECURE_TARGET");

	return tTemplate;

end



--
local tTemplate;
function VUHDO_buildTargetSecureMacroTemplate(anUsesPet)

	if anUsesPet then
		tTemplate = "/tar [@SECURE_UNIT,help][@SECURE_PET,help][@SECURE_UNIT]";
	else
		tTemplate = "/tar [@SECURE_UNIT]";
	end

	return tTemplate;

end



--
local tTemplate;
function VUHDO_buildFocusSecureMacroTemplate(anUsesPet)

	if anUsesPet then
		tTemplate = "/focus [@SECURE_UNIT,help][@SECURE_PET,help][@SECURE_UNIT]";
	else
		tTemplate = "/focus [@SECURE_UNIT]";
	end

	return tTemplate;

end



--
local tTemplate;
function VUHDO_buildAssistSecureMacroTemplate(anUsesPet)

	if anUsesPet then
		tTemplate = "/assist [@SECURE_UNIT,help][@SECURE_PET,help][@SECURE_UNIT]";
	else
		tTemplate = "/assist [@SECURE_UNIT]";
	end

	return tTemplate;

end



--
function VUHDO_buildPingSecureMacroTemplate()

	return "/ping [@SECURE_UNIT,harm] Attack;[@SECURE_UNIT,help] Assist;[@SECURE_UNIT,exists] Ping";

end



--
function VUHDO_buildExtraActionButtonSecureMacroTemplate()

	return "/tar [@SECURE_UNIT]\n/click ExtraActionButton1 LeftButton\n/targetlasttarget";

end



--
local tTemplate;
function VUHDO_buildRezSecureMacroTemplate(anAction)

	tTemplate = VUHDO_getAutoBattleRezText(false, anAction, "SECURE_UNIT");
	tTemplate = tTemplate .. "/tar [@SECURE_UNIT]\n/cast " .. anAction .. "\n";

	if not VUHDO_SPELL_CONFIG["IS_AUTO_TARGET"] then
		tTemplate = tTemplate .. "/targetlasttarget\n";
	end

	return tTemplate;

end



--
local tTemplate;
function VUHDO_buildPurgeSecureMacroTemplate(anAction)

	tTemplate = VUHDO_getAutoBattleRezText(false, anAction, "SECURE_UNIT");
	tTemplate = tTemplate .. format("/cast [@SECURE_UNIT] %s\n", anAction);

	if VUHDO_SPELL_CONFIG["IS_AUTO_TARGET"] then
		tTemplate = tTemplate .. "/tar [@SECURE_UNIT]\n";
	end

	return tTemplate;

end



--
local tTemplate;
function VUHDO_buildCustomMacroSecureTemplate(aMacroText)

	if not aMacroText or aMacroText == "" then
		return "";
	end

	tTemplate = gsub(aMacroText, "[Vv][Uu][Hh][Dd][Oo]", "SECURE_UNIT");
	tTemplate = gsub(tTemplate, "[Vv][Dd][Nn][Aa][Mm][Ee]", "SECURE_NAME");
	tTemplate = gsub(tTemplate, "[Vv][Dd][Pp][Ee][Tt]", "SECURE_PET");
	tTemplate = gsub(tTemplate, "[Vv][Dd][Tt][Aa][Rr][Gg][Ee][Tt]", "SECURE_TARGET");

	return tTemplate;

end



--
local function VUHDO_warnIfKeyboardMacroTooLong(anAction, aMacroText)

	if #aMacroText > 256 then
		VUHDO_Msg(VUHDO_I18N_MACRO_KEY_ERR_1 .. anAction .. " (" .. #aMacroText .. VUHDO_I18N_MACRO_KEY_ERR_2, 1, 0.3, 0.3);
	end

	return;

end



--
local tIndex;
local tPet;
local tText;
function VUHDO_buildMacroText(anAction, anIsKeyboard, aTarget)
	tPet = VUHDO_getMacroPetUnit(aTarget);

	if anIsKeyboard then
		tIndex = anAction .. (tPet and (anAction .. "X") or (anAction .. "K"));
	else
		tIndex = anAction .. (tPet and (anAction .. "P") or anAction);
	end

	if not VUHDO_RAID_MACRO_CACHE[tIndex] then
		VUHDO_RAID_MACRO_CACHE[tIndex] = VUHDO_generateRaidMacroTemplate(anAction, anIsKeyboard, aTarget, tPet);
	end

	tText = VUHDO_replaceMacroTemplates(VUHDO_RAID_MACRO_CACHE[tIndex], aTarget);
	--VUHDO_DEBUG[tIndex] = tText;
	if anIsKeyboard then
		VUHDO_warnIfKeyboardMacroTooLong(anAction, tText);
	end

	return tText;
end



--
local tMacroId;
local tMacroText;
local tMacroBody;
local function VUHDO_buildKeyboardMacroText(anAction)

	if VUHDO_isItemIdAction(anAction) or VUHDO_isSpellKnown(anAction) or VUHDO_IN_COMBAT_RELOG or anAction == "13" or anAction == "14" then
		return VUHDO_buildMacroText(anAction, true, nil);
	end

	tMacroId = GetMacroIndexByName(anAction);

	if tMacroId ~= 0 then
		_, _, tMacroText = GetMacroInfo(tMacroId);

		tMacroBody = VUHDO_getMacroPreambleText(anAction) .. VUHDO_replaceMacroTemplates(tMacroText, "mouseover");
	else
		tMacroBody = VUHDO_getMacroPreambleText(anAction) .. format("/use [@mouseover] %s\n", anAction);
	end

	VUHDO_warnIfKeyboardMacroTooLong(anAction, tMacroBody);

	return tMacroBody;

end



--
local tPurgeText;
function VUHDO_buildPurgeMacroText(anAction, aTarget)

	tPurgeText = VUHDO_getAutoBattleRezText(false, anAction, aTarget);
	tPurgeText = tPurgeText .. format("/cast [@%s] %s\n", aTarget, anAction);

	if VUHDO_SPELL_CONFIG["IS_AUTO_TARGET"] then
		tPurgeText = format("%s/tar [@%s]\n", tPurgeText, aTarget);
	end

	return tPurgeText;

end



-- Catch players who have released spirit
local tRezMacroText;
function VUHDO_buildRezMacroText(anAction, aTarget)

	tRezMacroText = VUHDO_getAutoBattleRezText(false, anAction, aTarget);
	tRezMacroText = tRezMacroText .. format("/tar [@%s]\n", aTarget);
	tRezMacroText = format("%s/cast %s\n", tRezMacroText, anAction);

	if not VUHDO_SPELL_CONFIG["IS_AUTO_TARGET"] then
		tRezMacroText = format("%s/targetlasttarget\n", tRezMacroText);
	end

	return tRezMacroText;

end



--
local tName;
local tIndex;
local tNumLocal;
local function VUHDO_createOrUpdateMacro(aMacroNum, aMacroText, aSpell)
	tName = "VuhDoAuto" .. aMacroNum;
	tIndex = GetMacroIndexByName(tName);
	if tIndex == 0 then
		_, tNumLocal = GetNumMacros();
		if tNumLocal >= 18 then
			VUHDO_Msg(VUHDO_I18N_MACRO_NUM_ERR .. aSpell, 1, 0.4, 0.4);
			return nil;
		end
		return CreateMacro(tName, "Spell_Holy_GreaterHeal", aMacroText, true, nil);
	else
		return EditMacro(tIndex, tName, "Spell_Holy_GreaterHeal", aMacroText, true, nil)
	end
end



do
	--
	local tBindingName;
	local tMacroId;
	local tAction;
	local tMacroBody;
	local tKey1;
	local tKey2;
	function VUHDO_initKeyboardMacros()

		VUHDO_IS_SFX_ENABLED = tonumber(GetCVar("Sound_EnableSFX")) == 1;
		VUHDO_IS_SOUND_ERRORSPEECH_ENABLED = tonumber(GetCVar("Sound_EnableErrorSpeech")) == 1;

		if not VUHDO_SPELLS_KEYBOARD then
			return;
		end

		ClearOverrideBindings(VuhDo);

		for tCnt = 1, 16 do
			tAction = VUHDO_SPELLS_KEYBOARD[format("SPELL%d", tCnt)];
			tBindingName = format("%s %d", VUHDO_I18N_MOUSE_OVER_BINDING, tCnt);

			if VUHDO_strempty(tAction) then
				tBindingName = format("%s\n|cff505050%s|r", tBindingName, VUHDO_I18N_UNASSIGNED);
			else
				tBindingName = format("%s\n(|cff%s00%s|r)", tBindingName, VUHDO_isActionValid(tAction) and "00ff" or "ff00", tAction);
			end

			_G[format("BINDING_NAME_%s%d", sKeyBindingPrefix, tCnt)] = tBindingName;

			tKey1, tKey2 = GetBindingKey(sKeyBindingPrefix .. tCnt);

			if not VUHDO_strempty(tAction) and (tKey1 or tKey2) then
				tMacroBody = VUHDO_buildKeyboardMacroText(tAction);

				tMacroId = VUHDO_createOrUpdateMacro(tCnt, tMacroBody, tAction);

				if tMacroId then
					if tKey1 then
						SetOverrideBindingMacro(VuhDo, true, tKey1, tMacroId);
					end

					if tKey2 then
						SetOverrideBindingMacro(VuhDo, true, tKey2, tMacroId);
					end
				end
			else
				DeleteMacro(format("VuhDoAuto%d", tCnt));
			end
		end

		tKey1, tKey2 = GetBindingKey(sKeyBindingPrefix .. "SMART_BUFF");

		if tKey1 then
			SetOverrideBindingClick(VuhDo, true, tKey1, "VuhDoSmartCastGlassButton", "LeftButton");
		end

		if tKey2 then
			SetOverrideBindingClick(VuhDo, true, tKey2, "VuhDoSmartCastGlassButton", "LeftButton");
		end

		return;

	end
end