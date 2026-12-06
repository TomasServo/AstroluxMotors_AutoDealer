-- User-selected painted rows, confirmed from their two screenshots and live
-- street_trafficlines_01 overlays. These coordinates belong to this site only.
if isClient() then return end
local M={originX=13574,originY=3076,revision=1,rows={
 {kioskX=13577,kioskY=3076,x1=13581,y1=3049,x2=13590,y2=3067,heading='E'},
 {kioskX=13582,kioskY=3076,x1=13597,y1=3049,x2=13606,y2=3067,heading='E'}
}}
function M.apply(db,r)
 if r.x~=M.originX or r.y~=M.originY or r.parkingLayoutRevision==M.revision then return true end
 local targets={}
 for _,row in ipairs(M.rows)do
  local target
  for _,t in pairs(db.terminals or {})do
   if t.kiosk and t.x==row.kioskX and t.y==row.kioskY and t.z==0 then target=t end
  end
  if not target then return false end
  for _,o in pairs(db.orders or {})do if o.terminal==target.id and o.status~='delivered' then return false end end
  targets[#targets+1]={terminal=target,row=row}
 end
 db.parkingLayoutAudit=db.parkingLayoutAudit or {}
 for _,v in ipairs(targets)do
  local t,row=v.terminal,v.row
  db.parkingLayoutAudit[#db.parkingLayoutAudit+1]={terminal=t.id,previous=t.spawnArea,time=getTimestampMs()}
  t.spawnArea={x1=row.x1,y1=row.y1,x2=row.x2,y2=row.y2,heading=row.heading,gap=t.spawnArea and t.spawnArea.gap or 0,rowGap=t.spawnArea and t.spawnArea.rowGap or 0,revision=(t.spawnArea and t.spawnArea.revision or 0)+1}
 end
 r.parkingLayoutRevision=M.revision
 print('[Astrolux parking] Applied the two user-selected parking rows to their separate kiosks.')
 return true
end
function M.start()
 local db=ModData.get('TSBAstroluxVend.State.v1');if not db then return end
 for _,r in ipairs(require('TSBAstroluxStructure/Records').all())do
  if r.status=='ready' then
   if not M.apply(db,r)then print('[Astrolux parking] Delivery layout deferred: kiosks unavailable or orders pending.')end
  end
 end
end
Events.OnServerStarted.Add(M.start) -- Configuration migration only; never a cleanup trigger.
return M
