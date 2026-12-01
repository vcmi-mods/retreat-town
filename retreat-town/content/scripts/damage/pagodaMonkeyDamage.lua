local Script = setmetatable({}, {__index=Base})
Script.__index=Script
local monkey={['retreat-town:amMonkey']=true,['retreat-town:amMonkeyElder']=true,['retreat-town:amMonkeyLeader']=true}
function Script:calculate(battle,info)
    local result=Base.calculate(self,battle,info)
    if info.shooting or not monkey[info.attacker:getCreature():getJsonKey()] then return result end
    local diff=info.attacker:getCount()-info.defender:getCount()
    if diff<=0 then return result end
    local blocked=info.attacker:getBonuses({type='NONE'}):filter(function(b) return b:getStacking()=='retreat-town.monkeyNumericalSuperiority.counter' end)
    if blocked:size()>0 then return result end
    local extra=2*diff
    local cap=self:getDamageCap(info)
    result.damage.min=math.min(cap,result.damage.min+extra)
    result.damage.max=math.min(cap,result.damage.max+extra)
    result.damageBeforeDefense.min=math.min(cap,result.damageBeforeDefense.min+extra)
    result.damageBeforeDefense.max=math.min(cap,result.damageBeforeDefense.max+extra)
    result.kills.min,result.kills.max=self:getCasualties(info,result.damage.min,result.damage.max)
    return result
end
return Script
