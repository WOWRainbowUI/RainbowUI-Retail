---@class addonTableCoolinator
local addonTable = select(2, ...)

local build = select(4, GetBuildInfo())

addonTable.Constants = {
  IsRetail = WOW_PROJECT_ID == WOW_PROJECT_MAINLINE and build >= 120000,
  IsForever = build >= 16000 and build < 20000,
  IsMists = WOW_PROJECT_ID == WOW_PROJECT_MISTS_CLASSIC,
  --IsCata = WOW_PROJECT_ID == WOW_PROJECT_CATACLYSM_CLASSIC,
  IsWrath = WOW_PROJECT_ID == WOW_PROJECT_WRATH_CLASSIC,
  IsBC = WOW_PROJECT_ID == WOW_PROJECT_BURNING_CRUSADE_CLASSIC,
  IsEra = WOW_PROJECT_ID == WOW_PROJECT_CLASSIC,
  IsClassic = WOW_PROJECT_ID ~= WOW_PROJECT_MAINLINE,

  ButtonFrameOffset = 5,

  DefaultFont = "Arial Narrow",
  FontFamilies = {"roman", "korean", "simplifiedchinese", "traditionalchinese", "russian"},

  DefaultName = "DEFAULT",

  nativeSize = 40,

  GCD = 61304,
}
addonTable.Constants.IsClassic = addonTable.Constants.IsClassic and not addonTable.Constants.IsForever

if addonTable.Constants.IsRetail then
  addonTable.Constants.GCD = 61304
else
  addonTable.Constants.GCD = 29515
end

addonTable.Constants.Events = {
  "SettingChanged",
  "RefreshStateChange",

  "Layout",
  "Update.SpellIcons",
  "Update.KeyBindings",
  "Update.SpellsDisplay",
  "Update.Totems",
  "Update.SwingTimer",
  "Update.SpellQueued",
  "FinalizeAuras",

  "Designer.Open",
  "Designer.Close",
  "Designer.Options",
  "Designer.Options.SavePreset",
  "Designer.Layout",
  "Designer.Reanchor",
  "Designer.SelectAbility",
}

addonTable.Constants.RefreshReason = {
  Design = 1,
  Reload = 2,
}

addonTable.Constants.ClassResources = {
  -- Death Knight
  ["DEATHKNIGHT"] = {"runes", "runic-power"},
  [250] = {"runes", "runic-power"}, -- Blood
  [251] = {"runes", "runic-power"}, -- Frost
  [252] = {"runes", "runic-power"}, -- Unholy
  [1455] = {},
  -- Demon Hunter
  ["DEMONHUNTER"] = {"fury", "pain"},
  [577] = {"fury"}, -- Havoc,
  [581] = {"fury"}, -- Vengeance
  [1480] = {"fury"}, -- Devourer
  [1456] = {},
  -- Druid
  ["DRUID"] = {"combo-points", "mana", "rage", "energy"},
  [102] = {"astral-power", "combo-points", "mana", "energy"}, -- Balance
  [103] = {"combo-points", "mana", "energy"}, -- Feral
  [104] = {"rage", "combo-points", "mana", "energy"}, -- Guardian
  [105] = {"combo-points", "mana", "energy"}, -- Resto
  [1447] = {"combo-points", "mana", "energy"},
  -- Evoker
  ["EVOKER"] = {"essence", "mana"},
  [1467] = {"essence", "mana"}, -- Devastation
  [1468] = {"essence", "mana"}, -- Preservation
  [1473] = {"essence", "mana"}, -- Augmentation
  [1465] = {},
  -- Hunter
  ["HUNTER"] = {"mana"},
  [253] = {"focus"}, -- Beast Mastery
  [254] = {"focus"}, -- Marksmanship
  [255] = {"focus", "tip-of-the-spear"}, -- Survival
  [1448] = {"focus"},
  -- Mage
  ["MAGE"] = {"mana"},
  [62] = {"arcane-charges", "mana"}, -- Arcane
  [63] = {"mana"}, -- Fire
  [64] = {"mana", "icicles"}, -- Frost
  [1449] = {"mana"},
  -- Monk
  ["MONK"] = {"chi", "energy", "mana", "stagger"},
  [268] = {"stagger", "energy"}, -- Brewmaster
  [270] = {"mana"}, -- Mistweaver
  [269] = {"chi", "energy"}, -- Windwalker
  [1450] = 30,
  -- Paladin
  ["PALADIN"] = {"mana"},
  [65] = {"holy-power","mana"}, -- Holy
  [66] = {"holy-power","mana"}, -- Protection
  [70] = {"holy-power", "mana"}, -- Retribution
  [1451] = {"mana"},
  -- Priest
  ["PRIEST"] = {"mana"},
  [256] = {"mana"}, -- Discipline
  [257] = {"mana"}, -- Holy
  [258] = {"mana", "insanity"}, -- Shadow
  [1452] = {"mana"},
  -- Rogue
  ["ROGUE"] = {"energy", "combo-points"},
  [259] = {"energy", "combo-points"}, -- Assassination
  [260] = {"energy", "combo-points"}, -- Outlaw
  [261] = {"energy", "combo-points"}, -- Subtlety
  [1453] = {"energy", "combo-points"},
  -- Shaman
  ["SHAMAN"] = {"mana"},
  [262] = {"maelstrom", "mana"}, -- Elemental
  [263] = {"maelstrom-weapon", "mana"}, -- Enhancement
  [264] = {"mana"}, -- Restoration
  [1444] = {"mana"},
  -- Warlock
  ["WARLOCK"] = {"soul-shards", "mana"},
  [265] = {"soul-shards", "mana"}, -- Affliction
  [266] = {"soul-shards", "mana"}, -- Demonology
  [267] = {"soul-shards", "mana"}, -- Destruction
  [1454] = {"soul-shards", "mana"},
  ["WARRIOR"] = {"rage"},
  [71] = {"rage"}, -- Arms
  [72] = {"rage"}, -- Fury
  [73] = {"rage"}, -- Protection
  [1446] = {"rage"},
}

