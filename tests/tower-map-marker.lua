package.path='mods/PZ_TSB_AstroluxStructure/42/media/lua/client/?.lua;'..package.path
package.loaded['ISUI/Maps/ISWorldMap']=true
local registration;MapSymbolDefinitions={getInstance=function()return{addTexture=function(_,...)registration={...}end}end}
local shown=0;local allowed=true;local symbols={};local api={}
function api:getSymbolCount()return #symbols end
function api:getSymbolByIndex(i)return symbols[i+1]end
function api:addTexture(id,x,y)
 local s={id=id,x=x,y=y}
 function s:isTexture()return true end;function s:getSymbolID()return self.id end
 function s:getWorldX()return self.x end;function s:getWorldY()return self.y end
 function s:setRGBA(...)self.rgba={...}end;function s:setAnchor(...)self.anchor={...}end;function s:setScale(v)self.scale=v end
 symbols[#symbols+1]=s;return s
end
ISMap={SCALE=.5};ISWorldMap_instance={mapAPI={getSymbolsAPIv2=function()return api end}}
ISWorldMap={IsAllowed=function()return allowed end,ShowWorldMap=function(_,x,y)shown=shown+1;assert(x>=106 and y==206)end}
getSpecificPlayer=function()return{Say=function()end}end
local M=require 'TSBAstroluxStructure/TowerMapMarker'
assert(registration[2]=='media/textures/Item_TSBAstroluxMotorsSign.png')
M.mark({x=100,y=200});assert(#symbols==1 and symbols[1].x==106 and symbols[1].y==206)
M.mark({x=100,y=200});assert(#symbols==1,'Repeated action must not duplicate')
package.loaded['TSBAstroluxStructure/TowerMapMarker']=nil;M=require 'TSBAstroluxStructure/TowerMapMarker'
M.mark({x=100,y=200});assert(#symbols==1,'Reload preserves existing native symbol')
M.mark({x=130,y=200});assert(#symbols==2)
allowed=false;M.mark({x=140,y=200});assert(#symbols==2 and shown==4)
print('PASS map marker: native neon asset registration, tower center, per-tower isolation, duplicate/reload and map access checks')
