local Base = require('battleEvent/battleEvent')
local Script = setmetatable({}, {__index=Base})
Script.__index=Script
local marker='retreat-town.monkeyDeflect.temporary'
function Script:onBeforeAttacked(server,battle,unit,other,payload)
    if not other or not unit:isAlive() or (self.val or 0)<=0 then return end
    if server:rngInt(1,100)>25 then return end
    server:addUnitBonus(battle,unit,{type='GENERAL_DAMAGE_REDUCTION',subtype='damageTypeAll',val=self.val,duration='UNTIL_BEING_ATTACKED',stacking=marker,hidden=true},false)
    local n=unit:getCount()
    server:appendLog(battle,{append={n==1 and 'retreat-town.log.monkeyDeflect.singular' or 'retreat-town.log.monkeyDeflect.plural'},replaceStrings={unit:getCreature():getNameTextID(n)}})
end
function Script:onAfterAttacked(server,battle,unit,other,payload)
    local b=unit:getBonuses({type='GENERAL_DAMAGE_REDUCTION',subtype='damageTypeAll'}):filter(function(x) return x:getStacking()==marker end)
    if b:size()>0 then server:removeUnitBonuses(battle,unit,b) end
end
return Script
