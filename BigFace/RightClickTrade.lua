local originalUseContainerItem = UseContainerItem
function UseContainerItem(bag, slot, onself)
    if not IsShiftKeyDown() and not IsControlKeyDown() and not IsAltKeyDown() and TradeFrame:IsVisible() and not MailFrame:IsVisible() then
        for i = 1, 6 do
            if not GetTradePlayerItemLink(i) then
                PickupContainerItem(bag, slot)
                ClickTradeButton(i)
                return
            end
        end
        return
    end
    return originalUseContainerItem(bag, slot, onself)
end
