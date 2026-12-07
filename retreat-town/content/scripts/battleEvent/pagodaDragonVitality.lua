local Base = require('battleEvent/battleEvent')
local Script = setmetatable({}, {__index=Base})
Script.__index=Script
local function restore(server,battle,unit)
 if not unit:isAlive() or unit:isClone() then return end
 local heal=math.min(unit:getMaxHealth()-unit:getFirstHPleft(),10*unit:getCount())
 local negative=unit:getBonuses({}):filter(function(b)
  if b:getSource()~=ENUM.BonusSource.spellEffect then return false end
  if b:getSourceID()=="core:berserk" then return false end
  local spell=LIBRARY:getSpellByName(b:getSourceID())
  return spell and spell:isNegative() and not spell:isPersistent() and not spell:isAdventure()
 end)
 if heal<=0 and negative:size()==0 then return end
 if heal>0 then server:healUnit(battle,unit,heal,ENUM.HealLevel.heal,ENUM.HealPower.permanent) end
 if negative:size()>0 then server:removeUnitBonuses(battle,unit,negative) end
 server:showBattleAnimation(battle,{{unit=unit}},'C03SPW','CURE',0.5)
 if server:describeChanges() then server:appendLog(battle,{append={'retreat-town.log.dragonVitality'}}) end
end
function Script:onBattleStart(server,battle,unit,other,payload) restore(server,battle,unit) end
function Script:onRoundStart(server,battle,unit,other,payload) restore(server,battle,unit) end
return Script
