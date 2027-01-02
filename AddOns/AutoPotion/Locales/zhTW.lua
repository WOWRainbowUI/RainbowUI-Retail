local L = LibStub("AceLocale-3.0"):NewLocale("AutoPotion", "zhTW")
if not L then return end

-- InterfaceOptionsFrame
L["Addon Behaviour"] = "插件功能"
L["Auto Potion Settings"] = "一鍵吃糖/喝紅水"
L["Cavedweller's Delight"] = "穴居者之喜"
L["Refreshing Serum"] = "提神藥水"
L["Class/Racial Spells"] = "職業/種族技能"
L["Configure the behavior of the addon. IE: if you want to include class spells"] = "這裡可以調整插件的功能，例如也能使用職業法術。"
L["Current Priority"] = "目前的優先順序"
L["Bandage Priority"] = "繃帶優先"
L["Heartseeking Health Injector (tinker)"] = "覓心生命注射器 (裝置)"
L["Include /stopcasting in the macro"] = "在巨集中包含停止施法"
L["Invalid option: "] = "無效選項："
L["Items"] = "物品"
L["Low Priority Healthstones"] = "治療石的優先順序較低"
L["Potion of Withering Dreams"] = "枯萎夢境藥水"
L["Potion of Withering Vitality"] = "凋萎活力藥水"
L["Prioritize health potions over a healthstone."] = "將治療藥水優先於治療石。"
L["Reset successful!"] = "重置成功！"
L["Reset to Default"] = "重置為預設值"
L["Useful for casters."] = "對於需要唱法的職業很有用。"

-- code
L["AutoPotion"] = "治療"

-- 自行加入
L["Auto Potion"] = "一鍵吃糖"
L["Food Priority"] = "食物優先順序"
L["Drink Priority"] = "飲品優先順序"
L["Include Buff Food"] = "包含增益食物"
L["Include \"Well Fed\"/\"Relaxed\" buff food and drink items (with situational secondary-stat bonuses) in the food and drink priority lists."] = "將提供「充分進食」或「放鬆」增益的食物與飲品（可依情況增加次要屬性）納入食物和飲品的優先順序清單。"
L["Other / Racial"] = "其他/種族技能"
L["Shows the bandage that will currently be used, based on what is in your bags."] = "依照背包中的物品，顯示目前會使用的繃帶。"
L["Shows the food that will currently be used, based on what is in your bags."] = "依照背包中的物品，顯示目前會使用的食物。"
L["Shows the drink that will currently be used, based on what is in your bags."] = "依照背包中的物品，顯示目前會使用的飲品。"

-- 巨集識別名稱沿用作者設定，避免改變新功能的巨集名稱。
L["AutoBandage"] = "AutoBandage"
L["AutoFood"] = "AutoFood"
L["AutoDrink"] = "AutoDrink"

L["Soulburn Healthstone"] = "靈魂燃燒治療石"
L["Casts Soulburn right before the macro in combat to empower your Healthstone. Costs a Soul Shard every time Soulburn is off cooldown, also on presses that use a potion or spell."] = "戰鬥中在巨集前施放靈魂燃燒，強化你的治療石。靈魂燃燒冷卻完畢時，每次按下都會消耗一個靈魂裂片，即使該次使用的是藥水或法術也一樣。"

-- Settings display labels; macro identifiers remain unchanged.
L["AutoBandage Settings"] = "自動繃帶"
L["AutoFood Settings"] = "自動進食"
L["AutoDrink Settings"] = "自動喝水"

L["Mana Potion Priority"] = "法力藥水優先順序"
L["Include Rejuvenation Potions"] = "包含恢復藥水"
L["Also use potions that restore health and mana (Rejuvenation potions, Cavedweller's Delight, Refreshing Serum, ...). They are sorted by the amount of mana they restore."] = "也使用能恢復生命力和法力的藥水（恢復藥水、洞穴住民的喜悅、復甦血清等），並依恢復的法力數量排序。"
L["Shows the mana potion that will currently be used, based on what is in your bags."] = "依照背包內的物品，顯示目前將使用的法力藥水。"
L["AutoManaPotion"] = "AutoManaPotion"
L["AutoManaPotion Settings"] = "自動法力藥水"

