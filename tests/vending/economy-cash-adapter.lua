package.path='mods/PZ_TSB_AstroluxStructure/42/media/lua/server/?.lua;mods/PZ_TSB_AstroluxStructure/42/media/lua/shared/?.lua;'..package.path
local F=dofile('tests/vending/cash-fixture.lua')
local Cash=require 'TSBAstroluxVend/Cash'
local Bank=require 'TSBAstroluxVend/BankPayments'
local Adapters=require 'TSBAstroluxVend/BankAdapters'
local p=F.player('admin',1,1)
local wallet=F.item('TSB.VelcroWallet');wallet.bag=true;wallet.inventory=F.container();p.inventory:AddItem(wallet)
local bill=F.item('Base.Money');bill.favorite=true;wallet.inventory:AddItem(bill)
function p.inventory:getAllEvalRecurse(predicate)
 local items={};if predicate(wallet)then items[1]=wallet end
 return {size=function()return #items end,get=function(_,i)return items[i+1]end}
end
local total=1002;local bankBalance=2593;local exists=true
SpacebarEconomyServer={autoVendBridgeVersion=1,
 serviceBalance=function(actor)assert(actor=='admin');return bankBalance end,
 vendingCash=function(player)assert(player==p);return {total=total,wallet=1}end,
 vendingAccountBalance=function(player)assert(player==p);return bankBalance,exists end,
 chargeService=function()error('not used')end}
local db={};local cash=Cash.new(db,F.adapter());local pay=Bank.new(db,cash,function()return true end)
assert(cash:balance(p)==1002,'TSB cash includes bundled money and includes favorited wallet bills')
assert(pay:balance(p,'bank:tsb')==2593)
local opts=pay:options(p);assert(opts.balances['bank:tsb']==2593 and #opts.errors==0)
exists=false;opts=pay:options(p);assert(not opts.balances['bank:tsb'] and opts.errors[1]:find('No TSB bank account',1,true))
exists=true;bankBalance=0;assert(pay:options(p).balances['bank:tsb']==0,'real zero is valid')
total=3;assert(not pcall(function()cash:balance(p)end),'provider disagreement must fail closed')
assert(bill:getContainer()==wallet.inventory)
total=1002
cash:charge(p,2,'wallet-buy',function(tx)tx:set(db,'delivered',true)end)
assert(db.delivered and not bill:getContainer() and #p.inventory.items==2)
local b=F.item('Base.Money');wallet.inventory:AddItem(b);total=1001
assert(not pcall(function()cash:charge(p,1,'failed',function()error('delivery failed')end)end))
assert(b:getContainer()==wallet.inventory,'rollback restores the exact wallet item')
SpacebarEconomyServer=nil
assert(cash:balance(p)==1001,'standalone inventory-cash behavior retained')
Adapters.register('other',{label='Other Economy',detect=function()return true end,balance=function(actor)assert(actor=='admin');return 789 end,charge=function()end})
assert(pay:balance(p,'bank:other')==789,'external bank contract retained')
print('PASS: TSB wallet and bank parity, favorited bills, bundles included, missing versus zero account, disagreement fail-closed, exact wallet debit/rollback and standalone/external economy support')
