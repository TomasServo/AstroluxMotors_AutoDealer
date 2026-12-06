local Visibility=require 'TSBAstroluxStructure/FixtureVisibility'
require 'ISUI/ISUIElement'
local Geometry=require 'TSBAstroluxVend/NumberGeometry'
local Emission=require 'TSBAstroluxVend/KioskEmission'
local Overlay=ISUIElement:derive('TSBAstroluxNumberOverlay')
-- Java UIElement treats a nil Lua right-click result as consumed, even when
-- consumeMouseEvents=false. Every visual-only input handler must return false.
function Overlay:onMouseDown()return false end
function Overlay:onMouseUp()return false end
function Overlay:onRightMouseDown()return false end
function Overlay:onRightMouseUp()return false end
function Overlay:onMouseMove()return false end
function Overlay:onMouseWheel()return false end
local panel;local rows={};local ticks=0
Events.OnServerCommand.Add(function(module,command,data)
 if module=='TSBAstroluxLabels'and command=='snapshot'and type(data)=='table'then rows=data.rows or {}end
end)
local function request()
 if isClient()then local p=getSpecificPlayer(0);if p then sendClientCommand(p,'TSBAstroluxLabels','snapshot',{})end end
end
Events.OnGameStart.Add(request)
local function screen(x,y,z,zoom)
 return (IsoUtils.XToScreen(x,y,z,0)-IsoCamera.getOffX(0))/zoom,(IsoUtils.YToScreen(x,y,z,0)-IsoCamera.getOffY(0))/zoom
end
local function paint(self,quads,project,r,g,b,alpha)
 for _,q in ipairs(quads)do
  local a,c=project(q[1][1],q[1][2]);local d,e=project(q[2][1],q[2][2])
  local f,h=project(q[3][1],q[3][2]);local i,j=project(q[4][1],q[4][2])
  self:drawPolygon(nil,a,c,d,e,f,h,i,j,r,g,b,alpha)
 end
end
function Overlay:render()
 local p=getSpecificPlayer(0);local cell=getCell();if not p or not cell then return end
 local zoom=getCore():getZoom(0)
 for _,row in ipairs(isClient()and rows or TSBAstroluxPresentationLabels or {})do
  local quads=Geometry.quads(row.number);local a=row.area
  if a and p:getZ()==0 then
   local cx,cy=Geometry.zone(a,.5,.5);local sq=cell:getGridSquare(math.floor(cx),math.floor(cy),0)
   if sq and sq:isCanSee(0)and(p:getX()-cx)^2+(p:getY()-cy)^2<1600 then
    paint(self,quads,function(u,v)local x,y=Geometry.zone(a,u,v);return screen(x,y,0,zoom)end,1,.9,.08,.95)
   end
  end
  if p:getZ()==row.z and(p:getX()-row.x)^2+(p:getY()-row.y)^2<900 then
   local sq=cell:getGridSquare(row.x,row.y,row.z)
   -- CouldSee ignores facing but retains solid-wall occlusion.
   if Visibility.visible(sq,p)then local objects=sq:getObjects()
    for i=0,objects:size()-1 do local o=objects:get(i);local sp=o:getSprite();local name=sp and sp:getName()
     local index=name and tonumber(name:match('^TSBAstroluxKiosk_([01])$'))
     if index and o:getDoRender()and o:getAlpha(0)>.1 then
      local x,y=screen(row.x,row.y,row.z,zoom)
      local texture=getTexture(name);local offsetY=texture and texture:getOffsetY()or 54
      Emission.draw(self,o,index,texture,x,y,zoom)
      paint(self,quads,function(u,v)
       local px,py=Geometry.kiosk(index,u,v)
       return x+(px-o:getOffsetX())/zoom,y+(py+offsetY-o:getOffsetY()-o:getRenderYOffset()*2)/zoom
      end,.25,.92,1,o:getAlpha(0))
     end
    end
   end
  end
 end
end
Events.OnTick.Add(function()
 ticks=ticks+1;if ticks%60~=0 then return end
 local data=isClient()and rows or TSBAstroluxPresentationLabels or {}
 if #data==0 then
  if panel then panel:removeFromUIManager();panel=nil end
  return
 end
 if not panel then
  panel=Overlay:new(0,0,getCore():getScreenWidth(),getCore():getScreenHeight());panel:initialise();panel:addToUIManager()
  panel.javaObject:setConsumeMouseEvents(false);panel.javaObject:backMost();request()
 end
 panel:setWidth(getCore():getScreenWidth());panel:setHeight(getCore():getScreenHeight())
end)
return {Overlay=Overlay}