addonTable.Constants.KindToLabel = {
  ["bar"] = addonTable.Locales.BAR,
  ["icon"] = addonTable.Locales.ICON,
  ["group"] = addonTable.Locales.GROUP,
  ["stack"] = addonTable.Locales.STACK,
  ["spacer"] = addonTable.Locales.SPACER,
}

addonTable.Constants.BarResourceLabelMap = {
  ["class"] = addonTable.Locales.CLASS,
  ["aura"] = addonTable.Locales.AURA,
  ["auraStackPip"] = addonTable.Locales.AURA_STACK_PIP,
  ["auraStacks"] = addonTable.Locales.AURA_STACKS,
  ["ability"] = addonTable.Locales.ABILITY,
  ["abilityCharge"] = addonTable.Locales.ABILITY_CHARGE,
  ["cast"] = addonTable.Locales.CAST,
  ["swing"] = addonTable.Locales.SWING,
}

addonTable.Constants.BarClassResourceLabelMap = {
  ["runes"] = RUNES,
  ["runic-power"] = RUNIC_POWER,
  ["fury"] = FURY,
  ["pain"] = POWER_TYPE_PAIN,
  ["mana"] = MANA,
  ["rage"] = RAGE,
  ["astral-power"] = POWER_TYPE_LUNAR_POWER,
  ["combo-points"] = COMBO_POINTS,
  ["energy"] = ENERGY,
  ["essence"] = POWER_TYPE_ESSENCE,
  ["focus"] = FOCUS,
  ["arcane-charges"] = ARCANE_CHARGES,
  ["icicles"] = addonTable.Locales.ICICLES,
  ["chi"] = CHI,
  ["holy-power"] = HOLY_POWER,
  ["insanity"] = INSANITY,
  ["maelstrom"] = MAELSTROM,
  ["maelstrom-weapon"] = addonTable.Locales.MAELSTROM_WEAPON,
  ["soul-shards"] = SOUL_SHARDS,
  ["stagger"] = STAGGER,
  ["tip-of-the-spear"] = addonTable.Locales.TIP_OF_THE_SPEAR,
}

addonTable.Constants.IconResourceLabelMap = {
  ["aura"] = addonTable.Locales.AURA,
  ["auraMissing"] = addonTable.Locales.AURA_MISSING,
  ["ability"] = addonTable.Locales.ABILITY,
  ["item"] = addonTable.Locales.ITEM,
  ["equipment"] = addonTable.Locales.EQUIPMENT,
  ["weaponEnchant"] = addonTable.Locales.WEAPON_ENCHANT,
}

