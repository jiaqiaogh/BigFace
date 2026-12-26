
assert(BigWigs, "BigWigs not found!")

------------------------------
--      Are you local?      --
------------------------------

local L = BigWigsNative.Locale:new("BigWigsOptions")

----------------------------
--      Localization      --
----------------------------

L:RegisterTranslations("zhCN", function() return {
	["|cff00ff00Module running|r"] = "|cff00ff00模块运行|r",
	["|cffeda55fClick|r to reset all running modules. |cffeda55fCtrl+Click|r to force reboot for everyone (Requires assistant or higher). |cffeda55fAlt+Click|r to disable them. |cffeda55fCtrl+Alt+Click|r to disable Big Wigs completely."] = "|cffeda55f点击|r 重置所有模块. |cffeda55fCtrl+点击|r 强制重新启动 (需要L或A). |cffeda55fAlt+点击|r 禁用. |cffeda55fCtrl+Alt+点击|r 完全禁用 Big Wigs.",
	["|cffeda55fClick|r to enable."] = "|cffeda55f点击|r 开启.",
	["Big Wigs is currently disabled."] = "Big Wigs 当前被禁用.",
	["Active boss modules"] = "激活的Boss模块",
	["hidden"] = "隐藏",
	["shown"] = "显示",
	["minimap"] = "迷你地图",
	["Minimap"] = "迷你地图",
	["Toggle the minimap button."] = "切换小地图按钮.",
	["All running modules have been reset."] = "所有运行模块已重置.",
	["All running modules have been rebooted for all raid members."] = "所有运行的模块已经为团队成员重新启动.",
	["All running modules have been disabled."] = "所有运行模块已被禁用.",
	["%s reset."] = "%s 重置.",
	["%s disabled."] = "%s 禁用.",
	["%s icon is now %s."] = "%s 图标现在是 %s.",
	["You need to be an assistant or raid leader to use this function."] = "使用此功能要有A或RAID领导人.",
} end)

L:RegisterTranslations("deDE", function() return {
	["|cff00ff00Module running|r"] = "|cff00ff00Modul aktiviert|r",
	["|cffeda55fClick|r to reset all running modules. |cffeda55fCtrl+Click|r to force reboot for everyone (Requires assistant or higher). |cffeda55fAlt+Click|r to disable them. |cffeda55fCtrl+Alt+Click|r to disable Big Wigs completely."] = "|cffeda55fKlicken|r, um alle laufenden Module zurückzusetzen. |cffeda55fStrg+Klick|r um Reset für jedermann zu erzwingen (Benötigt Assistent oder höher). |cffeda55fAlt+Klick|r um alle laufenden Module zu beenden. |cffeda55fStrg+Shift+Klick|r um BigWigs komplett zu beenden.",
	["|cffeda55fClick|r to enable."] = "|cffeda55fKlicken|r um zu aktivieren.",
	["Big Wigs is currently disabled."] = "Big Wigs ist momentan deaktiviert.",
	["Active boss modules"] = "Aktive Boss Module",
	["hidden"] = "versteckt",
	["shown"] = "angezeigt",
	-- ["minimap"] = true,
	["Minimap"] = "Minimap",
	["Toggle the minimap button."] = "Minimap Button anzeigen.",
	["All running modules have been reset."] = "Alle laufenden Module wurden zurückgesetzt.",
	["All running modules have been rebooted for all raid members."] = "Alle laufenden Module wurden für alle Schlachtzugsmitglieder neu gestartet.",
	["All running modules have been disabled."] = "Alle laufenden Module wurden beendet.",
	["%s reset."] = "%s zurückgesetzt.",
	["%s disabled."] = "%s beendet.",
	["%s icon is now %s."] = "%s Icon ist jetzt %s.",
	["You need to be an assistant or raid leader to use this function."] = "Du musst Schlachtzugsleiter oder Assistent sein, um diese Funktion zu benutzen.",
} end)

----------------------------------
--      Module Declaration      --
----------------------------------

