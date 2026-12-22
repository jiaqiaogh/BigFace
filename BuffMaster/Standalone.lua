-- Shared settings and optional BigFace registration.
local options = {}
local icon = "Interface\\Icons\\Spell_Nature_BloodLust"
function BuffMaster_RegisterMod(mod, texture, title, description, callback) end
function BuffMaster_RegisterCheckBox(mod, caption, tooltip, key, default, callback)
    table.insert(options, {caption=caption, key=key, default=default, callback=callback})
end
local function apply(option, value)
    BuffMasterSettings[option.key] = value
    option.callback(value)
end
local function openDebuffs()
    if BuffMaster_OpenDebuffOptions then BuffMaster_OpenDebuffOptions() end
end
local function MakeSettings(title, texture, db, options, angle, prefix, advancedCallback)
    local icon = CreateFrame("Button",prefix.."MapButton",Minimap)
    icon:SetWidth(32)
    icon:SetHeight(32)
    icon:SetFrameStrata("DIALOG")
    icon:SetFrameLevel(Minimap:GetFrameLevel()+8)
    icon:RegisterForClicks("LeftButtonUp")
    local face = icon:CreateTexture(nil,"ARTWORK")
    face:SetTexture(texture)
    face:SetWidth(21)
    face:SetHeight(21)
    local function press(down)
        local offset=down and 1 or 0
        local shade=down and 0.75 or 1
        face:ClearAllPoints()
        face:SetPoint("CENTER",icon,"CENTER",offset,-offset)
        face:SetVertexColor(shade,shade,shade)
    end
    local function release() press(false) end
    release()
    icon:SetScript("OnMouseDown",function() if arg1=="LeftButton" then press(true) end end)
    icon:SetScript("OnMouseUp",release)
    icon:SetScript("OnHide",release)
    local rim=icon:CreateTexture(nil,"OVERLAY")
    rim:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
    rim:SetWidth(54)
    rim:SetHeight(54)
    rim:SetPoint("TOPLEFT",icon,"TOPLEFT",0,0)
    icon:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
    icon:SetScript("OnEnter",function()
        GameTooltip:SetOwner(icon,"ANCHOR_LEFT")
        GameTooltip:SetText(title)
        GameTooltip:AddLine("左键打开或关闭设置菜单",1,1,1)
        GameTooltip:Show()
    end)
    icon:SetScript("OnLeave",function() press(false) GameTooltip:Hide() end)
    local function offset(degrees)
        local a=math.rad(degrees)
        local r=Minimap:GetWidth()/2+8
        return r*math.cos(a),r*math.sin(a)
    end
    local function position()
        local x,y=offset(db.MinimapAngle or angle)
        icon:ClearAllPoints()
        icon:SetPoint("CENTER",Minimap,"CENTER",x,y)
    end
    local dragging=false
    local function avoidOverlap()
        if dragging or not Minimap:IsVisible() then return end
        local cx,cy=Minimap:GetCenter()
        if not cx or not cy then return end
        local scale=Minimap:GetEffectiveScale()
        local ui=UIParent:GetEffectiveScale()/scale
        local width,height=UIParent:GetWidth()*ui,UIParent:GetHeight()*ui
        local obstacles={}
        local function collect(parent)
            if not parent then return end
            for _,b in ipairs({parent:GetChildren()}) do
                local kind=b:GetObjectType()
                if b~=icon and b:IsVisible() and (kind=="Button" or kind=="CheckButton" or b==GameTimeFrame) then
                    local x,y=b:GetCenter()
                    if x and y then
                        local k=b:GetEffectiveScale()/scale
                        table.insert(obstacles,{x*k,y*k,b:GetWidth()*k/2,b:GetHeight()*k/2})
                    end
                end
            end
        end
        collect(Minimap)
        collect(MinimapCluster)
        collect(UIParent)
        local function clearance(degrees)
            local x,y=offset(degrees)
            x,y=x+cx,y+cy
            local gap=math.min(x,width-x,y,height-y)-16
            for _,b in ipairs(obstacles) do
                gap=math.min(gap,math.max(math.abs(x-b[1])-b[3],math.abs(y-b[2])-b[4])-16)
            end
            return gap
        end
        local saved=db.MinimapAngle
        if saved and clearance(saved)>=0 then return end
        local free={}
        local best=saved or angle
        local gap=clearance(best)
        for a=0,359 do
            local d=clearance(a)
            if d>=2 then table.insert(free,a) end
            if d>gap then best,gap=a,d end
        end
        if table.getn(free)>0 then best=free[math.random(table.getn(free))] end
        db.MinimapAngle=best
        position()
    end
    position()
    -- Allow other addons to finish positioning their buttons after login.
    local check=CreateFrame("Frame",nil,Minimap)
    local elapsed=0
    check:RegisterEvent("PLAYER_ENTERING_WORLD")
    check:SetScript("OnEvent",function() elapsed=0; check:Show() end)
    check:SetScript("OnUpdate",function()
        local previous=elapsed
        elapsed=elapsed+arg1
        if elapsed>=1.5 then
            check:Hide()
            avoidOverlap()
        elseif previous<0.15 and elapsed>=0.15 then
            avoidOverlap()
        end
    end)
    icon:RegisterForDrag("LeftButton")
    icon:SetScript("OnDragStart",function()
        dragging=true
        icon:SetScript("OnUpdate",function()
            local x,y=GetCursorPosition()
            local cx,cy=Minimap:GetCenter()
            local scale=Minimap:GetEffectiveScale()
            db.MinimapAngle=math.deg(math.atan2(y/scale-cy,x/scale-cx))
            position()
        end)
    end)
    icon:SetScript("OnDragStop",function()
        icon:SetScript("OnUpdate",nil)
        dragging=false
        release()
        avoidOverlap()
    end)
    local box=CreateFrame("Frame",prefix.."Menu",UIParent)
    box:Hide()
    box:SetFrameStrata("DIALOG")
    box:SetWidth(290)
    box:SetHeight(92+29*table.getn(options))
    box:SetPoint("TOPRIGHT",icon,"BOTTOMLEFT",0,0)
    local outside=CreateFrame("Frame",nil,UIParent)
    outside:Hide()
    outside:SetFrameStrata("HIGH")
    outside:SetAllPoints(UIParent)
    outside:EnableMouse(true)
    local function hideMenu() box:Hide() end
    outside:SetScript("OnMouseDown",hideMenu)
    box:SetScript("OnShow",function() outside:Show() end)
    box:SetScript("OnHide",function() outside:Hide() end)
    box:SetClampedToScreen(true)
    box:EnableMouse(true)
    box:SetBackdrop({bgFile="Interface\\DialogFrame\\UI-DialogBox-Background",edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",tile=true,tileSize=32,edgeSize=16,insets={left=4,right=4,top=4,bottom=4}})
    table.insert(UISpecialFrames,prefix.."Menu")
    local label=box:CreateFontString(nil,"OVERLAY","GameFontNormalLarge")
    label:SetPoint("TOPLEFT",box,"TOPLEFT",18,-16)
    label:SetText(title)
    local close=CreateFrame("Button",prefix.."Close",box,"UIPanelCloseButton")
    close:SetPoint("TOPRIGHT",box,"TOPRIGHT",-3,-3)
    close:SetScript("OnClick",hideMenu)
    for i,opt in ipairs(options) do
        local option=opt
        if db[option[1]]==nil then db[option[1]]=option[3] end
        option[4](db[option[1]])
        local b=CreateFrame("CheckButton",prefix.."Option"..option[1],box,"UICheckButtonTemplate")
        b:SetPoint("TOPLEFT",box,"TOPLEFT",13,-43-(i-1)*29)
        b:SetWidth(26)
        b:SetHeight(26)
        getglobal(b:GetName().."Text"):SetText(option[2])
        b:SetHitRectInsets(0,-220,0,0)
        b:SetChecked(db[option[1]]==1)
        b:SetScript("OnClick",function()
            local v=b:GetChecked() and 1 or 0
            db[option[1]]=v
            option[4](v)
        end)
    end
    local advanced=CreateFrame("Button",prefix.."Advanced",box,"UIPanelButtonTemplate")
    advanced:SetWidth(206); advanced:SetHeight(25)
    advanced:SetPoint("BOTTOM",box,"BOTTOM",0,14)
    advanced:SetText("DEBUFF 设置")
    advanced:SetScript("OnClick",function() box:Hide(); advancedCallback() end)
    icon:SetScript("OnClick",function()
        GameTooltip:Hide()
        if box:IsShown() then box:Hide() else box:Show() end
    end)
end
local function standalone()
    local entries={}
    for i,opt in ipairs(options) do
        local option=opt
        table.insert(entries,{option.key,option.caption,option.default,function(v) apply(option,v) end})
    end
    MakeSettings(BUFFMASTER_TITLE or "BUFF倒计时",icon,BuffMasterSettings,entries,225,"BuffMaster",openDebuffs)
end
local frame = CreateFrame("Frame")
frame:RegisterEvent("PLAYER_LOGIN")
frame:SetScript("OnEvent", function()
    BuffMasterSettings = BuffMasterSettings or {}
    for i, option in ipairs(options) do
        if BuffMasterSettings[option.key] == nil then BuffMasterSettings[option.key] = option.default end
    end
    standalone()
end)
