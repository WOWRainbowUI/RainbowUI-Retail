local L = LibStub("AceLocale-3.0"):NewLocale("AutoPotion", "zhCN")
if not L then return end

-- InterfaceOptionsFrame
L["Addon Behaviour"] = "插件功能"
L["Auto Potion Settings"] = "Auto Potion 设置"
L["Cavedweller's Delight"] = "洞穴住民的挚爱"
L["Refreshing Serum"] = "复苏血清"
L["Discolored Potions"] = "透明/褪色药水"
L["Class/Racial Spells"] = "职业/种族技能"
L["Configure the behavior of the addon. IE: if you want to include class spells"] =
"您可以在此设置技能。例如：是否包含职业/种族回血技能"
L["Current Priority"] = "当前优先级"
L["Bandage Priority"] = "绷带优先级"
L["Use Rapid Regeneration (Troll racial) before bandages"] = "绷带前先使用极速再生（巨魔种族技能-无限）"
L["Food Priority"] = "食物优先级"
L["Drink Priority"] = "饮料优先级"
L["Mana Potion Priority"] = "法力药水优先级"
L["Mana Spells"] = "法力技能"
L["Include Rejuvenation Potions"] = "包含复原药水"
L["Use mana gems"] = "使用法力宝石"
L["Use your best mana gem first. The next press drinks the mana potion, since they don't share a cooldown. The macro goes back to the mana gem when combat ends, and when you haven't pressed it for as long as the mana gem's cooldown."] =
"优先使用最好的法力宝石。两者不共享冷却，下次按键会改喝法力药水。战斗结束、或停按达到法力宝石冷却后，宏会回到法力宝石。"
L["Show mana potion when mana gem is on cooldown"] = "法力宝石冷却时显示法力药水"
L["When your mana gem is on cooldown and a mana potion is ready (or comes off cooldown sooner), show and use the mana potion first until the mana gem is ready again. Because macros cannot be edited in combat, if the mana gem comes off cooldown mid-fight, the macro stays potion-only until combat ends."] =
"当法力宝石处于冷却中，而法力药水已就绪（或会更早冷却完毕）时，优先显示并使用法力药水，直到法力宝石再次就绪。由于战斗中无法编辑宏，若法力宝石在战斗中途冷却完毕，宏会保持只使用药水，直到战斗结束。"
L["Separate Mana Gem macro (AutoManaGem)"] = "单独的法力宝石宏（AutoManaGem）"
L["Create a separate AutoManaGem macro for your best mana gem and keep AutoManaPotion for mana potions only."] =
"为您最好的法力宝石单独创建一个 AutoManaGem 宏，并让 AutoManaPotion 只负责法力药水。"
L["Also use potions that restore health and mana (Rejuvenation potions, Cavedweller's Delight, Refreshing Serum, ...). They are sorted by the amount of mana they restore."] =
"也会使用同时恢复生命和法力的药水（复原药水、洞穴住民的挚爱、复苏血清等），按恢复法力排序。"
L["Shows the mana potion that will currently be used, based on what is in your bags."] =
"根据背包显示当前会使用的法力药水。"
L["Include Buff Food"] = "包含增益食物"
L["Include \"Well Fed\"/\"Relaxed\" buff food and drink items (with situational secondary-stat bonuses) in the food and drink priority lists."] =
"将带情境性副属性加成的“进食充分”/“悠闲”食物和饮料纳入优先级列表。"
L["Only when the buff is missing"] = "仅在缺少增益时"
-- buff kinds: the stat a buff food's buff raises, one box each below "Include Buff Food"
L["Attack Power"] = "攻击强度"
L["Spell Power"] = "法术强度"
L["Healing"] = "治疗"
L["Stamina"] = "耐力"
L["Strength"] = "力量"
L["Agility"] = "敏捷"
L["Intellect"] = "智力"
L["Spirit"] = "精神"
L["Primary Stat"] = "主属性"
L["Health Regen"] = "生命值回复"
L["Mana Regen"] = "法力值回复"
L["Hit"] = "命中"
L["Critical Strike"] = "爆击"
L["Haste"] = "急速"
L["Mastery"] = "精通"
L["Versatility"] = "全能"
L["Expertise"] = "精准"
L["Armor Penetration"] = "护甲穿透"
L["Dodge"] = "躲闪"
L["Parry"] = "招架"
L["Armor"] = "护甲"
L["Resistance"] = "抗性"
L["Fishing"] = "钓鱼"
L["Other"] = "其他"
L["Eat buff food raising this stat. Untick it to keep that buff food in your bags; food raising another ticked stat too is still eaten."] =
"使用提升此属性的增益食物。取消勾选可将该类增益食物保留在背包中；同时提升另一项已勾选属性的食物仍会被使用。"
L["Eat buff food whose buff raises no single stat: feasts, random buffs and the like. Untick it to keep that buff food in your bags."] =
"使用增益不提升单一属性的增益食物：盛宴、随机增益等。取消勾选可将该类增益食物保留在背包中。"
L["Eat buff food first while you don't have its buff (\"Well Fed\" for food, \"Relaxed\" for drinks), even before conjured food. While you have it, buff food comes last and is only eaten when nothing else is left."] =
"缺少对应增益时优先吃增益食物（食物为“进食充分”，饮料为“悠闲”），甚至先于法师造食；已有增益时排最后，仅在没有其他选择时食用。"
L["Weakest Food First"] = "最弱食物优先"
L["Eat the food that restores the least health first and keep the better food for later. Meant for leveling. Any food in your bags counts, whatever its level. Conjured food still goes first, its weakest one first."] =
"优先使用恢复生命最少的食物，更好的留到后面。适用于升级。任意等级的食物都计入。法师造食仍优先，也先吃最弱的。"
L["Weakest Drink First"] = "最弱饮料优先"
L["Drink what restores the least mana first and keep the better drinks for later. Meant for leveling. Any drink in your bags counts, whatever its level. Conjured drinks still go first, the weakest one first."] =
"优先使用恢复法力最少的饮料，更好的留到后面。适用于升级。任意等级的饮料都计入。法师造水仍优先，也先喝最弱的。"
L["Eats the best food and drinks the best drink with one press, with settings of its own."] =
"一次按键即可食用最好的食物并饮用最好的饮料，拥有独立设置。"
L["Create the AutoFoodDrink macro"] = "创建 AutoFoodDrink 宏"
L["Create an AutoFoodDrink macro that eats your best food and drinks your best drink with one press. It takes one of your general macro slots; untick it to delete the macro."] =
"创建一个 AutoFoodDrink 宏，点击即可食用最好的食物并饮用最好的饮料。它会占用一个通用宏栏位；取消勾选即可删除该宏。"
L["Go back to your first heal once its cooldown is over"] = "首个治疗技能冷却结束后，重新从它开始使用"
L["If you don't press the macro for as long as your first heal's cooldown (talents included), the macro starts over with it. Works when the first heal is a spell or a Healthstone. A later heal with a longer cooldown can still make the macro wait."] =
"停按达到首个治疗技能冷却（含天赋）后，宏会重新从它开始。首个治疗为法术或治疗石均有效。后续冷却更长的治疗仍可能让宏等待。"
L["Heartseeking Health Injector (tinker)"] = "觅心生命注射器（匠械）"
L["Include /stopcasting in the macro"] = "在宏中加入 /stopcasting（停止施法）（需重载界面）"
L["Invalid option: "] = "无效选项："
L["Items"] = "物品"
L["Soulburn Healthstone"] = "灵魂燃烧治疗石"
L["Casts Soulburn right before the macro in combat to empower your Healthstone. Costs a Soul Shard every time Soulburn is off cooldown, also on presses that use a potion or spell."] =
"战斗中会在宏生效前施放灵魂燃烧，以强化治疗石。灵魂燃烧每次冷却完毕都会消耗一枚灵魂碎片，即使当次按键使用的是药水或法术，也是如此。"
L["Low Priority Healthstones"] = "降低治疗石使用优先级"
L["Other / Racial"] = "其他 / 种族"
L["Potion of Withering Dreams"] = "凋零梦境药水"
L["Potion of Withering Vitality"] = "枯萎活力药水"
L["Prioritize health potions over a healthstone."] = "优先使用治疗药水而非治疗石。"
L["Weakest Potion First"] = "最弱治疗药水优先"
L["Use your weakest health potion first and keep the stronger ones for later. Meant for leveling. Any health potion in your bags counts, whatever its level. Healthstones still come in their usual order."] =
"优先使用最弱的治疗药水，更强的留到后面。适用于升级。任意等级的治疗药水都计入。治疗石仍按通常顺序。"
L["Weakest Mana Potion First"] = "最弱法力药水优先"
L["Use your weakest mana potion first and keep the stronger ones for later. Meant for leveling. Any mana potion in your bags counts, whatever its level. The mana gem is still your best one."] =
"优先使用最弱的法力药水，更强的留到后面。适用于升级。任意等级的法力药水都计入。法力宝石仍是你最好的选择。"
L["Include Demonic Runes"] = "包含恶魔符文"
L["Use a Demonic Rune or Dark Rune after the mana potion. It costs you health. It has a cooldown of its own, so the next press uses it."] =
"法力药水之后使用恶魔符文或黑暗符文，会消耗生命值。它有独立冷却，下次按键会使用。"
L["Reset successful!"] = "重置成功！"
L["Reset to Default"] = "重置为默认"
L["Shows the bandage that will currently be used, based on what is in your bags."] =
"根据背包显示当前会使用的绷带。"
L["Shows the food that will currently be used, based on what is in your bags."] =
"根据背包显示当前会使用的食物。"
L["Shows the drink that will currently be used, based on what is in your bags."] =
"根据背包显示当前会使用的饮料。"
L["Useful for casters."] = "对法系职业有用。"

