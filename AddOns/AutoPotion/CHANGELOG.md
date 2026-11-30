# Auto Potion

## [4.2.0](https://github.com/ollidiemaus/AutoPotion/tree/4.2.0) (2026-11-29)
[Full Changelog](https://github.com/ollidiemaus/AutoPotion/compare/4.1.3...4.2.0) [Previous Releases](https://github.com/ollidiemaus/AutoPotion/releases)

- AutoFoodDrink: one macro that eats and drinks (#188) (#189)  
    * AutoFoodDrink: one macro that eats and drinks (#188)  
    A new, opt-in food-and-drink macro. Ticking "Create the AutoFoodDrink  
    macro" on the new AutoFoodDrink page creates it: one /use of the best  
    food, then one of the best drink, a dual-restore item that is both used  
    once, a missing side left out. Unticking it deletes the macro on the  
    next rebuild outside combat, after a reload too, like AutoManaGem; Reset  
    to Default does the same.  
    The page has its own copy of every food and drink setting (Include Buff  
    Food, Only when the buff is missing, the buff kinds, Weakest Food First,  
    Weakest Drink First), stored under foodDrink* keys at AutoFood's and  
    AutoDrink's defaults, and Food Priority and Drink Priority previews.  
    ham.getFood, ham.getDrink and the buff food ordering take the set of  
    settings they pick with (ham.FOOD\_SETTINGS, ham.FOOD\_DRINK\_SETTINGS);  
    the food buff is followed while either set orders by it.  
    Key binding "AutoFoodDrink Macro" in the Auto Potion category. The  
    fake client's previewIcons takes a heading to read one of several rows.  
    * AutoFoodDrink: review follow-ups (#188)  
    AutoManaGem and AutoFoodDrink share one opt-in macro helper (write while  
    on, pending delete once off) instead of two copies.  
    The food buff and Relaxed are followed while the AutoFoodDrink page  
    orders buff food by them, also with the macro off, so the page's preview  
    follows them like AutoFood's does.  
    Tests: AutoFood's only-when-missing and buff kinds leave AutoFoodDrink  
    alone; the page's preview follows the food buff with the macro off.  
- Glossary: food-and-drink macro  
