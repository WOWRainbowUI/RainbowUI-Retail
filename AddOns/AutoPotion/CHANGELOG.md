# Auto Potion

## [4.2.1](https://github.com/ollidiemaus/AutoPotion/tree/4.2.1) (2026-11-30)
[Full Changelog](https://github.com/ollidiemaus/AutoPotion/compare/4.2.0...4.2.1) [Previous Releases](https://github.com/ollidiemaus/AutoPotion/releases)

- AutoPotion: optional Discolored potions on Forever (#192)  
    * AutoPotion: optional Discolored potions on Forever (#191)  
    A "Discolored Potions" box on the AutoPotion page, Forever only, off by  
    default. Ticked, the six Discolored Healing Potions go after every regular  
    health potion, the best one first; "Weakest Potion First" turns them around  
    on their own, so they still come last. Zone-locked items and battleground  
    draughts still go first.  
    Their exclusion is gone from scripts/missing\_skip.json.  
    * Discolored potions: clearer name, battleground draught test  
    ham.discolored -> ham.discoloredHealingPotion, and a test that a  
    battleground draught still goes first with the box ticked.  
- Glossary: discolored potion  
- Update zhCN.lua (#190)  