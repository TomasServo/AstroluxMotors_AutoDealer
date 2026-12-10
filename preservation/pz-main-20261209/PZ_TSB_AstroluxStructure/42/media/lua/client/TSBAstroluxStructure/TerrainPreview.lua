require 'ISUI/ISPanel'
local M={}
function M.open(x,y)
 local p=ISPanel:new(0,0,getCore():getScreenWidth(),getCore():getScreenHeight())
 p:initialise();p.background=false;p.borderColor={r=0,g=0,b=0,a=0};p.wantMouseEvents=false
 p.prerender=function()end
 p.render=function(self)
  self:setWidth(getCore():getScreenWidth());self:setHeight(getCore():getScreenHeight())
  local function outline(lo,hi,r,g,b)
   local corners={{x+lo,y+lo},{x+hi,y+lo},{x+hi,y+hi},{x+lo,y+hi}}
   for i=1,4 do
    local a,c=corners[i],corners[i%4+1]
    self:drawLine(nil,isoToScreenX(0,a[1],a[2],0),isoToScreenY(0,a[1],a[2],0),
     isoToScreenX(0,c[1],c[2],0),isoToScreenY(0,c[1],c[2],0),3,1,r,g,b)
   end
  end
  -- Tile extents, not tile centers: 13x13 building and 15x15 reviewed area.
  outline(-1,14,1,.7,.15)
  outline(0,13,.15,.75,1)
 end
 p:addToUIManager();p:backMost()
 return p
end
return M
