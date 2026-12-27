local addonName, ns = ...
local CCS = ns.CCS

if CCS.CurrentVersion ~= CCS.RETAIL then
    return
end

local option = function(key) return CCS:GetOptionValue(key) end
local L = ns.L  -- grab the localization table

local module = {
    Name = "characterSheet",
    CompatibleVersions = { CCS.RETAIL },
}
CCS.Modules[module.Name] = module

local modbg = _G["CharacterModelFramebg"] or CreateFrame("Frame", "CharacterModelFramebg", CharacterModelScene)
local modtex = _G["CharacterModelFramebgtex"] or modbg:CreateTexture("CharacterModelFramebgtex", "BACKGROUND")    
local modtex2 = _G["CharacterModelFramebgtex2"] or modbg:CreateTexture("CharacterModelFramebgtex2", "ARTWORK")    
local modelbtn = _G["CCS_clk_Btn"] or CreateFrame("Button", "CCS_clk_Btn", PaperDollFrame)
local modelbtnfont1 = _G["CCS_clk_Btnfs1"] or modelbtn:CreateFontString("CCS_clk_Btnfs1")
local ccs_cshow
local ReputationFrame_Update
local function hookfix() 

    if C_AddOns.IsAddOnLoaded("ClassCodex") == true and option("showm_sp_onopen") == true then
        if ClassCodexPanel then ClassCodexPanel:Hide() end
    end

    if not CCS.AreSecretsDisabled() and _G["ccsm_sf"] and (option("showm_sp_onopen") == true) and (UnitLevel("player") == CCS.MaxLevel)then
            _G["ccsm_sf"]:Show()
            _G["ccs_sf"]:Hide()             
    elseif _G["ccsm_sf"] and not CCS.AreSecretsDisabled() then
        _G["ccsm_sf"]:Hide()
    end

    if CCS.activeClickedRow then
        CCS.activeClickedRow.clicked = false
        CCS.activeClickedRow.highlight:Hide()
        CCS.activeClickedRow = nil
    end

    -- This is mostly to adjust for addons like ElvUI that make changes to the character frame.  Ensures better compatibility.
    if CharacterFrame.shadow then CharacterFrame.shadow:Hide() end
    if CharacterFrame.Center then CharacterFrame.Center:SetTexture(""); CharacterFrame.Center:Hide() end
    if CharacterFrame.LeftEdge then CharacterFrame.LeftEdge:SetTexture(""); CharacterFrame.LeftEdge:Hide() end
    if CharacterFrame.RightEdge then CharacterFrame.RightEdge:SetTexture(""); CharacterFrame.RightEdge:Hide() end
    if CharacterFrame.BottomEdge then CharacterFrame.BottomEdge:SetTexture(""); CharacterFrame.BottomEdge:Hide() end
    if CharacterFrame.TopEdge then CharacterFrame.TopEdge:SetTexture(""); CharacterFrame.TopEdge:Hide() end
    if CharacterFrame.BottomRightCorner then CharacterFrame.BottomRightCorner:SetTexture(""); CharacterFrame.BottomRightCorner:Hide() end
    if CharacterFrame.BottomLeftCorner then CharacterFrame.BottomLeftCorner:SetTexture(""); CharacterFrame.BottomLeftCorner:Hide() end
    if CharacterFrame.TopRightCorner then CharacterFrame.TopRightCorner:SetTexture(""); CharacterFrame.TopRightCorner:Hide() end
    if CharacterFrame.TopLeftCorner then CharacterFrame.TopLeftCorner:SetTexture(""); CharacterFrame.TopLeftCorner:Hide() end
    if CharacterFrameCloseButton.Texture then CharacterFrameCloseButton.Texture:SetTexture("") end
    if CharacterModelScene and CharacterModelScene.backdrop then CharacterModelScene.backdrop:Hide() end

    CharacterModelScene:SetFrameStrata("Medium")
    CharacterModelScene:SetFrameLevel(9000)
    
    if C_AddOns.IsAddOnLoaded("QuaziiUI") or C_AddOns.IsAddOnLoaded("QUI") then
        if QUI_CharacterFrameBg_Skin ~= nil then
            QUI_CharacterFrameBg_Skin:SetAlpha(0)
        end
        CharacterFrameCloseButton:SetPoint("TOPRIGHT", CharacterFrameBg, "TOPRIGHT", -18, -10)
        CharacterFrameCloseButton:SetSize(32, 32)
        CharacterFrameCloseButton:SetScale(.5)
        --CharacterFrame.NineSlice:Hide()
        CharacterFrame.PortraitContainer:Hide()
        if CharacterFrame.Background ~= nil then
            CharacterFrame.Background:Hide()
        end
        if PaperDollSidebarTabs ~= nil then -- Need to hack around their code.
        
            local point, relativeTo, relativePoint, xOfs, yOfs = PaperDollSidebarTabs:GetPoint(1)

            if relativeTo and relativeTo:GetName() ~= "CharacterFrameInsetRight" then
                PaperDollSidebarTabs:ClearAllPoints()
                PaperDollSidebarTab1:ClearAllPoints()        
                PaperDollSidebarTab2:ClearAllPoints()        
                PaperDollSidebarTab3:ClearAllPoints()        
                PaperDollSidebarTabs:SetPoint("LEFT", CharacterFrameInsetRight, "LEFT",0,0)
                PaperDollSidebarTabs:SetPoint("BOTTOMRIGHT", CharacterFrameInsetRight, "TOPRIGHT",0,4)                
                PaperDollSidebarTab1:SetPoint("RIGHT", PaperDollSidebarTab2, "LEFT",-4,0)        
                PaperDollSidebarTab2:SetPoint("RIGHT", PaperDollSidebarTab3, "LEFT",-4,0)        
                PaperDollSidebarTab3:SetPoint("BOTTOMRIGHT", PaperDollSidebarTabs, "BOTTOMRIGHT",-67.5,0)        
            end
        end
    end
    ccs_cshow()
    if C_AddOns.IsAddOnLoaded("ZygorGuidesVIewer") then

        CharacterFrameInset:Hide()
        CharacterFramePortrait:Hide()
        CharacterFrameBg:Hide()
        CharacterFrameTitleText:Show()
        CharacterFrameCloseButton:Show()

        if CharacterFrame.NineSlice then
            for i,v in pairs(CharacterFrame.NineSlice) do
                if type(v)=="table" and v.Show then v:Hide() end
            end
            CharacterFrame.TitleContainer:Show()
        end
    
    end

end

function CCS.MoveModelLeft() 
    local Height = 359+(7*option("vpad"))  -- Hard code it for now
    
    if CharacterModelScene:GetHeight() == Height then
    return end
    
    CharacterModelScene:ClearAllPoints();
    CharacterModelScene:SetHeight(Height)
    CharacterModelScene:SetWidth(Height/CCS.ModelAspect)
    CharacterModelScene:SetPoint("CENTER", CharacterFrameInset.Bg, "CENTER", 0, -20);
    CharacterModelScene:SetPoint("TOP", CharacterFrameInset.Bg, "TOP", 0, -5);    
    CharacterModelScene:SetFrameStrata("Medium")
    CharacterModelScene:SetFrameLevel(9000)
    CharacterModelScene:Show();
    
    CharacterModelFrameBackgroundTopLeft:Hide();
    CharacterModelFrameBackgroundBotLeft:Hide();
    CharacterModelFrameBackgroundTopRight:Hide();
    CharacterModelFrameBackgroundBotRight:Hide();
    CharacterModelFrameBackgroundOverlay:ClearAllPoints()
    CharacterModelFrameBackgroundOverlay:SetPoint("TOPLEFT", CharacterModelFrameBackgroundTopLeft, "TOPLEFT", 0, 0)
    CharacterModelFrameBackgroundOverlay:SetPoint("BOTTOMRIGHT", CharacterModelFrameBackgroundBotRight, "BOTTOMRIGHT", 0, 70)
    CharacterModelFrameBackgroundOverlay:Hide()
    
    modbg:ClearAllPoints()
    modbg:SetPoint("TOPLEFT", CharacterHeadSlot, "TOPLEFT", 0, 4)
    modbg:SetPoint("RIGHT", CharacterHandsSlot, "RIGHT", 2, 0)    
    modbg:SetPoint("BOTTOM", CharacterMainHandSlot, "BOTTOM", 0, -7)        

    if PaperDollFrame.CCS_PD_SetFrame ~= nil and PaperDollFrame.CCS_PD_SetFrame.RightOverlay ~= nil and option("show_right_texture") then PaperDollFrame.CCS_PD_SetFrame.RightOverlay:Show() end

end

local function MoveModelRight() 
    CharacterModelScene:ClearAllPoints();
    CharacterModelScene:SetHeight(CharacterFrame:GetHeight());
    CharacterModelScene:SetWidth(CharacterFrame:GetHeight()/CCS.ModelAspect);
    CharacterModelScene:SetPoint("LEFT", CharacterFrameBg, "RIGHT", 0, 0);
    CharacterModelScene:SetFrameStrata("Medium")
    CharacterModelScene:SetFrameLevel(9000)
    CharacterModelScene:Show();
    
    if PaperDollFrame.CCS_PD_SetFrame ~= nil and PaperDollFrame.CCS_PD_SetFrame.RightOverlay ~= nil then PaperDollFrame.CCS_PD_SetFrame.RightOverlay:Hide() end
    
    if _G["ccsm_sf"] and _G["ccsm_sf"]:IsShown() then _G["ccsm_sf"]:Hide() end
    if _G["ccsrf_sf"] and _G["ccsrf_sf"]:IsShown() then _G["ccsrf_sf"]:Hide() end    
    if _G["ccsgf_sf"] and _G["ccsgf_sf"]:IsShown() then _G["ccsgf_sf"]:Hide() end

    _G["CharacterModelFramebg"]:ClearAllPoints()
    _G["CharacterModelFramebg"]:SetAllPoints(CharacterModelScene)    
end

function CCS.Clicky(endstate)

    if _G["CCSf"] then _G["CCSf"]:Hide() end
    if _G["ccs_sf"] then _G["ccs_sf"]:Hide() end
    if _G["ccsm_sf"] then _G["ccsm_sf"]:Hide() end
    if _G["ccsr_sf"] then _G["ccsr_sf"]:Hide() end    
    if _G["ccsgf_sf"] then _G["ccsgf_sf"]:Hide() end    
    
    if endstate == "LEFT" or CharacterModelScene:GetHeight() >= (CharacterFrameBg:GetHeight()-5) then -- This is to move model under the character equipment
        CCS.MoveModelLeft()
        if _G["ccsm_sf"] and (option("showm_sp_onopen") == true) and UnitLevel("player") >= CCS.MaxLevel and (C_MythicPlus.GetCurrentAffixes() and C_MythicPlus.GetCurrentAffixes()[1]) then
            _G["ccsm_sf"]:Show()
        elseif _G["ccsm_sf"] then 
            _G["ccsm_sf"]:Hide() 
        end
    else -- This is to move the model to the right of the character frame.
        MoveModelRight()
    end

    CCS.ChangeModelBg(false)
    PlaySound(SOUNDKIT.GS_LOGIN_CHANGE_REALM_OK);
end

ccs_cshow = function()
    CCS.MoveModelLeft()
    if C_AddOns.IsAddOnLoaded("Narcissus") and NarciMiniTalentTree and NarciMiniTalentTree:IsVisible() then -- Just relocate the mini talent tree so it isn't hidden behind the character frame.
    C_Timer.NewTicker(.1, function() 
            NarciMiniTalentTree:ClearAllPoints(); 
            NarciMiniTalentTree:SetPoint("TOPLEFT", CharacterFrameBg, "TOPRIGHT", 0, 0) end, 1)
    end
    --if option("hideshowchbtn") == true then modelbtn:Hide() else modelbtn:Show() end

    if C_AddOns.IsAddOnLoaded("Leatrix_Plus") then -- relocate the volume slider
            C_Timer.After(0, function()
                local p=CharacterModelScene 
                for i=1,p:GetNumChildren()do 
                    local c=select(i,p:GetChildren());
                    local n=c:GetName(); 
                    if c and not n and c.Thumb then 
                        c:ClearAllPoints()
                        c:SetPoint("BOTTOMRIGHT", CharacterFrameInsetRight, "BOTTOMLEFT", -40, 3)
                    end 
                end
            end)
    end

    CCS.ChangeModelBg(false)
    CharacterModelScene.ControlFrame:Hide()
    
    -- Seriously, Bliz?  Why do you re-show these elements every time the character frame opens?
    for _, r in ipairs({ CharacterModelScene:GetRegions() }) do if r.Hide then r:Hide() end end
    CharacterModelFrameBackgroundOverlay:Hide()
    ReputationFrame_Update()
    if option("skinchartabs") then
        CCS.SkinCharacterButtons()
    elseif CharacterFrameTab1 and CharacterFrameTab1.CCS_BG and CharacterFrameTab1.CCS_BG:IsShown() then
        CCS.CharacterButtonsRevert()
    end
end

local function LootSpecInit()
    if option("showlootspec") then 
        local specIndex = GetLootSpecialization() or 0 -- current loot spec
        local aid, aname, _, aicon = GetSpecializationInfo(GetSpecialization()); -- info for current spec
        
        for count=0, 4, 1 do -- count up to 4 (0 for loot spec based on current spec and 4 more since druids have 4 specs)
            local id, name, _, icon = GetSpecializationInfo(count); -- spec info for the loop
            local link = nil 
            local spellid = nil 
            local description = ""
            local xOffset = (90*option("hpad")/262) + 135 + (26 * (count))   
            local btn = _G["CCS_loot_Btn"..count] or CreateFrame("Button", "CCS_loot_Btn"..count, PaperDollItemsFrame, "UIPanelButtonTemplate")
            local FirstBtn = false -- use firstbtn to deal with titles/headers
            local btn_name = btn:GetName() or "ccslootspec"
            
            if count == 0 then
                name = string.format(LOOT_SPECIALIZATION_DEFAULT, aname or "*" )
                id = aid
                icon = aicon
                FirstBtn = true
            end
            
            if ( id and id ~= 0) then
                -- begin clickable button frame
                btn:SetSize(23, 23)
                btn:SetPoint("BOTTOMLEFT", PaperDollItemsFrame, "BOTTOMLEFT", xOffset, 5)
                btn:SetNormalTexture(icon)
                btn:SetFrameStrata("HIGH")
               
                local btntex = _G[btn_name.."tex"]
                if btntex == nil then btntex = btn:CreateTexture(btn_name.."tex", "OVERLAY") end
                
                btntex:SetAllPoints(btn)
                btn:Show()
                btntex:Show()
                
                if specIndex == 0 and count == 0 then btntex:SetTexture("Interface\\ContainerFrame\\UI-Icon-QuestBorder.blp")
                elseif id == specIndex and count > 0 then btntex:SetTexture("Interface\\ContainerFrame\\UI-Icon-QuestBorder.blp")
                else btntex:SetColorTexture(0,0,0,.65)
                end
                
                btn:SetScript("OnEnter", function(self) CCS.tooltip:SetOwner(self, "ANCHOR_RIGHT")
                        if link then
                            CCS.tooltip:SetHyperlink(link)
                        else
                            --CCS.tooltip:AddDoubleLine(name, spellid, 1, 1, 1, 1, 1, 1) 
                            CCS.tooltip:AddLine(name, nil, nil, nil, true) 
                            --CCS.tooltip:AddLine(description, nil, nil, nil, true)   
                        end
                        CCS.tooltip:Show()
                end)
                btn:SetScript("OnLeave", function() CCS.tooltip:Hide() end)
                
                
                btn:SetScript("OnClick", function() -- Add specific functionality when clicking the button
                        if count == 0 and specIndex ~= 0 then
                            SetLootSpecialization(0) 
                        elseif id ~= specIndex then 
                            SetLootSpecialization(id) 
                        end 
                        PlaySound(SOUNDKIT.GS_LOGIN_CHANGE_REALM_OK); -- just puts a sound in when clicking on the button for more feedback
                end)
                
            end
            -- end clickable button frame
        end
        
        local btnfont1 = _G["CCS_loot_Btn0fs1"] or _G["CCS_loot_Btn0"]:CreateFontString("CCS_loot_Btn0fs1")
        local btnfont2 = _G["CCS_loot_Btn0fs2"] or _G["CCS_loot_Btn0"]:CreateFontString("CCS_loot_Btn0fs2")
        
        btnfont1:SetPoint("CENTER", 0, 0)
        btnfont1:SetFont(CCS.fontname, 16, CCS.textoutline)
        if option("showfontshadow") == true then
            btnfont1:SetShadowColor(unpack(option("fontshadowcolor") or {0,0,0,1}))
            btnfont1:SetShadowOffset(option("fontshadowx") or 0, option("fontshadowy") or 0)
        end
        btnfont1:SetText("**")
        
        btnfont2:SetPoint("BOTTOMLEFT", _G["CCS_loot_Btn0fs1"], "TOPLEFT",0 ,7)
        btnfont2:SetFont(option("fontname_lootspec") or CCS.fontname, (option("fontsize_lootspec") or 10), CCS.textoutline)
        if option("showfontshadow") == true then
            btnfont2:SetShadowColor(unpack(option("fontshadowcolor") or {0,0,0,1}))
            btnfont2:SetShadowOffset(option("fontshadowx") or 0, option("fontshadowy") or 0)
        end	                                                                
        
        btnfont2:SetTextColor(
            option("fontcolor_lootspec")[1] or 1,
            option("fontcolor_lootspec")[2] or 1,
            option("fontcolor_lootspec")[3] or 1,
            option("fontcolor_lootspec")[4] or 1
        )
        if option("showfontshadow") == true then
            btnfont2:SetShadowColor(unpack(option("fontshadowcolor") or {0,0,0,1}))
            btnfont2:SetShadowOffset(option("fontshadowx") or 0, option("fontshadowy") or 0)
        end        
        btnfont2:SetText(SELECT_LOOT_SPECIALIZATION)  
        btnfont2:SetShown(option("showlootspectitle"))
       
    else
            for count=0, 4, 1 do -- count up to 4 (since druids have 4 specs)
                local btn = _G["CCS_loot_Btn"..count]
                if btn and btn:IsShown() then
                    btn:Hide()
                end
            end    
    end

    if _G["CCS_loot_Btn0fs2"] ~= nil then 
        _G["CCS_loot_Btn0fs2"]:SetShown(option("showlootspectitle"))
    end