-- Information page display strings.
L["AutoPotion keeps your macros up to date, so one key always uses the best you have right now: healing spells, potions, food, drink and bandages."] = "AutoPotion 會持續更新巨集，讓同一個按鍵隨時使用目前最合適的治療法術、藥水、食物、飲品及繃帶。"
L["Version %s"] = "版本 %s"
L["How it works"] = "使用方式"
L["AutoPotion creates the macros listed below. You find them under General Macros (/macro)."] = "AutoPotion 會建立下列巨集，可在一般巨集（/macro）中找到。"
L["Drag the macros you want onto your action bars and bind a key."] = "將需要的巨集拖到快捷列，並設定快速鍵。"
L["That's it. The macros update themselves out of combat whenever your bags, talents or gear change. You still press the key yourself - AutoPotion never casts anything for you."] = "設定完成！背包、天賦或裝備變動時，巨集會在非戰鬥狀態下自動更新。仍需自行按下按鍵，AutoPotion 不會自動替你施放法術。"
L["Each macro has its own settings page in the list on the left."] = "每個巨集都在左側清單中有專屬的設定頁。"
L["Macros"] = "巨集"
L["Healthstones, healing potions and class/racial self-heals."] = "治療石、治療藥水及職業／種族的自我治療技能。"
L["The mana potion that restores the most mana."] = "恢復最多法力的法力藥水。"
L["The best food in your bags."] = "背包中最合適的食物。"
L["The best drink in your bags."] = "背包中最合適的飲品。"
L["Your strongest bandage, including battleground bandages."] = "效果最強的繃帶，包含戰場繃帶。"
L["Commands"] = "指令"
L["Opens these settings."] = "開啟此設定頁。"
L["Toggles debug messages in the chat."] = "切換聊天視窗中的除錯訊息。"
L["More addons by %s"] = "%s 的其他插件"
L["Applies the right Edit Mode layout, UI scale and AddOn set for your screen resolution. Made for switching between PC, laptop and Steam Deck."] = "依螢幕解析度套用適合的編輯模式配置、介面縮放及插件組合，方便在桌上型電腦、筆記型電腦與 Steam Deck 之間切換。"
L["An automatic journal of your adventures: level ups, dungeon runs, first boss kills, professions and your routes on the world map."] = "自動記錄冒險歷程：升級、地城挑戰、首次擊敗首領、專業技能，以及世界地圖上的行進路線。"
L["Installed"] = "已安裝"
L["Click and press %s to copy"] = "點擊後按 %s 複製"
L["Ctrl+C"] = "Ctrl+C"

L["Small quality of life features in one addon: a smaller viewport, junk selling and repairs, quests accepted and turned in for you, IDs and vendor prices in tooltips, a square minimap and dungeons on the world map."] = "整合多項便利功能：縮小遊戲視野、出售垃圾與修理、自動接受及回報任務、提示資訊顯示 ID 與售價、方形小地圖，以及世界地圖上的副本。"

L["Couldn't create the %s macro: your general macros are full. Delete one of them and it will be created."] = "無法建立 %s 巨集：一般巨集欄位已滿。刪除一個巨集後便會自動建立。"

L["Use Rapid Regeneration (Troll racial) before bandages"] = "在繃帶之前使用快速再生（食人妖種族技能）"

L["Only when the buff is missing"] = "僅在缺少增益時優先使用"

