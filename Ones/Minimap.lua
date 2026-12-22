-- BigFace UI template v1.0 | BanzaiAlert 2026.12.21.11
local function BigFace_CreateMapButton(name, texture, title, x, y)
    local icon = CreateFrame("Button",name.."MinimapButton",Minimap)
    icon:SetWidth(32)
    icon:SetHeight(32)
    icon:SetFrameStrata("DIALOG")
    icon:SetFrameLevel(Minimap:GetFrameLevel()+8)
    icon:SetPoint("CENTER",Minimap,"CENTER",x or -56,y or -56)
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
        GameTooltip:AddLine("点击打开菜单，拖动调整位置",1,1,1)
        GameTooltip:Show()
    end)
    icon:SetScript("OnLeave",function() press(false) GameTooltip:Hide() end)

    return icon
end

-- BigFace UI template v1.0 | BanzaiAlert 2026.12.21.11
local function BigFace_CreateMenu(name, icon, caption, db, height, manual, existing)
    local box = existing or CreateFrame("Frame",name.."Menu",UIParent)
    box:Hide()
    box:SetFrameStrata("DIALOG")
    if not existing then
        box:SetWidth(242)
        box:SetHeight(height or 304)
        box:SetPoint("TOPRIGHT",icon,"BOTTOMLEFT",0,0)
    end
    -- 仅在菜单打开时接收外部点击，按钮和菜单均在此层上方。
    local outside=CreateFrame("Frame",nil,UIParent)
    outside:Hide()
    outside:SetFrameStrata("HIGH")
    outside:SetAllPoints(UIParent)
    outside:EnableMouse(true)
    local function hideMenu() box:Hide() end
    outside:SetScript("OnMouseDown",hideMenu)
    local oldShow=box:GetScript("OnShow")
    local oldHide=box:GetScript("OnHide")
    box:SetScript("OnShow",function() outside:Show(); if oldShow then oldShow() end end)
    box:SetScript("OnHide",function() outside:Hide(); if oldHide then oldHide() end end)
    box:SetClampedToScreen(true)
    box:EnableMouse(true)
    box:SetBackdrop({
        bgFile="Interface\\DialogFrame\\UI-DialogBox-Background",
        edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",
        tile=true,tileSize=32,edgeSize=16,
        insets={left=4,right=4,top=4,bottom=4}
    })
    table.insert(UISpecialFrames,box:GetName())
    if existing then return box end
    local title=box:CreateFontString(nil,"OVERLAY","GameFontNormalLarge")
    title:SetPoint("TOPLEFT",box,"TOPLEFT",18,-16)
    title:SetText(caption)
    box.BigFaceTitle=title
    local close=CreateFrame("Button",name.."Close",box,"UIPanelCloseButton")
    close:SetPoint("TOPRIGHT",box,"TOPRIGHT",-3,-3)
    close:SetScript("OnClick",hideMenu)

    local function option(key,label,y,onChange)
        local b=CreateFrame("CheckButton",name.."Option"..key,box,"UICheckButtonTemplate")
        b:SetPoint("TOPLEFT",box,"TOPLEFT",13,y)
        b:SetWidth(26)
        b:SetHeight(26)
        getglobal(b:GetName().."Text"):SetText(label)
        b:SetHitRectInsets(0,-164,0,0)
        b:SetChecked(db[key])
        b:SetScript("OnClick",function()
            db[key]=not db[key]
            b:SetChecked(db[key])
            if onChange then onChange(db[key]) end
        end)
    end
    if not manual then
        icon:SetScript("OnClick",function()
            GameTooltip:Hide()
            if box:IsShown() then box:Hide() else box:Show() end
        end)
    end
    return box, option
end

local button = BigFace_CreateMapButton("Ones", "Interface\\Icons\\INV_Misc_Bag_01", "Ones 背包管理")
button:RegisterForDrag("LeftButton")
local menu = BigFace_CreateMenu("OnesMinimap",button,"Ones 背包管理",{},216)
local function toggle(frame)
    if frame:IsVisible() then frame:Hide() else frame:Show() end