addonTable.Constants.BarSwingResourceMap = {
  ["main-hand"] = addonTable.Locales.MAIN_HAND,
  ["off-hand"] = addonTable.Locales.OFF_HAND,
  ["ranged"] = addonTable.Locales.RANGED,
}

addonTable.Constants.AurasFromItems = {
  -- Light's Potential
  [1236616] = {
    itemIDs = {
      [241309] = true,
      [241308] = true,
      [245897] = true,
      [245898] = true,
    },
    duration = 30,
    deathPersistent = false,
  },
  -- Light's Preservation
  [1235568] = {
    itemIDs = {
      [241287] = true,
      [241286] = true,
    },
    duration = 30,
    deathPersistent = false,
  },
  -- Shrouded in Void
  [1236551] = {
    itemIDs = {
      [241303] = 12, -- 12s
      [241302] = 18, -- 18s
    },
    duration = -1,
    deathPersistent = false,
  },
  -- Potion of Recklessness
  [1236994] = {
    itemIDs = {
      [241289] = true,
      [241288] = true,
    },
    duration = 30,
    deathPersistent = false,
  },
  -- Potion of Zealotry
  [1238443] = {
    itemIDs = {
      [245900] = true,
      [245901] = true,
      [241297] = true,
      [241296] = true,
    },
    duration = 30,
    deathPersistent = false,
  },
  -- Draught of Rampant Abandon
  [1236998] = {
    itemIDs = {
      [241293] = true,
      [241292] = true,
    },
    duration = 30,
    deathPersistent = false,
  },
  -- Enlightened
  [1236652] = {
    itemIDs = {
      [241339] = 6,
      [241338] = 13,
    },
    duration = -1,
    deathPersistent = false,
  }
}

addonTable.Constants.PushedItemIcons = {
  [538744] = true, -- Demonic Healthstone
  [538745] = true, -- Healthstone
}

if addonTable.Constants.IsRetail then
  addonTable.Constants.Totems = {
    --Shaman
    [2484] = 0, -- Earthbind
    [5394] = 0, -- Healing Stream
    [8143] = 0, -- Tremor
    [383013] = 0, -- Poison Cleansing
    [51485] = 0, -- Earthgrab
    [192058] = 0, -- Capacitor
    [192077] = 0, -- Wind Rush
    [98008] = 0, -- Spirit Link
    [108280] = 0, -- Healing Tide
    [444995] = 0, -- Surging
    [198103] = 0, -- Earth Elemental
    [188592] = 114050, -- Fire Elemental (Ascendance)
    [191717] = 191634, -- Storm Elemental (Stormkeeper)
    -- Warlock
    [1251781] = 0, -- Vilefiend (sequenced)
    [104316] = 0, -- Dreadstalkers
    [265187] = 0, -- Demonic Tyrant
    [205180] = 0, -- Darkglare
    [1122] = 0, -- Infernal
    -- Priest
    [34433] = 0, -- Shadowfiend
    -- Paladin
    [26573] = 0, -- Consecration
    -- Monk
    [132578] = 0, -- Invoke Niuzao, the Black Ox
    [325197] = 0, -- Invoke Chi-Ji the Red Crane
    [322118] = 0, -- Invoke Yu'lon the Jade Serpent
  }
  addonTable.Constants.WeaponOils = {}
  addonTable.Constants.Imbues = {}
