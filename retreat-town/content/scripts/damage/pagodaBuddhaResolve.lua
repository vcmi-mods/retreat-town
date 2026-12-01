local Script=setmetatable({}, {__index=Base}); Script.__index=Script
local function enlightened(u)
 return u:getCount()==1 and not u:isClone() and not u:isSummoned() and u:getBonuses({type="NONE"}):filter(function(b) return b:getStacking()=="retreat-town.buddhaEnlightenment.active" end):size()>0
end
local function extra(u)
 return enlightened(u) and math.floor(u:getBaseAmount()/10) or 0
end
function Script:getBaseDamageSingle(info)
 local lo,hi=Base.getBaseDamageSingle(self,info)
 local u=info.attacker
 if enlightened(u) then
  local extra=math.floor(u:getBaseAmount()/10)
  return lo+extra,hi+extra
 end
 return lo,hi
end
-- Conditional combat calculation only; never grant permanent unit-stat bonuses.
-- Native Frenzy converts defense remaining after the target's reduction into attack.
-- Apply only the difference in that conversion, preserving all prior patches.
function Script:getAttackFromFrenzy(info)
 local value=Base.getAttackFromFrenzy(self,info)
 local bonus=extra(info.attacker)
 if bonus==0 then return value end
 local frenzy=self:getBonusValueOfType(info.attacker,info.attackerBonuses,"IN_FRENZY")
 if frenzy==0 then return value end
 local raw=info.attacker:getDefense(info.shooting)
 local before=raw+self:getDefenseIgnored(info,info.defender,info.defenderBonuses,raw)
 local after=raw+bonus+self:getDefenseIgnored(info,info.defender,info.defenderBonuses,raw+bonus)
 return value+math.floor(frenzy*after/100)-math.floor(frenzy*before/100)
end
function Script:getAttack(info)
 local value=Base.getAttack(self,info)
 local bonus=extra(info.attacker)
 if bonus==0 then return value end
 local raw=info.attacker:getAttack(info.shooting)
 return value+bonus+self:getAttackIgnored(info,raw+bonus)-self:getAttackIgnored(info,raw)
end
function Script:getDefense(info)
 local value=Base.getDefense(self,info)
 local bonus=extra(info.defender)
 if bonus==0 or self:hasBonusOfType(info.defenderBonuses,"IN_FRENZY") then return value end
 local raw=info.defender:getDefense(info.shooting)
 return value+bonus+self:getDefenseIgnored(info,info.attacker,info.attackerBonuses,raw+bonus)-self:getDefenseIgnored(info,info.attacker,info.attackerBonuses,raw)
end
return Script
