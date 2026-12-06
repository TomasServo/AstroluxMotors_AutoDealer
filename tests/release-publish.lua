local base='mods/PZ_TSB_AstroluxStructure/42/media/lua/'
package.path=base..'server/?.lua;'..package.path
function isClient()return false end;function isServer()return true end
local r={id='test',x=0,y=0};local objects={}
local sq={}
local function obj(n,offset)
 local o={n=n,offset=offset}
 function o:getModData()return{movableData={TSBAstroluxFurnishingV1={tower=r.id}}}end
 function o:getObjectIndex()for i,v in ipairs(objects)do if v==self then return i-1 end end;return -1 end
 function o:getRenderYOffset()return self.offset end;function o:setRenderYOffset(v)self.offset=v end
 function o:transmitCompleteItemToClients()assert(self.offset==offset,'Tabletop render offset drifted')end
 return o
end
objects={obj('couch1',0),obj('couch2',0),obj('table',0),obj('tabletop',42)}
local original={};for i,o in ipairs(objects)do original[i]=o end
function sq:getObjects()return{size=function()return #objects end,get=function(_,i)return objects[i+1]end}end
function sq:transmitRemoveItemFromSquare(o,group)
 assert(group==false,'Native removal would delete the other couch/rug piece')
 table.remove(objects,o:getObjectIndex()+1)
 for _,v in ipairs(objects)do v.offset=v.offset-20 end
end
function sq:AddSpecialObject(o,index)table.insert(objects,index+1,o)end
function getCell()return{getGridSquare=function(_,x,y,z)if x==0 and y==0 and z==0 then return sq end end}end
require('TSBAstroluxStructure/ReleaseAssembly').publish(r)
for i,o in ipairs(objects)do assert(o==original[i],'Native object order changed')end
assert(#objects==4 and objects[4].offset==42)
print('PASS publish: exact native removal preserves all multi-tile members, indices and tabletop offsets')
