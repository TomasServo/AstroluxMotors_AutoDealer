require 'ISUI/ISPanel'
require 'ISUI/ISScrollingListBox'
require 'ISUI/ISButton'
local Access=require 'TSBAstroluxStructure/ReleaseAccess'
local M={}
function M.open()
 local p=getSpecificPlayer(0);if not Access.allowed(p)then return end
 if M.panel then M.panel:removeFromUIManager()end
 local panel=ISPanel:new(80,80,820,490);panel:initialise();panel:addToUIManager();panel.moveWithMouse=true;M.panel=panel
 local client=require 'TSBAstroluxStructure/ReleaseClient'
 local list=ISScrollingListBox:new(12,110,796,220);list:initialise();panel:addChild(list)
 local function selected()local v=list.items[list.selected];return v and v.item end
 local function button(x,y,w,label,fn)local b=ISButton:new(x,y,w,28,label,panel,fn);b:initialise();panel:addChild(b);return b end
 button(12,50,260,'Prepare & Place Tower...',function()panel:removeFromUIManager();client.start(true)end)
 button(282,50,260,'Inspect Held Placements',function()client.send('holds');panel:removeFromUIManager()end)
 button(552,50,256,'Delete Nearby Tower...',function()client.send('reviewDeleteNearby');panel:removeFromUIManager()end)
 local function cube(edge)
  local r=selected();if not r or not Access.allowed(getSpecificPlayer(0))then return end
  client.send('setting',{id=r.id,setting='carCubes',edge=edge,enabled=not(r[edge..'CarCubesEnabled']==true)})
 end
 local north=button(12,345,390,'North-facing car cubes',function()cube('north')end)
 local west=button(412,345,396,'West-facing car cubes',function()cube('west')end)
 local marker=button(12,390,390,'Mark Tower on My Map',function()local r=selected();if r then panel:removeFromUIManager();require('TSBAstroluxStructure/TowerMapMarker').mark(r)end end)
 local delete=button(412,390,396,'Delete Selected Tower...',function()local r=selected();if r then client.send('reviewDelete',{id=r.id});panel:removeFromUIManager()end end)
 button(12,445,390,'Refresh Towers',function()client.send('sites')end)
 button(412,445,396,'Close',function()panel:removeFromUIManager()end)
 local lastRows
 panel.prerender=function(self)
  ISPanel.prerender(self)
  self:drawText('Astrolux Tower Manager',12,12,1,1,1,1,UIFont.Medium)
  self:drawText('Select a nearby tower below. New sites start with inspection; nothing is cleared automatically.',12,88,.8,.9,1,1,UIFont.Small)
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
  north:setEnable(ready==true);west:setEnable(ready==true)
  north:setTitle((r and r.northCarCubesEnabled and 'Remove'or'Add')..' North-Facing Car Cubes (3)')
  west:setTitle((r and r.westCarCubesEnabled and 'Remove'or'Add')..' West-Facing Car Cubes (3)')
  marker:setEnable(allowed and r~=nil and r.status=='ready');delete:setEnable(allowed and r~=nil)
 end
 client.send('sites')
end
return M
