-- Explicit floor-only paving of the reviewed 15x15 square. Preserve original
-- terrain in the tower's removal journal, including diagonal cut-floor cells.
local M={material='floors_interior_tilesandwood_01_29'}
local L=require 'AstroluxDiagonalLab/FloorLayout'
local function name(o)local s=o and o:getSprite();return s and s:getName()end
local function refresh(sq,o)sq:RecalcAllWithNeighbours(true);o:transmitUpdatedSpriteToClients();o:transmitModData()end
function M.apply(r)
 if r.concreteSurround then return 0 end
 assert(r.flooring and not r.flooring.hold,'Floor journal unavailable')
 local journal={};for _,t in ipairs(r.flooring.tiles)do journal[t.x..':'..t.y]=t end
 local pending={};local exterior={}
 for dx=-1,13 do for dy=-1,13 do
  local sq=assert(getCell():getGridSquare(r.x+dx,r.y+dy,0),'Load the complete paving square')
  local floor=assert(sq:getFloor(),'Ground floor missing');local old=name(floor)
  local md=floor:getModData();local t=journal[(r.x+dx)..':'..(r.y+dy)]
  local target
  if dx>=0 and dx<12 and dy>=0 and dy<12 then
   assert(t and md.TSBAstroluxFlooring==r.id and old==t.to,'Showroom floor was changed; paving stopped')
   target=assert(L.target(dx,dy,M.material))
  else
   assert(not md.TSBAstroluxFlooring and type(old)=='string'and(old:match('^blends_natural_01_%d+$')or old:match('^blends_street_01_%d+$')),'Protected exterior floor; paving stopped')
   target=M.material
  end
  local sprite=assert(getSprite(target),'Concrete asset unavailable')
  assert(sprite:getName()==target and sprite:getProperties():has(IsoFlagType.solidfloor),'Invalid concrete floor asset')
  if old~=target then
   local entry={sq=sq,obj=floor,oldSprite=floor:getSprite(),old=old,owner=md.TSBAstroluxFlooring,tile=t,target=target,sprite=sprite}
   pending[#pending+1]=entry
   if not t then exterior[#exterior+1]={x=r.x+dx,y=r.y+dy,from=old,to=target,owner=md.TSBAstroluxFlooring}end
  end
 end end
 local undo={}
 local ok,err=pcall(function()
  for _,e in ipairs(pending)do
   assert(e.sq:getFloor()==e.obj and name(e.obj)==e.old,'Floor changed during paving')
   undo[#undo+1]=e;e.obj:setSprite(e.sprite);e.obj:getModData().TSBAstroluxFlooring=r.id
   if e.tile then e.tile.to=e.target end
   refresh(e.sq,e.obj)
  end
 end)
 if not ok then
  local clean=true
  for i=#undo,1,-1 do local e=undo[i]
   if not pcall(function()e.obj:setSprite(e.oldSprite);e.obj:getModData().TSBAstroluxFlooring=e.owner;if e.tile then e.tile.to=e.old end;refresh(e.sq,e.obj)end)then clean=false end
  end
  if not clean then r.flooring.hold=true;r.status='hold'end
  error(err)
 end
 r.concreteSurround={material=M.material,tiles=exterior}
 print('[Astrolux concrete] '..r.id..' changed='..#pending..' exteriorJournal='..#exterior)
 return #pending
end
return M
