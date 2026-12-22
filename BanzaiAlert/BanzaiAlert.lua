-- BanzaiAlert 2026.12.21.11 | WoW 1.12
-- Based on BanzaiAlert and the scoring rule of Banzai-1.0 r14544 (Rabbit, maia).
local frame = CreateFrame("Frame")
local defaults = {sound=true, message=true, onlyInGroup=true, flash=true, lost=false}
local db, lastAlert, previewUntil
local score, active, elapsed = 0, false, 0
local party, raid = {}, {}
for i=1,4 do party[i]="party"..i.."target" end
for i=1,40 do raid[i]="raid"..i.."target" end

-- 原版闪光效果，OnUpdate 替代原来的 0.5 秒重复定时器。
local nextFlash
local function stopFlashing()
    if not nextFlash then return end
    nextFlash = nil
    UIFrameFlashRemoveFrame(LowHealthFrame)
    UIFrameFadeRemoveFrame(LowHealthFrame)
    UIFrameFadeOut(LowHealthFrame, 0.5, LowHealthFrame:GetAlpha(), 0)
end

-- 同一张低血量贴图，仅对副本去色并染绿。
local green, greenStart, greenPlaying, previewGreen
local function stopGreen()
    greenStart, previewGreen=nil, nil
    if greenPlaying then
        UIFrameFadeRemoveFrame(green)
        green:Hide()
        greenPlaying=nil
    end
end

local function fadeGreenOut()
    UIFrameFade(green,{mode="OUT", timeToFade=0.8, finishedFunc=stopGreen})
end

local function flashGreen()
    if not green then
        green=CreateFrame("Frame","BanzaiAlertGreenFlash",WorldFrame)
        green:Hide()
        green:SetAllPoints(LowHealthFrame)
        -- 同位置叠加半强度绿光，两层共用同一个闪烁计时。
        for i=1,2 do
            local t=green:CreateTexture(nil,"BACKGROUND")
            t:SetAllPoints(green)
            t:SetTexture("Interface\\FullScreenTextures\\LowHealth")
            t:SetBlendMode("ADD")
            t:SetDesaturated(true)
            t:SetVertexColor(0,i==1 and 1 or 0.5,0)
        end
    end
    greenStart=GetTime()+0.5
end

local function notify(text)
    if not db.message then return end
    if db.display=="sct" and SCT_MSG_FRAME and SCT_MSG_FRAME.AddMessage then
        SCT_MSG_FRAME:AddMessage(text,1,0,0,1)
    elseif db.display=="msbt" and MikSBT and MikSBT.DisplayMessage then
        MikSBT.DisplayMessage(text,MikSBT.DISPLAYTYPE_NOTIFICATION,false,255,0,0)
    elseif db.display=="bigwigs" and BigWigs and BigWigs.TriggerEvent then
        BigWigs:TriggerEvent("BigWigs_Message",text,"Red",true,nil)
    else
        UIErrorsFrame:AddMessage(text,1,0.15,0.1,1,UIERRORS_HOLD_TIME or 3)
    end
end

local function reset()
    if not previewGreen then stopGreen() end
    score, active = 0, false
end

local function targetingMe(id)
    return UnitExists(id) and UnitCanAttack("player",id) and UnitCanAttack(id,"player")
        and UnitIsUnit(id.."target","player")
end

local function scan()
    local r, p = GetNumRaidMembers(), GetNumPartyMembers()
    if (db.onlyInGroup and r==0 and p==0) or UnitIsDeadOrGhost("player") then
        reset()
        return
    end
    local hits, source = 0
    -- 团队名单已包含本人；小队名单不含本人。
    if r==0 and targetingMe("target") then hits, source = 1, "target" end
    local ids, n = party, p
    if r>0 then ids, n = raid, r end
    for i=1,n do
        local id = ids[i]
        if targetingMe(id) then
            hits = hits+1
            source = source or id
        end
    end
    score = math.min(25, math.max(0,score-5)+10*hits)
    if score>15 and not active then
        active = true
        previewUntil=nil
        local now = GetTime()
        if not lastAlert or now-lastAlert>5 then
            lastAlert = now
            if db.sound then PlaySoundFile("Sound\\Spells\\PVPFlagTaken.wav") end
            notify("获得仇恨："..(UnitName(source) or "未知敌人"))
        end
    elseif score<=15 and active then
        active = false
        if db.flash and not previewUntil then flashGreen() end
        if db.lost then notify("失去仇恨！") end
    end
end

local function update()
    elapsed = elapsed + arg1
    if elapsed>=0.2 then
        elapsed = 0
        scan()
    end
    if not (active or previewUntil or nextFlash or greenStart) then return end
    if previewUntil and (GetTime()>=previewUntil or not db.flash) then
        previewUntil=nil
        if db.flash and not active then
            flashGreen()
            previewGreen=true
        end
    end
    if (active or previewUntil) and db.flash then
        stopGreen()
        local now = GetTime()
        if not nextFlash or now >= nextFlash then
            UIFrameFlash(LowHealthFrame, 0.2, 0.8, 10, nil, .5, 0)
            nextFlash = now + 0.5
        end
    else
        stopFlashing()
        if greenStart and GetTime()>=greenStart then
            greenStart=nil
            greenPlaying=true
            UIFrameFade(green,{mode="IN", timeToFade=0.2, fadeHoldTime=0.5,
                finishedFunc=fadeGreenOut})
        end
    end
