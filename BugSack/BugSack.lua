local L = {

		["Show Current Error"] = "显示当前错误",
		["Show Session Errors"] = "显示本次连接错误",

		["Show sack"] = "显示BugSack",
		["Show errors in the sack."] = "在BugSack窗口中显示错误信息。",
		["Current error"] = "当前错误",
		["Show the current error."] = "显示当前错误。",
		["Current session"] = "本次连接",
		["Show errors from the current session."] = "显示本次连接错误。",
		["Previous session"] = "上次连接",
		["Show errors from the previous session."] = "显示上次连接错误。",
		["By session number"] = "连接编号",
		["Show errors by session number."] = "显示指定编号连接错误。",
		["All errors"] = "所有错误",
		["Show all errors."] = "显示所有错误。",

		["List errors"] = "列出错误",
		["List errors to the chat frame."] = "在聊天窗口中列出错误。",
		["List the current error."] = "列出当前错误",
		["List errors from the current session."] = "列出本次连接错误",
		["List errors from the previous session."] = "列出上次连接错误",
		["List errors by session number."] = "列出指定编号连接错误",
		["List all errors."] = "列出所有错误",

		["Auto popup"] = "自动弹出",
		["Toggle auto BugSack frame popup."] = "遇到错误自动弹出BugSack窗口。",
		["Chatframe output"] = "聊天窗口警报",
		["Print a warning to the chat frame when an error occurs."] = "遇到错误自动在聊天窗口显示一条警报。",
		["Errors to chatframe"] = "聊天窗口详细显示",
		["Print the full error message to the chat frame instead of just a warning."] = "遇到错误自动在聊天窗口输出错误信息。",
		["Mute"] = "静音",
		["Toggle an audible warning everytime an error occurs."] = "遇到错误时不发出音效。",
		["Save errors"] = "保存错误",
		["Toggle whether to save errors to your SavedVariables\\!BugGrabber.lua file."] = "在SavedVariables\\!BugGrabber.lua文件中保存错误信息。",
		["Limit"] = "错误条数限制",
		["Set the limit on the nr of errors saved."] = "设置保存错误的最大条数。",

		["Generate bug"] = "模拟错误",
		["Generate a fake bug for testing."] = "生成一个假的错误来对BugSack进行测试。",
		["Script bug"] = "脚本错误",
		["Generate a script bug."] = "生成一个脚本错误。",
		["Addon bug"] = "插件错误",
		["Generate an addon bug."] = "生成一个插件错误。",

		["Clear errors"] = "清除错误",
		["Clear out the errors database."] = "清除所有保存的错误。",

		["You have no errors, yay!"] = "未发现错误。",
		["List of errors:"] = "错误列表：",
		["An error has been generated."] = "生成了一条错误",
		["BugSack generated this fake error."] = "BugSack生成了这条假错误。",
		["All errors were wiped."] = "所有错误信息已被清除。",
		["An error has been recorded."] = "一条错误已被纪录。",
		["%d errors have been recorded."] = "%d 个错误已被记录。",

		[" (... more ...)"] = "(... 更多 ...)",
		["No errors found"] = "发现错误请联系作者:家雀 QQ:183855152|n",
		["Error %d of %d"] = "错误 %d / %d",
		[" (viewing last error)"] = " (查看最后一条错误)",
		[" (viewing session errors)"] = "   ",
		[" (viewing previous session errors)"] = " (查看上次连接错误)",
		[" (viewing all errors)"] = " (查看所有错误)",
		[" (viewing errors for session %d)"] = " (查看连接# %d 的错误)",

		["Click to open the BugSack frame with the last error."] = "点击打开BugSack窗口查看最近的错误。",
	}
BugSack = {}
function BugSack:Print(fmt, ...)
 DEFAULT_CHAT_FRAME:AddMessage(string.format(fmt, unpack(arg)))
end
function BugSack:GetErrors(which)
	local db = BugGrabber.GetDB()
	local cs = BugGrabberDB.session
	local errs = {}

	if not which or (type(which) ~= "string" and type(which) ~= "number") then
		return errs
	end

	if which == "current" then
		local current = table.getn(db)
		if current ~= 0 and db[current].session == cs then
			table.insert(errs, db[current])
		end
		return errs
	end

		for _, err in pairs(db) do
		if (which == "all")
		  or (which == "session" and cs == tonumber(err.session))
		  or (which == "previous" and cs - 1 == tonumber(err.session))
		  or (which == err.session) then
			table.insert(errs, err)
		end
	end
	return errs
end

function BugSack:GetAuto()
	return self.db.profile.auto
end

function BugSack:ToggleAuto()
	self.db.profile.auto = not self.db.profile.auto or nil
end

