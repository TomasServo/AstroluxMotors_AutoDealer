-- Server-only spawn protection for registered Astrolux ground-floor showrooms.
-- Existing roaming zombies are not culled when they enter the building.
if isClient() then return end
local Records=require 'TSBAstroluxStructure/Records'
local M={pending={}}
function M.inside(sq)
 if not sq or sq:getZ()~=0 then return false end
 local x,y=sq:getX(),sq:getY()
 for _,r in ipairs(Records.all())do
  local size=r.combinedSize or 8
  if r.status=='ready' and x>=r.x and x<r.x+size and y>=r.y and y<r.y+size then return true end
 end
 return false
end
function M.created(zombie)
 if zombie and M.inside(zombie:getSquare()) then
  -- Defer until creation finishes; never modify the engine's spawn loop directly.
  M.pending[zombie]=zombie:getSquare()
 end
end
function M.flush()
 local pending=M.pending;M.pending={}
 for zombie,sq in pairs(pending)do
  if zombie:getSquare()==sq and M.inside(sq) then
   if isServer() then
    sendServerCommand('TSBAstroluxSpawnProtection','remove',{
     id=zombie:getOnlineID(),x=sq:getX(),y=sq:getY(),z=sq:getZ()})
   end
   zombie:removeFromWorld();zombie:removeFromSquare()
  end
 end
end
Events.OnZombieCreate.Add(M.created)
Events.OnTick.Add(M.flush)
return M
