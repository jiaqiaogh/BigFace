-- Bag equipment score indicators; no changes to bag or tooltip hooks.
local marks,cache,painted={},{},{}
local schedule
local tip=CreateFrame("GameTooltip","EquipCompareBagUpgradeScan",UIParent,"GameTooltipTemplate")
local function itemScore(link)
    return ShaguScore:ItemScore(link)
end
function EquipCompare_InvalidateBagScores() cache={} if schedule then schedule() end end
function EquipCompare_IsRestrictedText(text,link,tooltip)
    text=string.gsub(text,"|c%x%x%x%x%x%x%x%x","")
    text=string.gsub(text,"|r","")
    text=string.gsub(text,"^%s+","")
    text=string.gsub(text,"%s+$","")
    if string.find(text,"职业",1,true) or string.find(text,"种族",1,true) or string.find(text,"需要等级",1,true) or string.find(text,"需要 等级",1,true) then return true end
    if text=="布甲" or text=="皮甲" or text=="锁甲" or text=="板甲" or text=="盾牌" or text=="Cloth" or text=="Leather" or text=="Mail" or text=="Plate" or text=="Shields" then return true end
    if tooltip then
        local slots={"INVTYPE_WEAPON","INVTYPE_2HWEAPON","INVTYPE_WEAPONMAINHAND","INVTYPE_WEAPONOFFHAND","INVTYPE_RANGED","INVTYPE_RANGEDRIGHT","INVTYPE_THROWN"}
        for i=2,tooltip:NumLines() do
            local left=getglobal(tooltip:GetName().."TextLeft"..i)
            local right=getglobal(tooltip:GetName().."TextRight"..i)
            if left and right and right:IsShown() and right:GetText()==text then
                local label=left:GetText()
                for _,slot in ipairs(slots) do
                    if label and label==getglobal(slot) then return true end
                end
            end
        end
    end
    if not link and tooltip and ShaguScore.GetItemLinkByName then
        local title=getglobal(tooltip:GetName().."TextLeft1")
        if title and title:GetText() then link=ShaguScore:GetItemLinkByName(title:GetText()) end
    end
    if not link then return false end
    local _,_,item=string.find(link,"(item:%d+:%d+:%d+:%d+)")
    local _,_,id=string.find(link,"item:(%d+)")
    if not item and not id then return false end
    local _,_,_,_,kind,subType=GetItemInfo(item or tonumber(id))
    return (kind=="武器" or kind=="Weapon" or kind=="武器類" or (ITEM_CLASS_WEAPON and kind==ITEM_CLASS_WEAPON) or kind=="护甲" or kind=="Armor" or kind=="護甲" or (ITEM_CLASS_ARMOR and kind==ITEM_CLASS_ARMOR)) and subType and text==subType
end
local classTokens={["战士"]="WARRIOR",["圣骑士"]="PALADIN",["猎人"]="HUNTER",["潜行者"]="ROGUE",["盗贼"]="ROGUE",["牧师"]="PRIEST",["萨满祭司"]="SHAMAN",["萨满"]="SHAMAN",["法师"]="MAGE",["术士"]="WARLOCK",["德鲁伊"]="DRUID",["Warrior"]="WARRIOR",["Paladin"]="PALADIN",["Hunter"]="HUNTER",["Rogue"]="ROGUE",["Priest"]="PRIEST",["Shaman"]="SHAMAN",["Mage"]="MAGE",["Warlock"]="WARLOCK",["Druid"]="DRUID"}
local function restrictedClass(text)
    text=string.gsub(text,"|c%x%x%x%x%x%x%x%x","")
    text=string.gsub(text,"|r","")
    local _,_,name=string.find(text,"^%s*职业：%s*(.-)%s*$")
    if not name then _,_,name=string.find(text,"^%s*职业:%s*(.-)%s*$") end
    if not name then _,_,name=string.find(text,"^%s*Classes:%s*(.-)%s*$") end
    return name and classTokens[name]
