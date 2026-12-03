local Formatter = {
	config = {},
}

local function ColorText(settings, text)
	return string.format(
		"|cFF%02x%02x%02x%s|r",
		settings.colorR * 255,
		settings.colorG * 255,
		settings.colorB * 255,
		text
	)
end

function Formatter:Configure(config)
	self.config = config
end

function Formatter:GetProfile()
	return self.config.getProfile()
end

function Formatter:FormatDisplayAmount(amount, profile)
	profile = profile or self:GetProfile()
	if profile.shortenNumbers then
		return self.config.shortenNumber(
			amount,
			profile.shortenNumberPrecision
		)
	end

	return self.config.formatLargeNumber(amount)
end

function Formatter:FormatRestrictedAmount(amount, profile)
	profile = profile or self:GetProfile()
	local formatter = profile.shortenNumbers and AbbreviateNumbers
		or BreakUpLargeNumbers
	if type(formatter) == "function" then
		local ok, isString, formatted = pcall(function()
			local result = formatter(amount)
			return type(result) == "string", result
		end)
		if ok and isString then
			return formatted
		end
	end
	return amount
end

Formatter.restrictedAmountToken = "\001"

function Formatter:ColorDamageAmount(amount, damageType, amountColor)
	local profile = self:GetProfile()
	if profile.damageSchoolColorsDisabled == true then return amount end
	if amountColor then return ColorText(amountColor, amount) end

	local entries = self.config.damageColorEntries
	local entry = damageType and entries and entries[damageType]
	local settings = entry and profile[entry]
	if settings then
		return ColorText(settings, amount)
	end
	return amount
end

function Formatter:MarkRestrictedAmount(message)
	message = string.gsub(message, "%%a", self.restrictedAmountToken, 1)
	return (string.gsub(message, "%%a", ""))
end

function Formatter:BuildRestrictedTemplate(message, suffix, damageType, amountMarked,
	amountColor)
	if not amountMarked then message = self:MarkRestrictedAmount(message) end
	if suffix then
		message = message .. suffix
	end
	message = string.gsub(message, "%%", "%%%%")
	local placeholder = self:ColorDamageAmount("%s", damageType, amountColor)
	return (string.gsub(message, self.restrictedAmountToken, function()
		return placeholder
	end))
end

function Formatter:AbbreviateSkillName(skillName)
	if string.find(skillName, "[%s%-]") then
		return string.gsub(skillName, "(%a)[%l%p]*[%s%-]*", "%1")
	end

	return skillName
end

-- A partial effect's trailer (" <45 blocked>") in its profile settings' text
-- and color. Without an amount, the text drops its number (" <blocked>").
-- Returns "" when the partial effect is disabled.
function Formatter:FormatPartialTrailer(settings, amount, profile)
	profile = profile or self:GetProfile()
	if not settings or settings.disabled or not settings.trailer then
		return ""
	end
	local trailer
	if amount then
		trailer = string.gsub(settings.trailer, "%%a",
			self:FormatDisplayAmount(amount, profile))
	else
		trailer = string.gsub(settings.trailer, "%%a%s*", "")
		trailer = string.gsub(trailer, "%s+([>%)%]])", "%1")
	end
	if not profile.partialColoringDisabled then
		trailer = ColorText(settings, trailer)
	end
	return trailer
end

-- A combat engine record's blocked trailer, in the Block partial effect's
-- settings: nil when the hit was not partly blocked or Block is off.
function Formatter:FormatBlockedTrailer(record, profile)
	if not record.blocked then return nil end
	profile = profile or self:GetProfile()
	local trailer = self:FormatPartialTrailer(profile.block,
		record.blockedAmount, profile)
	return trailer ~= "" and trailer or nil
end

local function FormatPartialAmount(self, event, profile)
	local amount = event.amount
	local partialAmount = ""
	local partialValue
	local settings

	if event.overhealAmount and event.overhealAmount > 0
		and not profile.overheal.disabled then
		partialValue = event.overhealAmount
		settings = profile.overheal
	elseif event.overkillAmount and event.overkillAmount > 0
		and not profile.overkill.disabled then
		partialValue = event.overkillAmount
		settings = profile.overkill
	end

	if partialValue then
		amount = amount - partialValue
		partialAmount = self:FormatPartialTrailer(settings, partialValue, profile)
	end

	return amount, partialAmount
