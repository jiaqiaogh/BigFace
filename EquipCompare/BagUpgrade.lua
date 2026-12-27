-- Bag equipment score indicators; no changes to bag or tooltip hooks.
local marks,cache,painted={},{},{}
local schedule
local tip=CreateFrame("GameTooltip","EquipCompareBagUpgradeScan",UIParent,"GameTooltipTemplate")
local function itemScore(link)
    return ShaguScore:ItemScore(link)
end
function EquipCompare_InvalidateBagScores() cache={} if schedule then schedule() end end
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
    for i=2,tip:NumLines() do
        for _,side in ipairs({"Left","Right"}) do
            local line=getglobal("EquipCompareBagUpgradeScanText"..side..i)
            if line and line:GetText() and line:IsShown() then
                local r,g,b=line:GetTextColor()
                local text=line:GetText()
                if r>=0.8 and g<=0.4 and b<=0.4 and not string.find(text,"耐久") and not string.find(text,"Durability") then ok=false end
            end
        end
    end
    tip:Hide()
    return ok
end
local function equipped(id)
    return itemScore(GetInventoryItemLink("player",id))
end
local function compare(bag,slot,link,method,a,c)
    local inBag=bag~=nil and bag>=0
    if inBag then
        local _,_,item=string.find(link,"(item:%d+:%d+:%d+:%d+)")
        local _,_,id=string.find(link,"item:(%d+)")
        local _,_,_,_,_,_,_,slotType=GetItemInfo(item or tonumber(id))
        if slotType and slotType~="" and not usable(bag,slot,link,method,a,c) then
            return "blocked"
        end
    end
    local score,kind=itemScore(link)
    if not score or not kind or kind=="INVTYPE_BODY" or kind=="INVTYPE_TABARD" then return end
    local label=getglobal(kind)
    local id=label and EquipCompare_ItemTypes[label]
    if not id or id==0 or (not inBag and not usable(bag,slot,link,method,a,c)) then return end
    local current,oldKind=equipped(id)
    if current==nil then return end
    if kind=="INVTYPE_FINGER" or kind=="INVTYPE_TRINKET" then
        local second=equipped(id+1)
        if second==nil then return end
        current=math.min(current,second)
    elseif kind=="INVTYPE_2HWEAPON" then
        local second=equipped(17)
        if second==nil then return end
        current=current+second
    elseif id==17 then
        local _,mainKind=equipped(16)
        if mainKind=="INVTYPE_2HWEAPON" then return end
    end
    if score>current then return 1 elseif score<current then return -1 else return 0 end
end
local function paint(button,bag,slot,link,method,a,c)
    if not button then return end
    local mark=marks[button]
    if bag~=nil then link=GetContainerItemLink(bag,slot) end
    local delta
    if link then
        local key=bag~=nil and (bag..":"..slot) or button
        local record=cache[key]
        if not record or record.link~=link then
            record={link=link,delta=compare(bag,slot,link,method,a,c)}
            cache[key]=record
        end
        delta=record.delta
    end
    local previous=painted[button]
    if previous and previous.delta==delta then return end
    painted[button]={delta=delta}
    if delta==nil then if mark then mark:Hide() end return end
    if not mark then
        mark=button:CreateTexture(nil,"OVERLAY")
        mark:SetPoint("BOTTOMRIGHT",button,"BOTTOMRIGHT",-1,1)
        marks[button]=mark
    end
    mark:SetWidth(16)
    if delta=="blocked" then
        mark:SetTexture("Interface\\Glues\\LoadingScreens\\DynamicElements")
        mark:SetTexCoord(0,0.5,0,0.5)
        mark:SetHeight(16)
        mark:SetVertexColor(1,1,1)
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
local function refreshOther()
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
        for _,v in ipairs({{"Browse","list",NUM_BROWSE_TO_DISPLAY or 8},{"Bid","bidder",NUM_BIDS_TO_DISPLAY or 8},{"Auctions","owner",NUM_AUCTIONS_TO_DISPLAY or 8}}) do
            local scroll=getglobal(v[1].."ScrollFrame")
            local offset=scroll and FauxScrollFrame_GetOffset(scroll) or 0
            for i=1,v[3] do linked(v[1].."Button"..i.."Item",GetAuctionItemLink,v[2],i+offset,"SetAuctionItem") end
        end
        linked("AuctionsItemButton",GetAuctionSellItemLink,nil,nil,"SetAuctionSellItem")
    end
    if visible("MerchantFrame") then
        local page=MerchantFrame.page or 1
        for i=1,MERCHANT_ITEMS_PER_PAGE or 10 do
            if MerchantFrame.selectedTab==2 then linked("MerchantItem"..i.."ItemButton",GetBuybackItemLink,i,nil,"SetBuybackItem")
            else linked("MerchantItem"..i.."ItemButton",GetMerchantItemLink,(page-1)*(MERCHANT_ITEMS_PER_PAGE or 10)+i,nil,"SetMerchantItem") end
        end
        linked("MerchantBuyBackItemItemButton",GetBuybackItemLink,1,nil,"SetBuybackItem")
    end
    if visible("LootFrame") then
        for i=1,LOOTFRAME_NUMBUTTONS or 4 do
            local button=getglobal("LootButton"..i)
            if button then linked(button:GetName(),GetLootSlotLink,button.slot or ((LootFrame.page or 1)-1)*(LOOTFRAME_NUMBUTTONS or 4)+i,nil,"SetLootItem") end
        end
    end
    if visible("QuestFrame") then
        for i=1,6 do
            local button=getglobal("QuestInfoItem"..i)
            if button and button.type then linked(button:GetName(),GetQuestItemLink,button.type,button:GetID(),"SetQuestItem") end
            linked("QuestRewardItem"..i,GetQuestItemLink,"reward",i,"SetQuestItem")
            linked("QuestDetailItem"..i,GetQuestItemLink,"choice",i,"SetQuestItem")
        end
    end
