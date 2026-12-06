-- Bounded, server-reviewed site preparation. Never used implicitly by placement.
local Access=require 'TSBAstroluxStructure/ReleaseAccess'
local Records=require 'TSBAstroluxStructure/Records'
local M={pending={},serial=0}
local function integer(n)return type(n)=='number'and n==n and math.abs(n)<1000000 and n==math.floor(n)end
local function sprite(o)local s=o:getSprite();return s and s:getName()or ''end
local function eligible(o,z)
 if z~=0 then return false,'Upper structure' end
 if o:getContainerCount()>0 or o:getContainer()then return false,'Container (protected even when empty)'end
 if o:getFluidContainer()then return false,'Fluid container (protected even when empty)'end
 -- PZ's Kahlua environment exposes pairs, but not the standard Lua next global.
 for _ in pairs(o:getModData())do return false,'Owned or configured object'end
 if instanceof(o,'IsoWorldInventoryObject')then return false,'Player item'end
 -- Native erosion uses botanical display names (for example Wild Ginger).
 -- Classify ground vegetation by the engine's sprite predicate, not its label.
 local grass=o:isGrassLike()
 if not(instanceof(o,'IsoTree')or o:getObjectName()=='IsoObject'or grass)then return false,'Special object: '..tostring(o:getObjectName())end
 local s=o:getSprite()
 if not s or sprite(o)==''then return false,'Unknown object'end
 if s:getSpriteGrid()then return false,'Multi-tile object: move it intact'end
 return true,'Empty object / vegetation'
end
M.eligible=eligible -- Shared exact classification for fixed-site automatic preparation.
function M.scan(p,x,y)
 if not Access.allowed(p)then return nil,'Administrator access required'end
 if not integer(x)or not integer(y)or p:getZ()~=0 or(p:getX()-x)^2+(p:getY()-y)^2>900 then return nil,'Choose ground within 30 tiles'end
 local a={x=x,y=y,rows={},objects={},blocked=0,clearable=0,total=0}
 local function row(sx,sy,z,label,clear)
  a.total=a.total+1
  if #a.rows<500 then a.rows[#a.rows+1]={x=sx,y=sy,z=z,label=label,clearable=clear==true}end
  if not clear then a.blocked=a.blocked+1 end
 end
 for _,r in ipairs(Records.all())do
  local size=r.combinedSize or 8
  if x-1<=r.x+size+1 and x+13>=r.x-1 and y-1<=r.y+size+1 and y+13>=r.y-1 then row(r.x,r.y,0,'Existing tower / held site',false)end
 end
 -- Interrupted construction may reserve a site before a tower record exists.
 for _,r in pairs(ModData.getOrCreate('TSBAstroluxReleasePlacements.v1'))do
  if r.status~='ready'and r.status~='cleared'and type(r.x)=='number'and type(r.y)=='number'
   and x-1<=r.x+13 and x+13>=r.x-1 and y-1<=r.y+13 and y+13>=r.y-1 then
   row(r.x,r.y,0,'Held placement reservation: inspect recovery first',false)
  end
 end
 for z=0,4 do for sx=x-1,x+13 do for sy=y-1,y+13 do
  local sq=getCell():getGridSquare(sx,sy,z)
  if z==0 then
   if not sq then row(sx,sy,z,'Ground not loaded',false)
   elseif not sq:TreatAsSolidFloor()or not sq:isOutside()then row(sx,sy,z,'Needs solid outdoor ground',false)end
  end
  if sq then
   local moving=sq:getMovingObjects()
   for i=0,moving:size()-1 do
    local o=moving:get(i);local margin=sx<x or sx>x+12 or sy<y or sy>y+12
    if o~=p or not margin then row(sx,sy,z,'Move person / animal outside the footprint',false)end
   end
   if sq:getStaticMovingObjects():size()>0 then row(sx,sy,z,'Body: move manually',false)end
   if sq:getWorldObjects():size()>0 then row(sx,sy,z,'Dropped items: move manually',false)end
   local objects=sq:getObjects()
   for i=0,objects:size()-1 do
    local o=objects:get(i)
    if not(z==0 and o==sq:getFloor())then
     local clear,reason=eligible(o,z)
     row(sx,sy,z,sprite(o)..' | '..reason,clear)
     if clear then
      a.clearable=a.clearable+1
      a.objects[#a.objects+1]={object=o,square=sq,sprite=sprite(o),index=o:getObjectIndex()}
     end
    end
   end
  end
 end end end
 local vehicles=getCell():getVehicles():iterator()
 while vehicles:hasNext()do local v=vehicles:next()
  if v:getX()>x-9 and v:getX()<x+20 and v:getY()>y-9 and v:getY()<y+20 then row(math.floor(v:getX()),math.floor(v:getY()),0,'Vehicle: move away from the site',false)end
 end
 if a.clearable>256 then row(x,y,0,'More than 256 objects: choose a clearer site',false)end
 return a
end
function M.review(p,x,y)
 local actor=tostring(p:getUsername());M.pending[actor]=nil
 local a,why=M.scan(p,x,y);if not a then return nil,why end
 local token
 if a.blocked==0 and a.clearable>0 then
  M.serial=M.serial+1;token=actor..':'..getTimestampMs()..':'..M.serial
  M.pending[actor]={token=token,expires=getTimestampMs()+60000,scan=a}
 end
 return {x=x,y=y,rows=a.rows,total=a.total,blocked=a.blocked,clearable=a.clearable,token=token}
end
function M.execute(p,token)
 local actor=tostring(p:getUsername());local q=M.pending[actor];M.pending[actor]=nil
 if not(q and q.token==token and getTimestampMs()<=q.expires)then return nil,'Review expired; inspect the site again. Nothing removed.'end
 local a,why=M.scan(p,q.scan.x,q.scan.y);if not a then return nil,why end
 if a.blocked>0 or #a.objects~=#q.scan.objects then return nil,'Site changed; inspect again. Nothing removed.'end
 for i,e in ipairs(a.objects)do local old=q.scan.objects[i]
  if e.object~=old.object or e.square~=old.square or e.sprite~=old.sprite or e.index~=old.index then return nil,'Objects changed; inspect again. Nothing removed.'end
 end
 local audit={x=a.x,y=a.y,actor=actor,removed=0,status='clearing',objects={}}
 for _,e in ipairs(a.objects)do audit.objects[#audit.objects+1]={x=e.square:getX(),y=e.square:getY(),z=e.square:getZ(),sprite=e.sprite}end
 ModData.getOrCreate('TSBAstroluxTerrainAudit.v1')[q.token]=audit
 local ok,err=pcall(function()
  for i=#a.objects,1,-1 do local e=a.objects[i]
   -- Disable native multi-object expansion. Only exact reviewed objects may go.
   if isServer()then e.square:transmitRemoveItemFromSquare(e.object,false)else e.square:RemoveTileObject(e.object,false)end
   assert(e.object:getObjectIndex()<0,'Native removal was not confirmed')
   audit.removed=audit.removed+1;e.square:RecalcAllWithNeighbours(true)
  end
 end)
 audit.status=ok and 'complete'or'partial';audit.error=not ok and tostring(err)or nil
 if not ok then return nil,'Clearing stopped after '..audit.removed..' objects. Inspect before retrying: '..tostring(err)end
 return 'Cleared '..audit.removed..' reviewed objects. Ground retained. Review tower placement separately.'
end
return M
