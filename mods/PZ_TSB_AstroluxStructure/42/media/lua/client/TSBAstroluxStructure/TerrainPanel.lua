require 'ISUI/ISPanel'
require 'ISUI/ISScrollingListBox'
require 'ISUI/ISButton'
require 'ISUI/ISModalRichText'
local M={}
function M.open(data)
 if M.panel then M.panel:removeFromUIManager()end
 local tm=getTextManager();local fh=tm:getFontHeight(UIFont.Small);local bh=math.max(32,fh+12)
 local summary=data.clearable..' eligible objects | '..data.blocked..' protected blockers | Ground retained'
 local width=math.max(900,tm:MeasureStringX(UIFont.Small,summary)+32,
  tm:MeasureStringX(UIFont.Small,'Clear & Place Tower...')*2+90,
  tm:MeasureStringX(UIFont.Medium,'Astrolux Terrain Manager | '..data.x..', '..data.y)+32)
 local listY=60+4*(fh+4);local listH=math.max(280,fh*10);local footer=listY+listH+12
 local col=(width-34)/2
 local panel=ISPanel:new(40,40,width,footer+fh+16+2*(bh+10)+12);panel:initialise();panel:addToUIManager();panel.moveWithMouse=true;M.panel=panel
 local preview=require('TSBAstroluxStructure/TerrainPreview').open(data.x,data.y)
 local remove=panel.removeFromUIManager
 panel.removeFromUIManager=function(self)
  if preview then preview:removeFromUIManager();preview=nil end
  remove(self)
 end
 local list=ISScrollingListBox:new(12,listY,width-24,listH);list:initialise();panel:addChild(list)
 list.itemheight=3*(fh+4)+8
 list.doDrawItem=function(self,y,item,alt)
  local r=item.item
  self:drawText((r.clearable and 'CLEAR: 'or'KEEP: ')..r.x..', '..r.y..', '..r.z,8,y+4,1,1,1,1,UIFont.Small)
  local name,reason=r.label:match('^(.-) | (.*)$')
  self:drawText(reason or r.label,8,y+fh+8,1,.85,.6,1,UIFont.Small)
  if name then self:drawText(name,8,y+2*fh+12,.8,.8,.8,1,UIFont.Small)end
  return y+self.itemheight
 end
 for _,r in ipairs(data.rows)do list:addItem(r.label,r)end
 local function send(command,args)require('TSBAstroluxStructure/ReleaseClient').send(command,args)end
 local function button(x,y,w,label,fn)local b=ISButton:new(x,y,w,bh,label,panel,fn);b:initialise();panel:addChild(b);return b end
 button(12,footer+fh+16,col,'Inspect Again',function()send('terrainReview',{x=data.x,y=data.y})end)
 local clear=button(22+col,footer+fh+16,col,'Clear & Place Tower...',function()
  if not data.token then return end
  local sent=false
  local modal=ISModalRichText:new(120,120,720,330,'Clear '..data.clearable..' reviewed empty objects and place Astrolux Tower at '..data.x..', '..data.y..'? <LINE> Grass and eligible objects in the highlighted border will be permanently removed. Ground and possessions are protected. <LINE> If construction fails, cleared objects are not restored automatically. Review expires after one minute.',true,nil,function(_,b)
   if b.internal=='YES'and not sent then sent=true;send('terrainPlace',{token=data.token});panel:removeFromUIManager()end
  end,0);modal:initialise();modal:addToUIManager()
 end);clear:setEnable(data.token~=nil)
 local place=button(12,footer+fh+26+bh,col,'Review Tower Placement',function()send('review',{x=data.x,y=data.y});panel:removeFromUIManager()end)
 place:setEnable(data.total==0)
 button(22+col,footer+fh+26+bh,col,'Close',function()panel:removeFromUIManager()end)
 panel.prerender=function(self)
  ISPanel.prerender(self)
  self:drawText('Astrolux Terrain Manager | '..data.x..', '..data.y,12,10,1,1,1,1,UIFont.Medium)
  self:drawText('13 x 13 tower + one-tile border',12,50,1,1,1,1,UIFont.Small)
  self:drawText(summary,12,50+fh+4,.7,1,.8,1,UIFont.Small)
  self:drawText(data.blocked>0 and 'Clear is disabled while protected blockers remain.'or'Blue: tower footprint | Amber: clearing border',12,50+2*(fh+4),1,.8,.5,1,UIFont.Small)
  self:drawText(data.total>500 and 'First 500 entries shown; choose a clearer site.'or'Review the list, then clear and place in one step.',12,footer,1,1,1,1,UIFont.Small)
 end
end
return M
