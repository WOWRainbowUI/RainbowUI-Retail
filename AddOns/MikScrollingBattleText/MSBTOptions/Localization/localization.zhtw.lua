
if (GetLocale() ~= "zhTW") then return end

local L = MikSBT.translations

L.MSBT_MSBT = "戰鬥-捲動文字"

-------------------------------------------------------------------------------
-- Traditional Chinese localization
-------------------------------------------------------------------------------


L.MSG_NEW_PROFILE					= "新建記錄檔"
L.MSG_PROFILE_ALREADY_EXISTS		= "記錄檔已存在"
L.MSG_INVALID_PROFILE_NAME			= "無效的記錄檔名稱"
L.MSG_NEW_SCROLL_AREA				= "新增滾動區域"
L.MSG_SCROLL_AREA_ALREADY_EXISTS	= "此滾動區域名稱已存在"
L.MSG_INVALID_SCROLL_AREA_NAME		= "無效的滾動區名稱"
L.MSG_ACKNOWLEDGE_TEXT				= "你確定要執行這個動作嗎？"
L.MSG_NORMAL_PREVIEW_TEXT			= "一般"
L.MSG_DISPLAY_QUALITY				= "當物品為此品質時顯示提示"
L.MSG_ITEM_QUALITIES				= "物品品質"
L.MSG_ITEMS							= "物品"
L.MSG_ITEM_ALREADY_EXISTS			= "物品名已經存在."
L.MSG_INVALID_ITEM_NAME				= "無效物品名."



obj = L.TABS
obj["general"]		= { label="一般設定", tooltip="一般選項設定"}
obj["scrollAreas"]	= { label="滾動區域", tooltip="新增、刪除和設定滾動區域；移動滑鼠到按鈕上可以得到更多訊息"}
obj["events"]		= { label="事件設定", tooltip="設定承受傷害、輸出傷害和通知的事件；移動滑鼠到按鈕可得到更多訊息"}
obj["lootAlerts"]	= { label="拾取通告", tooltip="設置與拾取有關的通告"}



obj = L.CHECKBOXES

obj["disableMSBTInGroup"]		= { label="Disable MSBT In Group", tooltip="Automatically disable MSBT while in a party or raid."}
obj["stickyCrits"]				= { label="爆擊特效顯示", tooltip="使用爆擊特效來顯示致命一擊"}
obj["colorPartialEffects"]		= { label="特效著色", tooltip="設定是否開啟為部分特效指定顏色"}
obj["crushing"]					= { label="碾壓", tooltip="設定是否顯示碾壓訊息"}
obj["glancing"]					= { label="偏斜", tooltip="設定是否顯示偏斜訊息"}
obj["absorb"]					= { label="吸收", tooltip="設定是否顯示部分吸收數值"}
obj["block"]					= { label="格擋", tooltip="設定是否顯示部分格擋數值"}
obj["resist"]					= { label="抵抗", tooltip="設定是否顯示部分抵抗數值"}
obj["vulnerability"]			= { label="虛弱加成", tooltip="設定是否顯示虛弱加成數值"}
obj["overheal"]					= { label="過量治療", tooltip="設定是否顯示過量治療數值"}
obj["overkill"]					= { label="滅絕", tooltip="顯示滅絕總數."}
obj["colorUnitNames"]			= { label="名字著色", tooltip="名字使用職業顏色著色."}
obj["colorClassEntry"]			= { tooltip="啟用此職業的顏色."}
obj["enableScrollArea"]			= { tooltip="啟用滾動區域"}
obj["inheritField"]				= { label="沿用", tooltip="沿用主要字型，不勾選則無效"}
obj["hideSkillIcons"]			= { label="隱藏圖標", tooltip="滾動區域不顯示圖標."}
obj["stickyEvent"]				= { label="套用爆擊", tooltip="使用爆擊效果來顯示事件"}
obj["enableTrigger"]			= { tooltip="啟用觸發"}
obj["allPowerGains"]			= { label="所有能量獲取", tooltip="顯示所有獲取的能量包括那些戰鬥日誌中不顯示的。警告：這個選項將會大量洗頻同時無視能量門檻和抑制顯示設定\n不推薦"}
obj["abbreviateSkills"]			= { label="技能縮寫", tooltip="縮減技能名稱（僅適用於英文版）。若事件描述中加入「%sl」代碼，此選項即失效"}
obj["mergeSwings"]				= { label="合併普通攻擊", tooltip="合併極短時間內的普通攻擊傷害"}
obj["hideSkills"]				= { label="隱藏技能", tooltip="在承受傷害和輸出傷害中不顯示技能名稱。開啟此選項將使你失去某些事件自定義功能，因為它會忽略「%s」代碼"}
obj["hideNames"]				= { label="隱藏名稱", tooltip="在承受傷害和輸出傷害中不顯示單位名稱。開啟此選項將使你失去某些事件自定義功能，因為它會忽略「%n」代碼"}
obj["hideFullOverheals"]		= { label="隱藏全部過量的治療", tooltip="不顯示全部過量的治療."}
obj["hideMergeTrailer"]			= { label="隱藏合併攻擊細節", tooltip="不在合併攻擊後顯示被合併的攻擊次數及暴擊詳情"}
obj["lootedItems"]				= { label="拾取物品", tooltip="顯示物品拾取."}
obj["moneyGains"]				= { label="獲得金錢", tooltip="顯示獲得的金錢"}
obj["alwaysShowQuestItems"]		= { label="總是顯示任務物品", tooltip="總是顯示任務物品, 無論其是何品質."}
obj["enableIcons"]				= { label="啟用技能圖示", tooltip="顯示事件的技能圖示"}



obj = L.DROPDOWNS
obj["profile"]				= { label="目前記錄檔：", tooltip="設定目前記錄檔"}
obj["normalFont"]			= { label="一般傷害字型：", tooltip="選擇非爆擊傷害的字型"}
obj["critFont"]				= { label="爆擊傷害字型：", tooltip="選擇爆擊傷害的字型"}
obj["normalOutline"]		= { label="一般文字描邊：", tooltip="選擇非爆擊傷害字型的描邊樣式"}
obj["critOutline"]			= { label="爆擊文字描邊：", tooltip="選擇爆擊傷害字型的描邊樣式"}
obj["scrollArea"]			= { label="滾動區域：", tooltip="選擇滾動區域進行設定"}
obj["animationStyle"]		= { label="動畫樣式：", tooltip="滾動區域內非黏滯的動畫樣式"}
obj["stickyAnimationStyle"]	= { label="爆擊特效：", tooltip="滾動區域內爆擊特效的動畫樣式"}
obj["direction"]			= { label="方向：", tooltip="動畫的方向"}
obj["behavior"]				= { label="效果：", tooltip="動畫的效果"}
obj["textAlign"]			= { label="對齊：", tooltip="動畫文字的對齊方式"}
obj["iconAlign"]			= { label="圖標排列:", tooltip="圖標相對于文本的位置."}
obj["eventCategory"]		= { label="事件種類：", tooltip="設定事件種類"}
obj["outputScrollArea"]		= { label="輸出滾動區域：", tooltip="選擇輸出傷害滾動區域"}



