-- 功能目录：重置重载 2-24、119-122 行；BUFF判断 26-111、118 行；右键增强 126-180、114-117 行；NPC对话框居中 182-194 行；公共初始化 113-123、125-197 行；放弃任务免弹窗 200-203 行；附魔免弹窗&分解自动入包 205-208 行；界面设置优化 210-214 行；快捷键增强 216-219 行；社交增强 221-224 行；施法条倒计时 226-229 行；鼠标信息提示框美化 233-236 行
local function BigFace_InitResetReload()
local button = CreateFrame("Button", nil, ChatFrame1)
button:SetWidth(35)
button:SetHeight(35)
button:SetPoint("TOPLEFT", ChatFrame1, "TOPRIGHT", 0, 0)
button:SetNormalTexture("Interface\\Glues\\CharacterCreate\\UI-RotationRight-Big-Up")
button:GetNormalTexture():SetTexCoord(.09, .91, .09, .91)
button:SetPushedTexture("Interface\\Glues\\CharacterCreate\\UI-RotationRight-Big-Down")
button:GetPushedTexture():SetTexCoord(.09, .91, .09, .91)
button:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight", "ADD")
button:GetHighlightTexture():SetTexCoord(.09, .91, .09, .91)
button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
button:SetScript( "OnClick", function() if arg1 == "LeftButton" then ResetInstances() else ReloadUI() end end )

button:SetScript( "OnEnter", function() GameTooltip:SetOwner(this, "ANCHOR_RIGHT") GameTooltip:SetText("|CFF00EEEE左键重置副本") GameTooltip:AddLine("|CFF00FF66右键重载界面") GameTooltip:Show() end )

button:SetScript( "OnLeave", function() GameTooltip:Hide() end )

button:RegisterEvent("PLAYER_LOGIN")
button:SetScript( "OnEvent", function() if GetMacroIndexByName("重载界面") == 0 then CreateMacro("重载界面", 177, "/run ReloadUI()", nil) end if GetMacroIndexByName("副本重置") == 0 then CreateMacro("副本重置", 8, "/run ResetInstances()", nil) end end )


end

function IsBuffActive(buffname, unit)
	IsBuffActiveTooltip:SetOwner(UIParent, "ANCHOR_NONE");
	if (not buffname) then
		return;
	end;
	if (not unit) then
		unit="player";
	end;
	if string.lower(unit) == "mainhand" then
		IsBuffActiveTooltip:ClearLines();
		IsBuffActiveTooltip:SetInventoryItem("player",GetInventorySlotInfo("MainHandSlot"));
		for i = 1,IsBuffActiveTooltip:NumLines() do
			if string.find((getglobal("IsBuffActiveTooltipTextLeft"..i):GetText() or ""),buffname) then
				return true
			end;
		end
		return false
	end
	if string.lower(unit) == "offhand" then
		IsBuffActiveTooltip:ClearLines();
		IsBuffActiveTooltip:SetInventoryItem("player",GetInventorySlotInfo("SecondaryHandSlot"));
		for i=1,IsBuffActiveTooltip:NumLines() do
			if string.find((getglobal("IsBuffActiveTooltipTextLeft"..i):GetText() or ""),buffname) then
				return true
			end;
		end
		return false
	end
  local i = 1;
  while UnitBuff(unit, i) do
		IsBuffActiveTooltip:ClearLines();
		IsBuffActiveTooltip:SetUnitBuff(unit,i);
    if string.find(IsBuffActiveTooltipTextLeft1:GetText() or "", buffname) then
      return true, i
    end;
    i = i + 1;
  end;
  local i = 1;
  while UnitDebuff(unit, i) do
		IsBuffActiveTooltip:ClearLines();
		IsBuffActiveTooltip:SetUnitDebuff(unit,i);
    if string.find(IsBuffActiveTooltipTextLeft1:GetText() or "", buffname) then
      return true, i
    end;
    i = i + 1;
  end;
end

