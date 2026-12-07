local Base=require('battleEvent/battleEvent')
local Script=setmetatable({}, {__index=Base})
Script.__index=Script
local PREFIX='retreat-town.butterflyDance.'
local function eligible(u)
 return u:isAlive() and not u:isClone() and not u:isSummoned() and not u:isCommander() and u:creatureLevel()>0
end
local function marker(u,key)
 return u:getBonuses({type='NONE'}):filter(function(b) return b:getStacking()==key end):size()>0
end
local function attacks(self,server,battle,unit)
 if not eligible(unit) or battle:getUnitController(unit)~=unit:getOwner() then return end
 local side=unit:getSide()
 local key=PREFIX..tostring(side)..'.'
 local lock=key..'round'
 if marker(unit,lock) then return end
 -- Every existing ally receives the round guard, not only the current bearer.
 for _,u in ipairs(battle:getUnitsIf(function(u) return u:getSide()==side and u:isAlive() end)) do
  server:addUnitBonus(battle,u,{type='NONE',val=0,duration='N_TURNS',turns=1,stacking=lock,hidden=true},true)
 end
 local spent=unit:getBonuses({type='NONE'}):filter(function(b) return string.sub(b:getStacking() or '',1,#key+5)==key..'used.' end):size()
 local hero=GAME:getHeroByType(LIBRARY:getHeroTypeByName('retreat-town:11mengDie'))
 if not hero or hero:getOwner()~=unit:getOwner() then return end
 local budget=math.max(0,math.min(3,hero:getLevel()-spent))
 local damage=0
 for _,stat in ipairs({ENUM.PrimarySkill.attack,ENUM.PrimarySkill.defence,ENUM.PrimarySkill.spellpower,ENUM.PrimarySkill.knowledge}) do damage=damage+hero:getPrimarySkill(stat) end
 damage=math.max(0,2*damage)
 for i=1,budget do
  local targets=battle:getUnitsIf(function(u)
   return u:isAlive() and u:getSide()~=side and battle:isHostile(unit,u) and battle:getUnitController(u)==u:getOwner() and u:creatureLevel()>0 and not u:isInvincible() and not u:hasBonuses({type='NOT_ACTIVE'})
  end)
  if #targets==0 then break end
  local target=targets[server:rngInt(1,#targets)]
  spent=spent+1
  server:addBattleBonus(battle,{type='NONE',val=0,duration='ONE_BATTLE',stacking=key..'used.'..tostring(spent),hidden=true})
  server:showBattleAnimation(battle,{{unit=target}},'C06SPW','FORGET',0.7,true)
  local dealt,killed=server:damageUnit(battle,target,damage)
  server:appendLog(battle,{append={'retreat-town.log.butterflyHit'},replaceNumbers={dealt,hero:getLevel()-spent}})
  if target:isAlive() and target:hasBonuses({type='SHOOTER'}) and not target:hasBonuses({type='FORGETFULL'}) then
   local spell=LIBRARY:getSpellByName('core:forgetfulness')
   server:applySpellEffects(battle,unit,spell,{target},2,1,false)
   if target:hasBonuses({type='FORGETFULL'}) then server:appendLog(battle,{append={'retreat-town.log.butterflyForget'}}) end
  end
 end
end
function Script:onBattleStart(server,battle,unit) attacks(self,server,battle,unit) end
function Script:onRoundStart(server,battle,unit) attacks(self,server,battle,unit) end
return Script
