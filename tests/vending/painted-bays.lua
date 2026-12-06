next=nil
package.path='mods/PZ_TSB_AstroluxStructure/42/media/lua/shared/?.lua;'..package.path
local A=require 'TSBAstroluxVend/SpawnAreas'
local Preview=require 'TSBAstroluxVend/ParkingPreview'
local function script(width,length)
 return {getModel=function()return {}end,getExtents=function()return {x=function()return width end,z=function()return length end}end,getCenterOfMassOffset=function()return {x=function()return 0 end,z=function()return 0 end}end}
end
for _,x in ipairs({13581,13597})do
 local area={x1=x,x2=x+9,y1=3049,y2=3067,heading='E',gap=0,rowGap=0,revision=4}
 local vehicle=script(1.8,4.2);local rx,ry=A.measure(vehicle,'E')
 local function shape(p)return A.footprint(vehicle,'E',p.x+.5,p.y+.5)end
 local region={x1=x-1,x2=x+10,y1=3048,y2=3068}
 local occupied={};local positions={}
 for i=1,12 do
  local p=assert(A.find(area,rx,ry,{region},function(q)for _,b in ipairs(occupied)do if A.overlap(q,b)then return false end end;return true end,shape))
  assert(p.x==x+2 or p.x==x+7);assert((p.y-3050)%3==0 and p.y>=3050 and p.y<=3065)
  assert(A.contains(area,p));positions[i]=p;occupied[#occupied+1]=p
 end
 assert(not A.find(area,rx,ry,{region},function(q)for _,b in ipairs(occupied)do if A.overlap(q,b)then return false end end;return true end,shape),'full bays must not fall back between lines')
 assert(not A.reserve(area,rx,ry,occupied,shape),'reservations must not overflow the grid')
 local reserved={}
 for i=1,12 do local p=assert(A.reserve(area,rx,ry,reserved,shape));assert(p.x==positions[i].x and p.y==positions[i].y);reserved[#reserved+1]=p end
 local preview=Preview.build(A,area,vehicle,region,40);assert(#preview==12)
 for i,p in ipairs(preview)do assert(p.x==positions[i].x and p.y==positions[i].y)end
 local small=A.paintedBays(area,1,1);for i,p in ipairs(small)do assert(p.x==positions[i].x and p.y==positions[i].y)end
 assert(not A.find(area,3,1,{region},function()error('oversized car must not reach clearance')end))
 assert(not A.reserve(area,2,2,{}))
 assert(not A.find(area,2,1,{},function()error('unloaded slots must not reach clearance')end))
 assert(not A.contains(area,{x=x+3,y=3050,rx=2,ry=1,heading='E'}),'old off-grid queued position rejected')
 area.heading='N';assert(not A.find(area,1,2,{region},function()return true end));assert(not A.reserve(area,1,2,{}))
end
print('PASS 12 fixed centers per default row block; equal spacing across car sizes; preview/reservation parity; no full/oversize/unloaded/off-grid fallback')
