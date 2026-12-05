package.path='mods/TSB_Economy/42/media/lua/client/?.lua;'..package.path
package.loaded['ISUI/ISContextMenu']=true
package.loaded['ISUI/ISWorldObjectContextMenu']=true
package.loaded['ISUI/ISInventoryPaneContextMenu']=true
local startup,tick
ISWorldObjectContextMenu={}
ISInventoryPaneContextMenu={}
local function event()return{Add=function()end,Remove=function()end}end
Events={OnTick={Add=function(fn)tick=fn end,Remove=function()end},OnGameStart={Add=function(fn)startup=fn end},OnFillWorldObjectContextMenu=event(),OnFillInventoryObjectContextMenu=event()}
local menus={};local Base={};Base.__index=Base
local function menu()return setmetatable({options={},pool={},numOptions=1},Base)end
function Base:addOption(name,target,callback)
 local o=table.remove(self.pool)or {};for k in pairs(o)do o[k]=nil end
 o.name=name;o.target=target;o.onSelect=callback;o.id=#self.options+1;table.insert(self.options,o);self.numOptions=#self.options+1;return o
end
function Base:getOptionFromName(name)for _,o in ipairs(self.options)do if o.name==name then return o end end end
function Base:removeOptionByName(name)for i,o in ipairs(self.options)do if o.name==name then table.remove(self.options,i);table.insert(self.pool,o);break end end;for i,o in ipairs(self.options)do o.id=i end;self.numOptions=#self.options+1 end
function Base:addSubMenu(o,m)o.subOption=m.subOptionNums end
function Base:getSubMenu(id)return menus[id]end
ISContextMenu={getNew=function(_,parent)local m=menu();m.parent=parent;m.subOptionNums=#menus+1;menus[#menus+1]=m;return m end}
local source=arg[1] or 'mods/PZ_TSB_AstroluxStructure/42/media/lua/client/TSBAstroluxStructure/AdminContextMenu.lua'
local label=arg[2] or 'Astrolux Tower'
local names={Vending={'Shop at MD Vending','Vending Administration'},['Kentucky B&B']={'Kentucky B&B: My room rental status','Kentucky B&B Admin'},['Auto Works']={'Auto Works: Register Workshop','Auto Works: options'},['Astrolux Tower']={'Place Astrolux Tower...','Delete Nearby Astrolux Tower...'}}
local labels=assert(names[label]);local access='admin';getSpecificPlayer=function()return{getAccessLevel=function()return access end}end
local M=dofile(source);startup()
local root=menu();root:addOption('Walk to');local called=0;local callback=function()called=called+1 end
local existing=root:addOption('TSB Admin');local admin=ISContextMenu:getNew(root);root:addSubMenu(existing,admin);admin:addOption('Unrelated admin action')
local owner={};local op=root:addOption(labels[1],owner,callback);op.param1='a';op.param10='z';op.notAvailable=true;op.toolTip={description='Keep this'}
local tip=op.toolTip
local nested=root:addOption(labels[2]);local child=ISContextMenu:getNew(root);root:addSubMenu(nested,child);child:addOption('Nested action',owner,callback)
root:addOption('Foreign mod action',owner,callback)
M.fill(0,root,{},true);assert(#root.options==5)
access='none';M.fill(0,root,{});assert(#root.options==5 and #admin.options==1,'Player options changed')
access='admin';M.fill(0,root,{})
assert(#root.options==3 and root.options[1].name=='Walk to' and called==0)
assert(root:getSubMenu(root:getOptionFromName('TSB Admin').subOption)==admin and #admin.options==2)
local category=admin:getSubMenu(admin:getOptionFromName(label).subOption)
local moved=category.options[1];assert(moved.target==owner and moved.onSelect==callback and moved.param1=='a' and moved.param10=='z' and moved.notAvailable and moved.toolTip==tip)
assert(child.parent==category and category:getSubMenu(category.options[2].subOption)==child)
M.fill(0,root,{});assert(#root.options==3 and #admin.options==2 and #category.options==2)
local absent=menu();absent:addOption(labels[1]);M.fill(0,absent,{});assert(#absent.options==1 and absent.options[1].name=='TSB Admin')
local none=menu();none:addOption('Walk to');M.fill(0,none,{});assert(#none.options==1)
if label=='Astrolux Tower'then
 local cubes=menu();local op=cubes:addOption('Astrolux Car Cubes (100, 200)')
 local child=ISContextMenu:getNew(cubes);cubes:addSubMenu(op,child)
 local action=child:addOption('Add North-Facing Car Cubes (3)',owner,callback)
 action.toolTip=tip
 M.fill(0,cubes,{})
 local rootMenu=cubes:getSubMenu(assert(cubes:getOptionFromName('TSB Admin')).subOption)
 local towerMenu=rootMenu:getSubMenu(assert(rootMenu:getOptionFromName('Astrolux Tower')).subOption)
 local moved=towerMenu:getSubMenu(assert(towerMenu:getOptionFromName('Astrolux Car Cubes (100, 200)')).subOption)
 assert(moved==child and child.parent==towerMenu and child.options[1]==action)
 assert(action.onSelect==callback and action.target==owner and action.toolTip==tip and called==0)
 M.fill(0,cubes,{});assert(#towerMenu.options==1 and #child.options==1,'Cube menu must not duplicate during final regrouping')
end
local result
ISWorldObjectContextMenu.createMenu=function()return result end
ISInventoryPaneContextMenu.createMenu=function()return result end
ISInventoryPaneContextMenu.createMenuNoItems=function()return result end
local function coreWrap()
 local prior=ISWorldObjectContextMenu.createMenu
 ISWorldObjectContextMenu.createMenu=function(...)
  local context=prior(...)
  if type(context)~='table' then return context end
  -- Simulate Core's post-fill admin-root filtering/recreation.
  context:removeOptionByName('TSB Admin')
  local option=context:addOption('TSB Admin');local sub=ISContextMenu:getNew(context);context:addSubMenu(option,sub);sub:addOption('Core action')
  return context
 end
end
for pass=1,2 do
 startup();coreWrap();tick()
 result=menu();result:addOption(labels[1]);assert(ISWorldObjectContextMenu.createMenu(0)==result)
 assert(#result.options==1 and result.options[1].name=='TSB Admin','Core post-fill lost/duplicated submenu')
 local a=result:getSubMenu(result.options[1].subOption);assert(a:getOptionFromName(label) and a:getOptionFromName('Core action'))
end
result=true;assert(ISWorldObjectContextMenu.createMenu(0)==true)
result=menu();result:addOption(labels[1]);ISInventoryPaneContextMenu.createMenu(0);assert(result.options[1].name=='TSB Admin')
result=menu();result:addOption(labels[1]);ISInventoryPaneContextMenu.createMenuNoItems(0);assert(result.options[1].name=='TSB Admin')
print('PASS: service menu grouping: '..label..' owns its admin menu; callbacks, parameters, permissions, nested parents, native pooling and nonadmin behavior preserved')