obj = L.BUTTONS
obj["copyProfile"]				= { label="複製記錄檔", tooltip="複製記錄檔到新增的記錄檔中"}
obj["resetProfile"]				= { label="重置記錄檔", tooltip="重置記錄檔至默認設定"}
obj["deleteProfile"]			= { label="刪除記錄檔", tooltip="刪除記錄檔"}
obj["masterFont"]				= { label="主要字型", tooltip="設定主要字型樣式；除非另有指定，否則所有的滾動區域和事件均將使用這種字型樣式"}
obj["partialEffects"]			= { label="特效著色", tooltip="設定顯示哪些特殊戰鬥效果以及著什麼顏色"}
obj["damageColors"]				= { label="傷害著色", tooltip="設定各種傷害類型使用的顏色。"}
obj["classColors"]				= { label="職業顏色", tooltip="設置名字是否使用職業顏色著色和每種職業所用的顏色." }
obj["inputOkay"]				= { label=OKAY, tooltip="接受輸入"}
obj["inputCancel"]				= { label=CANCEL, tooltip="取消輸入"}
obj["genericSave"]				= { label=SAVE, tooltip="儲存改變"}
obj["genericCancel"]			= { label=CANCEL, tooltip="取消改變"}
obj["addScrollArea"]			= { label="新增滾動區域", tooltip="增加一個新的滾動區域以包含事件和觸發"}
obj["configScrollAreas"]		= { label="設定滾動區域", tooltip="設定普通和黏滯動畫效果，對齊，滾動區域的寬度/高度，以及區域位置"}
obj["editScrollAreaName"]		= { tooltip="編輯滾動區域名稱"}
obj["scrollAreaFontSettings"]	= { tooltip="設定字型；除非另有指定，否則此區域中所有事件均將使用這種字型樣式顯示"}
obj["deleteScrollArea"]			= { tooltip="刪除此滾動區域"}
obj["scrollAreasPreview"]		= { label="預覽", tooltip="預覽效果"}
obj["toggleAll"]				= { label="開啟/關閉所有事件", tooltip="開啟/關閉所選事件分類中所有事件顯示"}
obj["moveAll"]					= { label="移動所有事件", tooltip="移動所選事件分類中所有事件至指定滾動區域"}
obj["eventFontSettings"]		= { tooltip="設定此事件字型"}
obj["eventSettings"]			= { tooltip="設定事件效果比如輸出區域，輸出訊息，播放音效等"}
obj["itemsAllowed"]				= { label="允許物品", tooltip="總是顯示這些物品, 無論其是何物品品質."}
obj["itemExclusions"]			= { label="排除物品", tooltip="永遠不顯示這些物品."}
obj["addItem"]					= { label="增加物品", tooltip="向列表中增加新的物品."}
obj["deleteItem"]				= { tooltip="點擊刪除物品."}



obj = L.EDITBOXES
obj["copyProfile"]		= { label="新增記錄檔：", tooltip="輸入新增記錄檔的名稱"}
obj["partialEffect"]	= { tooltip="特效觸發時的提示."}
obj["scrollAreaName"]	= { label="新增滾動區域:", tooltip="新增滾動區域的名稱"}
obj["xOffset"]			= { label="X值：", tooltip="所選擇滾動區域的X值"}
obj["yOffset"]			= { label="Y值：", tooltip="所選擇滾動區域的Y值"}
obj["eventMessage"]		= { label="顯示訊息：", tooltip="事件發生時顯示的訊息"}
obj["iconSkill"]		= { label="技能圖示：", tooltip="事件發生時會顯示該技能的圖示\n\n如果沒有圖示MSBT會自動找一個圖示\n\n注意: 如果目前玩家的技能書中無該技能，必須用技能ID取代技能名稱。可以在各大網站(例：WOWhead)找到技能ID。"}
obj["itemName"]			= { label="物品名稱:", tooltip="要添加物品的名字."}



obj = L.SLIDERS
obj["animationSpeed"]		= { label="動畫速度", tooltip="設定主動畫速度\n每個滾動區域也可以設定自身獨有的速度"}
obj["normalFontSize"]		= { label="一般字型大小", tooltip="設定非爆擊字型的大小"}
obj["normalFontOpacity"]	= { label="普通字型不透明度", tooltip="設定非爆擊字型的不透明度"}
obj["critFontSize"]			= { label="一般字型大小", tooltip="設定爆擊字型大小"}
obj["critFontOpacity"]		= { label="爆擊字型不透明度", tooltip="設定爆擊字型不透明度"}
obj["scrollHeight"]			= { label="滾動高度", tooltip="滾動區域高度"}
obj["scrollWidth"]			= { label="滾動寬度", tooltip="滾動區域寬度"}
obj["scrollAnimationSpeed"]	= { label="動畫速度", tooltip="設定滾動區域內動畫速度"}
obj["dotThrottleTime"]		= { label="持續傷害抑制顯示", tooltip="在設定的秒數中造成的持續傷害將合併為一次顯示"}
obj["hotThrottleTime"]		= { label="持續治療抑制顯示", tooltip="在設定的秒數中造成的持續治療將合併為一次顯示"}
obj["powerThrottleTime"]	= { label="能量抑制顯示", tooltip="在設定的秒數中持續獲得的能量將合併為一次顯示"}


obj = L.EVENT_CATEGORIES
obj[1] = "玩家受到傷害"
obj[2] = "寵物受到傷害"
obj[3] = "玩家輸出傷害"
obj[4] = "寵物輸出傷害"
obj[5] = "訊息通知"



obj = L.EVENT_CODES
obj["DAMAGE_TAKEN"]			= "%a - 受到傷害總數.\n"
obj["HEALING_TAKEN"]		= "%a - 受到治療總數.\n"
obj["DAMAGE_DONE"]			= "%a - 輸出傷害總數.\n"
obj["HEALING_DONE"]			= "%a - 輸出治療總數.\n"
obj["ABSORBED_AMOUNT"]		= "%a - 吸收傷害總數.\n"
obj["AURA_AMOUNT"]			= "%a - 光環的堆疊數量.\n"
obj["HONOR_AMOUNT"]			= "%a - 榮譽總數.\n"
obj["REP_AMOUNT"]			= "%a - 聲望總數.\n"
obj["ITEM_AMOUNT"]			= "%a - 拾取物品的數量.\n"
obj["SKILL_AMOUNT"]			= "%a - 技能點總數.\n"
obj["EXPERIENCE_AMOUNT"]	= "%a - 獲得經驗總數.\n"
obj["PARTIAL_AMOUNT"]		= "%a - 特效觸發總數.\n"
obj["ATTACKER_NAME"]		= "%n - 攻擊者名字.\n"
obj["HEALER_NAME"]			= "%n - 治療者名字.\n"
obj["ATTACKED_NAME"]		= "%n - 被攻擊者名字.\n"
obj["HEALED_NAME"]			= "%n - 被治療著名字.\n"
obj["BUFFED_NAME"]			= "%n - 被Buff著名字.\n"
obj["UNIT_KILLED"]			= "%n - 被殺死的單位名字.\n"
obj["SKILL_NAME"]			= "%s - 技能名.\n"
obj["SPELL_NAME"]			= "%s - 法術名.\n"
obj["DEBUFF_NAME"]			= "%s - Debuff名.\n"
obj["BUFF_NAME"]			= "%s - Buff名.\n"
obj["ITEM_BUFF_NAME"]		= "%s - 物品Buff名.\n"
obj["EXTRA_ATTACKS"]		= "%s - 獲得額外攻擊的技能名.\n"
obj["SKILL_LONG"]			= "%sl - %s 全稱. 用來縮寫事件.\n"
obj["DAMAGE_TYPE_TAKEN"]	= "%t - 受到傷害類型.\n"
obj["DAMAGE_TYPE_DONE"]		= "%t - 輸出傷害類型.\n"
obj["ENVIRONMENTAL_DAMAGE"]	= "%e - 傷害來源 (掉落, 溺水, 巖漿, 等等...)\n"
obj["FACTION_NAME"]			= "%e - 聲望陣營名.\n"
obj["EMOTE_TEXT"]			= "%e - 表情文字.\n"
obj["MONEY_TEXT"]			= "%e - 獲取金錢文字.\n"
obj["ITEM_NAME"]			= "%e - 拾取物品的名稱.\n"
obj["TOTAL_ITEMS"]			= "%t - 拾取物品的總數."



