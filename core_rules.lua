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
        npowers       = opts.npowers,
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