L["Eat buff food first while you don't have its buff (\"Well Fed\" for food, \"Relaxed\" for drinks), even before conjured food. While you have it, buff food comes last and is only eaten when nothing else is left."] = "缺少食物的「充分進食」或飲品的「放鬆」增益時，優先使用增益食物或飲品，順序排在魔法製造的食物之前。已有增益時，增益食物會排在最後，僅在沒有其他選擇時使用。"

L["Go back to your first heal once its cooldown is over"] = "第一個治療冷卻結束後，重新從它開始"
L["If you don't press the macro for as long as your first heal's cooldown (talents included), the macro starts over with it. Works when the first heal is a spell or a Healthstone. A later heal with a longer cooldown can still make the macro wait."] = "若未按下巨集的時間達到第一個治療的冷卻時間（包含天賦效果），巨集就會重新從它開始。第一個治療為法術或治療石時適用。後續治療若有更長的冷卻時間，仍可能讓巨集等待。"

L["Use mana gems"] = "使用法力寶石"
L["Weakest Potion First"] = "優先使用效果最弱的藥水"
L["Use your weakest health potion first and keep the stronger ones for later. Meant for leveling. Any health potion in your bags counts, whatever its level. Healthstones still come in their usual order."] = "優先使用效果最弱的治療藥水，保留較強的藥水供之後使用，適合練等。不論等級，背包內的所有治療藥水都會納入。治療石仍依原本順序使用。"
L["Weakest Mana Potion First"] = "優先使用效果最弱的法力藥水"
L["Use your weakest mana potion first and keep the stronger ones for later. Meant for leveling. Any mana potion in your bags counts, whatever its level. The mana gem is still your best one."] = "優先使用效果最弱的法力藥水，保留較強的藥水供之後使用，適合練等。不論等級，背包內的所有法力藥水都會納入。法力寶石仍使用效果最強的。"

L["Weakest Food First"] = "優先使用恢復量最少的食物"

L["Weakest Drink First"] = "優先使用恢復量最少的飲料"

L["Eat the food that restores the least health first and keep the better food for later. Meant for leveling. Any food in your bags counts, whatever its level. Conjured food still goes first, its weakest one first."] = "優先吃恢復生命力最少的食物，保留較好的食物供之後使用，適合練等。不論等級，背包內的所有食物都會納入。仍優先使用魔法製造的食物，從恢復量最少的開始。"

L["Drink what restores the least mana first and keep the better drinks for later. Meant for leveling. Any drink in your bags counts, whatever its level. Conjured drinks still go first, the weakest one first."] = "優先喝恢復法力最少的飲料，保留較好的飲料供之後使用，適合練等。不論等級，背包內的所有飲料都會納入。仍優先使用魔法製造的飲料，從恢復量最少的開始。"

-- 4.1.0
L["Mana Spells"] = "恢復法力技能"
L["Include Demonic Runes"] = "使用惡魔符文"
L["Use a Demonic Rune or Dark Rune after the mana potion. It costs you health. It has a cooldown of its own, so the next press uses it."] = "在使用法力藥水後使用惡魔符文或黑暗符文，會消耗生命力。符文有獨立冷卻時間，因此下次按下巨集時便會使用。"

L["Attack Power"] = "攻擊強度"

L["Spell Power"] = "法術能量"

L["Healing"] = "治療"

L["Stamina"] = "耐力"

L["Strength"] = "力量"

L["Agility"] = "敏捷"

L["Intellect"] = "智力"

L["Spirit"] = "精神"

L["Primary Stat"] = "主要屬性"

L["Health Regen"] = "生命力恢復"

L["Mana Regen"] = "法力恢復"

L["Hit"] = "命中"

L["Critical Strike"] = "致命一擊"

L["Haste"] = "加速"

L["Mastery"] = "精通"

L["Versatility"] = "臨機應變"

L["Expertise"] = "熟練"

L["Armor Penetration"] = "護甲穿透"

L["Dodge"] = "閃躲"

L["Parry"] = "招架"

L["Armor"] = "護甲"

