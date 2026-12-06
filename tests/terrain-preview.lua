package.path='mods/PZ_TSB_AstroluxStructure/42/media/lua/client/?.lua;'..package.path
package.loaded['ISUI/ISPanel']=true
local lines={};local zoom=1;local offset=0
getCore=function()return{getScreenWidth=function()return 1920 end,getScreenHeight=function()return 1080 end}end
isoToScreenX=function(_,x,y,z)assert(z==0);return (x-y)*32/zoom+offset end
isoToScreenY=function(_,x,y,z)return (x+y)*16/zoom end
ISPanel={new=function()return{initialise=function()end,addToUIManager=function()end,backMost=function(self)self.behind=true end,setWidth=function()end,setHeight=function()end,drawLine=function(_,tex,x,y,x2,y2,w,a,r,g,b)lines[#lines+1]={x,y,x2,y2}end}end}
local p=require('TSBAstroluxStructure/TerrainPreview').open(100,200)
assert(p.wantMouseEvents==false and p.behind,'Preview must not consume mouse or cover dialogs')
p:render();assert(#lines==8,'Both four-sided boundaries remain visible')
assert(lines[1][1]==isoToScreenX(0,99,199,0) and lines[1][3]==isoToScreenX(0,114,199,0),'Clearing border uses exact tile edges')
assert(lines[5][1]==isoToScreenX(0,100,200,0) and lines[5][3]==isoToScreenX(0,113,200,0),'Building is 13 tiles')
local before=lines[1][1];lines={};zoom=2;offset=17;p:render()
assert(lines[1][1]~=before and lines[1][1]==isoToScreenX(0,99,199,0),'Preview follows camera and zoom at fixed world coordinates')
print('PASS terrain preview: exact fixed bounds, camera/zoom projection, noninteractive layer behind review and confirmation')
