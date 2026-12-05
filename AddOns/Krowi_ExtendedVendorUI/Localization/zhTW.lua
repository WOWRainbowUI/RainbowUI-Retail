local _, addon = ...
local L = addon.Localization.NewLocale("zhTW")
if not L then return end

KrowiEVU.PluginsApi:LoadPluginLocalization(L)

-- [[ Everything after this line is automatically generated from CurseForge and is not meant for manual edit - SOURCETOKEN - AUTOGENTOKEN ]] --

-- [[ Exported at 2026-01-15 22-18-37 ]] --
L["Are you sure you want to hide the options button?"] = [=[確定要隱藏選項按鈕嗎？
選項按鈕可透過 {gameMenu} {arrow} {interface} {arrow} {addOns} {arrow} {addonName} {arrow} {general} {arrow} {options} 重新顯示]=]
L["Arsenals"] = "武備庫"
L["Both"] = "兩者皆是"
L["Bulk Purchase"] = "大量購買"
L["Buy"] = "購買"
L["Columns"] = "直欄"
L["Columns first"] = "先直欄後橫列"
L["Custom"] = "自訂"
L["Default filters"] = "預設篩選"
L["Deselect All"] = "取消全選"
L["Direction"] = "方向"
L["Enable bulk purchase"] = "啟用大量購買"
L["Enable bulk purchase Desc"] = "Shift點擊商人物品以開啟大量購買視窗。"
L["Ensembles"] = "整體造型"
L["Enter housing quantity"] = "輸入房屋數量 (1-999)："
L["Enter number of columns"] = "輸入直欄數 (2-99)："
L["Enter number of rows"] = "輸入橫列數 (1-99)："
L["Filters"] = "篩選"
L["Have"] = "擁有"
L["Hide collected"] = "隱藏已收集"
L["Housing"] = "房屋"
L["Housing Quantity"] = "房屋數量"
L["Icon Left click"] = "開啟商人視窗選項"
L["Icon Right click"] = "開啟選項"
L["Illusions"] = "幻象（實驗性功能）"
L["Max"] = "最大值"
L["Maximum purchase"] = "最大購買數量"
L["Mounts"] = "坐騎"
L["Need"] = "需要"
L["Only show"] = "僅顯示"
L["Options button"] = "選項按鈕"
L["Options Desc"] = "開啟選項，這些選項也可透過商人視窗中的選項按鈕開啟。"
L["Other"] = "其他"
L["Partial stack"] = "部分堆疊"
L["Pets"] = "寵物"
L["Plugin_CanIMogIt_Desc"] = [=[此插件修正了套用不同篩選時，商人物品上的疊加圖示。
沒有可用選項。]=]
L["Plugin_CanIMogIt_Name"] = "Can I Mog It"
L["Plugin_ElvUI_Desc"] = [=[以下每個選項皆由 ElvUI 控制，僅供參考。
若要變更這些設定，請前往遊戲選單 -> ElvUI -> 外觀，並勾選所需選項。請參閱下方各選項說明以了解需勾選的項目。
]=]
L["Plugin_ElvUI_Name"] = "ElvUI"
L["Plugin_ElvUI_SkinMerchant"] = "商人視窗外觀"
L["Plugin_ElvUI_SkinMerchant_Desc"] = [=[將 ElvUI 外觀套用至商人視窗。
-> 暴雪介面 + 商人視窗]=]
L["Plugin_ElvUI_SkinMiscFrames"] = "其他視窗外觀"
L["Plugin_ElvUI_SkinMiscFrames_Desc"] = [=[將 ElvUI 外觀套用至篩選選單與選項選單。
-> 暴雪介面 + 其他視窗]=]
L["Plugin_ElvUI_SkinTooltip"] = "提示框外觀"
L["Plugin_ElvUI_SkinTooltip_Desc"] = [=[將 ElvUI 外觀套用至浮動提示資訊。
-> 暴雪介面 + 提示框]=]
L["Recipes"] = "配方"
L["RememberFilter"] = "記住篩選條件"
L["RememberSearch"] = "記住搜尋內容"
L["RememberSearchBetweenVendors"] = "在不同商人之間記住搜尋內容"
L["Rows"] = "橫列"
L["Rows first"] = "先橫列後直欄"
L["Select All"] = "全選"
L["Set custom"] = "設定自訂值"
L["Show Hide option"] = "顯示「{hide}」選項"
L["Show Hide option Desc"] = "在 {optionsButton} 下拉選單中顯示「{hide}」選項。"
L["Show options button"] = "顯示選項按鈕"
L["Show options button Desc"] = "顯示 / 隱藏商人視窗中的選項按鈕。"
L["Show purchase confirmation"] = "顯示購買確認"
L["Show purchase confirmation Desc"] = "購買超過一疊數量時顯示確認對話框。"
L["Stack"] = "疊"
L["Stack purchase"] = "整疊購買"
L["Stack size"] = "疊加上限"
L["Token Banner"] = "代幣橫幅"
L["Token Format"] = "代幣格式"
L["Toys"] = "玩具"
L["Vendor has"] = "商人擁有"
L["You can afford"] = "您可負擔"
L["You can fit"] = "您可容納"
L["Plugin_EllesmereUI_Name"] = "EllesmereUI"

