-- Standalone adaptation of Lern2Spell (Tekkub Stoutwrithe).
-- Native WoW 1.12 spellbook and action tooltip APIs.
local frame=CreateFrame("Frame")
local tip=CreateFrame("GameTooltip","LittleFeatureSpellHelperTooltip",UIParent,"GameTooltipTemplate")
local previous
local previousRanks
local function rankNumber(rank)
    local _,_,n=string.find(rank or "", "(%d+)")
    return tonumber(n) or 0
end
local function spellList()
    local list,ranks,ordered={},{},{}
    local i=1
    while true do
        local name,rank=GetSpellName(i,BOOKTYPE_SPELL)
        if not name then break end
        local n=rankNumber(rank)
        local key=name.."\031"..(rank or "")
        local spell={name=name,rank=n,index=i,key=key,rankText=rank or ""}
        ranks[key]=spell
        table.insert(ordered,spell)
        if not list[name] or n>list[name].rank then
            list[name]=spell
        end
        i=i+1
    end
    return list,ranks,ordered
end
local queue, buttons = {}, {}
local preview
local panel
local createButton
local function findEntrySpell(entry)
    local _,ranks=spellList()
    return ranks[entry.key]
end
local function refreshIcons()
    local count=math.min(6,table.getn(preview or queue))
    for i=table.getn(buttons)+1,count do createButton(i) end
    for i=1,table.getn(buttons) do
        local button=buttons[i]
        local entry=preview and preview[i] or (not preview and queue[i])
        button.entry=entry
        if entry then
            if not entry.expires then entry.expires=GetTime()+30 end
            button:ClearAllPoints()
            button:SetPoint("CENTER",panel,"CENTER",(i-(count+1)/2)*40,0)
            for _,part in ipairs(button.iconParts) do
                part:SetTexture(entry.texture)
            end
            button.flash:Show()
            button:Show()
        else
            button.flash:Hide()
            button:Hide()
        end
    end
end
local function dismiss(button, pickup)
    local entry=button.entry
    if not entry then return end
    if entry.preview then
        preview=nil
        GameTooltip:Hide()
        refreshIcons()
        return
    end
    if pickup then
        local spell=findEntrySpell(entry)
        if not spell or CursorHasItem() or CursorHasSpell() then return end
        PickupSpell(spell.index,BOOKTYPE_SPELL)
        if not CursorHasSpell() then return end
    end
    table.remove(queue,button:GetID())
    GameTooltip:Hide()
    refreshIcons()
end
panel=CreateFrame("Frame","LittleFeatureSpellHelperIcons",UIParent)
panel:SetWidth(240); panel:SetHeight(40)
panel:SetPoint("CENTER",UIParent,"CENTER",0,-200)
panel:SetFrameStrata("LOW")
-- Rounded scanline strips: no mask API or external texture files required.
local function roundedParts(button,layer,margin,radius,solid)
    local parts={}
    local size=37-2*margin
    local y=0
    local function inset(row)
        local d=math.max(0,radius-math.min(row+0.5,size-row-0.5))
        return math.floor(radius-math.sqrt(radius*radius-d*d)+0.5)
    end
    while y<size do
        local cut=inset(y)
        local last=y+1
        while last<size and inset(last)==cut do last=last+1 end
        local part=button:CreateTexture(nil,layer)
        part:SetPoint("TOPLEFT",button,"TOPLEFT",margin+cut,-margin-y)
        part:SetWidth(size-2*cut)
        part:SetHeight(last-y)
        if solid then
            part:SetTexture(solid[1],solid[2],solid[3],solid[4])
        else
            part:SetTexCoord(0.07+0.86*cut/size,0.93-0.86*cut/size,
                0.07+0.86*y/size,0.07+0.86*last/size)
        end
        table.insert(parts,part)
        y=last
    end
    return parts
