
if (GetLocale() ~= "zhCN") then return end

local L = MikSBT.translations



L.MSG_NEW_PROFILE					= "新建配置"
L.MSG_PROFILE_ALREADY_EXISTS		= "此配置文件已存在"
L.MSG_INVALID_PROFILE_NAME			= "无效的配置名字"
L.MSG_NEW_SCROLL_AREA				= "新建滚动区域"
L.MSG_SCROLL_AREA_ALREADY_EXISTS	= "此滚动区域已存在"
L.MSG_INVALID_SCROLL_AREA_NAME		= "无效的滚动区名字"
L.MSG_ACKNOWLEDGE_TEXT				= "你确定想这样做吗？"
L.MSG_NORMAL_PREVIEW_TEXT			= "普通文字"
L.MSG_DISPLAY_QUALITY				= "当物品为此品质时显示提示"
L.MSG_ITEM_QUALITIES				= "物品品质"
L.MSG_ITEMS							= "物品"
L.MSG_ITEM_ALREADY_EXISTS			= "物品名已经存在."
L.MSG_INVALID_ITEM_NAME				= "无效物品名."



obj = L.TABS
obj["general"]		= { label="常规", tooltip="常规设置"}
obj["scrollAreas"]	= { label="滚动区域", tooltip="创建、删除和配置滚动区域；鼠标指向按钮可得到更多提示"}
obj["events"]		= { label="事件", tooltip="设置承受伤害、输出伤害和通告的事件；鼠标指向按钮可得到更多提示"}
obj["lootAlerts"]	= { label="拾取通告", tooltip="设置与拾取有关的通告"}



obj = L.CHECKBOXES

obj["disableMSBTInGroup"]		= { label="Disable MSBT In Group", tooltip="Automatically disable MSBT while in a party or raid."}
obj["stickyCrits"]				= { label="爆击粘滞显示", tooltip="使用粘滞样式显示爆击"}
obj["colorPartialEffects"]		= { label="特效着色", tooltip="给某些特殊战斗效果的信息着色"}
obj["crushing"]					= { label="碾压", tooltip="显示碾压提示"}
obj["glancing"]					= { label="偏斜", tooltip="显示偏斜提示"}
obj["absorb"]					= { label="部分吸收", tooltip="显示部分吸收数值"}
obj["block"]					= { label="部分格挡", tooltip="显示部分格挡数值"}
obj["resist"]					= { label="部分抵抗", tooltip="显示部分抵抗数值"}
obj["vulnerability"]			= { label="易伤加成", tooltip="显示易伤加成数值"}
obj["overheal"]					= { label="过量治疗", tooltip="显示过量治疗数值"}
obj["overkill"]					= { label="灭绝", tooltip="显示灭绝总数."}
obj["colorUnitNames"]			= { label="名字着色", tooltip="名字使用职业颜色着色."}
obj["colorClassEntry"]			= { tooltip="启用此职业的颜色."}
obj["enableScrollArea"]			= { tooltip="启用滚动区域"}
obj["inheritField"]				= { label="继承", tooltip="继承此区域的值，不勾选则无效"}
obj["hideSkillIcons"]			= { label="隐藏图标", tooltip="滚动区域不显示图标."}
obj["stickyEvent"]				= { label="始终粘滞", tooltip="总是使用粘滞样式显示事件"}
obj["enableTrigger"]			= { tooltip="启用触发器"}
obj["allPowerGains"]			= { label="所有能量获取", tooltip="显示所有获取的能量包括那些战斗日志中不显示的。警告：这个选项将会大量刷屏同时无视能量阈值和抑制显示设置\n不推荐"}
obj["abbreviateSkills"]			= { label="技能简称", tooltip="简缩技能名字（仅适用于英文版）。若事件描述中加入“%sl”代码，此选项即失效"}
obj["mergeSwings"]				= { label="合并普通攻击", tooltip="合并极短时间内的普通攻击伤害"}
obj["hideSkills"]				= { label="隐藏技能", tooltip="在承受伤害和输出伤害中不显示技能名字。开启此选项将使你失去某些事件自定义功能，因为它会忽略“%s”代码"}
obj["hideNames"]				= { label="隐藏名字", tooltip="在承受伤害和输出伤害中不显示单位名字。开启此选项将使你失去某些事件自定义功能，因为它会忽略“%n”代码"}
obj["hideFullOverheals"]		= { label="隐藏全部过量的治疗", tooltip="不显示全部过量的治疗."}
obj["hideMergeTrailer"]			= { label="隐藏合并攻击细节", tooltip="不在合并攻击后显示被合并的攻击次数及暴击详情"}
obj["lootedItems"]				= { label="拾取物品", tooltip="显示物品拾取."}
obj["moneyGains"]				= { label="获得金钱", tooltip="显示获得的金钱"}
obj["alwaysShowQuestItems"]		= { label="总是显示任务物品", tooltip="总是显示任务物品, 无论其是何品质."}
obj["enableIcons"]				= { label="启用技能图标", tooltip="如果可能，在技能旁显示图标"}



obj = L.DROPDOWNS
obj["profile"]				= { label="当前配置文件：", tooltip="设置当前配置文件"}
obj["normalFont"]			= { label="普通字体：", tooltip="选择非爆击伤害的字体"}
obj["critFont"]				= { label="爆击字体：", tooltip="选择爆击伤害的字体"}
obj["normalOutline"]		= { label="普通字体描边：", tooltip="选择非爆击伤害字体的描边样式"}
obj["critOutline"]			= { label="爆击字体描边：", tooltip="选择爆击伤害字体的描边样式"}
obj["scrollArea"]			= { label="滚动区域：", tooltip="选择滚动区域进行配置"}
obj["animationStyle"]		= { label="动画样式：", tooltip="滚动区域内非粘滞的动画样式"}
obj["stickyAnimationStyle"]	= { label="粘滞样式：", tooltip="滚动区域内粘滞的动画样式"}
obj["direction"]			= { label="方向：", tooltip="动画的方向"}
obj["behavior"]				= { label="特效：", tooltip="动画的特效"}
obj["textAlign"]			= { label="文本排列：", tooltip="动画中文本的排列方式"}
obj["iconAlign"]			= { label="图标排列:", tooltip="图标相对于文本的位置."}
obj["eventCategory"]		= { label="事件种类：", tooltip="设置事件种类"}
obj["outputScrollArea"]		= { label="输出滚动区域：", tooltip="选择输出伤害滚动区域"}