end
local function usable(bag,slot,link,method,a,c)
    tip:SetOwner(UIParent,"ANCHOR_NONE")
    tip:ClearLines()
    if bag~=nil then tip:SetBagItem(bag,slot)
    elseif method and tip[method] then
        if c~=nil then tip[method](tip,a,c) elseif a~=nil then tip[method](tip,a) else tip[method](tip) end
    else
        local _,_,item=string.find(link,"(item:%d+:%d+:%d+:%d+)")
        if not item then tip:Hide() return false end
        tip:SetHyperlink(item)
    end
    local ok=true
    local classToken
    for i=2,tip:NumLines() do
        for _,side in ipairs({"Left","Right"}) do
            local line=getglobal("EquipCompareBagUpgradeScanText"..side..i)
            if line and line:GetText() and line:IsShown() then
                local r,g,b=line:GetTextColor()
                local text=line:GetText()
                classToken=restrictedClass(text) or classToken
                if r>=0.8 and g<=0.4 and b<=0.4 and EquipCompare_IsRestrictedText(text,link,tip) then ok=false end
            end
        end
    end
    tip:Hide()
    return ok,classToken
end
local function equipped(id)
    return itemScore(GetInventoryItemLink("player",id))
end
local function compare(bag,slot,link,method,a,c,inspectSlot)
    local _,_,item=string.find(link,"(item:%d+:%d+:%d+:%d+)")
    local _,_,itemID=string.find(link,"item:(%d+)")
    local _,_,_,_,_,_,_,slotType=GetItemInfo(item or tonumber(itemID))
    if not slotType or slotType=="" or slotType=="INVTYPE_TABARD" then return end
    local ok,classToken=usable(bag,slot,link,method,a,c)
    if not ok then return classToken and ("blocked:"..classToken) or "blocked" end
    local score,kind=itemScore(link)
    if not score or not kind or kind=="INVTYPE_TABARD" then return end
    local label=getglobal(kind)
    local id=inspectSlot or (label and EquipCompare_ItemTypes[label])
    if not id or id==0 then return end
    if inspectSlot then
        local current=equipped(id)
        if current==nil then return end
        if score>current then return 1,id elseif score<current then return -1,id else return 0 end
    end
    local current,oldKind=equipped(id)
    if current==nil then return end
    local target=id
    if kind=="INVTYPE_FINGER" or kind=="INVTYPE_TRINKET" then
        local second=equipped(id+1)
        if second==nil then return end
        if second<current then
            current=second
            target=id+1
        end
    elseif kind=="INVTYPE_2HWEAPON" then
        local second=equipped(17)
        if second==nil then return end
        current=current+second
    elseif id==17 then
        local _,mainKind=equipped(16)
        if mainKind=="INVTYPE_2HWEAPON" then return end
    end
    if score>current then return 1,target elseif score<current then return -1 else return 0 end
end
local function comparison(key,bag,slot,link,method,a,c)
    if not link then
        cache[key]=nil
        return
    end
    if bag==nil then key=(method or "link")..":"..link end
    local record=cache[key]
    if not record or record.link~=link then
        local delta=compare(bag,slot,link,method,a,c)
        record={link=link,delta=delta}
        if delta~=nil then cache[key]=record end
    end
    return record.delta
end

-- Class badges use native class atlas or solid-color UI textures.
local badges={}
local classCoords={
    WARRIOR={0,0.25,0,0.25}, MAGE={0.25,0.5,0,0.25},
    ROGUE={0.5,0.75,0,0.25}, DRUID={0.75,1,0,0.25},
    HUNTER={0,0.25,0.25,0.5}, SHAMAN={0.25,0.5,0.25,0.5},
    PRIEST={0.5,0.75,0.25,0.5}, WARLOCK={0.75,1,0.25,0.5},
    PALADIN={0,0.25,0.5,0.75}
}
local function hideBadge(button)
    local badge=badges[button]
    if badge then badge:Hide() end
end
function EquipCompare_RefreshClassMarks()
    painted={}
    for button in pairs(badges) do hideBadge(button) end
    if schedule then schedule() end