-- InfoOptionsFrame
L["AutoPotion keeps your macros up to date, so one key always uses the best you have right now: healing spells, potions, food, drink and bandages."] =
"AutoPotion 会持续更新你的宏，只需一个按键，即可使用你当前拥有的最优选择：治疗法术、药水、食物、饮料和绷带。"
L["Version %s"] = "版本 %s"
L["How it works"] = "使用说明"
L["AutoPotion creates the macros listed below. You find them under General Macros (/macro)."] =
"AutoPotion 会创建下列宏，可在通用宏（/macro）中找到。"
L["Drag the macros you want onto your action bars and bind a key."] =
"将需要的宏拖到动作条上并绑定按键即可。"
L["That's it. The macros update themselves out of combat whenever your bags, talents or gear change. You still press the key yourself - AutoPotion never casts anything for you."] =
"就这样。当背包、天赋或装备发生变化时，宏会在战斗外自动更新。您仍需自己点击——AutoPotion 绝不会替您施放任何技能。"
L["Each macro has its own settings page in the list on the left."] =
"每个宏在左侧列表中都有独立的设置页面。"
L["Macros"] = "宏"
L["Healthstones, healing potions and class/racial self-heals."] =
"治疗石、治疗药水以及职业/种族治疗技能。"
L["The mana potion that restores the most mana."] = "恢复法力值最多的法力药水。"
L["Your best conjured mana gem."] = "您制造最好的法力宝石。"
L["The best food in your bags."] = "背包中最好的食物。"
L["The best drink in your bags."] = "背包中最好的饮料。"
L["Your strongest bandage, including battleground bandages."] =
"您最强的绷带，包括战场绷带。"
L["Commands"] = "命令"
L["Opens these settings."] = "打开此设置界面。"
L["Toggles debug messages in the chat."] = "切换聊天中的调试信息。"
L["More addons by %s"] = "%s 的其他插件"
L["Applies the right Edit Mode layout, UI scale and AddOn set for your screen resolution. Made for switching between PC, laptop and Steam Deck."] =
"根据您的屏幕分辨率应用合适的编辑模式布局、UI 缩放和插件集，专为在 PC、笔记本和 Steam Deck 之间切换而设计。"
L["An automatic journal of your adventures: level ups, dungeon runs, first boss kills, professions and your routes on the world map."] =
"自动记录您的冒险历程：升级、地下城通关、首次击杀首领、专业技能以及您在世界地图上的路线。"
L["Small quality of life features in one addon: a smaller viewport, junk selling and repairs, quests accepted and turned in for you, IDs and vendor prices in tooltips, a square minimap and dungeons on the world map."] =
"将多种小型便利功能集于一身：更小的游戏画面区域、自动出售垃圾和修理、自动接取和交付任务、提示信息中显示 ID 和商人价格、方形小地图以及世界地图上的地下城标记。"
L["Installed"] = "已安装"
L["Click and press %s to copy"] = "点击并按 %s 复制"
L["Ctrl+C"] = "Ctrl+C"

