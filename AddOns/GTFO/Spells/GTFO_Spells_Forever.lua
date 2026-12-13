--------------------------------------------------------------------------
-- GTFO_Spells_Forever.lua 
--------------------------------------------------------------------------
--[[
GTFO Spell List - WoW: Forever
]]--

if (GTFO.ForeverMode) then


--- *******************
--- * Forever (World) *
--- *******************

GTFO.SpellID["18399"] = {
  --desc = "Flamestrike";
  map = 0; -- Global
  mapTrivial = true;
  instanceTrivial = true;
  sound = 1;
};

GTFO.SpellID["1300329"] = {
  --desc = "Blizzard";
  map = 0; -- Global
  sound = 1;
  mapTrivial = true;
  instanceTrivial = true;
};

GTFO.SpellID["1301404"] = {
  --desc = "Lightning Cloud";
  map = 0; -- Global
  mapTrivial = true;
  instanceTrivial = true;
  sound = 1;
};


--- *****************
--- * Forever (PvP) *
--- *****************

GTFO.SpellID["26573"] = {
  --desc = "Consecration (PvP - Paladin)";
  map = 0; -- Global
  sound = 2;
};

GTFO.SpellID["2120"] = {
  --desc = "Flamestrike (PvP - Mage)";
  map = 0; -- Global
  sound = 2;
};

GTFO.SpellID["10"] = {
  --desc = "Blizzard (PvP - Mage)";
  map = 0; -- Global
  sound = 2;
};

GTFO.SpellID["5740"] = {
  --desc = "Rain of Fire (PvP - Warlock)";
  map = 0; -- Global
  sound = 2;
};

GTFO.SpellID["5857"] = {
  --desc = "Hellfire Effect (PvP - Warlock)";
  map = 0; -- Global
  sound = 2;
  ignoreSelfInflicted = true;
  test = true; -- Verify self-inflicted Hellfire damage does not cause alerts
};

GTFO.SpellID["16914"] = {
  --desc = "Hurricane (PvP - Druid)";
  map = 0; -- Global
  sound = 2;
};

GTFO.SpellID["8187"] = {
  --desc = "Magma Totem (PvP - Shaman)";
  map = 0; -- Global
  sound = 2;
};

GTFO.SpellID["8349"] = {
  --desc = "Fire Nova (PvP - Shaman)";
  map = 0; -- Global
  sound = 2;
};

GTFO.SpellID["13812"] = {
  --desc = "Explosive Trap (PvP - Hunter)";
  map = 0; -- Global
  sound = 2;
};

--- *************************
--- * Blackrock Spire (229) *
--- *************************

GTFO.SpellID["16805"] = {
  --desc = "Conflagration (General Drakkisath)";
  instance = 229;
  encounter = 3069;
  sound = 4;
};

--- *******************
--- * Gnomeregan (90) *
--- *******************

GTFO.SpellID["10341"] = {
  --desc = "Radiation Cloud (Irradiated Slime)";
  instance = 90;
  sound = 1;
};

--- ******************
--- * Maraudon (349) *
--- ******************

GTFO.SpellID["21070"] = {
  --desc = "Noxious Cloud (Noxious Slime)";
  instance = 349;
  sound = 1;
};

--- ***************************
--- * Scarlet Monastery (189) *
--- ***************************

GTFO.SpellID["8814"] = {
  --desc = "Flame Spike (Bloodmage Thalnos)";
  instance = 189;
  encounter = 2779;
  sound = 1;
};

--- *********************
--- * Scholomance (289) *
--- *********************

GTFO.SpellID["17742"] = {
  --desc = "Cloud of Disease (Diseased Ghoul)";
  instance = 289;
  sound = 1;
};

--- ************************
--- * Shadowfang Keep (33) *
--- ************************

GTFO.SpellID["1314281"] = {
  --desc = "Flamestrike";
  instance = 33;
  sound = 1;
};

--- ********************
--- * Stratholme (329) *
--- ********************

GTFO.SpellID["8364"] = {
  --desc = "Blizzard (Skeletal Guardian)";
  instance = 329;
  sound = 1;
};

--- ***********************
--- * Sunken Temple (109) *
--- ***********************

GTFO.SpellID["12468"] = {
  --desc = "Flamestrike (Jammal'an the Prophet)";
  instance = 109;
  encounter = 3589;
  sound = 1;
};

--- ***************************
--- * The Barrow Deeps (3052) *
--- ***************************

GTFO.SpellID["1295490"] = {
  --desc = "Putrescent Aura (Fungal Abomination)";
  instance = 3052;
  sound = 2;
  tankSound = 0;
};

GTFO.SpellID["1305338"] = {
  --desc = "Snowdrift (Chillhowl)";
  instance = 3052;
  encounter = 3491;
  sound = 1;
};


GTFO.SpellID["1306262"] = {
  --desc = "Unstable Amethyst (Amethrax)";
  instance = 3052;
  encounter = 3484;
  sound = 1;
};

GTFO.SpellID["1297904"] = {
  --desc = "Overflowing Mana (Del'lynar Songwood)";
  instance = 3052;
  encounter = 3487;
  sound = 1;
  test = true; -- Verify the player gains this aura on entering a pool and loses it on exit
};