end

local function SpecChangeInit()
    -- initialize button spacing.
    local specIndex = GetSpecialization();

    if option("showspec") then 
        
        for count=1, 4, 1 do -- count up to 4 (since druids have 4 specs)
            local id, name, _, icon = GetSpecializationInfo(count); -- spec info for the loop
            local link = nil 
            local spellid = nil
            local description = "" 
            local xOffset = 50 + (26 * (count-1)) 
            local btn = _G["CCS_PSpecBtn"..count]
            
            if ( id and id ~= 0) then
                -- begin clickable button frame
                
                if btn == nil then btn = CreateFrame("Button", "CCS_PSpecBtn"..count, PaperDollItemsFrame, "UIPanelButtonTemplate") end
                btn:SetSize(23, 23)
                btn:SetPoint("BOTTOMLEFT", PaperDollItemsFrame, "BOTTOMLEFT", xOffset, 5)
                btn:SetNormalTexture(icon)
                btn:SetFrameStrata("HIGH")
                local btn_name = btn:GetName() or "CCS_PSpecBtn"..count
              
                if count == 1 and option("showspectitle") then 
                    local btnfont1 = _G["CCS_PSpecBtn1fs1"] or btn:CreateFontString("CCS_PSpecBtn1fs1")
                    btnfont1:SetPoint("BOTTOMLEFT", btn, "TOPLEFT",0 ,3)
                    btnfont1:SetFont(option("fontname_specs") or CCS.fontname, (option("fontsize_specs") or 10), CCS.textoutline)
                    if option("showfontshadow") == true then
                        btnfont1:SetShadowColor(unpack(option("fontshadowcolor") or {0,0,0,1}))
                        btnfont1:SetShadowOffset(option("fontshadowx") or 0, option("fontshadowy") or 0)
                    end
                    
                    btnfont1:SetTextColor(
                        option("fontcolor_specs")[1] or 1,
                        option("fontcolor_specs")[2] or 1,
                        option("fontcolor_specs")[3] or 1,
                        option("fontcolor_specs")[4] or 1
                    )
                    btnfont1:SetText(SPECIALIZATION)
                    btnfont1:Show()
                end
                
                local btntex = _G[btn_name.."tex"]
                if btntex == nil then btntex = btn:CreateTexture(btn_name.."tex", "OVERLAY") end
                
                btntex:SetAllPoints(btn)
                btn:Show()
                btntex:Show()
                
                if count == specIndex then btntex:SetTexture("Interface\\ContainerFrame\\UI-Icon-QuestBorder.blp")
                else btntex:SetColorTexture(0,0,0,.65)
                end
                
                btn:SetScript("OnEnter", function(self) CCS.tooltip:SetOwner(self, "ANCHOR_RIGHT")
                        if link then
                            CCS.tooltip:SetHyperlink(link)
                        else
                            CCS.tooltip:AddDoubleLine(name, spellid, 1, 1, 1, 1, 1, 1) 
                            CCS.tooltip:AddLine(description, nil, nil, nil, true)   
                        end
                        CCS.tooltip:Show()
                end)
                btn:SetScript("OnLeave", function() CCS.tooltip:Hide() end)
                
                
                btn:SetScript("OnClick", function() -- Add specific functionality when clicking the button
                        if count ~= specIndex then 
                            if SetSpecialization == nil then
                                C_SpecializationInfo.SetSpecialization(count) 
                            else
                                SetSpecialization(count) 
                            end
                        end 
                        PlaySound(SOUNDKIT.GS_LOGIN_CHANGE_REALM_OK); -- just puts a sound in when clicking on the button for more feedback
                end)
                -- end clickable button frame
                
            end
            
        end
    else
            for count=1, 4, 1 do -- count up to 4 (since druids have 4 specs)
                local btn = _G["CCS_PSpecBtn"..count]
                if btn and btn:IsShown() then
                    btn:Hide()
                end
            end
    end
        
    if _G["CCS_PSpecBtn1fs1"] ~= nil then 
        _G["CCS_PSpecBtn1fs1"]:SetShown(option("showspectitle"))
    end
end   

local function InitializeFrameUpdates()
    ReputationFrame:ClearAllPoints()
    ReputationFrame:SetPoint("TOPLEFT", CharacterFrameBg, "TOPLEFT", 0, 0)
    ReputationFrame:SetPoint("BOTTOMRIGHT", CharacterFrameBg, "BOTTOMRIGHT", -30, 0)
    _G["CCSf"]:Hide()
    _G["ccs_sf"]:Hide()
end

local function loopitems()
    for slotIndex = 1,19 do 
        CCS.updateLocationInfo("player", slotIndex, "Character")
    end 
end

local function TryLoopItems()
    if CCS.initall == true then return end
    local allReady = true
    for slot = 1, 19 do
        local link = GetInventoryItemLink("player", slot)
        if link and not C_Item.GetItemInfo(link) then
            allReady = false
            break
        end
    end

    if allReady then
        CCS.characterUpdatePending = false
        loopitems()
    else
        -- Retry after short delay
        C_Timer.After(0.1, TryLoopItems)
    end
end

ReputationFrame_Update = function()
    local ks={ReputationFrame.ScrollBox.ScrollTarget:GetChildren()}; 
    local gender = UnitSex("player");
    local xtext, factiontext= "", ""
	local entry = CCS:GetframeHeaderTextureByName(option("repheadertex"))
	local bcolor = CCS.StyleColor.border
    
    CCS.RepRows =  {}

    if C_AddOns.IsAddOnLoaded("PrettyReps") then return end

	if option("repaddoncolor") == false then
		bcolor = option("repheadercolor")
	end
    
    for _,k in ipairs(ks) do -- Individual Row
        local factionData = C_Reputation.GetFactionDataByIndex(k.factionIndex)
        local ks2={k:GetChildren()}; 
        local ktex = select(1, k:GetRegions())
        local kheight = k:GetHeight()
        
        CCS.RepRows = CCS.RepRows or {}
        table.insert(CCS.RepRows, k)

        if k.Name then 
            k.Name:SetPoint("LEFT", k, "LEFT", 20,0)
            if ktex ~= nil and bcolor ~= nil and entry ~= nil then
                local texWidth, texHeight, uMin, uMax, vMin, vMax = unpack(entry.map)
                ktex:SetTexture(entry.texture)
                ktex:SetTexCoord(uMin, uMax, vMin, vMax);
                ktex:SetVertexColor(bcolor[1], bcolor[2], bcolor[3], bcolor[4] )
                ktex:SetPoint("TOPLEFT", k, "TOPLEFT",0,-kheight*.15)
                ktex:SetPoint("BOTTOMRIGHT", k, "BOTTOMRIGHT",0,kheight*.15)
            end
            if k.Right then k.Right:Hide() end
            if k.Middle then k.Middle:Hide() end
        else
            if not k.CCS_ClickHooked then
                k:HookScript("OnMouseDown", function(self)
                    -- Mark this row selected
                    self.CCS_Selected = true

                    -- Unselect all other rows
                    for _, row in ipairs(CCS.RepRows) do
                        if row ~= self then
                            row.CCS_Selected = false

                            -- Restore normal background color
                            if row.Background then
                                if row.standingID == 1 then
                                    row.Background:SetColorTexture(.14, .14, .14, 0)
                                else
                                    row.Background:SetColorTexture(.14, .14, .14, 1)
                                end
                            end
                        end
                    end
                end)

                k.CCS_ClickHooked = true
            end
        end        

        if factionData ~= nil then
            for _,k2 in ipairs(ks2) do  -- Reputation Bar (in the row)
                local factionID = factionData.factionID
                local name =  factionData.name
                local standingID =  factionData.reaction
                local barMin =  factionData.currentReactionThreshold
                local barMax =  factionData.nextReactionThreshold
                local barValue =  factionData.currentStanding

                k.Background = k.Background or k:CreateTexture(nil, "BACKGROUND", nil, 2)

                if (k.Background ~= nil) then
                    k.Background:SetTexture("Interface\\Masks\\SquareMask.BLP")
                    if standingID == 1 then
                        k.Background:SetColorTexture(.14, .14, .14, 0)
                    else
                        k.Background:SetColorTexture(.14, .14, .14, 1)
                    end
                    k.Background:SetPoint("TOPLEFT", k2, "TOPLEFT",0,0)
                    k.Background:SetPoint("BOTTOMRIGHT", k2, "BOTTOMRIGHT",0,0)
                    if k2.BackgroundHighlight ~= nil then
                        k2.BackgroundHighlight:ClearAllPoints()
                        k2.BackgroundHighlight:SetAllPoints(k.Background)
                    end

                    if k ~= nil and k.IsSelected ~= nil and k:IsSelected() then
                        k.Background:SetColorTexture(.2, .2, .2, 1)
                    end

                    if k.Background and not k.CCS_BackgroundHighlightHooked then

                        k:SetScript("OnEnter", function(self)
                            if k2.BackgroundHighlight ~= nil then
                                k2.BackgroundHighlight:SetAlpha(0)
                            end

                            self.Background:SetColorTexture(.2, .2, .2, 1)
                        end)

                        k:SetScript("OnLeave", function(self)
                            -- restore original background color
                            if not k:IsSelected() then
                                if standingID == 1 then
                                    self.Background:SetColorTexture(.14, .14, .14, 0)
                                else
                                    self.Background:SetColorTexture(.14, .14, .14, 1)
                                end
                            end
                        end)

                        k2.CCS_BackgroundHighlightHooked = true
                    end

                end

                if (k2.ReputationBar) then
                    local k2reg = select(5, k2.ReputationBar:GetRegions())
                    if k2reg ~= nil and k2reg:GetObjectType() == "Texture" then
                        k2reg:SetTexture("Interface\\Masks\\SquareMask.BLP")
                    end
                    if k2.ReputationBar.Background ~= nil then
                        k2.ReputationBar.Background:SetColorTexture(.2, .2, .2, .9)
                    end
                    k2.ReputationBar.LeftTexture:SetTexture("Interface\\Masks\\SquareMask.BLP")
                    --k2.ReputationBar.LeftTexture:SetHeight(k2.ReputationBar:GetHeight())
                    k2.ReputationBar.LeftTexture:SetHeight(k:GetHeight())
                    k2.ReputationBar.LeftTexture:SetGradient("Vertical", CreateColor(0, 0, 0, .4), CreateColor(0, 0, 0, .6)) -- Dark Gray
                    k2.ReputationBar.LeftTexture:SetPoint("RIGHT", k2, "RIGHT")
                    k2.ReputationBar:SetPoint("RIGHT", k2, "RIGHT", 0, 0)
                    
                    local hpad = math.min(math.max(210, (option("hpad") or 279)), 279)
                    k2.ReputationBar:SetWidth(140 * hpad / 279 * 2)  
                    k2.ReputationBar:SetHeight(k2:GetHeight()*.9)            
                    k2.ReputationBar.RightTexture:Hide()
                end
                
                if name == "Inactive" or name == "Other" then
                    -- we skip the inactive header since the friendship lookup doesn't like it.
                else
                    --local friendID, friendRep, friendMaxRep, friendName, friendText, friendTexture, friendTextLevel, friendThreshold, nextFriendThreshold = C_GossipInfo.GetFriendshipReputation(factionID);
                    local colorIndex = standingID;
                    local barColor = FACTION_BAR_COLORS[colorIndex];
                    local factionStandingtext;
                    local isCapped = (standingID == MAX_REPUTATION_REACTION)
                    local isParagon = factionID and C_Reputation.IsFactionParagon(factionID);
                    local isMajorFaction = factionID and C_Reputation.IsMajorFaction(factionID);
                    local repInfo = factionID and C_GossipInfo.GetFriendshipReputation(factionID);
                    
                	local friendshipData = C_GossipInfo.GetFriendshipReputation(factionID);
                    local isFriendshipReputation = friendshipData and friendshipData.friendshipFactionID > 0;
                    local rankInfo = friendshipData and C_GossipInfo.GetFriendshipReputationRanks(friendshipData.friendshipFactionID);

                    if friendshipData ~= nil and friendshipData.name ~= nil then                        
                        if repInfo.nextThreshold then
                            barMin, barMax, barValue = repInfo.reactionThreshold, repInfo.nextThreshold, repInfo.standing;
                        else
                            barMin, barMax, barValue = repInfo.reactionThreshold, repInfo.reactionThreshold, repInfo.reactionThreshold;
                            isCapped = true;
                        end
                        factionStandingtext = repInfo.reaction 
                        
                        if k2.Name ~= nil then
                            k2.Name:SetText(name .. " ("..RANK..": "..(rankInfo.currentLevel or 0).." / "..(rankInfo.maxLevel or 0)..")")
                        end
                        
                        local friendshipColorIndex = 5;
                        barColor = FACTION_BAR_COLORS[colorIndex];
                        k2.friendshipID = repInfo.friendshipFactionID;  
                    elseif ( isMajorFaction ) then
                        local majorFactionData = C_MajorFactions.GetMajorFactionData(factionID);
                        
                        barMin, barMax = 0, majorFactionData.renownLevelThreshold;
                        isCapped = C_MajorFactions.HasMaximumRenown(factionID);
                        barValue = isCapped and majorFactionData.renownLevelThreshold or majorFactionData.renownReputationEarned or 0;
                        barColor = BLUE_FONT_COLOR;
                        
                        k2.friendshipID = nil;
                        factionStandingtext = string.format(RENOWN_LEVEL_LABEL, majorFactionData.renownLevel);
                    else
                        factionStandingtext = GetText("FACTION_STANDING_LABEL"..standingID, gender);
                        k2.friendshipID = nil;
                    end
                    
                    factiontext = factionStandingtext;
                    
                    if isCapped and (not repInfo or repInfo.friendshipFactionID == 0) then
                        barMax = 21000;
                        barValue = 21000;
                        barMin = 0;
                    elseif isCapped and friendshipData ~= nil and friendshipData.name ~= nil then                        
                        --
                        if factionID == 2640 or factionID == 2744 then -- Bran Bronzebeard or Valeera
                            barMax = barMax - barMin;
                            barValue = barValue - barMin;
                            barMin = 0;
                        end
                    else
                        barMax = barMax - barMin;
                        barValue = barValue - barMin;
                        barMin = 0;
                    end
                    
                    if isParagon and C_Reputation.IsFactionParagonForCurrentPlayer(factionID) and k2.ParagonIcon then
                        local currentValue,threshold,rewardQuestID,hasRewardPending = C_Reputation.GetFactionParagonInfo(factionID)
                        local r,g,b = 0,.5,.9
                        local actualval = currentValue - (floor(currentValue/threshold)-(hasRewardPending and 1 or 0))*threshold
                        factiontext = L["PARAGON"]
                        barMax = threshold
                        barValue = currentValue - (floor(currentValue/threshold)-(hasRewardPending and 1 or 0))*threshold
                        
                        barMin = 0
                        k2.ParagonIcon:SetShown(hasRewardPending); 
                       -- k2.ReputationBar:SetStatusBarColor(r,g,b)
                        if option("showparagonmax") then
                            -- Force a visually full bar
                            k2.ReputationBar:SetMinMaxValues(0, 1)
                            k2.ReputationBar:SetValue(1)
                        else
                            k2.ReputationBar:SetMinMaxValues(0, barMax);                        
                            k2.ReputationBar:SetValue(barValue);
                        end
                        
                    end
                    
                    if (k2.ReputationBar) then
                        local fontName, fontHeight, fontFlags = k2.ReputationBar.BarText:GetFont()
                        --xtext = format("  %-60.60s %-60.60s", factiontext or "", format(REPUTATION_PROGRESS_FORMAT, BreakUpLargeNumbers(barValue) or "", BreakUpLargeNumbers(barMax)) or "")
                        xtext = format("  %-60.60s", factiontext or "")

                        if k2.ReputationBar.BarText2 == nil then
                            k2.ReputationBar.BarText2 = k2.ReputationBar:CreateFontString()
                            k2.ReputationBar.BarText2:SetFont(option("fontname_repstanding") or fontName, option("fontsize_repstanding"), CCS.textoutline)                            
                            k2.ReputationBar.BarText2:SetPoint("RIGHT", k2.ReputationBar, "RIGHT", -2, 0)
                        end
                            
    
                        k2.ReputationBar.barProgressText = xtext
                        k2.ReputationBar.reputationStandingText = xtext
                        k2.ReputationBar.BarText:SetFont(option("fontname_repstanding") or fontName, option("fontsize_repstanding"), CCS.textoutline)
                        k2.ReputationBar.BarText2:SetFont(option("fontname_repstanding") or fontName, option("fontsize_repstanding"), CCS.textoutline)

                        if option("showfontshadow") == true then
                            k2.ReputationBar.BarText:SetShadowColor(unpack(option("fontshadowcolor") or {0,0,0,1}))
                            k2.ReputationBar.BarText:SetShadowOffset(option("fontshadowx") or 0, option("fontshadowy") or 0)
                            k2.ReputationBar.BarText2:SetShadowColor(unpack(option("fontshadowcolor") or {0,0,0,1}))
                            k2.ReputationBar.BarText2:SetShadowOffset(option("fontshadowx") or 0, option("fontshadowy") or 0)
                            
                        end	                                                                

                        k2.ReputationBar.BarText:SetTextColor(
                            option("fontcolor_repstanding")[1] or 1,
                            option("fontcolor_repstanding")[2] or 1,
                            option("fontcolor_repstanding")[3] or 1,
                            option("fontcolor_repstanding")[4] or 1
                        )

                        k2.ReputationBar.BarText2:SetTextColor(
                            option("fontcolor_repstanding")[1] or 1,
                            option("fontcolor_repstanding")[2] or 1,
                            option("fontcolor_repstanding")[3] or 1,
                            option("fontcolor_repstanding")[4] or 1
                        )                            
                                                                        
                        k2.Name:SetFont(option("fontname_reputation") or fontName, option("fontsize_reputation"), CCS.textoutline)
                        if option("showfontshadow") == true then
                            k2.Name:SetShadowColor(unpack(option("fontshadowcolor") or {0,0,0,1}))
                            k2.Name:SetShadowOffset(option("fontshadowx") or 0, option("fontshadowy") or 0)
                        end	                                                                
                        
                        k2.Name:SetTextColor(
                            option("fontcolor_reputation")[1] or 1,
                            option("fontcolor_reputation")[2] or 1,
                            option("fontcolor_reputation")[3] or 1,
                            option("fontcolor_reputation")[4] or 1
                        )
                        k2.ReputationBar.BarText:SetText(xtext)  
                        k2.ReputationBar.BarText2:SetText(format(REPUTATION_PROGRESS_FORMAT, BreakUpLargeNumbers(barValue) or "", BreakUpLargeNumbers(barMax)) or "")
                        k2.ReputationBar.BarText:ClearAllPoints()
                        k2.ReputationBar.BarText:SetPoint("LEFT", k2.ReputationBar, "LEFT")
                    end
                    
                    if (k2.AccountWideIcon) then
                        k2.awi = k2.awi or k2:CreateTexture(nil, "OVERLAY", nil, 2)
                        k2.awi:SetSize(23, 23)
                        k2.awi:SetAtlas("warbands-icon", true)
                        k2.awi:SetScale(0.9)
                        k2.awi:ClearAllPoints()
                        k2.awi:SetPoint("TOPLEFT", k2.AccountWideIcon, "TOPLEFT")
                        k2.awi:SetPoint("BOTTOMRIGHT", k2.AccountWideIcon, "BOTTOMRIGHT")
                        k2.awi:SetShown(C_Reputation.IsAccountWideReputation(factionID))
                    end 
                end 
                
                
            end 
        end
    end
