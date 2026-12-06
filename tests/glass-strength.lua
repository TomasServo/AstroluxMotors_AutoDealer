package.path='mods/PZ_TSB_AstroluxStructure/42/media/lua/server/?.lua;'..package.path
function isClient()return false end
local records={{id='tower',status='ready',x=100,y=100,combinedSize=12}}
package.preload['TSBAstroluxStructure/Records']=function()return {all=function()return records end}end
local callbacks={}
Events={}
for _,name in ipairs({'LoadGridsquare','OnObjectAdded','OnTick'})do Events[name]={Add=function(f)callbacks[name]=f end}end
function instanceof(o,t)return o.kind==t end
local function pane(h,kind,owner,x)
 local o={health=h,kind=kind or 'IsoWindow',md={TSBAstroluxStructure=owner or 'tower',TSBAstroluxStructureKind='window'},syncs=0}
 function o:getModData()return self.md end
 function o:getSquare()return {getX=function()return x or 100 end,getY=function()return 100 end,getZ=function()return self.z or 0 end}end
 function o:isDestroyed()return self.broken==true end
 function o:getHealth()return self.health end
 function o:setHealth(v)self.health=v end
 function o:setSmashed(v)self.broken=v;self.health=self.baseHealth or 50 end
 function o:setGlassRemoved(v)self.glassRemoved=v end
 function o:transmitModData()end
 function o:sync()self.syncs=self.syncs+1 end
 return o
end
local G=require 'TSBAstroluxStructure/GlassStrength'
local a=pane(50);assert(G.apply(a) and a.health==25000 and a.syncs==1)
assert(not G.apply(a) and a.health==25000 and a.syncs==1)
a.health=24990;assert(not G.apply(a) and a.health==24990)
-- Persisted object state must not multiply again after reload.
package.loaded['TSBAstroluxStructure/GlassStrength']=nil;G=require 'TSBAstroluxStructure/GlassStrength'
assert(not G.apply(a) and a.health==24990)
local damaged=pane(20);assert(G.apply(damaged) and damaged.health==25000)
local double=pane(100);double.baseHealth=100;assert(G.apply(double) and double.health==50000)
local entrance=pane(50);entrance.md.TSBAstroluxStructureKind='entranceWindow';assert(G.apply(entrance))
for _,o in ipairs({pane(50,'IsoDoor'),pane(50,'IsoWindow','foreign'),pane(50,nil,nil,500)})do assert(not G.apply(o))end
local high=pane(50);high.z=8;assert(not G.apply(high))
local below=pane(50);below.z=-1;assert(not G.apply(below))
local broken=pane(50);broken.broken=true;assert(G.apply(broken) and broken.health==25000 and not broken.broken)
local decorative=pane(50);decorative.md.TSBAstroluxStructureKind='glassFrameVisual';assert(not G.apply(decorative))
local fresh=pane(50);callbacks.OnObjectAdded(fresh);assert(fresh.health==25000)
local sq={getObjects=function()return {size=function()return 1 end,get=function()return fresh end}end}
callbacks.LoadGridsquare(sq);assert(fresh.health==25000)
print('PASS: 50x prior strength, full initial repair, subsequent damage preservation, reload idempotence, entrance glass, event paths and exclusions for foreign/decorative/non-window objects')