end
local function refresh()
    if not EquipCompare_Enabled then
        for button,mark in pairs(marks) do mark:Hide(); painted[button]=nil end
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
    if OneView then hookShow(OneView.frame) end
    for i=1,NUM_CONTAINER_FRAMES or 12 do hookShow(getglobal("ContainerFrame"..i)) end
    if OneBag then hookShow(OneBag.frame) end
    if OneBank then hookShow(OneBank.frame) end
    for _,name in ipairs({"BankFrame","MailFrame","InboxFrame","OpenMailFrame","SendMailFrame","TradeFrame","AuctionFrame","AuctionFrameBrowse","AuctionFrameBid","AuctionFrameAuctions","MerchantFrame","LootFrame","QuestFrame","QuestFrameDetailPanel","QuestFrameRewardPanel"}) do hookShow(getglobal(name)) end
    for _,name in ipairs({"SendMailFrame_Update","InboxFrame_Update","OpenMail_Update","TradeFrame_Update","TradeFrame_UpdatePlayerItem","TradeFrame_UpdateTargetItem","AuctionFrameBrowse_Update","AuctionFrameBid_Update","AuctionFrameAuctions_Update","AuctionFrameAuctions_UpdateAuctionItem","MerchantFrame_Update","MerchantFrame_UpdateMerchantInfo","MerchantFrame_UpdateBuybackInfo","LootFrame_Update","QuestFrameItems_Update","QuestInfo_Display"}) do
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
for _,name in ipairs({"PLAYER_LOGIN","PLAYER_ENTERING_WORLD","ADDON_LOADED","BAG_UPDATE","UNIT_INVENTORY_CHANGED","PLAYER_LEVEL_UP","SKILL_LINES_CHANGED","BANKFRAME_OPENED","BANKFRAME_CLOSED","PLAYERBANKSLOTS_CHANGED","MAIL_SHOW","MAIL_INBOX_UPDATE","MAIL_SEND_INFO_UPDATE","TRADE_SHOW","TRADE_PLAYER_ITEM_CHANGED","TRADE_TARGET_ITEM_CHANGED","AUCTION_HOUSE_SHOW","AUCTION_ITEM_LIST_UPDATE","AUCTION_BIDDER_LIST_UPDATE","AUCTION_OWNED_LIST_UPDATE","NEW_AUCTION_UPDATE","MERCHANT_SHOW","MERCHANT_UPDATE","LOOT_OPENED","LOOT_SLOT_CLEARED","QUEST_DETAIL","QUEST_PROGRESS","QUEST_COMPLETE"}) do watcher:RegisterEvent(name) end
watcher:SetScript("OnEvent",function()
    if event=="PLAYER_LOGIN" or event=="PLAYER_ENTERING_WORLD" or event=="ADDON_LOADED" then install() end
    if event=="UNIT_INVENTORY_CHANGED" and arg1=="player" or event=="PLAYER_LEVEL_UP" or event=="SKILL_LINES_CHANGED" or event=="PLAYER_ENTERING_WORLD" then cache={} end
    schedule()
end)
install()
schedule()
