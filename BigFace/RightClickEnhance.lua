local originalUseContainerItem = UseContainerItem

local function enabled(key)
    return BigFace_GetModVariable("RightClickEnhance", key) == 1
end

local function visible(frame)
    return frame and frame:IsVisible()
end

function BigFace_RightClickEnhance(bag, slot, onself)
    if IsShiftKeyDown() or IsControlKeyDown() or IsAltKeyDown() then
        return originalUseContainerItem(bag, slot, onself)
    end
    if visible(MailFrame) and enabled("Mail") then
        if not GetContainerItemLink(bag, slot) or CursorHasItem() then return end
        MailFrameTab_OnClick(2)
        if Mail and Mail.SendMail_SetAttachment then
            if not Mail.SendMail_Attached(bag, slot) then
                Mail.SendMail_SetAttachment({bag, slot})
            end
        elseif not GetSendMailItem() then
            PickupContainerItem(bag, slot)
            if CursorHasItem() then
                ClickSendMailItemButton()
                ClearCursor()
            end
        end
        return
    elseif visible(TradeFrame) and enabled("Trade") then
        if not GetContainerItemLink(bag, slot) or CursorHasItem() then return end
        for i = 1, 6 do
            if not GetTradePlayerItemLink(i) then
                PickupContainerItem(bag, slot)
                if CursorHasItem() then
                    ClickTradeButton(i)
                    ClearCursor()
                end
                return
            end
        end
        return
    elseif visible(AuctionFrame) and enabled("Auction") then
        if not GetContainerItemLink(bag, slot) or CursorHasItem() then return end
        if not visible(AuctionsFrame) and AuctionFrameTab3 then
            AuctionFrameTab3:Click()
        end
        if visible(AuctionsFrame) and ClickAuctionSellItemButton and GetAuctionSellItemInfo and not GetAuctionSellItemInfo() then
            PickupContainerItem(bag, slot)
            if CursorHasItem() then
                ClickAuctionSellItemButton()
                ClearCursor()
            end
        end
        return
    end
    return originalUseContainerItem(bag, slot, onself)
end

UseContainerItem = BigFace_RightClickEnhance
