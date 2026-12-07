local Base=require('battleEvent/battleEvent')
local Script=setmetatable({}, {__index=Base}); Script.__index=Script
local function isBuddha(u) return u:getCount()==1 and not u:isClone() and not u:isSummoned() and u:getBonuses({type='NONE'}):filter(function(b) return b:getStacking()=='retreat-town.buddhaEnlightenment.active' end):size()>0 end
local marker='retreat-town.dhutaFormation.ready'
local function get(unit) return unit:getBonuses({type='NONE'}):filter(function(b) return b:getStacking()==marker end) end
function Script:onRoundStart(server,battle,unit,other)
 local divisor=unit:getCreature():getJsonKey()=='retreat-town:amDhutaVenerable' and 9 or 18
 if not unit:isAlive() or unit:isClone() or (not isBuddha(unit) and unit:getCount()%divisor~=0) or get(unit):size()>0 then return end
 server:addUnitBonus(battle,unit,{type='NONE',val=1,duration='ONE_BATTLE',stacking=marker,hidden=true},false)
 
end
function Script:onBattleStart(server,battle,unit,other) self:onRoundStart(server,battle,unit,other) end
function Script:onAfterAttacked(server,battle,unit,other,payload)
 local entry=self:ownEntry(unit,payload)
 local divisor=unit:getCreature():getJsonKey()=='retreat-town:amDhutaVenerable' and 9 or 18
 if not entry or unit:isClone() or entry.healthBeforeAttack<=0 or (not isBuddha(unit) and math.ceil(entry.healthBeforeAttack/unit:getMaxHealth())%divisor~=0) then return end
 local b=get(unit); if b:size()>0 and entry.damage==0 then server:removeUnitBonuses(battle,unit,b);server:appendLog(battle,{append={isBuddha(unit) and 'retreat-town.log.buddhaGoldenLight' or unit:getCreature():getJsonKey()=='retreat-town:amDhutaVenerable' and 'retreat-town.log.vajraFormation' or 'retreat-town.log.dhutaFormation'}}) end
end
return Script
