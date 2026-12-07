local Base = require('battleEvent/battleEvent')
local Calc = require('damage/damageCalculator')
local Script=setmetatable({}, {__index=Base})
Script.__index=Script
local TARGET='retreat-town.swordSupport.target'
local SPENT='retreat-town.swordSupport.spent'
local function marker(u,k) return u:getBonuses({type='NONE'}):filter(function(b) return b:getStacking()==k end) end
local function clear(server,battle,u,k)
 local b=marker(u,k); if b:size()>0 then server:removeUnitBonuses(battle,u,b) end
end
local function mark(server,battle,u,k,v)
 server:addUnitBonus(battle,u,{type='NONE',val=v,duration='ONE_BATTLE',stacking=k,hidden=true},true)
end
local function hostile(battle,a,b)
 return battle:isHostile(a,b) and battle:getUnitController(a)~=battle:getUnitController(b)
end
local function bonuses(u)
 local out={}; for _,t in ipairs(Calc:bonusTypes()) do if u:getBonuses({type=t}):size()>0 then out[t]=true end end; return out
end
function Script:onAfterAttack(server,battle,unit,other,payload)
 if payload.isCounter or payload.ranged or unit:isClone() or not unit:isAlive() or not other or not other:isAlive() then return end
 if not hostile(battle,unit,other) then return end
 clear(server,battle,unit,TARGET); mark(server,battle,unit,TARGET,other:unitID()+1)
end
function Script:onActionFinished(server,battle,unit,other,payload)
 local m=marker(unit,TARGET); if m:size()==0 then return end
 local targetId=m:getBonus(1):getVal()-1; clear(server,battle,unit,TARGET)
 if not other or other:unitID()~=unit:unitID() or not unit:isAlive() or unit:isClone() then return end
 local targets=battle:getUnitsIf(function(u) return u:unitID()==targetId and u:isAlive() end)
 local target=targets[1]; if not target or not hostile(battle,unit,target) then return end
 local supporters=battle:getUnitsIf(function(u)
  return u:isAlive() and not u:isClone() and u:isShooter() and u:getCreature():getJsonKey()=='retreat-town:amSwordCultivator' and battle:getUnitController(u)==battle:getUnitController(unit) and hostile(battle,u,target)
 end)
 table.sort(supporters,function(a,b) return a:unitID()<b:unitID() end)
 for _,u in ipairs(supporters) do
  if not unit:isAlive() or not target:isAlive() then break end
  local spent=marker(u,SPENT); local n=spent:size()>0 and spent:getBonus(1):getVal() or 0
  local limit=u:getBonusesValue({type='SHOTS'})
  local blocked=false
  for _,enemy in ipairs(battle:getUnitsIf(function(e) return e:isAlive() and hostile(battle,u,e) end)) do
   if battle:isMeleeAttackPossible(u,enemy) then blocked=true;break end
  end
  if n<limit and not blocked and u:getBonusesValue({type='FORGETFULL'})<100 and not target:isInvincible() then
   clear(server,battle,u,SPENT);mark(server,battle,u,SPENT,n+1)
   local info={attacker=u,defender=target,attackerHex=u:getPosition(),defenderHex=target:getPosition(),attackerBonuses=bonuses(u),defenderBonuses=bonuses(target),chargeDistance=0,shooting=true,luckyStrike=false,unluckyStrike=false,deathBlow=false,doubleDamage=false,attackFactorPerPoint=0.05,attackFactorCap=3.0,defenseFactorPerPoint=0.025,defenseFactorCap=0.7}
   local result=Calc:calculate(battle,info)
   local damage=server:rngInt(result.damage.min,result.damage.max)
   server:castSpell(battle,u,LIBRARY:getSpellByName('retreat-town:swordSupport'),{target},damage)
  end
 end
end
return Script