local function BigFace_CreateBuffQueryUI()
    local tooltip = CreateFrame("GameTooltip", "IsBuffActiveTooltip", UIParent, "GameTooltipTemplate")
    tooltip:SetFrameStrata("TOOLTIP")
    tooltip:Hide()
    tooltip:SetOwner(UIParent, "ANCHOR_NONE")

    local frame = CreateFrame("Frame", "BigFaceBuffQueryHelp", ModManagementFrame)
    frame:SetWidth(250)
    frame:SetHeight(270)
    frame:Hide()

    local function addText(name, value, y, height, size, r, g, b)
        local label = frame:CreateFontString("BigFaceBuffQueryHelp"..name, "OVERLAY", "ModOptionCheckBoxFont")
        local font, _, flags = label:GetFont()
        label:SetFont(font, size, flags)
        label:SetWidth(250)
        label:SetHeight(height)
        label:SetPoint("TOPLEFT", frame, "TOPLEFT", 0, y)
        label:SetJustifyH("LEFT")
        label:SetJustifyV("TOP")
        label:SetTextColor(r, g, b)
        label:SetText(value)
    end
    addText("Label0", "自身增益：", 0, 15, 13, 1, 0.82, 0)
    addText("Command0", "IsBuffActive(\"奥术智慧\")", -15, 24, 12, 1, 1, 1)
    addText("Label1", "自身减益：", -39, 15, 13, 1, 0.82, 0)
    addText("Command1", "IsBuffActive(\"虚弱灵魂\",\"player\")", -54, 24, 12, 1, 1, 1)
    addText("Label2", "目标状态：", -78, 15, 13, 1, 0.82, 0)
    addText("Command2", "IsBuffActive(\"腐蚀术\",\"target\")", -93, 24, 12, 1, 1, 1)
    addText("Label3", "队友状态：", -117, 15, 13, 1, 0.82, 0)
    addText("Command3", "IsBuffActive(\"恢复\",\"party1\")", -132, 24, 12, 1, 1, 1)
    addText("Label4", "主手附魔：", -156, 15, 13, 1, 0.82, 0)
    addText("Command4", "IsBuffActive(\"速效毒药\",\"mainhand\")", -171, 24, 12, 1, 1, 1)
    addText("Label5", "副手附魔：", -195, 15, 13, 1, 0.82, 0)
    addText("Command5", "IsBuffActive(\"致命毒药\",\"offhand\")", -210, 24, 12, 1, 1, 1)
    addText("Found", "找到：true；单位查询另返回索引。", -235, 15, 12, 1, 1, 1)
    addText("Missing", "未找到：nil；武器查询为 false。", -251, 15, 12, 1, 1, 1)
end

function BigFace_InitFeatureEnhancement()
ModManagement_RegisterMod("RightClickEnhance", "Interface\\Icons\\INV_Misc_Coin_01", "右键增强", "", nil)
ModManagement_RegisterCheckBox("RightClickEnhance", "邮件", nil, "Mail", 1, nil)
ModManagement_RegisterCheckBox("RightClickEnhance", "交易", nil, "Trade", 1, nil)
ModManagement_RegisterCheckBox("RightClickEnhance", "拍卖行", nil, "Auction", 1, nil)
ModManagement_RegisterMod("BuffQuery", "Interface\\Icons\\Spell_Holy_MagicalSentry", "BUFF判断", "", nil, "BigFaceBuffQueryHelp")
ModManagement_RegisterMod("ResetReload", "Interface\\Icons\\INV_Misc_Gear_01", "重置重载", "", nil)
ModManagement_RegisterButton("ResetReload", "重载界面", function() ReloadUI() end)
ModManagement_RegisterButton("ResetReload", "副本重置", function() ResetInstances() end)
BigFace_InitResetReload()
end

function BigFace_LoadFeatureEnhancement()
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
        if not visible(AuctionFrameAuctions) and AuctionFrameTab3 then
            AuctionFrameTab3:Click()
        end
        PickupContainerItem(bag, slot)
        ClickAuctionSellItemButton()
        return
    end
    return originalUseContainerItem(bag, slot, onself)
end

UseContainerItem = BigFace_RightClickEnhance

local function reset(f) f:SetScript( "OnMouseDown", function() if arg1 == "LeftButton" and not this.isMoving then this:StartMoving() this.isMoving = true end end ) f:SetScript( "OnMouseUp", function() if arg1 == "LeftButton" and this.isMoving then this:StopMovingOrSizing() this.isMoving = false end end ) local original = f:GetScript("OnShow") f:SetScript( "OnShow", function() if original then original(f) end f:ClearAllPoints() f:SetPoint("CENTER", UIParent, "CENTER") end ) end

local active = false
ModManagement_RegisterCheckBox("InfoEnhancement", "NPC对话框居中", nil, "NPCCenter", 1, function(arg)
    if arg == 1 then
        if active then return end
        reset(FriendsFrame) reset(SpellBookFrame) reset(GossipFrame) reset(MerchantFrame) reset(QuestFrame) reset(QuestLogFrame) reset(TaxiFrame) reset(ItemTextFrame) reset(BattlefieldFrame)
        active = true
    elseif active then
        BigFace_SetModVariable("InfoEnhancement", "NPCCenter", 0)
        ReloadUI()
    end
end)

BigFace_CreateBuffQueryUI()

ModManagement_RegisterMod("大脸增强", "Interface\\Icons\\INV_Misc_Gear_01", "大脸增强", "", nil)

-- 放弃任务免弹窗
do
local f3 = CreateFrame("frame") local function abandonquest() for i = 1, STATICPOPUP_NUMDIALOGS do local f = getglobal("StaticPopup" .. i) if f:IsShown() and f.which == "ABANDON_QUEST" then getglobal("StaticPopup" .. i .. "Button1"):Click() end end end ModManagement_RegisterCheckBox("大脸增强", "放弃任务免弹窗", nil, "放弃任务免弹窗", 1, function(arg) if arg == 1 then f3:SetScript("OnUpdate", abandonquest) else f3:SetScript("OnUpdate", nil) end end)
end

