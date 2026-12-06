-- Explicit administrator repair; never periodically recreate player furniture.
local M={}
local function name(o)local s=o:getSprite();return s and s:getName()end
local function owner(o)local md=o:getModData();return md.movableData and md.movableData.TSBAstroluxFurnishingV1 end
function M.apply(r,player)
 local layout=require 'TSBAstroluxStructure/DefaultFurnishings12'
 local missing={};local lamps={};local squares={};local offsets={}
 local edges={['0']='east',['1']='east',['2']='south',['3']='south',['4']='west',['5']='west',['6']='north',['7']='north'}
 for _,e in ipairs(layout.objects)do
  local rugIndex=e.sprite:match('^TSBAstroluxLogoRug_([0-7])$')
  assert(not(rugIndex and r.closedEntrances and r.closedEntrances[edges[rugIndex]]),'Open all entrances before restoring rugs')
  local fullSq=assert(getCell():getGridSquare(r.x+e.dx,r.y+e.dy,0),'Furnishing square unloaded')
  local objects=fullSq:getObjects()
  for i=0,objects:size()-1 do local o=objects:get(i);local own=owner(o)
   if own and own.tower==r.id and name(o)==e.sprite then offsets[#offsets+1]={o=o,value=e.renderYOffset or 0}end
  end
  if e.sprite:match('^TSBAstroluxLogoRug_[0-7]$')or e.sprite:match('^furniture_seating_indoor_03_13[2-5]$')then
   local sq=assert(getCell():getGridSquare(r.x+e.dx,r.y+e.dy,0),'Furnishing square unloaded')
   local found=0;local list=sq:getObjects()
   for i=0,list:size()-1 do local o=list:get(i)
    if name(o)==e.sprite then local own=owner(o);assert(own and own.tower==r.id,'Unowned furniture occupies a repair slot');found=found+1 end
   end
   assert(found<=1,'Duplicate furniture requires inspection')
   if found==0 then
    assert(sq:getMovingObjects():size()==0 and sq:getStaticMovingObjects():size()==0 and sq:getWorldObjects():size()==0,'Repair slot is occupied')
    for i=0,list:size()-1 do local o=list:get(i);local md=o:getModData();local own=owner(o);local h=md.TSBAstroluxNativeHelperV1
     assert(o==sq:getFloor()or md.TSBAstroluxStructure==r.id or(own and own.tower==r.id)or(h and h.owner==r.id),'Unrelated object occupies a repair slot')
    end
    missing[#missing+1]=e
   end
   squares[sq]=true
  end
 end
 local lampSq=assert(getCell():getGridSquare(r.x+9,r.y+9,0),'Lamp square unloaded')
 local list=lampSq:getObjects()
 for i=0,list:size()-1 do local o=list:get(i);local own=owner(o)
  if name(o)=='lighting_indoor_02_33'and own and own.tower==r.id then lamps[#lamps+1]=o end
 end
 assert(#lamps<=1,'Duplicate retired lamps require inspection')
 local profile={width=12,height=12,objects=missing}
 local prepared,why=require('AstroluxBayTest/ShowroomFurnishings12').prepare({x=r.x,y=r.y,replacementProfile=profile})
 assert(prepared,why)
 local made={}
 local ok,err=pcall(function()
  for _,slot in ipairs(prepared)do
   assert(slot.props:canPlaceMoveableInternal(nil,slot.sq,slot.item),'Native furniture geometry rejected repair')
   local before={};local objects=slot.sq:getObjects();for i=0,objects:size()-1 do before[objects:get(i)]=true end
   made[#made+1]={sq=slot.sq,before=before}
   local o=slot.props:placeMoveableInternal(player,slot.sq,slot.item,slot.entry.sprite)
   assert(o and o:getObjectIndex()>=0,'Repair insertion failed')
   o:setRenderYOffset(slot.entry.renderYOffset or 0)
   local md=o:getModData();md.movableData=md.movableData or {};md.movableData.TSBAstroluxFurnishingV1={tower=r.id,repair=true}
   o:transmitModData();slot.sq:RecalcAllWithNeighbours(true)
  end
 end)
 if not ok then
  for i=#made,1,-1 do local a=made[i];local objects=a.sq:getObjects()
   for j=objects:size()-1,0,-1 do local o=objects:get(j);if not a.before[o]then a.sq:transmitRemoveItemFromSquare(o,false)end end
  end
  error(err)
 end
 for _,o in ipairs(lamps)do o:setActive(false,false,true);lampSq:transmitRemoveItemFromSquare(o,false);assert(o:getObjectIndex()<0,'Lamp removal failed')end
 for sq in pairs(squares)do require('TSBAstroluxStructure/ReleaseRugOrder').repair(sq);sq:RecalcAllWithNeighbours(true)end
 lampSq:RecalcAllWithNeighbours(true)
 for _,entry in ipairs(offsets)do entry.o:setRenderYOffset(entry.value)end
 -- Publish the final native offsets as well as restored inventory, without losing parts.
 require('TSBAstroluxStructure/ReleaseAssembly').publish(r)
 local rugs,couches=0,0
 for _,e in ipairs(layout.objects)do
  local rug=e.sprite:match('^TSBAstroluxLogoRug_[0-7]$');local couch=e.sprite:match('^furniture_seating_indoor_03_13[2-5]$')
  if rug or couch then local sq=getCell():getGridSquare(r.x+e.dx,r.y+e.dy,0);local objects=sq:getObjects();local count=0
   for i=0,objects:size()-1 do local o=objects:get(i);local own=owner(o);if own and own.tower==r.id and name(o)==e.sprite then count=count+1 end end
   if count~=1 then r.status='hold';error('Furniture verification failed; held for inspection')end
   if rug then rugs=rugs+1 else couches=couches+1 end
  end
 end
 assert(rugs==8 and couches==4,'Unexpected furnishing template')
 print('[Astrolux decor audit] '..r.id..' rugs='..rugs..' couchParts='..couches..' obsoleteLamp=0')
 r.decorRepair={revision='20261205',restored=#missing,lampsRemoved=#lamps}
 print('[Astrolux decor repair] '..r.id..' restored='..#missing..' lampsRemoved='..#lamps)
 return #missing,#lamps
end
return M
