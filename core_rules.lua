-- Pure character rules module (no graphics or framework dependencies).
-- Handles 2d6 table rolls, ICONS Assembled Point-Buy calculations, and derived stat recalculation.

local CoreRules = {}

CoreRules.ORIGINS = {
    "Trained",
    "Transformed",
    "Birthright",
    "Gimmick",
    "Artificial",
    "Unearthly",
}

CoreRules.ABILITY_KEYS = {
    "prowess",
    "coordination",
    "strength",
    "intellect",
    "awareness",
    "willpower",
}

-- Standard ICONS: The Assembled Edition point-buy total (p. 68: 45 points total).
CoreRules.DEFAULT_POINT_BUDGET = 45
CoreRules.MIN_ABILITY = 1
CoreRules.MAX_ABILITY = 10

-- Rolls 2d6 and maps the total to a character origin category.
-- Returns the selected origin string and the raw 2d6 total.
function CoreRules.origins(rng)
    rng = rng or math.random
    local d1 = rng(1, 6)
    local d2 = rng(1, 6)
    local total = d1 + d2
    local origin

    if total <= 4 then
        origin = "Trained"
    elseif total <= 6 then
        origin = "Transformed"
    elseif total <= 7 then
        origin = "Birthright"
    elseif total <= 9 then
        origin = "Gimmick"
    elseif total <= 10 then
        origin = "Artificial"
    else
        origin = "Unearthly"
    end

    return origin, total
end

-- Cycles to the next origin in the ICONS Assembled list (useful in Point-Buy mode).
function CoreRules.nextOrigin(current)
    for i, name in ipairs(CoreRules.ORIGINS) do
        if name == current then
            return CoreRules.ORIGINS[(i % #CoreRules.ORIGINS) + 1]
        end
    end
    return CoreRules.ORIGINS[1]
end

-- Rolls 2d6 and converts the sum into an ability rank on a 1-8 starting scale.
-- Returns the resulting ability level and the raw 2d6 total.
function CoreRules.abilities(rng)
    rng = rng or math.random
    local die1 = rng(1, 6)
    local die2 = rng(1, 6)
    local total = die1 + die2
    local ability

    if total <= 2 then
        ability = 1
    elseif total == 3 then
        ability = 2
    elseif total == 4 then
        ability = 3
    elseif total <= 6 then
        ability = 4
    elseif total <= 8 then
        ability = 5
    elseif total <= 10 then
        ability = 6
    elseif total == 11 then
        ability = 7
    else
        ability = 8
    end

    return ability, total
end

-- Rolls 2d6 to determine the starting number of powers (2 to 5).
-- Returns the power count and the raw 2d6 total.
function CoreRules.powers(rng)
    rng = rng or math.random
    local d1 = rng(1, 6)
    local d2 = rng(1, 6)
    local total = d1 + d2
    local powers

    if total <= 4 then
        powers = 2
    elseif total <= 7 then
        powers = 3
    elseif total <= 10 then
        powers = 4
    else
        powers = 5
    end

    return powers, total
end

-- Total points spent across the 6 core abilities (1 point per rank).
function CoreRules.spentAbilityPoints(char)
    local spent = 0
    for _, key in ipairs(CoreRules.ABILITY_KEYS) do
        spent = spent + (char[key] or CoreRules.MIN_ABILITY)
    end
    return spent
end

-- Remaining points in the Point-Buy pool.
function CoreRules.remainingPoints(char, budget)
    budget = budget or CoreRules.DEFAULT_POINT_BUDGET
    return budget - CoreRules.spentAbilityPoints(char)
end

-- Attempts to set a single ability in Point-Buy mode without exceeding `budget`.
-- Returns: actualNewValue, changed, clamped
function CoreRules.setAbilityPointBuy(char, key, desired, budget)
    budget = budget or CoreRules.DEFAULT_POINT_BUDGET
    local current = char[key] or CoreRules.MIN_ABILITY
    local target = math.max(CoreRules.MIN_ABILITY, math.min(CoreRules.MAX_ABILITY, math.floor(desired)))
    local remaining = CoreRules.remainingPoints(char, budget)
    local maxAffordable = math.min(CoreRules.MAX_ABILITY, current + math.max(0, remaining))

    local clamped = false
    if target > maxAffordable then
        target = maxAffordable
        clamped = true
    end

    local changed = (target ~= current)
    char[key] = target
    CoreRules.recalc(char)
    return target, changed, clamped
end

-- Trims abilities evenly if total spent exceeds `budget` when switching into Point-Buy mode.
function CoreRules.fitToBudget(char, budget)
    budget = math.max(#CoreRules.ABILITY_KEYS * CoreRules.MIN_ABILITY, budget or CoreRules.DEFAULT_POINT_BUDGET)
    local trimmed = false
    while CoreRules.spentAbilityPoints(char) > budget do
        local hiKey, hiVal = nil, CoreRules.MIN_ABILITY
        for _, key in ipairs(CoreRules.ABILITY_KEYS) do
            local v = char[key] or CoreRules.MIN_ABILITY
            if v > hiVal then
                hiVal = v
                hiKey = key
            end
        end
        if not hiKey then break end
        char[hiKey] = char[hiKey] - 1
        trimmed = true
    end
    CoreRules.recalc(char)
    return trimmed
end

-- Resets all 6 abilities to 1 (refunds all optional points back into the pool).
function CoreRules.resetPointBuy(char)
    for _, key in ipairs(CoreRules.ABILITY_KEYS) do
        char[key] = CoreRules.MIN_ABILITY
    end
    CoreRules.recalc(char)
end

-- Counts attributes above rank 6 (in ICONS Assembled, each attribute 7+ counts as a power for Determination).
function CoreRules.superAttributeCount(char)
    local count = 0
    for _, key in ipairs(CoreRules.ABILITY_KEYS) do
        if (char[key] or CoreRules.MIN_ABILITY) > 6 then
            count = count + 1
        end
    end
    return count
end

-- Recalculates all derived statistics from base attributes and power count.
-- Enforces a lower bound of 1 and clamps current pools so they never exceed their maxima.
function CoreRules.recalc(char)
    local superAttrs = CoreRules.superAttributeCount(char)
    char.superAttrCount = superAttrs
    char.maxEnergy = math.max(1, (char.strength or 1) + (char.willpower or 1))
    char.maxDetermination = math.max(1, 6 - (char.npowers or 0) - superAttrs)

    if char.energy then
        char.energy = math.min(char.energy, char.maxEnergy)
    end
    if char.determination then
        char.determination = math.min(char.determination, char.maxDetermination)
    end
end

-- Creates a new character table with optional overrides in `opts`.
-- Any omitted ability, origin, or power count is generated using the 2d6 rules above.
function CoreRules.newCharacter(opts)
    opts = opts or {}
    local rng = opts.rng or math.random

    local char = {
        name         = opts.name or "Hero",
        prowess      = opts.prowess or CoreRules.abilities(rng),
        coordination = opts.coordination or CoreRules.abilities(rng),
        strength     = opts.strength or CoreRules.abilities(rng),
        intellect    = opts.intellect or CoreRules.abilities(rng),
        awareness    = opts.awareness or CoreRules.abilities(rng),
        willpower    = opts.willpower or CoreRules.abilities(rng),
        npowers      = opts.npowers or CoreRules.powers(rng),
        origin       = opts.origin or CoreRules.origins(rng),
    }

    CoreRules.recalc(char)
    char.energy = char.maxEnergy
    char.determination = char.maxDetermination
    return char
end

return CoreRules