obj = L.BUTTONS
obj["copyProfile"]				= { label="复制配置", tooltip="复制配置文件到新建的配置中"}
obj["resetProfile"]				= { label="重置配置", tooltip="重置配置至默认设置"}
obj["deleteProfile"]			= { label="删除配置", tooltip="删除配置文件"}
obj["masterFont"]				= { label="主要字体", tooltip="设置主要字体样式；除非另有指定，否则所有的滚动区域和事件均将使用这种字体样式"}
obj["partialEffects"]			= { label="特效着色", tooltip="设置显示哪些特殊战斗效果以及着什么颜色"}
obj["damageColors"]				= { label="伤害着色", tooltip="设置各伤害类型使用的颜色。"}
obj["classColors"]				= { label="职业颜色", tooltip="设置名字是否使用职业颜色着色和每种职业所用的颜色." }
obj["inputOkay"]				= { label=OKAY, tooltip="接受输入"}
obj["inputCancel"]				= { label=CANCEL, tooltip="取消输入"}
obj["genericSave"]				= { label=SAVE, tooltip="保存改变"}
obj["genericCancel"]			= { label=CANCEL, tooltip="取消改变"}
obj["addScrollArea"]			= { label="增加滚动区域", tooltip="增加一个新的滚动区域以包含事件和触发器"}
obj["configScrollAreas"]		= { label="设置滚动区域", tooltip="设置普通和粘滞动画效果，文本排列，滚动区域的宽度/高度，以及区域位置"}
obj["editScrollAreaName"]		= { tooltip="点击编辑滚动区域名字"}
obj["scrollAreaFontSettings"]	= { tooltip="点击设置字体；除非另有指定，否则此区域中所有事件均将使用这种字体样式显示"}
obj["deleteScrollArea"]			= { tooltip="点击删除此滚动区域"}
obj["scrollAreasPreview"]		= { label="预览", tooltip="预览效果"}
obj["toggleAll"]				= { label="开启/关闭所有事件", tooltip="开启/关闭所选事件分类中所有事件显示"}
obj["moveAll"]					= { label="移动所有事件", tooltip="移动所选事件分类中所有事件至指定滚动区域"}
obj["eventFontSettings"]		= { tooltip="点击设置此事件字体"}
obj["eventSettings"]			= { tooltip="点击设置事件效果比如输出区域，输出信息，播放声音等"}
obj["itemsAllowed"]				= { label="允许物品", tooltip="总是显示这些物品, 无论其是何物品品质."}
obj["itemExclusions"]			= { label="排除物品", tooltip="永远不显示这些物品."}
obj["addItem"]					= { label="增加物品", tooltip="向列表中增加新的物品."}
obj["deleteItem"]				= { tooltip="点击删除物品."}



obj = L.EDITBOXES
obj["copyProfile"]		= { label="新建配置：", tooltip="输入新建配置的名称"}
obj["partialEffect"]	= { tooltip="特效触发时的提示."}
obj["scrollAreaName"]	= { label="新建滚动区域:", tooltip="新建滚动区域的名称"}
obj["xOffset"]			= { label="X值：", tooltip="所选择滚动区域的X值"}
obj["yOffset"]			= { label="Y值：", tooltip="所选择滚动区域的Y值"}
obj["eventMessage"]		= { label="输出信息：", tooltip="事件发生时显示的信息"}
obj["iconSkill"]		= { label="技能图标：", tooltip="事件发生时, 法术的图标会被显示.\n\n如果没有指定, MSBT会自动选择一个合适的图标.\n\n注意: 法术ID必须被用来代替一个不在你法术书中的法术. 大多数数据库网站都可以用来查找."}
obj["itemName"]			= { label="物品名称:", tooltip="要添加物品的名字."}



obj = L.SLIDERS
obj["animationSpeed"]		= { label="动画速度", tooltip="设置主动画速度\n每个滚动区域也可以设置自身独有的速度"}
obj["normalFontSize"]		= { label="普通字体大小", tooltip="设置非爆击字体的大小"}
obj["normalFontOpacity"]	= { label="普通字体不透明度", tooltip="设置非爆击字体的不透明度"}
obj["critFontSize"]			= { label="爆击字体大小", tooltip="设置爆击字体大小"}
obj["critFontOpacity"]		= { label="爆击字体不透明度", tooltip="设置爆击字体不透明度"}
obj["scrollHeight"]			= { label="滚动高度", tooltip="滚动区域高度"}
obj["scrollWidth"]			= { label="滚动宽度", tooltip="滚动区域宽度"}
obj["scrollAnimationSpeed"]	= { label="动画速度", tooltip="设置滚动区域内动画速度"}
obj["dotThrottleTime"]		= { label="持续伤害抑制显示", tooltip="在设定的秒数中造成的持续伤害将合并为一次显示"}
obj["hotThrottleTime"]		= { label="持续治疗抑制显示", tooltip="在设定的秒数中造成的持续治疗将合并为一次显示"}
obj["powerThrottleTime"]	= { label="能量抑制显示", tooltip="在设定的秒数中持续获得的能量将合并为一次显示"}


obj = L.EVENT_CATEGORIES
obj[1] = "玩家受到伤害"
obj[2] = "宠物受到伤害"
obj[3] = "玩家输出伤害"
obj[4] = "宠物输出伤害"
obj[5] = "通告"



obj = L.EVENT_CODES
obj["DAMAGE_TAKEN"]			= "%a - 受到伤害总数.\n"
obj["HEALING_TAKEN"]		= "%a - 受到治疗总数.\n"
obj["DAMAGE_DONE"]			= "%a - 输出伤害总数.\n"
obj["HEALING_DONE"]			= "%a - 输出治疗总数.\n"
obj["ABSORBED_AMOUNT"]		= "%a - 吸收伤害总数.\n"
obj["AURA_AMOUNT"]			= "%a - 光环的堆叠数量.\n"
obj["HONOR_AMOUNT"]			= "%a - 荣誉总数.\n"
obj["REP_AMOUNT"]			= "%a - 声望总数.\n"
obj["ITEM_AMOUNT"]			= "%a - 拾取物品的数量.\n"
obj["SKILL_AMOUNT"]			= "%a - 技能点总数.\n"
obj["EXPERIENCE_AMOUNT"]	= "%a - 获得经验总数.\n"
obj["PARTIAL_AMOUNT"]		= "%a - 特效触发总数.\n"
obj["ATTACKER_NAME"]		= "%n - 攻击者名字.\n"
obj["HEALER_NAME"]			= "%n - 治疗者名字.\n"
obj["ATTACKED_NAME"]		= "%n - 被攻击者名字.\n"
obj["HEALED_NAME"]			= "%n - 被治疗者名字.\n"
obj["BUFFED_NAME"]			= "%n - 被Buff者名字.\n"
obj["UNIT_KILLED"]			= "%n - 被杀死的单位名字.\n"
obj["SKILL_NAME"]			= "%s - 技能名.\n"
obj["SPELL_NAME"]			= "%s - 法术名.\n"
obj["DEBUFF_NAME"]			= "%s - Debuff名.\n"
obj["BUFF_NAME"]			= "%s - Buff名.\n"
obj["ITEM_BUFF_NAME"]		= "%s - 物品Buff名.\n"
obj["EXTRA_ATTACKS"]		= "%s - 获得额外攻击的技能名.\n"
obj["SKILL_LONG"]			= "%sl - %s 全称. 用来缩写事件.\n"
obj["DAMAGE_TYPE_TAKEN"]	= "%t - 受到伤害类型.\n"
obj["DAMAGE_TYPE_DONE"]		= "%t - 输出伤害类型.\n"
obj["ENVIRONMENTAL_DAMAGE"]	= "%e - 伤害来源 (掉落, 溺水, 岩浆, 等等...)\n"
obj["FACTION_NAME"]			= "%e - 声望阵营名.\n"
obj["EMOTE_TEXT"]			= "%e - 表情文字.\n"
obj["MONEY_TEXT"]			= "%e - 获取金钱文字.\n"
obj["ITEM_NAME"]			= "%e - 拾取物品的名称.\n"
obj["TOTAL_ITEMS"]			= "%t - 拾取物品的总数."



