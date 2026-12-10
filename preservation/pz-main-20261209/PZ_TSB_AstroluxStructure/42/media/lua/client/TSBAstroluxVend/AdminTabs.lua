local Access=require 'TSBAstroluxVend/AdminAccess'
local M={}
function M.apply(panel,data)
 local allowed=Access.allowed(panel.player) and data.adminAllowed~=false
 local settings=allowed and data.adminPricing or nil
 panel.adminPricing=settings
 panel.adminButton:setVisible(settings~=nil)
 panel.zoneButton:setVisible(settings~=nil)
 if not settings and (panel.activeTab=='admin'or panel.activeTab=='zone')then panel:showTab('vehicles')end
 return settings
end
return M
