# Auto Potion

## [4.3.1](https://github.com/ollidiemaus/AutoPotion/tree/4.3.1) (2027-01-01)
[Full Changelog](https://github.com/ollidiemaus/AutoPotion/compare/4.3.0...4.3.1) [Previous Releases](https://github.com/ollidiemaus/AutoPotion/releases)

- AutoManaPotion: worn mana items (Robe of the Archmage) and the gem/rune cooldown (#207)  
    * AutoManaPotion: no demonic rune while the macro uses a mana gem  
    On Classic Era, TBC and Forever mana gems and demonic runes share a cooldown  
    (spell category 1153), so after the gem the cast sequence got stuck on the  
    rune for up to two minutes. The rune is now left out there while a mana gem  
    is in the macro. Wrath, Cata and Mists give the gems a cooldown of their own  
    and keep both.  
    * AutoManaPotion: use worn mana items like Robe of the Archmage  
    A new "Use worn mana items" box, off by default, adds a /use line for each  
    piece of worn gear that restores mana on use (Robe of the Archmage, Warmth of  
    Forgiveness, Mar'li's Eye, TBC's figurines, ...) on Classic Era, TBC and  
    Forever. The lines are apart from the cast sequence, so an item on cooldown  
    never holds up the mana gem or potion. Gear in the bags is never used, as  
    /use would put it on.  
- Glossary: Worn mana item, and the cooldown demonic runes share with mana gems  