end

local function CurrencyFrame_Update()
    local tf={TokenFrame.ScrollBox.ScrollTarget:GetChildren()}; 
    local entry = CCS:GetframeHeaderTextureByName(option("repheadertex"))
	local bcolor = CCS.StyleColor.border
	
	if option("repaddoncolor") == false then
		bcolor = option("repheadercolor")
	end

    for _,t in ipairs(tf) do 
        if t and t.Name then 
            local ttex = select(1, t:GetRegions())
            local theight = t:GetHeight()
            t.Name:SetFont(t.Name:GetFont(), option("fontsize_currency") or 11, CCS.textoutline)
            if option("showfontshadow") == true then
                t.Name:SetShadowColor(unpack(option("fontshadowcolor") or {0,0,0,1}))
                t.Name:SetShadowOffset(option("fontshadowx") or 0, option("fontshadowy") or 0)
            end
                
            if ttex ~= nil and bcolor ~= nil and entry ~= nil then
                local texWidth, texHeight, uMin, uMax, vMin, vMax = unpack(entry.map)
                ttex:SetTexture(entry.texture)
                ttex:SetTexCoord(uMin, uMax, vMin, vMax);
                ttex:SetVertexColor(bcolor[1], bcolor[2], bcolor[3], bcolor[4] )
                ttex:SetPoint("TOPLEFT", t, "TOPLEFT",0,-theight*.15)
                ttex:SetPoint("BOTTOMRIGHT", t, "BOTTOMRIGHT",0,theight*.15)
            end
            if t.Right then t.Right:Hide() end
            if t.Middle then t.Middle:Hide() end                
                
        end 
        if t and t.Count then 
                t.Count:SetFont(t.Count:GetFont(), option("fontsize_currency") or 11, CCS.textoutline)
                if option("showfontshadow") == true then
                    t.Count:SetShadowColor(unpack(option("fontshadowcolor") or {0,0,0,1}))
                    t.Count:SetShadowOffset(option("fontshadowx") or 0, option("fontshadowy") or 0)
                end	                                                
        end 

        if t.Text then
            t.Text:SetFont(option("fontname_currency") or fontName, option("fontsize_currency"), CCS.textoutline)
            if option("showfontshadow") == true then
                t.Text:SetShadowColor(unpack(option("fontshadowcolor") or {0,0,0,1}))
                t.Text:SetShadowOffset(option("fontshadowx") or 0, option("fontshadowy") or 0)
            end	                                                
            
            t.Text:SetTextColor(
                option("fontcolor_currency")[1] or 1,
                option("fontcolor_currency")[2] or 1,
                option("fontcolor_currency")[3] or 1,
                option("fontcolor_currency")[4] or 1
            )                    
        end

        local ks2={t:GetChildren()}; 
        for _,k2 in ipairs(ks2) do  -- Individual Row
            k2.Background = k2.Background or k2:CreateTexture(nil, "BACKGROUND", nil, 2)
            
            if (k2.Background) then
                k2.Background:SetTexture("Interface\\Masks\\SquareMask.BLP")
                k2.Background:SetColorTexture(.15, .15, .15, 0.90)
                k2.Background:ClearAllPoints()
                k2.Background:SetPoint("TOPLEFT", k2, "TOPLEFT")
                k2.Background:SetPoint("BOTTOMRIGHT", k2, "BOTTOMRIGHT")
                k2.Background:Show()
            end

            if k2.Name then
                k2.Name:SetFont(option("fontname_currency") or fontName, option("fontsize_currency"), CCS.textoutline)
                if option("showfontshadow") == true then
                    k2.Name:SetShadowColor(unpack(option("fontshadowcolor") or {0,0,0,1}))
                    k2.Name:SetShadowOffset(option("fontshadowx") or 0, option("fontshadowy") or 0)
                end	                                                
                
                k2.Name:SetTextColor(
                    option("fontcolor_currency")[1] or 1,
                    option("fontcolor_currency")[2] or 1,
                    option("fontcolor_currency")[3] or 1,
                    option("fontcolor_currency")[4] or 1
                )
            end
            
            if k2.Count then
                k2.Count:SetFont(option("fontname_currency") or fontName, option("fontsize_currency"), CCS.textoutline)
                if option("showfontshadow") == true then
                    k2.Count:SetShadowColor(unpack(option("fontshadowcolor") or {0,0,0,1}))
                    k2.Count:SetShadowOffset(option("fontshadowx") or 0, option("fontshadowy") or 0)
                end	                                                
                
                k2.Count:SetTextColor(
                    option("fontcolor_currency")[1] or 1,
                    option("fontcolor_currency")[2] or 1,
                    option("fontcolor_currency")[3] or 1,
                    option("fontcolor_currency")[4] or 1
                )

            end

            
            if k2.AccountWideIcon then
                k2.awi = k2.awi or k2:CreateTexture(nil, "OVERLAY", nil, 2)
                k2.awi:SetSize(23, 23)
                k2.awi:SetAtlas("warbands-icon", true)
                k2.awi:SetScale(0.9)
                k2.awi:ClearAllPoints()
                k2.awi:SetPoint("TOPLEFT", k2.AccountWideIcon, "TOPLEFT")
                k2.awi:SetPoint("BOTTOMRIGHT", k2.AccountWideIcon, "BOTTOMRIGHT")
                if t.elementData.isAccountTransferable then
                    k2.awi:Show()
                else
                    k2.awi:Hide()
                end
            end 
        end
        
    end
    
end

local function CreateTransmogButton()
    -- Create the button
    local btn = CreateFrame("CheckButton", "MyTransmogButton", PaperDollSidebarTabs)
    btn:SetSize(33, 35)

    local last = _G["PaperDollSidebarTab"..1]
    btn:SetPoint("RIGHT", last, "LEFT", -4, 0)

    btn.TabBg = btn:CreateTexture(nil, "BACKGROUND")
    btn.TabBg:SetTexture("Interface\\PaperDollInfoFrame\\PaperDollSidebarTabs")
    btn.TabBg:SetSize(50, 43)
    btn.TabBg:SetPoint("BOTTOMLEFT", -9, -2)
    btn.TabBg:SetTexCoord(0.01562500, 0.79687500, 0.61328125, 0.78125000)

    btn.Icon = btn:CreateTexture(nil, "ARTWORK")
    btn.Icon:SetTexture("Interface\\AddOns\\ChonkyCharacterSheet\\Media\\Textures\\transmog.png")
    btn.Icon:SetSize(30, 30)
    btn.Icon:SetPoint("CENTER")

    btn.Highlight = btn:CreateTexture(nil, "HIGHLIGHT")
    btn.Highlight:SetTexture("Interface\\PaperDollInfoFrame\\PaperDollSidebarTabs")
    btn.Highlight:SetSize(31, 31)
    btn.Highlight:SetPoint("TOPLEFT", 2, -3)
    btn.Highlight:SetTexCoord(0.01562500, 0.50000000, 0.19531250, 0.31640625)

    btn:SetScript("OnClick", function(self, button)
        if not InCombatLockdown() then
            if not TransmogFrame then

            else
                ToggleFrame(TransmogFrame)
            end
        else
				PlaySound(8959)
				RaidNotice_AddMessage(RaidBossEmoteFrame, format("%s", ERR_AFFECTING_COMBAT), ChatTypeInfo["SYSTEM"])        
        end
    end)

    btn:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText("Transmogrification")
        GameTooltip:Show()
    end)

    btn:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)

    return btn
end

local function PrepTransmogTab()
    table.insert(PAPERDOLL_SIDEBARS, {
        name = SPLASH_LEGION_NEW_7_2_FEATURE2_TITLE,
        icon = "Interface\\Icons\\inv_helm_cloth_raidpriest_k_01",
        texCoords = {0.01562500, 0.53125000, 0.32421875, 0.46093775},
        disabledTooltip = nil,
        IsActive = function() return true end,
    })

    local index = #PAPERDOLL_SIDEBARS

    local pane = CreateFrame("Frame", "PaperDollTransmogPane", PaperDollFrame)
    pane:SetPoint("TOPLEFT", CharacterFrameInsetRight, "TOPLEFT", 12, -3)
    pane:SetPoint("BOTTOMRIGHT", CharacterFrameInsetRight, "BOTTOMRIGHT", -3, 2)
    pane:Hide()
    PaperDollFrame.TransmogPane = pane

    local orig_Get = GetPaperDollSideBarFrame
    function GetPaperDollSideBarFrame(i)
        if i == index then
            return PaperDollFrame.TransmogPane
        end
        return orig_Get(i)
    end

    local tab = CreateFrame("CheckButton", "PaperDollSidebarTab"..index, PaperDollSidebarTabs)
    tab:SetID(index)
    tab:SetSize(33, 35)

    -- Background
    tab.TabBg = tab:CreateTexture(nil, "BACKGROUND")
    tab.TabBg:SetTexture("Interface\\PaperDollInfoFrame\\PaperDollSidebarTabs")
    tab.TabBg:SetSize(50, 43)
    tab.TabBg:SetPoint("BOTTOMLEFT", -9, -2)
    tab.TabBg:SetTexCoord(0.01562500, 0.79687500, 0.61328125, 0.78125000)

    -- Icon
    tab.Icon = tab:CreateTexture(nil, "ARTWORK")
    tab.Icon:SetSize(30.17143, 32)
    tab.Icon:SetPoint("BOTTOM", 1, -2)

    -- Hider
    tab.Hider = tab:CreateTexture(nil, "OVERLAY")
    tab.Hider:SetTexture("Interface\\PaperDollInfoFrame\\PaperDollSidebarTabs")
    tab.Hider:SetSize(34, 19)
    tab.Hider:SetPoint("BOTTOM")
    tab.Hider:SetTexCoord(0.01562500, 0.54687500, 0.11328125, 0.18750000)

    -- Highlight
    tab.Highlight = tab:CreateTexture(nil, "HIGHLIGHT")
    tab.Highlight:SetTexture("Interface\\PaperDollInfoFrame\\PaperDollSidebarTabs")
    tab.Highlight:SetSize(31, 31)
    tab.Highlight:SetPoint("TOPLEFT", 2, -3)
    tab.Highlight:SetTexCoord(0.01562500, 0.50000000, 0.19531250, 0.31640625)

    local data = PAPERDOLL_SIDEBARS[index]
	tab.Icon:SetAtlas("transmog-icon-ui", false)
    tab.disabledTooltip = data.disabledTooltip

    local last = _G["PaperDollSidebarTab"..1]
    tab:SetPoint("RIGHT", last, "LEFT", -4, 0)

	--PaperDollSidebarTabs:SetPoint("LEFT", CharacterFrameInsetRight,"LEFT",0,0)
	--PaperDollSidebarTabs:SetPoint("BOTTOMRIGHT", CharacterFrameInsetRight,"TOPRIGHT",0,4)

	--local sbtxoffset = (267 - (index * 33)) / 2
	--PaperDollSidebarTab3:SetPoint("BOTTOMRIGHT", PaperDollSidebarTabs,"BOTTOMRIGHT",-sbtxoffset,0)

    tab:SetScript("OnClick", function(self, button)
		ToggleFrame(TransmogFrame)
    end)

    tab:SetScript("OnEnter", PaperDollFrame_SidebarTab_OnEnter)
    tab:SetScript("OnLeave", function() GameTooltip:Hide() end)