end

local function FormatName(self, message, event, profile)
	local name = event.name
	if name and string.find(message, "%n", 1, true) then
		if event.hideNames then
			return string.gsub(message, "%s?%-?%s?%%n", ""), true
		end

		if string.find(name, "-", 1, true) then
			name = string.gsub(name, "(.-)%-.*", "%1")
		end

		local classSettings = event.class and profile[event.class]
		if classSettings and not profile.classColoringDisabled
			and not classSettings.disabled then
			name = ColorText(classSettings, name)
		end

		return string.gsub(message, "%%n", name), false
	end

	return string.gsub(message, "%%n", ""), true
end

local function FormatSkill(self, message, event, profile)
	local effectName = event.effectName
	if not effectName then
		return message
	end

	local hasSkill = string.find(message, "%s", 1, true)
	local hideSkill = hasSkill and event.hideSkills
	if hideSkill then
		message = string.gsub(message, "%s?%-?%s?%%sl?%s?%-?%s?", "")
	end
	if not hasSkill or hideSkill then
		return string.gsub(message, "%%e", function() return effectName end), hideSkill
	end

	local isChanged
	local substitution = profile.abilitySubstitutions[effectName]
	if substitution then
		effectName = substitution
		isChanged = true
	end
	local shortName = effectName
	if self.config.isEnglish and not isChanged and profile.abbreviateAbilities then
		shortName = self:AbbreviateSkillName(effectName)
	end

	return string.gsub(message, "%%([es])(l?)", function(token, long)
		if token == "e" then return event.effectName .. long end
		if long == "l" then return effectName end
		return shortName
	end), false
end

function Formatter:FormatEvent(event)
	local profile = self:GetProfile()
	local message = event.message
	local checkParens

	if event.amount and string.find(message, "%a", 1, true) then
		local amount, partialAmount = FormatPartialAmount(self, event, profile)
		local formattedAmount = self:FormatDisplayAmount(amount, profile)
		if not event.ignoreDamageColoring and not event.forceEventColoring then
			formattedAmount = self:ColorDamageAmount(
				formattedAmount, event.damageType, event.amountColor
			)
		end
		message = string.gsub(message, "%%a", formattedAmount .. partialAmount)
	end

	if event.powerType and string.find(message, "%p", 1, true) then
		local token = self.config.powerTokens[event.powerType] or "UNKNOWN"
		message = string.gsub(message, "%%p", _G[token] or self.config.unknown)
	end

	local nameChanged
	message, nameChanged = FormatName(self, message, event, profile)
	checkParens = checkParens or nameChanged

	if event.damageType and string.find(message, "%t", 1, true) then
		local damageType = self.config.damageTypes[event.damageType]
			or self.config.unknownSchool
		message = string.gsub(message, "%%t", damageType)
	end

	local skillChanged
	message, skillChanged = FormatSkill(self, message, event, profile)
	checkParens = checkParens or skillChanged

	if checkParens then
		message = string.gsub(message, "%(%)", "")
		message = string.gsub(message, "%[%]", "")
		message = string.gsub(message, "%{%}", "")
		message = string.gsub(message, "%<%>", "")
	end

	if event.partialEffects then
		message = message .. event.partialEffects
	end
	if event.mergeTrailer then
		message = message .. event.mergeTrailer
	end

	return message
end

function Formatter:FormatLegacyEvent(
	message,
	amount,
	damageType,
	overhealAmount,
	overkillAmount,
	powerType,
	name,
	class,
	effectName,
	partialEffects,
	mergeTrailer,
	ignoreDamageColoring,
	hideSkills,
	hideNames,
	forceEventColoring
)
	return self:FormatEvent({
		message = message,
		amount = amount,
		damageType = damageType,
		overhealAmount = overhealAmount,
		overkillAmount = overkillAmount,
		powerType = powerType,
		name = name,
		class = class,
		effectName = effectName,
		partialEffects = partialEffects,
		mergeTrailer = mergeTrailer,
		ignoreDamageColoring = ignoreDamageColoring,
		hideSkills = hideSkills,
		hideNames = hideNames,
		forceEventColoring = forceEventColoring,
	})
end

MikSBT.Services = MikSBT.Services or {}
MikSBT.Services.Formatter = Formatter

return Formatter
