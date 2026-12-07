local Base=require('battleEvent/battleEvent')
local Script=setmetatable({}, {__index=Base})
Script.__index=Script
local ELIGIBLE={['retreat-town:amSwordCultivator']=true,['retreat-town:amGoldenCoreCultivator']=true}
local function eligible(u)
 return u:isAlive() and not u:isSummoned() and not u:isClone() and not u:isCommander() and ELIGIBLE[u:getCreature():getJsonKey()]==true
end
function Script:onBattleStart(server,battle,unit)
 if not eligible(unit) then return end
 local total=0
 for _,u in ipairs(battle:getUnitsIf(function(u) return u:getSide()==unit:getSide() and eligible(u) end)) do total=total+u:getCount() end
 local n=math.floor(total/10)
 local extra=0
 while n>=2 do n=math.floor(n/2);extra=extra+1 end
 if extra>0 then server:addUnitBonus(battle,unit,{type='STACKS_SPEED',val=extra,duration='ONE_BATTLE',sourceType='OTHER',stacking='retreat-town.swordWind'},true) end
end
return Script