-- 附魔免弹窗&分解自动入包
do
local f1 = CreateFrame("frame") ModManagement_RegisterCheckBox( "大脸增强", "附魔免弹窗&分解自动入包", nil, "附魔免弹窗&分解自动入包", 1, function(arg) if arg == 1 then f1:RegisterEvent("REPLACE_ENCHANT") f1:RegisterEvent("SPELLCAST_START") else f1:UnregisterEvent("REPLACE_ENCHANT") f1:UnregisterEvent("SPELLCAST_START") end end ) function f1:REPLACE_ENCHANT() for i = 1, STATICPOPUP_NUMDIALOGS do local f = getglobal("StaticPopup" .. i) if f:IsShown() and f.which == "REPLACE_ENCHANT" then getglobal("StaticPopup" .. i .. "Button1"):Click() end end end function f1:SPELLCAST_START() if arg1 == "分解" then f1:RegisterEvent("LOOT_OPENED") end end function f1:LOOT_OPENED() f1:UnregisterEvent("LOOT_OPENED") if IsAddOnLoaded("XLoot") then if XLootFrame:IsShown() then XLootCloseButton:Click() end elseif LootFrame:IsShown() then LootCloseButton:Click() end end f1:SetScript( "OnEvent", function() if f1[event] then f1[event]() end end )
end

-- 界面设置优化
do
local function clamp(value, low, high) return math.max(low, math.min(high, value)) end
UIOptionsFrame:SetMovable(true) UIOptionsFrame:EnableMouse(true) UIOptionsFrame:ClearAllPoints() UIOptionsFrame:SetPoint("CENTER", UIParent, "CENTER", 0, 0) UIOptionsFrame:SetWidth(WorldMapButton:GetWidth() + 22) UIOptionsFrame:SetHeight(WorldMapButton:GetHeight() + 100) UIOptionsFrame:SetScript("OnShow", function() GameMenuFrame:Hide() UIOptionsFrame_Load() UIOptionsFrame:SetAlpha(0.75) UIOptionsFrame:SetScale(0.75) UIOptionsFrame:EnableMouseWheel(1) end) UIOptionsFrame:SetScript("OnMouseWheel", function() if IsShiftKeyDown() then alpha = clamp(this:GetAlpha() + arg1 / 10, 0.1, 1.0) this:SetAlpha(alpha) this.playerModel:SetAlpha(1) elseif IsControlKeyDown() then scale = clamp(this:GetScale() + arg1 / 10, 0.1, 1.0) this:SetScale(scale) end end) UIOptionsFrame:RegisterForDrag("LeftButton") UIOptionsFrame:SetScript("OnDragStart", function() this:StartMoving() end) UIOptionsFrame:SetScript("OnDragStop", function() this:StopMovingOrSizing() local x, y = this:GetCenter() local z = UIParent:GetEffectiveScale() / 2 / this:GetScale() x = x - GetScreenWidth() * z y = y - GetScreenHeight() * z this:ClearAllPoints() this:SetPoint("CENTER", "UIParent", "CENTER", x, y) end)
end

-- 快捷键增强
do
local switch ModManagement_RegisterCheckBox( "大脸增强", "快捷键增强|CFFFF0066(死亡无效)", "ALT+SHIF:邀请目标加入队伍(如无目标时按下退组)\nCTRL+ALT:和目标发起交易&确认交易\nCTRL+SHIFT:跟随目标\nCTRL+ALT+SHIFT:查看目标装备", "快捷键增强|CFFFF0066(死亡无效)", 1, function(arg) if arg == 1 then switch = 1 else switch = 0 end end ) local starttime local f1 = CreateFrame("frame") f1:SetScript( "OnUpdate", function() if (IsControlKeyDown() or IsAltKeyDown() or IsShiftKeyDown()) and switch == 1 then starttime = GetTime() this:Hide() end end ) local f2 = CreateFrame("frame") f2:SetScript( "OnUpdate", function() if not f1:IsShown() and switch == 1 then if IsControlKeyDown() or IsAltKeyDown() or IsShiftKeyDown() then if UnitIsDeadOrGhost("player") == 1 then UIErrorsFrame:AddMessage("\n\n\n\n\n\n\n\n\n\n|CFFFF0066人物死亡 >>>>>快捷键增强<<<<<无效") this:Hide() else if (GetTime() - starttime) > 0.3 then if IsControlKeyDown() and IsAltKeyDown() and IsShiftKeyDown() and UnitExists("target") then InspectUnit("target") elseif IsControlKeyDown() and IsAltKeyDown() and not IsShiftKeyDown() then if UnitExists("target") and not TradeFrame:IsVisible() then InitiateTrade("target") else AcceptTrade() end elseif IsControlKeyDown() and not IsAltKeyDown() and IsShiftKeyDown() and UnitExists("target") then FollowUnit("target") elseif not IsControlKeyDown() and IsAltKeyDown() and IsShiftKeyDown() then if UnitExists("target") then InviteToParty("target") else LeaveParty() end end this:Hide() end end end end end ) local f3 = CreateFrame("frame") f3:SetScript( "OnUpdate", function() if switch == 1 then if (not f1:IsShown() or not f2:IsShown()) and not IsControlKeyDown() and not IsAltKeyDown() and not IsShiftKeyDown() then f1:Show() f2:Show() end end end ) local f4 = CreateFrame("frame") local function dead() if UnitIsDeadOrGhost("player") == 1 then UIErrorsFrame:AddMessage("\n\n\n\n\n\n\n\n\n\n|CFFFF0066人物死亡 >>>>>快捷键增强<<<<<无效") this:Hide() end end f4:SetScript("OnUpdate", dead) local f5 = CreateFrame("frame") f5:SetScript( "OnUpdate", function() if UnitIsDeadOrGhost("player") == nil and not f4:IsShown() then UIErrorsFrame:AddMessage("\n\n\n\n\n\n\n\n\n\n|CFF00FF66人物复活 >>>>>快捷键增强<<<<<生效") f4:Show() end end )
end

