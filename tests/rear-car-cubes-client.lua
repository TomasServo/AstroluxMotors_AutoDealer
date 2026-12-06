local base='mods/PZ_TSB_AstroluxStructure/42/media/lua/'
package.path=base..'client/?.lua;'..base..'shared/?.lua;'..package.path
package.loaded['ISUI/ISContextMenu']=true
package.loaded['ISUI/ISToolTip']=true
package.loaded['ISUI/ISModalRichText']=true
local client=true;local admin=true;local dead=false;local z=0;local x,y=115,106
function isClient()return client end
function isServer()return false end
local now=1000
function getTimestampMs()return now end
local player={getAccessLevel=function()return admin and 'admin'or'None'end,
 isDead=function()return dead end,getZ=function()return z end,getX=function()return x end,
 getY=function()return y end,getPlayerNum=function()return 0 end}
function getSpecificPlayer(index)return index==0 and player or nil end
local callbacks={}
Events=setmetatable({},{__index=function(t,k)
 local e={Add=function(fn)callbacks[k]=fn end,Remove=function()end};rawset(t,k,e);return e
end})
local menus={};local Menu={};Menu.__index=Menu
local function menu()return setmetatable({options={}},Menu)end
function Menu:addOption(name,target,fn)
 local o={name=name,target=target,onSelect=fn};self.options[#self.options+1]=o;return o
end
function Menu:addSubMenu(option,child)option.subOption=child.id end
function Menu:getSubMenu(id)return menus[id]end
function Menu:getOptionFromName(name)for _,o in ipairs(self.options)do if o.name==name then return o end end end
ISContextMenu={getNew=function(_,parent)local m=menu();m.id=#menus+1;m.parent=parent;menus[m.id]=m;return m end}
ISToolTip={new=function()return {initialise=function()end}end}
local first={id='first',x=100,y=100,status='ready',releaseTower=1}
local second={id='second',x=116,y=100,status='ready',releaseTower=1,westCarCubesEnabled=true}
local records={first,second}
TSBAstroluxReleaseSites=records
package.loaded['TSBAstroluxStructure/Records']={all=function()return records end}
local testWorld=false
package.loaded['AstroluxBayTest/TestWorld']={enabled=function()return testWorld end}
local sent={}
function sendClientCommand(p,channel,command,args)
 assert(p==player and channel=='TSBAstroluxRelease')
 sent[#sent+1]={command=command,args=args}
end
local Client=require 'TSBAstroluxStructure/ReleaseClient'
local refreshSites,disconnect=callbacks.OnTick,callbacks.OnDisconnect
local function cubeMenu(context,r)
 local option=assert(context:getOptionFromName('Astrolux Car Cubes ('..r.x..', '..r.y..')'),'Missing tower-specific cube menu')
 return assert(context:getSubMenu(option.subOption))
end
local probe=menu();assert(Client.addActions(0,probe,true));assert(#probe.options==0 and #sent==0,'Probe cannot create options or send commands')
local context=menu();assert(Client.addActions(0,context,false))
local a,b=cubeMenu(context,first),cubeMenu(context,second)
assert(#a.options==2 and #b.options==2)
assert(a.options[1].name=='Add North-Facing Car Cubes (3)'and a.options[2].name=='Add West-Facing Car Cubes (3)')
assert(b.options[1].name=='Add North-Facing Car Cubes (3)'and b.options[2].name=='Remove West-Facing Car Cubes (3)')
for _,v in ipairs({{a,1,'first','north',true},{a,2,'first','west',true},{b,1,'second','north',true},{b,2,'second','west',false}})do
 local before=#sent;v[1].options[v[2]].onSelect()
 assert(#sent==before+1 and sent[#sent].command=='setting','One action must send exactly one command')
 local args=sent[#sent].args
 assert(args.id==v[3]and args.setting=='carCubes'and args.edge==v[4]and args.enabled==v[5],'Callback changed tower, direction or desired state')
end
assert(first.northCarCubesEnabled==nil and second.westCarCubesEnabled==true,'Client must await authoritative state')
local count=#context.options;Client.addActions(0,context,false);assert(#context.options==count,'Dual menu hooks must not duplicate controls')
-- Reusing a stale Add menu sends the same desired state rather than toggling.
first.northCarCubesEnabled=true;a.options[1].onSelect();assert(sent[#sent].args.enabled==true)
local fresh=menu();Client.addActions(0,fresh,false)
assert(cubeMenu(fresh,first).options[1].name=='Remove North-Facing Car Cubes (3)')
local before=#sent;admin=false;a.options[1].onSelect();assert(#sent==before,'Old callbacks cannot bypass revoked admin access')
local denied=menu();assert(not Client.addActions(0,denied,false));assert(#denied.options==0)
admin=true;dead=true;assert(not Client.addActions(0,menu(),false));dead=false
assert(not Client.addActions(1,menu(),false),'Menu must obey existing primary-player contract')
local Cubes=require 'TSBAstroluxStructure/CarCubeMenu'
for _,r in ipairs({{id='held',x=100,y=100,status='hold',releaseTower=1},{id='old',x=100,y=100,status='ready'}})do
 local c=menu();assert(not Cubes.add(player,c,r));assert(#c.options==0)
end
z=1;assert(not Cubes.add(player,menu(),first));z=0
x=116;assert(not Cubes.add(player,menu(),first));x=115
y=116;assert(not Cubes.add(player,menu(),first));y=106
client=false;admin=false
local sp=menu();assert(Client.addActions(0,sp,false));assert(#cubeMenu(sp,first).options==2,'SP owner needs no debug or admin account')
testWorld=true
local demoProbe=menu();assert(Client.addActions(0,demoProbe,true));assert(#demoProbe.options==0)
local demo=menu();assert(Client.addActions(0,demo,false))
assert(#demo.options==2 and #cubeMenu(demo,first).options==2 and #cubeMenu(demo,second).options==2)
assert(not demo:getOptionFromName('Place Astrolux Tower...')and not demo:getOptionFromName('Inspect Held Astrolux Placements'),
 'Bundled demo must gain only cube controls, retaining existing construction restrictions')
local size=#demo.options;Client.addActions(0,demo,false);assert(#demo.options==size,'Dual demo hooks cannot duplicate cube controls')
testWorld=false
client=true;admin=true

-- Execute the real release renderer's bay dispatch, retaining all other
-- geometry as no-op drawing fixtures. This observes actual rendered bays.
package.loaded['ISUI/ISUIElement']=true
ISUIElement={derive=function()local c={};c.__index=c;return c end}
for _,name in ipairs({'ShowroomLights','RoofCap','RoofRimOverlay','ServiceCore','GlassMask','FixtureLights',
 'CombinedLights','MetalPlatform','CornerCanopyStyle','RailMask','FrameOcclusion','StackCutaway'})do
 package.loaded['AstroluxBayTest/'..name]={draw=function()end}
end
local obscured=false
package.loaded['AstroluxBayTest/ExteriorCutaway']={hidesPlayer=function()return obscured end}
IsoUtils={YToScreen=function(xx,yy,zz)return (xx+yy)*32-zz*96 end}
function getCell()return {getGridSquare=function()return {}end}end
local inspectionLevel=nil
package.loaded['TSBAstroluxStructure/CarCubeInspection']={levelFor=function()return inspectionLevel end}
local Glass=require('TSBAstroluxStructure/ReleaseVisual').Glass
local drawn={};local panel=setmetatable({drawPanes=function(_,s)drawn[#drawn+1]=s end},{__index=Glass})
local function counts(record)
 drawn={};panel:renderSite(record);assert(not panel.failed,'Real renderer failed')
 local full={north=0,west=0,east=0,south=0};local frame=0
 for _,s in ipairs(drawn)do
  if s.northFrameOnly then
   assert(s.northStructure and s.levelOffset==1,'Only the exposed middle north frame may remain')
   frame=frame+1
  else
   local side=s.northStructure and 'north'or(s.westStructure and 'west'or(s.rotated and 'east'or'south'))
   full[side]=full[side]+1
   assert(s.noGlassRoof and s.previewTexture:match('^media/textures/AstroluxBay'),'Keep the accepted artwork and roof behavior')
  end
 end
 return full,frame
end
local original={id='old-save',x=100,y=100,status='ready',releaseTower=1}
local defaults,frame=counts(original)
assert(defaults.north==0 and defaults.west==0 and defaults.east==3 and defaults.south==3 and frame==1)
assert(original.northCarCubesEnabled==nil and original.westCarCubesEnabled==nil,'Rendering must not rewrite old saves')
for _,north in ipairs({false,true})do for _,west in ipairs({false,true})do
 local r={id='choice',x=100,y=100,northCarCubesEnabled=north,westCarCubesEnabled=west}
 local c,f=counts(r)
 assert(c.north==(north and 3 or 0)and c.west==(west and 3 or 0),'Each side must render its own three cubes')
 assert(c.east==3 and c.south==3,'Existing front cubes must remain unchanged')
 assert(f==(north and 0 or 1),'Hidden north cubes must retain the accepted exposed frame')
end end
local shown={x=100,y=100,northCarCubesEnabled=true,westCarCubesEnabled=true}
local c=counts(shown);assert(c.north==3 and c.west==3)
c=counts(original);assert(c.north==0 and c.west==0,'One tower cannot inherit the previous tower display choices')
for level=0,2 do
 inspectionLevel=level;c=counts(shown)
 assert(c.north==1 and c.west==1 and c.east==0 and c.south==0,'Inspection isolates one rear tier')
 for _,bay in ipairs(drawn)do assert(bay.levelOffset==level)end
end
inspectionLevel=nil;c=counts(shown);assert(c.north==3 and c.west==3 and c.east==3 and c.south==3,'Closing restores every enabled bay')
obscured=true;c=counts(shown);assert(#drawn==0,'Existing player cutaway must still hide the decorative tower')
obscured=false;z=1;c=counts(shown);assert(#drawn==0,'Existing floor visibility must remain unchanged')
print('PASS: per-tower north/west cube menus, exact commands, permissions, defaults, three-bay rendering and player cutaway')

-- Retain the deployed join retry while keeping source v4 deletion reconciliation.
client=true;z=0;admin=true
disconnect();sent={};now=2999;refreshSites();assert(#sent==0)
now=3000;refreshSites();assert(#sent==1 and sent[1].command=='sites')
Client.receive('sites',{records={}});assert(Client.sitesReceived)
now=32999;refreshSites();assert(#sent==1)
now=33000;refreshSites();assert(#sent==2)
disconnect();assert(not Client.sitesReceived and Client.lastSitesRequest==0)
now=36000;refreshSites();assert(#sent==3)
print('PASS: deployed three-second initial and thirty-second acknowledged refresh, reconnect reset')

admin=true;dead=false;client=true
local unified=menu();assert(Client.addMenu(0,unified,false));assert(#unified.options==1 and unified.options[1].name=='Manage Astrolux Tower...')
Client.addMenu(0,unified,false);assert(#unified.options==1)