-- DO NOT TRANSLATE
L["AutoPotion"] = "AutoPotion"   -- DO NOT TRANSLATE
L["AutoBandage"] = "AutoBandage" -- DO NOT TRANSLATE
L["AutoFood"] = "AutoFood"       -- DO NOT TRANSLATE
L["AutoDrink"] = "AutoDrink"     -- DO NOT TRANSLATE
L["AutoFoodDrink"] = "AutoFoodDrink" -- DO NOT TRANSLATE
L["AutoManaPotion"] = "AutoManaPotion" -- DO NOT TRANSLATE
L["AutoManaGem"] = "AutoManaGem" -- DO NOT TRANSLATE

-- code.lua
L["Couldn't create the %s macro: your general macros are full. Delete one of them and it will be created."] =
"无法创建 %s 宏：您的通用宏已满。删除其中一个后即可创建。"


-- Rainbow UI: retain existing localized wording.
L["Use Rapid Regeneration (Troll racial) before bandages"] = "在绷带之前使用快速再生（巨魔种族技能）"
L["Also use potions that restore health and mana (Rejuvenation potions, Cavedweller's Delight, Refreshing Serum, ...). They are sorted by the amount of mana they restore."] = "同时使用可恢复生命值和法力值的药水（复原药水、洞穴住民的挚爱、复苏血清等），并按恢复的法力值多少排序。"
L["Shows the mana potion that will currently be used, based on what is in your bags."] = "根据背包内的物品，显示当前将被使用的法力药水。"
L["Include \"Well Fed\"/\"Relaxed\" buff food and drink items (with situational secondary-stat bonuses) in the food and drink priority lists."] = "将\"进食充分\"/\"悠闲\"增益食物和饮料（含情境性副属性加成）纳入食物和饮料优先级列表。"
L["Only when the buff is missing"] = "仅在缺少增益时优先使用"
L["Eat buff food first while you don't have its buff (\"Well Fed\" for food, \"Relaxed\" for drinks), even before conjured food. While you have it, buff food comes last and is only eaten when nothing else is left."] = "缺少食物的“进食充分”或饮品的“放松”增益时，优先使用增益食物或饮品，顺序排在魔法制造的食物之前。已有增益时，增益食物会排在最后，仅在没有其他选择时使用。"
L["Go back to your first heal once its cooldown is over"] = "第一个治疗冷却结束后，重新从它开始"
L["If you don't press the macro for as long as your first heal's cooldown (talents included), the macro starts over with it. Works when the first heal is a spell or a Healthstone. A later heal with a longer cooldown can still make the macro wait."] = "若未按下宏的时间达到第一个治疗的冷却时间（包含天赋效果），宏就会重新从它开始。第一个治疗为法术或治疗石时适用。后续治疗若有更长的冷却时间，仍可能让宏等待。"
L["Include /stopcasting in the macro"] = "添加停止施法（/stopcasting）到宏内（需重载界面）"
L["Casts Soulburn right before the macro in combat to empower your Healthstone. Costs a Soul Shard every time Soulburn is off cooldown, also on presses that use a potion or spell."] = "战斗中在宏前施放灵魂燃烧，强化你的治疗石。灵魂燃烧冷却完毕时，每次按下都会消耗一个灵魂碎片，即使该次使用的是药水或法术也一样。"
L["Prioritize health potions over a healthstone."] = "治疗药水优先于治疗石使用。"
L["Shows the bandage that will currently be used, based on what is in your bags."] = "显示当前将使用的绷带（依据背包物品）。"
L["Shows the food that will currently be used, based on what is in your bags."] = "显示当前将使用的食物（依据背包物品）。"
L["Shows the drink that will currently be used, based on what is in your bags."] = "显示当前将使用的饮料（依据背包物品）"
L["Useful for casters."] = "对施法职业有用。"
L["AutoPotion keeps your macros up to date, so one key always uses the best you have right now: healing spells, potions, food, drink and bandages."] = "AutoPotion 会持续更新宏，让同一个按键随时使用目前最合适的治疗法术、药水、食物、饮品及绷带。"
L["How it works"] = "使用方式"
L["Drag the macros you want onto your action bars and bind a key."] = "将需要的宏拖到动作条，并设置快捷键。"
L["That's it. The macros update themselves out of combat whenever your bags, talents or gear change. You still press the key yourself - AutoPotion never casts anything for you."] = "设置完成！背包、天赋或装备变动时，宏会在非战斗状态下自动更新。仍需自行按下按键，AutoPotion 不会自动替你施放法术。"
L["Each macro has its own settings page in the list on the left."] = "每个宏都在左侧列表中有专属的设置页。"
L["Healthstones, healing potions and class/racial self-heals."] = "治疗石、治疗药水及职业／种族的自我治疗技能。"
L["The mana potion that restores the most mana."] = "恢复最多法力的法力药水。"
L["The best food in your bags."] = "背包中最合适的食物。"
L["The best drink in your bags."] = "背包中最合适的饮品。"
L["Your strongest bandage, including battleground bandages."] = "效果最强的绷带，包括战场绷带。"
L["Opens these settings."] = "打开此设置页。"
L["Toggles debug messages in the chat."] = "切换聊天窗口中的调试信息。"
L["Applies the right Edit Mode layout, UI scale and AddOn set for your screen resolution. Made for switching between PC, laptop and Steam Deck."] = "根据屏幕分辨率应用合适的编辑模式布局、界面缩放及插件组合，方便在台式电脑、笔记本电脑与 Steam Deck 之间切换。"
L["An automatic journal of your adventures: level ups, dungeon runs, first boss kills, professions and your routes on the world map."] = "自动记录冒险历程：升级、地下城挑战、首次击败首领、专业技能，以及世界地图上的行进路线。"
L["Small quality of life features in one addon: a smaller viewport, junk selling and repairs, quests accepted and turned in for you, IDs and vendor prices in tooltips, a square minimap and dungeons on the world map."] = "整合多项便捷功能：缩小游戏视野、出售垃圾与修理、自动接受及交付任务、提示信息显示 ID 与售价、方形小地图，以及世界地图上的副本。"
L["Click and press %s to copy"] = "点击后按 %s 复制"
L["Couldn't create the %s macro: your general macros are full. Delete one of them and it will be created."] = "无法创建 %s 宏：通用宏栏位已满。删除一个宏后便会自动创建。"
L["Weakest Potion First"] = "优先使用效果最弱的药水"
L["Use your weakest health potion first and keep the stronger ones for later. Meant for leveling. Any health potion in your bags counts, whatever its level. Healthstones still come in their usual order."] = "优先使用效果最弱的治疗药水，保留较强的药水供之后使用，适合升级。不论等级，背包内的所有治疗药水都会纳入。治疗石仍按原本顺序使用。"
L["Weakest Mana Potion First"] = "优先使用效果最弱的法力药水"
L["Use your weakest mana potion first and keep the stronger ones for later. Meant for leveling. Any mana potion in your bags counts, whatever its level. The mana gem is still your best one."] = "优先使用效果最弱的法力药水，保留较强的药水供之后使用，适合升级。不论等级，背包内的所有法力药水都会纳入。法力宝石仍使用效果最强的。"
L["Weakest Food First"] = "优先使用恢复量最少的食物"
L["Weakest Drink First"] = "优先使用恢复量最少的饮料"
L["Eat the food that restores the least health first and keep the better food for later. Meant for leveling. Any food in your bags counts, whatever its level. Conjured food still goes first, its weakest one first."] = "优先吃恢复生命值最少的食物，保留较好的食物供之后使用，适合练级。不论等级，背包内的所有食物都会纳入。仍优先使用魔法制造的食物，从恢复量最少的开始。"
L["Drink what restores the least mana first and keep the better drinks for later. Meant for leveling. Any drink in your bags counts, whatever its level. Conjured drinks still go first, the weakest one first."] = "优先喝恢复法力最少的饮料，保留较好的饮料供之后使用，适合练级。不论等级，背包内的所有饮料都会纳入。仍优先使用魔法制造的饮料，从恢复量最少的开始。"
L["Mana Spells"] = "恢复法力技能"
L["Include Demonic Runes"] = "使用恶魔符文"
L["Use a Demonic Rune or Dark Rune after the mana potion. It costs you health. It has a cooldown of its own, so the next press uses it."] = "在使用法力药水后使用恶魔符文或黑暗符文，会消耗生命值。符文有独立冷却时间，因此下次按下宏时便会使用。"
L["Health Regen"] = "生命值恢复"
L["Mana Regen"] = "法力恢复"
L["Eat buff food raising this stat. Untick it to keep that buff food in your bags; food raising another ticked stat too is still eaten."] = "食用可提高此属性的增益食物。取消勾选会将这类食物留在背包；若食物同时提高其他已勾选的属性，仍会食用。"
L["Eat buff food whose buff raises no single stat: feasts, random buffs and the like. Untick it to keep that buff food in your bags."] = "食用不提高单一特定属性的增益食物，例如盛宴、随机增益等。取消勾选会将这类食物留在背包。"
L["When your mana gem is on cooldown and a mana potion is ready (or comes off cooldown sooner), show and use the mana potion first until the mana gem is ready again. Because macros cannot be edited in combat, if the mana gem comes off cooldown mid-fight, the macro stays potion-only until combat ends."] = "法力宝石冷却中，而法力药水已可使用（或较早冷却完毕）时，优先显示并使用法力药水，直到法力宝石可用。战斗中无法编辑巨集，因此若法力宝石在战斗中冷却完毕，巨集仍会只使用药水，直到脱离战斗。"
L["Separate Mana Gem macro (AutoManaGem)"] = "独立的法力宝石巨集（AutoManaGem）"
L["Create a separate AutoManaGem macro for your best mana gem and keep AutoManaPotion for mana potions only."] = "为最佳的法力宝石建立独立的 AutoManaGem 巨集，让 AutoManaPotion 只使用法力药水。"
L["Your best conjured mana gem."] = "你持有的最佳召唤法力宝石。"
L["Eats the best food and drinks the best drink with one press, with settings of its own."] = "按一下便会食用最佳食物并饮用最佳饮料，使用独立设置。"
L["Create an AutoFoodDrink macro that eats your best food and drinks your best drink with one press. It takes one of your general macro slots; untick it to delete the macro."] = "创建按一下便会食用最佳食物并饮用最佳饮料的 AutoFoodDrink 宏。会占用一个通用宏栏位；取消勾选即可删除。"

L["Discolored Potions"] = "变色药水"

-- 本版新增與調整的顯示文字
L["Use worn mana items"] = "使用已装备的法力物品"
L["Also use the gear you wear that restores mana, like Robe of the Archmage or Warmth of Forgiveness. Every press uses each one that is ready, together with the mana gem or potion."] = "同时使用已装备且可恢复法力的装备，例如大法师之袍或宽恕的热度。每次按键会将可用的装备与法力宝石或药水一并使用。"
L["Use a Demonic Rune or Dark Rune after the mana potion. It costs you health. It shares its cooldown with the mana gems, so it is left out while the macro uses a mana gem."] = "喝下法力药水后使用恶魔符文或黑暗符文，会消耗生命值。符文与法力宝石共用冷却，因此宏使用法力宝石时会略过符文。"