--[=[
TODO: Need to test if FF alerts would even work
GTFO.SpellID["1295651"] = {
  --desc = "Runic Tempest (Del'lynar Songwood)";
  instance = 3052;
  encounter = 3487;
  sound = 4;
  test = true; -- Verify this aura applies only to the rune carrier and triggers the warning
};
]=]

--- ***********************
--- * Hyjal Summit (2981) *
--- ***********************

GTFO.SpellID["1323243"] = {
  --desc = "Rain of Arrows (Blackthorne Ranger)";
  instance = 2981;
  sound = 1;
};

GTFO.SpellID["1313148"] = {
  --desc = "Fel Fire (Vaelorian)";
  instance = 2981;
  encounter = 3339;
  sound = 1;
};

GTFO.SpellID["1291383"] = {
  --desc = "Arcane Bloom (Astraea)";
  instance = 2981;
  encounter = 3339;
  sound = 1;
};

GTFO.SpellID["1272606"] = {
  --desc = "Rain of Arrows (Sylvestris Dusksong)";
  instance = 2981;
  encounter = 3340;
  sound = 1;
};

GTFO.SpellID["1294914"] = {
  --desc = "Umbral Collapse (Umbral Void)";
  instance = 2981;
  encounter = 3341;
  sound = 1;
};

GTFO.SpellID["1271414"] = {
  --desc = "Collapsing Star (Anara Chillwind)";
  instance = 2981;
  encounter = 3341;
  sound = 1;
  test = true; -- Check whether brief contact after a successful dispel causes excessive alerts
};

GTFO.SpellID["1300821"] = {
  --desc = "Lucent Beam (Huntress Aelandra and Huntress Sylandris)";
  instance = 2981;
  encounter = 3342;
  sound = 1;
};

GTFO.SpellID["1294444"] = {
  --desc = "Freezing Trap (Tracker Stillwind)";
  instance = 2981;
  encounter = 3343;
  sound = 1;
  test = true; -- Verify ice alerts remain useful during Howling Wind and brief crossings
};

GTFO.SpellID["1263738"] = {
  --desc = "Rotting Spit (Gharalis the Abyssal)";
  instance = 2981;
  encounter = 3345;
  sound = 1;
};

GTFO.SpellID["1328846"] = {
  --desc = "Boiling Water (Gharalis the Abyssal)";
  instance = 2981;
  encounter = 3345;
  sound = 1;
  test = true; -- Verify the self-applied buff alerts without excessive repeats during brief water contact
};

GTFO.SpellID["1289433"] = {
  --desc = "Shadow Vent (Kathris the Haunted)";
  instance = 2981;
  encounter = 3346;
  sound = 1;
  test = true; -- Verify moving out removes the aura and stops the damage
};

GTFO.SpellID["1289130"] = {
  --desc = "Hurricane (Elder Sendariel)";
  instance = 2981;
  encounter = 3347;
  sound = 1;
};

GTFO.SpellID["1335345"] = {
  --desc = "Arcane Weakness (Lady Starsong)";
  instance = 2981;
  encounter = 3347;
  sound = 1;
};

GTFO.SpellID["1269532"] = {
  --desc = "Assimilation (The Wild King)";
  instance = 2981;
  encounter = 3349;
  sound = 1;
};

--[=[
TODO: Need to test if FF alerts would even work

GTFO.SpellID["1289531"] = {
  --desc = "Blooming Rot (Rotting Keeper)";
  instance = 2981;
  sound = 4;
  test = true; -- Verify carriers have time to separate before further spread
};

GTFO.SpellID["1289532"] = {
  --desc = "Blooming Rot";
  instance = 2981;
  sound = 4;
  test = true; -- Verify secondary carriers benefit from a separate warning
};

GTFO.SpellID["1250387"] = {
  --desc = "Heaven's Wrath (Bandalar, Summit Guardian)";
  instance = 2981;
  encounter = 3337;
  sound = 4;
};

GTFO.SpellID["1290793"] = {
  --desc = "Chaos Brand (Vaelorian)";
  instance = 2981;
  encounter = 3339;
  sound = 4;
};

GTFO.SpellID["1290729"] = {
  --desc = "Fel Kindling (Vaelorian)";
  instance = 2981;
  encounter = 3339;
  sound = 4;
};

GTFO.SpellID["1313330"] = {
  --desc = "Arcane Bloom (Astraea)";
  instance = 2981;
  encounter = 3339;
  sound = 4;
};

GTFO.SpellID["1270650"] = {
  --desc = "Lunar Fire (Anara Chillwind)";
  instance = 2981;
  encounter = 3341;
  sound = 4;
};

GTFO.SpellID["1270651"] = {
  --desc = "Umbral Fire (Anara Chillwind)";
  instance = 2981;
  encounter = 3341;
  sound = 4;
};

GTFO.SpellID["1298627"] = {
  --desc = "Reeking Miasma (Gharalis the Abyssal)";
  instance = 2981;
  encounter = 3345;
  sound = 4;
};

GTFO.SpellID["1269555"] = {
  --desc = "Soul Rip (Kathris the Haunted)";
  instance = 2981;
  encounter = 3346;
  sound = 4;
};

GTFO.SpellID["1286298"] = {
  --desc = "Soul Rip (Kathris the Haunted)";
  instance = 2981;
  encounter = 3346;
  sound = 4;
};

GTFO.SpellID["1286299"] = {
  --desc = "Soul Rip (Kathris the Haunted)";
  instance = 2981;
  encounter = 3346;
  sound = 4;
};
]=]


end
