local Base=require('battleEvent/battleEvent')
local Script=setmetatable({}, {__index=Base})
Script.__index=Script
local dirs={'copyToNorthWest','copyToNorthEast','copyToEast','copyToSouthEast','copyToSouthWest','copyToWest'}
local function key(h) return h:getX()+17*h:getY() end
function Script:onAfterAttack(server,battle,unit,other,payload)
 if not payload.ranged then
  if unit:isAlive() and not unit:isClone() and other and other:isAlive() and not other:isInvincible() and battle:isHostile(unit,other) and battle:isMeleeAttackPossible(unit,other) then
   server:castSpell(battle,unit,LIBRARY:getSpellByName('core:bind'),{other},0)
  end
  return
 end
 if payload.isCounter or not unit:isAlive() or unit:isClone() or not other or not other:isAlive() or other:isClone() or other:isTurret() or other:isCommander() or other:creatureLevel()==0 or other:isInvincible() or other:getCreature():isDoubleWide() or battle:hasFortifications() or battle:getTacticDistance()>0 then return end
 if not battle:isHostile(unit,other) or battle:getUnitController(unit)==battle:getUnitController(other) then return end
 local origin=other:getPosition(); local goal=key(unit:getPosition())
 for _,d in ipairs(dirs) do
  local h=origin[d](origin); local dest=h
  for i=1,17 do
   if not h:isAvailable() then break end
   if key(h)==goal then
    if i>1 and battle:isAccessibleForNewUnit(dest,other:getCreature(),other:getSide()) and not battle:getUnitByPos(dest,false) and #battle:getObstaclesOnPos(dest,false)==0 then
     server:moveUnit(battle,other,dest,true)
     server:appendLog(battle,{append={'retreat-town.log.soulHook'},replaceNumbers={key(origin),key(dest)}})
    end
    return
   end
   h=h[d](h)
  end
 end
end
return Script
