-- Static equipment tint, independent of other tooltip backdrop hooks.
local states = {}
local function update(tip)
    if not tip then return end
    local state = states[tip]
    if not tip:IsVisible() then
        if state then
            state.texture:Hide()
            state.icon:Hide()
        end
        return
    end
    local equipment, blocked = false, false
    local equipped = tip == ComparisonTooltip1 or tip == ComparisonTooltip2
    for i=2,tip:NumLines() do
        local left=getglobal(tip:GetName().."TextLeft"..i)
        local right=getglobal(tip:GetName().."TextRight"..i)
        for j=1,2 do
            local line=left
            if j==2 then line=right end
            local value=line and line:GetText()
            if value and line:IsShown() then
                value=string.gsub(value,"|c%x%x%x%x%x%x%x%x", "")
                value=string.gsub(value,"|r", "")
                value=string.gsub(value,"^%s+", "")
                value=string.gsub(value,"%s+$", "")
                if EquipCompare_ItemTypes[value] then equipment=true end
                local r,g,b=line:GetTextColor()
                if not equipped and r and r>=0.8 and g<=0.4 and b<=0.4
                    and not string.find(value,"耐久") and not string.find(value,"Durability") then
                    blocked=true
                end
            end
        end
    end
    if not equipment then
        if state then
            state.texture:Hide()
            state.icon:Hide()
        end
        return
    end
    if not state then
        local texture=tip:CreateTexture(nil,"BORDER")
        texture:SetPoint("TOPLEFT",tip,"TOPLEFT",5,-5)
        texture:SetPoint("BOTTOMRIGHT",tip,"BOTTOMRIGHT",-5,5)
        local icon=tip:CreateTexture(nil,"OVERLAY")
        icon:SetWidth(24)
        icon:SetHeight(24)
        icon:SetPoint("BOTTOMRIGHT",tip,"BOTTOMRIGHT",-8,8)
        icon:SetTexture("Interface\\SpellShadow\\Spell-Shadow-Unacceptable")
        states[tip]={texture=texture,icon=icon}
        state=states[tip]
    end
    -- 80% white mix, dimmed for white text legibility; alpha 0.8.
    local low, high=0.28,0.35
    if blocked then
        state.texture:SetTexture(0.48,0.12,0.12,0.8)
        state.icon:Show()
    else
        state.texture:SetTexture(low,high,low,0.8)
        state.icon:Hide()
    end
    state.texture:Show()
end
function EquipCompare_UpdateUsabilityColor()
    update(GameTooltip)
    update(ItemRefTooltip)
    update(ComparisonTooltip1)
    update(ComparisonTooltip2)
end
