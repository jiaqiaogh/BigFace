local function reset(f) f:SetScript( "OnMouseDown", function() if arg1 == "LeftButton" and not this.isMoving then this:StartMoving() this.isMoving = true end end ) f:SetScript( "OnMouseUp", function() if arg1 == "LeftButton" and this.isMoving then this:StopMovingOrSizing() this.isMoving = false end end ) local original = f:GetScript("OnShow") f:SetScript( "OnShow", function() if original then original(f) end f:ClearAllPoints() f:SetPoint("CENTER", UIParent, "CENTER") end ) end

local active = false
ModManagement_RegisterCheckBox("InfoEnhancement", "NPC对话框居中", nil, "NPCCenter", 1, function(arg)
    if arg == 1 then
        if active then return end
        reset(FriendsFrame) reset(SpellBookFrame) reset(GossipFrame) reset(MerchantFrame) reset(QuestFrame) reset(QuestLogFrame) reset(TaxiFrame) reset(ItemTextFrame) reset(BattlefieldFrame)
        active = true
    elseif active then
        BigFace_SetModVariable("InfoEnhancement", "NPCCenter", 0)
        ReloadUI()
    end
end)
