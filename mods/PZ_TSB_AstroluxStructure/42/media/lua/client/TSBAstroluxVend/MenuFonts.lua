-- Local kiosk policy. Never change UIFont or the player's global options.
-- Use the native bold Dialogue face for these 28px controls; Code is a thin debug font.
local native=UIFont or {}
local M={Small=native.Dialogue or native.Small,Medium=native.Dialogue or native.Medium,Large=native.Dialogue or native.Large}
function M.fit(text,width)
 text=tostring(text or "")
 local tm=getTextManager()
 if tm:MeasureStringX(M.Small,text)<=width then return text end
 while #text>0 and tm:MeasureStringX(M.Small,text.."...")>width do text=text:sub(1,-2) end
 return text.."..."
end
function M.button(x,y,width,height,title,target,callback,...)
 local w=ISButton:new(x,y,width,height,title,target,callback,...)
 w:setFont(M.Small)
 w:setWidth(math.max(width,getTextManager():MeasureStringX(M.Small,title)+10))
 return w
end
function M.control(w)
 if w.defaultFont then w.defaultFont=M.Small end
 if w.font and w.font~=M.Small then
  if w.setFont then w:setFont(M.Small,w.itemPadY) else w.font=M.Small end
  if w.fontHgt then w.fontHgt=getTextManager():getFontHeight(M.Small) end
  if w.boxSize and w.itemGap then w.itemHgt=math.max(w.boxSize,w.fontHgt)+(w.itemGap or 0) end
 end
 for _,child in pairs(w.children or {})do M.control(child)end
 return w
end
function M.bind(class)
 local add=class.addChild
 function class:addChild(child)
  M.control(child)
  return add(self,child)
 end
end
return M
