require 'ISUI/ISPanel'
require 'ISUI/ISScrollingListBox'
require 'ISUI/ISButton'
local Access=require 'TSBAstroluxStructure/ReleaseAccess'
local M={}
function M.open()
 local p=getSpecificPlayer(0);if not Access.allowed(p)then return end
 if M.panel then M.panel:removeFromUIManager()end
 local fh=getTextManager():getFontHeight(UIFont.Small)
 local bh=math.max(32,fh+12);local gap=10
 local col=math.max(390,getTextManager():MeasureStringX(UIFont.Small,'Restore Rugs, Couches & Remove Old Lamp')+28)
 local width=col*2+34;local listY=60+2*(bh+gap)+2*(fh+4)
 local listH=math.max(180,fh*6);local bottom=listY+listH+12
 local panel=ISPanel:new(40,40,width,bottom+5*(bh+gap)+12);panel:initialise();panel:addToUIManager();panel.moveWithMouse=true;M.panel=panel
 local client=require 'TSBAstroluxStructure/ReleaseClient'
 local list=ISScrollingListBox:new(12,listY,width-24,listH);list:initialise();panel:addChild(list)
 local function selected()local v=list.items[list.selected];return v and v.item end
 local function button(x,y,w,label,fn)local b=ISButton:new(x,y,w,bh,label,panel,fn);b:initialise();panel:addChild(b);return b end
 button(12,50,col,'Prepare & Place Tower...',function()panel:removeFromUIManager();client.start(true)end)
 button(22+col,50,col,'Inspect Held Placements',function()client.send('holds');panel:removeFromUIManager()end)
 button(12,50+bh+gap,col,'Delete Nearby Tower...',function()client.send('reviewDeleteNearby');panel:removeFromUIManager()end)
 local function cube(edge)
  local r=selected();if not r or not Access.allowed(getSpecificPlayer(0))then return end
  client.send('setting',{id=r.id,setting='carCubes',edge=edge,enabled=not(r[edge..'CarCubesEnabled']==true)})
 end
 local north=button(12,bottom,col,'North-facing car cubes',function()cube('north')end)
 local west=button(22+col,bottom,col,'West-facing car cubes',function()cube('west')end)
 local marker=button(12,bottom+bh+gap,col,'Show Tower on Map',function()local r=selected();if r then panel:removeFromUIManager();require('TSBAstroluxStructure/TowerMapMarker').mark(r)end end)
 local delete=button(22+col,bottom+bh+gap,col,'Delete Selected Tower...',function()local r=selected();if r then client.send('reviewDelete',{id=r.id});panel:removeFromUIManager()end end)
 local restore=button(12,bottom+2*(bh+gap),col,'Restore Rugs, Couches & Remove Old Lamp',function()local r=selected();if r then client.send('restoreDecor',{id=r.id})end end)
 local pave=button(22+col,bottom+2*(bh+gap),col,'Add Matching Dark Tile Surround',function()local r=selected();if r then client.send('concreteSurround',{id=r.id})end end)
 local inspect=button(12,bottom+3*(bh+gap),col,'Inspect Car Cubes...',function()local r=selected();if r then require('TSBAstroluxStructure/CarCubeInspection').open(r)end end)
 button(12,bottom+4*(bh+gap),col,'Refresh Towers',function()client.send('sites')end)
 button(22+col,bottom+4*(bh+gap),col,'Close',function()panel:removeFromUIManager()end)
 local lastRows
 panel.prerender=function(self)
  ISPanel.prerender(self)
  self:drawText('Astrolux Tower Manager',12,12,1,1,1,1,UIFont.Medium)
  self:drawText('Select a nearby tower below.',12,listY-2*(fh+4),.8,.9,1,1,UIFont.Small)
  self:drawText('Review a new site, then clear and place in one step.',12,listY-(fh+4),.8,.9,1,1,UIFont.Small)
  local rows=isClient()and(TSBAstroluxReleaseSites or {})or require('TSBAstroluxStructure/Records').all()
  if rows~=lastRows then
   local old=selected();local id=old and old.id;list:clear()
   local player=getSpecificPlayer(0)
   for _,r in ipairs(rows)do
    if player and r.releaseTower and(player:getX()-r.x)^2+(player:getY()-r.y)^2<=900 then
     list:addItem('Tower at '..r.x..', '..r.y..' | '..r.status,r)
     if r.id==id then list.selected=#list.items end
    end
   end
   lastRows=rows
  end
  local r=selected();local player=getSpecificPlayer(0);local allowed=Access.allowed(player)
  local ready=allowed and r and r.status=='ready'and player:getZ()==0
   and player:getX()>=r.x-3 and player:getX()<=r.x+15 and player:getY()>=r.y-3 and player:getY()<=r.y+15
  inspect:setEnable(ready==true);north:setEnable(ready==true);west:setEnable(ready==true);restore:setEnable(ready==true);pave:setEnable(ready==true)
  north:setTitle((r and r.northCarCubesEnabled and 'Remove'or'Add')..' North-Facing Car Cubes (3)')
  west:setTitle((r and r.westCarCubesEnabled and 'Remove'or'Add')..' West-Facing Car Cubes (3)')
  marker:setEnable(allowed and r~=nil and r.status=='ready');delete:setEnable(allowed and r~=nil)
 end
 client.send('sites')
end
return M
