-- Mirror only server-authorized spawn removals; never decide which zombies to cull.
if not isClient() then return end
local M={pending={}}
function M.receive(module,command,args)
 if module~='TSBAstroluxSpawnProtection' or command~='remove' or type(args)~='table' then return end
 if type(args.id)~='number' or args.id<0 or type(args.x)~='number' or type(args.y)~='number' or args.z~=0 then return end
 M.pending[args.id]={x=args.x,y=args.y,z=args.z,expires=getTimestampMs()+5000}
end
function M.tick()
 local hasPending=false;for _ in pairs(M.pending)do hasPending=true;break end
 if not hasPending then return end
 local now=getTimestampMs()
 for id,p in pairs(M.pending)do if now>p.expires then M.pending[id]=nil end end
 local cell=getCell();if not cell then return end
 local zombies=cell:getZombieList()
 for i=zombies:size()-1,0,-1 do
  local zombie=zombies:get(i);local id=zombie:getOnlineID();local p=M.pending[id];local sq=zombie:getSquare()
  if p and sq and sq:getZ()==p.z and math.abs(sq:getX()-p.x)<=1 and math.abs(sq:getY()-p.y)<=1 then
   zombie:removeFromWorld();zombie:removeFromSquare();M.pending[id]=nil
  end
 end
end
Events.OnServerCommand.Add(M.receive)
Events.OnTick.Add(M.tick)
return M
