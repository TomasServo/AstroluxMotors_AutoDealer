-- Change the existing recipe output, not a duplicate recipe definition.
local M={}
function M.configure(recipe)
 recipe=recipe or getScriptManager():getCraftRecipe('Base.UnbundleMoney')
 assert(recipe,'Money unpacking recipe missing')
 local outputs,lines=recipe:getOutputs(),recipe:getIoLines()
 assert(recipe:getInputs():size()==1 and outputs:size()==1,'Unexpected money recipe shape')
 local old=outputs:get(0);local items=old:getPossibleResultItems()
 assert(items:size()==1 and items:get(0):getFullName()=='Base.Money','Unexpected money output')
 if old:getIntAmount()==1000 and old:getIntMaxAmount()==1000 then return end
 assert(old:getIntAmount()==100 and old:getIntMaxAmount()==100,'Unexpected money denomination')
 local saved={};for i=0,lines:size()-1 do saved[#saved+1]=lines:get(i)end
 local ok,why=pcall(function()
  outputs:clear();lines:remove(old)
  recipe:Load(recipe:getName(),'craftRecipe UnbundleMoney { outputs { item 1000 Base.Money, } }')
  recipe:OnPostWorldDictionaryInit()
  assert(outputs:size()==1 and outputs:get(0):getIntAmount()==1000 and outputs:get(0):getIntMaxAmount()==1000,'Money recipe output not updated')
 end)
 if not ok then
  outputs:clear();outputs:add(old);lines:clear();for _,line in ipairs(saved)do lines:add(line)end
  error(why)
 end
end
local function install()M.configure()end
-- Output mappings exist only after world dictionary initialization.
Events.OnGameStart.Add(install)
Events.OnServerStarted.Add(install)
return M
