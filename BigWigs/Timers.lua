-- Native status bars shared by the normal and emphasized anchors.
local N=BigWigsNative
local M=N.Core.modulePrototype
local colors={white="ffffff",black="000000",blue="0000ff",green="00ff00",red="ff0000",
    yellow="ffff00",orange="ff7f00",purple="a020f0",cyan="00ffff",magenta="ff00ff",ltblue="70ccff"}
function N.Colors:RegisterHex(hex)
    if type(hex)=="string" and string.find(hex,"^%x%x%x%x%x%x$") then colors[string.lower(hex)]=hex end
end
function N.Colors:GetHex(name)
    local c=RAID_CLASS_COLORS and RAID_CLASS_COLORS[name]
    if c then return string.format("%02x%02x%02x",math.floor(c.r*255),math.floor(c.g*255),math.floor(c.b*255)) end
    if type(name)~="string" then return "ffffff" end
    if string.find(name,"^%x%x%x%x%x%x$") then return name end
    return colors[string.lower(name)] or "ffffff"
end
function N.Colors:GetRGBPercent(name)
    local h=self:GetHex(name)
    return h,tonumber(string.sub(h,1,2),16)/255,tonumber(string.sub(h,3,4),16)/255,tonumber(string.sub(h,5,6),16)/255
end
local bars,groups,pool={},{},{}
N.Timers={bars=bars}
local function layout(key)
    local g=groups[key]
    if not g or not g.anchor then return end
    local delta=0
    for _,b in ipairs(g.items) do
        local f=b.frame
        f:ClearAllPoints()
        f:SetPoint(g.point,g.anchor,g.relative,g.x,g.y+delta)
        delta=delta+(g.up and 1 or -1)*(f:GetHeight()+2)
    end
    g.offset=delta
end
function M:RegisterTimerGroup(key)
    groups[key]=groups[key] or {items={}}
end
function M:SetTimerGroupPoint(key,point,anchor,relative,x,y)
    self:RegisterTimerGroup(key)
    local g=groups[key]
    g.point,g.anchor,g.relative,g.x,g.y=point,anchor,relative,x,y
    layout(key)
end
function M:SetTimerGroupGrowth(key,up) groups[key].up=up layout(key) end
function M:GetTimerNextBarPointInGroup(key) return 0,groups[key].offset or 0 end
function M:UnregisterTimerWithGroup(id)
    local b=bars[id]
    if not b or not b.group then return end
    local key=b.group
    b.group=nil
    for i,item in ipairs(groups[key].items) do
        if item==b then table.remove(groups[key].items,i) break end
    end
    layout(key)
end
function M:RegisterTimerWithGroup(id,key)
    local b=bars[id]
    if not b then return end
    self:UnregisterTimerWithGroup(id)
    self:RegisterTimerGroup(key)
    b.group=key
    table.insert(groups[key].items,b)
    layout(key)
end
function M:UnregisterTimer(id)
    local b=bars[id]
    if not b then return end
    self:UnregisterTimerWithGroup(id)
    b.frame:Hide()
    b.frame:ClearAllPoints()
    b.frame:SetScript("OnMouseUp",nil)
    table.insert(pool,b.frame)
    bars[id]=nil
end
local function create()
    local f=CreateFrame("StatusBar",nil,UIParent)
    f.bg=f:CreateTexture(nil,"BACKGROUND")
    f.bg:SetAllPoints(f)
    f.icon=f:CreateTexture(nil,"ARTWORK")
    f.icon:SetPoint("RIGHT",f,"LEFT",-1,0)
    f.clock=f:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
    f.clock:SetPoint("RIGHT",f,"RIGHT",-3,0)
    f.label=f:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
    f.label:SetPoint("LEFT",f,"LEFT",3,0)
    f.label:SetPoint("RIGHT",f.clock,"LEFT",-3,0)
    f.label:SetJustifyH("LEFT")
    return f
end
local function palette(...)
    local list={}
    for i=1,arg.n do
        if arg[i] then
            local _,r,g,b=N.Colors:GetRGBPercent(arg[i])
            table.insert(list,{r,g,b})
        end
    end
    if not list[1] then list[1]={1,0.8,0} end
    return list
end
function M:RegisterTimer(id,duration,text,icon,...)
    self:UnregisterTimer(id)
    local f=table.remove(pool) or create()
    f:SetScale(1)
    f:SetAlpha(1)
    f:SetWidth(200)
    f:SetHeight(16)
    f:EnableMouse(false)
    f.bg:SetTexture(0,0,0,.65)
    f.label:SetText(text)
    f.label:SetTextColor(1,1,1)
    f.clock:SetTextColor(1,1,1)
    f.icon:SetWidth(16)
    f.icon:SetHeight(16)
    if icon and not string.find(icon,"\\") then icon="Interface\\Icons\\"..icon end
    f.icon:SetTexture(icon)
    f:SetMinMaxValues(0,1)
    bars[id]={frame=f,time=math.max(.001,tonumber(duration) or 1),elapsed=0,colors=palette(unpack(arg))}
