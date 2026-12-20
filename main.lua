local CoreRules = require("core_rules")
local UI        = require("ui-kit")
local PDFExport = require("pdf_export")

local ui
local char

-- Creation mode state: "2d6" or "pointbuy"
local creationMode = "2d6"
local pointBudget  = CoreRules.DEFAULT_POINT_BUDGET

-- Button palettes for active vs. muted states
local COL_BTN_NORMAL   = { 0.160, 0.160, 0.180, 1.000 }
local COL_BDR_NORMAL   = { 0.300, 0.300, 0.340, 1.000 }
local COL_TXT_NORMAL   = { 0.950, 0.950, 0.970, 1.000 }

local COL_BTN_DISABLED = { 0.105, 0.105, 0.115, 1.000 }
local COL_BDR_DISABLED = { 0.180, 0.180, 0.200, 1.000 }
local COL_TXT_DISABLED = { 0.440, 0.440, 0.480, 1.000 }

local COL_MODE_2D6_BG  = { 0.140, 0.180, 0.240, 1.000 }
local COL_MODE_2D6_BDR = { 0.300, 0.480, 0.640, 1.000 }
local COL_MODE_PB_BG   = { 0.170, 0.250, 0.300, 1.000 }
local COL_MODE_PB_BDR  = { 0.340, 0.720, 0.840, 1.000 }

-- Maps each core ability key in `char` to its corresponding widget IDs in ui-kit.lua.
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

local function styleButton(id, bg, border, txt)
    local el = ui:get(id)
    if not el then return end
    el.color = bg
    el.borderColor = border
    if txt then el.textColor = txt end
end

-- Recalculates derived values from base stats and synchronizes every visible widget with `char`.
local function syncUI(refillPools)
    CoreRules.recalc(char)
    if refillPools then
        char.energy = char.maxEnergy
        char.determination = char.maxDetermination
    end

    local isPB = (creationMode == "pointbuy")
    local spent = CoreRules.spentAbilityPoints(char)
    local remaining = CoreRules.remainingPoints(char, pointBudget)

    -- Synchronize the 6 ability numeric inputs & 2d6 button visual state.
    for _, row in ipairs(ATTR_ROWS) do
        ui:setValue(row.input, tostring(char[row.key]))
        if isPB then
            styleButton(row.roll, COL_BTN_DISABLED, COL_BDR_DISABLED, COL_TXT_DISABLED)
        else
            styleButton(row.roll, COL_BTN_NORMAL, COL_BDR_NORMAL, COL_TXT_NORMAL)
        end
    end

    -- Synchronize big 2d6 button, mode toggle button, and Point-Buy pool bar.
    local btnAll = ui:get("uibtnall")
    if btnAll then
        if isPB then
            styleButton("uibtnall", COL_BTN_DISABLED, COL_BDR_DISABLED, COL_TXT_DISABLED)
            btnAll.text = "Roll All Attributes (Disabled in Point-Buy)"
        else
            styleButton("uibtnall", COL_BTN_NORMAL, COL_BDR_NORMAL, COL_TXT_NORMAL)
            btnAll.text = "Roll All Attributes (6x 2d6)"
        end
    end

    local btnMode = ui:get("uibtnmode")
    if btnMode then
        if isPB then
            styleButton("uibtnmode", COL_MODE_PB_BG, COL_MODE_PB_BDR, COL_TXT_NORMAL)
            btnMode.text = "Mode: Point-Buy  |  Switch to 2d6 Random"
        else
            styleButton("uibtnmode", COL_MODE_2D6_BG, COL_MODE_2D6_BDR, COL_TXT_NORMAL)
            btnMode.text = "Mode: 2d6 Random  |  Switch to Point-Buy"
        end
    end

    -- Show/hide and update the Point-Buy pool bar.
    ui:setVisible("uipointspool", isPB)
    ui:setVisible("uibtnptsless", isPB)
    ui:setVisible("uibtnptsmore", isPB)
    ui:setVisible("uibtnptsreset", isPB)

    if isPB then
        local poolEl = ui:get("uipointspool")
        if poolEl then
            poolEl.text = string.format("Points Left: %d / %d   (Spent: %d)", remaining, pointBudget, spent)
            if remaining == 0 then
                poolEl.borderColor = { 0.780, 0.560, 0.220, 1.000 }
                poolEl.textColor   = { 0.980, 0.860, 0.560, 1.000 }
            else
                poolEl.borderColor = { 0.240, 0.520, 0.620, 1.000 }
                poolEl.textColor   = { 0.880, 0.970, 1.000, 1.000 }
            end
        end
    end

    -- Synchronize identity, origin, and power count widgets in the left top panel.
    ui:setValue("uinameinput", char.name)
    ui:setText("uilabeloriginfill", tostring(char.origin))
    ui:setText("uibtnorigin", isPB and "Next Origin" or "Roll 2d6")
    ui:setValue("text_input_7", tostring(char.npowers))

    -- Synchronize derived statistic readouts in the left bottom cards.
    ui:setText("uiinputenergy", string.format(
        "%d / %d\n\nStrength + Willpower",
        char.energy, char.maxEnergy
    ))
    local detFormula
    if (char.superAttrCount or 0) > 0 then
        detFormula = string.format("6 - Powers - %d Attr 7+\n(min. 1)", char.superAttrCount)
    else
        detFormula = "6 - Powers (min. 1)"
    end
    ui:setText("uiinputdetermination", string.format(
        "%d / %d\n\n%s",
        char.determination, char.maxDetermination, detFormula
    ))