end

local function registerBigFace()
    if not ModManagement_RegisterMod or not ModManagement_RegisterCheckBox
        or not ModManagement_RegisterButton or not BigFace_SetModVariable
        or not BigFace_Config or not BigFace_ModOptionConfig then return false end
    local key="BanzaiAlert"
    ModManagement_RegisterMod(key,"Interface\\Icons\\Ability_Warrior_PunishingBlow","仇恨警报","",nil)
    local options={{"sound","声音"},{"message","文字"},{"onlyInGroup","仅组队"},{"flash","闪光"},{"lost","失去仇恨提示"}}
    for _,entry in ipairs(options) do
        local setting=entry[1]
        local value=db[setting] and 1 or 0
        ModManagement_RegisterCheckBox(key,entry[2],nil,setting,value,function(v)
            db[setting]=(v==1)
            if not db.flash then stopFlashing() stopGreen() end
        end)
        BigFace_SetModVariable(key,setting,value)
    end
    local names={default="系统默认",bigwigs="BigWigs",sct="SCT",msbt="MSBT"}
    local nextMode={default="bigwigs",bigwigs="sct",sct="msbt",msbt="default"}
    if not names[db.display] then db.display="default" end
    local function caption() return "显示："..names[db.display] end
    local displayOption
    ModManagement_RegisterButton(key,caption(),function()
        db.display=nextMode[db.display]
        displayOption.caption=caption()
        if this and this.SetText then this:SetText(caption()) end
    end,"点击切换，未安装时使用系统默认")
    displayOption=BigFace_ModOptionConfig[key][table.getn(BigFace_ModOptionConfig[key])]
    ModManagement_RegisterButton(key,"测试警报",function()
        if db.sound then PlaySoundFile("Sound\\Spells\\PVPFlagTaken.wav") end
        notify("仇恨警报（测试）")
        if db.flash and not active then previewUntil=GetTime()+2 end
    end)
    return true
end

local function buildMenu()
    local icon = LittleFeature_CreateMapButton("BanzaiAlert", "Interface\\Icons\\Ability_Warrior_PunishingBlow", "仇恨警报")
    LittleFeature_EnableMapPosition(icon, db, 225)
    local box, option = LittleFeature_CreateMenu("BanzaiAlert", icon, "仇恨警报", db, 304)
    box:SetWidth(242)
    local function addOption(key,label,y)
        option(key,label,y,function()
            if not db.flash then stopFlashing() stopGreen() end
        end)
    end
    addOption("sound","声音",-43)
    addOption("message","文字",-72)
    addOption("onlyInGroup","仅组队",-101)
    addOption("flash","闪光",-130)
    addOption("lost","失去仇恨提示",-159)

    local function button(name,y)
        local b=CreateFrame("Button",name,box,"UIPanelButtonTemplate")
        b:SetWidth(206)
        b:SetHeight(25)
        b:SetPoint("TOP",box,"TOP",0,y)
        return b
    end
    local display=button("BanzaiAlertDisplay",-195)
    local names={default="系统默认",bigwigs="BigWigs",sct="SCT",msbt="MSBT"}
    local nextMode={default="bigwigs",bigwigs="sct",sct="msbt",msbt="default"}
    if not names[db.display] then db.display="default" end
    local function caption()
        display:SetText("文字显示  ·  "..names[db.display])
    end
    caption()
    display:SetScript("OnClick",function()
        db.display=nextMode[db.display]
        caption()
    end)
    local tip=box:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
    tip:SetPoint("TOP",box,"TOP",0,-227)
    tip:SetText("点击切换，未安装时使用系统默认")
    local test=button("BanzaiAlertTest",-258)
    test:SetText("测试警报")
    test:SetScript("OnClick",function()
        if db.sound then PlaySoundFile("Sound\\Spells\\PVPFlagTaken.wav") end
        notify("仇恨警报（测试）")
        if db.flash and not active then previewUntil=GetTime()+2 end
    end)
    icon:SetScript("OnClick",function()
        GameTooltip:Hide()
        if box:IsShown() then box:Hide() else box:Show() end
    end)
end

frame:RegisterEvent("PLAYER_LOGIN")
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:SetScript("OnEvent",function()
    if event=="PLAYER_LOGIN" then
        if type(BanzaiAlertStandaloneDB)~="table" then BanzaiAlertStandaloneDB={} end
        db=BanzaiAlertStandaloneDB
        for k,v in pairs(defaults) do
            if type(db[k])~="boolean" then db[k]=v end
        end
        if not registerBigFace() then buildMenu() end
        frame:SetScript("OnUpdate",update)
    elseif event=="PLAYER_ENTERING_WORLD" then
        stopGreen()
        reset()
        lastAlert=nil
    end
end)
