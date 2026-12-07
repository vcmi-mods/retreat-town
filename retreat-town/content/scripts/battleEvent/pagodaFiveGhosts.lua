local Base=require('battleEvent/battleEvent')
local Script=setmetatable({}, {__index=Base})
Script.__index=Script
local KEY='retreat-town.fiveGhosts.identity'
local KILLS='retreat-town.fiveGhosts.kills'
local function marker(u,key)
 return u:getBonuses({type='NONE'}):filter(function(b) return b:getStacking()==key end)
end
local function mark(server,battle,u,key,n)
 local b=marker(u,key); if b:size()>0 then server:removeUnitBonuses(battle,u,b) end
 server:addUnitBonus(battle,u,{type='NONE',val=n,duration='ONE_BATTLE',stacking=key,hidden=true},false)
end
local function grow(server,battle,u,n)
 if n<=0 then return end
 for _,v in ipairs({{'STACK_HEALTH',nil,5*n},{'PRIMARY_SKILL','attack',n},{'PRIMARY_SKILL','defence',n},{'CREATURE_DAMAGE','creatureDamageMin',n},{'CREATURE_DAMAGE','creatureDamageMax',n}}) do
  server:addUnitBonus(battle,u,{type=v[1],subtype=v[2],val=v[3],duration='ONE_BATTLE',sourceType='CREATURE_ABILITY',sourceID='retreat-town:amGhostFamiliar'},false)
 end
 server:healUnit(battle,u,5*n,ENUM.HealLevel.heal,ENUM.HealPower.permanent)
end
function Script:onBattleStart(server,battle,unit)
 if not unit:isAlive() or unit:isSummoned() or unit:isClone() or unit:isCommander() or unit:creatureLevel()==0 then return end
 local side=unit:getSide()
 for _,u in ipairs(battle:getUnitsIf(function(u) return u:getSide()==side end)) do
  if marker(u,KEY):size()>0 then return end
 end
 local creature=LIBRARY:getCreatureByName('retreat-town:amGhostFamiliar')
 local summonedCount=0
 for i=1,5 do
  local pos=battle:getAvailableHex(creature,side)
  if not pos:isValid() or not battle:isAccessibleForNewUnit(pos,creature,side) then break end
  local summon=server:addUnit(battle,{count=1,type=creature,side=side,position=pos,summoned=true})
  if not summon then break end
  mark(server,battle,summon,KEY,i)
  mark(server,battle,summon,KILLS,0)
  local n=math.max(0,math.floor(((self.val or 1)-1)/5))
  grow(server,battle,summon,n)
  summonedCount=summonedCount+1
 end
 if summonedCount>0 and server:describeChanges() then
  server:appendLog(battle,{append={'retreat-town.log.fiveGhosts.summary'},replaceNumbers={summonedCount}})
 end
 server:refreshBattleUnits(battle)
end
function Script:onAfterAttack(server,battle,unit,other,payload)
 local identity=marker(unit,KEY)
 if identity:size()==0 or not unit:isAlive() or unit:isClone() or battle:getUnitController(unit)~=unit:getOwner() then return end
 for _,entry in ipairs(payload.targets or {}) do
  local target=entry.unit
  if target and not target:isAlive() and entry.killed>0 and entry.healthBeforeAttack>0 and not target:isClone() and not target:isSummoned() and not target:isCommander() and target:creatureLevel()>0 and target:getSide()~=unit:getSide() and battle:isHostile(unit,target) and battle:getUnitController(unit)~=battle:getUnitController(target) then
   local victimKey='retreat-town.fiveGhosts.victim.'..tostring(target:getSlot())
   if marker(unit,victimKey):size()==0 then
   for _,u in ipairs(battle:getUnitsIf(function(u) return u:getSide()==unit:getSide() and u:isAlive() and not u:isClone() end)) do
    if marker(u,KEY):size()>0 then mark(server,battle,u,victimKey,1) end
   end
   local k=marker(unit,KILLS); local n=k:size()>0 and k:getBonus(1):getVal() or 0
   mark(server,battle,unit,KILLS,n+1)
   grow(server,battle,unit,1)
   if server:describeChanges() then server:appendLog(battle,{append={'retreat-town.log.fiveGhosts.kill'},replaceNumbers={identity:getBonus(1):getVal(),n+1}}) end
  end
 end
end
end
return Script
