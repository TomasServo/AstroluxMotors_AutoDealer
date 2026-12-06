package.path='mods/PZ_TSB_AstroluxStructure/42/media/lua/client/?.lua;'..package.path
for _,n in ipairs({'ISUI/ISPanel','ISUI/ISScrollingListBox','ISUI/ISButton','ISUI/ISModalRichText'})do package.loaded[n]=true end
UIFont={Small=1,Medium=2}
local fh=28
getTextManager=function()return{getFontHeight=function()return fh end,MeasureStringX=function(_,font,s)return #s*fh*.55 end}end
local panel;local buttons={};local list
ISPanel={new=function(_,x,y,w,h)panel={width=w,height=h,initialise=function()end,addToUIManager=function()end,removeFromUIManager=function()end,addChild=function()end,drawText=function(self,s,x,y,r,g,b,a,font)assert(x+#s*fh*.55<=self.width,'Panel text fits');assert(y+fh<=self.height)end};return panel end,prerender=function()end}
ISButton={new=function(_,x,y,w,h,title,parent,fn)assert(w>=#title*fh*.55+12,'Button label fits');assert(h>=fh+8);assert(x+w<=parent.width and y+h<=parent.height);local b={fn=fn,initialise=function()end,setEnable=function(self,v)self.enabled=v end};buttons[#buttons+1]=b;return b end}
ISScrollingListBox={new=function(_,x,y,w,h)list={width=w,items={},initialise=function()end,addItem=function(self,s,r)self.items[#self.items+1]={item=r}end,drawText=function(self,s,x,y)assert(x+#s*fh*.55<=self.width,'Terrain reason fits')end};return list end}
package.loaded['TSBAstroluxStructure/ReleaseClient']={send=function()error('Inspection rendering must not send a command')end}
local M=require 'TSBAstroluxStructure/TerrainPanel'
local removed=0
package.loaded['TSBAstroluxStructure/TerrainPreview']={open=function(x,y)assert(x==13575 and y==3075);return{removeFromUIManager=function()removed=removed+1 end}end}
for _,size in ipairs({14,28,36})do
 fh=size;buttons={}
 M.open({x=13575,y=3075,clearable=3,blocked=25,total=28,rows={{x=13576,y=3077,z=0,clearable=false,label='e_newgrass_1_29 | Special object: Grass'}}})
 panel:prerender();assert(not buttons[2].enabled and not buttons[3].enabled)
 assert(list:doDrawItem(0,list.items[1],false)==list.itemheight)
end
assert(removed==2,'Replacing review removes previous footprint')
panel:removeFromUIManager();panel:removeFromUIManager();assert(removed==3,'Close removes footprint once')
print('PASS terrain layout: readable button labels, header, full object reason at normal and large fonts; protected site actions disabled')