obj = L.INCOMING_PLAYER_EVENTS
obj["INCOMING_DAMAGE"]						= { label="近战伤害", tooltip="显示被近战伤害"}
obj["INCOMING_DAMAGE_CRIT"]					= { label="近战爆击", tooltip="显示被近战爆击"}
obj["INCOMING_MISS"]						= { label="近战未命中", tooltip="显示未被近战命中"}
obj["INCOMING_DODGE"]						= { label="近战闪躲", tooltip="显示闪躲近战攻击"}
obj["INCOMING_PARRY"]						= { label="近战招架", tooltip="显示招架近战攻击"}
obj["INCOMING_BLOCK"]						= { label="近战格挡", tooltip="显示格挡近战攻击"}
obj["INCOMING_DEFLECT"]						= { label="近战偏斜", tooltip="显示偏斜近战攻击"}
obj["INCOMING_ABSORB"]						= { label="近战吸收", tooltip="显示吸收近战伤害"}
obj["INCOMING_IMMUNE"]						= { label="近战免疫", tooltip="显示免疫近战伤害"}
obj["INCOMING_SPELL_DAMAGE"]				= { label="技能伤害", tooltip="显示被技能伤害"}
obj["INCOMING_SPELL_DAMAGE_CRIT"]			= { label="技能爆击", tooltip="显示被技能爆击"}
obj["INCOMING_SPELL_DOT"]					= { label="技能持续伤害", tooltip="显示被技能持续伤害"}
obj["INCOMING_SPELL_DOT_CRIT"]				= { label="技能持续伤害暴击", tooltip="显示被技能持续伤害暴击"}
obj["INCOMING_SPELL_DAMAGE_SHIELD"]			= { label="伤害护盾伤害", tooltip="显示被伤害护盾伤害"}
obj["INCOMING_SPELL_DAMAGE_SHIELD_CRIT"]	= { label="伤害护盾爆击", tooltip="显示伤被害护盾爆击"}
obj["INCOMING_SPELL_MISS"]					= { label="技能未命中", tooltip="显示未被技能命中"}
obj["INCOMING_SPELL_DODGE"]					= { label="技能闪躲", tooltip="显示闪躲技能攻击"}
obj["INCOMING_SPELL_PARRY"]					= { label="技能招架", tooltip="显示招架技能攻击"}
obj["INCOMING_SPELL_BLOCK"]					= { label="技能格挡", tooltip="显示格挡技能攻击"}
obj["INCOMING_SPELL_DEFLECT"]				= { label="技能偏斜", tooltip="显示偏斜技能"}
obj["INCOMING_SPELL_RESIST"]				= { label="法术抵抗", tooltip="显示抵抗法术攻击"}
obj["INCOMING_SPELL_ABSORB"]				= { label="技能吸收", tooltip="显示吸收技能伤害"}
obj["INCOMING_SPELL_IMMUNE"]				= { label="技能免疫", tooltip="显示免疫技能伤害"}
obj["INCOMING_SPELL_REFLECT"]				= { label="技能反射", tooltip="显示反射技能伤害"}
obj["INCOMING_SPELL_INTERRUPT"]				= { label="法术打断", tooltip="显示打断法术"}
obj["INCOMING_HEAL"]						= { label="治疗", tooltip="显示被治疗"}
obj["INCOMING_HEAL_CRIT"]					= { label="爆击治疗", tooltip="显示被治疗爆击"}
obj["INCOMING_HOT"]							= { label="持续治疗", tooltip="显示被持续治疗"}
obj["INCOMING_HOT_CRIT"]					= { label="持续治疗暴击", tooltip="显示持续治疗暴击"}
obj["INCOMING_ENVIRONMENTAL"]				= { label="环境伤害", tooltip="显示环境伤害（如跌落，窒息，熔岩等）"}

obj = L.INCOMING_PET_EVENTS
obj["PET_INCOMING_DAMAGE"]						= { label="近战伤害", tooltip="显示宠物被近战伤害"}
obj["PET_INCOMING_DAMAGE_CRIT"]					= { label="近战爆击", tooltip="显示宠物被近战爆击"}
obj["PET_INCOMING_MISS"]						= { label="近战未命中", tooltip="显示宠物未被近战命中"}
obj["PET_INCOMING_DODGE"]						= { label="近战闪躲", tooltip="显示宠物闪躲近战攻击"}
obj["PET_INCOMING_PARRY"]						= { label="近战招架", tooltip="显示宠物招架近战攻击"}
obj["PET_INCOMING_BLOCK"]						= { label="近战格挡", tooltip="显示宠物格挡近战攻击"}
obj["PET_INCOMING_DEFLECT"]						= { label="近战偏斜", tooltip="显示宠物偏斜近战攻击"}
obj["PET_INCOMING_ABSORB"]						= { label="近战吸收", tooltip="显示宠物吸收近战伤害"}
obj["PET_INCOMING_IMMUNE"]						= { label="近战免疫", tooltip="显示宠物免疫近战伤害"}
obj["PET_INCOMING_SPELL_DAMAGE"]				= { label="技能伤害", tooltip="显示宠物被技能伤害"}
obj["PET_INCOMING_SPELL_DAMAGE_CRIT"]			= { label="技能爆击", tooltip="显示宠物被技能爆击"}
obj["PET_INCOMING_SPELL_DOT"]					= { label="技能持续伤害", tooltip="显示宠物被技能持续伤害"}
obj["PET_INCOMING_SPELL_DOT_CRIT"]				= { label="技能持续伤害暴击", tooltip="显示宠物被技能持续伤害暴击"}
obj["PET_INCOMING_SPELL_DAMAGE_SHIELD"]			= { label="伤害护盾伤害", tooltip="显示宠物被伤害护盾的伤害"}
obj["PET_INCOMING_SPELL_DAMAGE_SHIELD_CRIT"]	= { label="伤害护盾爆击", tooltip="显示宠物被伤害护盾的爆击"}
obj["PET_INCOMING_SPELL_MISS"]					= { label="技能未命中", tooltip="显示宠物未被技能命中"}
obj["PET_INCOMING_SPELL_DODGE"]					= { label="技能闪躲", tooltip="显示宠物闪躲技能攻击"}
obj["PET_INCOMING_SPELL_PARRY"]					= { label="技能招架", tooltip="显示宠物招架技能攻击"}
obj["PET_INCOMING_SPELL_BLOCK"]					= { label="技能格挡", tooltip="显示宠物格挡技能攻击"}
obj["PET_INCOMING_SPELL_DEFLECT"]				= { label="技能偏斜", tooltip="显示宠物近战技能"}
obj["PET_INCOMING_SPELL_RESIST"]				= { label="法术抵抗", tooltip="显示宠物抵抗法术攻击"}
obj["PET_INCOMING_SPELL_ABSORB"]				= { label="技能吸收", tooltip="显示宠物吸收技能伤害"}
obj["PET_INCOMING_SPELL_IMMUNE"]				= { label="技能免疫", tooltip="显示宠物免疫技能伤害"}
obj["PET_INCOMING_HEAL"]						= { label="治疗", tooltip="显示宠物被治疗"}
obj["PET_INCOMING_HEAL_CRIT"]					= { label="治疗爆击", tooltip="显示宠物被治疗爆击"}
obj["PET_INCOMING_HOT"]							= { label="持续治疗", tooltip="显示宠物被持续治疗"}
obj["PET_INCOMING_HOT_CRIT"]					= { label="持续治疗暴击", tooltip="显示宠物持续治疗暴击"}