end
createButton=function(i)
    local button=CreateFrame("Button","LittleFeatureSpellHelperIcon"..i,panel)
    button:SetID(i); button:SetWidth(37); button:SetHeight(37)
    button:SetPoint("LEFT",panel,"LEFT",(i-1)*40,0)
    roundedParts(button,"BACKGROUND",0,7,{0.22,0.18,0.10,1})
    button.iconParts=roundedParts(button,"ARTWORK",1,6)
    roundedParts(button,"HIGHLIGHT",1,6,{1,1,1,0.18})
    button.flash=CreateFrame("Frame",nil,button)
    button.flash:SetAllPoints(button)
    button.flash:SetFrameLevel(button:GetFrameLevel()+1)
    button.gold=button.flash:CreateTexture(nil,"OVERLAY")
    button.gold:SetTexture("Interface\\Buttons\\CheckButtonGlow")
    button.gold:SetPoint("CENTER",button.flash,"CENTER",0,0)
    button.gold:SetWidth(64); button.gold:SetHeight(64)
    button.gold:SetBlendMode("ADD")
    button.flash:Hide()
    button:RegisterForClicks("LeftButtonUp","RightButtonUp")
    button:RegisterForDrag("LeftButton")
    button:SetScript("OnClick",function() dismiss(this,arg1~="RightButton") end)
    button:SetScript("OnDragStart",function() dismiss(this,true) end)
    button:SetScript("OnEnter",function()
        local entry=this.entry
        if not entry then return end
        if entry.preview then
            GameTooltip:SetOwner(this,"ANCHOR_RIGHT")
            GameTooltip:SetText(entry.name..(entry.rankText or "").."（模拟）")
            GameTooltip:Show()
            return
        end
        local spell=findEntrySpell(entry)
        if spell then
            GameTooltip:SetOwner(this,"ANCHOR_RIGHT")
            GameTooltip:SetSpell(spell.index,BOOKTYPE_SPELL)
            GameTooltip:Show()
        end
    end)
    button:SetScript("OnLeave",function() GameTooltip:Hide() end)
    buttons[i]=button
    button:Hide()
end
local function togglePreview()
    if preview then
        preview=nil
    else
        preview={}
        local _,_,ordered=spellList()
        for _,spell in ipairs(ordered) do
            if not IsSpellPassive or not IsSpellPassive(spell.index,BOOKTYPE_SPELL) then
                local texture=GetSpellTexture(spell.index,BOOKTYPE_SPELL)
                if texture then table.insert(preview,{name=spell.name,key=spell.key,rankText=spell.rankText,texture=texture,preview=true}) end
                if table.getn(preview)>=6 then break end
            end
        end
        if table.getn(preview)==0 then
            preview[1]={name="测试技能",texture="Interface\\Icons\\Spell_Nature_Lightning",preview=true}
        end
    end
    if preview then
        for _,entry in ipairs(preview) do entry.expires=GetTime()+30 end
    end
    refreshIcons()
end
local function notifySpell(name,spell)
    if IsSpellPassive and IsSpellPassive(spell.index,BOOKTYPE_SPELL) then return end
    table.insert(queue,{name=name,key=spell.key,rankText=spell.rankText,texture=GetSpellTexture(spell.index,BOOKTYPE_SPELL)})
end
local function upgrade(name,spell)
    if CursorHasItem() or CursorHasSpell() or (CursorHasMoney and CursorHasMoney()) then return end
    for slot=1,120 do
        if HasAction(slot) and not GetActionText(slot) then
            tip:SetOwner(UIParent,"ANCHOR_NONE")
            tip:ClearLines()
            tip:SetAction(slot)
            local left=getglobal("LittleFeatureSpellHelperTooltipTextLeft1")
            local right=getglobal("LittleFeatureSpellHelperTooltipTextRight1")
            local oldName=left and left:GetText()
            local oldRank=right and right:GetText()
            if oldName==name and oldRank and rankNumber(oldRank)>0 and rankNumber(oldRank)<spell.rank then
                PickupSpell(spell.index,BOOKTYPE_SPELL)
                if CursorHasSpell() then
                    PlaceAction(slot)
                    ClearCursor()
                    DEFAULT_CHAT_FRAME:AddMessage("升级按钮 #"..slot.." - "..name)
                end
            end
        end
    end
    tip:Hide()
