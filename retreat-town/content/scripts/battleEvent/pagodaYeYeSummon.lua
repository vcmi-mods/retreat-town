local Base = require('battleEvent/battleEvent')
local Script = setmetatable({}, {__index=Base})
Script.__index=Script
local KEY='retreat-town:amHuluwa'
local HULU={['retreat-town:amHuluLeaf']=true,['retreat-town:amHuluFlower']=true,['retreat-town:amHuluVine']=true}
function Script:onBattleStart(server,battle,unit)
 if not unit:isAlive() or unit:isSummoned() or unit:isClone() or unit:isCommander() or unit:creatureLevel()==0 then return end
 local side=unit:getSide()
 local total=0
 for _,u in ipairs(battle:getUnitsIf(function(u) return u:getSide()==side and u:isAlive() end)) do
  local key=u:getCreature():getJsonKey()
  if key==KEY then return end
  if HULU[key] and not u:isSummoned() and not u:isClone() then total=total+u:getCount() end
 end
 local creature=LIBRARY:getCreatureByName(KEY)
 local pos=battle:getAvailableHex(creature,side)
 if not pos:isValid() or not battle:isAccessibleForNewUnit(pos,creature,side) then return end
 local summon=server:addUnit(battle,{count=1,type=creature,side=side,position=pos,summoned=true})
 if not summon then return end
 local function bonus(t,sub,val)
  if val<=0 then return end
  server:addUnitBonus(battle,summon,{type=t,subtype=sub,val=val,duration='ONE_BATTLE',sourceType='CREATURE_ABILITY',sourceID=KEY},false)
 end
 local extra=math.max(0,2*((self.val or 0)-10))
 bonus('STACK_HEALTH',nil,2*total)
 bonus('PRIMARY_SKILL','attack',extra)
 bonus('PRIMARY_SKILL','defence',extra)
 bonus('CREATURE_DAMAGE','creatureDamageMin',extra)
 bonus('CREATURE_DAMAGE','creatureDamageMax',extra)
 if total>0 then server:healUnit(battle,summon,2*total,ENUM.HealLevel.heal,ENUM.HealPower.permanent) end
 server:appendLog(battle,{append={'retreat-town.log.yeYeSummon'}})
 server:refreshBattleUnits(battle)
end
return Script