obj = L.OUTGOING_PLAYER_EVENTS
obj["OUTGOING_DAMAGE"]						= { label="近战伤害", tooltip="显示对敌近战伤害"}
obj["OUTGOING_DAMAGE_CRIT"]					= { label="近战爆击", tooltip="显示对敌近战爆击"}
obj["OUTGOING_MISS"]						= { label="近战未命中", tooltip="显示近战未命中敌人"}
obj["OUTGOING_DODGE"]						= { label="近战闪躲", tooltip="显示敌人闪躲近战攻击"}
obj["OUTGOING_PARRY"]						= { label="近战招架", tooltip="显示敌人招架近战攻击"}
obj["OUTGOING_BLOCK"]						= { label="近战格挡", tooltip="显示敌人格挡近战攻击"}
obj["OUTGOING_DEFLECT"]						= { label="近战偏斜", tooltip="显示敌人偏斜近战攻击"}
obj["OUTGOING_ABSORB"]						= { label="近战吸收", tooltip="显示敌人吸收近战伤害"}
obj["OUTGOING_IMMUNE"]						= { label="近战免疫", tooltip="显示敌人免疫近战伤害"}
obj["OUTGOING_EVADE"]						= { label="近战闪避", tooltip="显示敌人闪避近战攻击"}
obj["OUTGOING_SPELL_DAMAGE"]				= { label="技能伤害", tooltip="显示技能伤害敌人"}
obj["OUTGOING_SPELL_DAMAGE_CRIT"]			= { label="技能爆击", tooltip="显示技能爆击敌人"}
obj["OUTGOING_SPELL_DOT"]					= { label="技能持续伤害", tooltip="显示技能持续伤害敌人"}
obj["OUTGOING_SPELL_DOT_CRIT"]				= { label="技能持续伤害暴击", tooltip="显示输出技能持续伤害暴击"}
obj["OUTGOING_SPELL_DAMAGE_SHIELD"]			= { label="伤害护盾伤害", tooltip="显示伤害护盾的伤害"}
obj["OUTGOING_SPELL_DAMAGE_SHIELD_CRIT"]	= { label="伤害护盾爆击", tooltip="显示伤害护盾的爆击"}
obj["OUTGOING_SPELL_MISS"]					= { label="技能未命中", tooltip="显示技能未命中敌人"}
obj["OUTGOING_SPELL_DODGE"]					= { label="技能闪躲", tooltip="显示敌人闪躲技能攻击"}
obj["OUTGOING_SPELL_PARRY"]					= { label="技能招架", tooltip="显示敌人招架技能攻击"}
obj["OUTGOING_SPELL_BLOCK"]					= { label="技能格挡", tooltip="显示敌人格挡技能攻击"}
obj["OUTGOING_SPELL_DEFLECT"]				= { label="技能偏斜", tooltip="显示敌人偏斜技能"}
obj["OUTGOING_SPELL_RESIST"]				= { label="法术抵抗", tooltip="显示敌人抵抗法术攻击"}
obj["OUTGOING_SPELL_ABSORB"]				= { label="技能吸收", tooltip="显示敌人吸收法术伤害"}
obj["OUTGOING_SPELL_IMMUNE"]				= { label="技能免疫", tooltip="显示敌人免疫技能伤害"}
obj["OUTGOING_SPELL_REFLECT"]				= { label="技能反射", tooltip="显示敌人反射技能伤害"}
obj["OUTGOING_SPELL_INTERRUPT"]				= { label="法术打断", tooltip="显示法术攻击被打断"}
obj["OUTGOING_SPELL_EVADE"]					= { label="技能闪避", tooltip="显示技能攻击被闪避"}
obj["OUTGOING_HEAL"]						= { label="治疗", tooltip="显示治疗目标"}
obj["OUTGOING_HEAL_CRIT"]					= { label="治疗爆击", tooltip="显示爆击治疗目标"}
obj["OUTGOING_HOT"]							= { label="持续治疗", tooltip="显示持续治疗目标"}
obj["OUTGOING_HOT_CRIT"]					= { label="持续治疗暴击", tooltip="显示持续治疗暴击."}
obj["OUTGOING_DISPEL"]						= { label="驱散", tooltip="显示驱散."}

obj = L.OUTGOING_PET_EVENTS
obj["PET_OUTGOING_DAMAGE"]						= { label="近战伤害", tooltip="显示宠物近战伤害"}
obj["PET_OUTGOING_DAMAGE_CRIT"]					= { label="近战爆击", tooltip="显示宠物近战爆击"}
obj["PET_OUTGOING_MISS"]						= { label="近战未命中", tooltip="显示宠物的近战攻击未命中敌人"}
obj["PET_OUTGOING_DODGE"]						= { label="近战闪躲", tooltip="显示宠物的近战攻击被闪躲"}
obj["PET_OUTGOING_PARRY"]						= { label="近战招架", tooltip="显示宠物的近战攻击被招架"}
obj["PET_OUTGOING_BLOCK"]						= { label="近战格挡", tooltip="显示宠物的近战攻击被格挡"}
obj["PET_OUTGOING_DEFLECT"]						= { label="近战偏斜", tooltip="显示宠物的近战攻击偏斜"}
obj["PET_OUTGOING_ABSORB"]						= { label="近战吸收", tooltip="显示宠物的近战伤害被吸收"}
obj["PET_OUTGOING_IMMUNE"]						= { label="近战免疫", tooltip="显示宠物的近战伤害被免疫"}
obj["PET_OUTGOING_EVADE"]						= { label="近战闪避", tooltip="显示宠物的近战攻击被闪避"}
obj["PET_OUTGOING_SPELL_DAMAGE"]				= { label="技能伤害", tooltip="显示宠物的技能伤害"}
obj["PET_OUTGOING_SPELL_DAMAGE_CRIT"]			= { label="技能爆击", tooltip="显示宠物的技能爆击"}
obj["PET_OUTGOING_SPELL_DOT"]					= { label="技能持续伤害", tooltip="显示宠物技能的持续伤害"}
obj["PET_OUTGOING_SPELL_DOT_CRIT"]				= { label="技能持续伤害暴击", tooltip="显示宠物的技能持续伤害暴击."}
obj["PET_OUTGOING_SPELL_DAMAGE_SHIELD"]			= { label="伤害护盾伤害", tooltip="显示宠物的伤害护盾的伤害."}
obj["PET_OUTGOING_SPELL_DAMAGE_SHIELD_CRIT"]	= { label="伤害护盾爆击", tooltip="显示宠物的伤害护盾的爆击."}
obj["PET_OUTGOING_SPELL_MISS"]					= { label="技能未命中", tooltip="显示宠物技能攻击未命中敌人"}
obj["PET_OUTGOING_SPELL_DODGE"]					= { label="技能闪躲", tooltip="显示宠物的技能攻击被闪躲"}
obj["PET_OUTGOING_SPELL_PARRY"]					= { label="技能招架", tooltip="显示宠物的技能攻击被招架"}
obj["PET_OUTGOING_SPELL_BLOCK"]					= { label="技能格挡", tooltip="显示宠物的技能攻击被格挡"}
obj["PET_OUTGOING_SPELL_DEFLECT"]				= { label="技能偏斜", tooltip="显示宠物的技能偏斜"}
obj["PET_OUTGOING_SPELL_RESIST"]				= { label="法术抵抗", tooltip="显示宠物的法术攻击被抵抗"}
obj["PET_OUTGOING_SPELL_ABSORB"]				= { label="技能吸收", tooltip="显示宠物的技能伤害被吸收"}
obj["PET_OUTGOING_SPELL_IMMUNE"]				= { label="技能免疫", tooltip="显示宠物的技能伤害被免疫"}
obj["PET_OUTGOING_SPELL_EVADE"]					= { label="技能闪避", tooltip="显示宠物的技能攻击被闪避"}
obj["PET_OUTGOING_HEAL"]						= { label="治疗", tooltip="显示宠物治疗"}
obj["PET_OUTGOING_HEAL_CRIT"]					= { label="治疗暴击", tooltip="显示宠物治疗暴击"}
obj["PET_OUTGOING_HOT"]							= { label="持续治疗", tooltip="显示宠物持续治疗"}
obj["PET_OUTGOING_HOT_CRIT"]					= { label="持续治疗暴击", tooltip="显示宠物持续治疗暴击"}
obj["PET_OUTGOING_DISPEL"]						= { label="驱散", tooltip="显示宠物的驱散."}



