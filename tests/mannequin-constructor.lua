package.preload['TSBAstroluxStructure/MannequinDirections']=function() return {showroom=function(o)return o and o.showroom end}end
Events={OnGameStart={Add=function()end},OnTick={Add=function()end}}
ISMoveableCursor={mode={[0]='rotate'}}
local forwarded
ISMoveablesAction={new=function(...)forwarded={...};return {}end}
local m=dofile('mods/PZ_TSB_AstroluxStructure/42/media/lua/client/TSBAstroluxStructure/MannequinCursor.lua')
assert(m.install())
local expected={'self','character','square','mode','origSpriteName','object','direction','item','moveCursor'}
for i,n in ipairs(expected)do assert(debug.getlocal(ISMoveablesAction.new,i)==n,n)end
local object={showroom=true};local cursor={player=0,objectListCache={object=object},TSBAstroluxMannequinChoice={object=object,name='NE'}}
local action=ISMoveablesAction:new('character','square','rotate','sprite',object,'direction','item',cursor)
assert(forwarded[1]==ISMoveablesAction and forwarded[5]=='sprite' and forwarded[6]==object and forwarded[9]==cursor)
assert(action.TSBAstroluxMannequinObject==object and action.TSBAstroluxMannequinDirection=='NE')
local ordinary=ISMoveablesAction:new('character','square','pickup','sprite',object,'direction','item',cursor)
assert(ordinary.TSBAstroluxMannequinDirection==nil)
print('PASS: native constructor names, argument forwarding, mannequin rotation and ordinary action preserved')