function BugSack:GetShowMsg()
	return self.db.profile.showmsg
end

function BugSack:ToggleShowMsg()
	self.db.profile.showmsg = not self.db.profile.showmsg or nil
end

function BugSack:GetChatFrame()
	return self.db.profile.chatframe
end

function BugSack:ToggleChatFrame()
	self.db.profile.chatframe = not self.db.profile.chatframe or nil
end

function BugSack:GetMute()
	return self.db.profile.mute
end

function BugSack:ToggleMute()
	self.db.profile.mute = not self.db.profile.mute
end

function BugSack:ShowCurrent()
	self:ShowFrame("current")
end

function BugSack:ShowSession()
	self:ShowFrame("session")
end

function BugSack:ShowPrevious()
    self:ShowFrame("previous")
end

function BugSack:ShowByNumber(n)
    self:ShowFrame(n)
end

function BugSack:ShowAll()
	self:ShowFrame("all")
end

function BugSack:ShowFrame(which, nr)
	self.which = which
	self.errs = self:GetErrors(which)
	self.max = table.getn(self.errs)

	if nr then
		self.cur = math.min(self.max, math.abs(nr))
	else
		self.cur = math.min(self.max, 1)
	end
	self:UpdateFrameText()

	BugSackFrame:Show()
end

function BugSack:UpdateFrameText()
	local caption

	if self.cur == 0 then
		self.str = L["You have no errors, yay!"]
		caption = L["No errors found"]
	else
		self.str = self:FormatError(self.errs[self.cur])
		caption = string.format(L["Error %d of %d"], self.cur, self.max)
	end

	if self.which == "current" then
		caption = caption .. L[" (viewing last error)"]
	elseif self.which == "session" then
		caption = caption .. L[" (viewing session errors)"]
	elseif self.which == "previous" then
		caption = caption .. L[" (viewing previous session errors)"]
	elseif self.which == "all" then
		caption = caption .. L[" (viewing all errors)"]
	else
		caption = caption .. string.format(L[" (viewing errors for session %d)"], self.which)
	end
	BugSackErrorText:SetText(caption)

	if string.len(self.str) > 4000 then
		self.str = string.sub(self.str, 1, 3950) .. L[" (... more ...)"]
	end
	BugSackFrameScrollText:SetText(self.str)

	if self.cur >= self.max then
		BugSackNextButton:Disable()
		BugSackLastButton:Disable()
	else
		BugSackNextButton:Enable()
		BugSackLastButton:Enable()
	end

	if self.cur <= 1 then
		BugSackPrevButton:Disable()
		BugSackFirstButton:Disable()
	else
		BugSackPrevButton:Enable()
		BugSackFirstButton:Enable()
	end
end

function BugSack:OnFirstClick()
	self.cur = math.min(self.max, 1)
	self:UpdateFrameText()
end

function BugSack:OnPrevClick()
	self.cur = self.cur - 1
	self:UpdateFrameText()
end

function BugSack:OnLastClick()
	self.cur = self.max
	self:UpdateFrameText()
end

function BugSack:OnNextClick()
	self.cur = self.cur + 1
	self:UpdateFrameText()
end

function BugSack:FormatError(err)
	if type(err) ~= "table" or not err.time or not err.session then
		if type(err) == "string" then
			return string.format("%q is not a valid BugGrabber error.", err)
		else
			return string.format("Tried to format an error of type %q, should be a table.", type(err))
		end
	end
	return string.format("|cff999999[%s-%d-x%d]|r: %s", err.time, err.session, err.counter, self:ColorError(err.message))
end

function BugSack:ColorError(err)
	local ret = err
	ret = string.gsub(ret, "|([^chHr])", "||%1") -- pipe char
	ret = string.gsub(ret, "|$", "||") -- pipe char
	ret = string.gsub(ret, ":(%d+): ", ":|cff00ff00%1|r: ") -- Line numbers
	ret = string.gsub(ret, "\n(.-):", "\n|cffeda55f%1|r:") -- Files
	ret = string.gsub(ret, "([`'\"])(.-)([`'\"])", "|cff8888ff%1%2%3|r") -- Quotes
	ret = string.gsub(ret, "^(.-):", "|cffeda55f%1|r:") -- First file after time and date
	return ret
end

function BugSack:Reset()
	BugGrabber.loadErrors = BugGrabber.loaded and nil or {}
	BugGrabber.errors = {}
	BugGrabberDB.errors = {}
	self:Print(L["All errors were wiped."])

	
end


