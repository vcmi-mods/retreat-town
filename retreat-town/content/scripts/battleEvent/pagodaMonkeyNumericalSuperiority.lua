local Base = require('battleEvent/battleEvent')
local Script = setmetatable({}, {__index=Base})
Script.__index=Script
local marker='retreat-town.monkeyNumericalSuperiority.counter'
function Script:onBeforeAttack(server,battle,unit,other,payload)
    if payload and payload.isCounter then
        server:addUnitBonus(battle,unit,{type='NONE',val=1,duration='ONE_BATTLE',stacking=marker,hidden=true},true)
    end
end
function Script:onAfterAttack(server,battle,unit,other,payload)
    local b=unit:getBonuses({type='NONE'}):filter(function(x) return x:getStacking()==marker end)
    if b:size()>0 then server:removeUnitBonuses(battle,unit,b) end
end
function Script:onActionFinished(server,battle,unit,other,payload)
    self:onAfterAttack(server,battle,unit,other,payload)
end
return Script