end

local function toggleCreationMode()
    if creationMode == "2d6" then
        creationMode = "pointbuy"
        local trimmed = CoreRules.fitToBudget(char, pointBudget)
        syncUI(true)
        local rem = CoreRules.remainingPoints(char, pointBudget)
        if trimmed then
            setStatus(string.format("Point-Buy Mode (%d pts): attributes trimmed to fit budget. %d pts left.", pointBudget, rem))
        else
            setStatus(string.format("Point-Buy Mode (%d pts): %d pts remaining (use +/- to spend, or Reset).", pointBudget, rem))
        end
    else
        creationMode = "2d6"
        syncUI(true)
        setStatus("Switched back to 2d6 Random Mode.")
    end
end

local function exportPDFSheet()
    CoreRules.recalc(char)
    local ok, filename, fullPath = PDFExport.save(char)
    if ok then
        setStatus("PDF saved: " .. fullPath)
        -- Attempt to open the generated PDF in the system's default viewer
        pcall(function()
            love.system.openURL("file://" .. fullPath)
        end)
    else
        setStatus("PDF export failed: " .. tostring(fullPath))
    end
end

-- Registers click, change, and submit callbacks for all interactive widgets.
local function bindEvents()
    -- Bind decrement, increment, 2d6 roll, and manual entry for all 6 abilities.
    for _, row in ipairs(ATTR_ROWS) do
        ui:on(row.minus, function()
            if creationMode == "pointbuy" then
                local val, changed = CoreRules.setAbilityPointBuy(char, row.key, char[row.key] - 1, pointBudget)
                syncUI(true)
                if changed then
                    local rem = CoreRules.remainingPoints(char, pointBudget)
                    setStatus(string.format("%s -> %d (+1 pt refunded | %d/%d left)", row.label, val, rem, pointBudget))
                else
                    setStatus(string.format("%s is already at minimum (%d).", row.label, CoreRules.MIN_ABILITY))
                end
            else
                char[row.key] = math.max(1, char[row.key] - 1)
                syncUI(true)
                setStatus(string.format("%s decreased to %d", row.label, char[row.key]))
            end
        end)

        ui:on(row.plus, function()
            if creationMode == "pointbuy" then
                local val, changed, clamped = CoreRules.setAbilityPointBuy(char, row.key, char[row.key] + 1, pointBudget)
                syncUI(true)
                if changed then
                    local rem = CoreRules.remainingPoints(char, pointBudget)
                    setStatus(string.format("%s -> %d (-1 pt spent | %d/%d left)", row.label, val, rem, pointBudget))
                elseif clamped then
                    setStatus(string.format("No points left! Lower another ability or increase budget (%d pts).", pointBudget))
                else
                    setStatus(string.format("%s is already at maximum (%d).", row.label, CoreRules.MAX_ABILITY))
                end
            else
                char[row.key] = math.min(10, char[row.key] + 1)
                syncUI(true)
                setStatus(string.format("%s increased to %d", row.label, char[row.key]))
            end
        end)

        ui:on(row.roll, function()
            if creationMode == "pointbuy" then
                setStatus("2d6 rolls are disabled in Point-Buy Mode. Switch to 2d6 Mode to roll.")
                return
            end
            local val, total = CoreRules.abilities()
            char[row.key] = val
            syncUI(true)
            setStatus(string.format("%s rolled: 2d6 = %d -> Level %d", row.label, total, val))
        end)

        ui:onSubmit(row.input, function(text)
            local num = tonumber(text)
            if not num then
                setStatus(string.format("Invalid value for %s (enter a number from 1 to 10)", row.label))
                syncUI(true)
                return
            end
            if creationMode == "pointbuy" then
                local val, _, clamped = CoreRules.setAbilityPointBuy(char, row.key, num, pointBudget)
                local rem = CoreRules.remainingPoints(char, pointBudget)
                if clamped then
                    setStatus(string.format("%s capped at %d (budget limit | %d/%d left)", row.label, val, rem, pointBudget))
                else
                    setStatus(string.format("%s set to %d (%d/%d pts left)", row.label, val, rem, pointBudget))
                end
            else
                char[row.key] = math.max(1, math.min(10, math.floor(num)))
                setStatus(string.format("%s set to %d", row.label, char[row.key]))
            end
            syncUI(true)
        end)
    end

    -- Reroll all 6 abilities at once (2d6 mode only).
    ui:on("uibtnall", function()
        if creationMode == "pointbuy" then
            setStatus("Point-Buy Mode is active. Use +/- to spend points, Reset (1), or switch back to 2d6.")
            return
        end
        for _, row in ipairs(ATTR_ROWS) do
            char[row.key] = CoreRules.abilities()
        end
        syncUI(true)
        setStatus("All 6 attributes rerolled (6x 2d6).")
    end)

    -- Point-Buy budget adjustments and Reset (1) button.
    ui:on("uibtnptsless", function()
        local spent = CoreRules.spentAbilityPoints(char)
        local minAllowed = math.max(#CoreRules.ABILITY_KEYS * CoreRules.MIN_ABILITY, spent)
        if pointBudget > minAllowed then
            pointBudget = pointBudget - 1
            syncUI(false)
            setStatus(string.format("Point-Buy budget decreased to %d (%d left).", pointBudget, CoreRules.remainingPoints(char, pointBudget)))
        else
            setStatus(string.format("Cannot lower budget below currently spent points (%d).", spent))
        end
    end)

    ui:on("uibtnptsmore", function()
        pointBudget = math.min(120, pointBudget + 1)
        syncUI(false)
        setStatus(string.format("Point-Buy budget increased to %d (%d left).", pointBudget, CoreRules.remainingPoints(char, pointBudget)))
    end)

    ui:on("uibtnptsreset", function()
        CoreRules.resetPointBuy(char)
        syncUI(true)
        local rem = CoreRules.remainingPoints(char, pointBudget)
        setStatus(string.format("All 6 abilities reset to 1 (%d / %d points available).", rem, pointBudget))
    end)

    -- Toggle between 2d6 Random and Point-Buy Mode.
    ui:on("uibtnmode", function()
        toggleCreationMode()
    end)

    -- Export print-friendly ICONS Assembled PDF Character Sheet.
    ui:on("uibtnpdf", function()
        exportPDFSheet()
    end)

    -- Character name input updates `char.name` live as the user types.
    ui:onChange("uinameinput", function(text)
        char.name = text
    end)
    ui:onSubmit("uinameinput", function(text)
        char.name = text
        setStatus(text == "" and "Character name cleared (will print as blank line in PDF)." or ("Character name set to: " .. char.name))
    end)

    -- Roll or cycle character origin.
    ui:on("uibtnorigin", function()
        if creationMode == "pointbuy" then
            char.origin = CoreRules.nextOrigin(char.origin)
            syncUI(false)
            setStatus("Origin selected: " .. char.origin)
        else
            local orig, total = CoreRules.origins()
            char.origin = orig
            syncUI(false)
            setStatus(string.format("Origin rolled: 2d6 = %d -> %s", total, orig))
        end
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

-- =========================================================================
-- LÖVE2D CALLBACKS
-- =========================================================================
function love.load()
    math.randomseed(os.time())
    love.keyboard.setKeyRepeat(true)
    love.graphics.setFont(love.graphics.newFont(14))

    -- Instantiate the UI using its exact design coordinates (1000x648 inside 1048x680 window).
    ui = UI.new({ normalizeOrigin = false, responsive = false })

    char = CoreRules.newCharacter({ name = "Hero" })
    bindEvents()
    syncUI(true)
    setStatus("Ready. [M] Mode | [E] Export PDF | [O] Origin | [P] Powers | [R] New Hero")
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

    if key == "m" then
        toggleCreationMode()
    elseif key == "e" then
        exportPDFSheet()
    elseif key == "o" then
        if creationMode == "pointbuy" then
            char.origin = CoreRules.nextOrigin(char.origin)
            syncUI(false)
            setStatus("Origin selected: " .. char.origin)
        else
            local orig, total = CoreRules.origins()
            char.origin = orig
            syncUI(false)
            setStatus(string.format("Origin rolled: 2d6 = %d -> %s", total, orig))
        end
    elseif key == "p" then
        local count, total = CoreRules.powers()
        char.npowers = count
        syncUI(true)
        setStatus(string.format("Powers rolled: 2d6 = %d -> %d powers", total, count))
    elseif key == "r" then
        if creationMode == "pointbuy" then
            CoreRules.resetPointBuy(char)
            syncUI(true)
            setStatus(string.format("Point-Buy attributes reset to 1 (%d / %d pts left).", CoreRules.remainingPoints(char, pointBudget), pointBudget))
        else
            char = CoreRules.newCharacter({ name = char.name })
            syncUI(true)
            setStatus("Generated a complete new character.")
        end
    end
end
