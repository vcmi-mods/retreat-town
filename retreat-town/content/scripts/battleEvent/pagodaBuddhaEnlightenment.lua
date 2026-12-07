local Base=require('battleEvent/battleEvent')
local Script=setmetatable({}, {__index=Base}); Script.__index=Script
local marker='retreat-town.buddhaEnlightenment.active'
local spent='retreat-town.buddhaEnlightenment.spent'
local function has(u,key)
 return u:getBonuses({type='NONE'}):filter(function(b) return b:getStacking()==key end):size()>0
end
local function mark(server,battle,u,key,value)
 server:addUnitBonus(battle,u,{type='NONE',val=value,sourceType='CREATURE_ABILITY',sourceID=u:getCreature():getJsonKey(),duration='ONE_BATTLE',stacking=key,hidden=true},false)
end
function Script:onActionFinished(server,battle,unit,other,payload)
 if not unit:isAlive() or unit:isClone() or unit:isSummoned() or unit:getCount()~=1 or unit:getBaseAmount()<2 then return end
 if #battle:getUnitsIf(function(u) return not u:isClone() and not u:isSummoned() and has(u,marker) end)>0 then return end
 mark(server,battle,unit,marker,27104)
 -- No modification of max HP, max count, unit type or army slot.
 server:healUnit(battle,unit,unit:getMaxHealth(),ENUM.HealLevel.heal,ENUM.HealPower.permanent)
 if not has(unit,'retreat-town.dhutaFormation.ready') then
  server:addUnitBonus(battle,unit,{type='NONE',val=1,duration='ONE_BATTLE',stacking='retreat-town.dhutaFormation.ready',hidden=true},false)
 end
 server:showBattleAnimation(battle,{{unit=unit}},'C01SPW','BLESS',0.5)
 server:appendLog(battle,{append={'retreat-town.log.buddhaEnlightenment'}})
end
function Script:onDeath(server,battle,unit,other,payload)
 if unit:isAlive() or unit:isClone() or unit:isSummoned() or not has(unit,marker) or has(unit,spent) then return end
 -- Only the death of a single enlightened monk qualifies. Never revive a whole restored stack.
 local entry=self:ownEntry(unit,payload)
 if not entry or entry.killed~=1 then return end
 if not battle:isAccessibleForNewUnit(unit:getPosition(),unit:getCreature(),unit:getSide()) then return end
 mark(server,battle,unit,spent,27106)
 local _,n=server:healUnit(battle,unit,unit:getMaxHealth(),ENUM.HealLevel.resurrect,ENUM.HealPower.permanent)
 if n==1 then
  server:showBattleAnimation(battle,{{unit=unit}},'C01SPE0','RESURECT',0.5)
  server:appendLog(battle,{append={'retreat-town.log.buddhaReincarnation'}})
 end
end
return Script
