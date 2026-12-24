-- Read loaded native definitions only. Never execute provider install callbacks
-- or infer an item/model pairing from similar names.
local Stock=require 'TSBAstroluxVend/Stock'
local fits=require 'TSBAstroluxVend/Adapters/KI5Data'
local D={}
local function at(map,key)
 if not map then return nil end
 if type(map)=='table'then return map[key]end
 -- Reflected Java maps are opaque in the native Lua bridge.
 return nil
end
local function values(list)
 if not list then return {}end
 if type(list)=='table' and not list.size then return list end
 local out={};for i=0,list:size()-1 do out[#out+1]=list:get(i)end;return out
end
local function words(text)
 local out={};for id in tostring(text or ''):gmatch('[^;%s]+')do out[#out+1]=id end;return out
end
function D.optional(id)
 local name=id:lower()
 if Stock.optional(id) then return true end
 name=name:gsub('[^%w]','')
 return name:match('snorkel%d*$')~=nil or name:match('rooflights%d*$')~=nil
     or name:match('bedcap%d*$')~=nil or name:match('winch%d*$')~=nil
end
-- Only use mappings verified against the complete native slot signature.
-- Preserve native IDs so saved orders and owner pricing still resolve.
local function reviewed(out,issues,full,part,fit,items,install)
 local id=part:getId()
 local models={}
 for i=0,part:getModelCount()-1 do models[#models+1]=part:getModel(i):getId() end
 local manager=getScriptManager()
 if table.concat(items,',')~=fit.types or table.concat(models,',')~=fit.models
    or (fit.stock and not manager:FindItem(fit.stock[1])) then
  issues[#issues+1]=id..': changed KI5 fitment; review required'
  return
 end
 local required=words(at(install,'requireInstalled'))
 local excluded=words(at(install,'requireUninstalled'))
 local position=getTextOrNull and getTextOrNull('IGUI_VehiclePart'..id)
 position=position or id:gsub('^DAMN',''):gsub('(%l)(%u)','%1 %2')
 for _,choice in ipairs(fit.choices) do
  local item=choice[1]
  local def=manager:FindItem(item)
  if def then
   local visible={}
   for model in choice[2]:gmatch('[^,]+') do visible[#visible+1]=model end
   local label=(def.getDisplayName and def:getDisplayName()) or item
   if label~=position then label=position..' - '..label end
   local effect='Factory fitted. Uses native equipment stats.'
   if #required>0 then effect=effect..' Requires '..table.concat(required,', ')..'.' end
   out[#out+1]={id='native:'..full..':'..id..':'..item,vehicle=full,label=label,
    price=choice[3],effect=effect,ki5=true,stock=fit.stock,
    exclusiveGroup=#fit.choices>1 and id or nil,
    requiredParts=required,excludedParts=excluded,
    slots={{part=id,item=item,model=visible[1] or false,models=visible}}}
  else issues[#issues+1]=id..': missing '..item end
 end
end
function D.scan(script,covered)
 local full=script:getFullName()
 local supported=fits[full]
 local out,issues={},{}
 if not script.getPartCount then return out,issues end
 local probe
 local function definitions(part,id)
  if type(part)=='table' then
   local tables=part.tables;return at(tables,'install'),at(tables,'uninstall'),part.itemType,part.specificItem,part.setAllModelsVisible
  end
  -- Native VehiclePart exposes getTable; VehicleScript.Part.tables is an opaque
  -- HashMap. Build a detached probe only; never add, spawn or transmit it.
  if not probe then probe=BaseVehicle.new(getCell());probe:setScript(script:getFullName())end
  local native=probe:getPartById(id)
  if native then return native:getTable('install'),native:getTable('uninstall'),native:getItemType(),native:isSpecificItem(),native:isSetAllModelsVisible()end
 end
 local parts={};for i=0,script:getPartCount()-1 do parts[#parts+1]=script:getPart(i)end
 table.sort(parts,function(a,b)return a:getId()<b:getId()end)
 for _,part in ipairs(parts)do
  local id=part:getId()
  local fit=supported and supported[id]
  if (fit or D.optional(id)) and not covered[id] then
   local install,uninstall,itemTypes,specificItem,allModels=definitions(part,id)
   local items=values(itemTypes)
   if not install or not uninstall then
    issues[#issues+1]=id..': no removable native install definition'
   elseif fit then
    reviewed(out,issues,full,part,fit,items,install)
   -- VehiclePart:getItemType() has already expanded mechanic-specific IDs.
   -- A script table without a native descriptor cannot prove that expansion.
   elseif #items~=1 or (specificItem==true and type(part)=='table') or (part:getModelCount()>1 and allModels~=true) then
    issues[#issues+1]=id..': multiple/unknown item mappings; compatibility mapping needed'
   else
    local item=items[1];local manager=getScriptManager()
    if type(item)=='string' and manager:FindItem(item) then
     local models={};for i=0,part:getModelCount()-1 do models[#models+1]=part:getModel(i):getId()end
     local label=getTextOrNull and getTextOrNull('IGUI_VehiclePart'..id)
     local itemScript=manager:FindItem(item)
     label=label or (itemScript.getDisplayName and itemScript:getDisplayName()) or id
     out[#out+1]={id='native:'..script:getFullName()..':'..id..':'..item,
      vehicle=script:getFullName(),label=label,price=0,discovered=true,
      effect='Native removable equipment: '..label..'. Uses the provider item and model unchanged; compatibility depends on its declared install rules.',
      requiredParts=words(at(install,'requireInstalled')),
      excludedParts=words(at(install,'requireUninstalled')),
      slots={{part=id,item=item,model=models[1] or false,models=models}}}
    else issues[#issues+1]=id..': required item is not loaded' end
   end
  end
 end
 return out,issues
end
return D