obj = L.NOTIFICATION_EVENTS
obj["NOTIFICATION_DEBUFF"]				= { label="Debuff", tooltip="显示你得到的Debuff"}
obj["NOTIFICATION_DEBUFF_STACK"]		= { label="Debuff堆叠", tooltip="显示Debuff堆叠数量"}
obj["NOTIFICATION_BUFF"]				= { label="Buff", tooltip="显示你得到的Buff"}
obj["NOTIFICATION_BUFF_STACK"]			= { label="Buff堆叠", tooltip="显示Buff堆叠数量"}
obj["NOTIFICATION_ITEM_BUFF"]			= { label="物品Buff", tooltip="显示使用物品得到的Buff"}
obj["NOTIFICATION_DEBUFF_FADE"]			= { label="Debuff消失", tooltip="显示从你身上消失的Debuff"}
obj["NOTIFICATION_BUFF_FADE"]			= { label="Buff消失", tooltip="显示从你身上消失的Buff"}
obj["NOTIFICATION_ITEM_BUFF_FADE"]		= { label="物品Buff消失", tooltip="显示从你身上消失的物品Buff"}
obj["NOTIFICATION_COMBAT_ENTER"]		= { label="战斗开始", tooltip="显示你已经开始战斗"}
obj["NOTIFICATION_COMBAT_LEAVE"]		= { label="战斗结束", tooltip="显示你已经结束了战斗"}
obj["NOTIFICATION_HONOR_GAIN"]			= { label="获得荣誉", tooltip="显示你获得荣誉"}
obj["NOTIFICATION_REP_GAIN"]			= { label="声望提高", tooltip="显示你的声望提高"}
obj["NOTIFICATION_REP_LOSS"]			= { label="声望下降", tooltip="显示你的声望下降"}
obj["NOTIFICATION_SKILL_GAIN"]			= { label="获得技能点", tooltip="显示你获得了技能点"}
obj["NOTIFICATION_EXPERIENCE_GAIN"]		= { label="获得经验", tooltip="显示你获得了经验值"}
obj["NOTIFICATION_PC_KILLING_BLOW"]		= { label="击杀玩家", tooltip="显示你击杀了一个敌对玩家"}
obj["NOTIFICATION_NPC_KILLING_BLOW"]	= { label="击杀NPC", tooltip="显示击杀 NPC 或目标类型未知的击杀通知。"}
obj["NOTIFICATION_EXTRA_ATTACK"]		= { label="额外攻击", tooltip="显示你从风怒，痛击之刃，剑系掌握等方面获得了一次额外攻击"}
obj["NOTIFICATION_ENEMY_BUFF"]			= { label="敌人获得Buff", tooltip="显示当前敌对目标获得的Buff"}
obj["NOTIFICATION_MONSTER_EMOTE"]		= { label="怪物表情", tooltip="显示当前目标怪物表情"}



obj = L.OUTLINES
obj[1] = "无"
obj[2] = "细"
obj[3] = "粗"
obj[4] = "单线"
obj[5] = "单线 细"
obj[6] = "单线 粗"

obj = L.TEXT_ALIGNS
obj[1] = "左边"
obj[2] = "中间"
obj[3] = "右边"






obj = L.ANIMATION_STYLE_DATA
obj["Angled"]		= "V型"
obj["Horizontal"]	= "水平"
obj["Parabola"]		= "抛物线"
obj["Straight"]		= "直线"
obj["Static"]		= "静止"
obj["Pow"]			= "抖动"

obj["Alternate"]	= "交替"
obj["Left"]			= "左"
obj["Right"]		= "右"
obj["Up"]			= "上"
obj["Down"]			= "下"

obj["AngleUp"]			= "V型向上"
obj["AngleDown"]		= "V型向下"
obj["GrowUp"]			= "向上增长"
obj["GrowDown"]			= "向下增长"
obj["CurvedLeft"]		= "向左抛出"
obj["CurvedRight"]		= "向右抛出"
obj["Jiggle"]			= "摇动"
obj["Normal"]			= "普通"

L.MSG_INVALID_CUSTOM_SOUND_NAME		= "无效声音名"
L.MSG_SOUND_NAME_ALREADY_EXISTS		= "声音名已经存在"
L.MSG_INVALID_SOUND_FILE			= "声音必须为OGG文件"
L.CHECKBOXES["enableSounds"]				= { label="启用声音", tooltip="当指定事件和触发器发生时播放声音"}
L.DROPDOWNS["sound"]				= { label="声音：", tooltip="选择事件发生时播放的声音"}
L.BUTTONS["addCustomSound"]			= { label="添加声音", tooltip="想声音列表添加自定义声音.\n\n警告: 声音文件必须 *在WOW运行之前* 就放置在目标文件夹内.\n\n推荐将其放置在 MikScrollingBattleText\\Sounds 文件夹."}
L.BUTTONS["customSound"]				= { tooltip="点击选择自定义声音文件" }
L.BUTTONS["playSound"]				= { label="播放", tooltip="播放选定的声音."}
L.EDITBOXES["customSoundName"]	= { label="音效名:", tooltip="用来确定音效的名字.\n\nExample: 我的音效"}
L.EDITBOXES["customSoundPath"]	= { label="音效路径:", tooltip="请将自定义音效放在 MikScrollingBattleText 之外的单独文件夹中，避免插件更新时丢失。请输入相对于 WoW 文件夹的路径，例如 Interface\\AddOns\\MySounds\\bell.ogg。"}
L.EDITBOXES["soundFile"]		= { label="声音文件：", tooltip="事件发生时播放的声音"}

L.POPUP_CONFIRM_TITLE = "确认操作"
L.PROFILE_TRANSFER = {
  exportTitle = "导出配置文件",
  importTitle = "导入配置文件",
  export = "导出",
  import = "导入",
  close = "关闭",
  selectAll = "全选",
  name = "2. 为新配置文件命名",
  copy = "复制 (Ctrl+C)",
  exportLabel = "配置文件字符串",
  importLabel = "1. 粘贴配置文件字符串",
  importAction = "导入配置文件",
  pasteHint = "点击此处并按 Ctrl+V 粘贴配置文件字符串。",
  exportHelp = "按 Ctrl+C 复制选中的配置文件字符串。",
  importHelp = "粘贴配置文件字符串，再为其取一个新名称。\n导入时会创建并选中新配置文件。",
  mediaNote = "自定义字体和音效文件必须另外安装。设置与法术可能因游戏版本或语言而异。",
  imported = "已导入配置文件：%s",
  compatibility = "此配置文件来自不同的游戏版本或语言。请检查法术设置、触发器、字体和音效。",
  errors = {
    INVALID_NAME = "请输入配置文件名称（1–64 个字符）。",
    PROFILE_EXISTS = "此配置文件已存在，请选择新名称。",
    INVALID_TEXT = "配置文件字符串无效或已损坏，请复制完整的导出内容。",
    INVALID_DATA = "配置文件包含无效或不支持的设置。",
    TOO_LARGE = "配置文件超过支持的传输大小。",
    IN_COMBAT = "请等到战斗结束后再导入配置文件。",
  },
}

