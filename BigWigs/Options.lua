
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


-- One native menu page at a time. The client has a fixed button and nesting limit.
local N=BigWigsNative
local menu=N.Menu
local dropdown,button,anchor,editor
local stack={}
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
local function show()
    CloseDropDownMenus()
    UIDropDownMenu_Initialize(dropdown,draw,"MENU")
    ToggleDropDownMenu(1,nil,dropdown,anchor,0,0)
end
local function push(group)
    table.insert(stack,{group=group,page=1})
    show()
end
local function order(o)
    local n=o.order or 1000
    if n<0 then return 10000+n end
    return n
end
local function add(text,fn,checked,disabled,desc,title)
    local info=UIDropDownMenu_CreateInfo and UIDropDownMenu_CreateInfo() or {}
    info.text=text
    info.func=fn
    info.checked=checked
    info.notCheckable=checked==nil
    info.disabled=disabled
    info.isTitle=title
    info.tooltipTitle=text
    info.tooltipText=desc
    UIDropDownMenu_AddButton(info,1)
end
local function choose(o,value)
    return function() o.set(value) end
end
local function row(o,key)
    local text=read(o.name) or key
    local action,checked
    if o.type=="group" then
        text=text.."  >"
        action=function() push(o) end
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
        text=text.."  >"
        action=function()
            local choices={}
            for i,v in pairs(o.validate) do
                local value=v
                choices[i]={name=v,type="toggle",order=tonumber(i),get=function() return read(o.get)==value end,set=choose(o,value)}
            end
            push({name=o.name,args=choices})
        end
    elseif o.type=="range" or o.type=="text" then
        if o.get then text=text.."  "..tostring(read(o.get)) end
        action=function() edit(o) end
    end
    add(text,action,checked,read(o.disabled),read(o.desc),o.type=="header")
end
draw=function()
    local current=stack[table.getn(stack)]
    if not current then return end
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
    add(current.group.name or "首领警报",nil,nil,true,nil,true)
    if stack[2] then add("< 返回",function() table.remove(stack) show() end) end
    local first=1+(current.page-1)*12
    for i=first,math.min(first+11,table.getn(list)) do row(list[i].option,list[i].key) end
    if first>1 then add("上一页",function() current.page=current.page-1 show() end) end
    if first+11<table.getn(list) then add("下一页",function() current.page=current.page+1 show() end) end
end
function menu:Open(owner,group)
    stack={}
    anchor=owner
    push(group)
end
function menu:Close() CloseDropDownMenus() end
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
    dropdown=CreateFrame("Frame","BigWigsNativeDropDown",UIParent,"UIDropDownMenuTemplate")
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