end
frame:SetScript("OnUpdate",function()
    local now=GetTime()
    local changed=false
    for i=table.getn(queue),1,-1 do
        if queue[i].expires and now>=queue[i].expires then
            table.remove(queue,i)
            changed=true
        end
    end
    if preview and preview[1] and now>=preview[1].expires then
        preview=nil
        changed=true
    end
    if changed then
        GameTooltip:Hide()
        refreshIcons()
    end
    -- Native glow texture; direct alpha avoids the legacy fade callback error.
    for _,button in ipairs(buttons) do
        local entry=button.entry
        if entry then
            local phase=math.mod(math.max(0,now-(entry.expires-30)),1)
            button.flash:SetAlpha(1-math.abs(2*phase-1))
        end
    end
end)
frame:RegisterEvent("PLAYER_LOGIN")
frame:RegisterEvent("SPELLS_CHANGED")
frame:SetScript("OnEvent",function()
    local current,ranks,ordered=spellList()
    if event=="SPELLS_CHANGED" and previous and previousRanks and SpellHelperSettings then
        local oldList,oldRanks=previous,previousRanks
        previous=current
        previousRanks=ranks
        if SpellHelperSettings.showIcons==1 then
            for _,spell in ipairs(ordered) do
                if not oldRanks[spell.key] then notifySpell(spell.name,spell) end
            end
            refreshIcons()
        end
        for name,spell in pairs(current) do
            local old=oldList[name]
            if old and spell.rank>old.rank and SpellHelperSettings.enabled==1 then upgrade(name,spell) end
        end
    end
    previous=current
    previousRanks=ranks
    if event=="PLAYER_LOGIN" then
        SpellHelperSettings=SpellHelperSettings or {}
        local db=SpellHelperSettings
        local options={
            {"enabled","自动升级法术",1,function() end},
            {"showIcons","显示新学法术图标",1,function(value) if value~=1 then queue={}; preview=nil; refreshIcons() end end}
        }
        local texture="Interface\\Icons\\INV_Misc_Book_09"
        for _,entry in ipairs(options) do
            if db[entry[1]]==nil then db[entry[1]]=entry[3] end
            entry[4](db[entry[1]])
        end
        if ModManagement_RegisterMod and ModManagement_RegisterCheckBox and ModManagement_RegisterButton and BigFace_SetModVariable and BigFace_Config then
            ModManagement_RegisterMod("SpellHelper",texture,"法术助手","",nil)
            for _,opt in ipairs(options) do
                local entry=opt
                ModManagement_RegisterCheckBox("SpellHelper",entry[2],nil,entry[1],db[entry[1]],function(v)
                    db[entry[1]]=v
                    entry[4](v)
                end)
                BigFace_SetModVariable("SpellHelper",entry[1],db[entry[1]])
            end
            ModManagement_RegisterButton("SpellHelper","显示模拟技能",togglePreview)
        else
            local icon=LittleFeature_CreateMapButton("SpellHelper",texture,"法术助手")
            LittleFeature_EnableMapPosition(icon,db,225)
            local checks={}
            local box,add=LittleFeature_CreateMenu("SpellHelper",icon,"法术助手",checks,157)
            for i,opt in ipairs(options) do
                local entry=opt
                checks[entry[1]]=db[entry[1]]==1
                add(entry[1],entry[2],-43-(i-1)*29,function(v)
                    db[entry[1]]=v and 1 or 0
                    entry[4](db[entry[1]])
                end)
            end
            local test=CreateFrame("Button","SpellHelperPreviewButton",box,"UIPanelButtonTemplate")
            test:SetWidth(206); test:SetHeight(25)
            test:SetPoint("BOTTOM",box,"BOTTOM",0,14)
            test:SetText("显示模拟技能")
            test:SetScript("OnClick",function() box:Hide(); togglePreview() end)
            icon:SetScript("OnClick",function()
                GameTooltip:Hide()
                if box:IsShown() then box:Hide() else box:Show() end
            end)
        end
    end
end)
