local addonTable = select(2, ...)
local class = "ROGUE"
if UnitClassBase("player") ~= class then
    return
end
addonTable.Data.Spells[class] = {
  [1] = {
    ['spells'] = {
      [1] = 53,
      [2] = 2589,
      [3] = 2590,
      [4] = 2591,
      [5] = 8721,
      [6] = 11279,
      [7] = 11280,
      [8] = 11281
    },
    ['name'] = 'Backstab',
    ['isRanked'] = true
  },
  [2] = {
    ['spells'] = {
      [1] = 1776,
      [2] = 1777,
      [3] = 8629,
      [4] = 11285,
      [5] = 11286
    },
    ['name'] = 'Gouge',
    ['isRanked'] = true
  },
  [3] = {
    ['spells'] = {
      [1] = 1752,
      [2] = 1757,
      [3] = 1758,
      [4] = 1759,
      [5] = 1760,
      [6] = 8621,
      [7] = 11293,
      [8] = 11294
    },
    ['name'] = 'Sinister Strike',
    ['isRanked'] = true
  },
  [4] = {
    ['spells'] = {
      [1] = 921
    },
    ['name'] = 'Pick Pocket',
    ['isRanked'] = false
  },
  [5] = {
    ['auraTag'] = 'ABILITYANDAURA',
    ['spells'] = {
      [1] = 1784,
      [2] = 1785,
      [3] = 1786,
      [4] = 1787
    },
    ['name'] = 'Stealth',
    ['isRanked'] = true
  },
  [6] = {
    ['spells'] = {
      [1] = 2098,
      [2] = 6760,
      [3] = 6761,
      [4] = 6762,
      [5] = 8623,
      [6] = 8624,
      [7] = 11299,
      [8] = 11300
    },
    ['name'] = 'Eviscerate',
    ['isRanked'] = true
  },
  [7] = {
    ['auraTag'] = 'ABILITYANDAURA',
    ['spells'] = {
      [1] = 5277
    },
    ['name'] = 'Evasion',
    ['isRanked'] = false
  },
  [8] = {
    ['spells'] = {
      [1] = 674
    },
    ['name'] = 'Dual Wield',
    ['isRanked'] = false
  },
  [9] = {
    ['spells'] = {
      [1] = 6770,
      [2] = 2070,
      [3] = 11297
    },
    ['name'] = 'Sap',
    ['isRanked'] = true
  },
  [10] = {
    ['auraTag'] = 'ABILITYANDAURA',
    ['spells'] = {
      [1] = 5171,
      [2] = 6774
    },
    ['name'] = 'Slice and Dice',
    ['isRanked'] = true
  },
  [11] = {
    ['auraTag'] = 'ABILITYANDAURA',
    ['spells'] = {
      [1] = 2983,
      [2] = 8696,
      [3] = 11305
    },
    ['name'] = 'Sprint',
    ['isRanked'] = true
  },
  [12] = {
    ['spells'] = {
      [1] = 1766,
      [2] = 1767,
      [3] = 1768,
      [4] = 1769
    },
    ['name'] = 'Kick',
    ['isRanked'] = true
  },
  [13] = {
    ['spells'] = {
      [1] = 3127
    },
    ['name'] = 'Parry',
    ['isRanked'] = false
  },
  [14] = {
    ['auraTag'] = 'ABILITYANDAURA',
    ['spells'] = {
      [1] = 8647,
      [2] = 8649,
      [3] = 8650,
      [4] = 11197,
      [5] = 11198
    },
    ['name'] = 'Expose Armor',
    ['isRanked'] = true
  },
  [15] = {
    ['auraTag'] = 'ABILITYANDAURA',
    ['spells'] = {
      [1] = 703,
      [2] = 8631,
      [3] = 8632,
      [4] = 8633,
      [5] = 11289,
      [6] = 11290
    },
    ['name'] = 'Garrote',
    ['isRanked'] = true
  },
  [16] = {
    ['auraTag'] = 'ABILITYANDAURA',
    ['spells'] = {
      [1] = 1966,
      [2] = 6768,
      [3] = 8637,
      [4] = 11303,
      [5] = 25302
    },
    ['name'] = 'Feint',
    ['isRanked'] = true
  },
  [17] = {
    ['spells'] = {
      [1] = 1804
    },
    ['name'] = 'Pick Lock',
    ['isRanked'] = false
  },
  [18] = {
    ['spells'] = {
      [1] = 8676,
      [2] = 8724,
      [3] = 8725,
      [4] = 11267,
      [5] = 11268,
      [6] = 11269
    },
    ['name'] = 'Ambush',
    ['isRanked'] = true
  },
  [19] = {
    ['spells'] = {
      [1] = 1328825
    },
    ['name'] = 'Poised',
    ['isRanked'] = false
  },
  [20] = {
    ['spells'] = {
      [1] = 3420,
      [2] = 3421
    },
    ['name'] = 'Crippling Poison',
    ['isRanked'] = true
  },
  [21] = {
    ['auraTag'] = 'ABILITYANDAURA',
    ['spells'] = {
      [1] = 1943,
      [2] = 8639,
      [3] = 8640,
      [4] = 11273,
      [5] = 11274,
      [6] = 11275
    },
    ['name'] = 'Rupture',
    ['isRanked'] = true
  },
  [22] = {
    ['auraTag'] = 'ABILITYANDAURA',
    ['spells'] = {
      [1] = 1725
    },
    ['name'] = 'Distract',
    ['isRanked'] = false
  },
  [23] = {
    ['spells'] = {
      [1] = 1856,
      [2] = 1857
    },
    ['name'] = 'Vanish',
    ['isRanked'] = true
  },
  [24] = {
    ['spells'] = {
      [1] = 2836
    },
    ['name'] = 'Detect Traps',
    ['isRanked'] = false
  },
  [25] = {
    ['spells'] = {
      [1] = 5763,
      [2] = 8694,
      [3] = 11400
    },
    ['name'] = 'Mind-numbing Poison',
    ['isRanked'] = true
  },
  [26] = {
    ['spells'] = {
      [1] = 1329283,
      [2] = 1329549
    },
    ['name'] = 'Shank',
    ['isRanked'] = true
  },
  [27] = {
    ['auraTag'] = 'ABILITYANDAURA',
    ['spells'] = {
      [1] = 1833
    },
    ['name'] = 'Cheap Shot',
    ['isRanked'] = false
  },
  [28] = {
    ['spells'] = {
      [1] = 8681,
      [2] = 8687,
      [3] = 8691,
      [4] = 11341,
      [5] = 11342,
      [6] = 11343
    },
    ['name'] = 'Instant Poison',
    ['isRanked'] = true
  },
  [29] = {
    ['spells'] = {
      [1] = 2835,
      [2] = 2837,
      [3] = 11357,
      [4] = 11358
    },
    ['name'] = 'Deadly Poison',
    ['isRanked'] = true
  },
  [30] = {
    ['spells'] = {
      [1] = 1842
    },
    ['name'] = 'Disarm Trap',
    ['isRanked'] = false
  },
  [31] = {
    ['spells'] = {
      [1] = 408,
      [2] = 8643
    },
    ['name'] = 'Kidney Shot',
    ['isRanked'] = true
  },
  [32] = {
    ['spells'] = {
      [1] = 13220,
      [2] = 13228,
      [3] = 13229,
      [4] = 13230
    },
    ['name'] = 'Wound Poison',
    ['isRanked'] = true
  },
  [33] = {
    ['auraTag'] = 'ABILITYANDAURA',
    ['spells'] = {
      [1] = 2094
    },
    ['name'] = 'Blind',
    ['isRanked'] = false
  },
  [34] = {
    ['spells'] = {
      [1] = 6510
    },
    ['name'] = 'Blinding Powder',
    ['isRanked'] = false
  },
  [35] = {
    ['spells'] = {
      [1] = 1860
    },
    ['name'] = 'Safe Fall',
    ['isRanked'] = false
  },
  [36] = {
    ['auraTag'] = 'ABILITYANDAURA',
    ['spells'] = {
      [1] = 1316709,
      [2] = 1325756,
      [3] = 1325757,
      [4] = 1325758
    },
    ['name'] = 'Death Mark',
    ['isRanked'] = true
  },
  [37] = {
    ['spells'] = {
      [1] = 399956,
      [2] = 1241582,
      [3] = 1241584
    },
    ['name'] = 'Mutilate',
    ['isRanked'] = true
  },
  [38] = {
    ['auraTag'] = 'ABILITYANDAURA',
    ['spells'] = {
      [1] = 14177
    },
    ['name'] = 'Cold Blood',
    ['isRanked'] = false
  },
  [39] = {
    ['auraTag'] = 'ABILITYANDAURA',
    ['spells'] = {
      [1] = 13750
    },
    ['name'] = 'Adrenaline Rush',
    ['isRanked'] = false
  },
  [40] = {
    ['auraTag'] = 'ABILITYANDAURA',
    ['spells'] = {
      [1] = 13877
    },
    ['name'] = 'Blade Flurry',
    ['isRanked'] = false
  },
  [41] = {
    ['auraTag'] = 'ABILITYANDAURA',
    ['spells'] = {
      [1] = 14251
    },
    ['name'] = 'Riposte',
    ['isRanked'] = false
  },
  [42] = {
    ['spells'] = {
      [1] = 14183
    },
    ['name'] = 'Premeditation',
    ['isRanked'] = false
  },
  [43] = {
    ['spells'] = {
      [1] = 14185
    },
    ['name'] = 'Preparation',
    ['isRanked'] = false
  },
  [44] = {
    ['auraTag'] = 'ABILITYANDAURA',
    ['spells'] = {
      [1] = 16511
    },
    ['name'] = 'Hemorrhage',
    ['isRanked'] = false
  },
  [45] = {
    ['auraTag'] = 'ABILITYANDAURA',
    ['spells'] = {
      [1] = 14278
    },
    ['name'] = 'Ghostly Strike',
    ['isRanked'] = false
  },
  [46] = {
    ['auraTag'] = 'HELPAURA',
    ['spells'] = {
      [1] = 1324485
    },
    ['name'] = 'Silenced - Kick',
    ['isRanked'] = false
  },
  [47] = {
    ['auraTag'] = 'HARMAURA',
    ['spells'] = {
      [1] = 18425
    },
    ['name'] = 'Silenced - Kick',
    ['isRanked'] = false
  },
  [48] = {
    ['auraTag'] = 'HELPAURA',
    ['spells'] = {
      [1] = 1324477
    },
    ['name'] = 'Blind',
    ['isRanked'] = false
  },
  [49] = {
    ['auraTag'] = 'HELPAURA',
    ['spells'] = {
      [1] = 14143
    },
    ['name'] = 'Remorseless',
    ['isRanked'] = false
  },
  [50] = {
    ['auraTag'] = 'HELPAURA',
    ['spells'] = {
      [1] = 14144
    },
    ['name'] = 'Remorseless Attacks',
    ['isRanked'] = false
  },
  [51] = {
    ['auraTag'] = 'HELPAURA',
    ['spells'] = {
      [1] = 1310703
    },
    ['name'] = 'Venom',
    ['isRanked'] = false
  },
  [52] = {
    ['auraTag'] = 'HELPAURA',
    ['spells'] = {
      [1] = 1324481
    },
    ['name'] = 'Gouge',
    ['isRanked'] = false
  },
  [53] = {
    ['auraTag'] = 'HELPAURA',
    ['spells'] = {
      [1] = 11327,
      [2] = 1857
    },
    ['name'] = 'Vanish',
    ['isRanked'] = true
  },
  [54] = {
    ['auraTag'] = 'HELPAURA',
    ['spells'] = {
      [1] = 1324482,
      [2] = 1324483,
      [3] = 1324484
    },
    ['name'] = 'Sap',
    ['isRanked'] = false
  },
  [55] = {
    ['auraTag'] = 'HELPAURA',
    ['spells'] = {
      [1] = 1324474,
      [2] = 1324475
    },
    ['name'] = 'Kidney Shot',
    ['isRanked'] = false
  },
  [56] = {
    ['auraTag'] = 'HELPAURA',
    ['spells'] = {
      [1] = 1329326
    },
    ['name'] = 'Ghostly Strike',
    ['isRanked'] = false
  },
}