obj = L.INCOMING_PLAYER_EVENTS
obj["INCOMING_DAMAGE"]						= { label="近戰傷害", tooltip="顯示被近戰傷害"}
obj["INCOMING_DAMAGE_CRIT"]					= { label="近戰爆擊", tooltip="顯示被近戰爆擊"}
obj["INCOMING_MISS"]						= { label="近戰未命中", tooltip="顯示未被近戰命中"}
obj["INCOMING_DODGE"]						= { label="近戰閃躲", tooltip="顯示閃躲近戰攻擊"}
obj["INCOMING_PARRY"]						= { label="近戰招架", tooltip="顯示招架近戰攻擊"}
obj["INCOMING_BLOCK"]						= { label="近戰格擋", tooltip="顯示格擋近戰攻擊"}
obj["INCOMING_DEFLECT"]						= { label="近戰偏斜", tooltip="顯示偏斜近戰攻擊"}
obj["INCOMING_ABSORB"]						= { label="近戰吸收", tooltip="顯示吸收近戰傷害"}
obj["INCOMING_IMMUNE"]						= { label="近戰免疫", tooltip="顯示免疫近戰傷害"}
obj["INCOMING_SPELL_DAMAGE"]				= { label="技能傷害", tooltip="顯示被技能傷害"}
obj["INCOMING_SPELL_DAMAGE_CRIT"]			= { label="技能爆擊", tooltip="顯示被技能爆擊"}
obj["INCOMING_SPELL_DOT"]					= { label="技能持續傷害", tooltip="顯示被技能持續傷害"}
obj["INCOMING_SPELL_DOT_CRIT"]				= { label="技能持續傷害暴擊", tooltip="顯示被技能持續傷害暴擊."}
obj["INCOMING_SPELL_DAMAGE_SHIELD"]			= { label="傷害護盾傷害", tooltip="顯示被傷害護盾傷害."}
obj["INCOMING_SPELL_DAMAGE_SHIELD_CRIT"]	= { label="傷害護盾爆擊", tooltip="顯示傷被害護盾爆擊."}
obj["INCOMING_SPELL_MISS"]					= { label="技能未命中", tooltip="顯示未被技能命中"}
obj["INCOMING_SPELL_DODGE"]					= { label="技能閃躲", tooltip="顯示閃躲技能攻擊"}
obj["INCOMING_SPELL_PARRY"]					= { label="技能招架", tooltip="顯示招架技能攻擊"}
obj["INCOMING_SPELL_BLOCK"]					= { label="技能格擋", tooltip="顯示格擋技能攻擊"}
obj["INCOMING_SPELL_DEFLECT"]				= { label="技能偏斜", tooltip="顯示偏斜技能"}
obj["INCOMING_SPELL_RESIST"]				= { label="法術抵抗", tooltip="顯示抵抗法術攻擊"}
obj["INCOMING_SPELL_ABSORB"]				= { label="技能吸收", tooltip="顯示吸收技能傷害"}
obj["INCOMING_SPELL_IMMUNE"]				= { label="技能免疫", tooltip="顯示免疫技能傷害"}
obj["INCOMING_SPELL_REFLECT"]				= { label="技能反射", tooltip="顯示反射技能傷害"}
obj["INCOMING_SPELL_INTERRUPT"]				= { label="法術打斷", tooltip="顯示打斷法術"}
obj["INCOMING_HEAL"]						= { label="治療", tooltip="顯示被治療"}
obj["INCOMING_HEAL_CRIT"]					= { label="爆擊治療", tooltip="顯示被治療爆擊"}
obj["INCOMING_HOT"]							= { label="持續治療", tooltip="顯示被持續治療"}
obj["INCOMING_HOT_CRIT"]					= { label="持續治療暴擊", tooltip="顯示持續治療暴擊"}
obj["INCOMING_ENVIRONMENTAL"]				= { label="環境傷害", tooltip="顯示環境傷害（如跌落，窒息，熔岩等）"}

obj = L.INCOMING_PET_EVENTS
obj["PET_INCOMING_DAMAGE"]						= { label="近戰傷害", tooltip="顯示寵物被近戰傷害"}
obj["PET_INCOMING_DAMAGE_CRIT"]					= { label="近戰爆擊", tooltip="顯示寵物被近戰爆擊"}
obj["PET_INCOMING_MISS"]						= { label="近戰未命中", tooltip="顯示寵物未被近戰命中"}
obj["PET_INCOMING_DODGE"]						= { label="近戰閃躲", tooltip="顯示寵物閃躲近戰攻擊"}
obj["PET_INCOMING_PARRY"]						= { label="近戰招架", tooltip="顯示寵物招架近戰攻擊"}
obj["PET_INCOMING_BLOCK"]						= { label="近戰格擋", tooltip="顯示寵物格擋近戰攻擊"}
obj["PET_INCOMING_DEFLECT"]						= { label="近戰偏斜", tooltip="顯示寵物偏斜近戰攻擊"}
obj["PET_INCOMING_ABSORB"]						= { label="近戰吸收", tooltip="顯示寵物吸收近戰傷害"}
obj["PET_INCOMING_IMMUNE"]						= { label="近戰免疫", tooltip="顯示寵物免疫近戰傷害"}
obj["PET_INCOMING_SPELL_DAMAGE"]				= { label="技能傷害", tooltip="顯示寵物被技能傷害"}
obj["PET_INCOMING_SPELL_DAMAGE_CRIT"]			= { label="技能爆擊", tooltip="顯示寵物被技能爆擊"}
obj["PET_INCOMING_SPELL_DOT"]					= { label="技能持續傷害", tooltip="顯示寵物被技能持續傷害"}
obj["PET_INCOMING_SPELL_DOT_CRIT"]				= { label="技能持續傷害暴擊", tooltip="顯示寵物被技能持續傷害暴擊."}
obj["PET_INCOMING_SPELL_DAMAGE_SHIELD"]			= { label="傷害護盾傷害", tooltip="顯示寵物被傷害護盾的傷害."}
obj["PET_INCOMING_SPELL_DAMAGE_SHIELD_CRIT"]	= { label="傷害護盾爆擊", tooltip="顯示寵物被傷害護盾的爆擊."}
obj["PET_INCOMING_SPELL_MISS"]					= { label="技能未命中", tooltip="顯示寵物未被技能命中"}
obj["PET_INCOMING_SPELL_DODGE"]					= { label="技能閃躲", tooltip="顯示寵物閃躲技能攻擊"}
obj["PET_INCOMING_SPELL_PARRY"]					= { label="技能招架", tooltip="顯示寵物招架技能攻擊"}
obj["PET_INCOMING_SPELL_BLOCK"]					= { label="技能格擋", tooltip="顯示寵物格擋技能攻擊"}
obj["PET_INCOMING_SPELL_DEFLECT"]				= { label="技能偏斜", tooltip="顯示寵物近戰技能"}
obj["PET_INCOMING_SPELL_RESIST"]				= { label="法術抵抗", tooltip="顯示寵物抵抗法術攻擊"}
obj["PET_INCOMING_SPELL_ABSORB"]				= { label="技能吸收", tooltip="顯示寵物吸收技能傷害"}
obj["PET_INCOMING_SPELL_IMMUNE"]				= { label="技能免疫", tooltip="顯示寵物免疫技能傷害"}
obj["PET_INCOMING_HEAL"]						= { label="治療", tooltip="顯示寵物被治療"}
obj["PET_INCOMING_HEAL_CRIT"]					= { label="治療爆擊", tooltip="顯示寵物被治療爆擊"}
obj["PET_INCOMING_HOT"]							= { label="持續治療", tooltip="顯示寵物被持續治療"}
obj["PET_INCOMING_HOT_CRIT"]					= { label="持續治療暴擊", tooltip="顯示寵物持續治療暴擊"}



