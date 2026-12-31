# Auto Potion

## [4.3.0](https://github.com/ollidiemaus/AutoPotion/tree/4.3.0) (2026-12-30)
[Full Changelog](https://github.com/ollidiemaus/AutoPotion/compare/4.2.5...4.3.0) [Previous Releases](https://github.com/ollidiemaus/AutoPotion/releases)

- AutoBandage: follow Rapid Regeneration's cooldown (Forever) (#206)  
    * Mana gem tooltip: the macro goes back to the gem when combat ends, not when it starts  
    A castsequence with reset=combat starts over only when combat ends.  
    * AutoBandage: follow Rapid Regeneration's cooldown (Forever)  
    Outside combat the macro casts the spell while it's ready and uses the best bandage while it isn't.  
    The castsequence it was got stuck on the spell whenever it started over during the cooldown. In  
    combat, where the macro can't change, a castsequence goes from the spell to the bandage.  
    The switch to the bandage waits for the end of the channel, so a second press doesn't cut the heal  
    off. A fight that starts during the channel gets the bandage at once: the macro would be stuck on  
    the spell until the fight ends.  
    Fixes #198  
- Older expansions' food and drink on Retail for leveling (#205)  
    * Add older expansions' food and drink on Retail for leveling (#202)  
    AutoFood, AutoDrink and AutoFoodDrink on Retail only knew Midnight's food, so a  
    leveling character's older food was never used. The Retail lists now also hold the  
    plain and dual-restore food and drink of Classic to The War Within, below the current  
    expansion's items (Weakest first: between the conjured and the current ones).  
    - The older lists are built from client data, a block per expansion. wago\_check.py  
      checks each block's expansion, grouping and order, and reads the scaling  
      coefficients that most older drinks keep on their dummy aura.  
    - Only the older items the bags hold join a list, found by one look at the bags per  
      update, so a bag change costs about what it did before.  
    - missing\_skip.json records what stays out on Retail, with the reason per group.  
    * Older food on Retail: order by level what can't be compared, and review fixes  
    Shares and coefficients of one expansion (and The War Within's two coefficient scales)  
    now go by required level as far as the order by strength allows. Before, one low-level  
    group could hold back many higher-level ones.  
    The fake client defines NUM\_TOTAL\_EQUIPPED\_BAG\_SLOTS only where the real one does.  
- Glossary: a sequence resets when combat ends or the player dies, not when combat starts  
- AutoDrink: Winter Veil Eggnog and Harvest Nectar on every non-Retail flavor (#203)  
    * AutoDrink: Winter Veil Eggnog and Harvest Nectar on every non-Retail flavor (#201)  
    Both restore 60% of maximum mana, a share that can't be sorted among the flat  
    amounts, so they go last on the drink list: used when no other drink is left.  
    * Forever: health amounts of Blessed Sunfruit and Essence Mango  
    Client build 71619 has them at 2419.2 and 3186 health. Essence Mango now  
    restores more than Enriched Manna Biscuit, so it goes ahead of it.  
- Glossary: older food on Retail and its place in Weakest food first  
- Fix nil call to C\_SkillInfo.GetNumSkillLines on Classic Era (#200)  
    * Fix nil call to C\_SkillInfo.GetNumSkillLines on Classic Era  
    Classic Era has C\_SkillInfo.GetSkillLineInfoByID but not  
    C\_SkillInfo.GetNumSkillLines, so readFirstAidRank took the Forever  
    branch and errored on every call. Check for both functions so Era  
    falls through to the GetSkillLineInfo branch.  
    Fixes #199  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
    * Tests: Classic Era's partial C\_SkillInfo in the fake client (#199)  
    ---------  
    Co-authored-by: Claude Opus 5.5 <noreply@anthropic.com>  
    Co-authored-by: Oliver Maus <ollidiemaus@googlemail.com>  
- Update zhCN.lua (#197)  