-- 12.038 combat engine options
L.AURA_TRACKING_TITLE = "自定义光环显示在上方，取消勾选可隐藏。"
L.AURA_TRACKING_INPUT = "光环法术 ID 或名称"
L.AURA_TRACKING_ADD = "添加光环"
L.AURA_TRACKING_HELP = "输入游戏显示的完整法术名称，可隐藏所有等级的获得和消失通知。输入法术 ID 则只隐藏该 ID。请确认名称拼写。如果客户端支持，按名称排除也会隐藏受保护光环的文字和图标，并将所有以这种方式检查的受保护光环静音。按 ID 排除需要能读取法术 ID。勾选即可恢复显示。"
L.AURA_TRACKING_ALL_RANKS = "所有等级"
L.AURA_TRACKING_CHECKBOX = "显示此光环的获得和消失通知。"
L.AURA_TRACKING_REMOVE = "移除此自定义规则，恢复正常追踪光环。"
L.AURA_TRACKING_UNKNOWN = "未知光环"
L.AURA_TRACKING_INVALID = "请输入有效的法术 ID 或游戏显示的完整法术名称。"
L.TABS["resetBlizzardSCT"] = { label="重置暴雪战斗文字", tooltip="启用暴雪伤害数字并停用 MSBT。" }
L.CHECKBOXES["enableMSBT"] = { label="启用 MSBT 滚动战斗文字", tooltip="启用 MSBT 并关闭所有暴雪战斗文字。" }
L.NOTIFICATION_EVENTS["NOTIFICATION_PROC"] = { label="技能触发", tooltip="显示高亮提示的技能触发。" }
L.NOTIFICATION_EVENTS["NOTIFICATION_REACTIVE"] = { label="反应技能", tooltip="显示战斗中变为可用的技能。" }
L.NOTIFICATION_EVENTS["NOTIFICATION_CROWD_CONTROL"] = { label="群体控制", tooltip="显示群体控制和被打断的控制效果。" }

L.CHECKBOXES["enableBlizzardDamage"] = { label="启用暴雪战斗文字", tooltip="按下方选择的类别启用暴雪战斗文字。" }

L.CHECKBOXES["disableOutgoing"] = { label="停用输出文字", tooltip="隐藏此系统造成的伤害与治疗文字。" }

L.CHECKBOXES["disableNotifications"] = { label="停用通知", tooltip="隐藏此系统的增益、战斗提示及其他通知。" }

L.CHECKBOXES["disableIncoming"] = { label="停用承受文字", tooltip="隐藏此系统受到的伤害与治疗文字。" }

L.EVENT_CODES["RESOURCE_AMOUNT"] = "%a - 获得的资源数量。\n"
L.EVENT_CODES["RESOURCE_NAME"] = "%p - 资源名称。\n"
L.NOTIFICATION_EVENTS["NOTIFICATION_RESOURCE_GAIN"] = { label="获得资源", tooltip="显示技能与效果提供的资源。" }

L.CHECKBOXES["enableNames"] = { label="启用技能名称", tooltip="显示受到与造成伤害事件的技能名称。" }

L.TABS["sounds"] = { label="音效", tooltip="启用事件音效并添加自定义音效文件。" }

L.CHECKBOXES["lowHealthSound"] = { label="低生命值音效", tooltip="播放低生命值警告音效，最多每 8 秒一次。取消勾选时仍会显示文字警告。" }

L.CHECKBOXES["lowManaSound"] = { label="低法力值音效", tooltip="播放低法力值警告音效，最多每 8 秒一次。取消勾选时仍会显示文字警告。" }

L.RESOURCE_CHECKBOX_TITLE = "资源"
L.RESOURCE_CHECKBOX_HELP = "显示当前职业、专精或形态会使用的此类资源获取。"
L.RESOURCE_CHECKBOX_SOUND = "需要过滤隐藏的资源类型时，资源提示音会静音。"
L.RESOURCE_COMBO_POINT = "连击点数"

L.MSG_SOUND_PLAYBACK_FAILED = "无法播放声音。请检查路径，添加新音效文件后需重启魔兽世界。"
L.MSG_INVALID_SOUND_FILE = "声音必须为 .mp3 或 .ogg 文件。"
L.LANGUAGE_CURRENT = "当前游戏语言：%s（%s）"
L.LANGUAGE_INFO = "MSBT 使用游戏语言。如需更换，请在战网客户端修改游戏语言，然后重启魔兽世界。"
L.RESET_BLIZZARD_INFO = "恢复暴雪的直接伤害、持续伤害和宠物伤害文字。这将开启暴雪伤害文字并关闭 MSBT。可在“常规”中分别修改这两个选项。"
L.MSG_BLIZZARD_TEXT_RESTORED = "已恢复暴雪浮动战斗文字。"

L.TABS.profile.label = "配置文件"
L.TABS.profile.tooltip = "管理和切换配置文件。"
L.TABS.sounds.label = "声音"
L.TABS.sounds.tooltip = "设置事件音效并添加自定义声音文件。"
L.TABS.language.label = "语言"
L.TABS.language.tooltip = "查看游戏语言及 MSBT 的语言设置方式。"
L.TABS.resetBlizzardSCT.label = "重置暴雪战斗文字"
L.TABS.resetBlizzardSCT.tooltip = "开启暴雪伤害文字并关闭 MSBT。"

L.CHECKBOXES.enableMSBT.label = "启用 Mik's Scrolling Battle Text"
L.CHECKBOXES.enableMSBT.tooltip = "启用 MSBT，并关闭全部暴雪战斗文字。"
L.CHECKBOXES.enableBlizzardDamage.label = "启用暴雪战斗文字"
L.CHECKBOXES.enableBlizzardDamage.tooltip = "启用暴雪战斗文字，并使用下方的类别设置。"
L.CHECKBOXES.disableIncoming.label = "禁用承受提示"
L.CHECKBOXES.disableIncoming.tooltip = "隐藏此系统的承受伤害和治疗文字。"
L.CHECKBOXES.disableOutgoing.label = "禁用输出提示"
L.CHECKBOXES.disableOutgoing.tooltip = "隐藏此系统的输出伤害和治疗文字。"
L.CHECKBOXES.disableNotifications.label = "禁用通知"
L.CHECKBOXES.disableNotifications.tooltip = "隐藏此系统的增益、战斗提示及其他通知。"
L.CHECKBOXES.enableNames.label = "显示技能名称"
L.CHECKBOXES.enableNames.tooltip = "显示承受和输出事件的技能名称。"
L.CHECKBOXES.lowHealthSound.label = "低生命值音效"
L.CHECKBOXES.lowHealthSound.tooltip = "播放低生命值警告音，最多每 10 秒一次。取消勾选后仍显示文字警告。"
L.CHECKBOXES.lowManaSound.label = "低法力值音效"
L.CHECKBOXES.lowManaSound.tooltip = "播放低法力值警告音，最多每 10 秒一次。取消勾选后仍显示文字警告。"
L.CHECKBOXES.shortenNumbers.label = "缩短数字"
L.CHECKBOXES.shortenNumbers.tooltip = "缩写显示数字，例如 32765 显示为 33k。"
L.CHECKBOXES.groupNumbers.label = "千位分隔符"
L.CHECKBOXES.groupNumbers.tooltip = "使用千位分隔符，例如 32765 显示为 32,765。"
L.CHECKBOXES.stackSimilarHits.label = "叠加同类命中"
L.CHECKBOXES.stackSimilarHits.tooltip = "同一技能短时间内多次命中时附加命中或暴击次数。单次命中不附加次数。"
L.CHECKBOXES.currencyGains.label = "获得货币"
L.CHECKBOXES.currencyGains.tooltip = "显示获得货币时的通知。"