obj = L.OUTGOING_PLAYER_EVENTS
obj["OUTGOING_DAMAGE"]						= { label="近戰傷害", tooltip="顯示對敵近戰傷害"}
obj["OUTGOING_DAMAGE_CRIT"]					= { label="近戰爆擊", tooltip="顯示對敵近戰爆擊"}
obj["OUTGOING_MISS"]						= { label="近戰未命中", tooltip="顯示近戰未命中敵人"}
obj["OUTGOING_DODGE"]						= { label="近戰閃躲", tooltip="顯示敵人閃躲近戰攻擊"}
obj["OUTGOING_PARRY"]						= { label="近戰招架", tooltip="顯示敵人招架近戰攻擊"}
obj["OUTGOING_BLOCK"]						= { label="近戰格擋", tooltip="顯示敵人格擋近戰攻擊"}
obj["OUTGOING_DEFLECT"]						= { label="近戰偏斜", tooltip="顯示敵人偏斜近戰攻擊"}
obj["OUTGOING_ABSORB"]						= { label="近戰吸收", tooltip="顯示敵人吸收近戰傷害"}
obj["OUTGOING_IMMUNE"]						= { label="近戰免疫", tooltip="顯示敵人免疫近戰傷害"}
obj["OUTGOING_EVADE"]						= { label="近戰閃避", tooltip="顯示敵人閃避近戰攻擊"}
obj["OUTGOING_SPELL_DAMAGE"]				= { label="技能傷害", tooltip="顯示技能傷害敵人"}
obj["OUTGOING_SPELL_DAMAGE_CRIT"]			= { label="技能爆擊", tooltip="顯示技能爆擊敵人"}
obj["OUTGOING_SPELL_DOT"]					= { label="技能持續傷害", tooltip="顯示技能持續傷害敵人"}
obj["OUTGOING_SPELL_DOT_CRIT"]				= { label="技能持續傷害暴擊", tooltip="顯示輸出技能持續傷害暴擊."}
obj["OUTGOING_SPELL_DAMAGE_SHIELD"]			= { label="傷害護盾傷害", tooltip="顯示傷害護盾的傷害."}
obj["OUTGOING_SPELL_DAMAGE_SHIELD_CRIT"]	= { label="傷害護盾爆擊", tooltip="顯示傷害護盾的爆擊."}
obj["OUTGOING_SPELL_MISS"]					= { label="技能未命中", tooltip="顯示技能未命中敵人"}
obj["OUTGOING_SPELL_DODGE"]					= { label="技能閃躲", tooltip="顯示敵人閃躲技能攻擊"}
obj["OUTGOING_SPELL_PARRY"]					= { label="技能招架", tooltip="顯示敵人招架技能攻擊"}
obj["OUTGOING_SPELL_BLOCK"]					= { label="技能格擋", tooltip="顯示敵人格擋技能攻擊"}
obj["OUTGOING_SPELL_DEFLECT"]				= { label="技能偏斜", tooltip="顯示敵人偏斜技能"}
obj["OUTGOING_SPELL_RESIST"]				= { label="法術抵抗", tooltip="顯示敵人抵抗法術攻擊"}
obj["OUTGOING_SPELL_ABSORB"]				= { label="技能吸收", tooltip="顯示敵人吸收法術傷害"}
obj["OUTGOING_SPELL_IMMUNE"]				= { label="技能免疫", tooltip="顯示敵人免疫技能傷害"}
obj["OUTGOING_SPELL_REFLECT"]				= { label="技能反射", tooltip="顯示敵人反射技能傷害"}
obj["OUTGOING_SPELL_INTERRUPT"]				= { label="法術打斷", tooltip="顯示法術攻擊被打斷"}
obj["OUTGOING_SPELL_EVADE"]					= { label="技能閃避", tooltip="顯示技能攻擊被閃避"}
obj["OUTGOING_HEAL"]						= { label="治療", tooltip="顯示治療目標"}
obj["OUTGOING_HEAL_CRIT"]					= { label="治療爆擊", tooltip="顯示爆擊治療目標"}
obj["OUTGOING_HOT"]							= { label="持續治療", tooltip="顯示持續治療目標"}
obj["OUTGOING_HOT_CRIT"]					= { label="持續治療暴擊", tooltip="顯示持續治療暴擊."}
obj["OUTGOING_DISPEL"]						= { label="淨化法術", tooltip="顯示你的淨化法術"}

obj = L.OUTGOING_PET_EVENTS
obj["PET_OUTGOING_DAMAGE"]						= { label="近戰傷害", tooltip="顯示寵物近戰傷害"}
obj["PET_OUTGOING_DAMAGE_CRIT"]					= { label="近戰爆擊", tooltip="顯示寵物近戰爆擊"}
obj["PET_OUTGOING_MISS"]						= { label="近戰未命中", tooltip="顯示寵物的近戰攻擊未命中敵人"}
obj["PET_OUTGOING_DODGE"]						= { label="近戰閃躲", tooltip="顯示寵物的近戰攻擊被閃躲"}
obj["PET_OUTGOING_PARRY"]						= { label="近戰招架", tooltip="顯示寵物的近戰攻擊被招架"}
obj["PET_OUTGOING_BLOCK"]						= { label="近戰格擋", tooltip="顯示寵物的近戰攻擊被格擋"}
obj["PET_OUTGOING_DEFLECT"]						= { label="近戰偏斜", tooltip="顯示寵物的近戰攻擊偏斜"}
obj["PET_OUTGOING_ABSORB"]						= { label="近戰吸收", tooltip="顯示寵物的近戰傷害被吸收"}
obj["PET_OUTGOING_IMMUNE"]						= { label="近戰免疫", tooltip="顯示寵物的近戰傷害被免疫"}
obj["PET_OUTGOING_EVADE"]						= { label="近戰閃避", tooltip="顯示寵物的近戰攻擊被閃避"}
obj["PET_OUTGOING_SPELL_DAMAGE"]				= { label="技能傷害", tooltip="顯示寵物的技能傷害"}
obj["PET_OUTGOING_SPELL_DAMAGE_CRIT"]			= { label="技能爆擊", tooltip="顯示寵物的技能爆擊"}
obj["PET_OUTGOING_SPELL_DOT"]					= { label="技能持續傷害", tooltip="顯示寵物技能的持續傷害"}
obj["PET_OUTGOING_SPELL_DOT_CRIT"]				= { label="技能持續傷害暴擊", tooltip="顯示寵物的技能持續傷害暴擊."}
obj["PET_OUTGOING_SPELL_DAMAGE_SHIELD"]			= { label="傷害護盾傷害", tooltip="顯示寵物的傷害護盾的傷害."}
obj["PET_OUTGOING_SPELL_DAMAGE_SHIELD_CRIT"]	= { label="傷害護盾爆擊", tooltip="顯示寵物的傷害護盾的爆擊."}
obj["PET_OUTGOING_SPELL_MISS"]					= { label="技能未命中", tooltip="顯示寵物技能攻擊未命中敵人"}
obj["PET_OUTGOING_SPELL_DODGE"]					= { label="技能閃躲", tooltip="顯示寵物的技能攻擊被閃躲"}
obj["PET_OUTGOING_SPELL_PARRY"]					= { label="技能招架", tooltip="顯示寵物的技能攻擊被招架"}
obj["PET_OUTGOING_SPELL_BLOCK"]					= { label="技能格擋", tooltip="顯示寵物的技能攻擊被格擋"}
obj["PET_OUTGOING_SPELL_DEFLECT"]				= { label="技能偏斜", tooltip="顯示寵物的技能偏斜"}
obj["PET_OUTGOING_SPELL_RESIST"]				= { label="法術抵抗", tooltip="顯示寵物的法術攻擊被抵抗"}
obj["PET_OUTGOING_SPELL_ABSORB"]				= { label="技能吸收", tooltip="顯示寵物的技能傷害被吸收"}
obj["PET_OUTGOING_SPELL_IMMUNE"]				= { label="技能免疫", tooltip="顯示寵物的技能傷害被免疫"}
obj["PET_OUTGOING_SPELL_EVADE"]					= { label="技能閃避", tooltip="顯示寵物的技能攻擊被閃避"}
obj["PET_OUTGOING_HEAL"]						= { label="治療", tooltip="顯示寵物治療"}
obj["PET_OUTGOING_HEAL_CRIT"]					= { label="治療暴擊", tooltip="顯示寵物治療暴擊"}
obj["PET_OUTGOING_HOT"]							= { label="持續治療", tooltip="顯示寵物持續治療"}
obj["PET_OUTGOING_HOT_CRIT"]					= { label="持續治療暴擊", tooltip="顯示寵物持續治療暴擊"}
obj["PET_OUTGOING_DISPEL"]						= { label="淨化法術", tooltip="顯示寵物的淨化法術"}



