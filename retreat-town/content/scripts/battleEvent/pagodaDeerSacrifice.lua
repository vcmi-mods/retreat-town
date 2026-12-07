local Base = require('battleEvent/battleEvent')
local Script = setmetatable({}, {__index=Base})
Script.__index=Script
local KEY='retreat-town.deerSacrifice.snapshot'
local function snapshot(u,key)
 return u:getBonuses({type='NONE'}):filter(function(b) return b:getStacking()==key end)
end
local function remember(server,battle,unit,other,payload,defending)
 if payload.ranged or payload.isCounter or not unit:isAlive() or unit:isClone() or not other or not other:isAlive() or other:isClone() then return end
 if battle:getUnitController(unit)==battle:getUnitController(other) then return end
 local primary=payload.targets[1]
 if not primary or not primary.unit or primary.unit:unitID()~=(defending and unit:unitID() or other:unitID()) then return end
 if snapshot(unit,KEY):size()>0 then return end
 local desiredWound=math.max(0,other:getMaxHealth()-other:getFirstHPleft()-unit:getMaxHealth())
 server:addUnitBonus(battle,unit,{type='NONE',val=other:unitID(),valueType='BASE_NUMBER',sourceType='CREATURE_ABILITY',sourceID=unit:getCreature():getJsonKey(),duration='ONE_BATTLE',stacking=KEY,hidden=true},false)
 server:addUnitBonus(battle,unit,{type='NONE',val=desiredWound,valueType='PERCENT_TO_ALL',sourceType='CREATURE_ABILITY',sourceID=unit:getCreature():getJsonKey(),duration='ONE_BATTLE',stacking=KEY..'.wound',hidden=true},false)
end
function Script:onBeforeAttack(server,battle,unit,other,payload)
 remember(server,battle,unit,other,payload,false)
end
function Script:onBeforeAttacked(server,battle,unit,other,payload)
 remember(server,battle,unit,other,payload,true)
end
function Script:onActionFinished(server,battle,unit,other,payload)
 local marker=snapshot(unit,KEY)
 local wound=snapshot(unit,KEY..'.wound')
 if marker:size()==0 or wound:size()==0 then return end
 local data={marker:getBonus(1):getVal(),wound:getBonus(1):getVal()}
 server:removeUnitBonuses(battle,unit,marker)
 server:removeUnitBonuses(battle,unit,wound)
 if unit:isAlive() or unit:isClone() or not other then return end
 if other:unitID()~=unit:unitID() and other:unitID()~=data[1] then return end
 local targets=battle:getUnitsIf(function(u) return u:unitID()==data[1] and u:isAlive() and not u:isClone() end)
 if #targets~=1 then return end
 local target=targets[1]
 local heal=math.max(0,target:getMaxHealth()-target:getFirstHPleft()-data[2])
 local negative=target:getBonuses({}):filter(function(b)
  if b:getSource()~=ENUM.BonusSource.spellEffect then return false end
  local spell=LIBRARY:getSpellByName(b:getSourceID())
  return spell and spell:isNegative() and not spell:isPersistent() and not spell:isAdventure()
 end)
 if heal<=0 and negative:size()==0 then return end
 if heal>0 then server:healUnit(battle,target,heal,ENUM.HealLevel.heal,ENUM.HealPower.permanent) end
 if negative:size()>0 then server:removeUnitBonuses(battle,target,negative) end
 server:showBattleAnimation(battle,{{unit=target}},'C03SPW','CURE',0.5)
 if server:describeChanges() then server:appendLog(battle,{append={'retreat-town.log.deerSacrifice'}}) end
end
return Script
