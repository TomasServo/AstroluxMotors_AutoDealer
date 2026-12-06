package.loaded['TSBAstroluxStructure/PlacementGlass']={clean=function()end}
package.loaded['TSBAstroluxVend/ParkingLayout']={apply=function()return true end}
package.loaded['TSBAstroluxVend/ParkingCleanup']={placed=function()end}
local clock=1000;local admin=true;local floor=true;local prepared=true;local clearOK=true;local buildOK=true
local cleared=0;local built=0;local replies={};local records={};local journal={}
function isClient()return false end;function isServer()return true end;function getTimestampMs()return clock end
Events=setmetatable({},{__index=function()return{Add=function()end}end})
ModData={getOrCreate=function()return journal end}
package.loaded['TSBAstroluxStructure/ReleaseAccess']={allowed=function()return admin end}
package.loaded['TSBAstroluxStructure/Records']={all=function()return records end}
package.loaded['TSBAstroluxStructure/ReleaseFloor']={preflight=function()return floor,'floor failed' end}
package.loaded['TSBAstroluxStructure/DefaultFurnishings12']={}
package.loaded['AstroluxBayTest/ShowroomFurnishings12']={prepare=function()return prepared,'furnishings failed' end}
local terrain={pending={}}
terrain.execute=function(p,token)terrain.pending.tester=nil;if not clearOK then return nil,'site changed' end;cleared=cleared+1;return 'cleared' end
package.loaded['TSBAstroluxStructure/TerrainManager']=terrain
package.loaded['AstroluxBayTest/ShowroomBuilder12']={place=function(p,x,y,options)assert(cleared>0);built=built+1;if not buildOK then error('builder refused')end;local r={id='structure:'..x..':'..y,x=x,y=y};records[#records+1]=r;return r end}
package.loaded['TSBAstroluxStructure/ReleaseAssembly']={finish=function()end,publish=function()end}
function sendServerCommand(p,channel,kind,data)if data then replies[#replies+1]=data end end
local p={getUsername=function()return 'tester'end}
local M=dofile('mods/PZ_TSB_AstroluxStructure/42/media/lua/server/TSBAstroluxStructure/ReleasePlacement.lua')
local function attempt()clock=clock+300;M.handle(p,'terrainPlace',{token='reviewed'});return replies[#replies]end
local function review()terrain.pending.tester={token='reviewed',expires=clock+60000,scan={x=100,y=200}}end
review();admin=false;assert(not attempt().ok and cleared==0);admin=true
floor=false;assert(not attempt().ok and cleared==0);floor=true
prepared=false;assert(not attempt().ok and cleared==0);prepared=true
clearOK=false;assert(not attempt().ok and cleared==0 and built==0);clearOK=true
review();assert(attempt().ok and cleared==1 and built==1 and records[1].status=='ready')
assert(not attempt().ok and cleared==1 and built==1,'Consumed review cannot replay')
review();buildOK=false;assert(not attempt().ok and cleared==2 and built==2)
local hold=false;for _,v in pairs(journal)do if v.status=='hold'then hold=true end end;assert(hold,'Failed construction remains held for inspection')
print('PASS terrain placement: authorized single operation, preflight before clearing, changed-site refusal, no replay and construction failure hold')
