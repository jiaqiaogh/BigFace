local currentCharacter, bankOpen
local function scan(first,last,position)
    if not currentCharacter then return end
    local counts={}
    for bag=first,last do
        for slot=1,GetContainerNumSlots(bag) do
            local _,count=GetContainerItemInfo(bag,slot)
            local link=GetContainerItemLink(bag,slot)
            if link and count and count>0 then
                local _,_,name=string.find(link,"%[(.-)%]")
                if name then counts[name]=(counts[name] or 0)+count end
            end
        end
    end
    InventoryCounterDB[currentCharacter][position]=counts
end
function InventoryCounter_UpdateBagsAndBank()
    scan(0,4,"包裹现有数量")
    if bankOpen then
        scan(-1,-1,"银行存放数量")
        local main=InventoryCounterDB[currentCharacter]["银行存放数量"]
        scan(5,10,"银行存放数量")
        local counts=InventoryCounterDB[currentCharacter]["银行存放数量"]
        for name,count in pairs(main) do counts[name]=(counts[name] or 0)+count end
    end
end
local frame=CreateFrame("Frame")
for _,e in ipairs({"PLAYER_LOGIN","BAG_UPDATE","BANKFRAME_OPENED","BANKFRAME_CLOSED","PLAYERBANKSLOTS_CHANGED"}) do frame:RegisterEvent(e) end
frame:SetScript("OnEvent",function()
    if event=="PLAYER_LOGIN" then
        currentCharacter=UnitName("player")
        InventoryCounterDB=InventoryCounterDB or {}
        InventoryCounterDB[currentCharacter]=InventoryCounterDB[currentCharacter] or {}
    elseif event=="BANKFRAME_OPENED" then bankOpen=true
    elseif event=="BANKFRAME_CLOSED" then bankOpen=nil; return end
    if currentCharacter then InventoryCounter_UpdateBagsAndBank() end
end)
InventoryCounterFrameToolTip = CreateFrame( "Frame" , "InventoryCounterFrameToolTip", GameTooltip )
InventoryCounterFrameToolTip:SetScript("OnShow", function (self)
    if InventoryCounterDB and Informant.GetFilter("show-inventory") then
      local lbl = getglobal("GameTooltipTextLeft1")
      if lbl then
        local itemName = lbl:GetText()
        local totalCount = 0
        local initLineAdded = nil
        for char,_ in pairs(InventoryCounterDB) do
          for slot,_ in pairs(InventoryCounterDB[char]) do
            local count = InventoryCounterDB[char][slot][itemName]
            if count then
              if not initLineAdded then
                GameTooltip:AddLine(" ", 0, 0, 0, 0)
                initLineAdded = true
              end
              totalCount = totalCount + count
              GameTooltip:AddDoubleLine(char .. " |cff556677[" .. slot .. "]", count, 0.65, 0.75, 0.85, 0.65, 0.75, 0.85)
            end
          end
        end
        if (totalCount>0) then
          GameTooltip:AddDoubleLine("当前拥有总数:", totalCount, 0, 0.8, 1, 0, 0.8, 1)
        end
      end
    end
    if Informant.GetFilter("show-inventory") then GameTooltip:Show() end
  end)