L.BUTTONS.resetBlizzardSCT.label = "重置暴雪战斗文字"
L.BUTTONS.resetBlizzardSCT.tooltip = "恢复暴雪浮动战斗文字设置，并停止 MSBT 对这些设置的覆盖。"

L.NOTIFICATION_EVENTS.NOTIFICATION_RESOURCE_GAIN.label = "获得资源"
L.NOTIFICATION_EVENTS.NOTIFICATION_RESOURCE_GAIN.tooltip = "显示技能和效果报告的资源获取。"
L.NOTIFICATION_EVENTS.NOTIFICATION_ITEM_COOLDOWN.label = "物品就绪"
L.NOTIFICATION_EVENTS.NOTIFICATION_ITEM_COOLDOWN.tooltip = "已使用的饰品或药水冷却结束时提示。"
L.NOTIFICATION_EVENTS.NOTIFICATION_CROWD_CONTROL.label = "控制效果"
L.NOTIFICATION_EVENTS.NOTIFICATION_CROWD_CONTROL.tooltip = "显示控制效果和施法被打断的提示。"
L.NOTIFICATION_EVENTS.NOTIFICATION_PROC.label = "技能触发"
L.NOTIFICATION_EVENTS.NOTIFICATION_PROC.tooltip = "显示高亮的技能触发提示。"
L.NOTIFICATION_EVENTS.NOTIFICATION_REACTIVE.label = "可用技能"
L.NOTIFICATION_EVENTS.NOTIFICATION_REACTIVE.tooltip = "显示战斗中变为可用的技能。"
L.NOTIFICATION_EVENTS.NOTIFICATION_PC_KILLING_BLOW.label = "玩家击杀"
L.NOTIFICATION_EVENTS.NOTIFICATION_PC_KILLING_BLOW.tooltip = "对敌对玩家造成致命一击时提示。"
L.NOTIFICATION_EVENTS.NOTIFICATION_NPC_KILLING_BLOW.label = "NPC 击杀"
L.NOTIFICATION_EVENTS.NOTIFICATION_NPC_KILLING_BLOW.tooltip = "显示 NPC 击杀及目标类型未知的击杀。"

L.INCOMING_PLAYER_EVENTS.SELF_HEAL.label = "自身治疗"
L.INCOMING_PLAYER_EVENTS.SELF_HEAL.tooltip = "显示对自身的治疗。"
L.INCOMING_PLAYER_EVENTS.SELF_HEAL_CRIT.label = "自身治疗暴击"
L.INCOMING_PLAYER_EVENTS.SELF_HEAL_CRIT.tooltip = "显示对自身的治疗暴击。"
L.INCOMING_PLAYER_EVENTS.SELF_HOT.label = "自身持续治疗"
L.INCOMING_PLAYER_EVENTS.SELF_HOT.tooltip = "显示对自身的持续治疗。"
L.INCOMING_PLAYER_EVENTS.SELF_HOT_CRIT.label = "自身持续治疗暴击"
L.INCOMING_PLAYER_EVENTS.SELF_HOT_CRIT.tooltip = "显示对自身的持续治疗暴击。"

L.PROFILE_TRANSFER.exportTitle = "导出配置文件"
L.PROFILE_TRANSFER.importTitle = "导入配置文件"
L.PROFILE_TRANSFER.export = "导出"
L.PROFILE_TRANSFER.import = "导入"
L.PROFILE_TRANSFER.close = "关闭"
L.PROFILE_TRANSFER.selectAll = "全选"
L.PROFILE_TRANSFER.name = "2. 为新配置文件命名"
L.PROFILE_TRANSFER.copy = "复制（Ctrl+C）"
L.PROFILE_TRANSFER.exportLabel = "配置字符串"
L.PROFILE_TRANSFER.importLabel = "1. 粘贴配置字符串"
L.PROFILE_TRANSFER.importAction = "导入配置文件"
L.PROFILE_TRANSFER.pasteHint = "点击此处并按 Ctrl+V 粘贴配置字符串。"
L.PROFILE_TRANSFER.exportHelp = "按 Ctrl+C 复制选中的配置字符串。"
L.PROFILE_TRANSFER.importHelp = "粘贴配置字符串，再输入新名称。导入后将创建并选中新的配置文件。"
L.PROFILE_TRANSFER.mediaNote = "自定义字体和声音文件需另外安装。不同游戏版本或语言的设置和法术可能不同。"
L.PROFILE_TRANSFER.imported = "已导入配置文件：%s"
L.PROFILE_TRANSFER.compatibility = "此配置来自不同的游戏版本或语言。请检查法术设置、触发器、字体和声音。"
L.PROFILE_TRANSFER.errors.INVALID_NAME = "请输入配置文件名称（1–64 个字符）。"
L.PROFILE_TRANSFER.errors.PROFILE_EXISTS = "此配置文件已存在，请使用其他名称。"
L.PROFILE_TRANSFER.errors.INVALID_TEXT = "配置字符串无效或已损坏，请复制完整的导出内容。"
L.PROFILE_TRANSFER.errors.INVALID_DATA = "配置中包含无效或不支持的设置。"
L.PROFILE_TRANSFER.errors.TOO_LARGE = "配置超出了支持的传输大小。"
L.PROFILE_TRANSFER.errors.IN_COMBAT = "请在战斗结束后导入配置文件。"
L.EVENT_CODES.RESOURCE_AMOUNT = "%a - 获得的资源数量。\n"
L.EVENT_CODES.RESOURCE_NAME = "%p - 资源名称。\n"

L.CUSTOM_FONTS = {
	add = "添加自定义字体",
	help = "注册已安装的字体，以便在 MSBT 的字体菜单中使用。",
	name = "字体名称：",
	nameHelp = "字体菜单中显示的名称，例如“我的字体”。",
	path = "字体路径：",
	pathHelp = "先安装字体文件，然后输入相对于游戏目录的完整路径，例如 Interface\\AddOns\\MyFonts\\MyFont.ttf。如果文件位于 MikScrollingBattleText\\Fonts，只需输入文件名。新安装的文件可能需要重启魔兽世界才能使用。",
	invalidName = "请输入字体名称。",
	duplicateName = "此字体名称已存在。",
	invalidPath = "无法加载此字体。请检查已安装的文件与路径。",
}