end
function M:SetTimerColor(id,color)
    local b=bars[id] or bars["BigWigsBar "..id]
    if b then b.colors=palette(color) end
end
function M:SetTimerBackgroundColorRGB(id,r,g,b,a)
    if bars[id] then bars[id].frame.bg:SetTexture(r,g,b,a or 1) end
end
function M:SetTimerBackgroundColor(id,c,a)
    local _,r,g,b=N.Colors:GetRGBPercent(c)
    self:SetTimerBackgroundColorRGB(id,r,g,b,a)
end
function M:SetTimerTextColor(id,c)
    local _,r,g,b=N.Colors:GetRGBPercent(c)
    local f=bars[id].frame
    f.clock:SetTextColor(r,g,b)
    f.label:SetTextColor(r,g,b)
end
function M:SetTimerHeight(id,h)
    local f=bars[id].frame
    f:SetHeight(h)
    f.icon:SetHeight(h)
    f.icon:SetWidth(h)
    layout(bars[id].group)
end
function M:SetTimerWidth(id,w) bars[id].frame:SetWidth(w) end
function M:SetTimerTexture(id,path) bars[id].frame:SetStatusBarTexture(path or "Interface\\TargetingFrame\\UI-StatusBar") end
function M:SetTimerFade(id,fade) if bars[id] then bars[id].fade=fade end end
function M:SetTimerReversed(id,v) bars[id].reverse=v end
function M:SetTimerScale(id,v) if bars[id] then bars[id].frame:SetScale(v) end end
function M:GetTimerCenter(id) if bars[id] then return bars[id].frame:GetCenter() end end
function M:GetTimerEffectiveScale(id) return bars[id].frame:GetEffectiveScale() end
function M:GetTimerPoint(id) return bars[id].frame:GetPoint() end
function M:GetTimerOffsets(id)
    local f=bars[id].frame
    return f:GetLeft(),f:GetTop(),f:GetBottom()
end
function M:SetTimerPoint(id,p,a,r,x,y)
    local b=bars[id]
    if not b then return end
    b.frame:ClearAllPoints()
    b.frame:SetPoint(p,a,r,x,y)
end
function M:SetTimerOnClick(id,fn,extra)
    if not bars[id] then return end
    local f=bars[id].frame
    f:EnableMouse(true)
    f:SetScript("OnMouseUp",function() fn(id,arg1,extra) end)
end
function M:TimerStatus(id)
    local b=bars[id]
    if b then return true,b.time,b.elapsed,b.running,b.paused end
end
function N.Timers:Update(id)
    local b=bars[id]
    local f=b.frame
    local t=math.max(0,b.time-b.elapsed)
    local progress=math.min(1,b.elapsed/b.time)
    f:SetValue(b.reverse and progress or 1-progress)
    f.clock:SetText(b.format and b.format(t) or string.format(t<10 and "%.1f" or "%.0f",t))
    local n=table.getn(b.colors)
    local p=progress*(n-1)+1
    local i=math.floor(p)
    local a,z=b.colors[i],b.colors[i+1] or b.colors[i]
    local k=p-i
    f:SetStatusBarColor(a[1]+k*(z[1]-a[1]),a[2]+k*(z[2]-a[2]),a[3]+k*(z[3]-a[3]))
end
local ticker=CreateFrame("Frame")
ticker:Hide()
ticker:SetScript("OnUpdate",function()
    local now=GetTime()
    for id,b in pairs(bars) do
        if b.running then
            b.elapsed=now-b.start
            if b.elapsed>=b.time+(b.fade or 0) then M:UnregisterTimer(id)
            else
                if b.elapsed>b.time then b.frame:SetAlpha(1-(b.elapsed-b.time)/b.fade) end
                N.Timers:Update(id)
            end
        end
    end
    if not next(bars) then ticker:Hide() end
end)
function M:StartTimer(id)
    local b=bars[id]
    b.start,b.running=GetTime(),true
    b.frame:Show()
    N.Timers:Update(id)
    ticker:Show()
end
function M:PauseTimer(id)
    if bars[id] then bars[id].running=false bars[id].paused=true end
end
function M:SetTimerTimeFormat(id,fn)
    if bars[id] then bars[id].format=fn N.Timers:Update(id) end
end
