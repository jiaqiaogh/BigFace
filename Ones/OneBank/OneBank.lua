--$Id: OneBank.lua 12749 2006-10-03 02:19:17Z kergoth $
OneBank = OneCore:NewModule("OneBank")
local L = OneCore:GetBankLocale()

function OneBank:OnInitialize()
    local baseArgs = OneCore:GetFreshOptionsTable(self)
    
	local customArgs = {
        ["5"] = {
            name = L["First Bag"], type = 'toggle', order = 5,
            desc = L["Turns display of your first bag on and off."],
            get = function() return self.db.profile.show[5] end,
            set = function(v) 
                self.db.profile.show[5] = v 
                self:OrganizeFrame(true)
            end,
        },
        ["6"] = {
            name = L["Second Bag"], type = 'toggle', order = 6,
            desc = L["Turns display of your second bag on and off."],
            get = function() return self.db.profile.show[6] end,
            set = function(v) 
                self.db.profile.show[6] = v 
                self:OrganizeFrame(true)
            end,
        },
        ["7"] = {
            name = L["Third Bag"], type = 'toggle', order = 7,
            desc = L["Turns display of your third bag on and off."],
            get = function() return self.db.profile.show[7] end,
            set = function(v) 
                self.db.profile.show[7] = v 
                self:OrganizeFrame(true)
            end,
        },
        ["8"] = {
            name = L["Fourth Bag"], type = 'toggle', order = 8,
            desc = L["Turns display of your fourth bag on and off."],
            get = function() return self.db.profile.show[8] end,
            set = function(v) 
                self.db.profile.show[8] = v 
                self:OrganizeFrame(true)
            end,
        },
        ["9"] = {
            name = L["Fifth Bag"], type = 'toggle', order = 9,
            desc = L["Turns display of your fifth bag on and off."],
            get = function() return self.db.profile.show[9] end,
            set = function(v) 
                self.db.profile.show[9] = v 
                self:OrganizeFrame(true)
            end,
        },
        ["10"] = {
            name = L["Sixth Bag"], type = 'toggle', order = 10,
            desc = L["Turns display of your sixth bag on and off."],
            get = function() return self.db.profile.show[10] end,
            set = function(v) 
                self.db.profile.show[10] = v 
                self:OrganizeFrame(true)
            end,
        },
    }
	
    OneCore:CopyTable(customArgs, baseArgs.args.show.args)
	
	
	self:LoadProfile("OneBankDB")


	
    
	
	self.fBags = {-1, 5, 6, 7, 8, 9, 10}
    self.rBags = {10, 9, 8, 7, 6, 5, -1}
	
	-- OneBankFrameName:SetPoint("TOPLEFT", 58, -8)
	OneBankFrameName:SetText(L["Bank Bags"])
	
    self.frame = OneBankFrame
	self.frame.handler = self
    
    self.frame.bagFrame = OBBBagFra
	self.frame.bagFrame.handler = self
    
    self.frame.bags = {["cols"] = 16,}
    
	self.lastCounts = {}
    self.isBank = true
	
	self:RegisterNativeOptions(baseArgs)
end

function OneBank:OnEnable()
	self.frame:SetClampedToScreen(true)
		
	self:BindEvent("BAG_UPDATE",			  function() self:UpdateBag(arg1) end)
	self:BindEvent("BAG_UPDATE_COOLDOWN",	  function() self:UpdateBag(arg1) end)
	
	self:BindEvent("BANKFRAME_OPENED", function() self.frame:Show() end)
	self:BindEvent("BANKFRAME_CLOSED", function() self.frame:Hide() end)
    
	self:BindEvent("PLAYERBANKSLOTS_CHANGED", function() 
		if self.frame.bags[-1] and not self.frame.bags[-1].colorLocked then
			for k, v in ipairs(self.frame.bags[-1]) do 
				self:SetBorderColor(v)
			end
		end
	end)
	
	if CT_oldPurchaseSlot then PurchaseSlot = CT_oldPurchaseSlot end
	self:BindHook("PurchaseSlot")
    self:BindHook("CloseBankFrame")
    
    self:BuildFrame()
	
end

