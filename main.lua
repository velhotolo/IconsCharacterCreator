local CoreRules = require("core_rules")
local UI        = require("ui-kit")

local ui
local char

-- Maps each core ability key in `char` to its corresponding widget IDs in ui-kit.lua.
-- Keeping this mapping data-driven avoids repeating identical event-binding code six times.
local ATTR_ROWS = {
    { key = "prowess",      label = "Prowess",      minus = "uibtnless01", input = "text_input",   plus = "uibtnmore01", roll = "uibtn2d601" },
    { key = "coordination", label = "Coordination", minus = "uibtnless02", input = "text_input_2", plus = "uibtnmore02", roll = "uibtn2d602" },
    { key = "strength",     label = "Strength",     minus = "uibtnless03", input = "text_input_3", plus = "uibtnmore03", roll = "uibtn2d603" },
    { key = "intellect",    label = "Intellect",    minus = "uibtnless04", input = "text_input_4", plus = "uibtnmore04", roll = "uibtn2d604" },
    { key = "awareness",    label = "Awareness",    minus = "uibtnless05", input = "text_input_5", plus = "uibtnmore05", roll = "uibtn2d605" },
    { key = "willpower",    label = "Willpower",    minus = "uibtnless06", input = "text_input_6", plus = "uibtnmore06", roll = "uibtn2d606" },
}

-- Updates the status bar text at the bottom of the main window.
local function setStatus(msg)
    local win = ui:get("uimainwindow")
    if win then
        win.subtitle = tostring(msg)
    end
end

-- Recalculates derived values from base stats and synchronizes every visible widget with `char`.
-- When `refillPools` is true, current Energy and Determination are reset to their new maxima.
local function syncUI(refillPools)
    CoreRules.recalc(char)
    if refillPools then
        char.energy = char.maxEnergy
        char.determination = char.maxDetermination
    end

    -- Synchronize the 6 ability numeric inputs.
    for _, row in ipairs(ATTR_ROWS) do
        ui:setValue(row.input, tostring(char[row.key]))
    end

    -- Synchronize identity, origin, and power count widgets in the left top panel.
    ui:setValue("uinameinput", char.name)
    ui:setText("uilabeloriginfill", tostring(char.origin))
    ui:setValue("text_input_7", tostring(char.npowers))

    -- Synchronize derived statistic readouts in the left bottom cards.
    ui:setText("uiinputenergy", string.format(
        "%d / %d\n\nStrength + Willpower",
        char.energy, char.maxEnergy
    ))
    ui:setText("uiinputdetermination", string.format(
        "%d / %d\n\nmax(1, 6 - Powers)",
        char.determination, char.maxDetermination
    ))
end

