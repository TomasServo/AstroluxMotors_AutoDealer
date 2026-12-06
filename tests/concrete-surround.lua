local base='mods/PZ_TSB_AstroluxStructure/42/media/lua/'
package.path=base..'shared/?.lua;'..base..'server/?.lua;'..package.path
IsoFlagType={solidfloor=1}
function getSprite(n)return{getName=function()return n end,getProperties=function()return{has=function()return true end}end}end
local world={};function getCell()return{getGridSquare=function(_,x,y)return world[x..':'..y]end}end
local L=require 'AstroluxDiagonalLab/FloorLayout'
local M=require 'TSBAstroluxStructure/ConcreteSurround'
local fail
local function setup()
 local r={id='test',x=100,y=200,flooring={tiles={}}};world={}
 for dx=-1,13 do for dy=-1,13 do
  local inner=dx>=0 and dx<12 and dy>=0 and dy<12
  local n=inner and L.target(dx,dy,'blends_natural_01_0')or'blends_natural_01_0'
  local o={sprite=getSprite(n),md={TSBAstroluxFlooring=inner and r.id or nil}}
  function o:getSprite()return self.sprite end;function o:getModData()return self.md end
  function o:setSprite(s)if fail then fail=false;error('injected failure')end;self.sprite=s end
  function o:transmitUpdatedSpriteToClients()end;function o:transmitModData()end
  world[(100+dx)..':'..(200+dy)]={getFloor=function()return o end,RecalcAllWithNeighbours=function()end}
  if inner then r.flooring.tiles[#r.flooring.tiles+1]={x=100+dx,y=200+dy,from='blends_natural_01_0',to=n}end
 end end
 return r
end
local r=setup();local n=M.apply(r);assert(n>81 and #r.concreteSurround.tiles==81)
assert(#r.flooring.tiles==144 and M.apply(r)==0)
for _,t in ipairs(r.flooring.tiles)do assert(t.from=='blends_natural_01_0');assert(t.to==L.target(t.x-100,t.y-200,M.material))end
assert(world['98:200']==nil,'Paving escaped bounds')
r=setup();world['99:199']:getFloor().md.TSBAstroluxFlooring='other';assert(not pcall(M.apply,r));assert(not r.concreteSurround)
assert(world['99:200']:getFloor():getSprite():getName()=='blends_natural_01_0','Preflight mutated ground')
r=setup();fail=true;assert(not pcall(M.apply,r));assert(not r.concreteSurround and not r.flooring.hold)
print('PASS concrete: exact 15x15, original-floor journal, interior borders, replay, protected-floor rejection and rollback')
