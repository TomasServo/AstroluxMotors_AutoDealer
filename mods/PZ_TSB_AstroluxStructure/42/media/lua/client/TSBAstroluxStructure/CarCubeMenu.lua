require 'ISUI/ISContextMenu'
require 'ISUI/ISToolTip'
local Access=require 'TSBAstroluxStructure/ReleaseAccess'
local M={}
local function available(player,record)
 return Access.allowed(player) and record and record.releaseTower and record.status=='ready'
  and player:getZ()==0 and player:getX()>=record.x-3 and player:getX()<=record.x+15
  and player:getY()>=record.y-3 and player:getY()<=record.y+15
end
function M.add(player,context,record)
 if not available(player,record)then return false end
 local label='Astrolux Car Cubes ('..record.x..', '..record.y..')'
 for _,option in ipairs(context.options or {})do if option.name==label then return true end end
 local parent=context:addOption(label,nil,nil)
 local menu=ISContextMenu:getNew(context);context:addSubMenu(parent,menu)
 local id=record.id
 for _,name in ipairs({'north','west'})do
  local edge=name
  local enabled=record[edge..'CarCubesEnabled']==true
  local heading=edge:sub(1,1):upper()..edge:sub(2)
  local option=menu:addOption((enabled and 'Remove 'or'Add ')..heading..'-Facing Car Cubes (3)',nil,function()
   -- Set an explicit state: a stale menu or repeated request must not toggle
   -- a second tower or undo another administrator's identical choice.
   if not Access.allowed(player)then return end
   require('TSBAstroluxStructure/ReleaseClient').send('setting',{
    id=id,setting='carCubes',edge=edge,enabled=not enabled})
  end)
  option.toolTip=ISToolTip:new();option.toolTip:initialise()
  option.toolTip.description=(enabled and 'Remove' or 'Add')..' all three '..edge..'-facing display cubes on this tower. <LINE> '
   ..'Includes the car images, glass and platforms. Saved for this tower and shared with other players.'
 end
 return true
end
-- Cube settings remain available in the bundled single-player demo without
-- enabling its intentionally restricted tower placement/removal controls.
function M.fill(index,context,test)
 if index~=0 then return false end
 local player=getSpecificPlayer(index)
 if not Access.allowed(player)then return false end
 local found=false
 for _,record in ipairs(require('TSBAstroluxStructure/ReleaseSites').all())do
  if available(player,record)then
   found=true
   if not test then M.add(player,context,record)end
  end
 end
 return found
end
return M
