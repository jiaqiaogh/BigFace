-- BigFace UI template v1.0 | BanzaiAlert 2026.12.21.11
function LittleFeature_CreateMenu(name, icon, caption, db, height)
    local box = CreateFrame("Frame",name.."Menu",UIParent)
    box:Hide()
    box:SetFrameStrata("DIALOG")
    box:SetWidth(290)
    box:SetHeight(height or 304)
    box:SetPoint("TOPRIGHT",icon,"BOTTOMLEFT",0,0)
    -- 仅在菜单打开时接收外部点击，按钮和菜单均在此层上方。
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
    box:SetBackdrop({
        bgFile="Interface\\DialogFrame\\UI-DialogBox-Background",
        edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",
        tile=true,tileSize=32,edgeSize=16,
        insets={left=4,right=4,top=4,bottom=4}
    })
    table.insert(UISpecialFrames,name.."Menu")
    local title=box:CreateFontString(nil,"OVERLAY","GameFontNormalLarge")
    title:SetPoint("TOPLEFT",box,"TOPLEFT",18,-16)
    title:SetText(caption)
    local close=CreateFrame("Button",name.."Close",box,"UIPanelCloseButton")
    close:SetPoint("TOPRIGHT",box,"TOPRIGHT",-3,-3)
    close:SetScript("OnClick",hideMenu)

    local function option(key,label,y,onChange)
        local b=CreateFrame("CheckButton",name.."Option"..key,box,"UICheckButtonTemplate")
        b:SetPoint("TOPLEFT",box,"TOPLEFT",13,y)
        b:SetWidth(26)
        b:SetHeight(26)
        getglobal(b:GetName().."Text"):SetText(label)
        b:SetHitRectInsets(0,-220,0,0)
        b:SetChecked(db[key])
        b:SetScript("OnClick",function()
            db[key]=not db[key]
            b:SetChecked(db[key])
            if onChange then onChange(db[key]) end
        end)
    end
    return box, option
end

SLASH_LITTLEFEATURERELOAD1="/rl"
SLASH_LITTLEFEATURERESET1="/rr"
SlashCmdList["LITTLEFEATURERELOAD"]=function() ReloadUI() end
SlashCmdList["LITTLEFEATURERESET"]=function() ResetInstances() end

local root, mapButton
local count = 0
local active
local pending = {}
function LittleFeature_WhenReady(callback)
    if root then callback() else table.insert(pending,callback) end
end
function LittleFeature_GetMapButton() return mapButton end
function LittleFeature_RegisterMenu(key, caption, panel)
    count = count + 1
    root:SetHeight(58+29*count)
    local button=CreateFrame("Button","LittleFeatureEntry"..key,root,"UIPanelButtonTemplate")
    button:SetWidth(242); button:SetHeight(25)
    button:SetPoint("TOPLEFT",root,"TOPLEFT",24,-42-(count-1)*29)
    button:SetText(caption)
    button:SetScript("OnClick",function()
        root:Hide()
        active=panel
        panel:Show()
    end)
end

function LittleFeature_OpenSettings(entries, advancedCallback)
    local db = BuffMasterSettings
    local icon = LittleFeature_CreateMapButton("LittleFeature", "Interface\\Icons\\INV_Misc_Wrench_01", "Little Feature 小工具")
    mapButton=icon
    LittleFeature_EnableMapPosition(icon, db, 225)
    root=LittleFeature_CreateMenu("LittleFeature",icon,"Little Feature 小工具",{},87)
    count = count + 1
    local actions = {{"Reload","重置界面(/RL)",0},{"Reset","重置副本(/RR)",123}}
    for _,entry in ipairs(actions) do
        local button=CreateFrame("Button","LittleFeatureAction"..entry[1],root,"UIPanelButtonTemplate")
        button:SetWidth(119); button:SetHeight(25)
        button:SetPoint("TOPLEFT",root,"TOPLEFT",24+entry[3],-42)
        button:SetText(entry[2])
        button:EnableMouse(true)
        button:RegisterForClicks("LeftButtonUp")
        if entry[1]=="Reload" then
            button:SetScript("OnClick",function() ReloadUI() end)
        else
            button:SetScript("OnClick",function() ResetInstances() end)
        end
    end
    local checks = {}
    for i,opt in ipairs(entries) do checks[opt[1]] = db[opt[1]] == 1 end
    local box, option = LittleFeature_CreateMenu("LittleFeatureBuffMaster", icon, "BUFF倒计时", checks, 92+29*table.getn(entries))
    for i,opt in ipairs(entries) do
        local entry=opt
        if db[entry[1]]==nil then db[entry[1]]=entry[3] end
        entry[4](db[entry[1]])
        checks[entry[1]]=db[entry[1]]==1
        option(entry[1],entry[2],-43-(i-1)*29,function(v) entry[4](v and 1 or 0) end)
    end
    local advanced=CreateFrame("Button","LittleFeatureBuffMasterAdvanced",box,"UIPanelButtonTemplate")
    advanced:SetWidth(206); advanced:SetHeight(25)
    advanced:SetPoint("BOTTOM",box,"BOTTOM",0,14)
    advanced:SetText("DEBUFF 设置")
    advanced:SetScript("OnClick",function() box:Hide(); advancedCallback() end)
    LittleFeature_RegisterMenu("BuffMaster","BUFF倒计时",box)
    for _,callback in ipairs(pending) do callback() end
    pending={}
    icon:SetScript("OnClick",function()
        GameTooltip:Hide()
        if active and active:IsShown() then active:Hide(); active=nil; return end
        if root:IsShown() then root:Hide() else root:Show() end
    end)
end

function LittleFeature_RegisterOptions(prefix,title,db,options)
    LittleFeature_WhenReady(function()
        local checks={}
        local panel, add=LittleFeature_CreateMenu(prefix,LittleFeature_GetMapButton(),title,checks,65+29*table.getn(options))
        panel:SetWidth(360)
        for i,opt in ipairs(options) do
            local entry=opt
            if db[entry[1]]==nil then db[entry[1]]=entry[3] end
            entry[4](db[entry[1]])
            checks[entry[1]]=db[entry[1]]==1
            add(entry[1],entry[2],-43-(i-1)*29,function(v)
                local value=v and 1 or 0
                db[entry[1]]=value
                entry[4](value)
            end)
        end
        LittleFeature_RegisterMenu(prefix,title,panel)
    end)
end
