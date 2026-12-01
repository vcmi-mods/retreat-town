local Base = require('spells/timed')
local Script = setmetatable({}, {__index=Base})
Script.__index=Script
local function adjacent(a,b)
 local hexes=a:getHexes()
 for i=1,hexes:size() do
  local h=hexes:at(i)
  for _,n in ipairs({h:copyToNorthWest(),h:copyToNorthEast(),h:copyToEast(),h:copyToSouthEast(),h:copyToSouthWest(),h:copyToWest()}) do
   if n:isAvailable() and b:coversPos(n) then return true end
  end
 end
 return false
end
local marker = "retreat-town.massPetrification.recastGuard"
local function guarded(u)
 return u:getBonuses({type="NONE"}):filter(function(b) return b:getStacking()==marker end):size()>0
end
function Script:isReceptive(m,u)
 if guarded(u) then return false end
 local stone=LIBRARY:getSpellByName("core:stoneGaze")
 return not u:hasAbsoluteImmunity(stone) and Base.isReceptive(self,m,u)
end
local function targets(self,m)
 local a=m:getUnitCaster()
 if not a or not a:isAlive() or a:isClone() or a:isInvincible() or not self:isReceptive(m,a) then return {} end
 local battle=m:getBattle()
 local out={}
 for _,u in ipairs(battle:getUnitsIf(function(u)
  return u:isAlive() and not u:isInvincible() and battle:getUnitController(a)~=battle:getUnitController(u) and adjacent(a,u) and self:isReceptive(m,u)
 end)) do out[#out+1]={unit=u,hex=u:getPosition()} end
 if #out>0 then table.insert(out,1,{unit=a,hex=a:getPosition()}) end
 return out
end
function Script:applicableGeneral(m,problem)
 if #targets(self,m)>0 then return true end
 problem:addStandard(m,ENUM.SpellCastProblem.noAppropriateTarget)
 return false
end
function Script:applicableTarget(m,problem,target)
 local a=m:getUnitCaster()
 if a and target[1] and target[1].unit and target[1].unit:unitID()==a:unitID() and #targets(self,m)>0 then return true end
 problem:addStandard(m,ENUM.SpellCastProblem.noAppropriateTarget)
 return false
end
function Script:transformTarget(m,aim,spellTarget)
 local a=m:getUnitCaster()
 if a and aim[1] and ((aim[1].unit and aim[1].unit:unitID()==a:unitID()) or (aim[1].hex and aim[1].hex:isValid() and a:coversPos(aim[1].hex))) then return targets(self,m) end
 return {}
end
function Script:apply(m,server,target)
 Base.apply(self,m,server,target)
 local battle=m:getBattle()
 local applied=false
 for _,dest in ipairs(target) do
  if dest.unit and dest.unit:isAlive() then
   server:addUnitBonus(battle,dest.unit,{type="NONE",val=1,turns=4,duration="N_TURNS",stacking=marker,hidden=false,description="@retreat-town.bonus.stonebreaker",icon="bonuses/pagodaStonebreaker.png"},false)
   applied=true
  end
 end
 if applied and server:describeChanges() then
  server:appendLog(battle,{append={"retreat-town.log.stonebreaker"}})
 end
end
return Script
