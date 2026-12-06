-- Optional server-only physical-cash adapters. Banking providers stay independent.
local R={providers={}}
function R.register(id,provider)
 assert(type(id)=='string' and id:match('^[a-z][a-z0-9_-]*$') and not R.providers[id],'Invalid cash provider')
 assert(type(provider)=='table' and type(provider.detect)=='function' and type(provider.collect)=='function','Invalid cash adapter')
 R.providers[id]=provider
end
function R.collect(player)
 local chosen
 for _,provider in pairs(R.providers)do
  if provider.detect() then
   assert(not chosen,'Multiple cash economies are active; configure one cash provider before purchasing.')
   chosen=provider
  end
 end
 if chosen then return true,chosen.collect(player) end
 return false
end
R.register('tsb',{
 detect=function()return require('TSBAstroluxVend/BankAdapters').tsbExpected() end,
 collect=function(player)
  local bank=SpacebarEconomyServer
  assert(bank and type(bank.vendingCash)=='function','TSB cash provider unavailable. No standalone fallback while TSB Economy is active.')
  -- Respect an economy inspection hold, without creating an account.
  assert(type(bank.serviceBalance)=='function','TSB economy bridge unavailable.')
  bank.serviceBalance(tostring(player:getUsername()))
  local expected=bank.vendingCash(player)
  local root=player:getInventory();local bills,bundles,seen={},{},{}
  local function collect(container)
   if seen[container]then return end;seen[container]=true
   local items=container:getItems()
   for i=0,items:size()-1 do
    local item=items:get(i)
    local value=item:getFullType()=='Base.MoneyBundle' and 1000 or (item:getFullType()=='Base.Money' and 1 or nil)
    if value and not item:isEquipped()then
     local target=value==1000 and bundles or bills
     target[#target+1]={item=item,container=container,value=value}
    end
   end
  end
  collect(root)
  local wallets=root:getAllEvalRecurse(function(item)
   if not instanceof(item,'InventoryContainer')then return false end
   local kind=item:getFullType()
   return kind=='TSB.VelcroWallet' or kind=='Base.Wallet' or kind=='Base.Wallet_Male'
    or kind=='Base.Wallet_Female' or kind=='Base.Wallet_Hide'
  end)
  for i=0,wallets:size()-1 do collect(wallets:get(i):getInventory())end
  assert(type(expected)=='table' and expected.total==#bills+1000*#bundles,'TSB wallet balance changed or cash rules differ. Refresh before purchasing.')
  return bills,bundles,#bills+1000*#bundles
 end,
})
return R
