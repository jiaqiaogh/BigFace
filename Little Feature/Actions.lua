function LittleFeature_ReloadUI()
    ConsoleExec("reloadui()")
end
function LittleFeature_ResetInstances()
    if SlashCmdList["SCRIPT"] then
        SlashCmdList["SCRIPT"]("ResetInstances()")
    else
        ResetInstances()
    end
end
SLASH_LITTLEFEATURERELOAD1="/rl"
SlashCmdList["LITTLEFEATURERELOAD"]=LittleFeature_ReloadUI
SLASH_LITTLEFEATURERESET1="/rr"
SlashCmdList["LITTLEFEATURERESET"]=LittleFeature_ResetInstances
