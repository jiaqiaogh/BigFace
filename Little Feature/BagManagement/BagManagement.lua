local function MerchantShow()
    OpenAllBags(1)
    if (MerchantRepairAllIcon) then
        local repairCost,
              canRepair = GetRepairAllCost()
        if (canRepair) then
            SetDesaturation(MerchantRepairAllIcon, nil)
            MerchantRepairAllButton:Enable()
        else
            SetDesaturation(MerchantRepairAllIcon, 1)
            MerchantRepairAllButton:Disable()
        end
    end
end
local function MerchantHide()
    CloseMerchant()
    CloseAllBags()
    ResetCursor()
end
local oldShow,oldHide,oldPurchase
local function merchant(v) if v==1 then if not oldShow then oldShow=MerchantFrame_OnShow; oldHide=MerchantFrame_OnHide; MerchantFrame_OnShow=MerchantShow; MerchantFrame_OnHide=MerchantHide end elseif oldShow then MerchantFrame_OnShow=oldShow; MerchantFrame_OnHide=oldHide; oldShow=nil; oldHide=nil end end
local bankFrame=CreateFrame("Frame"); bankFrame:SetScript("OnEvent",function() if event=="BANKFRAME_OPENED" then OpenAllBags(1) else CloseAllBags(); ResetCursor() end end)
local function bank(v) if v==1 then bankFrame:RegisterEvent("BANKFRAME_OPENED"); bankFrame:RegisterEvent("BANKFRAME_CLOSED") else bankFrame:UnregisterEvent("BANKFRAME_OPENED"); bankFrame:UnregisterEvent("BANKFRAME_CLOSED") end end
StaticPopupDialogs["BIGFACE_BAG_PURCHASE"]={text="你将购买一个新的背包，你确信是要购买吗？",button1=TEXT(YES),button2=TEXT(NO),OnAccept=function() if oldPurchase then oldPurchase() end end,showAlert=1,timeout=0}
local function purchase(v) if v==1 then if not oldPurchase then oldPurchase=PurchaseSlot; PurchaseSlot=function() StaticPopup_Show("BIGFACE_BAG_PURCHASE") end end elseif oldPurchase then PurchaseSlot=oldPurchase; oldPurchase=nil end end
local f=CreateFrame("Frame"); f:RegisterEvent("PLAYER_LOGIN"); f:SetScript("OnEvent",function() BagManagementSettings=BagManagementSettings or {}; LittleFeature_RegisterOptions("BagManagement","背包管理",BagManagementSettings,{{"Merchant","同商人交易时自动打开背包",1,merchant},{"Bank","显示银行界面时打开所有背包",1,bank},{"Purchase","在购买背包时需要得到确认",1,purchase}}) end)
