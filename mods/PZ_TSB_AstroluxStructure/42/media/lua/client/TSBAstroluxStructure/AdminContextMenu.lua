require 'ISUI/ISContextMenu'
require 'ISUI/ISWorldObjectContextMenu'
require 'ISUI/ISInventoryPaneContextMenu'
local M={}
local groups={'Astrolux Tower'}
local tower={['Manage Astrolux Tower...']=true,['Astrolux Terrain Manager...']=true,['Place Astrolux Tower...']=true,['Inspect Held Astrolux Placements']=true,
 ['Measure Tower Drawing (120 frames)']=true,['Show Tower Vehicle Images']=true,
 ['Hide Tower Vehicle Images']=true,['Show Rear Tower Bays']=true,['Hide Rear Tower Bays']=true}
local function group(name)
 if type(name)~='string' then return end
 if tower[name] or name:find('Delete Astrolux Tower',1,true)==1
  or name:find('Delete Nearby Astrolux Tower',1,true)==1
  or name:find('Mark Astrolux Tower on My Map (',1,true)==1
  or name:find('Astrolux Car Cubes (',1,true)==1 then return 'Astrolux Tower' end
end
local function submenu(context,name)
 local option=context:getOptionFromName(name)
 if option and option.subOption then return context:getSubMenu(option.subOption) end
 option=option or context:addOption(name,nil,nil)
 local menu=ISContextMenu:getNew(context);context:addSubMenu(option,menu)
 return menu
end
function M.fill(playerNum,context,objects,test)
 if test or type(context)~='table' or type(context.options)~='table' then return end
 local player=getSpecificPlayer(playerNum)
 if not player or tostring(player:getAccessLevel()):lower()~='admin' then return end
 local selected={}
 for _,option in ipairs(context.options)do
  local category=group(option.name)
  if category then
   -- Copy before removing: native menus recycle removed option tables.
   local copy={};for k,v in pairs(option)do copy[k]=v end
   selected[#selected+1]={category=category,option=copy,
    child=option.subOption and context:getSubMenu(option.subOption)}
  end
 end
 if #selected==0 then return end
 for _,entry in ipairs(selected)do context:removeOptionByName(entry.option.name)end
 local root=submenu(context,'TSB Admin')
 for _,category in ipairs(groups)do
  local destination
  for _,entry in ipairs(selected)do if entry.category==category then
   destination=destination or submenu(root,category)
   local option=destination:addOption(entry.option.name,nil,nil)
   local id=option.id
   for k,v in pairs(entry.option)do option[k]=v end
   option.id=id
   if entry.child then entry.child.parent=destination end
  end end
 end
end
-- Core organizes menus after fill callbacks. Wrap the completed create-menu
-- chain on the first tick after startup so our own submenu is added last.
local wrapped={}
local function wrap(owner,method,key)
 if not owner or not owner[method] then return end
 local original=owner[method]
 if original==wrapped[key] then return end
 local replacement
 replacement=function(...)
  local result=original(...)
  -- Older wrappers may remain inside another mod's chain after reconnect.
  if wrapped[key]==replacement then M.fill(select(1,...),result) end
  return result
 end
 wrapped[key]=replacement;owner[method]=replacement
end
local function install()
 Events.OnTick.Remove(install)
 wrap(ISWorldObjectContextMenu,'createMenu','world')
 wrap(ISInventoryPaneContextMenu,'createMenu','inventory')
 wrap(ISInventoryPaneContextMenu,'createMenuNoItems','inventoryEmpty')
end
Events.OnGameStart.Add(function()Events.OnTick.Remove(install);Events.OnTick.Add(install)end)
return M
