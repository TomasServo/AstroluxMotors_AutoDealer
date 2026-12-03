-- Refresh cached sight/collision properties after the glass tile-definition update.
local M={};local seen=setmetatable({}, {__mode='k'})
function M.refresh(sq)
 if not sq then return end
 local objects=sq:getObjects();local relevant=false;local signature=tostring(objects:size())
 for i=0,objects:size()-1 do
  local sp=objects:get(i):getSprite();local n=sp and sp:getName()
  if n and (n:find('TSBAstroluxClearGlass_',1,true)==1 or n=='TSBAstroluxBayCollision_2')then relevant=true;signature=signature..':'..i..':'..n end
 end
 if not relevant or seen[sq]==signature then return end
 sq:RecalcProperties();sq:RecalcAllWithNeighbours(true);sq:setSquareChanged()
 if not isServer()then sq:invalidateRenderChunkLevel(FBORenderChunk.DIRTY_REDRAW)end
 seen[sq]=signature
end
Events.LoadGridsquare.Add(M.refresh)
local ticks=0
Events.OnTick.Add(function()
 ticks=ticks+1;if ticks%120~=0 or not getCell()then return end
 local records=isClient()and require('TSBAstroluxStructure/ReleaseSites').all()or require('TSBAstroluxStructure/Records').all()
 for _,r in ipairs(records)do
  for dx=0,12 do for dy=0,12 do M.refresh(getCell():getGridSquare(r.x+dx,r.y+dy,0))end end
 end
end)
if Events.OnDisconnect then Events.OnDisconnect.Add(function()seen=setmetatable({}, {__mode='k'})end)end
return M