end
local pending = CreateFrame("Frame")
local function options(module)
    if not module or not module.nativeOptions then return end
    pending:SetScript("OnUpdate",function()
        pending:SetScript("OnUpdate",nil)
        module:OpenMenu(button)
    end)
end
local settingsMenus = {}
local function openSettings(module, name, caption, group, anchor, characters)
    if not module or (not group and not module.nativeOptions) then return end
    if not settingsMenus[name] then
        settingsMenus[name] = {menu=BigFace_CreateMenu(name,anchor or button,caption,{},216,true),items={}}
    end
    local bagMenu = settingsMenus[name].menu
    local bagItems = settingsMenus[name].items
    if bagMenu.BigFaceTitle then bagMenu.BigFaceTitle:SetText(caption) end
    local list = {}
    for _,opt in pairs((group or module.nativeOptions).args) do tinsert(list,opt) end
    table.sort(list,function(a,b) return (a.order or 100)<(b.order or 100) end)
    bagMenu:SetHeight(54+table.getn(list)*27)
    for i,item in ipairs(bagItems) do item:Hide() end
    for i,opt in ipairs(list) do
        local o = opt
        local item = bagItems[i]
        if not item then
            item=CreateFrame("Button",name.."Entry"..i,bagMenu,"UIPanelButtonTemplate")
            item:SetWidth(206); item:SetHeight(25)
            item:SetPoint("TOPLEFT",bagMenu,"TOPLEFT",18,-42-(i-1)*27)
            bagItems[i]=item
        end
        item:SetText(o.name or o.guiName or o.cmdName)
        if group and o.type=="toggle" then
            item:SetText((o.get() and "[√] " or "[ ] ")..(o.name or o.guiName or o.cmdName))
        end
        item:SetScript("OnClick",function()
            bagMenu:Hide()
            if characters and o.type=="group" then
                openSettings(module,name.."Server",o.name,o,anchor,true)
            elseif group and o.type=="color" then
                local r,g,b,a=o.get()
                ColorPickerFrame.hasOpacity=o.hasAlpha
                ColorPickerFrame.opacity=a and 1-a
                ColorPickerFrame.func=function() local x,y,z=ColorPickerFrame:GetColorRGB(); o.set(x,y,z,o.hasAlpha and 1-OpacitySliderFrame:GetValue() or nil) end
                ColorPickerFrame.opacityFunc=ColorPickerFrame.func
                ColorPickerFrame.cancelFunc=function() o.set(r,g,b,a) end
                ColorPickerFrame:SetColorRGB(r,g,b)
                ColorPickerFrame:Show()
            elseif not group and (module==OneBag or module==OneBank or module==OneView) and o==module.nativeOptions.args.Locale then
                local choices={args={}}
                for index,value in ipairs(o.validate or {}) do
                    local v=value
                    choices.args[index]={name=v,order=index,type="execute",func=function() o.set(v) end}
                end
                openSettings(module,name.."Locale",o.name,choices)
            elseif not group and ((module==OneBag and (o==module.nativeOptions.args.colors or o==module.nativeOptions.args.frame or o==module.nativeOptions.args.show)) or ((module==OneBank or module==OneView) and (o==module.nativeOptions.args.colors or o==module.nativeOptions.args.frame or o==module.nativeOptions.args.show))) then
                openSettings(module,name.."Group",o.name,o)
            elseif group and (group==module.nativeOptions.args.colors or group==module.nativeOptions.args.frame) and ((module==OneBag or module==OneBank or module==OneView) and (o==group.args.reset or o==group.args.cols or o==group.args.scale or o==group.args.strata or o==group.args.valign or o==group.args.alpha)) then
                local choices=o
                if o.type=="range" or o.type=="text" then
                    choices={args={}}
                    if o.type=="range" then
                        local step=o.step or .05
                        for index=0,math.floor((o.max-o.min)/step+.0001) do
                            local v=o.min+index*step
                            choices.args[index]={name=format("%.2f",v),order=index,type="execute",func=function() o.set(v) end}
                        end
                    else
                        for index,value in ipairs(o.validate or {}) do
                            local v=value
                            choices.args[index]={name=v,order=index,type="execute",func=function() o.set(v) end}
                        end
                    end
                end
                openSettings(module,name.."Sub",o.name,choices)
            elseif group and o.type=="toggle" then
                o.set(not o.get())
            elseif group and o.type=="execute" then
                o.func()
            elseif o.type=="group" then
                module:OpenMenu(button,o)
            else
                module:OpenMenu(button,{args={selected=o}})
            end
        end)
        item:Show()
    end
    bagMenu:Show()
