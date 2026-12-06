-- Cleanup selection and triggers follow the user's clarified requirements.
-- Delivery rectangles do not define deletion scope. These separately recorded
-- blocks are the two photographed rows, corroborated by live traffic-line tiles.
if isClient() then return end
local M={key='TSBAstroluxNativeParkingOriginV1',areas={
 {x1=13581,y1=3049,x2=13590,y2=3067},
 {x1=13597,y1=3049,x2=13606,y2=3067}
}}
function M.inArea(v)
 if v:getZ()<0 or v:getZ()>=1 then return false end
 for _,a in ipairs(M.areas)do
  if v:getX()>=a.x1 and v:getX()<a.x2+1 and v:getY()>=a.y1 and v:getY()<a.y2+1 then return true end
 end
 return false
end
function M.spawned(v)
 -- Native parking generation supplies zone before createPhysics. The matched
 -- addVehicleDebug delivery path does not. Zone is not saved on native reload,
 -- so persist witnessed origin; never infer it from empty ownership metadata.
 if not v or not M.inArea(v) then return end
 local script=v:getScriptName();local zone=v:getZone()
 if type(script)~='string' or not script:match('^Base%.') or type(zone)~='string' or zone=='' then return end
 local md=v:getModData()
 if not md[M.key] then md[M.key]={source='native-parking-spawn',script=script,zone=zone} end
end
function M.enqueue(cause)
 local db=ModData.getOrCreate('TSBAstroluxParkingCleanup.v1')
 db.serial=(db.serial or 0)+1;db.pending=db.pending or {}
 db.pending[tostring(db.serial)]={cause=cause}
end
function M.newWorld(isNewGame)
 local db=ModData.getOrCreate('TSBAstroluxParkingCleanup.v1')
 if db.initializationSeen then return end
 -- Dedicated B42 leaves the native hint true on restarts. Use the same saved
 -- world-file evidence as GameServer, before initial world serialization.
 if type(checkSaveFileExists)~='function' then print('[Astrolux parking] New-world detection unavailable; cleanup not queued.');return end
 local existed=checkSaveFileExists('map_t.bin')
 db.initializationSeen=true;db.existingWorldAtInitialization=existed
 if isNewGame==true and not existed then M.enqueue('new-world-creation')end
end
function M.placed(r)
 -- This is the specifically authorized site. Never translate cleanup blocks
 -- to another tower or assume its delivery zones authorize vehicle deletion.
 if r and r.status=='ready' and r.x==13574 and r.y==3076 then M.enqueue('astrolux-placement')end
end
function M.run(job,cell)
 for _,a in ipairs(M.areas)do for x=a.x1,a.x2 do for y=a.y1,a.y2 do
  if not cell:getGridSquare(x,y,0) then return false end
 end end end
 local db=ModData.getOrCreate('TSBAstroluxParkingCleanup.v1')
 local selected,unknown={},{}
 local vehicles=cell:getVehicles():iterator()
 while vehicles:hasNext()do
  local v=vehicles:next()
  if M.inArea(v) then
   local proof=v:getModData()[M.key] or (db.confirmedOrigins and db.confirmedOrigins[tostring(v:getSqlId())])
   if proof and (proof.source=='native-parking-spawn' or proof.source=='user-confirmed-native-spawn') and proof.script==v:getScriptName() then
    -- Delay the pass while a selected vehicle is occupied; do not strand players.
    if v:hasPassenger() then return false end
    selected[#selected+1]=v
   elseif tostring(v:getScriptName()):match('^Base%.') then unknown[#unknown+1]=v:getId() end
  end
 end
 db.audit=db.audit or {}
 local audit={cause=job.cause,time=getTimestampMs(),removed={},unknownOrigin=unknown}
 db.audit[#db.audit+1]=audit
 for _,v in ipairs(selected)do
  local entry={id=v:getId(),sqlId=v:getSqlId(),script=v:getScriptName(),x=v:getX(),y=v:getY(),status='requested'}
  audit.removed[#audit.removed+1]=entry
  v:permanentlyRemove();entry.status='removed'
  if db.confirmedOrigins then db.confirmedOrigins[tostring(entry.sqlId)]=nil end
 end
 print('[Astrolux parking] '..job.cause..': removed='..#selected..'; unknown-origin cars retained='..#unknown)
 return true
end
function M.tick()
 -- Worker for explicitly queued lifecycle events, never a periodic cleanup trigger.
 local db=ModData.get('TSBAstroluxParkingCleanup.v1');if not db then return end
 for id,job in pairs(db.pending or {})do
  if job.status~='held' then
  local cell=getCell();if not cell then return end
  local ok,done=pcall(M.run,job,cell)
  if ok and done then db.pending[id]=nil
  elseif not ok then job.status='held';job.error=tostring(done);print('[Astrolux parking] Cleanup held: '..tostring(done))end
  return
  end
 end
end
Events.OnInitGlobalModData.Add(M.newWorld)
Events.OnSpawnVehicleEnd.Add(M.spawned)
Events.OnTick.Add(M.tick)
return M
