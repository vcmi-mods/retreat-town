local Base = require("battleEvent/battleEvent")
local Script = setmetatable({}, {__index = Base})
Script.__index = Script

-- Prototype: own first strike only, not retaliation or additional strikes.
function Script:onBeforeAttack(server, battle, unit, other, payload)
    if not unit:isAlive() then return end
    if payload and (payload.isCounter or (payload.attackIndex or 0) > 0) then return end
    local count = unit:getCount()
    if count <= 0 or count % 7 ~= 0 then return end
    local spell = LIBRARY:getSpellByName("bless")
    if not spell then return end
    local key = spell:getJsonKey()
    local active = unit:getBonuses({sourceType = ENUM.BonusSource.spellEffect}):filter(function(bonus)
        return bonus:getSourceID() == key
    end)
    if active:size() > 0 then return end
    -- Passive spell application does not remove opposing spell effects.
    local curse = LIBRARY:getSpellByName("curse")
    if curse then
        local curseKey = curse:getJsonKey()
        local opposing = unit:getBonuses({sourceType = ENUM.BonusSource.spellEffect}):filter(function(bonus)
            return bonus:getSourceID() == curseKey
        end)
        if opposing:size() > 0 then server:removeUnitBonuses(battle, unit, opposing) end
    end
    server:applySpellEffects(battle, unit, spell, {unit}, 1, 1, true)
    server:appendLog(battle, {append = {"retreat-town.log.sevenSeedsBlessing"}})
end
function Script:onBattleStart(server, battle, unit, other)
    if not unit:isAlive() then return end
    server:addUnitBonus(battle, unit, {
        type = "STACKS_SPEED", val = 1, duration = "ONE_BATTLE",
        sourceType = "OTHER", stacking = "retreat-town.surfaceSpeed",
        limiters = {"noneOf", {type = "TERRAIN_LIMITER", terrain = "core:subterra"}}
    }, true)
end
return Script