end
function OneCore:OpenCharacterSettings(module, anchor)
    for _,settings in pairs(settingsMenus) do settings.menu:Hide() end
    menu:Hide()
    openSettings(module,"OnesCharacterSettings","选择服务器",module.charOptions,anchor,true)
end
if ColorPickerFrame then
    settingsMenus["OnesColorPicker"]={menu=BigFace_CreateMenu("OnesColorPicker",button,"颜色选择",{},nil,true,ColorPickerFrame)}
end
local capacityMenu = BigFace_CreateMenu("OnesCapacitySettings",button,"背包容量统计设置",{},nil,true,BSM_Options)
settingsMenus["OnesCapacitySettings"] = {menu=capacityMenu}
local rootClick=button:GetScript("OnClick")
button:SetScript("OnClick",function()
    for _,settings in pairs(settingsMenus) do
        if settings.menu:IsShown() then settings.menu:Hide(); GameTooltip:Hide(); return end
    end
    rootClick()
end)
local entries = {
    {"人物背包设置",function() openSettings(OneBag,"OnesBagSettings","人物背包设置") end},
    {"银行背包设置",function() openSettings(OneBank,"OnesBankSettings","银行背包设置") end},
    {"打开/关闭钥匙包",function() OneRing:ToggleKeyRing() end},
    {"跨角色背包设置",function() openSettings(OneView,"OnesViewSettings","跨角色背包设置") end},
    {"打开/关闭跨角色背包",function() toggle(OneViewFrame) end},
    {"背包容量统计设置",function() toggle(capacityMenu) end},
}
local function position()
    local angle = OnesMinimapAngle or 225
    local radius = Minimap:GetWidth()/2 + 5
    button:ClearAllPoints()
    button:SetPoint("CENTER",Minimap,"CENTER",radius*cos(angle),radius*sin(angle))
end
for i,entry in ipairs(entries) do
    local action=entry[2]
    local item=CreateFrame("Button","OnesMinimapEntry"..i,menu,"UIPanelButtonTemplate")
    item:SetWidth(206); item:SetHeight(25)
    item:SetPoint("TOPLEFT",menu,"TOPLEFT",18,-42-(i-1)*27)
    item:SetText(entry[1])
    item:SetScript("OnClick",function() menu:Hide(); action() end)
end
button:SetScript("OnDragStart",function()
    menu:Hide()
    for _,settings in pairs(settingsMenus) do settings.menu:Hide() end
    CloseDropDownMenus()
    button:SetScript("OnUpdate",function()
        local x,y = GetCursorPosition()
        local scale = Minimap:GetEffectiveScale()
        local cx,cy = Minimap:GetCenter()
        if cx and cy then
            OnesMinimapAngle = atan2(y/scale-cy,x/scale-cx)
            position()
        end
    end)
end)
button:SetScript("OnDragStop",function() button:SetScript("OnUpdate",nil); button:GetScript("OnMouseUp")() end)
button:RegisterEvent("PLAYER_LOGIN")
button:SetScript("OnEvent",function() position(); button:Show() end)
button:Hide()