end
local function showCircle(button,color)
    local badge=badges[button]
    if not badge then
        badge=CreateFrame("Frame",nil,button)
        badge:SetWidth(20); badge:SetHeight(20)
        badge:SetPoint("BOTTOMRIGHT",button,"BOTTOMRIGHT",-1,1)
        badge:SetFrameLevel(button:GetFrameLevel()+2)
        badge.rows={}
        local function disk(radius,layer)
            for i=1,radius do
                local y=2*i-radius-1
                local width=2*math.sqrt(radius*radius-y*y)
                local row=badge:CreateTexture(nil,layer)
                row:SetWidth(width); row:SetHeight(2)
                row:SetPoint("CENTER",badge,"CENTER",0,y)
                row:SetTexture(0,0,0)
                if layer=="ARTWORK" then table.insert(badge.rows,row) end
            end
        end
        disk(10,"BACKGROUND")
        disk(8,"ARTWORK")
        local x=badge:CreateFontString(nil,"OVERLAY","GameFontNormal")
        local font=x:GetFont()
        if font then x:SetFont(font,14,"OUTLINE") end
        x:SetPoint("CENTER",badge,"CENTER",0,0)
        x:SetTextColor(1,1,1); x:SetText("X")
        badges[button]=badge
    end
    for _,row in ipairs(badge.rows) do row:SetTexture(color.r,color.g,color.b) end
    badge:Show()
end
local function paintDelta(button,delta)
    if not button then return end
    local mark=marks[button]
    local previous=painted[button]
    if previous and previous.delta==delta then return end
    painted[button]={delta=delta}
    hideBadge(button)
    if delta==nil then if mark then mark:Hide() end return end
    if not mark then
        mark=button:CreateTexture(nil,"OVERLAY")
        mark:SetPoint("BOTTOMRIGHT",button,"BOTTOMRIGHT",-1,1)
        marks[button]=mark
    end
    mark:SetWidth(16)
    if mark.SetDesaturated then mark:SetDesaturated(false) end
    if type(delta)=="string" and string.find(delta,"^blocked") then
        mark:SetTexture("Interface\\Glues\\LoadingScreens\\DynamicElements")
        mark:SetTexCoord(0,0.5,0,0.5)
        mark:SetHeight(16)
        local token=string.sub(delta,9)
        local color=RAID_CLASS_COLORS and RAID_CLASS_COLORS[token]
        mark:SetVertexColor(1,1,1)
        if color then
            local coords=classCoords[token]
            if EquipCompareSettings and EquipCompareSettings.classIcon and coords then
                mark:SetTexture("Interface\\Glues\\CharacterCreate\\UI-CharacterCreate-Classes")
                mark:SetTexCoord(coords[1],coords[2],coords[3],coords[4])
                mark:SetWidth(20); mark:SetHeight(20)
            else
                mark:Hide()
                showCircle(button,color)
                return
            end
        end
    elseif delta==0 then
        mark:SetTexture("Interface\\PvPRankBadges\\PvPRank04")
        mark:SetTexCoord(0.15,0.85,0.72,0.86)
        mark:SetHeight(4)
        mark:SetVertexColor(1,0.82,0)
    else
        mark:SetTexture("Interface\\PvPRankBadges\\PvPRank03")
        mark:SetHeight(16)
        if delta>0 then mark:SetTexCoord(0,1,1,0) mark:SetVertexColor(0,1,0)
        else mark:SetTexCoord(0,1,0,1) mark:SetVertexColor(1,0,0) end
    end
    mark:Show()
end
local function paint(button,bag,slot,link,method,a,c)
    if not button then return end
    if bag~=nil then link=GetContainerItemLink(bag,slot) end
    local key=bag~=nil and (bag..":"..slot) or button
    paintDelta(button,comparison(key,bag,slot,link,method,a,c))
end
local inspectUnit,inspectName
local originalInspectUnit=InspectUnit
if originalInspectUnit then
    InspectUnit=function(unit)
        inspectUnit=unit
        inspectName=UnitName(unit)
        local result=originalInspectUnit(unit)
        if schedule then schedule() end
        return result
    end
