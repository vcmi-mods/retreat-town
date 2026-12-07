local Base = require('battleEvent/battleEvent')
local Script = setmetatable({}, {__index=Base})
Script.__index=Script
local marker='retreat-town.monkeyResurrection.snapshot'
local function snapshot(unit)
    return unit:getBonuses({type='NONE'}):filter(function(b) return b:getStacking()==marker end)
end
local function remember(server,battle,unit,before)
    if unit:isClone() or (not before and not unit:isAlive()) then return end
    if snapshot(unit):size()>0 then return end
    server:addUnitBonus(battle,unit,{type='NONE', val=before or unit:getCount(), duration='ONE_BATTLE', stacking=marker, hidden=true},true)
end
function Script:onBeforeAttack(server,battle,unit,other,payload) remember(server,battle,unit) end
function Script:onBeforeAttacked(server,battle,unit,other,payload) remember(server,battle,unit) end
-- ERA tracks the acting stack and the selected destination stack (BG:N/E).
-- SPELL_HIT exposes affected targets but not the selected hex. Handle only an
-- unambiguous single target; mass/area casts are deferred for fidelity.
function Script:onSpellHit(server,battle,unit,other,payload)
    if not payload or #(payload.targets or {})~=1 then return end
    local entry=self:ownEntry(unit,payload)
    if not entry or not entry.unitBefore or (entry.killed or 0)<1 then return end
    remember(server,battle,unit,entry.unitBefore:getCount())
end
function Script:onActionFinished(server,battle,unit,other,payload)
    local previous=snapshot(unit)
    if previous:size()==0 then return end
    local before=previous:getBonus(1):getVal()
    server:removeUnitBonuses(battle,unit,previous)
    if unit:isClone() or not unit:isValidTarget(true) then return end
    local limit=math.floor((before-unit:getCount())/5)
    if limit<1 then return end
    -- A corpse occupied by a living stack must not be resurrected.
    if unit:isDead() then
        local occupied=battle:getUnitByPos(unit:getPosition(),true)
        if occupied and occupied:unitID()~=unit:unitID() then return end
    end
    local count=server:rngInt(0,limit)
    if count==0 then return end
    local _, revived=server:healUnit(battle,unit,count*unit:getMaxHealth(),ENUM.HealLevel.resurrect,ENUM.HealPower.permanent)
    if revived>0 then
        server:showBattleAnimation(battle,{{unit=unit}},'C01SPE0','RESURECT',0.5)
        server:appendLog(battle,{append={revived==1 and 'retreat-town.log.monkeyRevive.singular' or 'retreat-town.log.monkeyRevive.plural'},replaceStrings={unit:getCreature():getNameTextID(revived)},replaceNumbers={revived}})
    end
end
return Script
