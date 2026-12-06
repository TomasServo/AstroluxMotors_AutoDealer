-- Tenfold durability for owned Astrolux glass, once per native pane.
-- Native explicit player smash actions still bypass window health.
if isClient() then return end
local Records=require 'TSBAstroluxStructure/Records'
local M={key='TSBAstroluxGlassStrengthV1',multiplier=10}
local function owned(o,md)
 local sq=o:getSquare();if not sq or sq:getZ()<0 or sq:getZ()>7 then return false end
 for _,r in ipairs(Records.all())do
  if r.id==md.TSBAstroluxStructure and r.status=='ready' then
   local size=r.combinedSize or 8
   return sq:getX()>=r.x and sq:getX()<=r.x+size and sq:getY()>=r.y and sq:getY()<=r.y+size
  end
 end
 return false
end
function M.apply(o)
 if not o or not instanceof(o,'IsoWindow') then return false end
 local md=o:getModData()
 if (md.TSBAstroluxStructureKind~='window' and md.TSBAstroluxStructureKind~='entranceWindow')
  or md[M.key]~=nil or not owned(o,md) or o:isDestroyed() then return false end
 local health=o:getHealth()
 if type(health)~='number' or health<=0 or health>214748364 then return false end
 -- Multiply remaining durability, preserving prior damage rather than repairing it.
 o:setHealth(health*M.multiplier)
 md[M.key]={owner=md.TSBAstroluxStructure,multiplier=M.multiplier,previousHealth=health}
 o:transmitModData();o:sync()
 return true
end
function M.square(sq)
 if not sq then return end
 local objects=sq:getObjects()
 for i=0,objects:size()-1 do M.apply(objects:get(i))end
end
function M.scan()
 local cell=getCell();if not cell then return end
 for _,r in ipairs(Records.all())do
  if r.status=='ready' then
   for z=0,7 do for x=0,(r.combinedSize or 8) do for y=0,(r.combinedSize or 8) do
    M.square(cell:getGridSquare(r.x+x,r.y+y,z))
   end end end
  end
 end
end
Events.LoadGridsquare.Add(M.square)
Events.OnObjectAdded.Add(M.apply)
local ticks=0
Events.OnTick.Add(function()
 ticks=ticks+1;if ticks==1 or ticks%300==0 then M.scan()end
end)
return M
