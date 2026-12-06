-- Placement debris only: registered tower footprint plus the existing one-tile apron.
if isClient()then return end
local M={}
function M.clean(r)
 assert(r and r.releaseTower and r.combinedSize==12,'Registered release tower required')
 local squares={}
 for z=0,4 do for x=r.x-1,r.x+13 do for y=r.y-1,r.y+13 do
  local sq=getCell():getGridSquare(x,y,z)
  if z==0 then assert(sq,'Load complete tower apron before glass cleanup')end
  if sq then squares[#squares+1]=sq end
 end end end
 local count=0
 for _,sq in ipairs(squares)do
  local glass=sq:getBrokenGlass()
  if glass then
   if isServer()then sq:transmitRemoveItemFromSquare(glass,false)else sq:RemoveTileObject(glass,false)end
   assert(not sq:getBrokenGlass(),'Glass removal not confirmed')
   sq:RecalcAllWithNeighbours(true);count=count+1
  end
 end
 return count
end
return M
