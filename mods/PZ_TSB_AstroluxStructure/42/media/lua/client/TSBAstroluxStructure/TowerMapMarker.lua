require 'ISUI/Maps/ISWorldMap'
local M={symbol='TSBAstroluxMotorsNeon'}
-- Register every session so saved native map symbols resolve after reconnect.
MapSymbolDefinitions.getInstance():addTexture(M.symbol,'media/textures/Item_TSBAstroluxMotorsSign.png','Locations')
function M.mark(record)
 local p=getSpecificPlayer(0);if not p then return end
 if not ISWorldMap.IsAllowed()then p:Say('The world map is unavailable.');return end
 local x,y=record.x+6,record.y+6
 ISWorldMap.ShowWorldMap(0,x,y,18)
 local ui=ISWorldMap_instance;if not ui then return end
 local symbols=ui.mapAPI:getSymbolsAPIv2()
 for i=0,symbols:getSymbolCount()-1 do local s=symbols:getSymbolByIndex(i)
  if s:isTexture()and s:getSymbolID()==M.symbol and math.abs(s:getWorldX()-x)<.1 and math.abs(s:getWorldY()-y)<.1 then return end
 end
 local s=symbols:addTexture(M.symbol,x,y)
 s:setRGBA(1,1,1,1);s:setAnchor(.5,.5);s:setScale(ISMap.SCALE)
end
return M
