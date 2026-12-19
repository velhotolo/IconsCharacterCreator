-- Pure character rules module (no graphics or framework dependencies).
-- Handles 2d6 table rolls for origins, abilities, and power counts, plus derived stat recalculation.

local CoreRules = {}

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

-- Recalculates all derived statistics from base attributes and power count.
-- Enforces a lower bound of 1 and clamps current pools so they never exceed their maxima.
function CoreRules.recalc(char)
    char.maxEnergy = math.max(1, (char.strength or 1) + (char.willpower or 1))
    char.maxDetermination = math.max(1, 6 - (char.npowers or 0))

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