function BugSack:OnError(err)
	if not self.db.profile.mute then
		PlaySound("igQuestFailed")
	end

	if self.db.profile.auto then
		self:ShowCurrent()
	end

	local num = 0
	for k in pairs(err) do num = num + 1 end
	if self.db.profile.chatframe and self.db.profile.showmsg and num == 1 then
		self:Print("%s", self:FormatError(err[1]))
	elseif self.db.profile.chatframe then
		if num > 1 then
			self:Print(string.format(L["%d errors have been recorded."], num))
		else
			self:Print(L["An error has been recorded."])
		end
	end

	
end


function BugSack:OnTextChanged()
	if not self.str then return end
	if this:GetText() ~= self.str then
		this:SetText(self.str)
	end
	local s = BugSackFrameScrollScrollBar
	this:GetParent():UpdateScrollChildRect()
	local _, m = s:GetMinMaxValues()
	if m > 0 and this.max ~= m then
		this.max = m
		s:SetValue(m)
	end
end


local pending = {}
local timer = CreateFrame("Frame")
timer:Hide()
local elapsed = 0
function BugSack:QueueError(err, added)
 if not self.db then return end
 if added then table.insert(pending,err); timer:Show() end
end
timer:SetScript("OnUpdate",function()
 elapsed=elapsed+arg1
 if elapsed<2 then return end
 elapsed=0
 timer:Hide()
 local batch=pending
 pending={}
 if table.getn(batch)>0 then BugSack:OnError(batch) end
end)

local init=CreateFrame("Frame")
init:RegisterEvent("PLAYER_LOGIN")
init:SetScript("OnEvent",function()
 init:UnregisterEvent("PLAYER_LOGIN")
 BugSackDB=BugSackDB or {}
 BugSackDB.profile=BugSackDB.profile or {}
 BugSack.db=BugSackDB
 local db=BugSackDB.profile
 local icon=BugSack_CreateMapButton("BugSack","Interface\\Icons\\INV_Misc_Bug_01","错误收集")
 BugSack_EnableMapPosition(icon,db,225)
 local box,option=BugSack_CreateMenu("BugSack",icon,"错误收集设置",db,350)
 option("auto","自动弹出", -45)
 option("chatframe","聊天窗口警报",-72)
 option("showmsg","聊天窗口详细显示",-99)
 option("mute","静音",-126)
 db.saveErrors=BugGrabber.GetSave()
 option("saveErrors","保存错误",-153,function() BugGrabber.ToggleSave() end)
 local function button(name,label,y,fn)
  local b=CreateFrame("Button","BugSackMenu"..name,box,"UIPanelButtonTemplate")
  b:SetWidth(200); b:SetHeight(24)
  b:SetPoint("TOPLEFT",box,"TOPLEFT",20,y)
  b:SetText(label); b:SetScript("OnClick",fn)
 end
 button("Previous","上次连接",-184,function() BugSack:ShowPrevious(); box:Hide() end)
 button("All","所有错误",-211,function() BugSack:ShowAll(); box:Hide() end)
 button("Reset","清除错误",-238,function() BugSack:Reset(); if BugSackFrame:IsShown() then BugSack:ShowSession() end end)
 local limit=CreateFrame("Slider","BugSackLimit",box,"OptionsSliderTemplate")
 limit:SetPoint("TOPLEFT",box,"TOPLEFT",25,-286)
 limit:SetWidth(190); limit:SetMinMaxValues(10,100); limit:SetValueStep(1)
 BugSackLimitLow:SetText("10"); BugSackLimitHigh:SetText("100")
 BugSackLimitText:SetText("错误条数限制")
 limit:SetValue(BugGrabber.GetLimit())
 limit:SetScript("OnValueChanged",function() BugGrabber.SetLimit(arg1); BugSackLimitText:SetText("错误条数限制: "..arg1) end)
 icon:RegisterForClicks("LeftButtonUp","RightButtonUp")
 icon:SetScript("OnClick",function()
  if arg1=="RightButton" then if box:IsShown() then box:Hide() else box:Show() end
  else box:Hide(); if BugSackFrame:IsShown() then BugSackFrame:Hide() else BugSack:ShowSession() end end
 end)
 icon:SetScript("OnEnter",function()
  GameTooltip:SetOwner(icon,"ANCHOR_LEFT")
  GameTooltip:SetText("错误收集")
  local errs=BugSack:GetErrors("session")
  local total=0
  for _,e in ipairs(errs) do total=total+(e.counter or 1) end
  GameTooltip:AddLine("本次错误: "..table.getn(errs).."/"..total,1,1,1)
  GameTooltip:AddLine("左键查看，右键设置",1,1,1)
  GameTooltip:Show()
 end)
 BugSackNextButton:SetText("下一个")
 BugSackLastButton:SetText("最后")
 BugSackPrevButton:SetText("上一个")
 BugSackFirstButton:SetText("最初")
end)