elseif addonTable.Constants.IsForever then
  addonTable.Constants.Totems = {}
  addonTable.Constants.TotemsRankMapping = {}

  local function ImportTotemAbility(details)
    for _, spellID in pairs(details.spells) do
      addonTable.Constants.Totems[spellID] = 0
      addonTable.Constants.TotemsRankMapping[spellID] = details.spells
    end
  end

  local class = UnitClassBase("player")
  if class == "SHAMAN" then
    for _, details in ipairs(addonTable.Data.Spells.SHAMAN) do
      if details.name:match(" Totem$") then
        ImportTotemAbility(details)
      end
    end
  elseif class == "HUNTER" then
    for _, details in ipairs(addonTable.Data.Spells.HUNTER) do
      if details.name == "Summon Hawk" then
        ImportTotemAbility(details)
      end
    end
  end

  addonTable.Constants.WeaponOils = {
    -- Oils
    3829, 3824, 20749, 20750, 20748, 20747, 20744, 20746, 20745, 287979, 23123,
    -- Sharpening stones
    18262, 12404, 7964, 2871, 2863, 287980, 2862, 23122, 287978,
    -- Weightstone
    3241, 12643, 3240, 7965, 3239,
  }
  addonTable.Constants.Imbues = {}

  local function ImportImbue(details)
    table.insert(addonTable.Constants.Imbues, details.spells[#details.spells])
  end

  if class == "SHAMAN" then
    for _, details in ipairs(addonTable.Data.Spells.SHAMAN) do
      if details.name:match(" Weapon$") then
        ImportImbue(details)
      end
    end
  elseif class == "ROGUE" then
    for _, details in ipairs(addonTable.Data.Spells.ROGUE) do
      if details.name:match(" Poison$") then
        ImportImbue(details)
      end
    end
  elseif class == "WARLOCK" then
    for _, details in ipairs(addonTable.Data.Spells.WARLOCK) do
      if details.name == "Create Firestone" then
        ImportImbue(details)
      end
    end
  end
end

addonTable.Constants.TotemTalentOverrides = {
  [114050] = { -- Primal Fire Elemental
    totem = 188592,
    visual = 118291,
    talent = 117013,
    duration = 24,
  }
}

addonTable.Constants.TotemSequenceOverrides = {
  [104316] = 1251781,
}

addonTable.Constants.TotemSpells = {}
for key, value in pairs(addonTable.Constants.Totems) do
  if value == 0 then
    addonTable.Constants.TotemSpells[key] = true
  else
    addonTable.Constants.TotemSpells[value] = true
  end
end

addonTable.Constants.ProcTotems = {
  ["PRIEST"] = 34433,
  ["PALADIN"] = 26573,
}

addonTable.Constants.GlowsMap = {
  ["glow-pixel"] = "Cooli: Pixel",
  ["glow-marching-ants"] = "Cooli: Marching Ants",
  ["glow-flash"] = "Cooli: Flash",
  ["glow-static"] = "Cooli: Static Glow",
}

if addonTable.Constants.IsRetail then
  addonTable.Constants.AuraStackOverrides = {
    [190456] = 100, -- Warrior: Ignore Pain
    [182104] = 3, -- Paladin (Prot): Shining Light
    [1246769] = 20, -- Mage (Frost): Shatter
    [1242974] = 20, -- Mage (Arcane): Arcane Salvo
    [384452] = 20, -- Mage (Arcane): Arcane Salvo
    [12950] = 4, -- Warrior (Fury): Whirlwind
    [81340] = 2, -- Death Knight (Unholy): Sudden Doom
    [49530] = 2, -- Death Knight (Unholy): Sudden Doom
    [51128] = 2, -- Death Knight (Frost): Killing Machine
    [203981] = 6, -- Demon Hunter (Vengeance): Soul Shards
    [1227619] = 12, -- Demon Hunter (Devourer): Soul Shards
    [192081] = 20, -- Druid (Guardian): Ironfur
    [344179] = 10, -- Shaman (Enhancement): Maelstrom Weapon
    [54149] = 2, -- Paladin (Holy): Infusion of Light
  }
elseif addonTable.Constants.IsForever then
  addonTable.Constants.AuraStackOverrides = {
    [324] = 3, -- Shaman: Rank 1 Lightning Shield
    [325] = 3,
    [905] = 3,
    [945] = 3,
    [8134] = 3,
    [10431] = 3,
    [10432] = 3, -- Shaman: Rank 7 Lightning Shield
    [408505] = 5, -- Shaman: Maelstrom Weapon
    [408498] = 5, -- Shaman: Maelstrom Weapon
    [20925] = 4, -- Paladin: Holy Shield (1)
    [20927] = 4, -- Paladin: Holy Shield (2)
    [20928] = 4, -- Paladin: Holy Shield (3)
    [1239570] = 4, -- Paladin: Holy Shield (4)
  }
end

addonTable.Constants.ActionButtonsRemapping = {
  ElvUI = {
    ["ActionButton"] = "ElvUI_Bar1Button",
    ["MultiBarBottomLeftButton"] = "ElvUI_Bar6Button",
    ["MultiBarBottomRightButton"] = "ElvUI_Bar5Button",
    ["MultiBarRightButton"] = "ElvUI_Bar3Button",
    ["MultiBarLeftButton"] = "ElvUI_Bar4Button",
    ["MultiBar5Button"] = "ElvUI_Bar13Button",
  },
  Bartender4 = {
    ["ActionButton"] = "BT4Button",
    ["MultiBarBottomLeftButton"] = "BT4Button",
    ["MultiBarBottomRightButton"] = "BT4Button",
    ["MultiBarRightButton"] = "BT4Button",
    ["MultiBarLeftButton"] = "BT4Button",
    ["MultiBar5Button"] = "BT4Button",
  },
  Default = {
    ["ActionButton"] = "ActionButton",
    ["MultiBarBottomLeftButton"] = "MultiBarBottomLeftButton",
    ["MultiBarBottomRightButton"] = "MultiBarBottomRightButton",
    ["MultiBarRightButton"] = "MultiBarRightButton",
    ["MultiBarLeftButton"] = "MultiBarLeftButton",
    ["MultiBar5Button"] = "MultiBar5Button",
  }
}

addonTable.Constants.ActionButtons = {
  -- Blizzard defaults
  { widgetPrefix = "ActionButton", bindingPrefix = "ACTIONBUTTON%d", count = 12, start = 1},
  { widgetPrefix = "MultiBarBottomLeftButton", bindingPrefix = "MULTIACTIONBAR1BUTTON%d", count = 12, start = 61},
  { widgetPrefix = "MultiBarBottomRightButton", bindingPrefix = "MULTIACTIONBAR2BUTTON%d", count = 12, start = 49},
  { widgetPrefix = "MultiBarRightButton", bindingPrefix = "MULTIACTIONBAR3BUTTON%d", count = 12, start = 25},
  { widgetPrefix = "MultiBarLeftButton", bindingPrefix = "MULTIACTIONBAR4BUTTON%d", count = 12, start = 37},
  { widgetPrefix = "MultiBar5Button", bindingPrefix = "MULTIACTIONBAR5BUTTON%d", count = 12, start = 145},
  { widgetPrefix = nil, bindingPrefix = "MULTIACTIONBAR6BUTTON%d", count = 12, start = 157},
  { widgetPrefix = nil, bindingPrefix = "MULTIACTIONBAR7BUTTON%d", count = 12, start = 169},

  -- ElvUI extra bar
  { widgetPrefix = "ElvUI_Bar2Button", bindingPrefix = "ELVUIBAR2BUTTON%d", count = 12, start = 13},

  -- Bartender4 custom bindings
  { widgetPrefix = nil, bindingPrefix = "CLICK BT4Button%d:Keybind", count = 12, start = 1, noOffset = true},
  { widgetPrefix = nil, bindingPrefix = "CLICK BT4Button%d:Keybind", count = 12, start = 61, noOffset = true},
  { widgetPrefix = nil, bindingPrefix = "CLICK BT4Button%d:Keybind", count = 12, start = 49, noOffset = true},
  { widgetPrefix = nil, bindingPrefix = "CLICK BT4Button%d:Keybind", count = 12, start = 25, noOffset = true},
  { widgetPrefix = nil, bindingPrefix = "CLICK BT4Button%d:Keybind", count = 12, start = 37, noOffset = true},
  { widgetPrefix = nil, bindingPrefix = "CLICK BT4Button%d:Keybind", count = 12, start = 145, noOffset = true},
  { widgetPrefix = nil, bindingPrefix = "CLICK BT4Button%d:Keybind", count = 12, start = 157, noOffset = true},
  { widgetPrefix = nil, bindingPrefix = "CLICK BT4Button%d:Keybind", count = 12, start = 169, noOffset = true},
}
addonTable.Constants.BonusActionButtons = {
  { widgetPrefix = "ActionButton", bindingPrefix = "ACTIONBUTTON%d", count = 12, start = 73}, -- Bonus bars
  { widgetPrefix = "ActionButton", bindingPrefix = "ACTIONBUTTON%d", count = 12, start = 85}, -- Bonus bars
  { widgetPrefix = "ActionButton", bindingPrefix = "ACTIONBUTTON%d", count = 12, start = 97}, -- Bonus bars
  { widgetPrefix = "ActionButton", bindingPrefix = "ACTIONBUTTON%d", count = 12, start = 109}, -- Bonus bars
  { widgetPrefix = "ActionButton", bindingPrefix = "ACTIONBUTTON%d", count = 12, start = 121},
}
