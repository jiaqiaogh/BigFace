--$Id: OneBag.lua 12749 2006-10-03 02:19:17Z kergoth $
OneBag = OneCore:NewModule("OneBag")

local L = OneCore:GetBagLocale()

function OneBag:OnInitialize()
    self:LoadProfile("OneBagDB")
    OneCore:GetBagLocale(self.db.profile.locale or true)
    
    local baseArgs = OneCore:GetFreshOptionsTable(self)

    local customArgs = {
        ["0"] = {
            name = L["Backpack"], type = 'toggle', order = 5,
            desc = L["Turns display of your backpack on and off."],
            get = function() return self.db.profile.show[0] end,
            set = function(v) 
                self.db.profile.show[0] = v 
                self:OrganizeFrame(true)
            end,
        },
        ["1"] = {
            name = L["First Bag"], type = 'toggle', order = 6,
            desc = L["Turns display of your first bag on and off."],
            get = function() return self.db.profile.show[1] end,
            set = function(v) 
                self.db.profile.show[1] = v 
                self:OrganizeFrame(true)
            end,
        },
        ["2"] = {
            name = L["Second Bag"], type = 'toggle', order = 7,
            desc = L["Turns display of your second bag on and off."],
            get = function() return self.db.profile.show[2] end,
            set = function(v) 
                self.db.profile.show[2] = v 
                self:OrganizeFrame(true)
            end,
        },
        ["3"] = {
            name = L["Third Bag"], type = 'toggle', order = 8,
            desc = L["Turns display of your third bag on and off."],
            get = function() return self.db.profile.show[3] end,
            set = function(v) 
                self.db.profile.show[3] = v 
                self:OrganizeFrame(true)
            end,
        },
        ["4"] = {
            name = L["Fourth Bag"], type = 'toggle', order = 9,
            desc = L["Turns display of your fourth bag on and off."],
            get = function() return self.db.profile.show[4] end,
            set = function(v) 
                self.db.profile.show[4] = v 
                self:OrganizeFrame(true)
            end,
        },
    }
    
    OneCore:CopyTable(customArgs, baseArgs.args.show.args)
	
    
    OneCore:LoadLocaleCommands(baseArgs, self, L)


	
	--self:SetDebugging(true)
	self.fBags			= {0, 1, 2, 3, 4}
    self.rBags          = {4, 3, 2, 1, 0}
	
	-- OneBagFrameName:SetPoint("TOPLEFT",  58, -8)
	OneBagFrameName:SetText(L["Bags"])
	self.frame = OneBagFrame
	self.frame.handler = self
    
    self.frame.bagFrame = OBBagFram
	self.frame.bagFrame.handler = self
    
    self.frame.bags = {}
		
	self:RegisterNativeOptions(baseArgs)
	

end

function OneBag:OnEnable()	
	self:BindHook("IsBagOpen")
	self:BindHook("ToggleBag")
	self:BindHook("OpenBag")
	self:BindHook("CloseBag")
	self:BindHook("OpenBackpack", "OpenBag")
	self:BindHook("CloseBackpack", "CloseBag")
	self:BindHook("ToggleBackpack", "ToggleBag")
	
	self:BindEvent("AUCTION_HOUSE_SHOW", 	function() self:OpenBag() end)
	self:BindEvent("AUCTION_HOUSE_CLOSED", 	function() self:CloseBag() end)
	self:BindEvent("BANKFRAME_OPENED", 		function() self:OpenBag() end)
	self:BindEvent("BANKFRAME_CLOSED", 		function() self:CloseBag() end)
	self:BindEvent("MAIL_CLOSED", 			function() self:CloseBag() end)
	self:BindEvent("MERCHANT_SHOW", 		function() self:OpenBag() end)
	self:BindEvent("MERCHANT_CLOSED", 		function() self:CloseBag() end)
	self:BindEvent("TRADE_SHOW", 			function() self:OpenBag() end)
	self:BindEvent("TRADE_CLOSED", 			function() self:CloseBag() end)