L["Resistance"] = "抗性"

L["Fishing"] = "釣魚"

L["Other"] = "其他"

L["Eat buff food raising this stat. Untick it to keep that buff food in your bags; food raising another ticked stat too is still eaten."] = "食用可提高此屬性的增益食物。取消勾選會將這類食物留在背包；若食物同時提高其他已勾選的屬性，仍會食用。"

L["Eat buff food whose buff raises no single stat: feasts, random buffs and the like. Untick it to keep that buff food in your bags."] = "食用不提高單一特定屬性的增益食物，例如盛宴、隨機增益等。取消勾選會將這類食物留在背包。"

-- 新版顯示文字
L["Show mana potion when mana gem is on cooldown"] = "法力寶石冷卻時顯示法力藥水"
L["When your mana gem is on cooldown and a mana potion is ready (or comes off cooldown sooner), show and use the mana potion first until the mana gem is ready again. Because macros cannot be edited in combat, if the mana gem comes off cooldown mid-fight, the macro stays potion-only until combat ends."] = "法力寶石冷卻中，而法力藥水已可使用（或較早冷卻完畢）時，優先顯示並使用法力藥水，直到法力寶石可用。戰鬥中無法編輯巨集，因此若法力寶石在戰鬥中冷卻完畢，巨集仍會只使用藥水，直到脫離戰鬥。"
L["Separate Mana Gem macro (AutoManaGem)"] = "獨立的法力寶石巨集（AutoManaGem）"
L["Create a separate AutoManaGem macro for your best mana gem and keep AutoManaPotion for mana potions only."] = "為最佳的法力寶石建立獨立的 AutoManaGem 巨集，讓 AutoManaPotion 只使用法力藥水。"
L["Your best conjured mana gem."] = "你持有的最佳召喚法力寶石。"
L["AutoManaGem"] = "AutoManaGem"

-- 新版食物與飲料設定
L["Eats the best food and drinks the best drink with one press, with settings of its own."] = "按一下便會食用最佳食物並飲用最佳飲料，使用獨立設定。"
L["Create the AutoFoodDrink macro"] = "建立 AutoFoodDrink 巨集"
L["Create an AutoFoodDrink macro that eats your best food and drinks your best drink with one press. It takes one of your general macro slots; untick it to delete the macro."] = "建立按一下便會食用最佳食物並飲用最佳飲料的 AutoFoodDrink 巨集。會佔用一個共用巨集欄位；取消勾選即可刪除。"
L["AutoFoodDrink Settings"] = "食物與飲料"
L["AutoFoodDrink"] = "AutoFoodDrink"

L["Discolored Potions"] = "變色藥水"

-- 本版新增與調整的顯示文字
L["Use your best mana gem first. The next press drinks the mana potion, since they don't share a cooldown. The macro goes back to the mana gem when combat ends, and when you haven't pressed it for as long as the mana gem's cooldown."] = "優先使用最好的法力寶石。兩者不共用冷卻，下次按鍵會改喝法力藥水。戰鬥結束，或停止按鍵達到法力寶石的冷卻時間後，巨集會回到法力寶石。"

-- 本版新增與調整的顯示文字
L["Use worn mana items"] = "使用已裝備的法力物品"
L["Also use the gear you wear that restores mana, like Robe of the Archmage or Warmth of Forgiveness. Every press uses each one that is ready, together with the mana gem or potion."] = "同時使用已裝備且可恢復法力的裝備，例如大法師之袍或寬恕的熱度。每次按鍵會將可用的裝備與法力寶石或藥水一併使用。"
L["Use a Demonic Rune or Dark Rune after the mana potion. It costs you health. It shares its cooldown with the mana gems, so it is left out while the macro uses a mana gem."] = "喝下法力藥水後使用惡魔符文或黑暗符文，會消耗生命力。符文與法力寶石共用冷卻，因此巨集使用法力寶石時會略過符文。"
