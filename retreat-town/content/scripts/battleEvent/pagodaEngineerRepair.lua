local Base=require('battleEvent/battleEvent')
local Script=setmetatable({}, {__index=Base})
Script.__index=Script
function Script:onRoundStart(server,battle,unit)
 if not unit:isAlive() or unit:isClone() or unit:isSummoned() or battle:getUnitController(unit)~=unit:getOwner() then return end
 local wound=unit:getMaxHealth()-unit:getFirstHPleft()
 if wound<=0 then return end
 for _,cart in ipairs(battle:getUnitsIf(function(u) return u:isAlive() and not u:isClone() and not u:isSummoned() and u:getSide()==unit:getSide() and u:getCreature():getJsonKey()=='core:ammoCart' and battle:getUnitController(u)==battle:getUnitController(unit) end)) do
  local healed=server:healUnit(battle,unit,math.min(wound,self.val or 20),ENUM.HealLevel.heal,ENUM.HealPower.permanent)
  if healed>0 and server:describeChanges() then server:appendLog(battle,{append={'retreat-town.log.engineerRepair'},replaceNumbers={healed}}) end
  break
 end
end
return Script
