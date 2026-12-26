-- Shared teleport execution used by WorldMap, Atlas and BossTeleport.
function MapMaster_Teleport(record)
 local x,y,z=record[2],record[3],record[4]
 if not tonumber(x) or not tonumber(y) or not tonumber(z) then return end
 local body="/run 传送:"..x..","..y..","..z
 local index=GetMacroIndexByName("传送")
 if not index or index==0 then CreateMacro("传送",234,body,nil) else EditMacro(index,"传送",234,body,nil) end
 index=GetMacroIndexByName("传送")
 if not index or index==0 then return end
 local name,icon,savedBody=GetMacroInfo(index)
 if savedBody~=body then return end
 PickupMacro(index) PlaceAction(36) ClearCursor() MultiBarRightButton12:Click()
end