end
local inspectSlots={"Head","Neck","Shoulder","Shirt","Chest","Waist","Legs","Feet","Wrist","Hands","Finger0","Finger1","Trinket0","Trinket1","Back","MainHand","SecondaryHand","Ranged","Tabard"}
local function refreshInspect()
    if not InspectFrame or not InspectFrame:IsVisible() then return end
    local unit=inspectUnit or "target"
    local _,ownClass=UnitClass("player")
    local _,otherClass=UnitClass(unit)
    local valid=UnitExists(unit) and (not inspectName or UnitName(unit)==inspectName) and ownClass and otherClass
    for _,name in ipairs(inspectSlots) do
        local button=getglobal("Inspect"..name.."Slot")
        if button then
            local delta
            local id=GetInventorySlotInfo(name.."Slot")
            local link=valid and id and GetInventoryItemLink(unit,id)
            if link and name~="Tabard" then
                delta=compare(nil,nil,link,nil,nil,nil,id)
            end
            paintDelta(button,delta)
        end
    end
end
local function visible(name)
    local frame=getglobal(name)
    return frame and frame:IsVisible()
end
local function linked(name,api,a,c,method)
    local button=getglobal(name)
    if not button or not button:IsVisible() then return end
    local link
    if api then
        if c~=nil then link=api(a,c) elseif a~=nil then link=api(a) else link=api() end
    end
    paint(button,nil,nil,link,method,a,c)
end
local function preload(api,count,method,kind)
    if not api then return end
    for i=1,count or 0 do
        local link
        if kind then link=api(kind,i) else link=api(i) end
        if link then if kind then comparison(nil,nil,nil,link,method,kind,i) else comparison(nil,nil,nil,link,method,i) end end
    end
end
local function refreshMerchant()
    if visible("MerchantFrame") then
        preload(GetMerchantItemLink,GetMerchantNumItems(),"SetMerchantItem")
        if GetNumBuybackItems then preload(GetBuybackItemLink,GetNumBuybackItems(),"SetBuybackItem") end
        local page=MerchantFrame.page or 1
        for i=1,MERCHANT_ITEMS_PER_PAGE or 10 do
            if MerchantFrame.selectedTab==2 then linked("MerchantItem"..i.."ItemButton",GetBuybackItemLink,i,nil,"SetBuybackItem")
            else linked("MerchantItem"..i.."ItemButton",GetMerchantItemLink,(page-1)*(MERCHANT_ITEMS_PER_PAGE or 10)+i,nil,"SetMerchantItem") end
        end
        linked("MerchantBuyBackItemItemButton",GetBuybackItemLink,1,nil,"SetBuybackItem")
    end