local deuce = {core=BigWigs}
BigWigsOptions = BigWigsNative.Options
function BigWigsOptions:ModuleAction(module)
	if IsAltKeyDown() then
		deuce.core:DisableModule(module.name)
		self:Print(string.format(L["%s disabled."], module:ToString()))
	else
		deuce.core:BigWigs_RebootModule(module:ToString())
		self:Print(string.format(L["%s reset."], module:ToString()))
	end
	self:UpdateTooltip()
end

function BigWigsOptions:OnClick()
	if BigWigs:IsActive() then
		if IsAltKeyDown() then
			if IsControlKeyDown() then
				BigWigs:ToggleActive(false)
				self:UpdateTooltip()
			else
				for name, module in deuce.core:IterateModules() do
					if module:IsBossModule() and deuce.core:IsModuleActive(module) then
						deuce.core:DisableModule(module.name)
					end
				end
				self:Print(L["All running modules have been disabled."])
			end
		elseif IsControlKeyDown() then
			for name, module in deuce.core:IterateModules() do
				if module:IsBossModule() and deuce.core:IsModuleActive(module) then
					if (IsRaidLeader() or IsRaidOfficer()) then
						deuce.core:TriggerEvent("BigWigs_SendSync", "RebootModule "..tostring(module))
					end
				end
			end
			if (IsRaidLeader() or IsRaidOfficer()) then
				self:Print(L["All running modules have been rebooted for all raid members."])
			else
				self:Print(L["You need to be an assistant or raid leader to use this function."])
			end
		else
			for name, module in deuce.core:IterateModules() do
				if module:IsBossModule() and deuce.core:IsModuleActive(module) then
					deuce.core:BigWigs_RebootModule(name)
				end
			end
			self:Print(L["All running modules have been reset."])
		end
	else
		BigWigs:ToggleActive(true)
	end

	self:UpdateTooltip()
end


-- Native frames keep each parent menu open while the pointer crosses to a child.
local N=BigWigsNative
local menu=N.Menu
local shield,button,editor
local panelsByLevel={}
local function read(v)
    if type(v)=="function" then return v() end
    return v
