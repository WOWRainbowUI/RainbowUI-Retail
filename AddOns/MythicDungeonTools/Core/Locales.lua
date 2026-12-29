local _, MDT = ...

-- Core translations, with the existing Chinese settings/controller messages.
local translations = {
  zhCN = {
    ["Click to toggle AddOn Window"] = "点击打开/关闭插件窗口",
    ["Enable and Reload"] = "启用并重新加载",
    ["Enemy Info NPC Enemy Forces"] = "敌方部队",
    ["MDT Set Focus Macro"] = "MDT 设置焦点宏",
    ["MDT: Use /mdt minimap to show the minimap icon again"] = "MDT：输入 /mdt minimap 可再次显示小地图按钮",
    ["Middle-click to disable Minimap Button"] = "鼠标中键点击禁用小地图按钮",
    ["MythicDungeonTools UI is disabled. Enable it and reload the interface?"] = "地城规划工具的界面模块已禁用。要启用并重新加载界面吗？",
    ["Right-click to lock Minimap Button"] = "右键单击锁定小地图按钮",
    ["Toggle MDT"] = "打开/关闭 MDT",
    ["chatNoninteractiveWarning"] = "警告：你的聊天窗口启用了“使其不可交互”，你将无法点击聊天信息内的MDT路线。",
    ["combatLoggingRequestedOff"] = "%s 请求关闭战斗日志。",
    ["combatLoggingRequestedOn"] = "%s 请求开启战斗日志。",
    ["dungeonResetAnnouncement"] = "<地下城已重置！>",
    ["focusMarkerChatAnnouncement"] = "我的焦点标记是 {rt%d}",
    ["incompatibleVersionError"] = "此Mythic Dungeon Tools(MDT)与你当前魔兽世界版本不兼容。",
    ["unknown error"] = "未知错误",
    ["|cffffd100MDT:|r Failed to load UI%s: %s"] = "|cffffd100MDT:|r 无法加载界面%s：%s",
    ["|cffffd100MDT:|r UI method unavailable: "] = "|cffffd100MDT:|r 界面方法不可用：",
  },
  zhTW = {
    ["Click to toggle AddOn Window"] = "左鍵: 開啟/關閉主視窗",
    ["Enable and Reload"] = "啟用並重新載入",
    ["Enemy Info NPC Enemy Forces"] = "敵方部隊",
    ["MDT Set Focus Macro"] = "MDT 設定專注目標巨集",
    ["MDT: Use /mdt minimap to show the minimap icon again"] = "MDT：輸入 /mdt minimap 可再次顯示小地圖按鈕",
    ["Middle-click to disable Minimap Button"] = "中鍵: 停用小地圖按鈕",
    ["MythicDungeonTools UI is disabled. Enable it and reload the interface?"] = "地城規劃工具的介面模組已停用。要啟用並重新載入介面嗎？",
    ["Right-click to lock Minimap Button"] = "右鍵: 鎖定小地圖按鈕",
    ["Toggle MDT"] = "切換顯示 MDT",
    ["chatNoninteractiveWarning"] = "聊天視窗目前設定為無法互動，你將無法點擊 MDT 路線。",
    ["combatLoggingRequestedOff"] = "%s 要求關閉戰鬥紀錄。",
    ["combatLoggingRequestedOn"] = "%s 要求開啟戰鬥紀錄。",
    ["dungeonResetAnnouncement"] = "<地城已重置！>",
    ["focusMarkerChatAnnouncement"] = "我的專注目標標記是 {rt%d}",
    ["incompatibleVersionError"] = "此版本的《魔獸世界》與 Mythic Dungeon Tools 不相容。",
    ["unknown error"] = "未知錯誤",
    ["|cffffd100MDT:|r Failed to load UI%s: %s"] = "|cffffd100MDT:|r 無法載入介面%s：%s",
    ["|cffffd100MDT:|r UI method unavailable: "] = "|cffffd100MDT:|r 介面方法無法使用：",
  },
}

for key, value in pairs(translations[GAME_LOCALE or GetLocale()] or {}) do MDT.L[key] = value end
