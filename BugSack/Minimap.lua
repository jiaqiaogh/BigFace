-- BigFace UI template v1.1 | BanzaiAlert 2026.12.21.11
function BugSack_CreateMapButton(name, texture, title, x, y)
    local icon = CreateFrame("Button",name.."MapButton",Minimap)
    icon:SetWidth(32)
    icon:SetHeight(32)
    icon:SetFrameStrata("DIALOG")
    icon:SetFrameLevel(Minimap:GetFrameLevel()+8)
    icon:SetPoint("CENTER",Minimap,"CENTER",x or -56,y or -56)
    icon:RegisterForClicks("LeftButtonUp")
    local face = icon:CreateTexture(nil,"ARTWORK")
    face:SetTexture(texture)
    face:SetTexCoord(0,0.5,0,1)
    face:SetWidth(8)
    face:SetHeight(21)
    local function press(down)
        local offset=down and 1 or 0
        local shade=down and 0.75 or 1
        face:ClearAllPoints()
        face:SetPoint("CENTER",icon,"CENTER",offset,-offset)
        face:SetVertexColor(shade,0,0)
    end
    local function release() press(false) end
    release()
    icon:SetScript("OnMouseDown",function()
        if arg1=="LeftButton" then press(true) end
    end)
    icon:SetScript("OnMouseUp",release)
    icon:SetScript("OnHide",release)
    local rim = icon:CreateTexture(nil,"OVERLAY")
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

    return icon
end

function BugSack_EnableMapPosition(icon, db, angle)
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
        if dragging or db.MinimapManualPosition or not Minimap:IsVisible() then return end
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
        db.MinimapManualPosition=true
        icon:SetScript("OnUpdate",function()
            local x,y=GetCursorPosition()
            local cx,cy=Minimap:GetCenter()
            if not cx or not cy then return end
            local scale=Minimap:GetEffectiveScale()
            db.MinimapAngle=atan2(y/scale-cy,x/scale-cx)
            position()
        end)
    end)
    icon:SetScript("OnDragStop",function()
        icon:SetScript("OnUpdate",nil)
        dragging=false
        if icon:GetScript("OnMouseUp") then icon:GetScript("OnMouseUp")() end
        position()
    end)
end
