local Script = setmetatable({}, {__index = Base})
Script.__index = Script
local chant = 'retreat-town:chantDamage'
Script:declareBonus(chant)
Script:declareBonus('UNDEAD')
function Script:calculate(battle, info)
    local result = Base.calculate(self, battle, info)
    if not self:hasBonusOfType(info.attackerBonuses, chant) or not self:hasBonusOfType(info.defenderBonuses, 'UNDEAD') then return result end
    local bonus = self:getBonusValueOfType(info.attacker, info.attackerBonuses, chant)
    if bonus <= 0 then return result end
    local cap = self:getDamageCap(info)
    local function boost(n)
        if n <= 0 then return n end
        return math.min(cap, n + math.max(1, math.floor(n * bonus / 100)))
    end
    result.damage.min = boost(result.damage.min)
    result.damage.max = boost(result.damage.max)
    result.damageBeforeDefense.min = boost(result.damageBeforeDefense.min)
    result.damageBeforeDefense.max = boost(result.damageBeforeDefense.max)
    result.kills.min, result.kills.max = self:getCasualties(info, result.damage.min, result.damage.max)
    return result
end
return Script