end

local function CCS_FilterTitles(search)
    local filtered = {}
    search = search and search:lower() or ""

    -- "No Title" sentinel row FIRST
    local noTitleName = _G.PLAYER_TITLE_NONE or "No Title"
    if search == "" or noTitleName:lower():find(search, 1, true) then
        table.insert(filtered, {
            id = -1,          -- Blizzard's sentinel for "No Title"
            name = noTitleName,
            earned = true,    -- Must be true so Blizzard enables the button
        })
    end

    -- Add earned titles
    for titleID = 1, GetNumTitles() do
        if IsTitleKnown(titleID) then
            local name = GetTitleName(titleID)
            if name and name ~= "" then
                if search == "" or name:lower():find(search, 1, true) then
                    table.insert(filtered, {
                        id = titleID,
                        name = name,
                        earned = true,
                    })
                end
            end
        end
    end

    -- Sort alphabetically, but keep sentinel row at top
    table.sort(filtered, function(a, b)
        if a.id == -1 then return true end
        if b.id == -1 then return false end
        return a.name:lower() < b.name:lower()
    end)

    return filtered
end

local function CCS_UpdateTitleList()
    local parent = PaperDollFrame.TitleManagerPane
    if not parent or not parent.ScrollBox then return end

    local search = parent.SearchBox and parent.SearchBox:GetText() or ""
    search = search:lower()

    local filtered = CCS_FilterTitles(search)
    local provider = CreateDataProvider()

    -- Blizzard expects this table to exist
    parent.titles = filtered

    for index, entry in ipairs(filtered) do
        provider:Insert({
            index       = index,
            playerTitle = entry,   -- { id, name, earned }
        })
    end

    parent.ScrollBox:SetDataProvider(provider, ScrollBoxConstants.RetainScrollPosition)
end

local function CreateTitleSearchBox()
    local parent = PaperDollFrame.TitleManagerPane
    if not parent or parent.SearchBox then return end

    local box = CreateFrame("EditBox", "CCS_TitleSearchBox", parent, "SearchBoxTemplate")
    parent.SearchBox = box
    box:SetShown(option("showtitlesearch"))
    box:SetSize(200, 20)
    box:SetPoint("TOPLEFT", parent, "TOPLEFT", 10, 0)
    box:SetAutoFocus(false)

    box:SetScript("OnTextChanged", function(self)
        SearchBoxTemplate_OnTextChanged(self)
        CCS_UpdateTitleList()
    end)
end


---------------------------------------------------------
-- ScrollBox initializer
---------------------------------------------------------
local function CCS_TitleButtonInitializer(button, elementData)
    local info = elementData.playerTitle
    local index = elementData.index

    local txt = button.text or button.Text
    if txt then
        txt:SetText(info.name)
    end

    button.titleId = info.id

    if button.Check then
        if info.id == GetCurrentTitle() then
            button.Check:Show()
        else
            button.Check:Hide()
        end
    end

    -------------------------------------------------
    -- SELECTED BAR (Blizzard visual)
    -------------------------------------------------
    if button.SelectedBar then
        if info.id == GetCurrentTitle() then
            button.SelectedBar:Show()
        else
            button.SelectedBar:Hide()
        end
    end

    -------------------------------------------------
    -- ENABLE / DISABLE + TEXT COLOR
    -------------------------------------------------
    if info.earned then
        button:Enable()
        if txt then txt:SetTextColor(1, 0.82, 0) end
    else
        button:Disable()
        if txt then txt:SetTextColor(0.6, 0.6, 0.6) end
    end

    -------------------------------------------------
    -- BACKGROUND TEXTURES (Top / Middle / Bottom)
    -------------------------------------------------
    if button.BgTop then
        if index == 1 then
            button.BgTop:Show()
        else
            button.BgTop:Hide()
        end
    end

    if button.BgBottom then
        if index == #PaperDollFrame.TitleManagerPane.titles then
            button.BgBottom:Show()
        else
            button.BgBottom:Hide()
        end
    end

    if button.BgMiddle then
        button.BgMiddle:Show()
    end

    -------------------------------------------------
    -- STRIPE (alternating row background)
    -------------------------------------------------
    if button.Stripe then
        if index % 2 == 0 then
            button.Stripe:SetColorTexture(0.9, 0.9, 1)
            button.Stripe:SetAlpha(0.1)
            button.Stripe:Show()
        else
            button.Stripe:Hide()
        end
    end
end


---------------------------------------------------------
-- Attach initializer
---------------------------------------------------------
local function CCS_ApplyTitleInitializer()
    local pane = PaperDollFrame and PaperDollFrame.TitleManagerPane
    if not pane or not pane.ScrollBox then return end

    local view = pane.ScrollBox:GetView()
    view:SetElementInitializer("PlayerTitleButtonTemplate", CCS_TitleButtonInitializer)
end

function CCS.HookSetup()
    if CCS.Hooked then return end

        --== Frame Hooks
    CreateTransmogButton()
    
    -- I really like this addon and want its functionality to blend well with Chonky.
    if C_AddOns.IsAddOnLoaded("ClassCodex") == true then
        local btn = _G.ClassCodexWidgetButton
        
        if btn then
            btn:SetScale(.7)
            btn:HookScript("OnClick", function(self, button)

            local sm  = _G.ccsm_sf
            local rf  = _G.ccsrf_sf
            local gf  = _G.ccsgf_sf

            -- Hide Chonky Side panels to allow Class Codex to open without anything being in the way.
            if sm and sm:IsShown() then sm:Hide() end
            if rf and rf:IsShown() then rf:Hide() end
            if gf and gf:IsShown() then gf:Hide() end

            end)
        end
       
    end
   
    if C_AddOns.IsAddOnLoaded("PrettyReps") == false then
        hooksecurefunc(ReputationFrame, "Hide", function() ReputationFrame.ReputationDetailFrame:Hide(); end )
        hooksecurefunc(ReputationFrame.ScrollBox, "Update", ReputationFrame_Update)
        hooksecurefunc(ReputationFrame.ReputationDetailFrame, "Show", ReputationFrame_Update)
        hooksecurefunc(ReputationFrame.ReputationDetailFrame, "Hide", ReputationFrame_Update)
        hooksecurefunc(ReputationFrame, "Show", function() 
                C_Timer.After(0, hookfix)
                InitializeFrameUpdates();
                ReputationFrame_Update()
        end)
    end

    hooksecurefunc(TokenFrame, "Show", function() C_Timer.After(0, hookfix) end)
    hooksecurefunc(TokenFrame.ScrollBox, "Update", function() CurrencyFrame_Update() end)
   
    hooksecurefunc(PaperDollFrame, "Show", function() hookfix(); 
        C_Timer.After(0, function() CharacterFrameTitleText:SetTextColor(
        option("fontcolor_nametitle")[1] or 1,
        option("fontcolor_nametitle")[2] or 1,
        option("fontcolor_nametitle")[3] or 1,
        option("fontcolor_nametitle")[4] or 1
        ) end)
        C_Timer.After(0, hookfix)
    end)

    hooksecurefunc("PaperDollTitlesPane_Update", function()
        CCS_UpdateTitleList()
    end)

    hooksecurefunc("PaperDollTitlesPane_Update", function()
        CreateTitleSearchBox()
    end)

    hooksecurefunc("PaperDollTitlesPane_Update", function()
        CCS_ApplyTitleInitializer()
    end)

    hooksecurefunc(CharacterFrame, "Show", function() 
        if _G["ccsm_sf"] and _G["ccsm_sf"].currentSortBy and _G["ccsm_sf"].currentDir and (_G["ccsm_sf"].currentSortBy ~= option("mplus_sortby") or _G["ccsm_sf"].currentDir ~= option("mplus_direction"))then
            _G["ccsm_sf"].currentSortBy = option("mplus_sortby") or "Name"
            _G["ccsm_sf"].currentDir = option("mplus_direction") or "Ascending"
            CCS.updatemplussideframe()
        end
        ccs_cshow()
        InitializeFrameUpdates()
        CCS:FireEvent("CCS_EVENT_CSHOW")
        GameTooltip:Hide()
        CCS.tooltip:Hide()
        C_Timer.After(0, hookfix)
       
        if _G["CCS_stat_sf"] then _G["CCS_stat_sf"]:SetVerticalScroll(0) end
        CharacterModelScene.ControlFrame:Hide()            
        if C_AddOns.IsAddOnLoaded("NDui") then
            CharacterFrameCloseButton:Hide()
        end
            
        if not CCS.tempEnchantTicker and option("showtempenchants") then
            CCS.tempEnchantTicker = C_Timer.NewTicker(1, function()
                CCS:UpdateTempEnchantDisplay()
            end)
        end
        CharacterFrameTab1.Text:SetTextColor(1,1,1,1)
        CharacterFrameTab2.Text:SetTextColor(1,1,1,1)
        CharacterFrameTab3.Text:SetTextColor(1,1,1,1)
        CharacterFrameTab1.Left:ClearAllPoints()
        CharacterFrameTab1.LeftActive:ClearAllPoints()
        CharacterFrameTab1.LeftHighlight:ClearAllPoints()
        CharacterFrameTab1.Right:ClearAllPoints()
        CharacterFrameTab1.RightActive:ClearAllPoints()
        CharacterFrameTab1.RightHighlight:ClearAllPoints()
        CharacterFrameTab1.Middle:SetPoint("TOPLEFT", CharacterFrameTab1, "TOPLEFT", 0, 0)
        CharacterFrameTab1.Middle:SetPoint("TOPRIGHT", CharacterFrameTab1, "TOPRIGHT", 0, 0)
        CharacterFrameTab1.Middle:SetTexture("Interface\\Masks\\SquareMask.BLP")
        CharacterFrameTab1.MiddleActive:SetPoint("TOPLEFT", CharacterFrameTab1, 0, 0)
        CharacterFrameTab1.MiddleActive:SetPoint("TOPRIGHT", CharacterFrameTab1, 0, 0)
        CharacterFrameTab1.MiddleActive:SetTexture("Interface\\Masks\\SquareMask.BLP")
        CharacterFrameTab1.MiddleHighlight:SetPoint("TOPLEFT", CharacterFrameTab1, 0, 0)
        CharacterFrameTab1.MiddleHighlight:SetPoint("TOPRIGHT", CharacterFrameTab1, 0, 0)
        CharacterFrameTab1.MiddleHighlight:SetGradient("Vertical", CreateColor(0, 0, 0, 1), CreateColor(0, 0, 0, 1)) -- Dark Gray
        CharacterFrameTab1.MiddleActive:SetGradient("Vertical", CreateColor(.25, .25, .25, 1), CreateColor(0, 0, 0, 1)) -- Dark Gray
        CharacterFrameTab1.Middle:SetGradient("Vertical", CreateColor(0, 0, 0, 1), CreateColor(0, 0, 0, 1)) -- Dark Gray
        CharacterFrameTab2.Left:ClearAllPoints()
        CharacterFrameTab2.LeftActive:ClearAllPoints()
        CharacterFrameTab2.LeftHighlight:ClearAllPoints()
        CharacterFrameTab2.Right:ClearAllPoints()
        CharacterFrameTab2.RightActive:ClearAllPoints()
        CharacterFrameTab2.RightHighlight:ClearAllPoints()
        CharacterFrameTab2.Middle:SetPoint("TOPLEFT", CharacterFrameTab2, 0, 0)
        CharacterFrameTab2.Middle:SetPoint("TOPRIGHT", CharacterFrameTab2, 0, 0)
        CharacterFrameTab2.Middle:SetTexture("Interface\\Masks\\SquareMask.BLP")
        CharacterFrameTab2.MiddleActive:SetPoint("TOPLEFT", CharacterFrameTab2, 0, 0)
        CharacterFrameTab2.MiddleActive:SetPoint("TOPRIGHT", CharacterFrameTab2, 0, 0)
        CharacterFrameTab2.MiddleActive:SetTexture("Interface\\Masks\\SquareMask.BLP")
        CharacterFrameTab2.MiddleHighlight:SetPoint("TOPLEFT", CharacterFrameTab2, 0, 0)
        CharacterFrameTab2.MiddleHighlight:SetPoint("TOPRIGHT", CharacterFrameTab2, 0, 0)
        CharacterFrameTab2.MiddleHighlight:SetGradient("Vertical", CreateColor(0, 0, 0, 1), CreateColor(0, 0, 0, 1)) -- Dark Gray        
        CharacterFrameTab2.MiddleActive:SetGradient("Vertical", CreateColor(.25, .25, .25, 1), CreateColor(0, 0, 0, 1)) -- Dark Gray
        CharacterFrameTab2.Middle:SetGradient("Vertical", CreateColor(0, 0, 0, 1), CreateColor(0, 0, 0, 1)) -- Dark Gray
        CharacterFrameTab3.Left:ClearAllPoints()
        CharacterFrameTab3.LeftActive:ClearAllPoints()
        CharacterFrameTab3.LeftHighlight:ClearAllPoints()
        CharacterFrameTab3.Right:ClearAllPoints()
        CharacterFrameTab3.RightActive:ClearAllPoints()
        CharacterFrameTab3.RightHighlight:ClearAllPoints()
        CharacterFrameTab3.Middle:SetPoint("TOPLEFT", CharacterFrameTab3, 0, 0)
        CharacterFrameTab3.Middle:SetPoint("TOPRIGHT", CharacterFrameTab3, 0, 0)
        CharacterFrameTab3.Middle:SetTexture("Interface\\Masks\\SquareMask.BLP")
        CharacterFrameTab3.MiddleActive:SetPoint("TOPLEFT", CharacterFrameTab3, 0, 0)
        CharacterFrameTab3.MiddleActive:SetPoint("TOPRIGHT", CharacterFrameTab3, 0, 0)
        CharacterFrameTab3.MiddleActive:SetTexture("Interface\\Masks\\SquareMask.BLP")
        CharacterFrameTab3.MiddleHighlight:SetPoint("TOPLEFT", CharacterFrameTab3, 0, 0)
        CharacterFrameTab3.MiddleHighlight:SetPoint("TOPRIGHT", CharacterFrameTab3, 0, 0)
        CharacterFrameTab3.MiddleHighlight:SetGradient("Vertical", CreateColor(0, 0, 0, 1), CreateColor(0, 0, 0, 1)) -- Dark Gray
        CharacterFrameTab3.MiddleActive:SetGradient("Vertical", CreateColor(.25, .25, .25, 1), CreateColor(0, 0, 0, 1)) -- Dark Gray
        CharacterFrameTab3.Middle:SetGradient("Vertical", CreateColor(0, 0, 0, 1), CreateColor(0, 0, 0, 1)) -- Dark Gray
            
    end )

    if not PaperDollSidebarTab1._ccsHooked then

        PaperDollSidebarTab1:HookScript("OnClick", function(self, button)
            if C_AddOns.IsAddOnLoaded("Narcissus") then -- Just relocate the mini talent tree so it isn't hidden behind the character frame.
                NarciMiniTalentTree:ClearAllPoints(); 
                NarciMiniTalentTree:SetPoint("TOPLEFT", CharacterFrameBg, "TOPRIGHT", 0, 0)
            end                        
            for _, r in ipairs({ CharacterModelScene:GetRegions() }) do if r.Hide then r:Hide() end end
            CharacterModelFrameBackgroundOverlay:Hide()            
        end)
        PaperDollSidebarTab1._ccsHooked = true

    end

    if not PaperDollSidebarTab2._ccsHooked then
        local TitleManager = PaperDollFrame.TitleManagerPane.ScrollBox.ScrollTarget

        -- Font + background styling
        TitleManager:HookScript("OnUpdate", function()
            for i = 1, TitleManager:GetNumChildren() do
                local child = select(i, TitleManager:GetChildren())

                -- Hide Blizzard background textures
                if child.BgTop then child.BgTop:Hide() end
                if child.BgMiddle then child.BgMiddle:Hide() end
                if child.BgBottom then child.BgBottom:Hide() end

                -- Apply font settings
                if child.text and child.text.GetObjectType and child.text:GetObjectType() == "FontString" then
                    child.text:SetWordWrap(false)
                    child.text:SetFont(
                        option("fontname_titles") or CCS.fontname,
                        option("fontsize_titles") or 10,
                        CCS.textoutline or ""
                    )
                end
            end
        end)

        -- Layout repositioning
        PaperDollSidebarTab2:HookScript("OnClick", function(self, button)
            PaperDollFrame.TitleManagerPane:ClearAllPoints()
            PaperDollFrame.TitleManagerPane:SetPoint("TOPLEFT", CharacterFrameInsetRight, "TOPLEFT", 9, -4)
            PaperDollFrame.TitleManagerPane:SetPoint("BOTTOM", CharacterFrameInsetRight, "BOTTOM", 0, 10)
            PaperDollFrame.TitleManagerPane:SetPoint("RIGHT", CharacterFrameBg, "RIGHT", -50, 0)

            PaperDollFrame.TitleManagerPane.ScrollBox:ClearAllPoints()
            PaperDollFrame.TitleManagerPane.ScrollBox:SetPoint("TOPLEFT", CharacterFrameInsetRight, "TOPLEFT", 9, -30)
            PaperDollFrame.TitleManagerPane.ScrollBox:SetPoint("BOTTOM", CharacterFrameInsetRight, "BOTTOM", 0, 10)
            PaperDollFrame.TitleManagerPane.ScrollBox:SetPoint("RIGHT", CharacterFrameBg, "RIGHT", -30, 0)

            TitleManager:SetPoint("RIGHT", CharacterFrameBg, "RIGHT", -24, 0)

            -- Background repositioning
            for i = 1, TitleManager:GetNumChildren() do
                local child = select(i, TitleManager:GetChildren())
                if child.BgTop then child.BgTop:SetPoint("RIGHT", TitleManager, "RIGHT") child.BgTop:Hide() end
                if child.BgMiddle then child.BgMiddle:SetPoint("RIGHT", TitleManager, "RIGHT") child.BgMiddle:Hide() end
                if child.BgBottom then child.BgBottom:SetPoint("RIGHT", TitleManager, "RIGHT") child.BgBottom:Hide() end
            end

            -- Narcissus reposition
            if C_AddOns.IsAddOnLoaded("Narcissus") then
                NarciMiniTalentTree:ClearAllPoints()
                NarciMiniTalentTree:SetPoint("TOPLEFT", CharacterFrameBg, "TOPRIGHT", 0, 0)
            end
            for _, r in ipairs({ CharacterModelScene:GetRegions() }) do if r.Hide then r:Hide() end end
            CharacterModelFrameBackgroundOverlay:Hide()
            
        end)

        PaperDollSidebarTab2._ccsHooked = true
    end


    if not PaperDollSidebarTab3._ccsHooked then
        local EquipmentManager = PaperDollFrame.EquipmentManagerPane.ScrollBox.ScrollTarget; 

        PaperDollSidebarTab3:HookScript("OnClick", function(self, button)
            PaperDollFrame.EquipmentManagerPane:ClearAllPoints()
            PaperDollFrame.EquipmentManagerPane:SetPoint("TOPLEFT", CharacterFrameInsetRight, "TOPLEFT", 9, -40)
            PaperDollFrame.EquipmentManagerPane:SetPoint("BOTTOM", CharacterFrameInsetRight, "BOTTOM", 0, 10)
            PaperDollFrame.EquipmentManagerPane:SetPoint("RIGHT", CharacterFrameBg, "RIGHT")
            PaperDollFrame.EquipmentManagerPane.ScrollBox:ClearAllPoints()
            PaperDollFrame.EquipmentManagerPane.ScrollBox:SetPoint("TOPLEFT", PaperDollFrameEquipSet, "BOTTOMLEFT", -5, -4)
            PaperDollFrame.EquipmentManagerPane.ScrollBox:SetPoint("BOTTOM", CharacterFrameInsetRight, "BOTTOM", 0, 10)
            PaperDollFrame.EquipmentManagerPane.ScrollBox:SetPoint("RIGHT", CharacterFrameBg, "RIGHT", -30, 0)
            EquipmentManager:SetPoint("RIGHT", CharacterFrameBg, "RIGHT", -24, 0)
        
            PaperDollFrameEquipSet:SetPoint("TOPLEFT", PaperDollFrame.EquipmentManagerPane, "TOPLEFT", 20, 0)
        
            for i = 1, EquipmentManager:GetNumChildren() do 
                local child = select(i, EquipmentManager:GetChildren()) 
                if child.BgTop then child.BgTop:SetPoint("RIGHT", EquipmentManager, "RIGHT") end -- child.BgTop:Hide() end 
                if child.BgMiddle then child.BgMiddle:SetPoint("RIGHT", EquipmentManager, "RIGHT") end --child.BgMiddle:Hide() end 
                if child.BgBottom then child.BgBottom:SetPoint("RIGHT", EquipmentManager, "RIGHT") end --child.BgBottom:Hide() end 
            end

            if C_AddOns.IsAddOnLoaded("Narcissus") then -- Just relocate the mini talent tree so it isn't hidden behind the character frame.
                NarciMiniTalentTree:ClearAllPoints(); 
                NarciMiniTalentTree:SetPoint("TOPLEFT", CharacterFrameBg, "TOPRIGHT", 0, 0)
            end   
            for _, r in ipairs({ CharacterModelScene:GetRegions() }) do if r.Hide then r:Hide() end end
            CharacterModelFrameBackgroundOverlay:Hide()
        end)
        PaperDollSidebarTab3._ccsHooked = true
    end
    
    hooksecurefunc(CharacterFrame, "Hide", function() 
        GameTooltip:Hide(); 
        CCS.tooltip:Hide(); 
        CCS.StopBGAnimation(modbg);
        if _G["ccsgf_sf"] ~= nil and not InCombatLockdown() then
            _G["ccsgf_sf"]:Hide()
        end
        if CCS.tempEnchantTicker then
            CCS.tempEnchantTicker:Cancel()
            CCS.tempEnchantTicker = nil
        end
        
        end )

    CCS.Hooked = true