-- Registers click, change, and submit callbacks for all interactive widgets.
local function bindEvents()
    -- Bind decrement, increment, 2d6 roll, and manual entry for all 6 abilities.
    for _, row in ipairs(ATTR_ROWS) do
        ui:on(row.minus, function()
            char[row.key] = math.max(1, char[row.key] - 1)
            syncUI(true)
            setStatus(string.format("%s decreased to %d", row.label, char[row.key]))
        end)

        ui:on(row.plus, function()
            char[row.key] = math.min(10, char[row.key] + 1)
            syncUI(true)
            setStatus(string.format("%s increased to %d", row.label, char[row.key]))
        end)

        ui:on(row.roll, function()
            local val, total = CoreRules.abilities()
            char[row.key] = val
            syncUI(true)
            setStatus(string.format("%s rolled: 2d6 = %d -> Level %d", row.label, total, val))
        end)

        ui:onSubmit(row.input, function(text)
            local num = tonumber(text)
            if num then
                char[row.key] = math.max(1, math.min(10, math.floor(num)))
                setStatus(string.format("%s set to %d", row.label, char[row.key]))
            else
                setStatus(string.format("Invalid value for %s (enter a number from 1 to 10)", row.label))
            end
            syncUI(true)
        end)
    end

    -- Reroll all 6 abilities at once.
    ui:on("uibtnall", function()
        for _, row in ipairs(ATTR_ROWS) do
            char[row.key] = CoreRules.abilities()
        end
        syncUI(true)
        setStatus("All 6 attributes rerolled (6x 2d6).")
    end)

    -- Character name input updates `char.name` live as the user types.
    ui:onChange("uinameinput", function(text)
        char.name = text
    end)
    ui:onSubmit("uinameinput", function(text)
        if text == "" then
            char.name = "Hero"
            ui:setValue("uinameinput", char.name)
        else
            char.name = text
        end
        setStatus("Character name set to: " .. char.name)
    end)

    -- Roll character origin on the 2d6 origin table.
    ui:on("uibtnorigin", function()
        local orig, total = CoreRules.origins()
        char.origin = orig
        syncUI(false)
        setStatus(string.format("Origin rolled: 2d6 = %d -> %s", total, orig))
    end)

    -- Power count controls: decrement, increment, 2d6 roll, and manual numeric input.
    ui:on("uibtnless01_copy", function()
        char.npowers = math.max(0, char.npowers - 1)
        syncUI(true)
        setStatus(string.format("Powers: %d -> Max Determination: %d", char.npowers, char.maxDetermination))
    end)

    ui:on("uibtnmore01_copy", function()
        char.npowers = math.min(5, char.npowers + 1)
        syncUI(true)
        setStatus(string.format("Powers: %d -> Max Determination: %d", char.npowers, char.maxDetermination))
    end)

    ui:on("uibtn2d6powers", function()
        local count, total = CoreRules.powers()
        char.npowers = count
        syncUI(true)
        setStatus(string.format("Powers rolled: 2d6 = %d -> %d powers", total, count))
    end)

    ui:onSubmit("text_input_7", function(text)
        local num = tonumber(text)
        if num then
            char.npowers = math.max(0, math.min(5, math.floor(num)))
            setStatus(string.format("Powers set to %d", char.npowers))
        else
            setStatus("Invalid power count (enter a number from 0 to 5)")
        end
        syncUI(true)
    end)
end


-- LÖVE2D CALLBACKS


function love.load()
    math.randomseed(os.time())
    love.keyboard.setKeyRepeat(true)
    love.graphics.setFont(love.graphics.newFont(14))

    -- Instantiate the UI using its exact design coordinates (1000x648 inside 1048x680 window).
    ui = UI.new({ normalizeOrigin = false, responsive = false })

    char = CoreRules.newCharacter({ name = "Hero" })
    bindEvents()
    syncUI(true)
    setStatus("Hero ready. Use buttons or hotkeys: [O] Roll Origin | [P] Roll Powers | [R] New Hero")
end

function love.update(dt)
    ui:update(dt)
end

function love.draw()
    love.graphics.clear(0.05, 0.05, 0.06, 1)
    ui:draw()
end

function love.mousepressed(x, y, button)
    if ui:mousepressed(x, y, button) then return end
end

function love.mousereleased(x, y, button)
    if ui:mousereleased(x, y, button) then return end
end

function love.mousemoved(x, y)
    ui:mousemoved(x, y)
end

function love.wheelmoved(dx, dy)
    if ui:wheelmoved(dx, dy) then return end
end

function love.textinput(text)
    if ui:textinput(text) then return end
end

function love.keypressed(key)
    -- Give the UI priority so focused text inputs consume Backspace, Enter, and Escape first.
    if ui:keypressed(key) then return end

    -- Prevent global hotkeys from firing while typing into a focused input field.
    if ui.focusedId then return end

    if key == "o" then
        local orig, total = CoreRules.origins()
        char.origin = orig
        syncUI(false)
        setStatus(string.format("Origin rolled: 2d6 = %d -> %s", total, orig))
    elseif key == "p" then
        local count, total = CoreRules.powers()
        char.npowers = count
        syncUI(true)
        setStatus(string.format("Powers rolled: 2d6 = %d -> %d powers", total, count))
    elseif key == "r" then
        char = CoreRules.newCharacter({ name = char.name })
        syncUI(true)
        setStatus("Generated a complete new character.")
    end
end

