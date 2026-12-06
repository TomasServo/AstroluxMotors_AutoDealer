-- Fixed release site. Initialization schedules work; streaming ticks only finish it.
if isClient()then return end
local Records=require 'TSBAstroluxStructure/Records'
local M={x=13574,y=3076,key='TSBAstroluxDefaultPlacement.v1'}
local function enabled()
 local options=SandboxVars and SandboxVars.TSBAstroluxStructure
 return not options or options.AutoPlaceLouisville~=false
end
local function state()return ModData.getOrCreate(M.key)end
local function existing()
 for _,r in ipairs(Records.all())do if r.x==M.x and r.y==M.y then return r end end
end
function M.initialize()
 local db=state();local r=existing()
 if r then db.status=r.status=='ready'and'complete'or'hold';db.record=r.id;return end
 if db.status=='placing'then db.status='hold';db.reason='Interrupted placement; inspect before resuming.'end
 if not db.status then db.status='pending'end
end
function M.attempt(player)
 if not enabled()then return false end
 local db=state()
 if db.status~='pending'then return false end
 local r=existing();if r then db.status=r.status=='ready'and'complete'or'hold';db.record=r.id;return false end
 local x,y=M.x,M.y;local cell=getCell();if not cell then return false end
 if not player or player:isDead()or player:getZ()~=0 or(player:getX()-x)^2+(player:getY()-y)^2>900 then return false end
 -- Preserve other towers, tagged/configured objects, containers, and held placements.
 for _,other in ipairs(Records.all())do local size=other.combinedSize or 8
  if x-1<=other.x+size+1 and x+13>=other.x-1 and y-1<=other.y+size+1 and y+13>=other.y-1 then db.reason='Another tower overlaps the default site';return false end
 end
 for _,entry in pairs(ModData.getOrCreate('TSBAstroluxReleasePlacements.v1'))do
  if entry.status~='ready'and entry.status~='cleared'and entry.x and entry.y and x-1<=entry.x+13 and x+13>=entry.x-1 and y-1<=entry.y+13 and y+13>=entry.y-1 then db.status='hold';db.reason='Held placement overlaps default site';return false end
 end
 local selected,ignored={},{}
 local terrain=require 'TSBAstroluxStructure/TerrainManager'
 for z=0,4 do for sx=x-1,x+13 do for sy=y-1,y+13 do
  local sq=cell:getGridSquare(sx,sy,z)
  if z==0 and not sq then db.reason='Waiting for complete site streaming';return false end
  if sq then
   local objects=sq:getObjects()
   for i=0,objects:size()-1 do local obj=objects:get(i)
    if not(z==0 and obj==sq:getFloor())then
     local glass=obj==sq:getBrokenGlass()
     local allowed=glass or terrain.eligible(obj,z)
     if not allowed then db.reason='Protected object at '..sx..','..sy..','..z;return false end
     selected[#selected+1]={object=obj,square=sq};ignored[obj]=true
    end
   end
  end
 end end end
 if #selected>256 then db.reason='Default site exceeds existing terrain-clear limit';return false end
 local builder=require 'AstroluxBayTest/ShowroomBuilder12'
 local plan,why=builder.previewDefault(player,ignored);if not plan then db.reason=why;return false end
 local floorOK,floorWhy=require('TSBAstroluxStructure/ReleaseFloor').preflight(x,y);if not floorOK then db.reason=floorWhy;return false end
 local profile=require 'TSBAstroluxStructure/DefaultFurnishings12'
 local prepared,reason=require('AstroluxBayTest/ShowroomFurnishings12').prepare({x=x,y=y,replacementProfile=profile})
 if not prepared then db.reason=reason;return false end
 db.status='placing';db.removed=0
 local ok,err=pcall(function()
  for i=#selected,1,-1 do local e=selected[i]
   if isServer()then e.square:transmitRemoveItemFromSquare(e.object,false)else e.square:RemoveTileObject(e.object,false)end
   assert(e.object:getObjectIndex()<0,'Terrain removal failed')
   e.square:RecalcAllWithNeighbours(true);db.removed=db.removed+1
  end
  local why;r,why=builder.placeDefault(player,profile);assert(r,why)
  r.releaseTower=1;r.status='assembling'
  local assembly=require 'TSBAstroluxStructure/ReleaseAssembly'
  assembly.finish(r);assembly.publish(r);r.status='ready'
  require('TSBAstroluxStructure/PlacementGlass').clean(r)
  require('TSBAstroluxVend/ParkingLayout').apply(ModData.getOrCreate('TSBAstroluxVend.State.v1'),r)
  require('TSBAstroluxVend/ParkingCleanup').placed(r)
  require('TSBAstroluxStructure/ReleasePlacement').broadcast()
 end)
 if not ok then db.status='hold';db.reason=tostring(err);if r then r.status='hold'end;print('[Astrolux default site] HELD: '..tostring(err));return false end
 db.status='complete';db.record=r.id;db.reason=nil
 print('[Astrolux default site] Placed at '..x..','..y..'; cleared='..db.removed)
 return true
end
local ticks=0
function M.tick()
 if not enabled()then return false end
 ticks=ticks+1;if ticks%60~=0 or state().status~='pending'then return end
 local players=isServer()and getOnlinePlayers()or nil
 if players then for i=0,players:size()-1 do if M.attempt(players:get(i))then return end end
 else M.attempt(getSpecificPlayer(0))end
end
Events.OnInitGlobalModData.Add(M.initialize)
Events.OnTick.Add(M.tick)
return M