end
local function edit(option)
    if not editor then
        editor=CreateFrame("Frame","BigWigsNativeInput",UIParent)
        editor:SetWidth(360)
        editor:SetHeight(136)
        editor:SetPoint("CENTER",UIParent,"CENTER",0,80)
        editor:SetFrameStrata("DIALOG")
        editor:SetBackdrop({bgFile="Interface\\DialogFrame\\UI-DialogBox-Background",edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",edgeSize=14})
        editor.title=editor:CreateFontString(nil,"OVERLAY","GameFontNormal")
        editor.title:SetPoint("TOP",editor,"TOP",0,-15)
        local box=CreateFrame("EditBox","BigWigsMenuValue",editor,"InputBoxTemplate")
        editor.box=box
        box:SetPoint("CENTER",editor,"CENTER",0,5)
        box:SetWidth(300)
        box:SetHeight(26)
        box:SetMaxLetters(150)
        local function submit()
            local o=editor.option
            local v=box:GetText()
            if v=="" or read(o.disabled) then return end
            if o.type=="range" then
                v=tonumber(v)
                if not v or v<o.min or v>o.max then return end
                if o.step then v=math.min(o.max,o.min+math.floor((v-o.min)/o.step+.5)*o.step) end
            elseif o.usage and (o==BigWigsPulltimer.menuOptions.args.start) then
                if not tonumber(v) or tonumber(v)<0 or tonumber(v)>63 or math.floor(tonumber(v))~=tonumber(v) then return end
            elseif o.customBar and not string.find(v,"^%d+%s+%S") then return end
            editor:Hide()
            o.set(v)
        end
        local function cancel() editor:Hide() end
        box:SetScript("OnEscapePressed",cancel)
        box:SetScript("OnEnterPressed",submit)
        for i,text in ipairs({ACCEPT,CANCEL}) do
            local b=CreateFrame("Button",nil,editor,"UIPanelButtonTemplate")
            b:SetWidth(100)
            b:SetHeight(24)
            b:SetPoint("BOTTOM",editor,"BOTTOM",i==1 and -56 or 56,15)
            b:SetText(text)
            b:SetScript("OnClick",i==1 and submit or cancel)
        end
        table.insert(UISpecialFrames,editor:GetName())
    end
    editor.option=option
    local hint=option.usage or ""
    if option.type=="range" then hint=option.min.." - "..option.max end
    editor.title:SetText(option.name.."  "..hint)
    editor:Show()
    editor.box:SetText(tostring(read(option.get) or ""))
    editor.box:SetFocus()
    editor.box:HighlightText()
end
local function pick(o)
    local r,g,b,a=o.get()
    local p=ColorPickerFrame
    p:Hide()
    p.hasOpacity=o.hasAlpha
    p.opacity=1-(a or 1)
    p.func=nil
    p.opacityFunc=nil
    p:SetColorRGB(r,g,b)
    local function change()
        local x,y,z=p:GetColorRGB()
        o.set(x,y,z,1-OpacitySliderFrame:GetValue())
    end
    p.func=change
    p.opacityFunc=change
    p.cancelFunc=function() o.set(r,g,b,a) end
    p:Show()
end
local draw
local function hideFrom(level)
    for i=level,table.getn(panelsByLevel) do
        local p=panelsByLevel[i]
        p:Hide()
        p.source=nil
    end
end
function menu:Close()
    GameTooltip:Hide()
    hideFrom(1)
    shield:Hide()
end
local function getPanel(level)
    if panelsByLevel[level] then return panelsByLevel[level] end
    local p=CreateFrame("Frame",nil,shield)
    p:SetFrameLevel(shield:GetFrameLevel()+level*3)
    p:EnableMouse(true)
    p:SetBackdrop({bgFile="Interface\\Tooltips\\UI-Tooltip-Background",
        edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",edgeSize=14,
        insets={left=3,right=3,top=3,bottom=3}})
    p:SetBackdropColor(.04,.04,.06,.97)
    p.rows={}
    p.level=level
    panelsByLevel[level]=p
    return p
end
local function expand(b)
    local p=b.panel
    if b.disabled or not b.child then return end
    local child=panelsByLevel[p.level+1]
    if child and child:IsShown() and child.source==b then return end
    GameTooltip:Hide()
    draw(p.level+1,b.child,1,b)
end
local function makeRow(p,index)
    local b=CreateFrame("Button",nil,p)
    b.panel=p
    b:SetHeight(21)
    b:SetPoint("TOPLEFT",p,"TOPLEFT",6,-7-(index-1)*21)
    b:SetPoint("TOPRIGHT",p,"TOPRIGHT",-6,-7-(index-1)*21)
    b:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight")
    b.label=b:CreateFontString(nil,"OVERLAY","GameFontHighlight")
    b.label:SetPoint("LEFT",b,"LEFT",19,0)
    b.check=b:CreateTexture(nil,"OVERLAY")
    b.check:SetTexture("Interface\\Buttons\\UI-CheckBox-Check")
    b.check:SetWidth(20)
    b.check:SetHeight(20)
    b.check:SetPoint("LEFT",b,"LEFT",0,0)
    b.arrow=b:CreateFontString(nil,"OVERLAY","GameFontNormal")
    b.arrow:SetPoint("RIGHT",b,"RIGHT",-3,0)
    b:SetScript("OnEnter",function()
        if b.child and not b.disabled then
            local nextPanel=panelsByLevel[p.level+1]
            if nextPanel and nextPanel:IsShown() then
                b.switchAt=GetTime()+.22
            else expand(b) end
        elseif b.desc and not (panelsByLevel[p.level+1] and panelsByLevel[p.level+1]:IsShown()) then
            GameTooltip:SetOwner(b,"ANCHOR_RIGHT")
            GameTooltip:SetText(b.text)
            GameTooltip:AddLine(b.desc,1,.82,0,1)
            GameTooltip:Show()
        end
    end)
    b:SetScript("OnLeave",function() b.switchAt=nil GameTooltip:Hide() end)
    b:SetScript("OnClick",function()
        if b.disabled then return end
        if b.child then expand(b)
        elseif b.page then draw(p.level,p.group,b.page,p.source)
        elseif b.action then
            local fn=b.action
            menu:Close()
            fn()
        end
    end)
    p.rows[index]=b
    return b
end
local function add(p,text,fn,checked,disabled,desc,title,child,page)
    p.count=p.count+1
    local b=p.rows[p.count] or makeRow(p,p.count)
    b.text,b.action,b.disabled,b.desc,b.child,b.page=text,fn,disabled,desc,child,page
    b.switchAt=nil
    b.label:SetText(text)
    if title then b.label:SetTextColor(1,.82,0)
    elseif disabled then b.label:SetTextColor(.5,.5,.5)
    else b.label:SetTextColor(1,1,1) end
    if checked then b.check:Show() else b.check:Hide() end
    b.arrow:SetText(child and ">" or "")
    p.width=math.max(p.width,b.label:GetStringWidth()+58)
    b:Show()
end
local function order(o)
    local n=o.order or 1000
    if n<0 then return 10000+n end
    return n
end
local function choose(o,value)
    return function() o.set(value) end
end
local function row(p,o,key)
    local text=read(o.name) or key
    local action,checked,child
    if o.type=="group" then
        child=o
    elseif o.type=="toggle" then
        checked=read(o.get) or false
        action=function() o.set(not read(o.get)) end
    elseif o.type=="execute" then
        action=function()
            if type(o.func)=="string" then o.handler[o.func](o.handler) else o.func() end
        end
    elseif o.type=="color" then
        local r,g,b=o.get()
        text=string.format("|cff%02x%02x%02x",math.floor(r*255),math.floor(g*255),math.floor(b*255))..text.."|r"
        action=function() pick(o) end
    elseif o.type=="text" and type(o.validate)=="table" then
        local choices={}
        for i,v in pairs(o.validate) do
            local value=v
            choices[i]={name=v,type="toggle",order=tonumber(i),get=function() return read(o.get)==value end,set=choose(o,value)}
        end
        child={name=o.name,args=choices}
    elseif o.type=="range" or o.type=="text" then
        if o.get then text=text.."  "..tostring(read(o.get)) end
        action=function() edit(o) end
    end
    add(p,text,action,checked,read(o.disabled),read(o.desc),o.type=="header",child)
end
draw=function(level,group,page,source)
    hideFrom(level+1)
    local current=getPanel(level)
    current.group,current.source,current.count,current.width=group,source,0,165
    current:Show()
    local list={}
    for k,o in pairs(current.group.args) do
        if not read(o.hidden) and (o.type~="header" or (o.name and o.name~=" ")) then
            table.insert(list,{key=k,option=o})
        end
    end
    table.sort(list,function(a,b)
        local x,y=order(a.option),order(b.option)
        if x==y then return tostring(a.key)<tostring(b.key) end
        return x<y
    end)
    add(current,group.name or "首领警报",nil,nil,true,nil,true)
    local first=1+(page-1)*12
    for i=first,math.min(first+11,table.getn(list)) do row(current,list[i].option,list[i].key) end
    if first>1 then add(current,"上一页",nil,nil,nil,nil,nil,nil,page-1) end
    if first+11<table.getn(list) then add(current,"下一页",nil,nil,nil,nil,nil,nil,page+1) end
    for i=current.count+1,table.getn(current.rows) do current.rows[i]:Hide() end
    local width,height=current.width,14+current.count*21
    current:SetWidth(width)
    current:SetHeight(height)
    local sw,sh=UIParent:GetWidth(),UIParent:GetHeight()
    local x,y=shield.x,shield.y
    if source then
        local parent=source.panel
        y=source:GetTop()+7
        x=parent:GetRight()-5
        if x+width>sw or (parent.leftward and parent:GetLeft()+5>=width) then
            x=parent:GetLeft()-width+5
        end
        current.leftward=x<parent:GetLeft()
    else current.leftward=x>sw/2 end
    current:ClearAllPoints()
    current:SetPoint("TOPLEFT",UIParent,"BOTTOMLEFT",math.max(0,math.min(x,sw-width)),math.max(height,math.min(y,sh)))
end
function menu:Open(owner,group)
    CloseDropDownMenus()
    self:Close()
    local x,y=GetCursorPosition()
    local scale=UIParent:GetEffectiveScale()
    shield.x,shield.y=x/scale,y/scale
    shield:Show()
    draw(1,group,1)
end
function menu:AddLine(...)
    local data={}
    for i=1,arg.n,2 do data[arg[i]]=arg[i+1] end
    table.insert(self.items,{type="execute",name=data.text,desc=data.tooltipText,func=data.func,order=table.getn(self.items)+1})
end
function BigWigsOptions:UpdateTooltip()
    if not button then return end
    button:SetNormalTexture("Interface\\AddOns\\BigWigs\\Icons\\core-"..(BigWigs:IsActive() and "enabled" or "disabled"))
end
function BigWigsOptions:Initialize()
    shield=CreateFrame("Frame","BigWigsNativeDropDown",UIParent)
    shield:SetAllPoints(UIParent)
    shield:SetFrameStrata("FULLSCREEN_DIALOG")
    shield:EnableMouse(true)
    shield:Hide()
    shield:SetScript("OnMouseDown",function() menu:Close() end)
    shield:SetScript("OnUpdate",function()
        for _,p in ipairs(panelsByLevel) do
            if p:IsShown() then
                for i=1,p.count do
                    local b=p.rows[i]
                    if b.switchAt and GetTime()>=b.switchAt then
                        b.switchAt=nil
                        if MouseIsOver(b) then expand(b) end
                    end
                end
            end
        end
    end)
    table.insert(UISpecialFrames,"BigWigsNativeDropDown")
    button=CreateFrame("Button","BigWigsMinimapButton",Minimap)
    self.minimapFrame=button
    button:SetWidth(32)
    button:SetHeight(32)
    button:SetFrameStrata("MEDIUM")
    button:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
    button:RegisterForClicks("LeftButtonUp","RightButtonUp")
    button:RegisterForDrag("LeftButton")
    button:SetMovable(true)
    button:SetClampedToScreen(true)
    BigWigsFubarDB=BigWigsFubarDB or {}
    local db=BigWigsFubarDB
    button:SetPoint("CENTER",Minimap,"CENTER",db.x or 58,db.y or 58)
    button:SetScript("OnDragStart",function() button:StartMoving() end)
    button:SetScript("OnDragStop",function()
        button:StopMovingOrSizing()
        local x,y=button:GetCenter()
        local mx,my=Minimap:GetCenter()
        db.x,db.y=x-mx,y-my
        button:ClearAllPoints()
        button:SetPoint("CENTER",Minimap,"CENTER",db.x,db.y)
    end)
    button:SetScript("OnMouseDown",function() button:GetNormalTexture():SetVertexColor(.6,.6,.6) end)
    button:SetScript("OnMouseUp",function() button:GetNormalTexture():SetVertexColor(1,1,1) end)
    button:SetScript("OnEnter",function()
        GameTooltip:SetOwner(button,"ANCHOR_LEFT")
        GameTooltip:SetText("首领警报")
        GameTooltip:AddLine("右键打开设置",1,1,1)
        if BigWigs:IsActive() then
            GameTooltip:AddLine("左键重置，Ctrl 重启全团，Alt 停用首领，Ctrl+Alt 停用插件",1,.82,0,1)
            for name,m in BigWigs:IterateModules() do
                if m:IsBossModule() and m:IsActive() then GameTooltip:AddLine(name,0,1,0) end
            end
        else GameTooltip:AddLine("左键启用",1,.82,0) end
        GameTooltip:Show()
    end)
    button:SetScript("OnLeave",function() GameTooltip:Hide() end)
    local root=BigWigs.menuTree
    root.args.enabled={type="toggle",name="启用首领警报",order=0,get=function() return BigWigs:IsActive() end,
        set=function(v) BigWigs:ToggleActive(v) end}
    for _,o in pairs(BigWigsCustomBar.menuOptions.args) do o.customBar=true end
    button:SetScript("OnClick",function()
        GameTooltip:Hide()
        if arg1=="RightButton" then
            local running={}
            for name,m in BigWigs:IterateModules() do
                if m:IsBossModule() and m:IsActive() then
                    local boss=m
                    running[name]={type="execute",name=name,desc="单击重置，Alt+单击停用",func=function() self:ModuleAction(boss) end}
                end
            end
            root.args.running={type="group",name=L["Active boss modules"],args=running,hidden=not next(running)}
            menu:Open(button,root)
        else self:OnClick() end
    end)
    self:RegisterEvent("BigWigs_CoreEnabled","UpdateTooltip")
    self:RegisterEvent("BigWigs_CoreDisabled","UpdateTooltip")
end

-- Detached native windows for version replies and C'Thun's proximity display.
local panels=N.Panels
local windows={}
local function fields(args)
    local t={}
    for i=1,args.n,2 do t[args[i]]=args[i+1] end
    return t
end
function panels:IsRegistered(id) return windows[id]~=nil end
function panels:IsAttached(id) return not windows[id]:IsShown() end
function panels:Attach(id) windows[id]:Hide() end
function panels:Detach(id) windows[id]:Show() self:Refresh(id) end
function panels:Register(id,...)
    local opts=fields(arg)
    local w=CreateFrame("Button",nil,UIParent)
    windows[id]=w
    w.render=opts.children
    w:SetPoint("CENTER",UIParent,"CENTER",id=="BigWigsCthunAssist" and -220 or 220,0)
    w:SetWidth(300)
    w:SetHeight(60)
    w:SetBackdrop({bgFile="Interface\\DialogFrame\\UI-DialogBox-Background",edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",edgeSize=14})
    w:SetMovable(true)
    w:SetClampedToScreen(true)
    w:RegisterForDrag("LeftButton")
    w:SetScript("OnDragStart",function() w:StartMoving() end)
    w:SetScript("OnDragStop",function() w:StopMovingOrSizing() end)
    w:RegisterForClicks("RightButtonUp")
    w:SetScript("OnClick",function()
        if opts.menu then
            menu.items={}
            opts.menu()
            menu:Open(w,{name=w.title,args=menu.items})
        end
    end)
    w.rows={}
    w:Hide()
end
function panels:SetTitle(title) self.current.title=title end
function panels:SetHint(text) self.current.hint=text end
function panels:AddCategory(...)
    local c=fields(arg)
    c.lines={}
    function c:AddLine(...) table.insert(self.lines,fields(arg)) end
    table.insert(self.current.sections,c)
    return c
end
function panels:Refresh(id)
    local w=windows[id]
    if not w:IsShown() then return end
    self.current=w
    w.sections={}
    w.render()
    local n=0
    local function line(a,b,heading)
        n=n+1
        if not w.rows[n] then
            local l=w:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
            l:SetPoint("TOPLEFT",w,"TOPLEFT",12,-10-(n-1)*15)
            l:SetJustifyH("LEFT")
            local r=w:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
            r:SetPoint("TOPRIGHT",w,"TOPRIGHT",-12,-10-(n-1)*15)
            w.rows[n]={l,r}
        end
        local l,r=unpack(w.rows[n])
        l:SetText(a or "")
        r:SetText(b or "")
        l:SetTextColor(1,heading and .82 or 1,heading and 0 or 1)
        l:Show()
        r:Show()
    end
    line(w.title,nil,true)
    for _,c in ipairs(w.sections) do
        if c.text then line(c.text,c.text2,true) end
        for _,item in ipairs(c.lines) do line(item.text,item.text2) end
    end
    if w.hint then line(w.hint,nil,true) end
    for i=n+1,table.getn(w.rows) do w.rows[i][1]:Hide() w.rows[i][2]:Hide() end
    w:SetHeight(22+15*n)
end
