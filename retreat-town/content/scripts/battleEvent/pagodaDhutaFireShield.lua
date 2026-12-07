local Script = setmetatable({}, {__index = Base})
Script.__index = Script
local function isBuddha(u) return u:getCount()==1 and not u:isClone() and not u:isSummoned() and u:getBonuses({type='NONE'}):filter(function(b) return b:getStacking()=='retreat-town.buddhaEnlightenment.active' end):size()>0 end

local function protection(unit)
    return unit:getBonuses({type = "NONE"}):filter(function(b)
        return b:getStacking() == "retreat-town.dhutaFormation.ready"
    end)
end

-- Fire Shield uses damageUnit directly, not the core:damage spell effect.
-- Delegate all calculation, targeting and animation to the preceding layer.
-- Only intercept the actual reflected injury when a Dhuta formation is ready.
function Script:onAfterAttacked(server, battle, unit, other, payload)
    if not other or not other:isAlive() or other:isClone() then
        return Base.onAfterAttacked(self, server, battle, unit, other, payload)
    end
    local divisor = other:getCreature():getJsonKey() == "retreat-town:amDhutaVenerable" and 9 or 18
    if (not isBuddha(other) and other:getCount() % divisor ~= 0) or protection(other):size() == 0 then
        return Base.onAfterAttacked(self, server, battle, unit, other, payload)
    end
    local proxy = setmetatable({}, {__index = function(_, key)
        local member = server[key]
        if type(member) == "function" then
            return function(_, ...) return member(server, ...) end
        end
        return member
    end})
    function proxy:damageUnit(b, target, amount, ...)
        local ready = protection(target)
        if target:unitID() == other:unitID() and amount > 0 and ready:size() > 0 and (isBuddha(target) or target:getCount() % divisor == 0) then
            local dealt, killed = server:damageUnit(b, target, 0, ...)
            server:removeUnitBonuses(b, target, ready)
            if server:describeChanges() then
                server:appendLog(b, {append = {isBuddha(target) and "retreat-town.log.buddhaGoldenLight" or target:getCreature():getJsonKey() == "retreat-town:amDhutaVenerable" and "retreat-town.log.vajraFormation" or "retreat-town.log.dhutaFormation"}})
            end
            return dealt, killed
        end
        return server:damageUnit(b, target, amount, ...)
    end
    return Base.onAfterAttacked(self, proxy, battle, unit, other, payload)
end

return Script
