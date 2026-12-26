-- Compare actual tooltip attributes; no item database or external library.
local rules = {
    {"护甲", "^(%d+)%s*点护甲$"},
    {"护甲", "^(%d+)%s*Armor$"},
    {"力量", "^([%+%-]?%d+)%s*力量$"},
    {"敏捷", "^([%+%-]?%d+)%s*敏捷$"},
    {"耐力", "^([%+%-]?%d+)%s*耐力$"},
    {"智力", "^([%+%-]?%d+)%s*智力$"},
    {"精神", "^([%+%-]?%d+)%s*精神$"},
    {"攻击强度", "^装备：%s*%+?(%d+)%s*攻击强度"},
    {"攻击强度", "^装备：%s*攻击强度提高(%d+)点"},
    {"防御技能", "^装备：%s*防御技能提高(%d+)点"},
    {"躲闪几率", "^装备：%s*使你躲闪攻击的几率提高(%d+)%%", "%"},
    {"格挡值", "^装备：%s*使你的盾牌格挡值提高(%d+)点"},
    {"暴击几率", "^装备：%s*使你造成致命一击的几率提高(%d+)%%", "%"},
    {"命中几率", "^装备：%s*使你的攻击命中目标的几率提高(%d+)%%", "%"},
    {"法术命中", "^装备：%s*使你的法术击中敌人的几率提高(%d+)%%", "%"},
    {"法术暴击", "^装备：%s*使你的法术造成致命一击的几率提高(%d+)%%", "%"},
    {"法术伤害和治疗", "^装备：%s*提高所有法术和魔法效果所造成的伤害和治疗效果，最多(%d+)点"},
    {"治疗效果", "^装备：%s*提高法术所造成的治疗效果，最多(%d+)点"},
    {"火焰抗性", "^%+?(%d+)%s*火焰抗性$"},
    {"冰霜抗性", "^%+?(%d+)%s*冰霜抗性$"},
    {"自然抗性", "^%+?(%d+)%s*自然抗性$"},
    {"暗影抗性", "^%+?(%d+)%s*暗影抗性$"},
    {"奥术抗性", "^%+?(%d+)%s*奥术抗性$"},
    {"力量", "^([%+%-]?%d+)%s*Strength$"},
    {"敏捷", "^([%+%-]?%d+)%s*Agility$"},
    {"耐力", "^([%+%-]?%d+)%s*Stamina$"},
    {"智力", "^([%+%-]?%d+)%s*Intellect$"},
    {"精神", "^([%+%-]?%d+)%s*Spirit$"},
}
local function readStats(tip)
    local stats = {}
    if not tip then return stats end
    for i=2,tip:NumLines() do
        local line=getglobal(tip:GetName().."TextLeft"..i)
        local value=line and line:GetText()
        if value then
            value=string.gsub(value,"|c%x%x%x%x%x%x%x%x", "")
            value=string.gsub(value,"|r", "")
            value=string.gsub(value,"^%s+", "")
            value=string.gsub(value,"%s+$", "")
            -- Set bonuses are not individual item stats.
            if string.find(value,"^%(%d+%)") then break end
            for j=1,table.getn(rules) do
                local rule=rules[j]
                local _,_,number=string.find(value,rule[2])
                if number then
                    stats[rule[1]]=(stats[rule[1]] or 0)+tonumber(number)
                    break
                end
            end
        end
    end
    return stats
end
function EquipCompare_ShowStatDifference(candidate, equipped, second)
    if not EquipCompareSettings or EquipCompareSettings.statDifference==false then return end
    if not equipped or not equipped:IsVisible() then return end
    local a,b=readStats(candidate),readStats(equipped)
    if second then
        local extra=readStats(second)
        for key,value in pairs(extra) do b[key]=(b[key] or 0)+value end
    end
    local seen,changes={},{}
    for i=1,table.getn(rules) do
        local key=rules[i][1]
        if not seen[key] then
            seen[key]=true
            local delta=(a[key] or 0)-(b[key] or 0)
            if delta~=0 then table.insert(changes,{key,delta,rules[i][3] or ""}) end
        end
    end
    if table.getn(changes)==0 then return end
    -- Append to the existing comparison frame, rebuilt on every comparison.
    if equipped:NumLines()>=63 then return end
    equipped:AddLine("装备属性变化",1,0.82,0)
    for i=1,table.getn(changes) do
        if equipped:NumLines()>=64 then break end
        local c=changes[i]
        local label=c[1].." "..string.format("%+d",c[2])..c[3]
        if c[2]>0 then equipped:AddLine(label,0,1,0) else equipped:AddLine(label,1,0.2,0.2) end
    end
    equipped:Show()
    -- The custom 1.12 tooltip template does not include its header in
    -- native height calculation. Measure the actual final text geometry.
    local top=equipped:GetTop()
    local bottom=nil
    for i=0,equipped:NumLines() do
        local line=getglobal(equipped:GetName().."TextLeft"..i)
        if line and line:IsShown() and line:GetBottom() then
            local y=line:GetBottom()
            if not bottom or y<bottom then bottom=y end
        end
    end
    if top and bottom then
        equipped:SetHeight(math.max(equipped:GetHeight(),top-bottom+10))
    end
end
