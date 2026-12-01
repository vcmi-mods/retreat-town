local Script=setmetatable({}, {__index=Base}); Script.__index=Script
local function isBuddha(u) return u:getCount()==1 and not u:isClone() and not u:isSummoned() and u:getBonuses({type='NONE'}):filter(function(b) return b:getStacking()=='retreat-town.buddhaEnlightenment.active' end):size()>0 end
local function marker(u)
 return u:getBonuses({type='NONE'}):filter(function(b) return b:getStacking()=='retreat-town.dhutaFormation.ready' end)
end
local function protects(mechanics,u)
 if not u:isAlive() or u:isClone() or marker(u):size()==0 then return false end
 local divisor=u:getCreature():getJsonKey()=='retreat-town:amDhutaVenerable' and 9 or 18
 return isBuddha(u) or u:getCount()%divisor==0
end
function Script:damageForTarget(index,mechanics,u)
 local raw=Base.damageForTarget(self,index,mechanics,u)
 if protects(mechanics,u) and raw>0 then return 0 end
 return raw
end
function Script:apply(mechanics,server,target)
 local consume={}
 for i,dest in ipairs(target) do
  local u=dest.unit
  if u and protects(mechanics,u) and Base.damageForTarget(self,i-1,mechanics,u)>0 then consume[#consume+1]=u end
 end
 Base.apply(self,mechanics,server,target)
 local battle=mechanics:getBattle()
 for _,u in ipairs(consume) do
  local b=marker(u)
  if b:size()>0 then
   server:removeUnitBonuses(battle,u,b)
   if server:describeChanges() then server:appendLog(battle,{append={isBuddha(u) and 'retreat-town.log.buddhaGoldenLight' or u:getCreature():getJsonKey()=='retreat-town:amDhutaVenerable' and 'retreat-town.log.vajraFormation' or 'retreat-town.log.dhutaFormation'}}) end
  end
 end
end
return Script