-- 社交增强
do
BFSocial = BFSocial or {intext = "", intextslider = 0, acceptslider = 0, convertoraid = 0} FriendsFrameRemoveFriendButton:SetText("删除") FriendsFrameRemoveFriendButton:SetWidth(60) FriendsFrameRemoveFriendButton:SetPoint("TOP", FriendsFrameAddFriendButton, "BOTTOM", -32, -5) batchremove = CreateFrame("Button", nil, FriendsFrameRemoveFriendButton, "UIPanelButtonTemplate") batchremove:SetWidth(64) batchremove:SetHeight(21) batchremove:SetPoint("LEFT", FriendsFrameRemoveFriendButton, "RIGHT", 0, 0) batchremove:SetText("全删") batchremove:SetScript( "OnEnter", function() GameTooltip_AddNewbieTip("删除全部好友", 1.0, 1.0, 1.0) GameTooltip:Show() end ) batchremove:SetScript( "OnLeave", function() GameTooltip:Hide() end ) batchremove:SetScript( "OnUpdate", function() if GetNumFriends() < 1 then this:Disable() else this:Enable() end end ) batchremove:SetScript( "OnClick", function() for i = 1, GetNumFriends() do name = GetFriendInfo(i) RemoveFriend(name) end end ) FriendsFrameGroupInviteButton:SetText("邀请") FriendsFrameGroupInviteButton:SetWidth(60) FriendsFrameGroupInviteButton:SetPoint("TOP", FriendsFrameSendMessageButton, "BOTTOM", -32, -5) batchinvite = CreateFrame("Button", nil, FriendsFrameGroupInviteButton, "UIPanelButtonTemplate") batchinvite:SetWidth(64) batchinvite:SetHeight(21) batchinvite:SetPoint("LEFT", FriendsFrameGroupInviteButton, "RIGHT", 0, 0) batchinvite:SetText("全邀") batchinvite:SetScript( "OnEnter", function() GameTooltip_AddNewbieTip("邀请全部好友进组", 1.0, 1.0, 1.0) GameTooltip:Show() end ) batchinvite:SetScript( "OnLeave", function() GameTooltip:Hide() end ) batchinvite:SetScript( "OnUpdate", function() if GetNumFriends() < 1 then this:Disable() else this:Enable() end end ) batchinvite:SetScript( "OnClick", function() for i = 1, GetNumFriends() do name = GetFriendInfo(i) InviteByName(name) end end ) WhoFrameAddFriendButton:SetText("添加") WhoFrameAddFriendButton:SetWidth(60) WhoFrameAddFriendButton:SetPoint("RIGHT", WhoFrameGroupInviteButton, "LEFT", -59, 0) batchadd = CreateFrame("Button", nil, WhoFrameAddFriendButton, "UIPanelButtonTemplate") batchadd:SetWidth(60) batchadd:SetHeight(21) batchadd:SetPoint("LEFT", WhoFrameAddFriendButton, "RIGHT", 0, 0) batchadd:SetText("全加") batchadd:SetScript( "OnEnter", function() GameTooltip_AddNewbieTip("添加所有查询到的玩家为好友", 1.0, 1.0, 1.0) GameTooltip:Show() end ) batchadd:SetScript( "OnLeave", function() GameTooltip:Hide() end ) batchadd:SetScript( "OnUpdate", function() if GetNumWhoResults() < 1 then this:Disable() else this:Enable() end end ) batchadd:SetScript( "OnClick", function() for i = 1, GetNumWhoResults() do name = GetWhoInfo(i) AddFriend(name) end end ) WhoFrameGroupInviteButton:SetWidth(60) WhoFrameGroupInviteButton:SetText("邀请") WhoFrameGroupInviteButton:ClearAllPoints() WhoFrameGroupInviteButton:SetPoint("BOTTOMLEFT", WhoFrameGroupInviteButton:GetParent(), "BOTTOMLEFT", 220, 82) batchinvite2 = CreateFrame("Button", nil, WhoFrameGroupInviteButton, "UIPanelButtonTemplate") batchinvite2:SetWidth(64) batchinvite2:SetHeight(21) batchinvite2:SetPoint("LEFT", WhoFrameGroupInviteButton, "RIGHT", 0, 0) batchinvite2:SetText("全邀") batchinvite2:SetScript( "OnEnter", function() GameTooltip_AddNewbieTip("邀请所有查询到的玩家进组", 1.0, 1.0, 1.0) GameTooltip:Show() end ) batchinvite2:SetScript( "OnLeave", function() GameTooltip:Hide() end ) batchinvite2:SetScript( "OnUpdate", function() if GetNumWhoResults() < 1 then this:Disable() else this:Enable() end end ) batchinvite2:SetScript( "OnClick", function() for i = 1, GetNumWhoResults() do name = GetWhoInfo(i) InviteByName(name) end end ) for i = 1, 10 do getglobal("FriendsFrameFriendButton" .. i):SetScript( "OnDoubleClick", function() local name = GetFriendInfo(this:GetID()) if not IsControlKeyDown() and not IsAltKeyDown() then ChatFrame_SendTell(name) elseif IsControlKeyDown() and not IsAltKeyDown() then InviteByName(name) end end ) end for i = 1, 17 do getglobal("WhoFrameButton" .. i):SetScript( "OnDoubleClick", function() local name = getglobal("WhoFrameButton" .. this:GetID() .. "Name"):GetText() if not IsControlKeyDown() and not IsAltKeyDown() then ChatFrame_SendTell(name) elseif IsControlKeyDown() and not IsAltKeyDown() then InviteByName(name) elseif not IsControlKeyDown() and IsAltKeyDown() then AddFriend(name) end end ) end for i = 1, 13 do getglobal("GuildFrameButton" .. i):SetScript( "OnDoubleClick", function() name = getglobal("GuildFrameButton" .. this:GetID() .. "Name"):GetText() if not IsControlKeyDown() and not IsAltKeyDown() then ChatFrame_SendTell(name) elseif IsControlKeyDown() and not IsAltKeyDown() then InviteByName(name) elseif not IsControlKeyDown() and IsAltKeyDown() then AddFriend(name) end end ) end getglobal("TargetFrame"):SetScript( "OnDoubleClick", function() name = UnitName("target") if not IsControlKeyDown() and not IsAltKeyDown() then ChatFrame_SendTell(name) elseif IsControlKeyDown() and not IsAltKeyDown() then InviteByName(name) elseif not IsControlKeyDown() and IsAltKeyDown() then AddFriend(name) end end ) for i = 1, 10 do getglobal("FriendsFrameFriendButton" .. i):SetScript( "OnEnter", function() GameTooltip_AddNewbieTip("操作说明", 1.0, 1.0, 1.0, "双击左键私聊选中好友\nCtrl+双击左键邀请选中好友", 1) GameTooltip:Show() end ) end for i = 1, 10 do getglobal("FriendsFrameFriendButton" .. i):SetScript( "OnLeave", function() GameTooltip:Hide() end ) end for i = 1, 17 do getglobal("WhoFrameButton" .. i):SetScript( "OnEnter", function() GameTooltip_AddNewbieTip("操作说明", 1.0, 1.0, 1.0, "双击左键私聊选中玩家\nCtrl+双击左键邀请选中玩家\nAlt+左键双击将选中玩家加为好友", 1) GameTooltip:Show() end ) end for i = 1, 17 do getglobal("WhoFrameButton" .. i):SetScript( "OnLeave", function() GameTooltip:Hide() end ) end for i = 1, 13 do getglobal("GuildFrameButton" .. i):SetScript( "OnEnter", function() GameTooltip_AddNewbieTip("操作说明", 1.0, 1.0, 1.0, "双击左键私聊选中公会成员\nCtrl+双击左键邀请选中公会成员\nAlt+左键双击将选中公会玩家加为好友", 1) GameTooltip:Show() end ) end for i = 1, 13 do getglobal("GuildFrameButton" .. i):SetScript( "OnLeave", function() GameTooltip:Hide() end ) end StaticPopupDialogs["InviteText"] = { text = "编辑自动进组关键词", button1 = "保存", button2 = "取消", hasEditBox = 1, maxLetters = 12, OnAccept = function() local editBox = getglobal(this:GetParent():GetName() .. "EditBox") if editBox:GetText() ~= "" or not editBox:GetText() then BFSocial.intext = editBox:GetText() end end, OnShow = function() getglobal(this:GetName() .. "EditBox"):SetFocus() end, OnHide = function() getglobal(this:GetName() .. "EditBox"):SetText("") end, EditBoxOnEnterPressed = function() local editBox = getglobal(this:GetParent():GetName() .. "EditBox") if editBox:GetText() ~= "" or not editBox:GetText() then BFSocial.intext = editBox:GetText() end this:GetParent():Hide() end, EditBoxOnEscapePressed = function() this:GetParent():Hide() end, timeout = 0 } local f = CreateFrame("Frame", "InviteTextFrame", FriendsFrameAddFriendButton) f:SetWidth(250) f:SetHeight(280) f:SetBackdrop( { bgFile = "Interface\\Tooltips\\UI-Tooltip-Background", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", tile = true, tileSize = 16, edgeSize = 16, insets = {left = 5, right = 5, top = 5, bottom = 5} } ) f:SetBackdropColor(.01, .01, .01, .91) f:EnableMouse(true) f:Hide() f:SetScript( "OnUpdate", function() if FriendsFrame:IsShown() then f:SetPoint("TOPRIGHT", FriendsFrame, "TOPRIGHT", 212, -12) else f:Hide() end end ) local f1 = CreateFrame("Frame", nil, f) f1:SetWidth(230) f1:SetHeight(25) f1:SetPoint("TOP", f, "TOP", 0, -10) f1:SetBackdrop( { bgFile = "Interface\\Tooltips\\UI-Tooltip-Background", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", tile = true, tileSize = 16, edgeSize = 16, insets = {left = 5, right = 5, top = 5, bottom = 5} } ) f1:SetBackdropBorderColor(0.4, 0.4, 0.4) f1:SetBackdropColor(0.1, 0.1, 0.1) local font1 = f1:CreateFontString(nil, "OVERLAY") font1:SetFont(STANDARD_TEXT_FONT, 15, "NONE") font1:SetPoint("CENTER", f1, "CENTER", 0, 0) local button1 = CreateFrame("Button", nil, f1, "UIPanelButtonTemplate") button1:SetPoint("TOPLEFT", f1, "BOTTOMLEFT", 0, 0) button1:SetWidth(180) button1:SetHeight(25) button1:SetScript( "OnClick", function() StaticPopup_Show("InviteText") end ) local f2 = CreateFrame("Frame", nil, f) f2:SetWidth(230) f2:SetHeight(40) f2:SetPoint("TOPLEFT", button1, "BOTTOMLEFT", 0, 0) f2:SetBackdrop( { bgFile = "Interface\\Tooltips\\UI-Tooltip-Background", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", tile = true, tileSize = 16, edgeSize = 16, insets = {left = 5, right = 5, top = 5, bottom = 5} } ) f2:SetBackdropBorderColor(0.4, 0.4, 0.4) f2:SetBackdropColor(0.5, 0.5, 0.5) local font2 = f2:CreateFontString(nil, "OVERLAY") font2:SetFont(STANDARD_TEXT_FONT, 15, "NONE") font2:SetPoint("CENTER", f2, "CENTER", 0, 0) local slider1 = CreateFrame("Slider", "inviteslider", f2, "OptionsSliderTemplate") slider1:SetMinMaxValues(0, 1) slider1:SetValueStep(1) slider1:SetWidth(150) slider1:SetHeight(20) slider1:SetPoint("TOP", f2, "BOTTOM", 0, 0) getglobal(slider1:GetName() .. "Low"):SetText("关闭") getglobal(slider1:GetName() .. "High"):SetText("开启") local function ValueChanged() BFSocial.intextslider = this:GetValue() end slider1:SetScript("OnValueChanged", ValueChanged) slider1:SetScript( "OnShow", function() if BFSocial.intextslider == 0 then slider1:SetValue(0) else slider1:SetValue(1) end end ) local button2 = CreateFrame("Button", nil, f, "UIPanelButtonTemplate") button2:SetPoint("LEFT", button1, "RIGHT", 0, 0) button2:SetWidth(50) button2:SetHeight(25) button2:SetText("清空") button2:SetScript( "OnClick", function() BFSocial.intext = "" slider1:SetValue(0) BFSocial.intextslider = 0 end ) f1:SetScript( "OnUpdate", function() if BFSocial.intext == "" or not BFSocial.intext then button1:SetText("添加自动进组关键词") font1:SetText("密语自动进组:当前不可用") slider1:Hide() else button1:SetText("编辑自动进组关键词") font1:SetText("密语自动进组") slider1:Show() end font2:SetText(BFSocial.intext) end ) local extendbutton = CreateFrame("Button", nil, FriendsFrameAddFriendButton, "UIPanelButtonTemplate") extendbutton:SetPoint("TOPRIGHT", FriendsFrame, "TOPRIGHT", -40, -40) extendbutton:SetWidth(100) extendbutton:SetHeight(30) extendbutton:SetText("功能扩展>>") extendbutton:SetScript( "OnClick", function() if f:IsShown() then f:Hide() extendbutton:SetText("功能扩展>>") else f:Show() extendbutton:SetText("功能扩展<<") end end ) local f3 = CreateFrame("Frame", nil, f) f3:SetWidth(230) f3:SetHeight(25) f3:SetPoint("TOP", slider1, "BOTTOM", 0, -20) f3:SetBackdrop( { bgFile = "Interface\\Tooltips\\UI-Tooltip-Background", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", tile = true, tileSize = 16, edgeSize = 16, insets = {left = 5, right = 5, top = 5, bottom = 5} } ) f3:SetBackdropBorderColor(0.4, 0.4, 0.4) f3:SetBackdropColor(0.1, 0.1, 0.1) local font3 = f3:CreateFontString(nil, "OVERLAY") font3:SetFont(STANDARD_TEXT_FONT, 15, "NONE") font3:SetPoint("CENTER", f3, "CENTER", 0, 0) font3:SetText("自动接受组队邀请") local slider2 = CreateFrame("Slider", " acceptslider", f, "OptionsSliderTemplate") slider2:SetMinMaxValues(0, 1) slider2:SetValueStep(1) slider2:SetWidth(150) slider2:SetHeight(20) slider2:SetPoint("TOP", f3, "BOTTOM", 0, 0) getglobal(slider2:GetName() .. "Low"):SetText("关闭") getglobal(slider2:GetName() .. "High"):SetText("开启") local function acceptValueChanged() BFSocial.acceptslider = this:GetValue() end slider2:SetScript("OnValueChanged", acceptValueChanged) slider2:SetScript( "OnShow", function() if BFSocial.acceptslider == 0 then slider2:SetValue(0) else slider2:SetValue(1) end end ) f:RegisterEvent("CHAT_MSG_WHISPER") f:RegisterEvent("PARTY_INVITE_REQUEST") function f:CHAT_MSG_WHISPER() if BFSocial.intextslider == 1 and BFSocial.intext ~= "" and BFSocial.intext then if string.find(arg1, BFSocial.intext) then InviteByName(arg2) end end end function f:PARTY_INVITE_REQUEST() if BFSocial.acceptslider == 1 then if UnitIsDeadOrGhost("player") == 1 then UIErrorsFrame:AddMessage("|CFFFF0066人物死亡 >>>>>自动接受组队<<<<<无效") else for i = 1, STATICPOPUP_NUMDIALOGS do local f = getglobal("StaticPopup" .. i) if f:IsShown() and f.which == "PARTY_INVITE" then getglobal("StaticPopup" .. i .. "Button1"):Click() end end end end end local f4 = CreateFrame("Frame", nil, f) f4:SetWidth(230) f4:SetHeight(25) f4:SetPoint("TOP", slider2, "BOTTOM", 0, -20) f4:SetBackdrop( { bgFile = "Interface\\Tooltips\\UI-Tooltip-Background", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", tile = true, tileSize = 16, edgeSize = 16, insets = {left = 5, right = 5, top = 5, bottom = 5} } ) f4:SetBackdropBorderColor(0.4, 0.4, 0.4) f4:SetBackdropColor(0.1, 0.1, 0.1) local font4 = f4:CreateFontString(nil, "OVERLAY") font4:SetFont(STANDARD_TEXT_FONT, 15, "NONE") font4:SetPoint("CENTER", f4, "CENTER", 0, 0) font4:SetText("小队满员时自动转化为团队") local slider3 = CreateFrame("Slider", "convertoraid", f, "OptionsSliderTemplate") slider3:SetMinMaxValues(0, 1) slider3:SetValueStep(1) slider3:SetWidth(150) slider3:SetHeight(20) slider3:SetPoint("TOP", f4, "BOTTOM", 0, 0) getglobal(slider3:GetName() .. "Low"):SetText("关闭") getglobal(slider3:GetName() .. "High"):SetText("开启") local function raidValueChanged() BFSocial.convertoraid = this:GetValue() end slider3:SetScript("OnValueChanged", raidValueChanged) slider3:SetScript( "OnShow", function() if BFSocial.convertoraid == 0 then slider3:SetValue(0) else slider3:SetValue(1) end end ) f:RegisterEvent("PARTY_MEMBERS_CHANGED") function f:PARTY_MEMBERS_CHANGED() if BFSocial.convertoraid == 1 then if UnitIsPartyLeader("player") and GetNumPartyMembers() == 4 and GetNumRaidMembers() == 0 then f:RegisterEvent("PARTY_LEADER_CHANGED") else f:UnregisterEvent("PARTY_LEADER_CHANGED") end end end function f:PARTY_LEADER_CHANGED() ConvertToRaid() end f:SetScript( "OnEvent", function() if f[event] then f[event]() end end )
end

-- 施法条倒计时
do
local function CastingBarTime_toString(end_time) return string.format(" (%.1fs)", end_time - GetTime()); end local f = CreateFrame("frame", "CastingBarTimeFrame", CastingBarFrame) f:RegisterEvent("SPELLCAST_START") f:RegisterEvent("SPELLCAST_CHANNEL_START") f.SpellName = ""; f:SetScript("OnEvent", function() if (event == "SPELLCAST_START") then f.SpellName = arg1; elseif (event == "SPELLCAST_CHANNEL_START") then f.SpellName = arg2; end end) local function CastingBarFrameOnUpdate() if (CastingBarFrame.casting) then CastingBarText:SetText(f.SpellName .. CastingBarTime_toString( CastingBarFrame.maxValue)); elseif (CastingBarFrame.channeling) then CastingBarText:SetText(f.SpellName .. CastingBarTime_toString( CastingBarFrame.endTime)); end end local fa = CreateFrame("frame") ModManagement_RegisterCheckBox("InfoEnhancement", "施法条倒计时", nil, "施法条倒计时", 1, function(arg) if arg == 1 then fa:SetScript("OnUpdate", CastingBarFrameOnUpdate) else fa:SetScript("OnUpdate", nil) end end)
end

end

-- 鼠标信息提示框美化
function BigFace_RegisterTooltipEnhancement()
local rgbhex = function(r, g, b, a) local _r, _g, _b, _a; if type(r) == "table" then if r.r then _r, _g, _b, _a = r.r, r.g, r.b, (r.a or 1) elseif table.getn(r) >= 3 then _r, _g, _b, _a = r[1], r[2], r[3], (r[4] or 1) end elseif tonumber(r) then _r, _g, _b, _a = r, g, b, (a or 1) end if _r and _g and _b and _a then _r = _r + 0 > 1 and 1 or _r + 0 _g = _g + 0 > 1 and 1 or _g + 0 _b = _b + 0 > 1 and 1 or _b + 0 _a = _a + 0 > 1 and 1 or _a + 0 return string.format("|c%02x%02x%02x%02x", _a * 255, _r * 255, _g * 255, _b * 255) end return "" end local backdrop = { edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", tile = true, tileSize = 8, edgeSize = 12, insets = {left = 3, right = 3, top = 3, bottom = 3} } local units = { "mouseover", "player", "pet", "target", "party", "partypet", "raid", "raidpet" } local current_unit = "none" local function GetUnit() current_unit = "none" for i, unit in pairs(units) do if unit == "party" or unit == "partypet" then for i = 1, 4 do if UnitExists(unit .. i) and (UnitName(unit .. i) == GameTooltipTextLeft1:GetText() or UnitPVPName(unit .. i) == GameTooltipTextLeft1:GetText()) then current_unit = unit .. i return current_unit end end elseif unit == "raid" or unit == "raidpet" then for i = 1, 40 do if UnitExists(unit .. i) and (UnitName(unit .. i) == GameTooltipTextLeft1:GetText() or UnitPVPName(unit .. i) == GameTooltipTextLeft1:GetText()) then current_unit = unit .. i return current_unit end end else if UnitExists(unit) and (UnitName(unit) == GameTooltipTextLeft1:GetText() or UnitPVPName(unit) == GameTooltipTextLeft1:GetText()) then current_unit = unit return current_unit end end end return current_unit end local function UpdateTooltip() local unit = GetUnit() if unit == "none" then return end local pvpname = UnitPVPName(unit) local name = UnitName(unit) local target = UnitName(unit .. "target") local _, targetClass = UnitClass(unit .. "target") local targetReaction = UnitReaction("player", unit .. "target") local _, class = UnitClass(unit) local guild, rankstr, rankid = GetGuildInfo(unit) local reaction = UnitReaction(unit, "player") local pvptitle = gsub(pvpname or name, " " .. name, "", 1) if name then if UnitIsPlayer(unit) and class then local color = RAID_CLASS_COLORS[class] GameTooltipStatusBar:SetStatusBarColor_orig(color.r, color.g, color.b) if color and color.r then GameTooltipTextLeft1:SetText( rgbhex(color.r, color.g, color.b, color.a) .. name) else GameTooltipTextLeft1:SetText("|cff999999" .. name) end elseif reaction then local color = UnitReactionColor[reaction] GameTooltipStatusBar:SetStatusBarColor_orig(color.r, color.g, color.b) end if pvptitle ~= name then GameTooltip:AppendText(" |cff666666[" .. pvptitle .. "]|r") end end GameTooltip:Show() end ModManagement_RegisterCheckBox("zTip", "鼠标信息提示框美化", nil, "鼠标信息提示框美化", 1, function(arg) if arg == 1 then if GameTooltipStatusBar.SetStatusBarColor_orig then return end GameTooltipStatusBar:SetHeight(15) GameTooltipStatusBar:ClearAllPoints() GameTooltipStatusBar:SetPoint("BOTTOMLEFT", GameTooltip, "TOPLEFT", 4, 2) GameTooltipStatusBar:SetPoint("BOTTOMRIGHT", GameTooltip, "TOPRIGHT", -4, 2) GameTooltipStatusBar.bg = GameTooltipStatusBar:CreateTexture(nil, "BACKGROUND") GameTooltipStatusBar.bg:SetTexture( "Interface\\TARGETINGFRAME\\UI-StatusBar") GameTooltipStatusBar.bg:SetVertexColor(.1, .1, 0, .8) GameTooltipStatusBar.bg:SetAllPoints(true) GameTooltipStatusBar.backdrop = CreateFrame("Frame", "GameTooltipStatusBarBackdrop", GameTooltipStatusBar) GameTooltipStatusBar.backdrop:SetPoint("TOPLEFT", GameTooltipStatusBar, "TOPLEFT", -3, 3) GameTooltipStatusBar.backdrop:SetPoint("BOTTOMRIGHT", GameTooltipStatusBar, "BOTTOMRIGHT", 3, -3) GameTooltipStatusBar.backdrop:SetBackdrop(backdrop) GameTooltipStatusBar.backdrop:SetBackdropBorderColor(.8, .8, .8, 1) GameTooltipStatusBar.backdrop.health = GameTooltipStatusBar.backdrop:CreateFontString("Status", "DIALOG", "GameFontWhite") GameTooltipStatusBar.backdrop.health:SetFont(STANDARD_TEXT_FONT, 12, "OUTLINE") GameTooltipStatusBar.backdrop.health:SetPoint("CENTER", 0, 0) GameTooltipStatusBar.backdrop.health:SetNonSpaceWrap(false) GameTooltipStatusBar.SetStatusBarColor_orig = GameTooltipStatusBar.SetStatusBarColor GameTooltipStatusBar.SetStatusBarColor = function() return end local statusbar = CreateFrame('Frame', nil, GameTooltipStatusBar) statusbar:RegisterEvent("UPDATE_MOUSEOVER_UNIT") statusbar:SetScript("OnEvent", function() this.name = UnitName("mouseover") this.level = UnitLevel("mouseover") end) statusbar:SetScript("OnUpdate", function() local hp = GameTooltipStatusBar:GetValue() local _, hpmax = GameTooltipStatusBar:GetMinMaxValues() if hpmax > 0 then GameTooltipStatusBar.backdrop.health:SetText( string.format("%s%%", ceil(hp / hpmax * 100))) else GameTooltipStatusBar.backdrop.health:SetText("") end end) local details = CreateFrame("Frame", nil, GameTooltip) details:SetScript("OnShow", UpdateTooltip) elseif GameTooltipStatusBar.SetStatusBarColor_orig then BigFace_SetModVariable("zTip", "鼠标信息提示框美化", 0) ReloadUI() end end)
end