-- 12.055
L.MSG_CLASSIC_DESIGN = "经典"
L.DROPDOWNS["optionsDesign"] = { label="选项窗口设计：", tooltip="选择 /msbt 打开的选项窗口。" }
L.SLIDERS.lowHealthThreshold = { label="低生命值阈值 (%)", tooltip="生命值低于此百分比时显示低生命值警报。" }
L.SLIDERS.lowManaThreshold = { label="低法力值阈值 (%)", tooltip="法力值低于此百分比时显示低法力值警报。" }

-- 12.056
L.OUTGOING_PLAYER_EVENTS["OUTGOING_RANGED_DAMAGE"] = { label="远程命中", tooltip="显示远程自动攻击命中，包含魔杖射击。" }
L.OUTGOING_PLAYER_EVENTS["OUTGOING_RANGED_DAMAGE_CRIT"] = { label="远程暴击", tooltip="显示远程自动攻击暴击，包含魔杖射击。" }
L.OUTGOING_PLAYER_EVENTS["OUTGOING_RANGED_MISS"] = { label="远程未命中", tooltip="显示远程自动攻击未命中，包含魔杖射击。" }
L.NOTIFICATION_EVENTS["NOTIFICATION_ABILITY_READY"] = { label="技能可用", tooltip="玩家技能冷却结束时通知。" }

-- 12.058
L.WINDOW.subtitle = "选项 · %s"
L.WINDOW.groupDisplay = "显示"
L.WINDOW.groupEvents = "事件"
L.WINDOW.groupMore = "更多"
L.WINDOW.incoming = "承受"
L.WINDOW.incomingHint = "他人对你造成的伤害、治疗与未命中。"
L.WINDOW.outgoing = "输出"
L.WINDOW.outgoingHint = "你对他人造成的伤害、治疗与未命中。"
L.WINDOW.pet = "宠物"
L.WINDOW.petHint = "宠物造成及承受的效果。"
L.WINDOW.notifications = "通知"
L.WINDOW.notificationsHint = "增益、减益、能量、触发效果与其他通知。"
L.WINDOW.changes = "更改"
L.WINDOW.changesHint = "登录后更改的所有设置，可逐项或全部撤销。"
L.WINDOW.changesCount = "登录后的更改：%d"
L.WINDOW.noChanges = "登录后没有更改。"
L.WINDOW.unset = "-"
L.WINDOW.cancel = "取消"
L.WINDOW.cancelTooltip = "恢复为打开窗口或上次应用时的设置，然后关闭。"
L.WINDOW.apply = "应用"
L.WINDOW.applyTooltip = "保留更改。之后按取消会恢复到当前状态。"
L.WINDOW.undo = "撤销"
L.WINDOW.undoTooltip = "将此设置恢复为登录时的值。"
L.WINDOW.undoSelectedProfileTooltip = "选择登录时的配置文件；若已删除，则将其恢复。"
L.WINDOW.designSwitchPending = "切换选项窗口设计前，请先应用或放弃尚未应用的更改。"
L.WINDOW.applyAndSwitch = "应用并切换"
L.WINDOW.discardAndSwitch = "放弃并切换"
L.WINDOW.undoAll = "全部撤销"
L.WINDOW.undoAllTooltip = "将所有设置恢复为登录时的值。"
L.WINDOW.allOn = "全部启用"
L.WINDOW.allOnTooltip = "启用此页所有事件。"
L.WINDOW.allOff = "全部禁用"
L.WINDOW.allOffTooltip = "禁用此页所有事件。"
L.WINDOW.columnOn = "启用"
L.WINDOW.columnEvent = "事件"
L.WINDOW.columnPreview = "预览"
L.WINDOW.columnArea = "区域"
L.WINDOW.columnSound = "音效"
L.WINDOW.color = "颜色"
L.WINDOW.sampleName = "某人"
L.WINDOW.sampleSkill = "技能"
L.WINDOW.sampleItem = "药水"
L.WINDOW.sampleMoney = "1金23银"
L.WINDOW.headerMelee = "近战"
L.WINDOW.headerRanged = "远程"
L.WINDOW.headerSpells = "法术"
L.WINDOW.headerHealing = "治疗"
L.WINDOW.headerOther = "其他"
L.WINDOW.resources = "资源"
L.WINDOW.resourcesTooltip = "选择资源获取事件要显示的资源。"
L.WINDOW.font = "字体"
L.WINDOW.fontTooltip = "恢复为此事件的字体。"
L.WINDOW.scrollAreasHint = "设置文字的位置与滚动方式。拖动示意图中的区域即可移动。"
L.WINDOW.onScreen = "在游戏画面设置"
L.WINDOW.onScreenTooltip = "隐藏此窗口，并在游戏画面上移动滚动区域。"
L.WINDOW.resizeTooltip = "拖动调整窗口大小，右键重置大小。"
L.WINDOW.fontsColors = "字体与颜色"
L.WINDOW.fontsColorsHint = "事件与滚动区域继承的字体、部分效果与颜色。"
L.WINDOW.search = "搜索事件"
L.WINDOW.searchTooltip = "输入部分事件名称，列出所有分类中匹配的事件。"
L.WINDOW.searchHint = "显示所有分类中名称包含搜索文字的事件。"
L.WINDOW.edit = "编辑"
L.WINDOW.add = "添加"
L.WINDOW.currentProfile = "当前配置文件：%s"
L.WINDOW.noSounds = "尚无自定义音效。"
L.WINDOW.remove = "移除"
L.WINDOW.removeTooltip = "从已保存音效中移除。下次重载前，仍可在此处与其他插件选择及播放；重新添加会替换 MSBT 中的音效。"
L.WINDOW.resetProfile = "重置配置文件"
L.WINDOW.blizzardOnMe = "角色上方文字"
L.WINDOW.blizzardOnTarget = "目标上方文字"
L.WINDOW.blizzardIncomingTooltip = "暴雪显示的承受伤害、治疗与未命中文字。"
L.WINDOW.blizzardNotificationsTooltip = "暴雪在角色上方显示的其他文字，例如光环、战斗状态与获取资源。"
L.WINDOW.blizzardNumbers = "数字"
L.WINDOW.blizzardNumbersTooltip = "暴雪在目标上方显示的伤害与治疗数字。"
L.MSG_FOREVER_DESIGN = "永恒"
L.MSG_DESIGN_ASK_RELOAD = "重载界面后，游戏设置窗口才会显示新设计。现在重载？"
L.CHECKBOXES.mergePetScrollArea = { label="合并至 %s", shortLabel="合并", tooltip="禁用此宠物区域时，将其事件显示在 %s。" }
L.BUTTONS.reloadDesign = { label="重载", tooltip="重载界面后，游戏设置窗口才会显示所选设计。" }

L.CHECKBOXES.disableDamageSchoolColors = { label="禁用所有法术系别颜色", tooltip="伤害数字使用各事件所设置的颜色。" }

L.DAMAGE_COLOR_BLEED = "流血"

L.RESOURCE_SOUND_DEFAULT = "使用默认音效"
L.RESOURCE_SOUND_EDIT_DEFAULT = "默认音效"
L.RESOURCE_SOUND_EDIT_HELP = "编辑此资源的音效。"
L.RESOURCE_SOUND_MINIMUM = "最低连击点数"
L.RESOURCE_SOUND_MINIMUM_HELP = "达到此总点数时播放一次音效。请输入 1 到 99；已选择音效但此栏留空时，默认为 5。"