L["Plugin_GW2UI_Name"] = "GW2 UI"

L["Plugin_EllesmereUI_Desc"] = "此整合會將 EllesmereUI 的商人外觀與物品等級套用至商人物品。\n\n沒有可調整的選項。"

L["Plugin_EllesmereUI_ListModeNotLoaded"] = "商人介面增強無法搭配 EllesmereUI 的商人清單模式使用，因此未載入。\n\n若要使用商人介面增強，請關閉 EllesmereUI 商人選項中的「Show As List」。"

L["Plugin_GW2UI_Desc"] = "此整合會將 GW2 UI 的商人外觀套用至商人物品。\n\n沒有可調整的選項。"

L["ForeverGamepadNotLoaded"] = "商人介面增強不支援 WoW Forever 的控制器介面，因此未載入。若要使用，請在遊戲選項的控制器頁面關閉控制器介面，然後輸入 /reload。"

L["ForeverGamepadReload"] = "WoW Forever 的控制器介面已啟用，商人介面增強不支援此介面。請輸入 /reload，改用暴雪商人視窗。"

L["Gear"] = "裝備"

L["Gold total"] = "金幣總額"

L["Hide currencies you have none of"] = "隱藏未持有的貨幣"

L["Hide sub-optimal armor"] = "隱藏非最佳護甲類型"

L["Minimum quality"] = "最低品質"

L["Only usable items"] = "只顯示可使用的物品"

L["Recipes my other characters know"] = "其他角色已學會的配方"

L["Plugin_TransmogLootHelper_Name"] = "Transmog Loot Helper"

L["Plugin_TransmogLootHelper_Desc"] = "此整合會在翻頁、更改篩選或搜尋時，更新 Transmog Loot Helper 在商人物品上顯示的圖示。需要 Transmog Loot Helper 12.1.5-02 或更新版本。\n\n沒有可調整的選項。"

-- v24.2
L["Nothing to repair"] = "沒有需要修理的物品"
L["Plugin_Scrap_Desc"] = "此整合會在經典版將 Scrap 按鈕保留在商人視窗內，位於修理按鈕旁。\n\n沒有可調整的選項。"
L["Plugin_Scrap_Name"] = "Scrap"
L["Repair all items with guild money"] = "使用公會資金修理所有物品"
L["Reverse order"] = "反向排序"
L["Sort by"] = "排序依據"
L["Sort_GoldPrice"] = "金幣價格"
L["Sort_Quality"] = "品質"
L["Sort_TokenPrice"] = "代幣價格"
L["Sort_Vendor"] = "商人原始順序"

-- 新版顯示文字
L["Collected items"] = "已收集物品"
L["Custom color Desc"] = "外觀設為自訂顏色時，設定已收集物品的標記顏色。"
L["Mark collected items"] = "標記已收集物品"
L["Mark collected items Desc"] = "標記未被「隱藏已收集」選項隱藏、仍留在商人清單中的已收集物品。載入 Already Known 時預設啟用。"
L["Mark color"] = "顏色"
L["Mark look"] = "外觀"
L["Mark look Desc"] = "設定已收集物品的標記方式：彩色（綠色，或載入 Already Known 時使用其顏色與灰色設定）、如已學會的傳家寶般顯示為灰色，或使用自選顏色。"
L["MarkLook_Color"] = "彩色"
L["MarkLook_Custom"] = "自訂顏色"
L["MarkLook_Gray"] = "灰色"

L["Enter the maximum item level"] = "輸入最高物品等級 (0 為關閉):"
L["Enter the minimum item level"] = "輸入最低物品等級 (0 為關閉):"
L["Maximum item level"] = "最高物品等級"
L["Minimum item level"] = "最低物品等級"

-- Rainbow UI: window movement and resize options.
L["Make Window Movable"] = "允許移動視窗"
L["Make Window Movable Desc"] = "允許拖曳商人視窗的背景，將視窗放到想要的位置。暴雪的其他視窗仍會在原本位置旁開啟。"
L["Movable"] = "可移動"
L["Moved by other addon"] = "商人視窗由 {addon} 移動，是否允許拖曳取決於該插件的設定。"
L["Remember Window Position"] = "記住視窗位置"
L["Remember Window Position Desc"] = "記住上次移動商人視窗的位置，重新載入、登出及切換角色後仍會保留。關閉時，移動後的位置只會保留到下次重新載入；同時會將視窗移回暴雪預設位置。"
L["Reset Position"] = "重設位置"
L["Reset Position Desc"] = "將商人視窗移回暴雪預設位置。"
L["Reset Position other addon"] = "{addon} 在本次登入移動的視窗，會保持原位直到重新載入。"
L["Resize grip"] = "調整大小"
L["Resize grip Desc"] = "拖曳以增加或減少欄數與列數。"
L["Window"] = "視窗"
