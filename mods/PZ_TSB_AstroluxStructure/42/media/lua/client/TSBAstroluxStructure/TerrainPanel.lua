require 'ISUI/ISPanel'
require 'ISUI/ISScrollingListBox'
require 'ISUI/ISButton'
require 'ISUI/ISModalRichText'
local M={}
function M.open(data)
 if M.panel then M.panel:removeFromUIManager()end
 local panel=ISPanel:new(80,80,900,510);panel:initialise();panel:addToUIManager();panel.moveWithMouse=true;M.panel=panel
 local list=ISScrollingListBox:new(12,110,876,300);list:initialise();panel:addChild(list)
 for _,r in ipairs(data.rows)do list:addItem((r.clearable and 'CLEAR: 'or'KEEP: ')..r.x..', '..r.y..', '..r.z..' | '..r.label,r)end
 local function send(command,args)require('TSBAstroluxStructure/ReleaseClient').send(command,args)end
 local function button(x,w,label,fn)local b=ISButton:new(x,465,w,28,label,panel,fn);b:initialise();panel:addChild(b);return b end
 button(12,165,'Inspect Again',function()send('terrainReview',{x=data.x,y=data.y})end)
 local clear=button(187,230,'Clear Reviewed Objects...',function()
  if not data.token then return end
  local sent=false
  local modal=ISModalRichText:new(120,120,720,330,'Permanently remove '..data.clearable..' reviewed empty objects at '..data.x..', '..data.y..'? <LINE> Includes the highlighted one-tile border. Ground, containers and possessions are protected. <LINE> This does not place a tower. Review expires after one minute. There is no automatic undo.',true,nil,function(_,b)
   if b.internal=='YES'and not sent then sent=true;send('terrainClear',{token=data.token});panel:removeFromUIManager()end
  end,0);modal:initialise();modal:addToUIManager()
 end);clear:setEnable(data.token~=nil)
 local place=button(427,250,'Review Tower Placement',function()send('review',{x=data.x,y=data.y});panel:removeFromUIManager()end)
 place:setEnable(data.total==0)
 button(687,200,'Close',function()panel:removeFromUIManager()end)
 panel.prerender=function(self)
  ISPanel.prerender(self)
  self:drawText('Astrolux Terrain Manager | '..data.x..', '..data.y,12,10,1,1,1,1,UIFont.Medium)
  self:drawText('13 x 13 tower + one-tile border | Ground through level 4 inspected',12,42,1,1,1,1,UIFont.Small)
  self:drawText(data.clearable..' eligible objects | '..data.blocked..' protected blockers | Ground retained',12,64,.7,1,.8,1,UIFont.Small)
  self:drawText('Clear is disabled until all protected blockers are moved. Select another site for buildings.',12,86,1,.8,.5,1,UIFont.Small)
  self:drawText(data.total>500 and 'First 500 entries shown; choose a clearer site.'or'Inspect again after clearing, then review placement.',12,425,1,1,1,1,UIFont.Small)
 end
end
return M