end

function module:SetupBlizzardFrameOverrides()
	--------------------------------
	-- Only process these events once
	--------------------------------
    CharacterFrameInset.Bg:ClearAllPoints();
    CharacterFrameInset.Bg:SetPoint("TOPLEFT", CharacterFrame, "TOPLEFT", 4, -60)
    CharacterFrameInset:Hide();
   
    CharacterFrameBg:SetVertexColor(0,0,0,0);
    CharacterFrameBg:ClearAllPoints()
    CharacterFrameBg:SetPoint("TOPLEFT", CharacterFrame, "TOPLEFT", 0, 0);

    CharacterFrame.Background:ClearAllPoints()
    CharacterFrame.Background:SetPoint("TOPLEFT", CharacterFrame, "TOPLEFT", 0, 0);
    CharacterFrame.Background:Hide()

    CharacterFrame.TopTileStreaks:Hide()
    ReputationFrame.ReputationDetailFrame:SetFrameStrata("HIGH")
    ReputationFrame.ReputationDetailFrame:SetFrameLevel(1000)
    ReputationFrame.ReputationDetailFrame.Border.Bg:SetColorTexture(0,0,0,1)
    ReputationFrame.ReputationDetailFrame:SetPoint("TOPLEFT", ReputationFrame, "TOPRIGHT", 27, 0)

    local charbg = _G["CharacterFrameBgbg"] 
    local charbgtex = _G["CharacterFrameBgbgtex"] or charbg:CreateTexture("CharacterFrameBgbgtex", "BACKGROUND", nil, 1)    
    
    GearManagerPopupFrame:SetFrameStrata("DIALOG")
    GearManagerPopupFrame.IconSelector:SetFrameStrata("FULLSCREEN")
    
    charbg:ClearAllPoints()
    charbg:SetAllPoints(CharacterFrameBg)
    charbg:SetFrameStrata("BACKGROUND")
    charbg:SetFrameLevel(0)    
    charbgtex:ClearAllPoints()
    charbgtex:SetAllPoints()
    charbgtex:SetTexture("Interface\\Masks\\SquareMask.BLP")

    local CCSsetbtn = _G["CCSsetbtn"] or CreateFrame("Button", "CCSsetbtn", CharacterFrame)
    CCSsetbtn:SetSize(32, 32)
    CCSsetbtn:SetPoint("TOPRIGHT", CharacterFrameCloseButton, "TOPLEFT", -5, 0)
    CCSsetbtn:SetScale(.5)
    CCSsetbtn:SetFrameLevel(510)
    CCSsetbtn:Show()
    local optionsFrame = _G["CCS_Options"]
    CCSsetbtn:SetScript("OnClick", function()
        if InCombatLockdown() then
            PlaySound(8959)
            RaidNotice_AddMessage(RaidBossEmoteFrame, format("CCS %s", ERR_AFFECTING_COMBAT), ChatTypeInfo["SYSTEM"])
            return
        end
        if optionsFrame then
            if optionsFrame:IsShown() then
                optionsFrame:Hide()
            else
                optionsFrame:Show()
                optionsFrame:SetPropagateKeyboardInput(true)
            end
        end
        PlaySound(SOUNDKIT.IG_CHARACTER_INFO_TAB)
    end)

    CharacterModelScene.GearEnchantAnimation:ClearAllPoints()
    CharacterFrameTitleText:ClearAllPoints();
    CharacterFrameTitleText:SetPoint("LEFT", CharacterFrame, "LEFT", 50, 0)
    CharacterFrameTitleText:SetPoint("RIGHT", CharacterFrameInset.Bg, "RIGHT", -40, 0)
    CharacterLevelText:ClearAllPoints()
    CharacterLevelText:SetPoint("TOP", CharacterFrameTitleText, "BOTTOM", 0, 0)
    CharacterFrameTitleText:SetShown(option("showcharname"))
    CharacterLevelText:SetShown(option("showclasslevel"))
    CharacterFrame.NineSlice:Hide()
    CharacterFramePortrait:Hide()

    CharacterFrameInsetRight.Bg:ClearAllPoints();
    CharacterFrameInsetRight.Bg:SetPoint("BOTTOMLEFT", CharacterStatsPane, "TOPLEFT",6,-27)
    CharacterFrameInsetRight.Bg:SetPoint("TOPRIGHT", CharacterFrameBg, "TOPRIGHT",-5,-5)    

    local bcolor = CCS.NormalizeColor(CCS.StyleColor.border)
    CharacterFrameInsetRight.Bg:SetTexture("Interface\\AddOns\\ChonkyCharacterSheet\\Media\\Textures\\Frame\\parchment.png")
    CharacterFrameInsetRight.Bg:SetVertexColor(bcolor[1],bcolor[2],bcolor[3],1)
    
    CharacterFrameInsetRight:ClearAllPoints();
    CharacterFrameInsetRight:SetPoint("TOPLEFT", CharacterFrameInset.Bg, "TOPRIGHT", 4, 0)
    CharacterFrameInsetRight:SetPoint("BOTTOMRIGHT", CharacterFrameInset.Bg, "BOTTOMRIGHT", 250, 0)
	CharacterFrameInsetRight:SetPoint("BOTTOMRIGHT", CharacterFrameBg, "BOTTOMRIGHT", -4, 0)    
    CharacterStatsPane.ClassBackground:Hide()
    
	PaperDollSidebarTabs:SetPoint("LEFT", CharacterFrameInsetRight,"LEFT",0,0)
	PaperDollSidebarTabs:SetPoint("BOTTOMRIGHT", CharacterFrameInsetRight,"TOPRIGHT",0,4)

	local sbtxoffset = (267 - ((#PAPERDOLL_SIDEBARS+1) * 33)) / 2
	PaperDollSidebarTab3:SetPoint("BOTTOMRIGHT", PaperDollSidebarTabs,"BOTTOMRIGHT",-sbtxoffset,0)    
    
    PaperDollFrame:UnregisterAllEvents()
    PaperDollInnerBorderBottom:Hide()
    PaperDollInnerBorderBottom2:Hide()
    PaperDollInnerBorderBottomLeft:Hide()
    PaperDollInnerBorderBottomRight:Hide()
    PaperDollInnerBorderLeft:Hide()
    PaperDollInnerBorderRight:Hide()
    PaperDollInnerBorderTop:Hide()
    PaperDollInnerBorderTopLeft:Hide()
    PaperDollInnerBorderTopRight:Hide()
    CharacterFrameInsetRight.NineSlice:Hide()
    
    CharacterBackSlotFrame:Hide()
    CharacterChestSlotFrame:Hide()
    CharacterFeetSlotFrame:Hide()
    CharacterFinger0SlotFrame:Hide()
    CharacterFinger1SlotFrame:Hide()
    CharacterHandsSlotFrame:Hide()
    CharacterHeadSlotFrame:Hide()
    CharacterLegsSlotFrame:Hide()
    CharacterMainHandSlotFrame:Hide()
    CharacterNeckSlotFrame:Hide()
    CharacterSecondaryHandSlotFrame:Hide()
    CharacterShirtSlotFrame:Hide()
    CharacterShoulderSlotFrame:Hide()
    CharacterTabardSlotFrame:Hide()
    CharacterTrinket0SlotFrame:Hide()
    CharacterTrinket1SlotFrame:Hide()
    CharacterWaistSlotFrame:Hide()
    CharacterWristSlotFrame:Hide()

    for _,region in ipairs({CharacterMainHandSlot:GetRegions()}) do
        if not region:GetName() then region:Hide() end
    end

    for _,region in ipairs({CharacterSecondaryHandSlot:GetRegions()}) do
        if not region:GetName() then region:Hide() end
    end
    
    select(16, CharacterMainHandSlot:GetRegions()):SetTexCoord(.8,.8,.8,.8,.8,.8,.8,.8)
    select(17, CharacterMainHandSlot:GetRegions()):SetTexCoord(.8,.8,.8,.8,.8,.8,.8,.8)    
    select(16, CharacterSecondaryHandSlot:GetRegions()):SetTexCoord(.8,.8,.8,.8,.8,.8,.8,.8)
    select(17, CharacterSecondaryHandSlot:GetRegions()):SetTexCoord(.8,.8,.8,.8,.8,.8,.8,.8)

    CharacterFrameTab1.Text:SetTextColor(1,1,1,1)
    CharacterFrameTab2.Text:SetTextColor(1,1,1,1)
    CharacterFrameTab3.Text:SetTextColor(1,1,1,1)
    local tab_scale = option("tab_scale") or 1
    CharacterFrameTab1:SetPoint("TOPLEFT", CharacterFrame, "BOTTOMLEFT", 35/tab_scale, 2/tab_scale)
    CharacterFrameTab1.Left:ClearAllPoints()
    CharacterFrameTab1.LeftActive:ClearAllPoints()
    CharacterFrameTab1.LeftHighlight:ClearAllPoints()
    CharacterFrameTab1.Right:ClearAllPoints()
    CharacterFrameTab1.RightActive:ClearAllPoints()
    CharacterFrameTab1.RightHighlight:ClearAllPoints()
    CharacterFrameTab1.Middle:SetPoint("TOPLEFT", CharacterFrameTab1, "TOPLEFT", 0, 0)
    CharacterFrameTab1.Middle:SetPoint("TOPRIGHT", CharacterFrameTab1, "TOPRIGHT", 0, 0)
    CharacterFrameTab1.Middle:SetTexture("Interface\\Masks\\SquareMask.BLP")
    CharacterFrameTab1.MiddleActive:SetPoint("TOPLEFT", CharacterFrameTab1, 0, 0)
    CharacterFrameTab1.MiddleActive:SetPoint("TOPRIGHT", CharacterFrameTab1, 0, 0)
    CharacterFrameTab1.MiddleActive:SetTexture("Interface\\Masks\\SquareMask.BLP")
    CharacterFrameTab1.MiddleHighlight:SetPoint("TOPLEFT", CharacterFrameTab1, 0, 0)
    CharacterFrameTab1.MiddleHighlight:SetPoint("TOPRIGHT", CharacterFrameTab1, 0, 0)
    CharacterFrameTab1.MiddleHighlight:SetGradient("Vertical", CreateColor(0, 0, 0, 1), CreateColor(0, 0, 0, 1)) -- Dark Gray
    CharacterFrameTab1.MiddleActive:SetGradient("Vertical", CreateColor(0, 0, 0, 1), CreateColor(0, 0, 0, 1)) -- Dark Gray
    CharacterFrameTab1.Middle:SetGradient("Vertical", CreateColor(0, 0, 0, 1), CreateColor(0, 0, 0, 1)) -- Dark Gray

    CharacterFrameTab2:SetPoint("TOPLEFT", CharacterFrameTab1, "TOPRIGHT", 3, 0)
    CharacterFrameTab2.Left:ClearAllPoints()
    CharacterFrameTab2.LeftActive:ClearAllPoints()
    CharacterFrameTab2.LeftHighlight:ClearAllPoints()
    CharacterFrameTab2.Right:ClearAllPoints()
    CharacterFrameTab2.RightActive:ClearAllPoints()
    CharacterFrameTab2.RightHighlight:ClearAllPoints()
    CharacterFrameTab2.Middle:SetPoint("TOPLEFT", CharacterFrameTab2, 0, 0)
    CharacterFrameTab2.Middle:SetPoint("TOPRIGHT", CharacterFrameTab2, 0, 0)
    CharacterFrameTab2.Middle:SetTexture("Interface\\Masks\\SquareMask.BLP")
    CharacterFrameTab2.MiddleActive:SetPoint("TOPLEFT", CharacterFrameTab2, 0, 0)
    CharacterFrameTab2.MiddleActive:SetPoint("TOPRIGHT", CharacterFrameTab2, 0, 0)
    CharacterFrameTab2.MiddleActive:SetTexture("Interface\\Masks\\SquareMask.BLP")
    CharacterFrameTab2.MiddleHighlight:SetPoint("TOPLEFT", CharacterFrameTab2, 0, 0)
    CharacterFrameTab2.MiddleHighlight:SetPoint("TOPRIGHT", CharacterFrameTab2, 0, 0)
    CharacterFrameTab2.MiddleHighlight:SetGradient("Vertical", CreateColor(0, 0, 0, 1), CreateColor(0, 0, 0, 1)) -- Dark Gray        
    CharacterFrameTab2.MiddleActive:SetGradient("Vertical", CreateColor(0, 0, 0, 1), CreateColor(0, 0, 0, 1)) -- Dark Gray
    CharacterFrameTab2.Middle:SetGradient("Vertical", CreateColor(0, 0, 0, 1), CreateColor(0, 0, 0, 1)) -- Dark Gray

    CharacterFrameTab3:SetPoint("TOPLEFT", CharacterFrameTab2, "TOPRIGHT", 3, 0)
    CharacterFrameTab3.Left:ClearAllPoints()
    CharacterFrameTab3.LeftActive:ClearAllPoints()
    CharacterFrameTab3.LeftHighlight:ClearAllPoints()
    CharacterFrameTab3.Right:ClearAllPoints()
    CharacterFrameTab3.RightActive:ClearAllPoints()
    CharacterFrameTab3.RightHighlight:ClearAllPoints()
    CharacterFrameTab3.Middle:SetPoint("TOPLEFT", CharacterFrameTab3, 0, 0)
    CharacterFrameTab3.Middle:SetPoint("TOPRIGHT", CharacterFrameTab3, 0, 0)
    CharacterFrameTab3.Middle:SetTexture("Interface\\Masks\\SquareMask.BLP")
    CharacterFrameTab3.MiddleActive:SetPoint("TOPLEFT", CharacterFrameTab3, 0, 0)
    CharacterFrameTab3.MiddleActive:SetPoint("TOPRIGHT", CharacterFrameTab3, 0, 0)
    CharacterFrameTab3.MiddleActive:SetTexture("Interface\\Masks\\SquareMask.BLP")
    CharacterFrameTab3.MiddleHighlight:SetPoint("TOPLEFT", CharacterFrameTab3, 0, 0)
    CharacterFrameTab3.MiddleHighlight:SetPoint("TOPRIGHT", CharacterFrameTab3, 0, 0)
    CharacterFrameTab3.MiddleHighlight:SetGradient("Vertical", CreateColor(0, 0, 0, 1), CreateColor(0, 0, 0, 1)) -- Dark Gray
    CharacterFrameTab3.MiddleActive:SetGradient("Vertical", CreateColor(0, 0, 0, 1), CreateColor(0, 0, 0, 1)) -- Dark Gray
    CharacterFrameTab3.Middle:SetGradient("Vertical", CreateColor(0, 0, 0, 1), CreateColor(0, 0, 0, 1)) -- Dark Gray
 
    if option("skinchartabs") then
        CCS.SkinCharacterButtons()
    elseif CharacterFrameTab1 and CharacterFrameTab1.CCS_BG and CharacterFrameTab1.CCS_BG:IsShown() then
        CCS.CharacterButtonsRevert()
    end
    PaperDollFrame:SetPoint("BOTTOMRIGHT", CharacterFrameBg, "BOTTOMRIGHT", 0, 0)

    -- [Toast] Create Base Frame
    local toast = _G["CCS_TOAST"] or CreateFrame("FRAME","CCS_TOAST",UIParent)
    toast:SetPoint("TOP",UIParent,"TOP",0,-160)
    toast:SetWidth(302)
    toast:SetHeight(70)
    toast:SetMovable(true)
    toast:SetUserPlaced(false)
    toast:SetClampedToScreen(true)
    toast:RegisterForDrag("LeftButton")
    toast:SetScript("OnDragStart",toast.StartMoving)
    toast:SetScript("OnDragStop",toast.StopMovingOrSizing)
    toast:Hide()
    toast.texture = toast:CreateTexture(nil,"BACKGROUND")
    toast.texture:SetPoint("TOPLEFT",toast,"TOPLEFT",-6,4)
    toast.texture:SetPoint("BOTTOMRIGHT",toast,"BOTTOMRIGHT",4,-4)
    toast.texture:SetTexture("Interface\\Garrison\\GarrisonToast")
    toast.texture:SetTexCoord(0,.61,.33,.48)
    toast.title = _G["CCS_TOASTfs1"] or toast:CreateFontString("CCS_TOASTfs1")
    toast.title:SetPoint("TOPLEFT",toast,"TOPLEFT",23,-10)
    toast.title:SetWidth(260)
    toast.title:SetHeight(16)
    toast.title:SetJustifyV("TOP")
    toast.title:SetJustifyH("LEFT")
    toast.title:SetFont(CCS.fontname, 12, CCS.textoutline)
    toast.title:Show()
    toast.description = _G["CCS_TOASTfs2"] or toast:CreateFontString("CCS_TOASTfs2")
    toast.description:SetPoint("TOPLEFT",toast.title,"TOPLEFT",1,-23)
    toast.description:SetWidth(258)
    toast.description:SetHeight(32)
    toast.description:SetJustifyV("TOP")
    toast.description:SetJustifyH("LEFT")
    toast.description:SetFont(CCS.fontname, 12, CCS.textoutline)
    toast.description:Show()

    ReputationFrame:ClearAllPoints()
    ReputationFrame:SetPoint("TOPLEFT", CharacterFrame, "TOPLEFT", 0, 0)
    ReputationFrame:SetPoint("BOTTOMRIGHT", CharacterFrameBg, "BOTTOMRIGHT", 0, 7)
    ReputationFrame.ScrollBox:ClearAllPoints()
    ReputationFrame.ScrollBox:SetPoint("TOPLEFT", CharacterFrameInset, "TOPLEFT", 4, -4)
    ReputationFrame.ScrollBox:SetPoint("BOTTOMRIGHT", CharacterFrameBg, "BOTTOMRIGHT", -30, 7)
    ReputationFrame.filterDropdown:ClearAllPoints()
    ReputationFrame.filterDropdown:SetPoint("TOPRIGHT", CharacterFrameBg, "TOPRIGHT", -9, -30)    
    if ReputationFrame.HeaderBg == nil then
        ReputationFrame.HeaderBg = ReputationFrame:CreateTexture(nil, "BACKGROUND", nil)
        ReputationFrame.HeaderBg:SetPoint("TOPLEFT", ReputationFrame, "TOPLEFT",5,-5)
        ReputationFrame.HeaderBg:SetPoint("TOPRIGHT", ReputationFrame, "TOPRIGHT",25,-5)  
        ReputationFrame.HeaderBg:SetPoint("BOTTOM", ReputationFrame.ScrollBox, "TOP",0,2)  
        ReputationFrame.HeaderBg:SetTexture("Interface\\AddOns\\ChonkyCharacterSheet\\Media\\Textures\\Frame\\parchment2.png")
    end
    ReputationFrame.HeaderBg:SetVertexColor(bcolor[1],bcolor[2],bcolor[3],1)
    ReputationFrame.HeaderBg:SetShown(option("showframeheaderbg"))
    
    local Height = 520  -- Hard code it for now
    local Left = 120  -- Hard code it for now
   
    CharacterModelScene:ClearAllPoints();
    CharacterModelScene:SetHeight(Height)
    CharacterModelScene:SetWidth(Height/CCS.ModelAspect)
    CharacterModelScene:SetPoint("CENTER", CharacterFrameInset.Bg, "CENTER", 0, -20);
    CharacterModelScene:SetPoint("TOP", CharacterFrameInset.Bg, "TOP", 0, -5);    
    CharacterModelScene:SetFrameStrata("Medium")
    CharacterModelScene:SetFrameLevel(9000)
    CharacterModelScene:Show();
    
    CharacterModelFrameBackgroundTopLeft:Hide();
    CharacterModelFrameBackgroundBotLeft:Hide();
    CharacterModelFrameBackgroundTopRight:Hide();
    CharacterModelFrameBackgroundBotRight:Hide();
    CharacterModelFrameBackgroundOverlay:ClearAllPoints()
    CharacterModelFrameBackgroundOverlay:SetPoint("TOPLEFT", CharacterModelFrameBackgroundTopLeft, "TOPLEFT", 0, 0)
    CharacterModelFrameBackgroundOverlay:SetPoint("BOTTOMRIGHT", CharacterModelFrameBackgroundBotRight, "BOTTOMRIGHT", 0, 70)
    CharacterModelFrameBackgroundOverlay:Hide()
    CharacterModelFrameBackgroundOverlay:SetTexture("")
    for _, r in ipairs({ CharacterModelScene:GetRegions() }) do if r.Hide then r:Hide() end end
    
    if PaperDollInnerBorderBottom then PaperDollInnerBorderBottom:Hide() end
    if PaperDollInnerBorderBottom2 then PaperDollInnerBorderBottom2:Hide() end
    if PaperDollInnerBorderBottomLeft then PaperDollInnerBorderBottomLeft:Hide() end
    if PaperDollInnerBorderBottomRight then PaperDollInnerBorderBottomRight:Hide() end
    if PaperDollInnerBorderTop then PaperDollInnerBorderTop:Hide() end
    if PaperDollInnerBorderTopLeft then PaperDollInnerBorderTopLeft:Hide() end
    if PaperDollInnerBorderTopRight then PaperDollInnerBorderTopRight:Hide() end
    
    if CCS.Themes ~= nil and CCS.Themes.enabled == true and option("theme") ~= "None" then
        CCS.CreateChonkyNineSlice(modbg)
    end

    TokenFramePopup:SetFrameStrata("HIGH")
    TokenFramePopup.Border.Bg:SetColorTexture(0, 0, 0, 1)
    CurrencyTransferLog:SetFrameStrata("HIGH")

    if not TokenFrame.CCS_Init and not TokenFrame:IsProtected() then
        TokenFrame:ClearAllPoints()
        TokenFrame:SetPoint("TOPLEFT", CharacterFrame, "TOPLEFT", 0, 0)
        TokenFrame:SetPoint("BOTTOMRIGHT", CharacterFrameBg, "BOTTOMRIGHT", 0, 0)
        TokenFrame.ScrollBox:ClearAllPoints()
        TokenFrame.ScrollBox:SetPoint("TOPLEFT", CharacterFrameInset, "TOPLEFT", 4, -4)
        TokenFrame.ScrollBox:SetPoint("BOTTOMRIGHT", CharacterFrameBg, "BOTTOMRIGHT", -30, 26)    -- 325, 26
        TokenFrame.CCS_Init = true
    end

    if TokenFrame.HeaderBg == nil then
        TokenFrame.HeaderBg = TokenFrame:CreateTexture(nil, "BACKGROUND", nil)
        TokenFrame.HeaderBg:SetPoint("TOPLEFT", TokenFrame, "TOPLEFT",5,-5)
        TokenFrame.HeaderBg:SetPoint("TOPRIGHT", TokenFrame, "TOPRIGHT",-5,-5)  
        TokenFrame.HeaderBg:SetPoint("BOTTOM", TokenFrame.ScrollBox, "TOP",0,2)  
        TokenFrame.HeaderBg:SetTexture("Interface\\AddOns\\ChonkyCharacterSheet\\Media\\Textures\\Frame\\parchment2.png")
    end
    TokenFrame.HeaderBg:SetVertexColor(bcolor[1],bcolor[2],bcolor[3],1)
    TokenFrame.HeaderBg:SetShown(option("showframeheaderbg"))
    
    if C_AddOns.IsAddOnLoaded("Pawn") then
        PawnUI_InventoryPawnButton:ClearAllPoints()
        PawnUI_InventoryPawnButton:SetPoint("BOTTOMRIGHT", CharacterFrameInset.Bg, "BOTTOMRIGHT", 0, -55)
    end
 
    if not _G["ccs_sf"] then 
        
        if not _G["CCSf"] then CreateFrame("Frame", "CCSf", CharacterFrame) end
        local ccsf_af = _G["ccsf_af"] or CreateFrame("Frame", "ccsf_af", CharacterFrame, "SecureHandlerBaseTemplate");
        
        ccsf_af:ClearAllPoints()
        ccsf_af:SetPoint("TOPLEFT", CharacterFrame, "TOPRIGHT",  option("hpad")+63, 0);
        CCSf:ClearAllPoints(); 
        CCSf:SetPoint("TOPLEFT", ccsf_af, "TOPRIGHT", 0, 0); 
        CCSf:SetSize(900, 640)
        CCSf:Hide()
        
        local sf = _G["ccs_sf"] or CreateFrame("Frame", "ccs_sf", CharacterFrame);
        local sf_bg = _G["ccs_sf_bg"] or sf:CreateTexture("ccs_sf_bg", "BACKGROUND", nil, 1)        
        local sf_topbar = _G["ccs_sf_tb"] or sf:CreateTexture("ccs_sf_tb", "BACKGROUND", nil, 2)
        local sf_topstreaks = _G["ccs_sf_ts"] or sf:CreateTexture("ccs_sf_ts", "BACKGROUND", nil, 2)
        local sf_bottombar = _G["ccs_sf_bb"] or sf:CreateTexture("ccs_sf_bb", "BACKGROUND", nil, 2)
        
        sf:SetScale(.69)
        sf_bg:Show()
    end

    -- Create the character model button
    modelbtn:SetSize(23, 23)
    modelbtn:SetPoint("BOTTOMRIGHT", CharacterFrameInsetRight, "BOTTOMLEFT", -120, 5)    
    modelbtn:SetFrameStrata("HIGH")
    CCS:ApplyIconStyle(modelbtn, "showchar", 20)    
    modelbtnfont1:SetFont(option("fontname_showchar") or CCS.fontname, (option("fontsize_showchar") or 10), CCS.textoutline)
    modelbtnfont1:SetPoint("BOTTOM", modelbtn, "TOP", -3 , 2)
    modelbtnfont1:SetText(MOUNT_JOURNAL_PLAYER)
    modelbtnfont1:SetWordWrap(true)

    modelbtn:SetScript("OnClick", function()
            if not InCombatLockdown() then 
                CCS.Clicky() 
            else
                PlaySound(8959)
                RaidNotice_AddMessage(RaidBossEmoteFrame, format("%s", ERR_AFFECTING_COMBAT), ChatTypeInfo["SYSTEM"])
            end 
    end)
    
    modbg:ClearAllPoints()
    modbg:SetPoint("TOPLEFT", CharacterHeadSlot, "TOPLEFT", 0, 4)
    modbg:SetPoint("RIGHT", CharacterHandsSlot, "RIGHT", 2, 0)    
    modbg:SetPoint("BOTTOM", CharacterMainHandSlot, "BOTTOM", 0, -7)        
    modbg:SetFrameStrata("LOW")
    modbg:SetFrameLevel(1)
end

function module:UpdateStyle()
    local charbg = _G["CharacterFrameBgbg"] 
    local charbgtex = _G["CharacterFrameBgbgtex"] or charbg:CreateTexture("CharacterFrameBgbgtex", "BACKGROUND", nil, 1)    
    local bgr, bgg, bgb, bgalpha = option("bgcolor")[1], option("bgcolor")[2], option("bgcolor")[3], option("bgcolor")[4];
    --[[
    if option("theme") ~= "None" and CCS.Themes.enabled then
        bgr, bgg, bgb, bgalpha = unpack({0,0,0,1})
    end--]]

    charbgtex:SetVertexColor(bgr,bgg,bgb,bgalpha);
    if option("theme") ~= "None" and CCS.Themes.enabled then
        CharacterFrameInsetRight.Bg:Show()
    else
        CharacterFrameInsetRight.Bg:SetShown(option("showsidebarbg"))
    end
    CCS:SkinBlizzardButton(CharacterFrameCloseButton, "x", 26)

    local CCSsetbtn = _G["CCSsetbtn"] or CreateFrame("Button", "CCSsetbtn", CharacterFrame)
   CCS:ApplyIconStyle(CCSsetbtn, "gear", 32)
   CCS:ApplyIconStyle(modelbtn, "showchar", 20)

    local ttfontsize = option("fontsize_nametitle") or 12
    CharacterFrameTitleText:SetPoint("TOP", CharacterFrame, "TOP", 0, -(10+5*ttfontsize/12))
    CharacterFrameTitleText:SetFont( option("fontname_nametitle") or CCS.fontname, ttfontsize , CCS.textoutline)
    if option("showfontshadow") == true then
        CharacterFrameTitleText:SetShadowColor(unpack(option("fontshadowcolor") or {0,0,0,1}))
        CharacterFrameTitleText:SetShadowOffset(option("fontshadowx") or 0, option("fontshadowy") or 0)
    end	                                                
    
    CharacterFrameTitleText:SetTextColor(unpack(option("fontcolor_nametitle") or {1,1,1,1}))

    CharacterLevelText:SetFont(option("fontname_levelclass") or CCS.fontname, (option("fontsize_levelclass") or 12) , CCS.textoutline)
    if option("showfontshadow") == true then
        CharacterLevelText:SetShadowColor(unpack(option("fontshadowcolor") or {0,0,0,1}))
        CharacterLevelText:SetShadowOffset(option("fontshadowx") or 0, option("fontshadowy") or 0)
    end	    
    
    local bcolor = CCS.NormalizeColor(CCS.StyleColor.border)
    CharacterFrameInsetRight.Bg:SetVertexColor(bcolor[1],bcolor[2],bcolor[3],1)
    ReputationFrame.HeaderBg:SetVertexColor(bcolor[1],bcolor[2],bcolor[3],1)
    ReputationFrame.HeaderBg:SetShown(option("showframeheaderbg"))
    TokenFrame.HeaderBg:SetVertexColor(bcolor[1],bcolor[2],bcolor[3],1)
    TokenFrame.HeaderBg:SetShown(option("showframeheaderbg"))
    
    modelbtnfont1:SetFont(option("fontname_showchar") or CCS.fontname, (option("fontsize_showchar") or 10), CCS.textoutline)
    if option("showfontshadow") == true then
        modelbtnfont1:SetShadowColor(unpack(option("fontshadowcolor") or {0,0,0,1}))
        modelbtnfont1:SetShadowOffset(option("fontshadowx") or 0, option("fontshadowy") or 0)
    end	                                                
    
    modelbtnfont1:SetTextColor(unpack(option("fontcolor_showchar") or {1,1,1,1}))
    if option("hidemodelbg") then modbg:Hide() else modbg:Show() end
end

function module:ApplyDynamicLayout()
    local scaling = option("sheetscale") or 1
    local Bgoffset = option("hpad")
	--------------------------------
	-- Only process hpad/vpad
	--------------------------------
	if CCS.lastChangedOption == nil or CCS.lastChangedOption == "vpad" or CCS.lastChangedOption == "hpad" then
		CharacterFrame:SetHeight(479+(7*option("vpad"))) -- Do not allow the frame to get any smaller than the default bliz frame
		CharacterFrameInset.Bg:SetPoint("BOTTOMRIGHT", CharacterFrame, "BOTTOMLEFT", 330+option("hpad"), 30)
	
        if C_AddOns.IsAddOnLoaded("DejaCharacterStats") then
			CharacterFrameBg:SetPoint("BOTTOMRIGHT", CharacterFrame, "BOTTOMRIGHT",Bgoffset, 0); 
		else
			CharacterFrameBg:SetPoint("BOTTOMRIGHT", CharacterFrame, "BOTTOMRIGHT", Bgoffset+65, 0); --279  .449
		end   
        
        CharacterFrame.Background:SetPoint("BOTTOMRIGHT", CharacterFrame, "BOTTOMRIGHT", Bgoffset+65, 0); --275  .449

		CharacterFrameCloseButton:ClearAllPoints();
		CharacterFrameCloseButton:SetPoint("TOPRIGHT", CharacterFrameBg, "TOPRIGHT", -18, -10)
		CharacterFrameCloseButton:SetSize(32, 32)
		CharacterFrameCloseButton:SetScale(.5)
		---------------
		-- All slots on the left (under head) are tied back to this slot
		---------------
		CharacterHeadSlot:ClearAllPoints()
		CharacterHeadSlot:SetPoint("TOPLEFT", CharacterFrameBg, "TOPLEFT", 36, -69)
		CharacterNeckSlot:ClearAllPoints()
		CharacterNeckSlot:SetPoint("TOPLEFT", CharacterHeadSlot, "BOTTOMLEFT", 0, -option("vpad"))
		CharacterShoulderSlot:ClearAllPoints()
		CharacterShoulderSlot:SetPoint("TOPLEFT", CharacterNeckSlot, "BOTTOMLEFT", 0, -option("vpad"))
		CharacterBackSlot:ClearAllPoints()
		CharacterBackSlot:SetPoint("TOPLEFT", CharacterShoulderSlot, "BOTTOMLEFT", 0, -option("vpad"))
		CharacterChestSlot:ClearAllPoints()
		CharacterChestSlot:SetPoint("TOPLEFT", CharacterBackSlot, "BOTTOMLEFT", 0, -option("vpad"))
		CharacterShirtSlot:ClearAllPoints()
		CharacterShirtSlot:SetPoint("TOPLEFT", CharacterChestSlot, "BOTTOMLEFT", 0, -option("vpad"))
		CharacterTabardSlot:ClearAllPoints()
		CharacterTabardSlot:SetPoint("TOPLEFT", CharacterShirtSlot, "BOTTOMLEFT", 0, -option("vpad"))
		CharacterWristSlot:ClearAllPoints()
		CharacterWristSlot:SetPoint("TOPLEFT", CharacterTabardSlot, "BOTTOMLEFT", 0, -option("vpad"))
		-- All slots on the right (under hands) are tied back to this slot
		CharacterHandsSlot:ClearAllPoints()
		CharacterHandsSlot:SetPoint("TOPLEFT", CharacterFrameBg, "TOPLEFT", 272 + option("hpad"), -69)
		CharacterWaistSlot:ClearAllPoints()
		CharacterWaistSlot:SetPoint("TOPLEFT", CharacterHandsSlot, "BOTTOMLEFT", 0, -option("vpad"))
		CharacterLegsSlot:ClearAllPoints()
		CharacterLegsSlot:SetPoint("TOPLEFT", CharacterWaistSlot, "BOTTOMLEFT", 0, -option("vpad"))
		CharacterFeetSlot:ClearAllPoints()
		CharacterFeetSlot:SetPoint("TOPLEFT", CharacterLegsSlot, "BOTTOMLEFT", 0, -option("vpad"))
		CharacterFinger0Slot:ClearAllPoints()
		CharacterFinger0Slot:SetPoint("TOPLEFT", CharacterFeetSlot, "BOTTOMLEFT", 0, -option("vpad"))
		CharacterFinger1Slot:ClearAllPoints()
		CharacterFinger1Slot:SetPoint("TOPLEFT", CharacterFinger0Slot, "BOTTOMLEFT", 0, -option("vpad"))
		CharacterTrinket0Slot:ClearAllPoints()
		CharacterTrinket0Slot:SetPoint("TOPLEFT", CharacterFinger1Slot, "BOTTOMLEFT", 0, -option("vpad"))
		CharacterTrinket1Slot:ClearAllPoints()
		CharacterTrinket1Slot:SetPoint("TOPLEFT", CharacterTrinket0Slot, "BOTTOMLEFT", 0, -option("vpad"))
		CharacterMainHandSlot:ClearAllPoints()
		CharacterMainHandSlot:SetPoint("BOTTOMLEFT", CharacterFrameBg, "BOTTOMLEFT", 146 + 89*option("hpad")/262, 60)
		CharacterSecondaryHandSlot:ClearAllPoints()
		CharacterSecondaryHandSlot:SetPoint("TOPLEFT", CharacterMainHandSlot, "TOPRIGHT", 60*option("hpad")/262, 0)	
	end
	--------------------------------
	-- Only process character sheet scale
	--------------------------------
    if CCS.lastChangedOption == nil or CCS.lastChangedOption == "sheetscale" then
		if scaling ~= 1 or (scaling == 1 and CharacterFrame:GetScale() ~= 1) then -- If scaling is 1, then we can let other addons adjust the sheet scale.
			CharacterFrame:SetScale(scaling); 
		end
		if ccs_sf then ccs_sf:SetScale(.69); end
	end
    
    if option("hideshowchbtn") == true then modelbtn:Hide() else modelbtn:Show() end

    local tab_scale = option("tab_scale") or 1
    CharacterFrameTab1:SetPoint("TOPLEFT", CharacterFrame, "BOTTOMLEFT", 35/tab_scale, 2/tab_scale)

    if CCS.lastChangedOption == nil or CCS.lastChangedOption == "char_item_framesize" then
        local size = option("char_item_framesize") or 37
        CharacterBackSlot:SetSize(size,size)
        CharacterChestSlot:SetSize(size,size)
        CharacterFeetSlot:SetSize(size,size)
        CharacterFinger0Slot:SetSize(size,size)
        CharacterFinger1Slot:SetSize(size,size)
        CharacterHandsSlot:SetSize(size,size)
        CharacterHeadSlot:SetSize(size,size)
        CharacterLegsSlot:SetSize(size,size)
        CharacterMainHandSlot:SetSize(size,size)
        CharacterNeckSlot:SetSize(size,size)
        CharacterSecondaryHandSlot:SetSize(size,size)
        CharacterShirtSlot:SetSize(size,size)
        CharacterShoulderSlot:SetSize(size,size)
        CharacterTabardSlot:SetSize(size,size)
        CharacterTrinket0Slot:SetSize(size,size)
        CharacterTrinket1Slot:SetSize(size,size)
        CharacterWaistSlot:SetSize(size,size)
        CharacterWristSlot:SetSize(size,size)
    end
	--------------------------------
	-- Only process hide icon borders
	--------------------------------
    if CCS.lastChangedOption == nil or CCS.lastChangedOption == "hideiconborders" then
        if (option("hideiconborders")) then
            CharacterBackSlot.IconBorder:SetTexCoord(.8,.8,.8,.8,.8,.8,.8,.8)
            CharacterChestSlot.IconBorder:SetTexCoord(.8,.8,.8,.8,.8,.8,.8,.8)
            CharacterFeetSlot.IconBorder:SetTexCoord(.8,.8,.8,.8,.8,.8,.8,.8)
            CharacterFinger0Slot.IconBorder:SetTexCoord(.8,.8,.8,.8,.8,.8,.8,.8)
            CharacterFinger1Slot.IconBorder:SetTexCoord(.8,.8,.8,.8,.8,.8,.8,.8)
            CharacterHandsSlot.IconBorder:SetTexCoord(.8,.8,.8,.8,.8,.8,.8,.8)
            CharacterHeadSlot.IconBorder:SetTexCoord(.8,.8,.8,.8,.8,.8,.8,.8)
            CharacterLegsSlot.IconBorder:SetTexCoord(.8,.8,.8,.8,.8,.8,.8,.8)
            CharacterMainHandSlot.IconBorder:SetTexCoord(.8,.8,.8,.8,.8,.8,.8,.8)
            CharacterNeckSlot.IconBorder:SetTexCoord(.8,.8,.8,.8,.8,.8,.8,.8)
            CharacterSecondaryHandSlot.IconBorder:SetTexCoord(.8,.8,.8,.8,.8,.8,.8,.8)
            CharacterShirtSlot.IconBorder:SetTexCoord(.8,.8,.8,.8,.8,.8,.8,.8)
            CharacterShoulderSlot.IconBorder:SetTexCoord(.8,.8,.8,.8,.8,.8,.8,.8)
            CharacterTabardSlot.IconBorder:SetTexCoord(.8,.8,.8,.8,.8,.8,.8,.8)
            CharacterTrinket0Slot.IconBorder:SetTexCoord(.8,.8,.8,.8,.8,.8,.8,.8)
            CharacterTrinket1Slot.IconBorder:SetTexCoord(.8,.8,.8,.8,.8,.8,.8,.8)
            CharacterWaistSlot.IconBorder:SetTexCoord(.8,.8,.8,.8,.8,.8,.8,.8)
            CharacterWristSlot.IconBorder:SetTexCoord(.8,.8,.8,.8,.8,.8,.8,.8)
            
            CharacterBackSlotIconTexture:SetTexCoord(.07,.07,.07,.93,.93,.07,.93,.93)
            CharacterChestSlotIconTexture:SetTexCoord(.07,.07,.07,.93,.93,.07,.93,.93)
            CharacterFeetSlotIconTexture:SetTexCoord(.07,.07,.07,.93,.93,.07,.93,.93)
            CharacterFinger0SlotIconTexture:SetTexCoord(.07,.07,.07,.93,.93,.07,.93,.93)
            CharacterFinger1SlotIconTexture:SetTexCoord(.07,.07,.07,.93,.93,.07,.93,.93)
            CharacterHandsSlotIconTexture:SetTexCoord(.07,.07,.07,.93,.93,.07,.93,.93)
            CharacterHeadSlotIconTexture:SetTexCoord(.07,.07,.07,.93,.93,.07,.93,.93)
            CharacterLegsSlotIconTexture:SetTexCoord(.07,.07,.07,.93,.93,.07,.93,.93)
            CharacterMainHandSlotIconTexture:SetTexCoord(.07,.07,.07,.93,.93,.07,.93,.93)
            CharacterNeckSlotIconTexture:SetTexCoord(.07,.07,.07,.93,.93,.07,.93,.93)
            CharacterSecondaryHandSlotIconTexture:SetTexCoord(.07,.07,.07,.93,.93,.07,.93,.93)
            CharacterShirtSlotIconTexture:SetTexCoord(.07,.07,.07,.93,.93,.07,.93,.93)
            CharacterShoulderSlotIconTexture:SetTexCoord(.07,.07,.07,.93,.93,.07,.93,.93)
            CharacterTabardSlotIconTexture:SetTexCoord(.07,.07,.07,.93,.93,.07,.93,.93)
            CharacterTrinket0SlotIconTexture:SetTexCoord(.07,.07,.07,.93,.93,.07,.93,.93)
            CharacterTrinket1SlotIconTexture:SetTexCoord(.07,.07,.07,.93,.93,.07,.93,.93)
            CharacterWaistSlotIconTexture:SetTexCoord(.07,.07,.07,.93,.93,.07,.93,.93)
            CharacterWristSlotIconTexture:SetTexCoord(.07,.07,.07,.93,.93,.07,.93,.93)
            
            CharacterBackSlotNormalTexture:Hide()
            CharacterChestSlotNormalTexture:Hide()
            CharacterFeetSlotNormalTexture:Hide()
            CharacterFinger0SlotNormalTexture:Hide()
            CharacterFinger1SlotNormalTexture:Hide()
            CharacterHandsSlotNormalTexture:Hide()
            CharacterHeadSlotNormalTexture:Hide()
            CharacterLegsSlotNormalTexture:Hide()
            CharacterMainHandSlotNormalTexture:Hide()
            CharacterNeckSlotNormalTexture:Hide()
            CharacterSecondaryHandSlotNormalTexture:Hide()
            CharacterShirtSlotNormalTexture:Hide()
            CharacterShoulderSlotNormalTexture:Hide()
            CharacterTabardSlotNormalTexture:Hide()
            CharacterTrinket0SlotNormalTexture:Hide()
            CharacterTrinket1SlotNormalTexture:Hide()
            CharacterWaistSlotNormalTexture:Hide()
            CharacterWristSlotNormalTexture:Hide()
            
        else
            CharacterBackSlot.IconBorder:SetTexCoord(1,1,1,1,1,1,1,1)
            CharacterChestSlot.IconBorder:SetTexCoord(1,1,1,1,1,1,1,1)
            CharacterFeetSlot.IconBorder:SetTexCoord(1,1,1,1,1,1,1,1)
            CharacterFinger0Slot.IconBorder:SetTexCoord(1,1,1,1,1,1,1,1)
            CharacterFinger1Slot.IconBorder:SetTexCoord(1,1,1,1,1,1,1,1)
            CharacterHandsSlot.IconBorder:SetTexCoord(1,1,1,1,1,1,1,1)
            CharacterHeadSlot.IconBorder:SetTexCoord(1,1,1,1,1,1,1,1)
            CharacterLegsSlot.IconBorder:SetTexCoord(1,1,1,1,1,1,1,1)
            CharacterMainHandSlot.IconBorder:SetTexCoord(1,1,1,1,1,1,1,1)
            CharacterNeckSlot.IconBorder:SetTexCoord(1,1,1,1,1,1,1,1)
            CharacterSecondaryHandSlot.IconBorder:SetTexCoord(1,1,1,1,1,1,1,1)
            CharacterShirtSlot.IconBorder:SetTexCoord(1,1,1,1,1,1,1,1)
            CharacterShoulderSlot.IconBorder:SetTexCoord(1,1,1,1,1,1,1,1)
            CharacterTabardSlot.IconBorder:SetTexCoord(1,1,1,1,1,1,1,1)
            CharacterTrinket0Slot.IconBorder:SetTexCoord(1,1,1,1,1,1,1,1)
            CharacterTrinket1Slot.IconBorder:SetTexCoord(1,1,1,1,1,1,1,1)
            CharacterWaistSlot.IconBorder:SetTexCoord(1,1,1,1,1,1,1,1)
            CharacterWristSlot.IconBorder:SetTexCoord(1,1,1,1,1,1,1,1)
            
            CharacterBackSlotIconTexture:SetTexCoord(0,0,0,1,1,0,1,1)
            CharacterChestSlotIconTexture:SetTexCoord(0,0,0,1,1,0,1,1)
            CharacterFeetSlotIconTexture:SetTexCoord(0,0,0,1,1,0,1,1)
            CharacterFinger0SlotIconTexture:SetTexCoord(0,0,0,1,1,0,1,1)
            CharacterFinger1SlotIconTexture:SetTexCoord(0,0,0,1,1,0,1,1)
            CharacterHandsSlotIconTexture:SetTexCoord(0,0,0,1,1,0,1,1)
            CharacterHeadSlotIconTexture:SetTexCoord(0,0,0,1,1,0,1,1)
            CharacterLegsSlotIconTexture:SetTexCoord(0,0,0,1,1,0,1,1)
            CharacterMainHandSlotIconTexture:SetTexCoord(0,0,0,1,1,0,1,1)
            CharacterNeckSlotIconTexture:SetTexCoord(0,0,0,1,1,0,1,1)
            CharacterSecondaryHandSlotIconTexture:SetTexCoord(0,0,0,1,1,0,1,1)
            CharacterShirtSlotIconTexture:SetTexCoord(0,0,0,1,1,0,1,1)
            CharacterShoulderSlotIconTexture:SetTexCoord(0,0,0,1,1,0,1,1)
            CharacterTabardSlotIconTexture:SetTexCoord(0,0,0,1,1,0,1,1)
            CharacterTrinket0SlotIconTexture:SetTexCoord(0,0,0,1,1,0,1,1)
            CharacterTrinket1SlotIconTexture:SetTexCoord(0,0,0,1,1,0,1,1)
            CharacterWaistSlotIconTexture:SetTexCoord(0,0,0,1,1,0,1,1)
            CharacterWristSlotIconTexture:SetTexCoord(0,0,0,1,1,0,1,1)
            
            CharacterBackSlotNormalTexture:Show()
            CharacterChestSlotNormalTexture:Show()
            CharacterFeetSlotNormalTexture:Show()
            CharacterFinger0SlotNormalTexture:Show()
            CharacterFinger1SlotNormalTexture:Show()
            CharacterHandsSlotNormalTexture:Show()
            CharacterHeadSlotNormalTexture:Show()
            CharacterLegsSlotNormalTexture:Show()
            CharacterMainHandSlotNormalTexture:Show()
            CharacterNeckSlotNormalTexture:Show()
            CharacterSecondaryHandSlotNormalTexture:Show()
            CharacterShirtSlotNormalTexture:Show()
            CharacterShoulderSlotNormalTexture:Show()
            CharacterTabardSlotNormalTexture:Show()
            CharacterTrinket0SlotNormalTexture:Show()
            CharacterTrinket1SlotNormalTexture:Show()
            CharacterWaistSlotNormalTexture:Show()
            CharacterWristSlotNormalTexture:Show()
        end
        CharacterBackSlotNormalTexture:SetPoint("CENTER",0,0)
        CharacterChestSlotNormalTexture:SetPoint("CENTER",0,0)
        CharacterFeetSlotNormalTexture:SetPoint("CENTER",0,0)
        CharacterFinger0SlotNormalTexture:SetPoint("CENTER",0,0)
        CharacterFinger1SlotNormalTexture:SetPoint("CENTER",0,0)
        CharacterHandsSlotNormalTexture:SetPoint("CENTER",0,0)
        CharacterHeadSlotNormalTexture:SetPoint("CENTER",0,0)
        CharacterLegsSlotNormalTexture:SetPoint("CENTER",0,0)
        CharacterMainHandSlotNormalTexture:SetPoint("CENTER",0,0)
        CharacterNeckSlotNormalTexture:SetPoint("CENTER",0,0)
        CharacterSecondaryHandSlotNormalTexture:SetPoint("CENTER",0,0)
        CharacterShirtSlotNormalTexture:SetPoint("CENTER",0,0)
        CharacterShoulderSlotNormalTexture:SetPoint("CENTER",0,0)
        CharacterTabardSlotNormalTexture:SetPoint("CENTER",0,0)
        CharacterTrinket0SlotNormalTexture:SetPoint("CENTER",0,0)
        CharacterTrinket1SlotNormalTexture:SetPoint("CENTER",0,0)
        CharacterWaistSlotNormalTexture:SetPoint("CENTER",0,0)
        CharacterWristSlotNormalTexture:SetPoint("CENTER",0,0)
        if CharacterRangedSlotNormalTexture then CharacterRangedSlotNormalTexture:SetPoint("CENTER",0,0) end            

        if CharacterBackSlotPopoutButton ~= nil then CharacterBackSlotPopoutButton:SetFrameLevel(500) end
        if CharacterChestSlotPopoutButton ~= nil then CharacterChestSlotPopoutButton:SetFrameLevel(500) end
        if CharacterFeetSlotPopoutButton ~= nil then CharacterFeetSlotPopoutButton:SetFrameLevel(500) end
        if CharacterFinger0SlotPopoutButton ~= nil then CharacterFinger0SlotPopoutButton:SetFrameLevel(500) end
        if CharacterFinger1SlotPopoutButton ~= nil then CharacterFinger1SlotPopoutButton:SetFrameLevel(500) end
        if CharacterHandsSlotPopoutButton ~= nil then CharacterHandsSlotPopoutButton:SetFrameLevel(500) end
        if CharacterHeadSlotPopoutButton ~= nil then CharacterHeadSlotPopoutButton:SetFrameLevel(500) end
        if CharacterLegsSlotPopoutButton ~= nil then CharacterLegsSlotPopoutButton:SetFrameLevel(500) end
        if CharacterMainHandSlotPopoutButton ~= nil then CharacterMainHandSlotPopoutButton:SetFrameLevel(500) end
        if CharacterNeckSlotPopoutButton ~= nil then CharacterNeckSlotPopoutButton:SetFrameLevel(500) end
        if CharacterSecondaryHandSlotPopoutButton ~= nil then CharacterSecondaryHandSlotPopoutButton:SetFrameLevel(500) end
        if CharacterShirtSlotPopoutButton ~= nil then CharacterShirtSlotPopoutButton:SetFrameLevel(500) end
        if CharacterShoulderSlotPopoutButton ~= nil then CharacterShoulderSlotPopoutButton:SetFrameLevel(500) end
        if CharacterTabardSlotPopoutButton ~= nil then CharacterTabardSlotPopoutButton:SetFrameLevel(500) end
        if CharacterTrinket0SlotPopoutButton ~= nil then CharacterTrinket0SlotPopoutButton:SetFrameLevel(500) end
        if CharacterTrinket1SlotPopoutButton ~= nil then CharacterTrinket1SlotPopoutButton:SetFrameLevel(500) end
        if CharacterWaistSlotPopoutButton ~= nil then CharacterWaistSlotPopoutButton:SetFrameLevel(500) end
        if CharacterWristSlotPopoutButton ~= nil then CharacterWristSlotPopoutButton:SetFrameLevel(500) end
        if CharacterRangedSlotPopoutButton ~= nil then CharacterRangedSlotPopoutButton:SetFrameLevel(500) end
        if CharacterAmmoSlotPopoutButton ~= nil then CharacterAmmoSlotPopoutButton:SetFrameLevel(500) end

    end
end

-- Module Initialization
function module:Initialize(onlyStyle)
    -- Set up the character sheet for the current player

    if CCS.AreSecretsDisabled() then 
        CCS.initall = true
        return 
    end

    ----------------------------------
    -- This is for options menu changes. Only process Layout & Styles updates
    ----------------------------------

    if onlyStyle and self.BlizzardCleanup then
        self:ApplyDynamicLayout()
        self:UpdateStyle()
        CCS.SkinItems()
        return
    end

    ----------------------------------
    -- Bliz cleanup, Layout setup, & Styles
    ----------------------------------
    if not self.BlizzardCleanup then
        self:SetupBlizzardFrameOverrides()
        CCS.HookSetup()
        self.BlizzardCleanup = true
    end

    if not self.LayoutSetup then
        self:ApplyDynamicLayout()
        self.LayoutSetup = true
    end

    if not self.StyleSetup then
        self:UpdateStyle()
        CCS.SkinItems()
        self.StyleSetup = true
    end

    LootSpecInit()
    SpecChangeInit()
end

-- Show the Paragon Toast if a Paragon Reward Quest is accepted.
local function ShowToast(name, text)
    local toast = _G["CCS_TOAST"]

    PlaySound(44295, "master", true)

    -- Reset frame state
    toast:Hide()
    toast:SetAlpha(0)
    toast.title:SetAlpha(0)
    toast.description:SetAlpha(0)

    toast:EnableMouse(false)
    toast.title:SetText(name)
    toast.description:SetText(text)

    -- Animate toast and text
    C_Timer.After(1, function() UIFrameFadeIn(toast, .5, 0, 1) end)
    C_Timer.After(2, function() UIFrameFadeIn(toast.title, .5, 0, 1) end)
    C_Timer.After(2, function() UIFrameFadeIn(toast.description, .5, 0, 1) end)
    C_Timer.After(5, function() UIFrameFadeOut(toast, 1, 1, 0) end)
end

function CCS.RefreshTitleRows()
    C_Timer.After(0, function()
        local pane = PaperDollFrame and PaperDollFrame.TitleManagerPane
        if not pane or not pane.ScrollBox then return end

        pane.ScrollBox:ForEachFrame(function(button, elementData)
            CCS_TitleButtonInitializer(button, elementData)
        end)
    end)
end

-- Define the event handler function for this module
function CCS.CharacterSheetEventHandler(event, ...)
    local arg1 = ...

    if CCS.CurrentVersion ~= CCS.RETAIL then return end

    if CCS.initall == true then return end
   
    if event == "PLAYER_ENTERING_WORLD" then
            for slot = 1, 19 do
                local link = GetInventoryItemLink("player", slot)
                if link then
                    C_Item.GetItemInfo(link) -- queues item for caching
                    local itemID = GetInventoryItemID("player", slot)
                    if itemID then
                        C_Item.RequestLoadItemDataByID(itemID) -- nudges client to fetch item data
                    end
                end
            end
            if not CCS.characterUpdatePending then
                CCS.characterUpdatePending = true
                C_Timer.After(0.2, function()
                    CCS.characterUpdatePending = false
                    TryLoopItems()
                end)
            end
        return true
    end    
    if CharacterFrame and not CharacterFrame:IsVisible() 
        and event ~= "PLAYER_LOOT_SPEC_UPDATED" and event ~= "PLAYER_SPECIALIZATION_CHANGED" and event ~= "QUEST_ACCEPTED" and event ~= "CCS_EVENT_CSHOW"
    then return end
    if event == "UNIT_NAME_UPDATE" and arg1 == "player" then
        CCS.RefreshTitleRows()
        return
    end
    PaperDollFrame_SetLevel()
    
    if event == "PLAYER_EQUIPMENT_CHANGED" then
        if arg1 == nil then return false end
        if not CCS.characterUpdatePending then
            CCS.characterUpdatePending = true
            C_Timer.After(0.2, function()
                CCS.characterUpdatePending = false
                TryLoopItems()
            end)
        end
        return true
    elseif event == "CCS_EVENT_OPTIONS" then
        TryLoopItems()
        CCS.ChangeModelBg(false)
        ReputationFrame_Update()
        CurrencyFrame_Update()
        if option("skinchartabs") then
            CCS.SkinCharacterButtons()
        elseif CharacterFrameTab1 and CharacterFrameTab1.CCS_BG and CharacterFrameTab1.CCS_BG:IsShown() then
            CCS.CharacterButtonsRevert()
        end
        LootSpecInit()
        SpecChangeInit()
        CCS.SkinItems()
        --print(date("%H:%M:%S") .. format(".%03d", (GetTime() * 1000) % 1000), "message")
        if CCS_TitleSearchBox then
            CCS_TitleSearchBox:SetShown(option("showtitlesearch"))
        end
        CharacterFrameTitleText:SetShown(option("showcharname"))
        CharacterLevelText:SetShown(option("showclasslevel"))
        return true
    elseif event == "CCS_EVENT_CSHOW" then

        if not CCS.characterUpdatePending then
            CCS.characterUpdatePending = true
            C_Timer.After(0, function()
                CCS.characterUpdatePending = false
                TryLoopItems()
                ccs_cshow()
                ReputationFrame_Update()                
            end)
        end
        return true

    elseif event == "PLAYER_LOOT_SPEC_UPDATED" or event == "PLAYER_SPECIALIZATION_CHANGED" then
        LootSpecInit()
        SpecChangeInit()
        CCS.ChangeModelBg(false)
    elseif event == "QUEST_ACCEPTED" and arg1 and CCS.Paragon_Factions[arg1] and C_Reputation.GetFactionDataByID(CCS.Paragon_Factions[arg1].factionID) then
        local name = C_Reputation.GetFactionDataByID(CCS.Paragon_Factions[arg1].factionID).name
        local text = GetQuestLogCompletionText(C_QuestLog.GetLogIndexForQuestID(arg1))
        ShowToast(name, text)
    else 
        if not CCS.characterUpdatePending then
            CCS.characterUpdatePending = true
            C_Timer.After(0.2, function()
                CCS.characterUpdatePending = false
                TryLoopItems()
                --loopitems()
            end)
        end
        return true
    end
end
