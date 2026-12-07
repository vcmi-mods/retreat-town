local Base = require('battleEvent/battleEvent')
local Script = setmetatable({}, {__index=Base})
Script.__index=Script
local KEY='retreat-town.deerMadness.pending'
local function pending(u)
 return u:getBonuses({type='NONE'}):filter(function(b) return b:getStacking()==KEY end)
end
function Script:onAfterAttacked(server,battle,unit,other,payload)
 if payload.isCounter or payload.ranged or unit:isClone() or not unit:isAlive() or not other or not other:isAlive() or other:isClone() then return end
 if not payload.targets[1] or not payload.targets[1].unit or payload.targets[1].unit:unitID()~=unit:unitID() then return end
 if battle:getUnitController(unit)==battle:getUnitController(other) then return end
 if pending(unit):size()==0 then
  server:addUnitBonus(battle,unit,{type='NONE',val=28105,sourceType='CREATURE_ABILITY',sourceID=unit:getCreature():getJsonKey(),duration='ONE_BATTLE',stacking=KEY,hidden=true},false)
 end
end
function Script:onActionFinished(server,battle,unit,other,payload)
 local marker=pending(unit)
 if marker:size()==0 then return end
 server:removeUnitBonuses(battle,unit,marker)
 if not unit:isAlive() or not other or other:unitID()==unit:unitID() or not other:isAlive() or other:isClone() or unit:isClone() then return end
 if battle:getUnitController(unit)==battle:getUnitController(other) then return end
 local filter={type='ATTACKS_NEAREST_CREATURE'}
 local already=other:hasBonuses(filter)
 server:castSpell(battle,unit,LIBRARY:getSpellByName('core:berserk'),{other},0)
 if not already and other:hasBonuses(filter) and server:describeChanges() then
  server:appendLog(battle,{append={'retreat-town.log.deerMadness'}})
 end
end
return Script
