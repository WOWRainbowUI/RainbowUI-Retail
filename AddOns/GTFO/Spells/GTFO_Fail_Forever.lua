--------------------------------------------------------------------------
-- GTFO_Fail_Forever.lua 
--------------------------------------------------------------------------
--[[
GTFO Fail List - WoW: Forever
]]--

if (GTFO.ForeverMode) then


--- *******************
--- * Forever (World) *
--- *******************

GTFO.SpellID["40505"] = {
  --desc = "Cleave";
  instances = {
    389, -- Ragefire Chasm
    2999, -- Ruins of Lordaeron
  };
  sound = 3;
  tankSound = 0;
  instanceTrivial = true;
};

--- *****************
--- * Forever (PvP) *
--- *****************

GTFO.SpellID["3355"] = {
  --desc = "Freezing Trap Effect (PvP - Hunter)";
  map = 0; -- Global
  sound = 3;
  applicationOnly = true;
};


GTFO.SpellID["13797"] = {
  --desc = "Immolation Trap (PvP - Hunter)";
  map = 0; -- Global
  sound = 3;
  applicationOnly = true;
};

--- *****************************
--- * The Hall of Thanes (3065) *
--- *****************************

GTFO.SpellID["1294260"] = {
  --desc = "Throw Dynamite (Dark Iron Engineer)";
  instance = 3065;
  sound = 3;
};

--- ***********************
--- * Onyxia's Lair (249) *
--- ***********************

GTFO.SpellID["1298428"] = {
  --desc = "Blast Nova (Onyxian Lair Guard)";
  instance = 249;
  encounter = 1084;
  sound = 3;
};

GTFO.SpellID["1298438"] = {
  --desc = "Ignite Weapon (Onyxian Lair Guard)";
  instance = 249;
  encounter = 1084;
  sound = 3;
  tankSound = 0;
};

GTFO.SpellID["1297589"] = {
  --desc = "Engulfing Flames (Onyxia)";
  instance = 249;
  encounter = 1084;
  sound = 3;
  applicationOnly = true;
};

GTFO.SpellID["15847"] = {
  --desc = "Tail Sweep (Onyxia)";
  instance = 249;
  encounter = 1084;
  sound = 3;
};

GTFO.SpellID["18435"] = {
  --desc = "Flame Breath (Onyxia)";
  instance = 249;
  encounter = 1084;
  sound = 3;
  tankSound = 0;
};

GTFO.SpellID["18500"] = {
  --desc = "Wing Buffet (Onyxia)";
  instance = 249;
  encounter = 1084;
  sound = 3;
  tankSound = 0;
};

GTFO.SpellID["1297431"] = {
  --desc = "Lava Eruption (Onyxia)";
  instance = 249;
  encounter = 1084;
  sound = 3;
  negatingDebuffSpellID = 22686; -- Bellowing Roar
  test = true; -- Negating debuff doesn't work in Forever for now
};

--- ***********************
--- * Hyjal Summit (2981) *
--- ***********************

GTFO.SpellID["1289941"] = {
  --desc = "Cyclonic Winds (Elder Minderel)";
  instance = 2981;
  encounter = 3342;
  sound = 3;
  applicationOnly = true;
};

GTFO.SpellID["1294353"] = {
  --desc = "Freezing Trap (Tracker Stillwind)";
  instance = 2981;
  encounter = 3343;
  sound = 3;
  applicationOnly = true;
};

GTFO.SpellID["1258572"] = {
  --desc = "Rotting Breath (Ancient of Decay)";
  instance = 2981;
  encounter = 3344;
  sound = 3;
  tankSound = 0;
  stackSound = 3;
  tankStackSound = 0;
};

GTFO.SpellID["1315237"] = {
  --desc = "Breath of Decay (Nythus the Dreambound)";
  instance = 2981;
  encounter = 3348;
  sound = 3;
  tankSound = 0;
  applicationOnly = true;
  test = true; -- Verify non-tanks can consistently avoid the breath by staying out of its frontal area
};

GTFO.SpellID["1269877"] = {
  --desc = "Savage Slam (The Wild King)";
  instance = 2981;
  encounter = 3349;
  sound = 3;
  applicationOnly = true;
};

--- ***************************
--- * The Barrow Deeps (3052) *
--- ***************************

GTFO.SpellID["1300403"] = {
  --desc = "Shockwave (Crystal Revenant)";
   instances = {
    3052, -- The Barrow Deeps (Crystal Revenant)
    509, -- Ruins of Ahn'Qiraj (Captain Xurrem) -- from Classic, untested in Forever
  };
  sound = 3;
  tankSound = 0;
  applicationOnly = true;
};

GTFO.SpellID["1303673"] = {
  --desc = "Jagged Wounds (Amethrax)";
  instance = 3052;
  encounter = 3484;
  sound = 3;
  tankSound = 0;
  stackSound = 3;
  tankStackSound = 0;
  applicationOnly = true;
};

end
