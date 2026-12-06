package.path='mods/PZ_TSB_AstroluxStructure/42/media/lua/client/?.lua;'..package.path
UIFont={Small='scaled',Medium='scaledMedium',Large='scaledLarge',Code='fixed16',Dialogue='fixed20'}
local scale=1
local tm={}
function tm:MeasureStringX(font,text)return #text*(font=='fixed16' and 8 or 8*scale)end
function tm:getFontHeight(font)return font=='fixed16' and 16 or 16*scale end
function getTextManager()return tm end
ISButton={}
function ISButton:new(x,y,w,h,title)
 return {width=math.max(w,tm:MeasureStringX(UIFont.Small,title)+10),font=UIFont.Small,
 setFont=function(self,font)self.font=font end,setWidth=function(self,width)self.width=width end}
end
local F=require 'TSBAstroluxVend/MenuFonts'
for _,size in ipairs({1,1.5,2,3,4})do
 scale=size
 local b=F.button(0,0,125,28,'Delivery Zone')
 assert(b.width==125 and b.font=='fixed16')
 local tick={font=UIFont.Small,fontHgt=16*scale,boxSize=16,itemGap=2,itemHgt=16*scale+2}
 local rich={defaultFont=UIFont.Small}
 local entry={font=UIFont.Small,setFont=function(self,font)self.font=font;self.nativeFont=font end}
 local list={font=UIFont.Small,itemPadY=4,setFont=function(self,font,pad)self.font=font;self.itemheight=16+pad*2 end}
 F.control({children={tick,rich,entry,list}})
 assert(tick.itemHgt==18 and tick.fontHgt==16)
 assert(rich.defaultFont=='fixed16' and entry.nativeFont=='fixed16' and list.itemheight==24)
 list.itemheight=42;F.control(list);assert(list.itemheight==42)
 assert(#F.fit(string.rep('x',100),80)<=10)
 assert(UIFont.Small=='scaled' and UIFont.Medium=='scaledMedium')
 local class={addChild=function(self,w)self.child=w end}
 F.bind(class);local parent=setmetatable({},{__index=class});parent:addChild({font=UIFont.Small})
 assert(parent.child.font=='fixed16')
end
print('PASS: fixed kiosk fonts, button widths, checkbox rows, native inputs, rich text and nested/dynamic controls remain independent of global font scaling')
