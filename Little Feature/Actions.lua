function LittleFeature_ReloadUI()
    ReloadUI()
end
function LittleFeature_ResetInstances()
    ResetInstances()
end
SLASH_LITTLEFEATURERELOAD1="/rl"
SlashCmdList["LITTLEFEATURERELOAD"]=LittleFeature_ReloadUI
SLASH_LITTLEFEATURERESET1="/rr"
SlashCmdList["LITTLEFEATURERESET"]=LittleFeature_ResetInstances
