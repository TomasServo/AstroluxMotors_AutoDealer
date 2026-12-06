local Trade=require 'TSBAstroluxVend/TradeIn'
local R={pending={},serial=0}
local function fail(s)error(s,0)end
function R.check(t,v)
 if not Trade.inArea(t,v)then fail('Vehicle is no longer in this saved delivery zone.')end
 if v:hasPassenger() or v:isEngineRunning() or v:isStarting()then fail('Vehicle must be empty and switched off.')end
 if v:isKeysInIgnition() or v:isKeyIsOnDoor() or v:getCurrentKey()then fail('Remove keys from the ignition and doors first.')end
 if v:getVehicleTowing() or v:getTowingPartner()then fail('Detach towing connections first.')end
 local animals=v:getAnimals();if animals and animals:size()>0 then fail('Remove animals first.')end
 for i=0,v:getPartCount()-1 do
  local c=v:getPartByIndex(i):getItemContainer()
  if c and c:getItems():size()>0 then fail('Empty every vehicle container first.')end
 end
 -- Unknown mod ownership records are protected as well as Astrolux purchases.
 for _ in pairs(v:getModData())do fail('Vehicle has ownership or mod records; removal is protected.')end
end
function R.rows(p,t,vehicles,now)
 local actor=tostring(p:getUsername());local pending={};R.pending[actor]=pending
 local rows={}
 if not t.spawnArea then return rows end
 local iterator=vehicles:iterator()
 while iterator:hasNext()do
  local v=iterator:next()
  if Trade.inArea(t,v)then
   local ok,why=pcall(R.check,t,v)
   local label=tostring(v:getScriptName())..' #'..tostring(v:getId())..' ('..math.floor(v:getX())..','..math.floor(v:getY())..')'
   local token
   if ok then
    R.serial=R.serial+1;token=tostring(R.serial)
    pending[token]={vehicle=v,terminal=t.id,revision=t.spawnArea.revision or 0,x=v:getX(),y=v:getY(),expires=now+60000}
   end
   rows[#rows+1]={label=label,token=token,blocked=not ok and tostring(why) or nil}
  end
 end
 return rows
end
function R.remove(db,p,t,args,isAdmin,now)
 if not isAdmin then fail('Administrator access required.')end
 if args.confirmed~=true then fail('Confirm the selected vehicle removal first.')end
 local actor=tostring(p:getUsername());local pending=R.pending[actor] or {};local q=pending[args.token]
 if not q or q.terminal~=t.id or now>q.expires then fail('Vehicle selection expired. Refresh the zone.')end
 pending[args.token]=nil
 if not t.spawnArea or (t.spawnArea.revision or 0)~=q.revision then fail('Delivery zone changed. Refresh first.')end
 for _,o in pairs(db.orders or {})do
  if o.terminal==t.id and o.status~='delivered' then fail('Resolve outstanding orders first.')end
 end
 local v=q.vehicle;R.check(t,v)
 if math.abs(v:getX()-q.x)>0.05 or math.abs(v:getY()-q.y)>0.05 then fail('Vehicle moved. Refresh first.')end
 db.vehicleRemovalAudit=db.vehicleRemovalAudit or {}
 local record={actor=actor,terminal=t.id,vehicleId=v:getId(),script=v:getScriptName(),x=q.x,y=q.y,time=now,status='requested'}
 table.insert(db.vehicleRemovalAudit,record)
 v:permanentlyRemove();record.status='removed'
 return 'Selected vehicle removed. No money was charged or credited.'
end
return R
