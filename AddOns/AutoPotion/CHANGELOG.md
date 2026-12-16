# Auto Potion

## [4.2.3](https://github.com/ollidiemaus/AutoPotion/tree/4.2.3) (2026-12-15)
[Full Changelog](https://github.com/ollidiemaus/AutoPotion/compare/4.2.2...4.2.3) [Previous Releases](https://github.com/ollidiemaus/AutoPotion/releases)

- Update for 12.2.0 and WoW Forever build 71427 (#194)  
    * Update interface versions for 12.2.0  
    * Add Transcendent Silvermoon Health Potion and new food of patch 12.2.0  
    * WoW Forever: health amounts of client build 71427  
    * Tests: refresh the event lists and fix their version line  
- Forever: healing amounts of client build 71346 (#193)  
    The build raised health potions, bandages, food and drink by about a  
    quarter, but not healthstones, mana potions or Tessa's Tonic.  
    - Record the new food and drink amounts and reorder the entries whose  
      rank changed  
    - Tessa's Tonic ranks below the Superior potions, no longer level with them  
    - Goblin Deviled Clams only give Stamina on Forever  
    - wago\_check.py knows Forever's armor aura (674)  