obj = L.NOTIFICATION_EVENTS
obj["NOTIFICATION_DEBUFF"]				= { label="Debuff", tooltip="顯示你遭受的Debuff"}
obj["NOTIFICATION_DEBUFF_STACK"]		= { label="Debuff堆疊", tooltip="顯示Debuff堆疊數量"}
obj["NOTIFICATION_BUFF"]				= { label="Buff", tooltip="顯示你得到的Buff"}
obj["NOTIFICATION_BUFF_STACK"]			= { label="Buff堆疊", tooltip="顯示Buff堆疊數量"}
obj["NOTIFICATION_ITEM_BUFF"]			= { label="物品Buff", tooltip="顯示使用物品得到的Buff"}
obj["NOTIFICATION_DEBUFF_FADE"]			= { label="Debuff消失", tooltip="顯示從你身上消失的Debuff"}
obj["NOTIFICATION_BUFF_FADE"]			= { label="Buff消失", tooltip="顯示從你身上消失的Buff"}
obj["NOTIFICATION_ITEM_BUFF_FADE"]		= { label="物品Buff消失", tooltip="顯示從你身上消失的物品Buff"}
obj["NOTIFICATION_COMBAT_ENTER"]		= { label="戰鬥開始", tooltip="顯示你已經開始戰鬥"}
obj["NOTIFICATION_COMBAT_LEAVE"]		= { label="戰鬥結束", tooltip="顯示你已經結束了戰鬥"}
obj["NOTIFICATION_HONOR_GAIN"]			= { label="獲得榮譽", tooltip="顯示你獲得榮譽"}
obj["NOTIFICATION_REP_GAIN"]			= { label="聲望提高", tooltip="顯示你的聲望提高"}
obj["NOTIFICATION_REP_LOSS"]			= { label="聲望下降", tooltip="顯示你的聲望下降"}
obj["NOTIFICATION_SKILL_GAIN"]			= { label="獲得技能點", tooltip="顯示你獲得了技能點"}
obj["NOTIFICATION_EXPERIENCE_GAIN"]		= { label="獲得經驗", tooltip="顯示你獲得了經驗值"}
obj["NOTIFICATION_PC_KILLING_BLOW"]		= { label="擊殺玩家", tooltip="顯示你擊殺了一個敵對玩家"}
obj["NOTIFICATION_NPC_KILLING_BLOW"]	= { label="擊殺NPC", tooltip="顯示擊殺 NPC 或目標類型不明的擊殺通知。"}
obj["NOTIFICATION_EXTRA_ATTACK"]		= { label="額外攻擊", tooltip="顯示你從風怒，痛擊之刃，劍系掌握等方面獲得了一次額外攻擊"}
obj["NOTIFICATION_ENEMY_BUFF"]			= { label="敵人獲得Buff", tooltip="顯示目前敵對目標獲得的Buff"}
obj["NOTIFICATION_MONSTER_EMOTE"]		= { label="怪物表情", tooltip="顯示目前目標怪物表情"}



obj = L.OUTLINES
obj[1] = "無"
obj[2] = "細"
obj[3] = "粗"
obj[4] = "單線"
obj[5] = "單線 細"
obj[6] = "單線 粗"

obj = L.TEXT_ALIGNS
obj[1] = "左邊"
obj[2] = "中間"
obj[3] = "右邊"






obj = L.ANIMATION_STYLE_DATA
obj["Angled"]		= "V型"
obj["Horizontal"]	= "水平"
obj["Parabola"]		= "拋物線"
obj["Straight"]		= "直線"
obj["Static"]		= "靜止"
obj["Pow"]			= "繃跳"

obj["Alternate"]	= "交替"
obj["Left"]			= "左"
obj["Right"]		= "右"
obj["Up"]			= "上"
obj["Down"]			= "下"

obj["AngleUp"]			= "V型向上"
obj["AngleDown"]		= "V型向下"
obj["GrowUp"]			= "漸漸向上"
obj["GrowDown"]			= "漸漸向下"
obj["CurvedLeft"]		= "弧形向左"
obj["CurvedRight"]		= "弧形向右"
obj["Jiggle"]			= "抖動"
obj["Normal"]			= "一般"

L.MSG_INVALID_CUSTOM_SOUND_NAME		= "無效聲音名"
L.MSG_SOUND_NAME_ALREADY_EXISTS		= "聲音名已經存在"
L.MSG_INVALID_SOUND_FILE			= "音效必須為OGG格式。"
L.CHECKBOXES["enableSounds"]				= { label="啟用音效", tooltip="設定是否當指定事件和觸發器發生時播放音效"}
L.DROPDOWNS["sound"]				= { label="音效：", tooltip="選擇事件發生時播放的音效"}
L.BUTTONS["addCustomSound"]			= { label="添加聲音", tooltip="想聲音列表添加自定義聲音.\n\n警告: 音效檔案必須 *在WOW運行之前* 就放置在目標檔夾內.\n\n推薦將其放置在 MikScrollingBattleText\\Sounds 文件夾."}
L.BUTTONS["customSound"]				= { tooltip="選擇自定義音效文件" }
L.BUTTONS["playSound"]				= { label="播放", tooltip="播放選定的聲音."}
L.EDITBOXES["customSoundName"]	= { label="音效名:", tooltip="用來確定音效的名字.\n\n例如: 我的音效"}
L.EDITBOXES["customSoundPath"]	= { label="音效路徑:", tooltip="請將自訂音效放在 MikScrollingBattleText 以外的獨立資料夾，以免在插件更新時遺失。請輸入相對於 WoW 資料夾的路徑，例如 Interface\\AddOns\\MySounds\\bell.ogg。"}
L.EDITBOXES["soundFile"]		= { label="音效檔：", tooltip="事件發生時播放的音效"}

