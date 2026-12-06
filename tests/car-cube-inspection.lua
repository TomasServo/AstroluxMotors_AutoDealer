package.path='mods/PZ_TSB_AstroluxStructure/42/media/lua/client/?.lua;mods/PZ_TSB_AstroluxStructure/42/media/lua/shared/?.lua;'..package.path
for _,n in ipairs({'ISUI/ISPanel','ISUI/ISScrollingListBox','ISUI/ISButton'})do package.loaded[n]=true end
function isClient()return true end;function isServer()return false end
local admin=true;local x=105
local p={isDead=function()return false end,getAccessLevel=function()return admin and 'admin'or'none'end,getX=function()return x end,getY=function()return 105 end,getZ=function()return 0 end}
getSpecificPlayer=function()return p end
UIFont={Medium=1,Small=2}
getTextManager=function()return{getFontHeight=function()return 28 end,MeasureStringX=function(_,font,text)return #text*15 end}end
local panel;local buttons={};local list
ISPanel={new=function()panel={children={},initialise=function()end,addToUIManager=function()end,removeFromUIManager=function(self)self.closed=true end,drawText=function()end,addChild=function(self,c)self.children[#self.children+1]=c end};return panel end,prerender=function()end}
ISButton={new=function(_,x,y,w,h,title,parent,fn)local b={title=title,fn=fn,initialise=function()end,setEnable=function(self,v)self.enabled=v end,setTitle=function(self,v)self.title=v end};buttons[#buttons+1]=b;return b end}
ISScrollingListBox={new=function()list={items={},selected=1,initialise=function()end,clear=function(self)self.items={}end,addItem=function(self,text,item)self.items[#self.items+1]={item=item}end};return list end}

local records={{id='a',x=100,y=100,status='ready'}}
package.loaded['TSBAstroluxStructure/ReleaseSites']={all=function()return records end}
getCore=function()return{getScreenHeight=function()return 1080 end}end
local disconnect
Events={OnDisconnect={Add=function(fn)disconnect=fn end}}
local M=require 'TSBAstroluxStructure/CarCubeInspection'
assert(M.open(records[1]) and M.levelFor(records[1])==0)
assert(M.levelFor({id='b',x=100,y=100,status='ready'})==nil)
buttons[3].fn();assert(M.levelFor(records[1])==2)
assert(records[1].northCarCubesEnabled==nil and records[1].westCarCubesEnabled==nil)
buttons[4].fn();assert(M.levelFor(records[1])==nil and panel.closed)
M.open(records[1]);admin=false;panel:prerender();assert(M.id==nil and panel.closed)
assert(not M.open(records[1]));admin=true
M.open(records[1]);x=130;assert(M.levelFor(records[1])==nil and panel.closed);x=105
M.open(records[1]);records={};panel:prerender();assert(M.id==nil)
records={{id='a',x=100,y=100,status='ready'}};M.open(records[1]);disconnect();assert(M.id==nil)
print('PASS inspection: local tiers, exact tower isolation, close restoration, denied access, revocation, range, deleted site and disconnect')
