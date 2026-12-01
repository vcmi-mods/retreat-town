local Script=setmetatable({}, {__index=Base}); Script.__index=Script
local function isBuddha(u) return u:getCount()==1 and not u:isClone() and not u:isSummoned() and u:getBonuses({type='NONE'}):filter(function(b) return b:getStacking()=='retreat-town.buddhaEnlightenment.active' end):size()>0 end
function Script:getDamageCap(info)
 local b=info.defender:getBonuses({type='NONE'}):filter(function(b) return b:getStacking()=='retreat-town.dhutaFormation.ready' end)
 local u=info.defender
 local divisor=u:getCreature():getJsonKey()=='retreat-town:amDhutaVenerable' and 9 or 18
 if b:size()>0 and not u:isClone() and u:getCount()>0 and (isBuddha(u) or u:getCount()%divisor==0) then return 0 end
 return Base.getDamageCap(self,info)
end
return Script
