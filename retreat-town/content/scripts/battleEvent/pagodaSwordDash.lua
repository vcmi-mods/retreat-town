local Base = require('battleEvent/battleEvent')
local Calc = require('damage/damageCalculator')
local Script = setmetatable({}, {__index=Base})
Script.__index=Script
local START='retreat-town.swordDash.start'
local USED='retreat-town.swordDash.used'
local directions={'copyToNorthWest','copyToNorthEast','copyToEast','copyToSouthEast','copyToSouthWest','copyToWest'}
local function key(hex) return hex:getX()+17*hex:getY() end
local function marker(unit, name)
 return unit:getBonuses({type='NONE'}):filter(function(b) return b:getStacking()==name end)
end
local function clear(server,battle,unit,name)
 local b=marker(unit,name)
 if b:size()>0 then server:removeUnitBonuses(battle,unit,b) end
end
local function mark(server,battle,unit,name,val)
 server:addUnitBonus(battle,unit,{type='NONE',val=val,duration='ONE_BATTLE',stacking=name,hidden=true},true)
end
local function eligible(battle,unit)
 local name=unit:getCreature():getJsonKey()
 return (name=='retreat-town:amSwordCultivator' or name=='retreat-town:amGoldenCoreCultivator')
  and unit:isAlive() and not unit:isClone() and battle:getTacticDistance()==0
  and unit:getBonuses({type='FLYING'}):size()>0
end
-- Native hostility is asymmetric under Hypnotize. Avoid automatic friendly fire
-- against troops presently commanded by the same player, while respecting native targeting.
local function hostile(battle,actor,target)
 return battle:isHostile(actor,target) and battle:getUnitController(actor)~=battle:getUnitController(target)
end
local function present(unit)
 local b={}
 for _,t in ipairs(Calc:bonusTypes()) do if unit:getBonuses({type=t}):size()>0 then b[t]=true end end
 return b
end
function Script:onBeforeMove(server,battle,unit,other,payload)
 clear(server,battle,unit,START)
 if not eligible(battle,unit) or marker(unit,USED):size()>0 then return end
 mark(server,battle,unit,START,key(unit:getPosition())+1)
end
function Script:onAfterMove(server,battle,unit,other,payload)
 local old=marker(unit,START)
 if old:size()==0 then return end
 local start=old:getBonus(1):getVal()-1
 clear(server,battle,unit,START)
 if not eligible(battle,unit) then return end
 local destination=unit:getPosition()
 if start==key(destination) then return end
 -- Ignore a second movement in the same action (return after strike).
 mark(server,battle,unit,USED,1)
 for _,dir in ipairs(directions) do
  local hex=destination; local path={}
  for step=1,17 do
   hex=hex[dir](hex)
   if not hex:isAvailable() then break end
   if key(hex)==start then
    local targets,seen,blocked={},{},false
    -- In travel order, not backwards. Do not count wide units twice.
    local previous=hex
    for i=#path,1,-1 do
     local h=path[i]
     if #battle:getObstaclesOnPos(h,true)>0 then blocked=true end
     -- Conservative: do not cross a standing wall. Fixed siege geometry still needs QA.
     if battle:hasFortifications() then
      local part=battle:hexToWallPart(h)
      if part==ENUM.WallPart.indestructiblePart or part==ENUM.WallPart.indestructibleGate or battle:isWallPartAttackable(part) then blocked=true end
     end
     local target=battle:getUnitByPos(h,true)
     if target and target:isAlive() and not target:isTurret() and hostile(battle,unit,target) and not seen[target:unitID()] then
      seen[target:unitID()]=true
      targets[#targets+1]={unit=target,from=previous,hex=h}
     end
     previous=h
    end
    if blocked then return end
    local spell=LIBRARY:getSpellByName('retreat-town:swordDash')
    for _,entry in ipairs(targets) do
     local target=entry.unit
     if not unit:isAlive() then break end
     if target:isAlive() and not target:isInvincible() and hostile(battle,unit,target) then
      local info={attacker=unit,defender=target,attackerHex=entry.from,defenderHex=entry.hex,attackerBonuses=present(unit),defenderBonuses=present(target),chargeDistance=0,shooting=false,luckyStrike=false,unluckyStrike=false,deathBlow=false,doubleDamage=false,attackFactorPerPoint=0.05,attackFactorCap=3.0,defenseFactorPerPoint=0.025,defenseFactorCap=0.7}
      local result=Calc:calculate(battle,info)
      local raw=server:rngInt(result.damage.min,result.damage.max)
      server:castSpell(battle,unit,spell,{target},raw)
     end
    end
    return
   end
   path[#path+1]=hex
  end
 end
end
function Script:onActionFinished(server,battle,unit,other,payload)
 clear(server,battle,unit,START)
 clear(server,battle,unit,USED)
end
return Script