L.POPUP_CONFIRM_TITLE = "確認操作"
L.PROFILE_TRANSFER = {
  exportTitle = "匯出設定檔",
  importTitle = "匯入設定檔",
  export = "匯出",
  import = "匯入",
  close = "關閉",
  selectAll = "全選",
  name = "2. 為新設定檔命名",
  copy = "複製 (Ctrl+C)",
  exportLabel = "設定檔字串",
  importLabel = "1. 貼上設定檔字串",
  importAction = "匯入設定檔",
  pasteHint = "點擊此處並按 Ctrl+V 貼上設定檔字串。",
  exportHelp = "按 Ctrl+C 複製選取的設定檔字串。",
  importHelp = "貼上設定檔字串，再為它取一個新名稱。\n匯入時會建立並選取新設定檔。",
  mediaNote = "自訂字型和音效檔必須另外安裝。設定與法術可能因遊戲版本或語言而異。",
  imported = "已匯入設定檔：%s",
  compatibility = "此設定檔來自不同的遊戲版本或語言。請檢查法術設定、觸發器、字型和音效。",
  errors = {
    INVALID_NAME = "請輸入設定檔名稱（1–64 個字元）。",
    PROFILE_EXISTS = "此設定檔已存在，請選擇新名稱。",
    INVALID_TEXT = "設定檔字串無效或已損壞，請複製完整的匯出內容。",
    INVALID_DATA = "設定檔包含無效或不支援的設定。",
    TOO_LARGE = "設定檔超過支援的傳輸大小。",
    IN_COMBAT = "請等到戰鬥結束後再匯入設定檔。",
  },
}

-- 12.038 combat engine options
L.AURA_TRACKING_TITLE = "自訂光環顯示於上方，取消勾選可隱藏。"
L.AURA_TRACKING_INPUT = "光環法術 ID 或名稱"
L.AURA_TRACKING_ADD = "新增光環"
L.AURA_TRACKING_HELP = "輸入遊戲顯示的完整法術名稱，可隱藏所有等級的獲得與消失通知。輸入法術 ID 則只隱藏該 ID。請確認名稱拼寫。若客戶端支援，按名稱排除也會隱藏受保護光環的文字與圖示，並將所有以此方式檢查的受保護光環靜音。按 ID 排除需要能讀取法術 ID。勾選即可恢復顯示。"
L.AURA_TRACKING_ALL_RANKS = "所有等級"
L.AURA_TRACKING_CHECKBOX = "顯示此光環的獲得與消失通知。"
L.AURA_TRACKING_REMOVE = "移除此自訂規則，恢復正常追蹤光環。"
L.AURA_TRACKING_UNKNOWN = "未知光環"
L.AURA_TRACKING_INVALID = "請輸入有效的法術 ID 或遊戲顯示的完整法術名稱。"
L.TABS["resetBlizzardSCT"] = { label="重設暴雪戰鬥文字", tooltip="啟用暴雪傷害數字並停用 MSBT。" }
L.CHECKBOXES["enableMSBT"] = { label="啟用 MSBT 捲動戰鬥文字", tooltip="啟用 MSBT 並關閉所有暴雪戰鬥文字。" }
L.NOTIFICATION_EVENTS["NOTIFICATION_PROC"] = { label="技能觸發", tooltip="顯示發光提示的技能觸發。" }
L.NOTIFICATION_EVENTS["NOTIFICATION_REACTIVE"] = { label="反應技能", tooltip="顯示戰鬥中變為可用的技能。" }
L.NOTIFICATION_EVENTS["NOTIFICATION_CROWD_CONTROL"] = { label="控場效果", tooltip="顯示控場與被打斷的控制效果。" }

L.CHECKBOXES["enableBlizzardDamage"] = { label="啟用暴雪戰鬥文字", tooltip="依下方選擇的類別啟用暴雪戰鬥文字。" }

L.CHECKBOXES["disableOutgoing"] = { label="停用輸出文字", tooltip="隱藏此系統造成的傷害與治療文字。" }

L.CHECKBOXES["disableNotifications"] = { label="停用通知", tooltip="隱藏此系統的增益、戰鬥提示及其他通知。" }

L.CHECKBOXES["disableIncoming"] = { label="停用承受文字", tooltip="隱藏此系統受到的傷害與治療文字。" }

L.EVENT_CODES["RESOURCE_AMOUNT"] = "%a - 獲得的資源數量。\n"
L.EVENT_CODES["RESOURCE_NAME"] = "%p - 資源名稱。\n"
L.NOTIFICATION_EVENTS["NOTIFICATION_RESOURCE_GAIN"] = { label="獲得資源", tooltip="顯示技能與效果提供的資源。" }

L.CHECKBOXES["enableNames"] = { label="啟用技能名稱", tooltip="顯示受到與造成傷害事件的技能名稱。" }

L.TABS["sounds"] = { label="音效", tooltip="啟用事件音效並加入自訂音效檔案。" }

L.CHECKBOXES["lowHealthSound"] = { label="低生命力音效", tooltip="播放低生命力警告音效，最多每 8 秒一次。取消勾選時仍會顯示文字警告。" }

L.CHECKBOXES["lowManaSound"] = { label="低法力音效", tooltip="播放低法力警告音效，最多每 8 秒一次。取消勾選時仍會顯示文字警告。" }

L.RESOURCE_CHECKBOX_TITLE = "資源"
L.RESOURCE_CHECKBOX_HELP = "顯示目前職業、專精或形態會使用的此類資源獲取。"
L.RESOURCE_CHECKBOX_SOUND = "需要過濾隱藏的資源類型時，資源提示音會靜音。"
L.RESOURCE_COMBO_POINT = "連擊點數"

L.MSG_SOUND_PLAYBACK_FAILED = "無法播放音效。請檢查路徑，新增音效檔案後需重新啟動魔獸世界。"
L.MSG_INVALID_SOUND_FILE = "音效必須為 .mp3 或 .ogg 檔案。"
L.LANGUAGE_CURRENT = "目前遊戲語言：%s（%s）"
L.LANGUAGE_INFO = "MSBT 使用遊戲語言。如需更換，請在 Battle.net 應用程式修改遊戲語言，然後重新啟動魔獸世界。"
L.RESET_BLIZZARD_INFO = "恢復暴雪的直接傷害、持續傷害和寵物傷害文字。這將啟用暴雪傷害文字並停用 MSBT。可在「一般」中分別修改這兩個選項。"
L.MSG_BLIZZARD_TEXT_RESTORED = "已恢復暴雪浮動戰鬥文字。"

L.TABS.profile.label = "設定檔"
L.TABS.profile.tooltip = "管理和切換設定檔。"
L.TABS.sounds.label = "音效"
L.TABS.sounds.tooltip = "設定事件音效並新增自訂音效檔案。"
L.TABS.language.label = "語言"
L.TABS.language.tooltip = "查看遊戲語言及 MSBT 的語言設定方式。"
L.TABS.resetBlizzardSCT.label = "重設暴雪戰鬥文字"
L.TABS.resetBlizzardSCT.tooltip = "啟用暴雪傷害文字並停用 MSBT。"