end
local function refreshOther()
    refreshInspect()
    if OneView and OneView.frame and OneView.frame:IsVisible() and OneView.frame.bags then
        for bag=-1,10 do
            local slots=OneView.frame.bags[bag]
            if slots then
                for slot=1,slots.size or 0 do
                    local button=slots[slot]
                    if button then local link=button.itemId and tostring(button.itemId); if link and not string.find(link,"item:",1,true) then if string.find(link,":",1,true) then link="item:"..link else link="item:"..link..":0:0:0" end end; paint(button,nil,nil,link) end
                end
            end
        end
    end
    if visible("BankFrame") then
        for slot=1,24 do paint(getglobal("BankFrameItem"..slot),-1,slot) end
    end
    if OneBank and OneBank.frame and OneBank.frame:IsVisible() and OneBank.frame.bags then
        for bag,slots in pairs(OneBank.frame.bags) do
            if type(bag)=="number" and type(slots)=="table" then
                for slot=1,slots.size or 0 do paint(slots[slot],bag,slot) end
            end
        end
    end
    if visible("SendMailFrame") then
        if MailAttachment1 then
            for i=1,21 do
                local button=getglobal("MailAttachment"..i)
                if button then
                    local item=button.item
                    if item then paint(button,item[1],item[2]) else paint(button) end
                end
            end
        else linked("SendMailPackageButton",GetSendMailItemLink,nil,nil,"SetSendMailItem") end
    end
    if visible("OpenMailFrame") then
        linked("OpenMailPackageButton",GetInboxItemLink,OpenMailFrame.openMailID or 1,nil,"SetInboxItem")
    end
    if visible("InboxFrame") then
        preload(GetInboxItemLink,GetInboxNumItems(),"SetInboxItem")
        for i=1,INBOXITEMS_TO_DISPLAY or 7 do
            local button=getglobal("MailItem"..i.."Button")
            if button then linked(button:GetName(),GetInboxItemLink,button.index or ((InboxFrame.pageNum or 1)-1)*(INBOXITEMS_TO_DISPLAY or 7)+i,nil,"SetInboxItem") end
        end
    end
    if visible("TradeFrame") then
        for i=1,7 do
            linked("TradePlayerItem"..i.."ItemButton",GetTradePlayerItemLink,i,nil,"SetTradePlayerItem")
            linked("TradeRecipientItem"..i.."ItemButton",GetTradeTargetItemLink,i,nil,"SetTradeTargetItem")
        end
    end
    if visible("AuctionFrame") then
        for _,kind in ipairs({"list","bidder","owner"}) do
            preload(GetAuctionItemLink,GetNumAuctionItems(kind),"SetAuctionItem",kind)
        end
        for _,v in ipairs({{"Browse","list",NUM_BROWSE_TO_DISPLAY or 8},{"Bid","bidder",NUM_BIDS_TO_DISPLAY or 8},{"Auctions","owner",NUM_AUCTIONS_TO_DISPLAY or 8}}) do
            local scroll=getglobal(v[1].."ScrollFrame")
            local offset=scroll and FauxScrollFrame_GetOffset(scroll) or 0
            for i=1,v[3] do linked(v[1].."Button"..i.."Item",GetAuctionItemLink,v[2],i+offset,"SetAuctionItem") end
        end
        linked("AuctionsItemButton",GetAuctionSellItemLink,nil,nil,"SetAuctionSellItem")
    end
    refreshMerchant()
    if visible("LootFrame") then
        preload(GetLootSlotLink,GetNumLootItems(),"SetLootItem")
        for i=1,LOOTFRAME_NUMBUTTONS or 4 do
            local button=getglobal("LootButton"..i)
            if button then linked(button:GetName(),GetLootSlotLink,button.slot or ((LootFrame.page or 1)-1)*(LOOTFRAME_NUMBUTTONS or 4)+i,nil,"SetLootItem") end
        end
    end
    if visible("QuestFrame") then
        if GetNumQuestRewards then preload(GetQuestItemLink,GetNumQuestRewards(),"SetQuestItem","reward") end
        if GetNumQuestChoices then preload(GetQuestItemLink,GetNumQuestChoices(),"SetQuestItem","choice") end
        for i=1,6 do
            local button=getglobal("QuestInfoItem"..i)
            if button and button.type then linked(button:GetName(),GetQuestItemLink,button.type,button:GetID(),"SetQuestItem") end
            linked("QuestRewardItem"..i,GetQuestItemLink,"reward",i,"SetQuestItem")
            linked("QuestDetailItem"..i,GetQuestItemLink,"choice",i,"SetQuestItem")
        end
    end
end
local upgradePanel=CreateFrame("Frame",nil,UIParent)
upgradePanel:SetPoint("CENTER",UIParent,"CENTER",0,-150)
upgradePanel:SetWidth(240)
upgradePanel:SetHeight(38)
upgradePanel:SetFrameStrata("MEDIUM")
upgradePanel:Hide()
local upgradeButtons={}
local maxUpgradeIcons=6
local portraitLine
upgradePanel:SetScript("OnUpdate",function()
    local top=PlayerFrame and PlayerFrame:IsVisible() and PlayerFrame:GetTop()
    local line=top and top*PlayerFrame:GetEffectiveScale()/UIParent:GetEffectiveScale()+8
    if portraitLine~=line then
        portraitLine=line
        upgradePanel:ClearAllPoints()
        if line then upgradePanel:SetPoint("BOTTOM",UIParent,"BOTTOM",0,line)
        else upgradePanel:SetPoint("CENTER",UIParent,"CENTER",0,-150) end
    end
    local phase=math.mod(GetTime(),1)
    local alpha=1-math.abs(2*phase-1)
    for _,button in ipairs(upgradeButtons) do
        if button:IsShown() then button.gold:SetAlpha(alpha) end
    end
end)

