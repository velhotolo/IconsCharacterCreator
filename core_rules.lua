local CoreRules = {}

function CoreRules.newCharacter(opts)
    opts = opts or {}
    local prowess = opts.prowess or 1
    local coordination = opts.coordination or 1
    local strength = opts.strength or 1
    local intellect = opts.intellect or 1
    local awareness = opts.awareness or 1
    local willpower = opts.willpower or 1

    local char = {
        name          = opts.name or "Hero",
        prowess       = prowess,
        coordination  = coordination,
        strength      = strength,
        intellect     = intellect,
        awareness     = awareness,
        willpower     = willpower,
        energy        = opts.energy or 2,
        determination = opts.determination or 2,
        npowers       = opts.npowers or CoreRules.powers(rng),
        origin        = opts.origin or CoreRules.origins(opts.rng),
        abilitylvl    = opts.abilitylvl or CoreRules.abilities(opts.rng)
    }

    CoreRules.recalc(char)
    char.energy = char.maxEnergy
    char.determination = char.maxDetermination
    return char
end

function CoreRules.recalc(char)
    char.maxEnergy = math.max(1, (char.strength) + (char.willpower))
    char.maxDetermination = math.max(1, (6 - char.npowers))
end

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

function CoreRules.abilites(rng)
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

    return ability
end

function CoreRules.powers(rng)
    rng = rng or math.random
    local d1 = rng(1, 6)
    local d2 = rng(1, 6)
    local total = d1 + d2
    local powers

    if total == 2 and total <= 4 then
        powers = 2
    elseif total == 5 and total <= 7 then
        powers = 3
    elseif total == 8 and total <= 10 then
        powers = 4
    elseif total == 11 or total == 12 then
        powers = 5
        return powers, total
    end
end
