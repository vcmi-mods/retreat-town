local Script=setmetatable({}, {__index=Base}); Script.__index=Script
local bonus='retreat-town:spiritFoxProtection'
Script:declareBonus(bonus)
function Script:calculate(battle,info)
 local r=Base.calculate(self,battle,info)
 local u=info.defender
 if not self:hasBonusOfType(info.defenderBonuses,bonus) or u:isClone() or u:isSummoned() or u:isCommander() or u:getCount()<2 then return r end
 -- Protect whenever the maximum possible damage can destroy the stack.
 if r.damage.max<u:getAvailableHealth() then return r end
 local cap=u:getAvailableHealth()-math.floor(u:getCount()/2)*u:getMaxHealth()
 r.damage.min=math.min(r.damage.min,cap); r.damage.max=math.min(r.damage.max,cap)
 r.damageBeforeDefense.min=math.min(r.damageBeforeDefense.min,cap); r.damageBeforeDefense.max=math.min(r.damageBeforeDefense.max,cap)
 r.kills.min,r.kills.max=self:getCasualties(info,r.damage.min,r.damage.max)
 return r
end
return Script
