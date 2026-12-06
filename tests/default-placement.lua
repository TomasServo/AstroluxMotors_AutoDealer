isClient=function()return false end;isServer=function()return true end
Events={OnInitGlobalModData={Add=function()end},OnTick={Add=function()end}}
local data,records={},{}
ModData={getOrCreate=function(k)data[k]=data[k]or {};return data[k]end}
local function list(t)return {size=function()return #t end,get=function(_,i)return t[i+1]end}end
local floor={};local obj={removed=false,getObjectIndex=function(s)return s.removed and -1 or 1 end}
local loaded,protected,placed,cleaned,cleared,queued=true,false,0,0,0,0
local sq={getFloor=function()return floor end,getObjects=function()return list(obj.removed and {floor}or{floor,obj})end,getBrokenGlass=function()end,transmitRemoveItemFromSquare=function(_,o)o.removed=true;cleared=cleared+1 end,RecalcAllWithNeighbours=function()end}
getCell=function()return {getGridSquare=function(_,x,y,z)if not loaded then return end;if z==0 then return x==13574 and y==3076 and sq or {getFloor=function()return floor end,getObjects=function()return list({floor})end}end end}end
local p={isDead=function()return false end,getZ=function()return 0 end,getX=function()return 13573 end,getY=function()return 3076 end}
package.loaded['TSBAstroluxStructure/Records']={all=function()return records end}
package.loaded['TSBAstroluxStructure/TerrainManager']={eligible=function()return not protected end}
local blocked=false
package.loaded['AstroluxBayTest/ShowroomBuilder12']={previewDefault=function(_,ignored)assert(ignored[obj]or obj.removed);if blocked then return nil,'occupied'end;return {}end,placeDefault=function()placed=placed+1;local r={x=13574,y=3076,id='tower',combinedSize=12};records={r};return r end}
package.loaded['TSBAstroluxStructure/ReleaseFloor']={preflight=function()return true end}
package.loaded['TSBAstroluxStructure/DefaultFurnishings12']={}
package.loaded['AstroluxBayTest/ShowroomFurnishings12']={prepare=function()return {}end}
package.loaded['TSBAstroluxStructure/ReleaseAssembly']={finish=function()end,publish=function()end}
package.loaded['TSBAstroluxStructure/PlacementGlass']={clean=function()cleaned=cleaned+1 end}
package.loaded['TSBAstroluxVend/ParkingLayout']={apply=function()return true end}
package.loaded['TSBAstroluxVend/ParkingCleanup']={placed=function()queued=queued+1 end}
package.loaded['TSBAstroluxStructure/ReleasePlacement']={broadcast=function()end}
local M=dofile('mods/PZ_TSB_AstroluxStructure/42/media/lua/server/TSBAstroluxStructure/DefaultPlacement.lua')
M.initialize();assert(data[M.key].status=='pending')
loaded=false;assert(not M.attempt(p)and cleared==0 and placed==0)
loaded=true;protected=true;assert(not M.attempt(p)and cleared==0)
protected=false;blocked=true;assert(not M.attempt(p)and cleared==0)
blocked=false;assert(M.attempt(p));assert(placed==1 and cleared==1 and cleaned==1 and queued==1)
M.initialize();assert(not M.attempt(p)and placed==1 and cleared==1)
records={};assert(not M.attempt(p),'completed placement is not recreated after deletion')
data[M.key]={status='placing'};M.initialize();assert(data[M.key].status=='hold'and not M.attempt(p))
data={};records={};obj.removed=false;M.initialize();assert(M.attempt(p)and placed==2,'independent world gets its own placement')
print('PASS default site: unloaded/protected/blocked defer without clearing; one placement per world; no duplicate or deletion resurrection; interrupted hold; glass and parking lifecycle hooks')
