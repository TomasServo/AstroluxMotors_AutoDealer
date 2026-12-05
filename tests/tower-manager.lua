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
local sent={};local prepared=false
package.loaded['TSBAstroluxStructure/ReleaseClient']={send=function(c,a)sent[#sent+1]={c=c,a=a}end,start=function(v)prepared=v end}
local M=require 'TSBAstroluxStructure/TowerManager'
TSBAstroluxReleaseSites={{id='a',x=100,y=100,status='ready',releaseTower=1}}
M.open();panel:prerender();assert(#list.items==1 and buttons[4].enabled and buttons[4].title:find('Add North'))
buttons[4].fn();assert(sent[#sent].a.id=='a'and sent[#sent].a.edge=='north'and sent[#sent].a.enabled)
assert(not TSBAstroluxReleaseSites[1].northCarCubesEnabled,'Wait for authoritative update')
TSBAstroluxReleaseSites={{id='a',x=100,y=100,status='ready',releaseTower=1,northCarCubesEnabled=true}}
panel:prerender();assert(buttons[4].title:find('Remove North'))
x=130;panel:prerender();assert(not buttons[4].enabled);x=105
admin=false;panel:prerender();assert(not buttons[4].enabled and not buttons[6].enabled);local count=#sent;buttons[4].fn();assert(#sent==count)
admin=true;buttons[1].fn();assert(prepared==true and panel.closed,'Placement begins with terrain inspection')
print('PASS unified manager: single site-preparation workflow, authoritative cube refresh, selected tower routing and revoked/out-of-range action gating')
