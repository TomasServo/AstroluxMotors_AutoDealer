local base='mods/PZ_TSB_AstroluxStructure/42/media/lua/'
package.path=base..'shared/?.lua;'..base..'server/?.lua;'..package.path
local layout=require 'TSBAstroluxStructure/DefaultFurnishings12'
local r={id='test',x=0,y=0};local world={};local fail=false
local function list(t)return{size=function()return #t end,get=function(_,i)return t[i+1]end}end
local function object(sq,n,owned)
 local md=owned and{movableData={TSBAstroluxFurnishingV1={tower=r.id}}}or{}
 local o={offset=0}
 function o:getSprite()return{getName=function()return n end}end
 function o:getModData()return md end
 function o:getObjectIndex()for i,v in ipairs(sq.objects)do if v==self then return i-1 end end;return -1 end
 function o:setRenderYOffset(v)self.offset=v end
 function o:transmitModData()end;function o:setActive()end
 return o
end
local function setup()
 r={id='test',x=0,y=0};world={}
 for x=0,12 do for y=0,12 do
  local sq={objects={},occupied=false};world[x..':'..y]=sq
  sq.floor=object(sq,'floor',false);sq.objects={sq.floor}
  function sq:getObjects()return list(self.objects)end
  function sq:getFloor()return self.floor end
  function sq:getMovingObjects()return list(self.occupied and{1}or{})end
  function sq:getStaticMovingObjects()return list({})end;function sq:getWorldObjects()return list({})end
  function sq:RecalcAllWithNeighbours()end
  function sq:transmitRemoveItemFromSquare(o,group)assert(group==false);table.remove(self.objects,o:getObjectIndex()+1)end
 end end
 for _,e in ipairs(layout.objects)do
  local sq=world[e.dx..':'..e.dy];sq.objects[#sq.objects+1]=object(sq,e.sprite,true)
 end
 local sq=world['9:9'];sq.objects[#sq.objects+1]=object(sq,'lighting_indoor_02_33',true)
end
function getCell()return{getGridSquare=function(_,x,y)return world[x..':'..y]end}end
package.loaded['TSBAstroluxStructure/ReleaseRugOrder']={repair=function()end}
package.loaded['TSBAstroluxStructure/ReleaseAssembly']={publish=function()end}
package.loaded['AstroluxBayTest/ShowroomFurnishings12']={prepare=function(r)
 local out={}
 for _,e in ipairs(r.replacementProfile.objects)do
  local sq=world[e.dx..':'..e.dy]
  out[#out+1]={entry=e,sq=sq,item={},props={canPlaceMoveableInternal=function()return true end,placeMoveableInternal=function()
   local o=object(sq,e.sprite,true);sq.objects[#sq.objects+1]=o;if fail then error('injected after insertion')end;return o
  end}}
 end
 return out
end}
local M=require 'TSBAstroluxStructure/RestoreDecor'
local function remove(x,y,n)local sq=world[x..':'..y];for i=#sq.objects,1,-1 do if sq.objects[i]:getSprite():getName()==n then table.remove(sq.objects,i)end end end
setup();remove(8,9,'furniture_seating_indoor_03_133');remove(6,0,'TSBAstroluxLogoRug_7')
local keep=world['3:0'].objects[2];local n,l=M.apply(r,{});assert(n==2 and l==1 and world['3:0'].objects[2]==keep)
n,l=M.apply(r,{});assert(n==0 and l==0,'Repair duplicated furnishings')
setup();remove(8,9,'furniture_seating_indoor_03_133');world['8:9'].occupied=true;assert(not pcall(M.apply,r,{}));assert(#world['9:9'].objects==3,'Preflight removed lamp')
setup();remove(8,9,'furniture_seating_indoor_03_133');fail=true;assert(not pcall(M.apply,r,{}));assert(#world['8:9'].objects==1,'Partial insertion not rolled back');fail=false
setup();r.closedEntrances={west=true};assert(not pcall(M.apply,r,{}),'Closed entrance rug was recreated')
print('PASS repair: missing couch/rug restoration, lamp-only removal, retained kiosk identity, replay, occupied/closed rejection, partial-insertion rollback')