L.CHECKBOXES.enableMSBT.label = "啟用 Mik's Scrolling Battle Text"
L.CHECKBOXES.enableMSBT.tooltip = "啟用 MSBT，並停用全部暴雪戰鬥文字。"
L.CHECKBOXES.enableBlizzardDamage.label = "啟用暴雪戰鬥文字"
L.CHECKBOXES.enableBlizzardDamage.tooltip = "啟用暴雪戰鬥文字，並使用下方的類別設定。"
L.CHECKBOXES.disableIncoming.label = "停用承受提示"
L.CHECKBOXES.disableIncoming.tooltip = "隱藏此系統的承受傷害和治療文字。"
L.CHECKBOXES.disableOutgoing.label = "停用輸出提示"
L.CHECKBOXES.disableOutgoing.tooltip = "隱藏此系統的輸出傷害和治療文字。"
L.CHECKBOXES.disableNotifications.label = "停用通知"
L.CHECKBOXES.disableNotifications.tooltip = "隱藏此系統的增益、戰鬥提示及其他通知。"
L.CHECKBOXES.enableNames.label = "顯示技能名稱"
L.CHECKBOXES.enableNames.tooltip = "顯示承受和輸出事件的技能名稱。"
L.CHECKBOXES.lowHealthSound.label = "低生命值音效"
L.CHECKBOXES.lowHealthSound.tooltip = "播放低生命值警告音，最多每 10 秒一次。取消勾選後仍顯示文字警告。"
L.CHECKBOXES.lowManaSound.label = "低法力值音效"
L.CHECKBOXES.lowManaSound.tooltip = "播放低法力值警告音，最多每 10 秒一次。取消勾選後仍顯示文字警告。"
L.CHECKBOXES.shortenNumbers.label = "縮短數字"
L.CHECKBOXES.shortenNumbers.tooltip = "縮寫顯示數字，例如 32765 顯示為 33k。"
L.CHECKBOXES.groupNumbers.label = "千位分隔符號"
L.CHECKBOXES.groupNumbers.tooltip = "使用千位分隔符號，例如 32765 顯示為 32,765。"
L.CHECKBOXES.stackSimilarHits.label = "堆疊同類命中"
L.CHECKBOXES.stackSimilarHits.tooltip = "同一技能短時間內多次命中時附加命中或致命一擊次數。單次命中不附加次數。"
L.CHECKBOXES.currencyGains.label = "獲得貨幣"
L.CHECKBOXES.currencyGains.tooltip = "顯示獲得貨幣時的通知。"

L.BUTTONS.resetBlizzardSCT.label = "重設暴雪戰鬥文字"
L.BUTTONS.resetBlizzardSCT.tooltip = "恢復暴雪浮動戰鬥文字設定，並停止 MSBT 對這些設定的覆寫。"

L.NOTIFICATION_EVENTS.NOTIFICATION_RESOURCE_GAIN.label = "獲得資源"
L.NOTIFICATION_EVENTS.NOTIFICATION_RESOURCE_GAIN.tooltip = "顯示技能和效果回報的資源獲得。"
L.NOTIFICATION_EVENTS.NOTIFICATION_ITEM_COOLDOWN.label = "物品就緒"
L.NOTIFICATION_EVENTS.NOTIFICATION_ITEM_COOLDOWN.tooltip = "已使用的飾品或藥水冷卻結束時提示。"
L.NOTIFICATION_EVENTS.NOTIFICATION_CROWD_CONTROL.label = "控場效果"
L.NOTIFICATION_EVENTS.NOTIFICATION_CROWD_CONTROL.tooltip = "顯示控場效果和施法被中斷的提示。"
L.NOTIFICATION_EVENTS.NOTIFICATION_PROC.label = "技能觸發"
L.NOTIFICATION_EVENTS.NOTIFICATION_PROC.tooltip = "顯示醒目提示的技能觸發。"
L.NOTIFICATION_EVENTS.NOTIFICATION_REACTIVE.label = "可用技能"
L.NOTIFICATION_EVENTS.NOTIFICATION_REACTIVE.tooltip = "顯示戰鬥中變為可用的技能。"
L.NOTIFICATION_EVENTS.NOTIFICATION_PC_KILLING_BLOW.label = "玩家擊殺"
L.NOTIFICATION_EVENTS.NOTIFICATION_PC_KILLING_BLOW.tooltip = "對敵對玩家造成致命一擊時提示。"
L.NOTIFICATION_EVENTS.NOTIFICATION_NPC_KILLING_BLOW.label = "NPC 擊殺"
L.NOTIFICATION_EVENTS.NOTIFICATION_NPC_KILLING_BLOW.tooltip = "顯示 NPC 擊殺及目標類型未知的擊殺。"

L.INCOMING_PLAYER_EVENTS.SELF_HEAL.label = "自身治療"
L.INCOMING_PLAYER_EVENTS.SELF_HEAL.tooltip = "顯示對自身的治療。"
L.INCOMING_PLAYER_EVENTS.SELF_HEAL_CRIT.label = "自身治療致命一擊"
L.INCOMING_PLAYER_EVENTS.SELF_HEAL_CRIT.tooltip = "顯示對自身的治療致命一擊。"
L.INCOMING_PLAYER_EVENTS.SELF_HOT.label = "自身持續治療"
L.INCOMING_PLAYER_EVENTS.SELF_HOT.tooltip = "顯示對自身的持續治療。"
L.INCOMING_PLAYER_EVENTS.SELF_HOT_CRIT.label = "自身持續治療致命一擊"
L.INCOMING_PLAYER_EVENTS.SELF_HOT_CRIT.tooltip = "顯示對自身的持續治療致命一擊。"

L.PROFILE_TRANSFER.exportTitle = "匯出設定檔"
L.PROFILE_TRANSFER.importTitle = "匯入設定檔"
L.PROFILE_TRANSFER.export = "匯出"
L.PROFILE_TRANSFER.import = "匯入"
L.PROFILE_TRANSFER.close = "關閉"
L.PROFILE_TRANSFER.selectAll = "全選"
L.PROFILE_TRANSFER.name = "2. 為新設定檔命名"
L.PROFILE_TRANSFER.copy = "複製（Ctrl+C）"
L.PROFILE_TRANSFER.exportLabel = "設定字串"
L.PROFILE_TRANSFER.importLabel = "1. 貼上設定字串"
L.PROFILE_TRANSFER.importAction = "匯入設定檔"
L.PROFILE_TRANSFER.pasteHint = "點擊此處並按 Ctrl+V 貼上設定字串。"
L.PROFILE_TRANSFER.exportHelp = "按 Ctrl+C 複製選取的設定字串。"
L.PROFILE_TRANSFER.importHelp = "貼上設定字串，再輸入新名稱。匯入後會建立並選取新的設定檔。"
L.PROFILE_TRANSFER.mediaNote = "自訂字型和音效檔案需另外安裝。不同遊戲版本或語言的設定和法術可能不同。"
L.PROFILE_TRANSFER.imported = "已匯入設定檔：%s"
L.PROFILE_TRANSFER.compatibility = "此設定檔來自不同的遊戲版本或語言。請檢查法術設定、觸發器、字型和音效。"
L.PROFILE_TRANSFER.errors.INVALID_NAME = "請輸入設定檔名稱（1–64 個字元）。"
L.PROFILE_TRANSFER.errors.PROFILE_EXISTS = "此設定檔已存在，請使用其他名稱。"
L.PROFILE_TRANSFER.errors.INVALID_TEXT = "設定字串無效或已損毀，請複製完整的匯出內容。"
L.PROFILE_TRANSFER.errors.INVALID_DATA = "設定檔包含無效或不支援的設定。"
L.PROFILE_TRANSFER.errors.TOO_LARGE = "設定檔超過支援的傳輸大小。"
L.PROFILE_TRANSFER.errors.IN_COMBAT = "請在戰鬥結束後匯入設定檔。"
L.EVENT_CODES.RESOURCE_AMOUNT = "%a - 獲得的資源數量。\n"
L.EVENT_CODES.RESOURCE_NAME = "%p - 資源名稱。\n"

L.CUSTOM_FONTS = {
	add = "新增自訂字型",
	help = "註冊已安裝的字型，以便在 MSBT 的字型選單中使用。",
	name = "字型名稱：",
	nameHelp = "字型選單中顯示的名稱，例如「我的字型」。",
	path = "字型路徑：",
	pathHelp = "先安裝字型檔，然後輸入相對於遊戲目錄的完整路徑，例如 Interface\\AddOns\\MyFonts\\MyFont.ttf。若檔案位於 MikScrollingBattleText\\Fonts，只需輸入檔名。新安裝的檔案可能要重新啟動魔獸世界才能使用。",
	invalidName = "請輸入字型名稱。",
	duplicateName = "這個字型名稱已經存在。",
	invalidPath = "無法載入此字型。請檢查安裝的檔案與路徑。",
}

