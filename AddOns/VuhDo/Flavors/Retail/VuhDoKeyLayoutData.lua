local _;



VUHDO_FACTION_SPELL_PAIRS = {
	{ ["Alliance"] = VUHDO_SPELL_ID.BUFF_HEROISM, ["Horde"] = VUHDO_SPELL_ID.BUFF_BLOODLUST },
};



VUHDO_DEFAULT_KEY_LAYOUTS = {
	[264] = {
		["id"] = "RESTORATION_SHAMAN",
		["class"] = "SHAMAN",
		["version"] = 1,
		["anchorsVersion"] = 1,
		["MOUSE"] = {
			["1"] = { "", "1", VUHDO_SPELL_ID.RIPTIDE },
			["2"] = { "", "2", VUHDO_SPELL_ID.HEALING_WAVE },
			["3"] = { "", "3", VUHDO_getSpellInfoSafe(108271) }, -- Astral Shift
			["4"] = { "", "4", VUHDO_SPELL_ID.BUFF_HEALING_STREAM_TOTEM },
			["5"] = { "", "5", VUHDO_SPELL_ID.CHAIN_HEAL },

			["alt2"] = { "alt-", "2", VUHDO_SPELL_ID.PURIFY_SPIRIT },
			["alt4"] = { "alt-", "4", VUHDO_getSpellInfoSafe(378081) }, -- Nature's Swiftness
			["alt5"] = { "alt-", "5", VUHDO_getSpellInfoSafe(73685) }, -- Unleash Life

			["ctrl1"] = { "ctrl-", "1", VUHDO_getSpellInfoSafe(546) }, -- Water Walking
			["ctrl2"] = { "ctrl-", "2", VUHDO_SPELL_ID.BUFF_POISON_CLEANSING_TOTEM },

			["shift2"] = { "shift-", "2", VUHDO_SPELL_ID.BUFF_EARTH_SHIELD },
			["shift3"] = { "shift-", "3", VUHDO_SPELL_ID.BUFF_HEROISM },
			["shift4"] = { "shift-", "4", "13" },
			["shift5"] = { "shift-", "5", "14" },

			["ctrlshift1"] = { "ctrl-shift-", "1", "target" },
			["ctrlshift2"] = { "ctrl-shift-", "2", "menu" },
			["ctrlshift3"] = { "ctrl-shift-", "3", "dropdown" },
		},
		["HOSTILE_MOUSE"] = {
			["1"] = { "", "1", VUHDO_getSpellInfoSafe(470411) }, -- Flame Shock
			["2"] = { "", "2", VUHDO_getSpellInfoSafe(51505) }, -- Lava Burst
			["3"] = { "", "3", VUHDO_SPELL_ID.WIND_SHEAR },
			["4"] = { "", "4", VUHDO_SPELL_ID.LIGHTNING_BOLT },
			["5"] = { "", "5", VUHDO_getSpellInfoSafe(188443) }, -- Chain Lightning

			["alt2"] = { "alt-", "2", VUHDO_SPELL_ID.PURGE },

			["shift4"] = { "shift-", "4", "13" },
			["shift5"] = { "shift-", "5", "14" },
		},
		["KEYS"] = {
			["WHEEL"] = {
				["1"] = { "", "-w1", VUHDO_getSpellInfoSafe(2645) }, -- Ghost Wolf
				["2"] = { "", "-w2", VUHDO_getSpellInfoSafe(192063) }, -- Gust of Wind
				["ctrl1"] = { "CTRL-", "-w5", VUHDO_SPELL_ID.BUFF_EARTH_ELEMENTAL_TOTEM },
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
	[105] = {
		["id"] = "RESTORATION_DRUID",
		["class"] = "DRUID",
		["version"] = 1,
		["anchorsVersion"] = 1,
		["MOUSE"] = {
			["1"] = { "", "1", VUHDO_SPELL_ID.REJUVENATION },
			["2"] = { "", "2", VUHDO_SPELL_ID.REGROWTH },
			["3"] = { "", "3", VUHDO_getSpellInfoSafe(102342) }, -- Ironbark
			["4"] = { "", "4", VUHDO_SPELL_ID.SWIFTMEND },
			["5"] = { "", "5", VUHDO_SPELL_ID.WILD_GROWTH },

			["alt2"] = { "alt-", "2", VUHDO_SPELL_ID.NATURES_CURE },
			["alt4"] = { "alt-", "4", VUHDO_getSpellInfoSafe(132158) }, -- Nature's Swiftness
			["alt5"] = { "alt-", "5", VUHDO_SPELL_ID.CENARION_WARD },

			["ctrl1"] = { "ctrl-", "1", VUHDO_SPELL_ID.REBIRTH },
			["ctrl2"] = { "ctrl-", "2", VUHDO_SPELL_ID.BUFF_MARK_OF_THE_WILD },

			["shift2"] = { "shift-", "2", VUHDO_SPELL_ID.LIFEBLOOM },
			["shift3"] = { "shift-", "3", VUHDO_SPELL_ID.INNERVATE },
			["shift4"] = { "shift-", "4", "13" },
			["shift5"] = { "shift-", "5", "14" },

			["ctrlshift1"] = { "ctrl-shift-", "1", "target" },
			["ctrlshift2"] = { "ctrl-shift-", "2", "menu" },
			["ctrlshift3"] = { "ctrl-shift-", "3", "dropdown" },
		},
		["HOSTILE_MOUSE"] = {
			["1"] = { "", "1", VUHDO_SPELL_ID.MOONFIRE },
			["2"] = { "", "2", VUHDO_getSpellInfoSafe(93402) }, -- Sunfire
			["4"] = { "", "4", VUHDO_getSpellInfoSafe(190984) }, -- Wrath
			["5"] = { "", "5", VUHDO_getSpellInfoSafe(78674) }, -- Starsurge

			["alt2"] = { "alt-", "2", VUHDO_getSpellInfoSafe(2908) }, -- Soothe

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

			["alt2"] = { "alt-", "2", VUHDO_SPELL_ID.REMOVE_CORRUPTION },

			["ctrl1"] = { "ctrl-", "1", VUHDO_SPELL_ID.REBIRTH },
			["ctrl2"] = { "ctrl-", "2", VUHDO_SPELL_ID.BUFF_MARK_OF_THE_WILD },

			["shift2"] = { "shift-", "2", VUHDO_SPELL_ID.REVIVE },
			["shift3"] = { "shift-", "3", VUHDO_SPELL_ID.INNERVATE },
			["shift4"] = { "shift-", "4", "13" },
			["shift5"] = { "shift-", "5", "14" },

			["ctrlshift1"] = { "ctrl-shift-", "1", "target" },
			["ctrlshift2"] = { "ctrl-shift-", "2", "menu" },
			["ctrlshift3"] = { "ctrl-shift-", "3", "dropdown" },
		},
		["HOSTILE_MOUSE"] = {
			["1"] = { "", "1", VUHDO_SPELL_ID.MOONFIRE },
			["2"] = { "", "2", VUHDO_getSpellInfoSafe(190984) }, -- Wrath
			["3"] = { "", "3", VUHDO_getSpellInfoSafe(106839) }, -- Skull Bash
			["4"] = { "", "4", VUHDO_SPELL_ID.CYCLONE },
			["5"] = { "", "5", VUHDO_getSpellInfoSafe(339) }, -- Entangling Roots

			["alt2"] = { "alt-", "2", VUHDO_getSpellInfoSafe(2908) }, -- Soothe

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
		["version"] = 1,
		["anchorsVersion"] = 1,
		["MOUSE"] = {
			["1"] = { "", "1", VUHDO_SPELL_ID.HOLY_SHOCK },
			["2"] = { "", "2", VUHDO_SPELL_ID.FLASH_OF_LIGHT },
			["3"] = { "", "3", VUHDO_SPELL_ID.BLESSING_OF_PROTECTION },
			["4"] = { "", "4", VUHDO_SPELL_ID.WORD_OF_GLORY },
			["5"] = { "", "5", VUHDO_getSpellInfoSafe(114165) }, -- Holy Prism

			["alt2"] = { "alt-", "2", VUHDO_SPELL_ID.PALA_CLEANSE },
			["alt3"] = { "alt-", "3", VUHDO_SPELL_ID.HOLY_LIGHT },
			["alt4"] = { "alt-", "4", VUHDO_SPELL_ID.BUFF_BEACON_OF_LIGHT },
			["alt5"] = { "alt-", "5", VUHDO_SPELL_ID.BUFF_BEACON_OF_FAITH },

			["ctrl1"] = { "ctrl-", "1", VUHDO_SPELL_ID.REDEMPTION },
			["ctrl2"] = { "ctrl-", "2", VUHDO_SPELL_ID.INTERCESSION },

			["shift2"] = { "shift-", "2", VUHDO_SPELL_ID.LAY_ON_HANDS },
			["shift3"] = { "shift-", "3", VUHDO_getSpellInfoSafe(6940) }, -- Blessing of Sacrifice
			["shift4"] = { "shift-", "4", "13" },
			["shift5"] = { "shift-", "5", "14" },

			["ctrlshift1"] = { "ctrl-shift-", "1", "target" },
			["ctrlshift2"] = { "ctrl-shift-", "2", "menu" },
			["ctrlshift3"] = { "ctrl-shift-", "3", "dropdown" },
		},
		["HOSTILE_MOUSE"] = {
			["1"] = { "", "1", VUHDO_SPELL_ID.HOLY_SHOCK },
			["2"] = { "", "2", VUHDO_getSpellInfoSafe(275773) }, -- Judgment
			["3"] = { "", "3", VUHDO_getSpellInfoSafe(96231) }, -- Rebuke
			["4"] = { "", "4", VUHDO_getSpellInfoSafe(35395) }, -- Crusader Strike
			["5"] = { "", "5", VUHDO_getSpellInfoSafe(24275) }, -- Hammer of Wrath

			["alt3"] = { "alt-", "3", VUHDO_getSpellInfoSafe(853) }, -- Hammer of Justice

			["shift4"] = { "shift-", "4", "13" },
			["shift5"] = { "shift-", "5", "14" },
		},
		["KEYS"] = {
			["WHEEL"] = {
				["1"] = { "", "-w1", VUHDO_getSpellInfoSafe(317911) }, -- Divine Steed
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
			["2"] = { "", "2", VUHDO_SPELL_ID.WORD_OF_GLORY },
			["3"] = { "", "3", VUHDO_SPELL_ID.BLESSING_OF_PROTECTION },
			["4"] = { "", "4", VUHDO_SPELL_ID.LAY_ON_HANDS },
			["5"] = { "", "5", VUHDO_getSpellInfoSafe(1044) }, -- Blessing of Freedom

			["alt2"] = { "alt-", "2", VUHDO_SPELL_ID.CLEANSE_TOXINS },

			["ctrl1"] = { "ctrl-", "1", VUHDO_SPELL_ID.REDEMPTION },
			["ctrl2"] = { "ctrl-", "2", VUHDO_SPELL_ID.INTERCESSION },

			["shift3"] = { "shift-", "3", VUHDO_getSpellInfoSafe(6940) }, -- Blessing of Sacrifice
			["shift4"] = { "shift-", "4", "13" },
			["shift5"] = { "shift-", "5", "14" },

			["ctrlshift1"] = { "ctrl-shift-", "1", "target" },
			["ctrlshift2"] = { "ctrl-shift-", "2", "menu" },
			["ctrlshift3"] = { "ctrl-shift-", "3", "dropdown" },
		},
		["HOSTILE_MOUSE"] = {
			["1"] = { "", "1", VUHDO_getSpellInfoSafe(275773) }, -- Judgment
			["2"] = { "", "2", VUHDO_SPELL_ID.HAND_OF_RECKONING },
			["3"] = { "", "3", VUHDO_getSpellInfoSafe(96231) }, -- Rebuke
			["4"] = { "", "4", VUHDO_getSpellInfoSafe(853) }, -- Hammer of Justice
			["5"] = { "", "5", VUHDO_getSpellInfoSafe(24275) }, -- Hammer of Wrath

			["shift4"] = { "shift-", "4", "13" },
			["shift5"] = { "shift-", "5", "14" },
		},
		["KEYS"] = {
			["WHEEL"] = {
				["1"] = { "", "-w1", VUHDO_getSpellInfoSafe(317911) }, -- Divine Steed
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
		["version"] = 1,
		["anchorsVersion"] = 1,
		["MOUSE"] = {
			["1"] = { "", "1", VUHDO_SPELL_ID.POWERWORD_SHIELD },
			["2"] = { "", "2", VUHDO_SPELL_ID.FLASH_HEAL },
			["3"] = { "", "3", VUHDO_SPELL_ID.PAIN_SUPPRESSION },
			["4"] = { "", "4", VUHDO_getSpellInfoSafe(47540) }, -- Penance
			["5"] = { "", "5", VUHDO_getSpellInfoSafe(194509) }, -- Power Word: Radiance

			["alt2"] = { "alt-", "2", VUHDO_SPELL_ID.PURIFY },
			["alt5"] = { "alt-", "5", VUHDO_SPELL_ID.BUFF_POWER_INFUSION },

			["ctrl1"] = { "ctrl-", "1", VUHDO_SPELL_ID.RESURRECTION },
			["ctrl2"] = { "ctrl-", "2", VUHDO_SPELL_ID.BUFF_POWER_WORD_FORTITUDE },

			["shift2"] = { "shift-", "2", VUHDO_getSpellInfoSafe(73325) }, -- Leap of Faith
			["shift3"] = { "shift-", "3", VUHDO_SPELL_ID.POWER_WORD_BARRIER },
			["shift4"] = { "shift-", "4", "13" },
			["shift5"] = { "shift-", "5", "14" },

			["ctrlshift1"] = { "ctrl-shift-", "1", "target" },
			["ctrlshift2"] = { "ctrl-shift-", "2", "menu" },
			["ctrlshift3"] = { "ctrl-shift-", "3", "dropdown" },
		},
		["HOSTILE_MOUSE"] = {
			["1"] = { "", "1", VUHDO_SPELL_ID.SHADOW_WORD_PAIN },
			["2"] = { "", "2", VUHDO_SPELL_ID.SMITE },
			["4"] = { "", "4", VUHDO_getSpellInfoSafe(47540) }, -- Penance
			["5"] = { "", "5", VUHDO_getSpellInfoSafe(32379) }, -- Shadow Word: Death

			["alt2"] = { "alt-", "2", VUHDO_SPELL_ID.DISPEL_MAGIC },

			["shift4"] = { "shift-", "4", "13" },
			["shift5"] = { "shift-", "5", "14" },
		},
		["KEYS"] = {
			["WHEEL"] = {
				["1"] = { "", "-w1", VUHDO_getSpellInfoSafe(121536) }, -- Angelic Feather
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
		["version"] = 1,
		["anchorsVersion"] = 1,
		["MOUSE"] = {
			["1"] = { "", "1", VUHDO_SPELL_ID.RENEW },
			["2"] = { "", "2", VUHDO_SPELL_ID.FLASH_HEAL },
			["3"] = { "", "3", VUHDO_SPELL_ID.GUARDIAN_SPIRIT },
			["4"] = { "", "4", VUHDO_getSpellInfoSafe(2050) }, -- Holy Word: Serenity
			["5"] = { "", "5", VUHDO_SPELL_ID.PRAYER_OF_MENDING },

			["alt2"] = { "alt-", "2", VUHDO_SPELL_ID.PURIFY },
			["alt4"] = { "alt-", "4", VUHDO_SPELL_ID.PRAYER_OF_HEALING },
			["alt5"] = { "alt-", "5", VUHDO_SPELL_ID.BUFF_POWER_INFUSION },

			["ctrl1"] = { "ctrl-", "1", VUHDO_SPELL_ID.RESURRECTION },
			["ctrl2"] = { "ctrl-", "2", VUHDO_SPELL_ID.BUFF_POWER_WORD_FORTITUDE },

			["shift2"] = { "shift-", "2", VUHDO_getSpellInfoSafe(73325) }, -- Leap of Faith
			["shift3"] = { "shift-", "3", VUHDO_getSpellInfoSafe(64843) }, -- Divine Hymn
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
			["5"] = { "", "5", VUHDO_SPELL_ID.HOLY_WORD_CHASTISE },

			["alt2"] = { "alt-", "2", VUHDO_SPELL_ID.DISPEL_MAGIC },

			["shift4"] = { "shift-", "4", "13" },
			["shift5"] = { "shift-", "5", "14" },
		},
		["KEYS"] = {
			["WHEEL"] = {
				["1"] = { "", "-w1", VUHDO_getSpellInfoSafe(121536) }, -- Angelic Feather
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
			["5"] = { "", "5", VUHDO_getSpellInfoSafe(73325) }, -- Leap of Faith

			["alt2"] = { "alt-", "2", VUHDO_SPELL_ID.PURIFY_DISEASE },
			["alt5"] = { "alt-", "5", VUHDO_SPELL_ID.BUFF_POWER_INFUSION },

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
			["2"] = { "", "2", VUHDO_SPELL_ID.MIND_BLAST },
			["3"] = { "", "3", VUHDO_getSpellInfoSafe(15487) }, -- Silence
			["4"] = { "", "4", VUHDO_getSpellInfoSafe(34914) }, -- Vampiric Touch
			["5"] = { "", "5", VUHDO_getSpellInfoSafe(32379) }, -- Shadow Word: Death

			["alt2"] = { "alt-", "2", VUHDO_SPELL_ID.DISPEL_MAGIC },

			["shift4"] = { "shift-", "4", "13" },
			["shift5"] = { "shift-", "5", "14" },
		},
		["KEYS"] = {
			["WHEEL"] = {
				["1"] = { "", "-w1", VUHDO_getSpellInfoSafe(121536) }, -- Angelic Feather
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
	[270] = {
		["id"] = "MISTWEAVER_MONK",
		["class"] = "MONK",
		["version"] = 1,
		["anchorsVersion"] = 1,
		["MOUSE"] = {
			["1"] = { "", "1", VUHDO_SPELL_ID.RENEWING_MIST },
			["2"] = { "", "2", VUHDO_SPELL_ID.ENVELOPING_MIST },
			["3"] = { "", "3", VUHDO_SPELL_ID.LIFE_COCOON },
			["4"] = { "", "4", VUHDO_SPELL_ID.VIVIFY },
			["5"] = { "", "5", VUHDO_getSpellInfoSafe(123986) }, -- Chi Burst

			["alt2"] = { "alt-", "2", VUHDO_SPELL_ID.DETOX },
			["alt3"] = { "alt-", "3", VUHDO_SPELL_ID.SOOTHING_MIST },
			["alt4"] = { "alt-", "4", VUHDO_getSpellInfoSafe(116680) }, -- Thunder Focus Tea
			["alt5"] = { "alt-", "5", VUHDO_SPELL_ID.CHI_WAVE },

			["ctrl1"] = { "ctrl-", "1", VUHDO_SPELL_ID.RESUSCITATE },

			["shift3"] = { "shift-", "3", VUHDO_SPELL_ID.REVIVAL },
			["shift4"] = { "shift-", "4", "13" },
			["shift5"] = { "shift-", "5", "14" },

			["ctrlshift1"] = { "ctrl-shift-", "1", "target" },
			["ctrlshift2"] = { "ctrl-shift-", "2", "menu" },
			["ctrlshift3"] = { "ctrl-shift-", "3", "dropdown" },
		},
		["HOSTILE_MOUSE"] = {
			["1"] = { "", "1", VUHDO_getSpellInfoSafe(100780) }, -- Tiger Palm
			["2"] = { "", "2", VUHDO_getSpellInfoSafe(100784) }, -- Blackout Kick
			["3"] = { "", "3", VUHDO_getSpellInfoSafe(116705) }, -- Spear Hand Strike
			["4"] = { "", "4", VUHDO_getSpellInfoSafe(107428) }, -- Rising Sun Kick
			["5"] = { "", "5", VUHDO_getSpellInfoSafe(117952) }, -- Crackling Jade Lightning

			["shift4"] = { "shift-", "4", "13" },
			["shift5"] = { "shift-", "5", "14" },
		},
		["KEYS"] = {
			["WHEEL"] = {
				["1"] = { "", "-w1", VUHDO_getSpellInfoSafe(109132) }, -- Roll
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
				["1"] = { ["groupId"] = "MISTWEAVER_MONK_HOTS", ["fixedSlots"] = true },
				["2"] = { ["groupId"] = "RELEVANT_DEBUFFS" },
				["3"] = { ["groupId"] = "BIG_DEFENSIVES" },
			},
			["add"] = { },
		},
	},
	["MONK"] = {
		["id"] = "MONK_STARTER",
		["class"] = "MONK",
		["version"] = 1,
		["anchorsVersion"] = 1,
		["MOUSE"] = {
			["1"] = { "", "1", VUHDO_SPELL_ID.VIVIFY },

			["alt2"] = { "alt-", "2", VUHDO_getSpellInfoSafe(218164) }, -- Detox

			["ctrl1"] = { "ctrl-", "1", VUHDO_SPELL_ID.RESUSCITATE },

			["shift4"] = { "shift-", "4", "13" },
			["shift5"] = { "shift-", "5", "14" },

			["ctrlshift1"] = { "ctrl-shift-", "1", "target" },
			["ctrlshift2"] = { "ctrl-shift-", "2", "menu" },
			["ctrlshift3"] = { "ctrl-shift-", "3", "dropdown" },
		},
		["HOSTILE_MOUSE"] = {
			["1"] = { "", "1", VUHDO_getSpellInfoSafe(100780) }, -- Tiger Palm
			["2"] = { "", "2", VUHDO_getSpellInfoSafe(100784) }, -- Blackout Kick
			["3"] = { "", "3", VUHDO_getSpellInfoSafe(116705) }, -- Spear Hand Strike
			["4"] = { "", "4", VUHDO_getSpellInfoSafe(115078) }, -- Paralysis
			["5"] = { "", "5", VUHDO_getSpellInfoSafe(117952) }, -- Crackling Jade Lightning

			["shift4"] = { "shift-", "4", "13" },
			["shift5"] = { "shift-", "5", "14" },
		},
		["KEYS"] = {
			["WHEEL"] = {
				["1"] = { "", "-w1", VUHDO_getSpellInfoSafe(109132) }, -- Roll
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
	[1468] = {
		["id"] = "PRESERVATION_EVOKER",
		["class"] = "EVOKER",
		["version"] = 1,
		["anchorsVersion"] = 1,
		["MOUSE"] = {
			["1"] = { "", "1", VUHDO_SPELL_ID.REVERSION },
			["2"] = { "", "2", VUHDO_SPELL_ID.LIVING_FLAME },
			["3"] = { "", "3", VUHDO_SPELL_ID.TIME_DILATION },
			["4"] = { "", "4", VUHDO_SPELL_ID.DREAM_BREATH },
			["5"] = { "", "5", VUHDO_getSpellInfoSafe(367226) }, -- Spiritbloom

			["alt2"] = { "alt-", "2", VUHDO_SPELL_ID.NATURALIZE },
			["alt4"] = { "alt-", "4", VUHDO_SPELL_ID.ECHO },
			["alt5"] = { "alt-", "5", VUHDO_getSpellInfoSafe(360995) }, -- Verdant Embrace

			["ctrl1"] = { "ctrl-", "1", VUHDO_SPELL_ID.RETURN },
			["ctrl2"] = { "ctrl-", "2", VUHDO_SPELL_ID.BUFF_BLESSING_OF_THE_BRONZE },

			["shift2"] = { "shift-", "2", VUHDO_SPELL_ID.CAUTERIZING_FLAME },
			["shift3"] = { "shift-", "3", VUHDO_SPELL_ID.REWIND },
			["shift4"] = { "shift-", "4", "13" },
			["shift5"] = { "shift-", "5", "14" },

			["ctrlshift1"] = { "ctrl-shift-", "1", "target" },
			["ctrlshift2"] = { "ctrl-shift-", "2", "menu" },
			["ctrlshift3"] = { "ctrl-shift-", "3", "dropdown" },
		},
		["HOSTILE_MOUSE"] = {
			["1"] = { "", "1", VUHDO_SPELL_ID.AZURE_STRIKE },
			["2"] = { "", "2", VUHDO_SPELL_ID.LIVING_FLAME },
			["4"] = { "", "4", VUHDO_getSpellInfoSafe(360806) }, -- Sleep Walk
			["5"] = { "", "5", VUHDO_getSpellInfoSafe(358385) }, -- Landslide

			["shift4"] = { "shift-", "4", "13" },
			["shift5"] = { "shift-", "5", "14" },
		},
		["KEYS"] = {
			["WHEEL"] = {
				["1"] = { "", "-w1", VUHDO_getSpellInfoSafe(358267) }, -- Hover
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
				["1"] = { ["groupId"] = "PRESERVATION_EVOKER_HOTS", ["fixedSlots"] = true },
				["2"] = { ["groupId"] = "RELEVANT_DEBUFFS" },
				["3"] = { ["groupId"] = "BIG_DEFENSIVES" },
			},
			["add"] = { },
		},
	},
	["EVOKER"] = {
		["id"] = "EVOKER_STARTER",
		["class"] = "EVOKER",
		["version"] = 1,
		["anchorsVersion"] = 1,
		["MOUSE"] = {
			["1"] = { "", "1", VUHDO_SPELL_ID.LIVING_FLAME },
			["2"] = { "", "2", VUHDO_getSpellInfoSafe(360995) }, -- Verdant Embrace

			["alt2"] = { "alt-", "2", VUHDO_SPELL_ID.CAUTERIZING_FLAME },

			["ctrl1"] = { "ctrl-", "1", VUHDO_SPELL_ID.RETURN },
			["ctrl2"] = { "ctrl-", "2", VUHDO_SPELL_ID.BUFF_BLESSING_OF_THE_BRONZE },

			["shift2"] = { "shift-", "2", VUHDO_SPELL_ID.BUFF_SOURCE_OF_MAGIC },
			["shift3"] = { "shift-", "3", VUHDO_getSpellInfoSafe(370665) }, -- Rescue
			["shift4"] = { "shift-", "4", "13" },
			["shift5"] = { "shift-", "5", "14" },

			["ctrlshift1"] = { "ctrl-shift-", "1", "target" },
			["ctrlshift2"] = { "ctrl-shift-", "2", "menu" },
			["ctrlshift3"] = { "ctrl-shift-", "3", "dropdown" },
		},
		["HOSTILE_MOUSE"] = {
			["1"] = { "", "1", VUHDO_SPELL_ID.LIVING_FLAME },
			["2"] = { "", "2", VUHDO_SPELL_ID.AZURE_STRIKE },
			["3"] = { "", "3", VUHDO_getSpellInfoSafe(351338) }, -- Quell
			["4"] = { "", "4", VUHDO_getSpellInfoSafe(360806) }, -- Sleep Walk
			["5"] = { "", "5", VUHDO_getSpellInfoSafe(358385) }, -- Landslide

			["shift4"] = { "shift-", "4", "13" },
			["shift5"] = { "shift-", "5", "14" },
		},
		["KEYS"] = {
			["WHEEL"] = {
				["1"] = { "", "-w1", VUHDO_getSpellInfoSafe(358267) }, -- Hover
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
	["SHAMAN"] = {
		["id"] = "SHAMAN_STARTER",
		["class"] = "SHAMAN",
		["version"] = 1,
		["anchorsVersion"] = 1,
		["MOUSE"] = {
			["1"] = { "", "1", VUHDO_getSpellInfoSafe(8004) }, -- Healing Surge

			["alt2"] = { "alt-", "2", VUHDO_SPELL_ID.CLEANSE_SPIRIT },

			["ctrl1"] = { "ctrl-", "1", VUHDO_getSpellInfoSafe(546) }, -- Water Walking
			["ctrl2"] = { "ctrl-", "2", VUHDO_SPELL_ID.ANCESTRAL_SPIRIT },

			["shift2"] = { "shift-", "2", VUHDO_SPELL_ID.BUFF_EARTH_SHIELD },
			["shift3"] = { "shift-", "3", VUHDO_SPELL_ID.BUFF_HEROISM },
			["shift4"] = { "shift-", "4", "13" },
			["shift5"] = { "shift-", "5", "14" },

			["ctrlshift1"] = { "ctrl-shift-", "1", "target" },
			["ctrlshift2"] = { "ctrl-shift-", "2", "menu" },
			["ctrlshift3"] = { "ctrl-shift-", "3", "dropdown" },
		},
		["HOSTILE_MOUSE"] = {
			["1"] = { "", "1", VUHDO_getSpellInfoSafe(470411) }, -- Flame Shock
			["2"] = { "", "2", VUHDO_getSpellInfoSafe(51505) }, -- Lava Burst
			["3"] = { "", "3", VUHDO_SPELL_ID.WIND_SHEAR },
			["4"] = { "", "4", VUHDO_SPELL_ID.LIGHTNING_BOLT },
			["5"] = { "", "5", VUHDO_getSpellInfoSafe(188443) }, -- Chain Lightning

			["alt2"] = { "alt-", "2", VUHDO_SPELL_ID.PURGE },

			["shift4"] = { "shift-", "4", "13" },
			["shift5"] = { "shift-", "5", "14" },
		},
		["KEYS"] = {
			["WHEEL"] = {
				["1"] = { "", "-w1", VUHDO_getSpellInfoSafe(2645) }, -- Ghost Wolf
				["2"] = { "", "-w2", VUHDO_getSpellInfoSafe(192063) }, -- Gust of Wind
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
	["DEATHKNIGHT"] = {
		["id"] = "DEATHKNIGHT_STARTER",
		["class"] = "DEATHKNIGHT",
		["version"] = 1,
		["anchorsVersion"] = 1,
		["MOUSE"] = {
			["ctrl1"] = { "ctrl-", "1", VUHDO_SPELL_ID.RAISE_ALLY },

			["shift4"] = { "shift-", "4", "13" },
			["shift5"] = { "shift-", "5", "14" },

			["ctrlshift1"] = { "ctrl-shift-", "1", "target" },
			["ctrlshift2"] = { "ctrl-shift-", "2", "menu" },
			["ctrlshift3"] = { "ctrl-shift-", "3", "dropdown" },
		},
		["HOSTILE_MOUSE"] = {
			["1"] = { "", "1", VUHDO_SPELL_ID.DEATH_COIL },
			["2"] = { "", "2", VUHDO_SPELL_ID.DEATH_GRIP },
			["3"] = { "", "3", VUHDO_getSpellInfoSafe(47528) }, -- Mind Freeze
			["4"] = { "", "4", VUHDO_getSpellInfoSafe(45524) }, -- Chains of Ice
			["5"] = { "", "5", VUHDO_getSpellInfoSafe(56222) }, -- Dark Command

			["shift4"] = { "shift-", "4", "13" },
			["shift5"] = { "shift-", "5", "14" },
		},
		["KEYS"] = {
			["WHEEL"] = {
				["1"] = { "", "-w1", VUHDO_getSpellInfoSafe(48265) }, -- Death's Advance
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
	["DEMONHUNTER"] = {
		["id"] = "DEMONHUNTER_STARTER",
		["class"] = "DEMONHUNTER",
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
			["1"] = { "", "1", VUHDO_SPELL_ID.THROW_GLAIVE },
			["2"] = { "", "2", VUHDO_getSpellInfoSafe(185245) }, -- Torment
			["3"] = { "", "3", VUHDO_getSpellInfoSafe(183752) }, -- Disrupt
			["4"] = { "", "4", VUHDO_getSpellInfoSafe(217832) }, -- Imprison

			["alt2"] = { "alt-", "2", VUHDO_getSpellInfoSafe(278326) }, -- Consume Magic

			["shift4"] = { "shift-", "4", "13" },
			["shift5"] = { "shift-", "5", "14" },
		},
		["KEYS"] = {
			["WHEEL"] = { },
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
			["1"] = { "", "1", VUHDO_SPELL_ID.MISDIRECTION },

			["shift4"] = { "shift-", "4", "13" },
			["shift5"] = { "shift-", "5", "14" },

			["ctrlshift1"] = { "ctrl-shift-", "1", "target" },
			["ctrlshift2"] = { "ctrl-shift-", "2", "menu" },
			["ctrlshift3"] = { "ctrl-shift-", "3", "dropdown" },
		},
		["HOSTILE_MOUSE"] = {
			["1"] = { "", "1", VUHDO_SPELL_ID.DEBUFF_HUNTERS_MARK },
			["2"] = { "", "2", VUHDO_SPELL_ID.CONCUSSIVE_SHOT },

			["alt2"] = { "alt-", "2", VUHDO_getSpellInfoSafe(19801) }, -- Tranquilizing Shot

			["shift4"] = { "shift-", "4", "13" },
			["shift5"] = { "shift-", "5", "14" },
		},
		["KEYS"] = {
			["WHEEL"] = {
				["1"] = { "", "-w1", VUHDO_getSpellInfoSafe(781) }, -- Disengage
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

			["alt2"] = { "alt-", "2", VUHDO_SPELL_ID.REMOVE_CURSE },

			["shift2"] = { "shift-", "2", VUHDO_SPELL_ID.BUFF_SLOW_FALL },
			["shift4"] = { "shift-", "4", "13" },
			["shift5"] = { "shift-", "5", "14" },

			["ctrlshift1"] = { "ctrl-shift-", "1", "target" },
			["ctrlshift2"] = { "ctrl-shift-", "2", "menu" },
			["ctrlshift3"] = { "ctrl-shift-", "3", "dropdown" },
		},
		["HOSTILE_MOUSE"] = {
			["1"] = { "", "1", VUHDO_SPELL_ID.DEBUFF_FROSTBOLT },
			["3"] = { "", "3", VUHDO_getSpellInfoSafe(2139) }, -- Counterspell
			["4"] = { "", "4", VUHDO_getSpellInfoSafe(118) }, -- Polymorph

			["alt2"] = { "alt-", "2", VUHDO_SPELL_ID.SPELLSTEAL },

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
			["shift2"] = { "shift-", "2", VUHDO_SPELL_ID.BUFF_TRICKS_OF_THE_TRADE },
			["shift4"] = { "shift-", "4", "13" },
			["shift5"] = { "shift-", "5", "14" },

			["ctrlshift1"] = { "ctrl-shift-", "1", "target" },
			["ctrlshift2"] = { "ctrl-shift-", "2", "menu" },
			["ctrlshift3"] = { "ctrl-shift-", "3", "dropdown" },
		},
		["HOSTILE_MOUSE"] = {
			["1"] = { "", "1", VUHDO_getSpellInfoSafe(6770) }, -- Sap
			["2"] = { "", "2", VUHDO_getSpellInfoSafe(1833) }, -- Cheap Shot
			["3"] = { "", "3", VUHDO_getSpellInfoSafe(1766) }, -- Kick
			["4"] = { "", "4", VUHDO_getSpellInfoSafe(2094) }, -- Blind
			["5"] = { "", "5", VUHDO_getSpellInfoSafe(408) }, -- Kidney Shot

			["alt2"] = { "alt-", "2", VUHDO_getSpellInfoSafe(5938) }, -- Shiv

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
			["1"] = { "", "1", VUHDO_getSpellInfoSafe(146739) }, -- Corruption
			["3"] = { "", "3", VUHDO_getSpellInfoSafe(119898) }, -- Command Demon
			["4"] = { "", "4", VUHDO_getSpellInfoSafe(5782) }, -- Fear

			["shift4"] = { "shift-", "4", "13" },
			["shift5"] = { "shift-", "5", "14" },
		},
		["KEYS"] = {
			["WHEEL"] = {
				["1"] = { "", "-w1", VUHDO_getSpellInfoSafe(48020) }, -- Demonic Circle: Teleport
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
			["1"] = { "", "1", VUHDO_getSpellInfoSafe(3411) }, -- Intervene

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
			["4"] = { "", "4", VUHDO_getSpellInfoSafe(107570) }, -- Storm Bolt
			["5"] = { "", "5", VUHDO_getSpellInfoSafe(5246) }, -- Intimidating Shout

			["shift4"] = { "shift-", "4", "13" },
			["shift5"] = { "shift-", "5", "14" },
		},
		["KEYS"] = {
			["WHEEL"] = {
				["1"] = { "", "-w1", VUHDO_getSpellInfoSafe(52174) }, -- Heroic Leap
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