end

function OneBag:OnDisable()
	for id=1, 12 do
		local frame = getglobal("ContainerFrame"..id)
		frame:ClearAllPoints()
		frame:SetScale(1)
		frame:SetAlpha(1)        
	end
end

function OneBag:OnKeyRingButtonClick()
	if (CursorHasItem()) then
		PutKeyInKeyRing();
	else
		ToggleKeyRing();
	end
	local shownContainerID = IsBagOpen(KEYRING_CONTAINER)
	if ( shownContainerID ) then
		local frame = getglobal("ContainerFrame"..shownContainerID)
		frame:ClearAllPoints()
		frame:SetPoint("BOTTOMLEFT", this:GetParent():GetName() , "TOPLEFT", -9, 0)
		frame:SetScale(OneBag.db.profile.scale)
		frame:SetAlpha(OneBag.db.profile.alpha)
    else
        for id=1, 12 do
            local frame = getglobal("ContainerFrame"..id)
            frame:ClearAllPoints()
            frame:SetScale(1)
            frame:SetAlpha(1)        
        end
	end
end

--Hook responses
function OneBag:ToggleBag(bag)
	if bag and (bag < 0 or bag > 4) then
		return self.hooks.ToggleBag.orig(bag)
	end
	
	if self.frame:IsVisible() then
		self.frame:Hide()
	else
		self.frame:Show()
	end
end

function OneBag:IsBagOpen(bag)
	if bag < 0 or bag > 4 then
		return self.hooks.IsBagOpen.orig(bag)
	end
	
	if self.frame:IsVisible() then
		return bag
	else
		return nil	
	end
end

function OneBag:OpenBag(bag)
	if bag and (bag < 0 or bag > 4) then
		return self.hooks.OpenBag.orig(bag)
	end
	
	self.frame:Show()
end


function OneBag:CloseBag(bag)
	if bag and (bag < 0 or bag > 4) then
		return self.hooks.CloseBag.orig(bag)
	end
	
	self.frame:Hide()
end

function OneBag:OnCustomShow() 
    if self.db.profile.point then
        local point = self.db.profile.point
        this:ClearAllPoints()
        this:SetPoint("TOPLEFT", point.parent, "BOTTOMLEFT", point.left, point.top)
    end
    
    self:BindEvent("BAG_UPDATE",			  function() self:UpdateBag(arg1) end)
	self:BindEvent("BAG_UPDATE_COOLDOWN",	  function() self:UpdateBag(arg1) end)
	
	self:BindEvent("UPDATE_INVENTORY_ALERTS", function() for i = 0, 4 do self:UpdateBag(i) end end)
end

function OneBag:OnCustomHide()
    local shownContainerID = IsBagOpen(KEYRING_CONTAINER)
    if ( shownContainerID ) then
        getglobal("ContainerFrame"..shownContainerID):Hide()
    end
    for id=1, 12 do
		local frame = getglobal("ContainerFrame"..id)
		frame:ClearAllPoints()
		frame:SetScale(1)
		frame:SetAlpha(1)        
	end
    
    self:UnbindEvent("BAG_UPDATE")
    self:UnbindEvent("BAG_UPDATE_COOLDOWN")
    self:UnbindEvent("UPDATE_INVENTORY_ALERTS")
end

function OneBag:UpdateLocale(locale)
    OneCore:GetBagLocale(locale)
    OneBagFrameConfigButton:SetText(L["Menu"])
	OneBagFrameName:SetText(L["Bags"])
    self:DoSlotCounts()
end

local startup = CreateFrame("Frame")
startup:RegisterEvent("PLAYER_LOGIN")
startup:SetScript("OnEvent", function()
    startup:UnregisterEvent("PLAYER_LOGIN")
    OneBag:OnInitialize()
    OneBag:OnEnable()
    OneBag.active = true
end)
