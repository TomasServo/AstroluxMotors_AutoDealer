-- Local, temporary inspection only. Never edits records or sends commands.
local Access=require 'TSBAstroluxStructure/ReleaseAccess'
local M={}
function M.close()
 if M.panel then M.panel:removeFromUIManager()end
 M.panel=nil;M.id=nil;M.level=nil
end
local function valid(r)
 local p=getSpecificPlayer(0)
 return Access.allowed(p) and r and r.status=='ready' and p:getZ()==0
  and p:getX()>=r.x-3 and p:getX()<=r.x+15
  and p:getY()>=r.y-3 and p:getY()<=r.y+15
end
function M.levelFor(r)
 if not M.id or r.id~=M.id then return nil end
 if not valid(r)then M.close();return nil end
 return M.level
end
function M.open(r)
 if not valid(r)then return false end
 require 'ISUI/ISPanel'
 require 'ISUI/ISButton'
 M.close();M.id=r.id;M.level=0
 local fh=getTextManager():getFontHeight(UIFont.Small)
 local bh=math.max(32,fh+12)
 local w=math.max(560,getTextManager():MeasureStringX(UIFont.Small,'Temporary view: enabled rear cubes only.')+32)
 local panel=ISPanel:new(40,math.max(40,getCore():getScreenHeight()-(fh*3+bh*2+100)),w,fh*3+bh*2+60)
 panel:initialise();panel:addToUIManager();panel.moveWithMouse=true;M.panel=panel
 local function button(x,y,width,label,fn)
  local b=ISButton:new(x,y,width,bh,label,panel,fn);b:initialise();panel:addChild(b)
 end
 local y=fh*3+24;local cw=(w-40)/3
 for i=0,2 do
  local level=i
  button(10+i*(cw+10),y,cw,'Level '..(i+1),function()M.level=level end)
 end
 button(10,y+bh+10,w-20,'Close Inspection / Restore Tower',M.close)
 panel.prerender=function(self)
  local current
  for _,site in ipairs(require('TSBAstroluxStructure/ReleaseSites').all())do if site.id==M.id then current=site;break end end
  if not valid(current)then M.close();return end
  ISPanel.prerender(self)
  self:drawText('Car Cube Inspection - Level '..(M.level+1),10,10,1,1,1,1,UIFont.Small)
  self:drawText('Temporary view: enabled rear cubes only.',10,14+fh,.8,.9,1,1,UIFont.Small)
  self:drawText('Saved tower settings are unchanged.',10,18+fh*2,.8,.9,1,1,UIFont.Small)
 end
 return true
end
if Events and Events.OnDisconnect then Events.OnDisconnect.Add(M.close)end
return M
