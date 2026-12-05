local base='mods/PZ_TSB_AstroluxStructure/42/media/lua/'
package.path=base..'shared/?.lua;'..base..'server/?.lua;'..package.path
function isClient()return false end
function isServer()return true end
local now=1000;function getTimestampMs()return now end
local state={};ModData={getOrCreate=function(k)state[k]=state[k]or{};return state[k]end}
local function list(t)return{size=function()return #t end,get=function(_,i)return t[i+1]end,iterator=function()local i=0;return{hasNext=function()return i<#t end,next=function()i=i+1;return t[i]end}end}end
local p={x=98,y=100,access='admin',dead=false}
function p:getUsername()return 'admin'end
function p:getAccessLevel()return self.access end
function p:isDead()return self.dead end
function p:getX()return self.x end
function p:getY()return self.y end
function p:getZ()return 0 end
local squares={};local vehicles={};local removals=0
local function square(x,y)
 local s={x=x,y=y,objects={},moving={},world={},bodies={},outside=true,solid=true}
 function s:getX()return self.x end;function s:getY()return self.y end;function s:getZ()return 0 end
 function s:getObjects()return list(self.objects)end
 function s:getMovingObjects()return list(self.moving)end
 function s:getStaticMovingObjects()return list(self.bodies)end
 function s:getWorldObjects()return list(self.world)end
 function s:TreatAsSolidFloor()return self.solid end;function s:isOutside()return self.outside end
 function s:getFloor()return self.floor end
 function s:RecalcAllWithNeighbours()end
 function s:transmitRemoveItemFromSquare(o,expand)
  assert(expand==false,'Never expand native removal')
  for i,v in ipairs(self.objects)do if v==o then table.remove(self.objects,i);o.index=-1;removals=removals+1;return end end
 end
 return s
end
for x=99,113 do for y=99,113 do squares[x..':'..y]=square(x,y)end end
local function object(s,name)
 local o={md={},index=#s.objects,containers=0,kind='IsoObject',name=name or'fencing_01_0'}
 function o:getSprite()return{getName=function()return o.name end,getSpriteGrid=function()return o.grid end}end
 function o:getModData()return self.md end
 function o:getContainerCount()return self.containers end
 function o:getContainer()return nil end
 function o:getFluidContainer()return self.fluid end
 function o:getObjectName()return self.kind end
 function o:isGrassLike()return self.name:find('e_newgrass_',1,true)==1 or self.name:find('d_generic_1_',1,true)==1 or self.name:find('d_plants_',1,true)==1 end
 function o:getObjectIndex()return self.index end
 s.objects[#s.objects+1]=o;return o
end
function instanceof(o,k)return o.kind==k end
for _,s in pairs(squares)do s.floor=object(s,'floor')end
local cell={getGridSquare=function(_,x,y,z)if z==0 then return squares[x..':'..y]end end,getVehicles=function()return list(vehicles)end}
function getCell()return cell end
local M=require 'TSBAstroluxStructure/TerrainManager'
next=nil -- Native Kahlua lacks this standard Lua global.
local sq=squares['100:100'];local fence=object(sq)
local function review()now=now+300;return assert(M.review(p,100,100))end
local a=review();assert(a.clearable==1 and a.blocked==0 and a.token and removals==0)
assert(M.execute(p,a.token));assert(removals==1 and sq.objects[1]==sq.floor)
assert(not M.execute(p,a.token),'No replay')
fence=object(sq);a=review();fence.md.owner='someone';assert(not M.execute(p,a.token));assert(removals==1)
assert(review().blocked==1,'Owned objects protected');fence.md={}
fence.containers=1;assert(not review().token,'Empty containers protected');fence.containers=0
fence.fluid={};assert(not review().token,'Fluid containers protected');fence.fluid=nil
a=review();fence.fluid={water=10};assert(not M.execute(p,a.token));assert(removals==1);fence.fluid=nil
fence.kind='Grass';fence.name='e_newgrass_1_29';assert(review().token,'Native erosion grass is eligible');fence.name='container';assert(not review().token,'Non-vegetation named Grass stays protected');fence.name='fencing_01_0'
for _,kind in ipairs({'Generic','Fern'})do fence.kind=kind;fence.name='d_generic_1_54';assert(review().token,'Native ground plant eligible');fence.md.owner='player';assert(not review().token);fence.md={};fence.name='container';assert(not review().token,'Plant name alone is insufficient')end;fence.name='fencing_01_0'
fence.kind='IsoWorldInventoryObject';assert(not review().token);fence.kind='IsoObject'
for _,kind in ipairs({'Wild Ginger','Unknown botanical label'})do
 fence.kind=kind;fence.name='d_plants_1_50';assert(review().token,'Native vegetation does not depend on display name')
 fence.containers=1;assert(not review().token);fence.containers=0
 fence.fluid={};assert(not review().token);fence.fluid=nil
 fence.md.owner='player';assert(not review().token);fence.md={}
 fence.grid={};assert(not review().token);fence.grid=nil
 fence.name='not_ground_vegetation';assert(not review().token)
end
fence.kind='IsoWorldInventoryObject';fence.name='d_plants_1_50';assert(not review().token,'Dropped plant items remain protected')
fence.kind='IsoObject';fence.name='fencing_01_0'
fence.grid={};assert(not review().token,'Multi-tile furniture protected');fence.grid=nil
sq.world={true};assert(not review().token);sq.world={}
sq.moving={p};assert(not review().token);sq.moving={}
sq.bodies={true};assert(not review().token);sq.bodies={}
vehicles={{getX=function()return 100 end,getY=function()return 100 end}};assert(not review().token);vehicles={}
sq.outside=false;assert(not review().token);sq.outside=true
local Records=require 'TSBAstroluxStructure/Records';Records.state().tower={x=100,y=100,combinedSize=12};assert(not review().token);Records.state().tower=nil
local journal=ModData.getOrCreate('TSBAstroluxReleasePlacements.v1');journal.held={x=100,y=100,status='hold'};assert(not review().token);journal.held=nil
local missing=squares['113:113'];squares['113:113']=nil;assert(not review().token);squares['113:113']=missing
a=review();fence.name='different';assert(not M.execute(p,a.token));assert(removals==1)
a=review();fence.index=99;assert(not M.execute(p,a.token));fence.index=1
a=review();local original=sq.objects[2];sq.objects[2]=nil;fence=object(sq,'different');assert(not M.execute(p,a.token));assert(removals==1)
a=review();object(sq);assert(not M.execute(p,a.token));assert(removals==1)
a=review();now=now+60001;assert(not M.execute(p,a.token))
a=review();p.access='none';assert(not M.execute(p,a.token));assert(not M.scan(p,100,100));p.access='admin'
a=review();p.x=1000;assert(not M.execute(p,a.token));p.x=98
p.dead=true;assert(not M.scan(p,100,100));p.dead=false
assert(not M.scan(p,0/0,100));assert(not M.scan(p,100.5,100))
a=review();assert(M.execute(p,a.token));assert(removals==3 and #sq.objects==1)
fence=object(sq);a=review();local oldUser=p.getUsername;p.getUsername=function()return 'other'end;assert(not M.execute(p,a.token));p.getUsername=oldUser;assert(M.execute(p,a.token))
object(sq);object(sq);a=review();local remove=sq.transmitRemoveItemFromSquare;local calls=0
sq.transmitRemoveItemFromSquare=function(self,o,expand)calls=calls+1;if calls==2 then error('native failure')end;return remove(self,o,expand)end
local ok,why=M.execute(p,a.token);assert(not ok and why:find('after 1 objects',1,true))
assert(ModData.getOrCreate('TSBAstroluxTerrainAudit.v1')[a.token].status=='partial')
print('PASS terrain: inspection is read-only; exact reviewed removal, floors retained, protection gates, changed site, expiry, replay, admin/proximity and input validation')
