local base='mods/PZ_TSB_AstroluxStructure/42/media/lua/'
package.path=base..'shared/?.lua;'..base..'server/?.lua;'..package.path
local multiplayer=true;local clock=1000;local packets={};local handlers={}
function isClient()return false end
function isServer()return multiplayer end
function getTimestampMs()return clock end
function getCell()error('Car cube settings must not touch world objects or vehicles')end
local function copy(value)
 if type(value)~='table'then return value end
 local out={};for k,v in pairs(value)do out[k]=copy(v)end;return out
end
local function digest(value)
 if type(value)~='table'then return type(value)..':'..tostring(value)end
 local keys={};for k in pairs(value)do keys[#keys+1]=k end;table.sort(keys)
 local out={};for _,k in ipairs(keys)do out[#out+1]=tostring(k)..'='..digest(value[k])end
 return '{'..table.concat(out,',')..'}'
end
local state={}
ModData={getOrCreate=function(key)state[key]=state[key]or {};return state[key]end}
Events=setmetatable({},{__index=function(t,key)
 local event={Add=function(fn)handlers[key]=fn end};rawset(t,key,event);return event
end})
function sendServerCommand(a,b,c,d)
 packets[#packets+1]={target=d and a or nil,kind=d and c or b,data=copy(d or c)}
end
TSBAstroluxReleaseClient={receive=function(kind,data)
 packets[#packets+1]={kind=kind,data=copy(data)}
end}
local position={x=105,y=205,z=0,dead=false,access='admin'}
local player={
 getUsername=function()return 'cube-admin'end,
 isDead=function()return position.dead end,
 getAccessLevel=function()return position.access end,
 getX=function()return position.x end,
 getY=function()return position.y end,
 getZ=function()return position.z end,
}
local Records=require 'TSBAstroluxStructure/Records'
local first={id='tower-a',x=100,y=200,releaseTower=1,status='ready',
 coffeeRestockEnabled=false,automaticDoorsEnabled=true,displayOutfitsLocked=true,
 closedEntrances={south=true},flooring={kept='terrain'},furnishingsRevision=3}
local second={id='tower-b',x=140,y=200,releaseTower=1,status='ready'}
local legacy={id='lab',x=200,y=200,status='ready'}
Records.state().tower=first
Records.state().showrooms={[second.id]=second,[legacy.id]=legacy}
local M=require 'TSBAstroluxStructure/ReleasePlacement'
local function snapshotRecord(id,data)
 for _,r in ipairs((data or M.snapshot()).records)do if r.id==id then return r end end
end
local function request(args,advance)
 clock=clock+(advance or 250);packets={}
 M.handle(player,'setting',args)
 assert(#packets>0,'Every request must receive a reply')
 assert(packets[#packets].kind=='result','Setting request must end with a result')
 return packets[#packets].data
end
local function set(id,edge,enabled)
 return request({id=id,setting='carCubes',edge=edge,enabled=enabled})
end
local function rejected(args,reason)
 local before=digest(state)
 local result=request(args)
 assert(result.ok==false and result.message:find(reason,1,true),result.message)
 assert(#packets==1,'Rejected setting must not broadcast success')
 assert(digest(state)==before,'Rejected setting mutated persisted state')
end
local function unchangedExcept(before,record,field,value)
 before[field]=value
 assert(digest(record)==digest(before),'Setting changed unrelated tower state')
end

-- Existing worlds retain their hidden default; snapshots carry explicit values.
assert(first.northCarCubesEnabled==nil and first.westCarCubesEnabled==nil)
local initial=M.snapshot()
assert(#initial.records==2 and not snapshotRecord('lab',initial))
for _,r in ipairs(initial.records)do
 assert(r.northCarCubesEnabled==false and r.westCarCubesEnabled==false)
end
assert(first.northCarCubesEnabled==nil,'Reading old saves must not migrate unrelated records')

-- Sets are independent, idempotent and use the existing broadcast channel.
local prior=copy(first);local other=digest(second)
local result=set(first.id,'north',true)
assert(result.ok and result.message=='North-facing car cubes added.')
unchangedExcept(prior,first,'northCarCubesEnabled',true)
assert(digest(second)==other and first.westCarCubesEnabled==nil)
assert(#packets==2 and packets[1].kind=='sites' and packets[1].target==nil)
assert(packets[2].target==player,'Only the requester receives the result')
assert(snapshotRecord(first.id,packets[1].data).northCarCubesEnabled==true)
assert(snapshotRecord(second.id,packets[1].data).northCarCubesEnabled==false)
local saved=digest(state)
assert(set(first.id,'north',true).ok and digest(state)==saved,'Repeated Add must not toggle off')
prior=copy(first)
assert(set(first.id,'west',true).ok)
unchangedExcept(prior,first,'westCarCubesEnabled',true)
assert(first.northCarCubesEnabled and first.westCarCubesEnabled)
result=set(first.id,'north',false)
assert(result.ok and result.message=='North-facing car cubes removed.')
assert(first.northCarCubesEnabled==false and first.westCarCubesEnabled==true)
saved=digest(state)
assert(set(first.id,'north',false).ok and digest(state)==saved,'Repeated Remove must not toggle on')

-- The selected tower identifier, rather than a global display flag, owns state.
position.x=145;other=digest(first)
assert(set(second.id,'north',true).ok and second.northCarCubesEnabled==true)
assert(digest(first)==other and second.westCarCubesEnabled==nil)
position.x=105

-- Validate authority, exact fields, live ready state, floor and proximity again
-- on the server, even when requests bypass the client menu.
local valid={id=first.id,setting='carCubes',edge='north',enabled=true}
for _,role in ipairs({'None','moderator','overseer','gm'})do
 position.access=role;rejected(valid,'Administrator access required')
end
position.access='admin';position.dead=true
rejected(valid,'Administrator access required');position.dead=false
position.z=1;rejected(valid,'Stand at a ready showroom');position.z=0
position.x=116;rejected(valid,'Stand at a ready showroom');position.x=105
position.y=196;rejected(valid,'Stand at a ready showroom');position.y=205
for _,status in ipairs({'assembling','hold','deleting'})do
 first.status=status;rejected(valid,'Stand at a ready showroom')
end
first.status='ready'
rejected({id='missing',setting='carCubes',edge='north',enabled=true},'Tower unavailable')
rejected({id=legacy.id,setting='carCubes',edge='north',enabled=true},'Tower unavailable')
rejected({id=12,setting='carCubes',edge='north',enabled=true},'Choose a tower')
for _,edge in ipairs({'east','south','N','both','northCarCubesEnabled',''})do
 rejected({id=first.id,setting='carCubes',edge=edge,enabled=true},'Choose north-facing or west-facing car cubes')
end
rejected({id=first.id,setting='carCubes',enabled=true},'Choose north-facing or west-facing car cubes')
for _,enabled in ipairs({'true','false',0,1,{}})do
 rejected({id=first.id,setting='carCubes',edge='north',enabled=enabled},'Choose an on/off value')
end
rejected({id=first.id,setting='carCubes',edge='north'},'Choose an on/off value')
rejected({id=first.id,setting='northCarCubesEnabled',edge='north',enabled=true},'Unknown tower setting')
rejected('invalid','Choose a tower')

-- Existing throttling is retained, including a truthful reply and exact boundary.
assert(set(first.id,'north',true).ok)
local last=M.last['cube-admin'];saved=digest(state)
local throttled=request({id=first.id,setting='carCubes',edge='west',enabled=false},249)
assert(throttled.ok==false and throttled.message=='Please wait a moment, then try again.')
assert(#packets==1 and digest(state)==saved and M.last['cube-admin']==last)
assert(request({id=first.id,setting='carCubes',edge='west',enabled=false},1).ok)
assert(first.northCarCubesEnabled==true and first.westCarCubesEnabled==false)

-- The same saved booleans are available to late joiners and after handler reload.
state=copy(state)
package.loaded['TSBAstroluxStructure/ReleasePlacement']=nil
M=require 'TSBAstroluxStructure/ReleasePlacement'
handlers.OnInitGlobalModData()
packets={};position.access='None'
handlers.OnClientCommand(M.channel,'sites',player,{})
assert(#packets==1 and packets[1].kind=='sites')
local restored=snapshotRecord(first.id,packets[1].data)
assert(restored.northCarCubesEnabled==true and restored.westCarCubesEnabled==false)
assert(snapshotRecord(second.id,packets[1].data).northCarCubesEnabled==true)
assert(snapshotRecord(second.id,packets[1].data).westCarCubesEnabled==false)

-- Single-player ownership works without debug/admin access and uses local replies.
multiplayer=false;clock=clock+250
result=set(first.id,'west',true)
assert(result.ok and result.message=='West-facing car cubes added.')
assert(snapshotRecord(first.id).westCarCubesEnabled==true)
assert(#packets==2 and packets[1].kind=='sites' and packets[2].kind=='result')
result=set(first.id,'west',false)
assert(result.ok and result.message=='West-facing car cubes removed.')
assert(snapshotRecord(first.id).westCarCubesEnabled==false)
position.dead=true;rejected(valid,'Administrator access required')
print('PASS: rear car cubes persist independently per tower/side; authorized SP/MP commands, validation, broadcasts, reload and throttle are preserved')
