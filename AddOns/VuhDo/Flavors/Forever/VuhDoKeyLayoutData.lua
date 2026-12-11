local _;



VUHDO_FACTION_SPELL_PAIRS = { };



VUHDO_DEFAULT_KEY_LAYOUTS = {
	[105] = {
		["id"] = "RESTORATION_DRUID",
		["class"] = "DRUID",
		["i18n"] = "VUHDO_I18N_SPEC_RESTORATION",
		["version"] = 1,
		["anchorsVersion"] = 1,
		["MOUSE"] = {
			["1"] = { "", "1", VUHDO_SPELL_ID.REJUVENATION },
			["2"] = { "", "2", VUHDO_SPELL_ID.REGROWTH },
			["3"] = { "", "3", VUHDO_getSpellInfoSafe(17116) }, -- Nature's Swiftness
			["4"] = { "", "4", VUHDO_SPELL_ID.SWIFTMEND },
			["5"] = { "", "5", VUHDO_SPELL_ID.WILD_GROWTH },

			["alt2"] = { "alt-", "2", VUHDO_SPELL_ID.ABOLISH_POISON },
			["alt3"] = { "alt-", "3", VUHDO_SPELL_ID.HEALING_TOUCH },
			["alt4"] = { "alt-", "4", VUHDO_SPELL_ID.REMOVE_CURSE },

			["ctrl1"] = { "ctrl-", "1", VUHDO_SPELL_ID.REBIRTH },
			["ctrl2"] = { "ctrl-", "2", VUHDO_SPELL_ID.BUFF_MARK_OF_THE_WILD },

			["shift2"] = { "shift-", "2", VUHDO_getSpellInfoSafe(408124) }, -- Lifebloom
			["shift3"] = { "shift-", "3", VUHDO_SPELL_ID.INNERVATE },
			["shift4"] = { "shift-", "4", "13" },
			["shift5"] = { "shift-", "5", "14" },

			["ctrlshift1"] = { "ctrl-shift-", "1", "target" },
			["ctrlshift2"] = { "ctrl-shift-", "2", "menu" },
			["ctrlshift3"] = { "ctrl-shift-", "3", "dropdown" },
		},
		["HOSTILE_MOUSE"] = {
			["1"] = { "", "1", VUHDO_SPELL_ID.MOONFIRE },
			["2"] = { "", "2", VUHDO_getSpellInfoSafe(414684) }, -- Sunfire
			["4"] = { "", "4", VUHDO_SPELL_ID.WRATH },
			["5"] = { "", "5", VUHDO_getSpellInfoSafe(417157) }, -- Starsurge

			["alt2"] = { "alt-", "2", VUHDO_getSpellInfoSafe(2908) }, -- Soothe Animal

			["shift4"] = { "shift-", "4", "13" },
			["shift5"] = { "shift-", "5", "14" },
		},
		["KEYS"] = {
			["WHEEL"] = {
				["1"] = { "", "-w1", VUHDO_getSpellInfoSafe(783) }, -- Travel Form
				["2"] = { "", "-w2", VUHDO_getSpellInfoSafe(1850) }, -- Dash
			},
			["HOSTILE_WHEEL"] = { },
		},
		["FIRE"] = {
			["I1"] = false,
			["I1U"] = "@target,harm",
			["I1N"] = "",
			["I2"] = false,
			["I2U"] = "@vdtargettarget,harm",
			["I2N"] = "",
			["T1"] = false,
			["T2"] = false,
			["T3"] = false,
		},
		["ANCHORS"] = {
			["set"] = {
				["1"] = { ["groupId"] = "RESTORATION_DRUID_HOTS", ["fixedSlots"] = true },
				["2"] = { ["groupId"] = "RELEVANT_DEBUFFS" },
				["3"] = { ["groupId"] = "BIG_DEFENSIVES" },
			},
			["add"] = { },
		},
	},
	["DRUID"] = {
		["id"] = "DRUID_STARTER",
		["class"] = "DRUID",
		["version"] = 1,
		["anchorsVersion"] = 1,
		["MOUSE"] = {
			["1"] = { "", "1", VUHDO_SPELL_ID.REJUVENATION },
			["2"] = { "", "2", VUHDO_SPELL_ID.REGROWTH },

			["alt2"] = { "alt-", "2", VUHDO_SPELL_ID.ABOLISH_POISON },
			["alt3"] = { "alt-", "3", VUHDO_SPELL_ID.HEALING_TOUCH },
			["alt4"] = { "alt-", "4", VUHDO_SPELL_ID.REMOVE_CURSE },

			["ctrl1"] = { "ctrl-", "1", VUHDO_SPELL_ID.REBIRTH },
			["ctrl2"] = { "ctrl-", "2", VUHDO_SPELL_ID.BUFF_MARK_OF_THE_WILD },

			["shift2"] = { "shift-", "2", VUHDO_SPELL_ID.BUFF_THORNS },
			["shift3"] = { "shift-", "3", VUHDO_SPELL_ID.INNERVATE },
			["shift4"] = { "shift-", "4", "13" },
			["shift5"] = { "shift-", "5", "14" },

			["ctrlshift1"] = { "ctrl-shift-", "1", "target" },
			["ctrlshift2"] = { "ctrl-shift-", "2", "menu" },
			["ctrlshift3"] = { "ctrl-shift-", "3", "dropdown" },
		},
		["HOSTILE_MOUSE"] = {
			["1"] = { "", "1", VUHDO_SPELL_ID.MOONFIRE },
			["2"] = { "", "2", VUHDO_getSpellInfoSafe(414684) }, -- Sunfire
			["4"] = { "", "4", VUHDO_SPELL_ID.WRATH },
			["5"] = { "", "5", VUHDO_getSpellInfoSafe(339) }, -- Entangling Roots

			["alt2"] = { "alt-", "2", VUHDO_getSpellInfoSafe(2908) }, -- Soothe Animal

			["shift4"] = { "shift-", "4", "13" },
			["shift5"] = { "shift-", "5", "14" },
		},
		["KEYS"] = {
			["WHEEL"] = {
				["1"] = { "", "-w1", VUHDO_getSpellInfoSafe(783) }, -- Travel Form
				["2"] = { "", "-w2", VUHDO_getSpellInfoSafe(1850) }, -- Dash
			},
			["HOSTILE_WHEEL"] = { },
		},
		["FIRE"] = {
			["I1"] = false,
			["I1U"] = "@target,harm",
			["I1N"] = "",
			["I2"] = false,
			["I2U"] = "@vdtargettarget,harm",
			["I2N"] = "",
			["T1"] = false,
			["T2"] = false,
			["T3"] = false,
		},
		["ANCHORS"] = {
			["set"] = {
				["1"] = { ["groupId"] = "MY_HOTS", ["fixedSlots"] = false },
				["2"] = { ["groupId"] = "RELEVANT_DEBUFFS" },
				["3"] = { ["groupId"] = "BIG_DEFENSIVES" },
			},
			["add"] = { },
		},
	},
	[65] = {
		["id"] = "HOLY_PALADIN",
		["class"] = "PALADIN",
		["i18n"] = "VUHDO_I18N_SPEC_HOLY",
		["version"] = 1,
		["anchorsVersion"] = 1,
		["MOUSE"] = {
			["1"] = { "", "1", VUHDO_SPELL_ID.HOLY_SHOCK },
			["2"] = { "", "2", VUHDO_SPELL_ID.FLASH_OF_LIGHT },
			["3"] = { "", "3", VUHDO_SPELL_ID.BLESSING_OF_PROTECTION },
			["4"] = { "", "4", VUHDO_SPELL_ID.HOLY_LIGHT },
			["5"] = { "", "5", VUHDO_SPELL_ID.LAY_ON_HANDS },

			["alt2"] = { "alt-", "2", VUHDO_SPELL_ID.PALA_CLEANSE },

			["ctrl1"] = { "ctrl-", "1", VUHDO_SPELL_ID.REDEMPTION },
			["ctrl2"] = { "ctrl-", "2", VUHDO_SPELL_ID.BUFF_BLESSING_OF_KINGS },

			["shift2"] = { "shift-", "2", VUHDO_SPELL_ID.BUFF_BLESSING_OF_MIGHT },
			["shift4"] = { "shift-", "4", "13" },
			["shift5"] = { "shift-", "5", "14" },

			["ctrlshift1"] = { "ctrl-shift-", "1", "target" },
			["ctrlshift2"] = { "ctrl-shift-", "2", "menu" },
			["ctrlshift3"] = { "ctrl-shift-", "3", "dropdown" },
		},
		["HOSTILE_MOUSE"] = {
			["1"] = { "", "1", VUHDO_getSpellInfoSafe(20271) }, -- Judgement
			["2"] = { "", "2", VUHDO_SPELL_ID.HAMMER_OF_JUSTICE },

			["shift4"] = { "shift-", "4", "13" },
			["shift5"] = { "shift-", "5", "14" },
		},
		["KEYS"] = {
			["WHEEL"] = {
			},
			["HOSTILE_WHEEL"] = { },
		},
		["FIRE"] = {
			["I1"] = false,
			["I1U"] = "@target,harm",
			["I1N"] = "",
			["I2"] = false,
			["I2U"] = "@vdtargettarget,harm",
			["I2N"] = "",
			["T1"] = false,
			["T2"] = false,
			["T3"] = false,
		},
		["ANCHORS"] = {
			["set"] = {
				["1"] = { ["groupId"] = "HOLY_PALADIN_HOTS", ["fixedSlots"] = true },
				["2"] = { ["groupId"] = "RELEVANT_DEBUFFS" },
				["3"] = { ["groupId"] = "BIG_DEFENSIVES" },
			},
			["add"] = { },
		},
	},
	["PALADIN"] = {
		["id"] = "PALADIN_STARTER",
		["class"] = "PALADIN",
		["version"] = 1,
		["anchorsVersion"] = 1,
		["MOUSE"] = {
			["1"] = { "", "1", VUHDO_SPELL_ID.FLASH_OF_LIGHT },
			["2"] = { "", "2", VUHDO_SPELL_ID.HOLY_LIGHT },
			["3"] = { "", "3", VUHDO_SPELL_ID.BLESSING_OF_PROTECTION },
			["4"] = { "", "4", VUHDO_SPELL_ID.LAY_ON_HANDS },

			["alt2"] = { "alt-", "2", VUHDO_SPELL_ID.PURIFY },

			["ctrl1"] = { "ctrl-", "1", VUHDO_SPELL_ID.REDEMPTION },
			["ctrl2"] = { "ctrl-", "2", VUHDO_SPELL_ID.BUFF_BLESSING_OF_KINGS },

			["shift2"] = { "shift-", "2", VUHDO_SPELL_ID.BUFF_BLESSING_OF_MIGHT },
			["shift4"] = { "shift-", "4", "13" },
			["shift5"] = { "shift-", "5", "14" },

			["ctrlshift1"] = { "ctrl-shift-", "1", "target" },
			["ctrlshift2"] = { "ctrl-shift-", "2", "menu" },
			["ctrlshift3"] = { "ctrl-shift-", "3", "dropdown" },
		},
		["HOSTILE_MOUSE"] = {
			["1"] = { "", "1", VUHDO_getSpellInfoSafe(20271) }, -- Judgement
			["2"] = { "", "2", VUHDO_SPELL_ID.HAMMER_OF_JUSTICE },

			["shift4"] = { "shift-", "4", "13" },
			["shift5"] = { "shift-", "5", "14" },
		},
		["KEYS"] = {
			["WHEEL"] = {
			},
			["HOSTILE_WHEEL"] = { },
		},
		["FIRE"] = {
			["I1"] = false,
			["I1U"] = "@target,harm",
			["I1N"] = "",
			["I2"] = false,
			["I2U"] = "@vdtargettarget,harm",
			["I2N"] = "",
			["T1"] = false,
			["T2"] = false,
			["T3"] = false,
		},
		["ANCHORS"] = {
			["set"] = {
				["1"] = { ["groupId"] = "MY_HOTS", ["fixedSlots"] = false },
				["2"] = { ["groupId"] = "RELEVANT_DEBUFFS" },
				["3"] = { ["groupId"] = "BIG_DEFENSIVES" },
			},
			["add"] = { },
		},
	},
	[256] = {
		["id"] = "DISCIPLINE_PRIEST",
		["class"] = "PRIEST",
		["i18n"] = "VUHDO_I18N_SPEC_DISCIPLINE",
		["version"] = 1,
		["anchorsVersion"] = 1,
		["MOUSE"] = {
			["1"] = { "", "1", VUHDO_SPELL_ID.POWERWORD_SHIELD },
			["2"] = { "", "2", VUHDO_SPELL_ID.FLASH_HEAL },
			["3"] = { "", "3", VUHDO_getSpellInfoSafe(402004) }, -- Pain Suppression
			["4"] = { "", "4", VUHDO_SPELL_ID.GREATER_HEAL },
			["5"] = { "", "5", VUHDO_SPELL_ID.PRAYER_OF_HEALING },

			["alt2"] = { "alt-", "2", VUHDO_SPELL_ID.DISPEL_MAGIC },
			["alt4"] = { "alt-", "4", VUHDO_SPELL_ID.BUFF_POWER_INFUSION },

			["ctrl1"] = { "ctrl-", "1", VUHDO_SPELL_ID.RESURRECTION },
			["ctrl2"] = { "ctrl-", "2", VUHDO_SPELL_ID.BUFF_POWER_WORD_FORTITUDE },

			["shift2"] = { "shift-", "2", VUHDO_SPELL_ID.RENEW },
			["shift4"] = { "shift-", "4", "13" },
			["shift5"] = { "shift-", "5", "14" },

			["ctrlshift1"] = { "ctrl-shift-", "1", "target" },
			["ctrlshift2"] = { "ctrl-shift-", "2", "menu" },
			["ctrlshift3"] = { "ctrl-shift-", "3", "dropdown" },
		},
		["HOSTILE_MOUSE"] = {
			["1"] = { "", "1", VUHDO_SPELL_ID.SHADOW_WORD_PAIN },
			["2"] = { "", "2", VUHDO_SPELL_ID.SMITE },
			["4"] = { "", "4", VUHDO_SPELL_ID.MIND_BLAST },

			["shift4"] = { "shift-", "4", "13" },
			["shift5"] = { "shift-", "5", "14" },
		},
		["KEYS"] = {
			["WHEEL"] = {
			},
			["HOSTILE_WHEEL"] = { },
		},
		["FIRE"] = {
			["I1"] = false,
			["I1U"] = "@target,harm",
			["I1N"] = "",
			["I2"] = false,
			["I2U"] = "@vdtargettarget,harm",
			["I2N"] = "",
			["T1"] = false,
			["T2"] = false,
			["T3"] = false,
		},
		["ANCHORS"] = {
			["set"] = {
				["1"] = { ["groupId"] = "DISCIPLINE_PRIEST_HOTS", ["fixedSlots"] = true },
				["2"] = { ["groupId"] = "RELEVANT_DEBUFFS" },
				["3"] = { ["groupId"] = "BIG_DEFENSIVES" },
			},
			["add"] = { },
		},
	},
	[257] = {
		["id"] = "HOLY_PRIEST",
		["class"] = "PRIEST",
		["i18n"] = "VUHDO_I18N_SPEC_HOLY",
		["version"] = 1,
		["anchorsVersion"] = 1,
		["MOUSE"] = {
			["1"] = { "", "1", VUHDO_SPELL_ID.RENEW },
			["2"] = { "", "2", VUHDO_SPELL_ID.FLASH_HEAL },
			["4"] = { "", "4", VUHDO_SPELL_ID.GREATER_HEAL },
			["5"] = { "", "5", VUHDO_SPELL_ID.PRAYER_OF_HEALING },

			["alt2"] = { "alt-", "2", VUHDO_SPELL_ID.DISPEL_MAGIC },
			["alt4"] = { "alt-", "4", VUHDO_getSpellInfoSafe(401946) }, -- Circle of Healing
			["alt5"] = { "alt-", "5", VUHDO_SPELL_ID.BUFF_POWER_INFUSION },

			["ctrl1"] = { "ctrl-", "1", VUHDO_SPELL_ID.RESURRECTION },
			["ctrl2"] = { "ctrl-", "2", VUHDO_SPELL_ID.BUFF_POWER_WORD_FORTITUDE },

			["shift2"] = { "shift-", "2", VUHDO_SPELL_ID.POWERWORD_SHIELD },
			["shift4"] = { "shift-", "4", "13" },
			["shift5"] = { "shift-", "5", "14" },

			["ctrlshift1"] = { "ctrl-shift-", "1", "target" },
			["ctrlshift2"] = { "ctrl-shift-", "2", "menu" },
			["ctrlshift3"] = { "ctrl-shift-", "3", "dropdown" },
		},
		["HOSTILE_MOUSE"] = {
			["1"] = { "", "1", VUHDO_SPELL_ID.SHADOW_WORD_PAIN },
			["2"] = { "", "2", VUHDO_SPELL_ID.SMITE },
			["4"] = { "", "4", VUHDO_SPELL_ID.HOLY_FIRE },

			["shift4"] = { "shift-", "4", "13" },
			["shift5"] = { "shift-", "5", "14" },
		},
		["KEYS"] = {
			["WHEEL"] = {
			},
			["HOSTILE_WHEEL"] = { },
		},
		["FIRE"] = {
			["I1"] = false,
			["I1U"] = "@target,harm",
			["I1N"] = "",
			["I2"] = false,
			["I2U"] = "@vdtargettarget,harm",
			["I2N"] = "",
			["T1"] = false,
			["T2"] = false,
			["T3"] = false,
		},
		["ANCHORS"] = {
			["set"] = {
				["1"] = { ["groupId"] = "HOLY_PRIEST_HOTS", ["fixedSlots"] = true },
				["2"] = { ["groupId"] = "RELEVANT_DEBUFFS" },
				["3"] = { ["groupId"] = "BIG_DEFENSIVES" },
			},
			["add"] = { },
		},
	},
	["PRIEST"] = {
		["id"] = "PRIEST_STARTER",
		["class"] = "PRIEST",
		["version"] = 1,
		["anchorsVersion"] = 1,
		["MOUSE"] = {
			["1"] = { "", "1", VUHDO_SPELL_ID.RENEW },
			["2"] = { "", "2", VUHDO_SPELL_ID.FLASH_HEAL },
			["3"] = { "", "3", VUHDO_SPELL_ID.POWERWORD_SHIELD },
			["4"] = { "", "4", VUHDO_SPELL_ID.GREATER_HEAL },
			["5"] = { "", "5", VUHDO_SPELL_ID.PRAYER_OF_HEALING },

			["alt2"] = { "alt-", "2", VUHDO_SPELL_ID.DISPEL_MAGIC },

			["ctrl1"] = { "ctrl-", "1", VUHDO_SPELL_ID.RESURRECTION },
			["ctrl2"] = { "ctrl-", "2", VUHDO_SPELL_ID.BUFF_POWER_WORD_FORTITUDE },

			["shift4"] = { "shift-", "4", "13" },
			["shift5"] = { "shift-", "5", "14" },

			["ctrlshift1"] = { "ctrl-shift-", "1", "target" },
			["ctrlshift2"] = { "ctrl-shift-", "2", "menu" },
			["ctrlshift3"] = { "ctrl-shift-", "3", "dropdown" },
		},
		["HOSTILE_MOUSE"] = {
			["1"] = { "", "1", VUHDO_SPELL_ID.SHADOW_WORD_PAIN },
			["2"] = { "", "2", VUHDO_SPELL_ID.SMITE },
			["4"] = { "", "4", VUHDO_SPELL_ID.MIND_BLAST },

			["shift4"] = { "shift-", "4", "13" },
			["shift5"] = { "shift-", "5", "14" },
		},
		["KEYS"] = {
			["WHEEL"] = {
			},
			["HOSTILE_WHEEL"] = { },
		},
		["FIRE"] = {
			["I1"] = false,
			["I1U"] = "@target,harm",
			["I1N"] = "",
			["I2"] = false,
			["I2U"] = "@vdtargettarget,harm",
			["I2N"] = "",
			["T1"] = false,
			["T2"] = false,
			["T3"] = false,
		},
		["ANCHORS"] = {
			["set"] = {
				["1"] = { ["groupId"] = "MY_HOTS", ["fixedSlots"] = false },
				["2"] = { ["groupId"] = "RELEVANT_DEBUFFS" },
				["3"] = { ["groupId"] = "BIG_DEFENSIVES" },
			},
			["add"] = { },
		},
	},
	[264] = {
		["id"] = "RESTORATION_SHAMAN",
		["class"] = "SHAMAN",
		["i18n"] = "VUHDO_I18N_SPEC_RESTORATION",
		["version"] = 1,
		["anchorsVersion"] = 1,
		["MOUSE"] = {
			["1"] = { "", "1", VUHDO_getSpellInfoSafe(408521) }, -- Riptide
			["2"] = { "", "2", VUHDO_SPELL_ID.HEALING_WAVE },
			["3"] = { "", "3", VUHDO_SPELL_ID.LESSER_HEALING_WAVE },
			["4"] = { "", "4", VUHDO_SPELL_ID.BUFF_HEALING_STREAM_TOTEM },
			["5"] = { "", "5", VUHDO_SPELL_ID.CHAIN_HEAL },

			["alt2"] = { "alt-", "2", VUHDO_SPELL_ID.CURE_POISON_SHAMAN },
			["alt4"] = { "alt-", "4", VUHDO_SPELL_ID.CURE_DISEASE_SHAMAN },

			["ctrl1"] = { "ctrl-", "1", VUHDO_getSpellInfoSafe(546) }, -- Water Walking
			["ctrl2"] = { "ctrl-", "2", VUHDO_SPELL_ID.BUFF_POISON_CLEANSING_TOTEM },

			["shift2"] = { "shift-", "2", VUHDO_SPELL_ID.BUFF_EARTH_SHIELD },
			["shift4"] = { "shift-", "4", "13" },
			["shift5"] = { "shift-", "5", "14" },

			["ctrlshift1"] = { "ctrl-shift-", "1", "target" },
			["ctrlshift2"] = { "ctrl-shift-", "2", "menu" },
			["ctrlshift3"] = { "ctrl-shift-", "3", "dropdown" },
		},
		["HOSTILE_MOUSE"] = {
			["1"] = { "", "1", VUHDO_SPELL_ID.FLAME_SHOCK },
			["2"] = { "", "2", VUHDO_SPELL_ID.EARTH_SHOCK },
			["4"] = { "", "4", VUHDO_SPELL_ID.LIGHTNING_BOLT },

			["alt2"] = { "alt-", "2", VUHDO_SPELL_ID.PURGE },

			["shift4"] = { "shift-", "4", "13" },
			["shift5"] = { "shift-", "5", "14" },
		},
		["KEYS"] = {
			["WHEEL"] = {
				["1"] = { "", "-w1", VUHDO_getSpellInfoSafe(2645) }, -- Ghost Wolf
			},
			["HOSTILE_WHEEL"] = { },
		},
		["FIRE"] = {
			["I1"] = false,
			["I1U"] = "@target,harm",
			["I1N"] = "",
			["I2"] = false,
			["I2U"] = "@vdtargettarget,harm",
			["I2N"] = "",
			["T1"] = false,
			["T2"] = false,
			["T3"] = false,
		},
		["ANCHORS"] = {
			["set"] = {
				["1"] = { ["groupId"] = "RESTORATION_SHAMAN_HOTS", ["fixedSlots"] = true },
				["2"] = { ["groupId"] = "RELEVANT_DEBUFFS" },
				["3"] = { ["groupId"] = "BIG_DEFENSIVES" },
			},
			["add"] = { },
		},
	},
	["SHAMAN"] = {
		["id"] = "SHAMAN_STARTER",
		["class"] = "SHAMAN",
		["version"] = 1,
		["anchorsVersion"] = 1,
		["MOUSE"] = {
			["1"] = { "", "1", VUHDO_SPELL_ID.HEALING_WAVE },
			["2"] = { "", "2", VUHDO_SPELL_ID.LESSER_HEALING_WAVE },

			["alt2"] = { "alt-", "2", VUHDO_SPELL_ID.CURE_POISON_SHAMAN },
			["alt4"] = { "alt-", "4", VUHDO_SPELL_ID.CURE_DISEASE_SHAMAN },

			["ctrl1"] = { "ctrl-", "1", VUHDO_getSpellInfoSafe(546) }, -- Water Walking
			["ctrl2"] = { "ctrl-", "2", VUHDO_SPELL_ID.ANCESTRAL_SPIRIT },

			["shift2"] = { "shift-", "2", VUHDO_SPELL_ID.BUFF_EARTH_SHIELD },
			["shift4"] = { "shift-", "4", "13" },
			["shift5"] = { "shift-", "5", "14" },

			["ctrlshift1"] = { "ctrl-shift-", "1", "target" },
			["ctrlshift2"] = { "ctrl-shift-", "2", "menu" },
			["ctrlshift3"] = { "ctrl-shift-", "3", "dropdown" },
		},
		["HOSTILE_MOUSE"] = {
			["1"] = { "", "1", VUHDO_SPELL_ID.FLAME_SHOCK },
			["2"] = { "", "2", VUHDO_SPELL_ID.EARTH_SHOCK },
			["4"] = { "", "4", VUHDO_SPELL_ID.LIGHTNING_BOLT },

			["alt2"] = { "alt-", "2", VUHDO_SPELL_ID.PURGE },

			["shift4"] = { "shift-", "4", "13" },
			["shift5"] = { "shift-", "5", "14" },
		},
		["KEYS"] = {
			["WHEEL"] = {
				["1"] = { "", "-w1", VUHDO_getSpellInfoSafe(2645) }, -- Ghost Wolf
			},
			["HOSTILE_WHEEL"] = { },
		},
		["FIRE"] = {
			["I1"] = false,
			["I1U"] = "@target,harm",
			["I1N"] = "",
			["I2"] = false,
			["I2U"] = "@vdtargettarget,harm",
			["I2N"] = "",
			["T1"] = false,
			["T2"] = false,
			["T3"] = false,
		},
		["ANCHORS"] = {
			["set"] = {
				["1"] = { ["groupId"] = "MY_HOTS", ["fixedSlots"] = false },
				["2"] = { ["groupId"] = "RELEVANT_DEBUFFS" },
				["3"] = { ["groupId"] = "BIG_DEFENSIVES" },
			},
			["add"] = { },
		},
	},
	["HUNTER"] = {
		["id"] = "HUNTER_STARTER",
		["class"] = "HUNTER",
		["version"] = 1,
		["anchorsVersion"] = 1,
		["MOUSE"] = {
			["1"] = { "", "1", VUHDO_SPELL_ID.MEND_PET },

			["shift4"] = { "shift-", "4", "13" },
			["shift5"] = { "shift-", "5", "14" },

			["ctrlshift1"] = { "ctrl-shift-", "1", "target" },
			["ctrlshift2"] = { "ctrl-shift-", "2", "menu" },
			["ctrlshift3"] = { "ctrl-shift-", "3", "dropdown" },
		},
		["HOSTILE_MOUSE"] = {
			["1"] = { "", "1", VUHDO_SPELL_ID.DEBUFF_HUNTERS_MARK },
			["2"] = { "", "2", VUHDO_SPELL_ID.ARCANE_SHOT },
			["3"] = { "", "3", VUHDO_SPELL_ID.CONCUSSIVE_SHOT },
			["4"] = { "", "4", VUHDO_getSpellInfoSafe(1978) }, -- Serpent Sting

			["alt2"] = { "alt-", "2", VUHDO_getSpellInfoSafe(19801) }, -- Tranquilizing Shot

			["shift4"] = { "shift-", "4", "13" },
			["shift5"] = { "shift-", "5", "14" },
		},
		["KEYS"] = {
			["WHEEL"] = {
			},
			["HOSTILE_WHEEL"] = { },
		},
		["FIRE"] = {
			["I1"] = false,
			["I1U"] = "@target,harm",
			["I1N"] = "",
			["I2"] = false,
			["I2U"] = "@vdtargettarget,harm",
			["I2N"] = "",
			["T1"] = false,
			["T2"] = false,
			["T3"] = false,
		},
		["ANCHORS"] = {
			["set"] = {
				["1"] = { ["groupId"] = "MY_HOTS", ["fixedSlots"] = false },
				["2"] = { ["groupId"] = "RELEVANT_DEBUFFS" },
				["3"] = { ["groupId"] = "BIG_DEFENSIVES" },
			},
			["add"] = { },
		},
	},
	["MAGE"] = {
		["id"] = "MAGE_STARTER",
		["class"] = "MAGE",
		["version"] = 1,
		["anchorsVersion"] = 1,
		["MOUSE"] = {
			["1"] = { "", "1", VUHDO_SPELL_ID.ARCANE_INTELLECT },

			["alt2"] = { "alt-", "2", VUHDO_SPELL_ID.REMOVE_LESSER_CURSE },

			["shift2"] = { "shift-", "2", VUHDO_SPELL_ID.BUFF_SLOW_FALL },
			["shift4"] = { "shift-", "4", "13" },
			["shift5"] = { "shift-", "5", "14" },

			["ctrlshift1"] = { "ctrl-shift-", "1", "target" },
			["ctrlshift2"] = { "ctrl-shift-", "2", "menu" },
			["ctrlshift3"] = { "ctrl-shift-", "3", "dropdown" },
		},
		["HOSTILE_MOUSE"] = {
			["1"] = { "", "1", VUHDO_SPELL_ID.DEBUFF_FROSTBOLT },
			["2"] = { "", "2", VUHDO_SPELL_ID.FIREBALL },
			["3"] = { "", "3", VUHDO_getSpellInfoSafe(2139) }, -- Counterspell
			["4"] = { "", "4", VUHDO_getSpellInfoSafe(118) }, -- Polymorph

			["shift4"] = { "shift-", "4", "13" },
			["shift5"] = { "shift-", "5", "14" },
		},
		["KEYS"] = {
			["WHEEL"] = {
				["1"] = { "", "-w1", VUHDO_getSpellInfoSafe(1953) }, -- Blink
			},
			["HOSTILE_WHEEL"] = { },
		},
		["FIRE"] = {
			["I1"] = false,
			["I1U"] = "@target,harm",
			["I1N"] = "",
			["I2"] = false,
			["I2U"] = "@vdtargettarget,harm",
			["I2N"] = "",
			["T1"] = false,
			["T2"] = false,
			["T3"] = false,
		},
		["ANCHORS"] = {
			["set"] = {
				["1"] = { ["groupId"] = "MY_HOTS", ["fixedSlots"] = false },
				["2"] = { ["groupId"] = "RELEVANT_DEBUFFS" },
				["3"] = { ["groupId"] = "BIG_DEFENSIVES" },
			},
			["add"] = { },
		},
	},
	["ROGUE"] = {
		["id"] = "ROGUE_STARTER",
		["class"] = "ROGUE",
		["version"] = 1,
		["anchorsVersion"] = 1,
		["MOUSE"] = {
			["shift4"] = { "shift-", "4", "13" },
			["shift5"] = { "shift-", "5", "14" },

			["ctrlshift1"] = { "ctrl-shift-", "1", "target" },
			["ctrlshift2"] = { "ctrl-shift-", "2", "menu" },
			["ctrlshift3"] = { "ctrl-shift-", "3", "dropdown" },
		},
		["HOSTILE_MOUSE"] = {
			["1"] = { "", "1", VUHDO_SPELL_ID.SINISTER_STRIKE },
			["2"] = { "", "2", VUHDO_getSpellInfoSafe(1833) }, -- Cheap Shot
			["3"] = { "", "3", VUHDO_getSpellInfoSafe(1766) }, -- Kick
			["4"] = { "", "4", VUHDO_getSpellInfoSafe(2094) }, -- Blind
			["5"] = { "", "5", VUHDO_getSpellInfoSafe(408) }, -- Kidney Shot

			["shift4"] = { "shift-", "4", "13" },
			["shift5"] = { "shift-", "5", "14" },
		},
		["KEYS"] = {
			["WHEEL"] = {
				["1"] = { "", "-w1", VUHDO_getSpellInfoSafe(2983) }, -- Sprint
			},
			["HOSTILE_WHEEL"] = { },
		},
		["FIRE"] = {
			["I1"] = false,
			["I1U"] = "@target,harm",
			["I1N"] = "",
			["I2"] = false,
			["I2U"] = "@vdtargettarget,harm",
			["I2N"] = "",
			["T1"] = false,
			["T2"] = false,
			["T3"] = false,
		},
		["ANCHORS"] = {
			["set"] = {
				["1"] = { ["groupId"] = "MY_HOTS", ["fixedSlots"] = false },
				["2"] = { ["groupId"] = "RELEVANT_DEBUFFS" },
				["3"] = { ["groupId"] = "BIG_DEFENSIVES" },
			},
			["add"] = { },
		},
	},
	["WARLOCK"] = {
		["id"] = "WARLOCK_STARTER",
		["class"] = "WARLOCK",
		["version"] = 1,
		["anchorsVersion"] = 1,
		["MOUSE"] = {
			["ctrl1"] = { "ctrl-", "1", VUHDO_SPELL_ID.SOULSTONE },

			["shift4"] = { "shift-", "4", "13" },
			["shift5"] = { "shift-", "5", "14" },

			["ctrlshift1"] = { "ctrl-shift-", "1", "target" },
			["ctrlshift2"] = { "ctrl-shift-", "2", "menu" },
			["ctrlshift3"] = { "ctrl-shift-", "3", "dropdown" },
		},
		["HOSTILE_MOUSE"] = {
			["1"] = { "", "1", VUHDO_getSpellInfoSafe(172) }, -- Corruption
			["2"] = { "", "2", VUHDO_SPELL_ID.SHADOW_BOLT },
			["4"] = { "", "4", VUHDO_getSpellInfoSafe(5782) }, -- Fear
			["5"] = { "", "5", VUHDO_getSpellInfoSafe(348) }, -- Immolate

			["shift4"] = { "shift-", "4", "13" },
			["shift5"] = { "shift-", "5", "14" },
		},
		["KEYS"] = {
			["WHEEL"] = {
			},
			["HOSTILE_WHEEL"] = { },
		},
		["FIRE"] = {
			["I1"] = false,
			["I1U"] = "@target,harm",
			["I1N"] = "",
			["I2"] = false,
			["I2U"] = "@vdtargettarget,harm",
			["I2N"] = "",
			["T1"] = false,
			["T2"] = false,
			["T3"] = false,
		},
		["ANCHORS"] = {
			["set"] = {
				["1"] = { ["groupId"] = "MY_HOTS", ["fixedSlots"] = false },
				["2"] = { ["groupId"] = "RELEVANT_DEBUFFS" },
				["3"] = { ["groupId"] = "BIG_DEFENSIVES" },
			},
			["add"] = { },
		},
	},
	["WARRIOR"] = {
		["id"] = "WARRIOR_STARTER",
		["class"] = "WARRIOR",
		["version"] = 1,
		["anchorsVersion"] = 1,
		["MOUSE"] = {
			["shift4"] = { "shift-", "4", "13" },
			["shift5"] = { "shift-", "5", "14" },

			["ctrlshift1"] = { "ctrl-shift-", "1", "target" },
			["ctrlshift2"] = { "ctrl-shift-", "2", "menu" },
			["ctrlshift3"] = { "ctrl-shift-", "3", "dropdown" },
		},
		["HOSTILE_MOUSE"] = {
			["1"] = { "", "1", VUHDO_getSpellInfoSafe(1715) }, -- Hamstring
			["2"] = { "", "2", VUHDO_SPELL_ID.TAUNT },
			["3"] = { "", "3", VUHDO_getSpellInfoSafe(6552) }, -- Pummel
			["4"] = { "", "4", VUHDO_getSpellInfoSafe(100) }, -- Charge
			["5"] = { "", "5", VUHDO_getSpellInfoSafe(5246) }, -- Intimidating Shout

			["shift4"] = { "shift-", "4", "13" },
			["shift5"] = { "shift-", "5", "14" },
		},
		["KEYS"] = {
			["WHEEL"] = {
			},
			["HOSTILE_WHEEL"] = { },
		},
		["FIRE"] = {
			["I1"] = false,
			["I1U"] = "@target,harm",
			["I1N"] = "",
			["I2"] = false,
			["I2U"] = "@vdtargettarget,harm",
			["I2N"] = "",
			["T1"] = false,
			["T2"] = false,
			["T3"] = false,
		},
		["ANCHORS"] = {
			["set"] = {
				["1"] = { ["groupId"] = "MY_HOTS", ["fixedSlots"] = false },
				["2"] = { ["groupId"] = "RELEVANT_DEBUFFS" },
				["3"] = { ["groupId"] = "BIG_DEFENSIVES" },
			},
			["add"] = { },
		},
	},
};
