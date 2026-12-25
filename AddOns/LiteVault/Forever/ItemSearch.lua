-- Forever/ItemSearch.lua - a search box in Retail's Bags window (Bags.lua) that
-- finds an item in every character's saved bags, bank and worn gear.
local addonName, lv = ...

local MIN_LENGTH, MAX_ROWS = 2, 200
local ROW_HEIGHT = 34

local TEXTS = {
    enUS = { "Equipped", "Found: %d", "No character has this item. A bank is only searched after you open it on that character." },
    deDE = { "Angelegt", "Gefunden: %d", "Kein Charakter hat diesen Gegenstand. Eine Bank wird erst durchsucht, nachdem du sie mit dem Charakter geöffnet hast." },
    frFR = { "Équipé", "Trouvés : %d", "Aucun personnage ne possède cet objet. Une banque n'est fouillée qu'après avoir été ouverte avec ce personnage." },
    esES = { "Equipado", "Encontrados: %d", "Ningún personaje tiene este objeto. Un banco solo se busca después de abrirlo con ese personaje." },
    ptBR = { "Equipado", "Encontrados: %d", "Nenhum personagem tem este item. Um banco só é pesquisado depois de aberto com esse personagem." },
    ruRU = { "Надето", "Найдено: %d", "Этого предмета нет ни у одного персонажа. Банк учитывается только после того, как персонаж его откроет." },
    zhCN = { "已装备", "找到：%d", "没有角色拥有此物品。只有在该角色打开过银行后，才会搜索其银行。" },
    zhTW = { "已裝備", "找到：%d", "沒有角色擁有此物品。只有在該角色打開過銀行後，才會搜尋其銀行。" },
    koKR = { "착용 중", "찾음: %d", "이 아이템을 가진 캐릭터가 없습니다. 은행은 해당 캐릭터로 연 뒤에만 검색됩니다." },
}
for locale, data in pairs(lv.LocaleData or {}) do
    data.LABEL_EQUIPPED, data.TEXT_SEARCH_FOUND, data.TEXT_SEARCH_NONE = unpack(TEXTS[locale] or TEXTS.enUS)
end
if lv.ReloadLocales then lv.ReloadLocales() end
local L = lv.L

-- ============================================================
-- SEARCH
-- ============================================================

-- string.lower only knows A-Z; this adds accented Latin and Russian letters.
local function Lower(text)
    text = text:lower()
    text = text:gsub("\195([\128-\158])", function(c) return c ~= "\151" and "\195" .. string.char(c:byte() + 32) or nil end)
    text = text:gsub("\208([\144-\159])", function(c) return "\208" .. string.char(c:byte() + 32) end)
    text = text:gsub("\208([\160-\175])", function(c) return "\209" .. string.char(c:byte() - 32) end)
    return text
end

local PLACES = { { "bags", "BUTTON_BAGS" }, { "bank", "BUTTON_BANK" }, { "gear", "LABEL_EQUIPPED" } }

