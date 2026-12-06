require 'ISUI/Maps/ISWorldMap'
local Records=require 'TSBAstroluxStructure/Records'
local M={symbol='TSBAstroluxMotorsNeon',texture='media/textures/Item_TSBAstroluxMotorsSign.png'}
-- Keep historical user-placed logo symbols readable. New markers are live POIs,
-- not editable map annotations, and never write to the player's map item.
MapSymbolDefinitions.getInstance():addTexture(M.symbol,M.texture,'Locations')
function M.center(record)
 local half=(record.combinedSize or 8)/2
 return record.x+half,record.y+half
end
function M.draw(ui)
 local texture=getTexture(M.texture);if not texture then return end
 local seen={}
 for _,r in ipairs(Records.all())do
  if r.status=='ready' and r.id and not seen[r.id] then
   seen[r.id]=true
   local x,y=M.center(r)
   local sx,sy=ui.mapAPI:worldToUIX(x,y),ui.mapAPI:worldToUIY(x,y)
   local w,h=64,52
   if sx>=w/2 and sx<=ui.width-w/2 and sy>=h/2 and sy<=ui.height-h/2 then
    ui:drawRect(sx-w/2-3,sy-h/2-3,w+6,h+6,.85,.025,.04,.055)
    ui:drawRectBorder(sx-w/2-3,sy-h/2-3,w+6,h+6,1,0,.8,1)
    ui:drawTextureScaledAspect(texture,sx-w/2,sy-h/2,w,h,1,1,1,1)
    local mx,my=ui:getMouseX(),ui:getMouseY()
    if math.abs(mx-sx)<=w/2 and math.abs(my-sy)<=h/2 then
     local label='Astrolux Tower ('..r.x..', '..r.y..')'
     local tw=getTextManager():MeasureStringX(UIFont.Small,label)+12
     local th=getTextManager():getFontHeight(UIFont.Small)+8
     local tx=math.max(0,math.min(ui.width-tw,sx-tw/2))
     local ty=sy+h/2+5;if ty+th>ui.height then ty=sy-h/2-th-5 end
     ui:drawRect(tx,ty,tw,th,.95,.025,.04,.055)
     ui:drawText(label,tx+6,ty+4,1,1,1,1,UIFont.Small)
    end
   end
  end
 end
end
local render=ISWorldMap.render
function ISWorldMap:render()
 render(self)
 M.draw(self)
end
function M.mark(record)
 local p=getSpecificPlayer(0);if not p then return end
 if not ISWorldMap.IsAllowed()then p:Say('The world map is unavailable.');return end
 local x,y=M.center(record)
 ISWorldMap.ShowWorldMap(0,x,y,18)
end
return M
