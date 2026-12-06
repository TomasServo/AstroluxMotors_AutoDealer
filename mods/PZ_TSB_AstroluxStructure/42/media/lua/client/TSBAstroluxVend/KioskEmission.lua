-- Full-bright artwork only inside the existing sign and screen surfaces.
-- Scanline crops reuse the original texture: no replacement art or input UI.
local Electricity=require 'TSBAstroluxStructure/Electricity'
local M={}
local shapes={
 [0]={{{42,25},{71,40},{71,51},{42,39}},{{44,48},{68,59},{57,86},{34,75}}},
 [1]={{{56,40},{85,25},{85,39},{56,53}},{{57,59},{81,48},{91,75},{67,86}}}
}
function M.spans(index)
 local out={}
 for _,poly in ipairs(shapes[index]or {})do
  local lo,hi=256,0
  for _,p in ipairs(poly)do lo=math.min(lo,p[2]);hi=math.max(hi,p[2])end
  for y=lo,hi-1 do
   local xs={};local cy=y+.5
   for j,a in ipairs(poly)do local b=poly[j%#poly+1]
    if (a[2]<=cy and b[2]>cy)or(b[2]<=cy and a[2]>cy)then xs[#xs+1]=a[1]+(cy-a[2])*(b[1]-a[1])/(b[2]-a[2])end
   end
   table.sort(xs)
   if #xs==2 then out[#out+1]={xs[1],y,xs[2]-xs[1],1}end
  end
 end
 return out
end
local strips={[0]=M.spans(0),[1]=M.spans(1)}
function M.draw(ui,o,index,texture,x,y,zoom)
 if not texture or not Electricity.square(o:getSquare())then return end
 local ox,oy=texture:getOffsetX(),texture:getOffsetY()
 local left=x-o:getOffsetX()/zoom
 local top=y+(oy-o:getOffsetY()-o:getRenderYOffset()*2)/zoom
 for _,s in ipairs(strips[index]or {})do
  -- DrawSubTextureRGBA adds unscaled texture offsets; compensate explicitly.
  ui:drawSubTexture(texture,s[1],s[2],s[3],s[4],left+s[1]/zoom-ox,top+s[2]/zoom-oy,s[3]/zoom,s[4]/zoom,o:getAlpha(0),1,1,1)
  -- A bounded cyan emission wash brightens the dark source artwork without
  -- moving its pixel footprint or relying on out-of-range renderer colors.
  ui:drawRect(left+s[1]/zoom,top+s[2]/zoom,s[3]/zoom,s[4]/zoom,.22*o:getAlpha(0),.35,.85,1)
 end
end
return M