-- One result for each item, character and place; stacks are added up.
function lv.SearchItems(text)
    local wanted, results = Lower(text), {}
    for charKey, data in pairs(LiteVaultDB) do
        if lv.IsLiteVaultCharacterRecord(charKey, data) then
            for order, place in ipairs(PLACES) do
                local byName = {}
                for _, item in ipairs(data[place[1]] or {}) do
                    local name = item.name or tostring(item.link or ""):match("%[(.-)%]") -- gear is saved without a name
                    if name and Lower(name):find(wanted, 1, true) then
                        local result = byName[name]
                        if not result then
                            result = { name = name, link = item.link, icon = item.icon, quality = item.quality, count = 0,
                                character = lv.GetCharacterName(charKey), class = data.class, place = place[2], order = order }
                            byName[name] = result
                            results[#results + 1] = result
                        end
                        result.count = result.count + (item.count or 1)
                    end
                end
            end
        end
    end
    table.sort(results, function(a, b)
        if a.name ~= b.name then return a.name < b.name end
        if a.character ~= b.character then return a.character < b.character end
        return a.order < b.order
    end)
    return results
end

-- ============================================================
-- THE BAGS WINDOW
-- ============================================================

local function CreateRow(list, index)
    local row = CreateFrame("Button", nil, list.child)
    row:SetSize(list.width, ROW_HEIGHT)
    row:SetPoint("TOPLEFT", 0, -(index - 1) * ROW_HEIGHT)
    row.hover = row:CreateTexture(nil, "BACKGROUND")
    row.hover:SetAllPoints()
    row.hover:SetColorTexture(1, 1, 1, 0.06)
    row.hover:Hide()
    row.icon = row:CreateTexture(nil, "ARTWORK")
    row.icon:SetSize(28, 28)
    row.icon:SetPoint("LEFT", 2, 0)
    row.count = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    row.count:SetPoint("TOPRIGHT", -6, -3)
    row.name = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    row.name:SetPoint("TOPLEFT", row.icon, "TOPRIGHT", 8, -1)
    row.name:SetPoint("RIGHT", row.count, "LEFT", -6, 0)
    row.name:SetJustifyH("LEFT")
    row.name:SetWordWrap(false)
    row.owner = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    row.owner:SetPoint("BOTTOMLEFT", row.icon, "BOTTOMRIGHT", 8, 0)
    row.owner:SetPoint("RIGHT", -6, 0)
    row.owner:SetJustifyH("LEFT")
    row.owner:SetWordWrap(false)
    row:SetScript("OnEnter", function(self)
        self.hover:Show()
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        if self.link then GameTooltip:SetHyperlink(self.link) else GameTooltip:SetText(self.name:GetText()) end
        GameTooltip:Show()
    end)
    row:SetScript("OnLeave", function(self)
        self.hover:Hide()
        GameTooltip:Hide()
    end)
    return row
end

local function ShowResults(panel, text)
    local list, results = panel.searchList, lv.SearchItems(text)
    local shown = math.min(#results, MAX_ROWS)
    for i = 1, shown do
        local result = results[i]
        local row = list.rows[i] or CreateRow(list, i)
        list.rows[i] = row
        row.link = result.link
        row.icon:SetTexture((result.icon and result.icon ~= 0) and result.icon or "Interface\\Icons\\INV_Misc_QuestionMark")
        row.name:SetText(result.name)
        local r, g, b = C_Item.GetItemQualityColor(result.quality or 1)
        row.name:SetTextColor(r, g, b)
        row.count:SetText(result.count > 1 and "x" .. BreakUpLargeNumbers(result.count) or "")
        local color = C_ClassColor.GetClassColor(result.class)
        row.owner:SetText((color and color:WrapTextInColorCode(result.character) or result.character) .. lv.TextSeparator() .. L[result.place])
        row:Show()
    end
    for i = shown + 1, #list.rows do list.rows[i]:Hide() end
    list.child:SetSize(list.width, math.max(1, shown * ROW_HEIGHT))
    -- Loot can refresh the list while you read it: stay where you were.
    list:SetVerticalScroll(list.text == text and math.min(list:GetVerticalScroll(), math.max(0, shown * ROW_HEIGHT - list:GetHeight())) or 0)
    list.text = text

    panel.title:SetText(L["LABEL_ALL_CHARACTERS"])
    panel.slotInfo:SetText(string.format(L["TEXT_SEARCH_FOUND"], #results))
    panel.slotMeta:SetText("")
    panel.emptyText:SetText(L["TEXT_SEARCH_NONE"])
    panel.emptyText:SetShown(shown == 0)
end

local OpenBagPanel, RefreshLocale = lv.OpenBagPanel, lv.RefreshBagPanelLocale

-- Shows the results while something is typed, else the character's own items.
local function Update(panel)
    local text = (panel.search:GetText() or ""):match("^%s*(.-)%s*$")
    local searching = #text >= MIN_LENGTH
    panel.scrollFrame:SetShown(not searching)
    panel.searchList:SetShown(searching)
    if searching then
        ShowResults(panel, text)
    else
        panel.searchList.text = nil
        RefreshLocale() -- puts the character's title and slot count back
        panel.emptyText:SetShown(panel.isEmpty)
    end
end

local function AddSearch(panel)
    local list = CreateFrame("ScrollFrame", nil, panel)
    list:SetPoint("TOPLEFT", 12, -96)
    list:SetPoint("BOTTOMRIGHT", -12, 12)
    list:Hide()
    list.width, list.rows = panel:GetWidth() - 24, {}
    list.child = CreateFrame("Frame", nil, list)
    list.child:SetSize(list.width, 1)
    list:SetScrollChild(list.child)
    list:EnableMouseWheel(true)
    list:SetScript("OnMouseWheel", function(self, delta)
        local most = math.max(0, self.child:GetHeight() - self:GetHeight())
        self:SetVerticalScroll(math.max(0, math.min(most, self:GetVerticalScroll() - delta * ROW_HEIGHT * 2)))
    end)
    panel.searchList = list

    local search = CreateFrame("EditBox", nil, panel, "SearchBoxTemplate")
    search:SetAutoFocus(false)
    search:SetHeight(20)
    search:SetPoint("LEFT", panel.tabs[#panel.tabs], "RIGHT", 16, 0)
    search:SetPoint("RIGHT", panel, "RIGHT", -14, 0)
    search:HookScript("OnTextChanged", function() Update(panel) end)
    panel.search = search

    for _, tab in ipairs(panel.tabs) do
        tab:HookScript("OnClick", function() search:SetText("") end)
    end
    panel:HookScript("OnHide", function()
        search:SetText("")
        search:ClearFocus()
    end)
end

-- Retail's window opens as always. A character picked from its card clears the
-- search; a refresh after looting (keepOpen) keeps it.
function lv.OpenBagPanel(charKey, keepOpen)
    OpenBagPanel(charKey, keepOpen)
    local panel = lv.LVBagPanel
    if not (panel and panel:IsShown()) then return end
    panel.isEmpty = panel.emptyText:IsShown()
    if not panel.search then AddSearch(panel) end
    if not keepOpen then panel.search:SetText("") end
    Update(panel)
end

function lv.RefreshBagPanelLocale()
    RefreshLocale()
    local panel = lv.LVBagPanel
    if panel and panel.search and panel:IsShown() then Update(panel) end
end
