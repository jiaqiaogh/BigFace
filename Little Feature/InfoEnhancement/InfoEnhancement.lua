local RangeAlert
local function CenterTooltip(
    tooltip,
    owner)
    tooltip:SetOwner(
        owner, "ANCHOR_NONE")
    tooltip:SetPoint("TOPLEFT", "UIParent",
                                                    "TOP", -30, -5)
end
local function RangeUsable()
    local icon = getglobal(this:GetName() .. "Icon")
    local normalTexture = getglobal(this:GetName() .. "NormalTexture")
    local isUsable, notEnoughMana =
        IsUsableAction(ActionButton_GetPagedID(this))
    if (isUsable) then
        if (RangeAlert and
            IsActionInRange(ActionButton_GetPagedID(this)) == 0) then
            icon:SetVertexColor(RangeAlert.color.r,
                                RangeAlert.color.g,
                                RangeAlert.color.b)
        else
            icon:SetVertexColor(1.0, 1.0, 1.0)
        end
        normalTexture:SetVertexColor(1.0, 1.0, 1.0)
    elseif (notEnoughMana) then
        if (RangeAlert and
            IsActionInRange(ActionButton_GetPagedID(this)) == 0) then
            icon:SetVertexColor(RangeAlert.color.r,
                                RangeAlert.color.g,
                                RangeAlert.color.b)
        else
            icon:SetVertexColor(0.5, 0.5, 1.0)
        end
        normalTexture:SetVertexColor(0.5, 0.5, 1.0)
    else
        if (RangeAlert and
            IsActionInRange(ActionButton_GetPagedID(this)) == 0) then
            icon:SetVertexColor(RangeAlert.color.r,
                                RangeAlert.color.g,
                                RangeAlert.color.b)
        else
            icon:SetVertexColor(0.4, 0.4, 0.4)
        end
        normalTexture:SetVertexColor(1.0, 1.0, 1.0)
    end
end
local function RangeUpdate(elapsed)
    if (ActionButton_IsFlashing()) then
        this.flashtime = this.flashtime - elapsed
        if (this.flashtime <= 0) then
            local overtime = -this.flashtime
            if (overtime >= ATTACK_BUTTON_FLASH_TIME) then
                overtime = 0
            end
            this.flashtime = ATTACK_BUTTON_FLASH_TIME - overtime
            local flashTexture = getglobal(this:GetName() .. "Flash")
            if (flashTexture:IsVisible()) then
                flashTexture:Hide()
            else
                flashTexture:Show()
            end
        end
    end
    if (this.rangeTimer) then
        this.rangeTimer = this.rangeTimer - elapsed
        if (this.rangeTimer <= 0) then
            local count = getglobal(this:GetName() .. "HotKey")
            local icon = getglobal(this:GetName() .. "Icon")
            if (IsActionInRange(ActionButton_GetPagedID(this)) == 0) then
                if (RangeAlert) then
                    icon:SetVertexColor(RangeAlert.color.r,
                                        RangeAlert.color.g,
                                        RangeAlert.color.b)
                end
                count:SetVertexColor(1.0, 0.1, 0.1)
            else
                if (RangeAlert) then
                    ActionButton_UpdateUsable()
                end
                count:SetVertexColor(0.6, 0.6, 0.6)
            end
            this.rangeTimer = TOOLTIP_UPDATE_TIME
        end
    end
    if (not this.updateTooltip) then return end
    this.updateTooltip = this.updateTooltip - elapsed
    if (this.updateTooltip > 0) then return end
    if (GameTooltip:IsOwned(this)) then
        ActionButton_SetTooltip()
    else
        this.updateTooltip = nil
    end
end
local oldAnchor,oldUsable,oldUpdate
local function tooltip(v) if v==1 then if not oldAnchor then oldAnchor=GameTooltip_SetDefaultAnchor; GameTooltip_SetDefaultAnchor=CenterTooltip end elseif oldAnchor then GameTooltip_SetDefaultAnchor=oldAnchor; oldAnchor=nil end end
local function range(v) if v==1 then RangeAlert={color={r=.5,g=.1,b=.1}}; if not oldUsable then oldUsable=ActionButton_UpdateUsable; oldUpdate=ActionButton_OnUpdate; ActionButton_UpdateUsable=RangeUsable; ActionButton_OnUpdate=RangeUpdate end elseif oldUsable then RangeAlert=nil; ActionButton_UpdateUsable=oldUsable; ActionButton_OnUpdate=oldUpdate; oldUsable=nil; oldUpdate=nil end end
local f=CreateFrame("Frame"); f:RegisterEvent("PLAYER_LOGIN"); f:SetScript("OnEvent",function() InfoEnhancementSettings=InfoEnhancementSettings or {}; LittleFeature_RegisterOptions("InfoEnhancement","信息强化",InfoEnhancementSettings,{{"CenterTooltip","将信息提示放置在屏幕顶上",0,tooltip},{"EnableDistanceAlert","超出技能范围时图标为红色",1,range}}) end)