-- 12.055
L.MSG_CLASSIC_DESIGN = "經典"
L.DROPDOWNS["optionsDesign"] = { label="選項視窗設計：", tooltip="選擇 /msbt 開啟的選項視窗。" }
L.SLIDERS.lowHealthThreshold = { label="低生命力門檻 (%)", tooltip="生命力低於此百分比時顯示低生命力警報。" }
L.SLIDERS.lowManaThreshold = { label="低法力門檻 (%)", tooltip="法力低於此百分比時顯示低法力警報。" }

-- 12.056
L.OUTGOING_PLAYER_EVENTS["OUTGOING_RANGED_DAMAGE"] = { label="遠程命中", tooltip="顯示遠程自動攻擊命中，包含魔杖射擊。" }
L.OUTGOING_PLAYER_EVENTS["OUTGOING_RANGED_DAMAGE_CRIT"] = { label="遠程致命一擊", tooltip="顯示遠程自動攻擊致命一擊，包含魔杖射擊。" }
L.OUTGOING_PLAYER_EVENTS["OUTGOING_RANGED_MISS"] = { label="遠程未命中", tooltip="顯示遠程自動攻擊未命中，包含魔杖射擊。" }
L.NOTIFICATION_EVENTS["NOTIFICATION_ABILITY_READY"] = { label="技能可用", tooltip="玩家技能冷卻結束時通知。" }

-- 12.058
L.WINDOW.subtitle = "選項 · %s"
L.WINDOW.groupDisplay = "顯示"
L.WINDOW.groupEvents = "事件"
L.WINDOW.groupMore = "更多"
L.WINDOW.incoming = "承受"
L.WINDOW.incomingHint = "其他人對你造成的傷害、治療與未命中。"
L.WINDOW.outgoing = "輸出"
L.WINDOW.outgoingHint = "你對其他人造成的傷害、治療與未命中。"
L.WINDOW.pet = "寵物"
L.WINDOW.petHint = "寵物造成及承受的效果。"
L.WINDOW.notifications = "通知"
L.WINDOW.notificationsHint = "增益、減益、能量、觸發效果與其他通知。"
L.WINDOW.changes = "變更"
L.WINDOW.changesHint = "登入後變更的所有設定，可逐項或全部復原。"
L.WINDOW.changesCount = "登入後的變更：%d"
L.WINDOW.noChanges = "登入後沒有變更。"
L.WINDOW.unset = "-"
L.WINDOW.cancel = "取消"
L.WINDOW.cancelTooltip = "還原為開啟視窗或上次套用時的設定，然後關閉。"
L.WINDOW.apply = "套用"
L.WINDOW.applyTooltip = "保留變更。之後按取消會還原到目前狀態。"
L.WINDOW.undo = "復原"
L.WINDOW.undoTooltip = "將此設定還原為登入時的值。"
L.WINDOW.undoSelectedProfileTooltip = "選擇登入時的設定檔；若已刪除，則將它還原。"
L.WINDOW.designSwitchPending = "切換選項視窗設計前，請先套用或捨棄尚未套用的變更。"
L.WINDOW.applyAndSwitch = "套用並切換"
L.WINDOW.discardAndSwitch = "捨棄並切換"
L.WINDOW.undoAll = "全部復原"
L.WINDOW.undoAllTooltip = "將所有設定還原為登入時的值。"
L.WINDOW.allOn = "全部啟用"
L.WINDOW.allOnTooltip = "啟用此頁所有事件。"
L.WINDOW.allOff = "全部停用"
L.WINDOW.allOffTooltip = "停用此頁所有事件。"
L.WINDOW.columnOn = "啟用"
L.WINDOW.columnEvent = "事件"
L.WINDOW.columnPreview = "預覽"
L.WINDOW.columnArea = "區域"
L.WINDOW.columnSound = "音效"
L.WINDOW.color = "顏色"
L.WINDOW.sampleName = "某人"
L.WINDOW.sampleSkill = "技能"
L.WINDOW.sampleItem = "藥水"
L.WINDOW.sampleMoney = "1金23銀"
L.WINDOW.headerMelee = "近戰"
L.WINDOW.headerRanged = "遠程"
L.WINDOW.headerSpells = "法術"
L.WINDOW.headerHealing = "治療"
L.WINDOW.headerOther = "其他"
L.WINDOW.resources = "資源"
L.WINDOW.resourcesTooltip = "選擇資源獲得事件要顯示的資源。"
L.WINDOW.font = "字型"
L.WINDOW.fontTooltip = "還原為此事件的字型。"
L.WINDOW.scrollAreasHint = "設定文字的位置與捲動方式。拖曳示意圖中的區域即可移動。"
L.WINDOW.onScreen = "在遊戲畫面設定"
L.WINDOW.onScreenTooltip = "隱藏此視窗，並在遊戲畫面上移動捲動區域。"
L.WINDOW.resizeTooltip = "拖曳調整視窗大小，右鍵重設大小。"
L.WINDOW.fontsColors = "字型與顏色"
L.WINDOW.fontsColorsHint = "事件與捲動區域沿用的字型、部分效果與顏色。"
L.WINDOW.search = "搜尋事件"
L.WINDOW.searchTooltip = "輸入部分事件名稱，列出所有分類中符合的事件。"
L.WINDOW.searchHint = "顯示所有分類中名稱包含搜尋文字的事件。"
L.WINDOW.edit = "編輯"
L.WINDOW.add = "新增"
L.WINDOW.currentProfile = "目前設定檔：%s"
L.WINDOW.noSounds = "尚無自訂音效。"
L.WINDOW.remove = "移除"
L.WINDOW.removeTooltip = "從已儲存音效中移除。下次重新載入前，仍可在此處與其他插件選取及播放；重新新增會取代 MSBT 中的音效。"
L.WINDOW.resetProfile = "重設設定檔"
L.WINDOW.blizzardOnMe = "角色上方文字"
L.WINDOW.blizzardOnTarget = "目標上方文字"
L.WINDOW.blizzardIncomingTooltip = "暴雪顯示的承受傷害、治療與未命中文字。"
L.WINDOW.blizzardNotificationsTooltip = "暴雪在角色上方顯示的其他文字，例如光環、戰鬥狀態與獲得資源。"
L.WINDOW.blizzardNumbers = "數字"
L.WINDOW.blizzardNumbersTooltip = "暴雪在目標上方顯示的傷害與治療數字。"
L.MSG_FOREVER_DESIGN = "永恆"
L.MSG_DESIGN_ASK_RELOAD = "重新載入介面後，遊戲設定視窗才會顯示新設計。現在重新載入？"
L.CHECKBOXES.mergePetScrollArea = { label="合併至 %s", shortLabel="合併", tooltip="停用此寵物區域時，將其事件顯示在 %s。" }
L.BUTTONS.reloadDesign = { label="重新載入", tooltip="重新載入介面後，遊戲設定視窗才會顯示所選設計。" }

L.CHECKBOXES.disableDamageSchoolColors = { label="停用所有法術系別顏色", tooltip="傷害數字使用各事件所設定的顏色。" }

L.DAMAGE_COLOR_BLEED = "流血"

L.RESOURCE_SOUND_DEFAULT = "使用預設音效"
L.RESOURCE_SOUND_EDIT_DEFAULT = "預設音效"
L.RESOURCE_SOUND_EDIT_HELP = "編輯此資源的音效。"
L.RESOURCE_SOUND_MINIMUM = "最低連擊點數"
L.RESOURCE_SOUND_MINIMUM_HELP = "達到此總點數時播放一次音效。請輸入 1 到 99；已選取音效但此欄留空時，預設為 5。"