function OneBank:OnUpdate()
    local total, bagChanged = 0, false
    
    for i, k in self.fBags do
        local count = GetContainerNumSlots(k)
        if self.lastCounts[k] ~= count then
            self.lastCounts[k] = count
            bagChanged = true
        end
        total = total + count
    end
    
    if self.lastCount ~= total or bagChanged then
        self:BuildFrame()
        self:OrganizeFrame()
        self:DoSlotCounts()
        
        self.lastCount = total
    end
    
    if self.bagPurchased then
        self:UpdateBagSlotStatus()
    end
end

function OneBank:StartOnUpdate()
    self:StartTimer(.25, self.OnUpdate)
    self:UpdateBag(-1)
end

function OneBank:StopOnUpdate()
    self:StopTimer()
end

function OneBank:UpdateBagSlotStatus() 
	local purchaseFrame = OBBBagFraPurchaseInfo
	if( purchaseFrame == nil ) then
		return
	end
	
	local numSlots,full = GetNumBankSlots()
	local button
	for i=1, NUM_BANKBAGSLOTS, 1 do
		button = getglobal("OBBBagFraBag"..i)
		if ( button ) then
			if ( i <= numSlots ) then
				SetItemButtonTextureVertexColor(button, 1.0,1.0,1.0)
				button.tooltipText = BANK_BAG
			else
				SetItemButtonTextureVertexColor(button, 1.0,0.1,0.1)
				button.tooltipText = BANK_BAG_PURCHASE
			end
		end
	end

	-- pass in # of current slots, returns cost of next slot
	local cost = GetBankSlotCost(numSlots)
	BankFrame.nextSlotCost = cost
	if( GetMoney() >= cost ) then
		SetMoneyFrameColor("OBBBagFraPurchaseInfoDetailMoneyFrame", 1.0, 1.0, 1.0)
	else
		SetMoneyFrameColor("OBBBagFraPurchaseInfoDetailMoneyFrame", 1.0, 0.1, 0.1)
	end
	MoneyFrame_Update("OBBBagFraPurchaseInfoDetailMoneyFrame", cost)

	if( full ) then
		purchaseFrame:Hide()
	else
		purchaseFrame:Show()
	end
end


function OneBank:OnCustomShow() 
    if self.db.profile.point then
        local point = self.db.profile.point
        this:ClearAllPoints()
        this:SetPoint("TOPLEFT", point.parent, "BOTTOMLEFT", point.left, point.top)
    else
        if not OneBag:IsActive() then 
            this:ClearAllPoints() 
            this:SetPoint("CENTER", UIParent, "CENTER", 0, 0) 
        else 
            this:ClearAllPoints() 
            this:SetPoint("BOTTOMLEFT", OneBagFrame, "LEFT", -500, 25) 
        end
    end
    self:StartOnUpdate()
    self:UpdateBagSlotStatus()
end

function OneBank:OnCustomHide()
    self:StopOnUpdate()
    if not self.closingBank then self:CloseBankFrame() end
end

function OneBank:GetDefaults()
    if not self.defaults then
        self.defaults = {
            cols = 12,
            scale = 1,
            alpha = 1,
            colors = {
                mouseover 	= {r = 0, g = .7, b = 1},
                ammo 		= {r = 1, g = 1, b = 0},
                soul 		= {r = .5, g = .5, b = 1}, 
                prof 		= {r = 1, g = 0, b = 1},
                bground     = {r = 0, g = 0, b = 0, a = .45},
                glow        = false,
                rarity 		= true,
            },
            show = {
                ['*'] = true
            },
            strata = 3,
            locked = false,
            clamped = true,
            bagBreak = false,
        }
    end
    
    return self.defaults
end

function OneBank:PurchaseSlot()
    self.hooks.PurchaseSlot.orig()
    self.bagPurchased = true
end
function OneBank:CloseBankFrame()
    if self.closingBank then return end
    self.closingBank = true
    self.frame:Hide()
    self.hooks.CloseBankFrame.orig()
    self.closingBank = nil
end
local startup = CreateFrame("Frame")
startup:RegisterEvent("PLAYER_LOGIN")
startup:SetScript("OnEvent", function()
    startup:UnregisterEvent("PLAYER_LOGIN")
    OneBank:OnInitialize()
    OneBank:OnEnable()
    OneBank.active = true
end)