local function equipUpgrade(button)
    if not button.link or CursorHasItem() or SpellIsTargeting() or UnitIsDeadOrGhost("player")
        or IsAltKeyDown() or IsShiftKeyDown() or IsControlKeyDown() then return end
    local bag,slot,link=button.bag,button.slot,button.link
    local _,_,locked=GetContainerItemInfo(bag,slot)
    if locked or GetContainerItemLink(bag,slot)~=link then return end
    local delta,target=compare(bag,slot,link)
    if delta~=1 or not target then return end
    if target==11 or target==12 then
        if BigFace_ChooseUpgradeRingSlot then
            BigFace_ChooseUpgradeRingSlot(bag,slot,link)
            return
        end
        if GetInventoryItemLink("player",11) and GetInventoryItemLink("player",12) then
            UIErrorsFrame:AddMessage("请选择要替换的手指槽。提升栏的选槽弹窗需要加载大脸设置。",1,0.2,0.2)
            return
        end
    end
    PickupContainerItem(bag,slot)
    if not CursorHasItem() then return end
    PickupInventoryItem(target)
    if CursorHasItem() then PickupContainerItem(bag,slot) end
    if CursorHasItem() then ClearCursor() end
    EquipCompare_InvalidateBagScores()
end

local function createUpgradeButton()
    local button=CreateFrame("Button",nil,upgradePanel)
    button:SetWidth(36)
    button:SetHeight(36)
    button:RegisterForClicks("RightButtonUp")
    button.icon=button:CreateTexture(nil,"ARTWORK")
    button.icon:SetPoint("TOPLEFT",button,"TOPLEFT",2,-2)
    button.icon:SetPoint("BOTTOMRIGHT",button,"BOTTOMRIGHT",-2,2)
    button.icon:SetTexCoord(0.07,0.93,0.07,0.93)
    button:SetBackdrop({edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",edgeSize=10})
    button.gold=button:CreateTexture(nil,"OVERLAY")
    button.gold:SetTexture("Interface\\Buttons\\CheckButtonGlow")
    button.gold:SetPoint("CENTER",button,"CENTER",0,0)
    button.gold:SetWidth(58)
    button.gold:SetHeight(58)
    button.gold:SetBlendMode("ADD")
    local arrow=button:CreateTexture(nil,"OVERLAY")
    arrow:SetPoint("BOTTOMRIGHT",button,"BOTTOMRIGHT",-1,1)
    arrow:SetWidth(16)
    arrow:SetHeight(16)
    arrow:SetTexture("Interface\\PvPRankBadges\\PvPRank03")
    arrow:SetTexCoord(0,1,1,0)
    arrow:SetVertexColor(0,1,0)
    button:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square")
    button:SetScript("OnClick",function() equipUpgrade(this) end)
    button:SetScript("OnEnter",function()
        if GetContainerItemLink(this.bag,this.slot)~=this.link then return end
        GameTooltip:SetOwner(this,"ANCHOR_RIGHT")
        GameTooltip:SetBagItem(this.bag,this.slot)
        GameTooltip:AddLine("右键：穿戴装备",1,0.82,0.28)
        GameTooltip:Show()
    end)
    button:SetScript("OnLeave",function() if GameTooltip:IsOwned(this) then GameTooltip:Hide() end end)
    return button
end

local function refreshUpgrades()
    local count=0
    if EquipCompare_Enabled then
        for bag=0,4 do
            for slot=1,GetContainerNumSlots(bag) do
                local link=GetContainerItemLink(bag,slot)
                local key=bag..":"..slot
                if count<maxUpgradeIcons and comparison(key,bag,slot,link)==1 then
                    count=count+1
                    local button=upgradeButtons[count] or createUpgradeButton()
                    upgradeButtons[count]=button
                    if button.link and (button.link~=link or button.bag~=bag or button.slot~=slot)
                        and GameTooltip:IsOwned(button) then GameTooltip:Hide() end
                    button.bag,button.slot,button.link=bag,slot,link
                    local texture=GetContainerItemInfo(bag,slot)
                    button.icon:SetTexture(texture)
                    local _,_,item=string.find(link,"(item:%d+:%d+:%d+:%d+)")
                    local _,_,quality=GetItemInfo(item or link)
                    local red,green,blue=GetItemQualityColor(quality or 1)
                    button:SetBackdropBorderColor(red,green,blue,1)
                    button:Show()
                end
            end
        end
    end
    for index,button in ipairs(upgradeButtons) do
        if index<=count then
            button:ClearAllPoints()
            button:SetPoint("CENTER",upgradePanel,"CENTER",(index-(count+1)/2)*40,0)
        else
            if GameTooltip:IsOwned(button) then GameTooltip:Hide() end
            button.link=nil
            button:Hide()
        end
    end
    if count>0 then upgradePanel:Show() else upgradePanel:Hide() end
end

local function refresh()
    refreshUpgrades()
    if not EquipCompare_Enabled then
        for button,mark in pairs(marks) do mark:Hide(); hideBadge(button); painted[button]=nil end
        return
    end
    for i=1,NUM_CONTAINER_FRAMES or 12 do
        local frame=getglobal("ContainerFrame"..i)
        if frame and frame:IsVisible() then
            local bag=frame:GetID()
            if (bag>=0 and bag<=4) or visible("BankFrame") then
                for slot=1,GetContainerNumSlots(bag) do
                    local button=getglobal(frame:GetName().."Item"..slot)
                    if button then paint(button,bag,button:GetID()) end
                end
            end
        end
    end
    if OneBag and OneBag.frame and OneBag.frame:IsVisible() and OneBag.frame.bags then
        for bag,slots in pairs(OneBag.frame.bags) do
            if type(bag)=="number" and bag>=0 and bag<=4 then
                for slot=1,GetContainerNumSlots(bag) do paint(slots[slot],bag,slot) end
            end
        end
    end
    for bag=0,4 do
        for slot=1,GetContainerNumSlots(bag) do
            local link=GetContainerItemLink(bag,slot)
            if link then comparison(bag..":"..slot,bag,slot,link) end
        end
    end
    if visible("BankFrame") then
        for bag=-1,10 do
            if bag==-1 or bag>=5 then
                for slot=1,GetContainerNumSlots(bag) do
                    local link=GetContainerItemLink(bag,slot)
                    if link then comparison(bag..":"..slot,bag,slot,link) end
                end
            end
        end
    end
    refreshOther()
end
local watcher=CreateFrame("Frame")
watcher:Hide()
schedule=function() watcher:Show() end
watcher:SetScript("OnUpdate",function() watcher:Hide(); refresh() end)
local hooked={}
local function hookShow(frame)
    if not frame or hooked[frame] then return end
    hooked[frame]=true
    local original=frame:GetScript("OnShow")
    frame:SetScript("OnShow",function()
        if original then original() end
        schedule()
    end)
end
local hookedUpdates={}
local oneViewHook
local function install()
    if OneView then
        local original=OneView.FillBags
        if original and oneViewHook~=original then
            local wrapper=function(self)
                original(self)
                schedule()
            end
            oneViewHook=wrapper
            OneView.FillBags=wrapper
        end
    end
    for _,name in ipairs({"MerchantPrevPageButton","MerchantNextPageButton"}) do
        local button=getglobal(name)
        if button and not hooked[button] then
            hooked[button]=true
            local original=button:GetScript("OnClick")
            button:SetScript("OnClick",function()
                if original then original() end
                if EquipCompare_Enabled then refreshMerchant() end
            end)
        end
    end
    if OneView then hookShow(OneView.frame) end
    for i=1,NUM_CONTAINER_FRAMES or 12 do hookShow(getglobal("ContainerFrame"..i)) end
    if OneBag then hookShow(OneBag.frame) end
    if OneBank then hookShow(OneBank.frame) end
    for _,name in ipairs({"InspectFrame","BankFrame","MailFrame","InboxFrame","OpenMailFrame","SendMailFrame","TradeFrame","AuctionFrame","AuctionFrameBrowse","AuctionFrameBid","AuctionFrameAuctions","MerchantFrame","LootFrame","QuestFrame","QuestFrameDetailPanel","QuestFrameRewardPanel"}) do hookShow(getglobal(name)) end
    for _,name in ipairs({"InspectPaperDollFrame_Update","InspectPaperDollItemSlotButton_Update","SendMailFrame_Update","InboxFrame_Update","OpenMail_Update","TradeFrame_Update","TradeFrame_UpdatePlayerItem","TradeFrame_UpdateTargetItem","AuctionFrameBrowse_Update","AuctionFrameBid_Update","AuctionFrameAuctions_Update","AuctionFrameAuctions_UpdateAuctionItem","MerchantFrame_Update","MerchantFrame_UpdateMerchantInfo","MerchantFrame_UpdateBuybackInfo","LootFrame_Update","QuestFrameItems_Update","QuestInfo_Display"}) do
        local original=getglobal(name)
        if type(original)=="function" and hookedUpdates[name]~=original then
            local wrapper=function(a,b,c,d,e,f,g,h)
                local r1,r2,r3,r4=original(a,b,c,d,e,f,g,h)
                schedule()
                return r1,r2,r3,r4
            end
            hookedUpdates[name]=wrapper
            setglobal(name,wrapper)
        end
    end
end
local original=ContainerFrame_Update
if original then
    ContainerFrame_Update=function(frame)
        original(frame)
        schedule()
    end
end
for _,name in ipairs({"PLAYER_LOGIN","PLAYER_ENTERING_WORLD","ADDON_LOADED","BAG_UPDATE","UNIT_INVENTORY_CHANGED","PLAYER_TARGET_CHANGED","PLAYER_LEVEL_UP","SKILL_LINES_CHANGED","BANKFRAME_OPENED","BANKFRAME_CLOSED","PLAYERBANKSLOTS_CHANGED","MAIL_SHOW","MAIL_INBOX_UPDATE","MAIL_SEND_INFO_UPDATE","TRADE_SHOW","TRADE_PLAYER_ITEM_CHANGED","TRADE_TARGET_ITEM_CHANGED","AUCTION_HOUSE_SHOW","AUCTION_ITEM_LIST_UPDATE","AUCTION_BIDDER_LIST_UPDATE","AUCTION_OWNED_LIST_UPDATE","NEW_AUCTION_UPDATE","MERCHANT_SHOW","MERCHANT_UPDATE","LOOT_OPENED","LOOT_SLOT_CLEARED","QUEST_DETAIL","QUEST_PROGRESS","QUEST_COMPLETE"}) do watcher:RegisterEvent(name) end
watcher:SetScript("OnEvent",function()
    if event=="PLAYER_LOGIN" or event=="PLAYER_ENTERING_WORLD" or event=="ADDON_LOADED" then install() end
    if event=="BAG_UPDATE" and type(arg1)=="number" and arg1>=0 and arg1<=4 then
        local prefix=arg1..":"
        for key in pairs(cache) do
            if type(key)=="string" and string.sub(key,1,string.len(prefix))==prefix then cache[key]=nil end
        end
    end
    if event=="UNIT_INVENTORY_CHANGED" and arg1=="player" or event=="PLAYER_LEVEL_UP" or event=="SKILL_LINES_CHANGED" or event=="PLAYER_ENTERING_WORLD" then cache={} end
    schedule()
end)
install()
schedule()
