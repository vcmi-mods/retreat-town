local Base=require('battleEvent/battleEvent')
local Script=setmetatable({}, {__index=Base})
Script.__index=Script
local KEY='retreat-town.corpseServitude.victim'
function Script:onAfterAttack(server,battle,unit,other,payload)
 if not unit:isAlive() or unit:isClone() or unit:isSummoned() or unit:isCommander() or unit:creatureLevel()==0 or battle:getUnitController(unit)~=unit:getOwner() then return end
 for _,entry in ipairs(payload.targets or {}) do
  local target=entry.unit
  if target and target:isDead() and not target:isGhost() and target:isLiving() and not target:isClone() and not target:isSummoned() and not target:isCommander() and target:creatureLevel()>0 and entry.killed>0 and entry.healthBeforeAttack>0 and target:getSide()~=unit:getSide() and battle:isHostile(unit,target) and battle:getUnitController(target)==target:getOwner() then
   local prior=target:getBonuses({type='NONE'}):filter(function(b) return b:getStacking()==KEY end)
   if prior:size()==0 and #battle:getUnitsIf(function(u) return u:getSide()==target:getSide() and u:isAlive() and u:creatureLevel()>0 and not u:isCommander() and not u:isSummoned() and not u:isClone() end)>0 then
    local victim=target:getCreature()
    local creature=LIBRARY:getCreatureByName('retreat-town:amCorpseServant')
    local pos=battle:getAvailableHex(creature,unit:getSide())
    if pos:isValid() and battle:isAccessibleForNewUnit(pos,creature,unit:getSide()) then
     server:addUnitBonus(battle,target,{type='NONE',val=1,duration='ONE_BATTLE',stacking=KEY,hidden=true},false)
     local summon=server:addUnit(battle,{type=creature,count=1,side=unit:getSide(),position=pos,summoned=true})
     if summon then
      local hp=victim:getMaxHealth()
      local desired=math.min(500,math.max(creature:getMaxHealth(),hp+math.floor(hp*math.min(1,math.max(0,((self.val or 1)-1)*0.05)))))
      local extra=desired-summon:getMaxHealth()
      if extra>0 then
       server:addUnitBonus(battle,summon,{type='STACK_HEALTH',val=extra,duration='ONE_BATTLE'},false)
       server:healUnit(battle,summon,extra,ENUM.HealLevel.heal,ENUM.HealPower.permanent)
      end
      server:appendLog(battle,{append={'retreat-town.log.corpseServitude'},replaceNumbers={summon:getMaxHealth()}})
      server:refreshBattleUnits(battle)
     end
    end
   end
  end
 end
end
return Script
