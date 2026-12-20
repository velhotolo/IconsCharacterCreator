-- Layout made in LayoutForge (created by me)

local utf8 = require("utf8")

local Module = {}
Module.style = "minimal_dark"
Module.doubleBorder = false
Module.cornerCut = false
Module.designFrame = { x = 24, y = 16, w = 1000, h = 648 }

-- Static widget definitions cloned into each new UI instance.
local TEMPLATE_ELEMENTS = {
    [1] = {
        id = "uimainwindow",
        kind = "main_window",
        text = "ICONS Character Creator",
        anchor = "center",
        x = 24,
        y = 16,
        w = 1000,
        h = 648,
        r = 2,
        color = { 0.080, 0.080, 0.090, 1.000 },
        borderColor = { 0.180, 0.180, 0.200, 1.000 },
        textColor = { 0.900, 0.900, 0.920, 1.000 },
        alignment = "left",
        visible = true,
        subtitle = "Ready",
        showStatusBar = true,
        titleBarColor = { 0.060, 0.060, 0.070, 1.000 },
        statusBarColor = { 0.060, 0.060, 0.070, 1.000 },
    },

    -- Right column: individual 2d6 roll buttons for the 6 abilities
    [2] = {
        id = "uibtn2d601",
        kind = "button",
        text = "2d6",
        anchor = "top-left",
        x = 920,
        y = 128,
        w = 80,
        h = 32,
        r = 2,
        color = { 0.160, 0.160, 0.180, 1.000 },
        borderColor = { 0.300, 0.300, 0.340, 1.000 },
        textColor = { 0.950, 0.950, 0.970, 1.000 },
        alignment = "center",
        visible = true,
    },
    [3] = {
        id = "uibtn2d602",
        kind = "button",
        text = "2d6",
        anchor = "top-left",
        x = 920,
        y = 176,
        w = 80,
        h = 32,
        r = 2,
        color = { 0.160, 0.160, 0.180, 1.000 },
        borderColor = { 0.300, 0.300, 0.340, 1.000 },
        textColor = { 0.950, 0.950, 0.970, 1.000 },
        alignment = "center",
        visible = true,
    },
    [4] = {
        id = "uibtn2d603",
        kind = "button",
        text = "2d6",
        anchor = "top-left",
        x = 920,
        y = 224,
        w = 80,
        h = 32,
        r = 2,
        color = { 0.160, 0.160, 0.180, 1.000 },
        borderColor = { 0.300, 0.300, 0.340, 1.000 },
        textColor = { 0.950, 0.950, 0.970, 1.000 },
        alignment = "center",
        visible = true,
    },
    [5] = {
        id = "uibtn2d604",
        kind = "button",
        text = "2d6",
        anchor = "top-left",
        x = 920,
        y = 272,
        w = 80,
        h = 32,
        r = 2,
        color = { 0.160, 0.160, 0.180, 1.000 },
        borderColor = { 0.300, 0.300, 0.340, 1.000 },
        textColor = { 0.950, 0.950, 0.970, 1.000 },
        alignment = "center",
        visible = true,
    },
    [6] = {
        id = "uibtn2d605",
        kind = "button",
        text = "2d6",
        anchor = "top-left",
        x = 920,
        y = 320,
        w = 80,
        h = 32,
        r = 2,
        color = { 0.160, 0.160, 0.180, 1.000 },
        borderColor = { 0.300, 0.300, 0.340, 1.000 },
        textColor = { 0.950, 0.950, 0.970, 1.000 },
        alignment = "center",
        visible = true,
    },
    [7] = {
        id = "uibtn2d606",
        kind = "button",
        text = "2d6",
        anchor = "top-left",
        x = 920,
        y = 368,
        w = 80,
        h = 32,
        r = 2,
        color = { 0.160, 0.160, 0.180, 1.000 },
        borderColor = { 0.300, 0.300, 0.340, 1.000 },
        textColor = { 0.950, 0.950, 0.970, 1.000 },
        alignment = "center",
        visible = true,
    },

    -- Right column: bulk ability reroll button
    [8] = {
        id = "uibtnall",
        kind = "button",
        text = "Roll All Attributes (6x 2d6)",
        anchor = "top-left",
        x = 512,
        y = 440,
        w = 488,
        h = 48,
        r = 2,
        color = { 0.160, 0.160, 0.180, 1.000 },
        borderColor = { 0.300, 0.300, 0.340, 1.000 },
        textColor = { 0.950, 0.950, 0.970, 1.000 },
        alignment = "center",
        visible = true,
    },

    -- Right column: increment (+) buttons for the 6 abilities
    [9] = {
        id = "uibtnmore01",
        kind = "button",
        text = "+",
        anchor = "top-left",
        x = 872,
        y = 128,
        w = 40,
        h = 32,
        r = 2,
        color = { 0.160, 0.160, 0.180, 1.000 },
        borderColor = { 0.300, 0.300, 0.340, 1.000 },
        textColor = { 0.950, 0.950, 0.970, 1.000 },
        alignment = "center",
        visible = true,
    },
    [10] = {
        id = "uibtnmore02",
        kind = "button",
        text = "+",
        anchor = "top-left",
        x = 872,
        y = 176,
        w = 40,
        h = 32,
        r = 2,
        color = { 0.160, 0.160, 0.180, 1.000 },
        borderColor = { 0.300, 0.300, 0.340, 1.000 },
        textColor = { 0.950, 0.950, 0.970, 1.000 },
        alignment = "center",
        visible = true,
    },
    [11] = {
        id = "uibtnmore03",
        kind = "button",
        text = "+",
        anchor = "top-left",
        x = 872,
        y = 224,
        w = 40,
        h = 32,
        r = 2,
        color = { 0.160, 0.160, 0.180, 1.000 },
        borderColor = { 0.300, 0.300, 0.340, 1.000 },
        textColor = { 0.950, 0.950, 0.970, 1.000 },
        alignment = "center",
        visible = true,
    },
    [12] = {
        id = "uibtnmore04",
        kind = "button",
        text = "+",
        anchor = "top-left",
        x = 872,
        y = 272,
        w = 40,
        h = 32,
        r = 2,
        color = { 0.160, 0.160, 0.180, 1.000 },
        borderColor = { 0.300, 0.300, 0.340, 1.000 },
        textColor = { 0.950, 0.950, 0.970, 1.000 },
        alignment = "center",
        visible = true,
    },
    [13] = {
        id = "uibtnmore05",
        kind = "button",
        text = "+",
        anchor = "top-left",
        x = 872,
        y = 320,
        w = 40,
        h = 32,
        r = 2,
        color = { 0.160, 0.160, 0.180, 1.000 },
        borderColor = { 0.300, 0.300, 0.340, 1.000 },
        textColor = { 0.950, 0.950, 0.970, 1.000 },
        alignment = "center",
        visible = true,
    },
    [14] = {
        id = "uibtnmore06",
        kind = "button",
        text = "+",
        anchor = "top-left",
        x = 872,
        y = 368,
        w = 40,
        h = 32,
        r = 2,
        color = { 0.160, 0.160, 0.180, 1.000 },
        borderColor = { 0.300, 0.300, 0.340, 1.000 },
        textColor = { 0.950, 0.950, 0.970, 1.000 },
        alignment = "center",
        visible = true,
    },

    -- Right column: decrement (-) buttons for the 6 abilities
    [15] = {
        id = "uibtnless01",
        kind = "button",
        text = "-",
        anchor = "top-left",
        x = 792,
        y = 128,
        w = 40,
        h = 32,
        r = 2,
        color = { 0.160, 0.160, 0.180, 1.000 },
        borderColor = { 0.300, 0.300, 0.340, 1.000 },
        textColor = { 0.950, 0.950, 0.970, 1.000 },
        alignment = "center",
        visible = true,
    },
    [16] = {
        id = "uibtnless02",
        kind = "button",
        text = "-",
        anchor = "top-left",
        x = 792,
        y = 176,
        w = 40,
        h = 32,
        r = 2,
        color = { 0.160, 0.160, 0.180, 1.000 },
        borderColor = { 0.300, 0.300, 0.340, 1.000 },
        textColor = { 0.950, 0.950, 0.970, 1.000 },
        alignment = "center",
        visible = true,
    },
    [17] = {
        id = "uibtnless03",
        kind = "button",
        text = "-",
        anchor = "top-left",
        x = 792,
        y = 224,
        w = 40,
        h = 32,
        r = 2,
        color = { 0.160, 0.160, 0.180, 1.000 },
        borderColor = { 0.300, 0.300, 0.340, 1.000 },
        textColor = { 0.950, 0.950, 0.970, 1.000 },
        alignment = "center",
        visible = true,
    },
    [18] = {
        id = "uibtnless04",
        kind = "button",
        text = "-",
        anchor = "top-left",
        x = 792,
        y = 272,
        w = 40,
        h = 32,
        r = 2,
        color = { 0.160, 0.160, 0.180, 1.000 },
        borderColor = { 0.300, 0.300, 0.340, 1.000 },
        textColor = { 0.950, 0.950, 0.970, 1.000 },
        alignment = "center",
        visible = true,
    },
    [19] = {
        id = "uibtnless05",
        kind = "button",
        text = "-",
        anchor = "top-left",
        x = 792,
        y = 320,
        w = 40,
        h = 32,
        r = 2,
        color = { 0.160, 0.160, 0.180, 1.000 },
        borderColor = { 0.300, 0.300, 0.340, 1.000 },
        textColor = { 0.950, 0.950, 0.970, 1.000 },
        alignment = "center",
        visible = true,
    },
    [20] = {
        id = "uibtnless06",
        kind = "button",
        text = "-",
        anchor = "top-left",
        x = 792,
        y = 368,
        w = 40,
        h = 32,
        r = 2,
        color = { 0.160, 0.160, 0.180, 1.000 },
        borderColor = { 0.300, 0.300, 0.340, 1.000 },
        textColor = { 0.950, 0.950, 0.970, 1.000 },
        alignment = "center",
        visible = true,
    },

    -- Right column: editable numeric inputs for the 6 abilities
    [21] = {
        id = "text_input",
        kind = "input",
        text = "",
        anchor = "top-left",
        x = 832,
        y = 128,
        w = 40,
        h = 32,
        r = 2,
        color = { 0.070, 0.070, 0.080, 1.000 },
        borderColor = { 0.260, 0.260, 0.300, 1.000 },
        textColor = { 0.920, 0.920, 0.940, 1.000 },
        alignment = "center",
        visible = true,
        placeholder = "",
        value = "",
    },
    [22] = {
        id = "text_input_2",
        kind = "input",
        text = "",
        anchor = "top-left",
        x = 832,
        y = 176,
        w = 40,
        h = 32,
        r = 2,
        color = { 0.070, 0.070, 0.080, 1.000 },
        borderColor = { 0.260, 0.260, 0.300, 1.000 },
        textColor = { 0.920, 0.920, 0.940, 1.000 },
        alignment = "center",
        visible = true,
        placeholder = "",
        value = "",
    },
    [23] = {
        id = "text_input_3",
        kind = "input",
        text = "",
        anchor = "top-left",
        x = 832,
        y = 224,
        w = 40,
        h = 32,
        r = 2,
        color = { 0.070, 0.070, 0.080, 1.000 },
        borderColor = { 0.260, 0.260, 0.300, 1.000 },
        textColor = { 0.920, 0.920, 0.940, 1.000 },
        alignment = "center",
        visible = true,
        placeholder = "",
        value = "",
    },
    [24] = {
        id = "text_input_4",
        kind = "input",
        text = "",
        anchor = "top-left",
        x = 832,
        y = 272,
        w = 40,
        h = 32,
        r = 2,
        color = { 0.070, 0.070, 0.080, 1.000 },
        borderColor = { 0.260, 0.260, 0.300, 1.000 },
        textColor = { 0.920, 0.920, 0.940, 1.000 },
        alignment = "center",
        visible = true,
        placeholder = "",
        value = "",
    },
    [25] = {
        id = "text_input_5",
        kind = "input",
        text = "",
        anchor = "top-left",
        x = 832,
        y = 320,
        w = 40,
        h = 32,
        r = 2,
        color = { 0.070, 0.070, 0.080, 1.000 },
        borderColor = { 0.260, 0.260, 0.300, 1.000 },
        textColor = { 0.920, 0.920, 0.940, 1.000 },
        alignment = "center",
        visible = true,
        placeholder = "",
        value = "",
    },
    [26] = {
        id = "text_input_6",
        kind = "input",
        text = "",
        anchor = "top-left",
        x = 832,
        y = 368,
        w = 40,
        h = 32,
        r = 2,
        color = { 0.070, 0.070, 0.080, 1.000 },
        borderColor = { 0.260, 0.260, 0.300, 1.000 },
        textColor = { 0.920, 0.920, 0.940, 1.000 },
        alignment = "center",
        visible = true,
        placeholder = "",
        value = "",
    },

    -- Right column: ability name labels (aligned to each row's vertical coordinate)
    [27] = {
        id = "uiprowess",
        kind = "label",
        text = "Prowess",
        anchor = "top-left",
        x = 512,
        y = 128,
        w = 248,
        h = 32,
        r = 0,
        color = { 0, 0, 0, 0 },
        borderColor = { 0, 0, 0, 0 },
        textColor = { 0.820, 0.820, 0.850, 1.000 },
        alignment = "left",
        visible = true,
    },
    [28] = {
        id = "uicoordination",
        kind = "label",
        text = "Coordination",
        anchor = "top-left",
        x = 512,
        y = 176,
        w = 248,
        h = 32,
        r = 0,
        color = { 0, 0, 0, 0 },
        borderColor = { 0, 0, 0, 0 },
        textColor = { 0.820, 0.820, 0.850, 1.000 },
        alignment = "left",
        visible = true,
    },
    [29] = {
        id = "uistrength",
        kind = "label",
        text = "Strength",
        anchor = "top-left",
        x = 512,
        y = 224,
        w = 248,
        h = 32,
        r = 0,
        color = { 0, 0, 0, 0 },
        borderColor = { 0, 0, 0, 0 },
        textColor = { 0.820, 0.820, 0.850, 1.000 },
        alignment = "left",
        visible = true,
    },
    [30] = {
        id = "uiintellect",
        kind = "label",
        text = "Intellect",
        anchor = "top-left",
        x = 512,
        y = 272,
        w = 248,
        h = 32,
        r = 0,
        color = { 0, 0, 0, 0 },
        borderColor = { 0, 0, 0, 0 },
        textColor = { 0.820, 0.820, 0.850, 1.000 },
        alignment = "left",
        visible = true,
    },
    [31] = {
        id = "uiawareness",
        kind = "label",
        text = "Awareness",
        anchor = "top-left",
        x = 512,
        y = 320,
        w = 248,
        h = 32,
        r = 0,
        color = { 0, 0, 0, 0 },
        borderColor = { 0, 0, 0, 0 },
        textColor = { 0.820, 0.820, 0.850, 1.000 },
        alignment = "left",
        visible = true,
    },
    [32] = {
        id = "uiwillpower",
        kind = "label",
        text = "Willpower",
        anchor = "top-left",
        x = 512,
        y = 368,
        w = 248,
        h = 32,
        r = 0,
        color = { 0, 0, 0, 0 },
        borderColor = { 0, 0, 0, 0 },
        textColor = { 0.820, 0.820, 0.850, 1.000 },
        alignment = "left",
        visible = true,
    },

    -- Left column: container panels
    [33] = {
        id = "uitoppanel",
        kind = "panel",
        text = "ORIGIN AND IDENTITY",
        anchor = "stretch-y",
        x = 40,
        y = 112,
        w = 440,
        h = 272,
        r = 2,
        color = { 0.100, 0.100, 0.110, 1.000 },
        borderColor = { 0.180, 0.180, 0.200, 1.000 },
        textColor = { 0.650, 0.650, 0.700, 1.000 },
        alignment = "left",
        visible = true,
    },
    [34] = {
        id = "uibottompanel",
        kind = "panel",
        text = "ENERGY AND DETERMINATION",
        anchor = "stretch-y",
        x = 40,
        y = 392,
        w = 440,
        h = 232,
        r = 2,
        color = { 0.100, 0.100, 0.110, 1.000 },
        borderColor = { 0.180, 0.180, 0.200, 1.000 },
        textColor = { 0.650, 0.650, 0.700, 1.000 },
        alignment = "left",
        visible = true,
    },

    -- Left top panel: character name, origin display/roll, and power count stepper
    [35] = {
        id = "uinameinput",
        kind = "input",
        text = "",
        anchor = "top-left",
        x = 56,
        y = 168,
        w = 392,
        h = 40,
        r = 2,
        color = { 0.070, 0.070, 0.080, 1.000 },
        borderColor = { 0.260, 0.260, 0.300, 1.000 },
        textColor = { 0.920, 0.920, 0.940, 1.000 },
        alignment = "left",
        visible = true,
        placeholder = "Character Name",
        value = "",
    },
    [36] = {
        id = "uibtnorigin",
        kind = "button",
        text = "Roll 2d6",
        anchor = "top-left",
        x = 336,
        y = 256,
        w = 112,
        h = 40,
        r = 2,
        color = { 0.160, 0.160, 0.180, 1.000 },
        borderColor = { 0.300, 0.300, 0.340, 1.000 },
        textColor = { 0.950, 0.950, 0.970, 1.000 },
        alignment = "center",
        visible = true,
    },
    [37] = {
        id = "uilabelorigin",
        kind = "label",
        text = "ORIGIN",
        anchor = "top-left",
        x = 56,
        y = 220,
        w = 272,
        h = 32,
        r = 0,
        color = { 0, 0, 0, 0 },
        borderColor = { 0, 0, 0, 0 },
        textColor = { 0.820, 0.820, 0.850, 1.000 },
        alignment = "left",
        visible = true,
    },
    [38] = {
        id = "uilabelname",
        kind = "label",
        text = "NAME",
        anchor = "top-left",
        x = 56,
        y = 136,
        w = 272,
        h = 28,
        r = 0,
        color = { 0, 0, 0, 0 },
        borderColor = { 0, 0, 0, 0 },
        textColor = { 0.820, 0.820, 0.850, 1.000 },
        alignment = "left",
        visible = true,
    },
    [39] = {
        id = "uilabeloriginfill",
        kind = "label",
        text = "",
        anchor = "top-left",
        x = 56,
        y = 256,
        w = 272,
        h = 40,
        r = 2,
        color = { 0.070, 0.070, 0.080, 1.000 },
        borderColor = { 0.750, 0.300, 0.300, 1.000 },
        textColor = { 0.958, 0.667, 0.300, 1.000 },
        alignment = "left",
        visible = true,
    },
    [40] = {
        id = "uilabelpowers",
        kind = "label",
        text = "NUMBER OF POWERS",
        anchor = "top-left",
        x = 56,
        y = 332,
        w = 184,
        h = 40,
        r = 0,
        color = { 0, 0, 0, 0 },
        borderColor = { 0, 0, 0, 0 },
        textColor = { 0.820, 0.820, 0.850, 1.000 },
        alignment = "left",
        visible = true,
    },
    [41] = {
        id = "uibtn2d6powers",
        kind = "button",
        text = "2d6",
        anchor = "top-left",
        x = 368,
        y = 336,
        w = 80,
        h = 32,
        r = 2,
        color = { 0.160, 0.160, 0.180, 1.000 },
        borderColor = { 0.300, 0.300, 0.340, 1.000 },
        textColor = { 0.950, 0.950, 0.970, 1.000 },
        alignment = "center",
        visible = true,
    },
    [42] = {
        id = "uibtnmore01_copy",
        kind = "button",
        text = "+",
        anchor = "top-left",
        x = 328,
        y = 336,
        w = 40,
        h = 32,
        r = 2,
        color = { 0.160, 0.160, 0.180, 1.000 },
        borderColor = { 0.300, 0.300, 0.340, 1.000 },
        textColor = { 0.950, 0.950, 0.970, 1.000 },
        alignment = "center",
        visible = true,
    },
    [43] = {
        id = "text_input_7",
        kind = "input",
        text = "",
        anchor = "top-left",
        x = 288,
        y = 336,
        w = 40,
        h = 32,
        r = 2,
        color = { 0.070, 0.070, 0.080, 1.000 },
        borderColor = { 0.260, 0.260, 0.300, 1.000 },
        textColor = { 0.920, 0.920, 0.940, 1.000 },
        alignment = "center",
        visible = true,
        placeholder = "",
        value = "",
    },
    [44] = {
        id = "uibtnless01_copy",
        kind = "button",
        text = "-",
        anchor = "top-left",
        x = 248,
        y = 336,
        w = 40,
        h = 32,
        r = 2,
        color = { 0.160, 0.160, 0.180, 1.000 },
        borderColor = { 0.300, 0.300, 0.340, 1.000 },
        textColor = { 0.950, 0.950, 0.970, 1.000 },
        alignment = "center",
        visible = true,
    },

    -- Left bottom panel: derived statistic cards (Energy and Determination)
    [45] = {
        id = "uipanelenergy",
        kind = "panel",
        text = "",
        anchor = "stretch-y",
        x = 48,
        y = 440,
        w = 208,
        h = 176,
        r = 2,
        color = { 0.080, 0.080, 0.095, 1.000 },
        borderColor = { 0.180, 0.180, 0.200, 1.000 },
        textColor = { 0.650, 0.650, 0.700, 1.000 },
        alignment = "left",
        visible = true,
    },
    [46] = {
        id = "uipaneldetermination",
        kind = "panel",
        text = "",
        anchor = "stretch-y",
        x = 264,
        y = 440,
        w = 208,
        h = 176,
        r = 2,
        color = { 0.080, 0.080, 0.095, 1.000 },
        borderColor = { 0.180, 0.180, 0.200, 1.000 },
        textColor = { 0.650, 0.650, 0.700, 1.000 },
        alignment = "left",
        visible = true,
    },
    [47] = {
        id = "uilabelenergy",
        kind = "label",
        text = "ENERGY",
        anchor = "top-left",
        x = 56,
        y = 450,
        w = 192,
        h = 28,
        r = 0,
        color = { 0, 0, 0, 0 },
        borderColor = { 0, 0, 0, 0 },
        textColor = { 0.650, 0.680, 0.740, 1.000 },
        alignment = "center",
        visible = true,
    },
    [48] = {
        id = "uilabeldetermination",
        kind = "label",
        text = "DETERMINATION",
        anchor = "top-left",
        x = 272,
        y = 450,
        w = 192,
        h = 28,
        r = 0,
        color = { 0, 0, 0, 0 },
        borderColor = { 0, 0, 0, 0 },
        textColor = { 0.650, 0.680, 0.740, 1.000 },
        alignment = "center",
        visible = true,
    },
    [49] = {
        id = "uiinputdetermination",
        kind = "label",
        text = "",
        anchor = "top-left",
        x = 272,
        y = 488,
        w = 192,
        h = 112,
        r = 0,
        color = { 0, 0, 0, 0 },
        borderColor = { 0, 0, 0, 0 },
        textColor = { 0.920, 0.940, 0.980, 1.000 },
        alignment = "center",
        visible = true,
    },
    [50] = {
        id = "uiinputenergy",
        kind = "label",
        text = "",
        anchor = "top-left",
        x = 56,
        y = 488,
        w = 192,
        h = 112,
        r = 0,
        color = { 0, 0, 0, 0 },
        borderColor = { 0, 0, 0, 0 },
        textColor = { 0.920, 0.940, 0.980, 1.000 },
        alignment = "center",
        visible = true,
    },

    -- Right column: Point-Buy pool status bar & budget controls (visible in Point-Buy mode)
    [51] = {
        id = "uipointspool",
        kind = "label",
        text = "Points Left: 45 / 45",
        anchor = "top-left",
        x = 512,
        y = 406,
        w = 296,
        h = 28,
        r = 2,
        color = { 0.110, 0.130, 0.160, 1.000 },
        borderColor = { 0.240, 0.420, 0.520, 1.000 },
        textColor = { 0.900, 0.960, 1.000, 1.000 },
        alignment = "left",
        visible = false,
    },
    [52] = {
        id = "uibtnptsless",
        kind = "button",
        text = "-1",
        anchor = "top-left",
        x = 816,
        y = 406,
        w = 38,
        h = 28,
        r = 2,
        color = { 0.160, 0.160, 0.180, 1.000 },
        borderColor = { 0.300, 0.300, 0.340, 1.000 },
        textColor = { 0.950, 0.950, 0.970, 1.000 },
        alignment = "center",
        visible = false,
    },
    [53] = {
        id = "uibtnptsmore",
        kind = "button",
        text = "+1",
        anchor = "top-left",
        x = 858,
        y = 406,
        w = 38,
        h = 28,
        r = 2,
        color = { 0.160, 0.160, 0.180, 1.000 },
        borderColor = { 0.300, 0.300, 0.340, 1.000 },
        textColor = { 0.950, 0.950, 0.970, 1.000 },
        alignment = "center",
        visible = false,
    },
    [54] = {
        id = "uibtnptsreset",
        kind = "button",
        text = "Reset (1)",
        anchor = "top-left",
        x = 904,
        y = 406,
        w = 96,
        h = 28,
        r = 2,
        color = { 0.200, 0.140, 0.140, 1.000 },
        borderColor = { 0.420, 0.260, 0.260, 1.000 },
        textColor = { 0.960, 0.900, 0.900, 1.000 },
        alignment = "center",
        visible = false,
    },

    -- Right column: Toggle between 2d6 Random and Point-Buy mode (directly below uibtnall)
    [55] = {
        id = "uibtnmode",
        kind = "button",
        text = "Mode: 2d6 Random  |  Switch to Point-Buy",
        anchor = "top-left",
        x = 512,
        y = 498,
        w = 488,
        h = 44,
        r = 2,
        color = { 0.140, 0.180, 0.240, 1.000 },
        borderColor = { 0.300, 0.480, 0.640, 1.000 },
        textColor = { 0.940, 0.970, 1.000, 1.000 },
        alignment = "center",
        visible = true,
    },

    -- Right column: Generate Print-Friendly ICONS Assembled PDF Sheet (directly below uibtnmode)
    [56] = {
        id = "uibtnpdf",
        kind = "button",
        text = "Generate PDF Character Sheet",
        anchor = "top-left",
        x = 512,
        y = 552,
        w = 488,
        h = 48,
        r = 2,
        color = { 0.130, 0.220, 0.170, 1.000 },
        borderColor = { 0.260, 0.560, 0.380, 1.000 },
        textColor = { 0.940, 1.000, 0.960, 1.000 },
        alignment = "center",
        visible = true,
    }
}


-- INTERNAL UTILITIES


-- Recursively clones a Lua table so each UI instance maintains independent state.
local function deepCopy(t)
    if type(t) ~= "table" then return t end
    local copy = {}
    for k, v in pairs(t) do
        copy[k] = deepCopy(v)
    end
    return copy
end

-- Removes the last UTF-8 codepoint from a string without corrupting multi-byte characters.
local function popUTF8(str)
    str = tostring(str or "")
    if str == "" then return "" end
    local ok, pos = pcall(utf8.offset, str, -1)
    if ok and pos then
        return str:sub(1, pos - 1)
    end
    return str:sub(1, -2)
end

-- Axis-aligned bounding box hit test.
local function isIn(mx, my, x, y, w, h)
    return mx >= x and mx <= x + w and my >= y and my <= y + h
end


-- UI INSTANCE RUNTIME


local Instance = {}
Instance.__index = Instance

-- Instantiates a live UI tree from TEMPLATE_ELEMENTS.
-- Global event callbacks are stored under `_global*` keys so they do not shadow
-- the per-widget registration methods (`on`, `onChange`, `onSelect`, `onSubmit`).
function Module.new(opts)
    opts = opts or {}
    local self = setmetatable({
        elements        = deepCopy(TEMPLATE_ELEMENTS),
        byId            = {},
        offsetX         = opts.x or 0,
        offsetY         = opts.y or 0,
        normalizeOrigin = opts.normalizeOrigin == true,
        autoCenter      = opts.autoCenter == true,
        responsive      = opts.responsive == true,
        visible         = opts.visible ~= false,
        doubleBorder    = Module.doubleBorder,
        cornerCut       = Module.cornerCut,
        designFrame     = deepCopy(Module.designFrame),
        handlers        = { click = {}, change = {}, select = {}, submit = {}, draw = {} },
        _globalClick    = opts.onClick,
        _globalChange   = opts.onChange,
        _globalSelect   = opts.onSelect,
        _globalSubmit   = opts.onSubmit,
        focusedId       = nil,
        activeDrag      = nil,
        hoverId         = nil,
    }, Instance)

    -- Index elements by ID and record their original design-time geometry.
    for _, el in ipairs(self.elements) do
        self.byId[el.id] = el
        el._bx, el._by, el._bw, el._bh = el.x, el.y, el.w, el.h
    end

    return self
end

-- Widget lookup and property mutators.
function Instance:get(id) return self.byId[id] end

function Instance:setVisible(id, v)
    local e = self.byId[id]; if e then e.visible = v end
end

function Instance:toggle(id)
    local e = self.byId[id]; if e then e.visible = not e.visible end
end

function Instance:setText(id, txt)
    local e = self.byId[id]; if e then e.text = tostring(txt or "") end
end

function Instance:setValue(id, val)
    local e = self.byId[id]
    if not e then return end
    if e.kind == "checkbox" then
        e.checked = (val == true)
    elseif e.kind == "combo" then
        e.selected = tostring(val)
    elseif e.kind == "progress" then
        e.value = math.max(0, math.min(1, tonumber(val) or 0))
    elseif e.kind == "slider" then
        e.value = math.max(e.min, math.min(e.max, tonumber(val) or e.min))
    else
        e.value = tostring(val or "")
    end
end

function Instance:getValue(id)
    local e = self.byId[id]
    if not e then return nil end
    if e.kind == "checkbox" then
        return e.checked
    elseif e.kind == "combo" then
        return e.selected
    elseif e.kind == "slider" or e.kind == "progress" or e.kind == "input" then
        return e.value
    else
        return e.text
    end
end

-- Per-widget event subscription methods (chainable).
function Instance:on(id, fn)
    self.handlers.click[id] = fn; return self
end

function Instance:onChange(id, fn)
    self.handlers.change[id] = fn; return self
end

function Instance:onSelect(id, fn)
    self.handlers.select[id] = fn; return self
end

function Instance:onSubmit(id, fn)
    self.handlers.submit[id] = fn; return self
end

function Instance:onDraw(id, fn)
    self.handlers.draw[id] = fn; return self
end

-- Computes the base screen origin according to autoCenter / normalizeOrigin flags.
function Instance:_origin()
    local df = self.designFrame
    local winW, winH = love.graphics.getDimensions()
    local ox, oy = self.offsetX, self.offsetY
    if self.autoCenter then
        ox = ox + math.floor((winW - df.w) * 0.5) - df.x
        oy = oy + math.floor((winH - df.h) * 0.5) - df.y
    elseif self.normalizeOrigin then
        ox = ox - df.x
        oy = oy - df.y
    end
    return ox, oy, winW, winH
end

-- Resolves an element's current screen-space rectangle, accounting for parent scroll areas and anchors.
function Instance:_resolveRect(el)
    if el.parent then
        local p = self.byId[el.parent]
        if p then
            local px, py = self:_resolveRect(p)
            return px + el._bx - (p.scrollX or 0), py + el._by - (p.scrollY or 0), el._bw, el._bh
        end
    end

    local ox, oy, winW, winH = self:_origin()
    local x, y, w, h = el._bx + ox, el._by + oy, el._bw, el._bh

    if self.responsive then
        local df = self.designFrame
        local dw = winW - df.w
        local dh = winH - df.h
        local a = el.anchor or "top-left"
        if a == "top-right" then
            x = x + dw
        elseif a == "bottom-left" then
            y = y + dh
        elseif a == "bottom-right" then
            x = x + dw; y = y + dh
        elseif a == "center" then
            x = x + math.floor(dw * 0.5); y = y + math.floor(dh * 0.5)
        elseif a == "stretch-x" then
            w = math.max(32, w + dw)
        elseif a == "stretch-y" then
            h = math.max(24, h + dh)
        elseif a == "stretch-all" then
            w = math.max(32, w + dw); h = math.max(24, h + dh)
        end
    end

    return x, y, w, h
end

-- Calculates scrollbar tracks, thumbs, and clamp bounds for scroll_area containers.
function Instance:_scrollMetrics(el, x, y, w, h)
    local bar = 12
    local hasV = (el.scrollV == true) and ((el.contentH or h) > h)
    local hasH = (el.scrollH == true) and ((el.contentW or w) > w)
    local viewW = hasV and math.max(20, w - bar) or w
    local viewH = hasH and math.max(20, h - bar) or h
    local maxX = math.max(0, (el.contentW or w) - viewW)
    local maxY = math.max(0, (el.contentH or h) - viewH)
    el.scrollX = math.max(0, math.min(maxX, el.scrollX or 0))
    el.scrollY = math.max(0, math.min(maxY, el.scrollY or 0))
    local vThumbH = hasV and math.max(24, viewH * (viewH / el.contentH)) or 0
    local vThumbY = hasV and (y + (maxY > 0 and (el.scrollY / maxY) * (viewH - vThumbH) or 0)) or y
    local hThumbW = hasH and math.max(24, viewW * (viewW / el.contentW)) or 0
    local hThumbX = hasH and (x + (maxX > 0 and (el.scrollX / maxX) * (viewW - hThumbW) or 0)) or x
    return {
        bar = bar,
        hasV = hasV,
        hasH = hasH,
        viewW = viewW,
        viewH = viewH,
        maxX = maxX,
        maxY = maxY,
        vTrack = { x = x + w - bar, y = y, w = bar, h = viewH },
        vThumb = { x = x + w - bar + 2, y = vThumbY, w = bar - 4, h = vThumbH },
        hTrack = { x = x, y = y + h - bar, w = viewW, h = bar },
        hThumb = { x = hThumbX, y = y + h - bar + 2, w = hThumbW, h = bar - 4 },
    }
end

-- Draws a filled and/or stroked rectangular frame using the active border style.
function Instance:_drawBox(x, y, w, h, r, fillCol, borderCol)
    if fillCol and (fillCol[4] or 1) > 0 then
        love.graphics.setColor(fillCol)
        love.graphics.rectangle("fill", x, y, w, h, r, r)
    end
    if borderCol and (borderCol[4] or 1) > 0 then
        love.graphics.setColor(borderCol)
        love.graphics.rectangle("line", x, y, w, h, r, r)
        if self.doubleBorder and w > 10 and h > 10 then
            love.graphics.rectangle("line", x + 3, y + 3, w - 6, h - 6, r, r)
        elseif self.cornerCut and w > 12 and h > 12 then
            love.graphics.line(x, y + 8, x + 8, y)
            love.graphics.line(x + w - 8, y + h, x + w, y + h - 8)
        end
    end
end

-- Renders a single UI element and defers open combo box popups to the overlay pass.
function Instance:_drawElement(el, openCombos)
    local x, y, w, h = self:_resolveRect(el)
    local r = el.r or 0
    local lg = love.graphics
    local font = lg.getFont()
    local tc = el.textColor or { 1, 1, 1, 1 }

    if el.kind == "main_window" then
        self:_drawBox(x, y, w, h, r, el.color, el.borderColor)
        lg.setColor(el.titleBarColor or { 0.08, 0.09, 0.12, 1 })
        lg.rectangle("fill", x + 1, y + 1, w - 2, 30, r, r)
        lg.setColor(el.borderColor)
        lg.line(x, y + 32, x + w, y + 32)
        lg.setColor(tc)
        lg.print(el.text or "", x + 12, y + 8)
        if el.showStatusBar then
            lg.setColor(el.statusBarColor or { 0.07, 0.08, 0.11, 1 })
            lg.rectangle("fill", x + 1, y + h - 26, w - 2, 25, r, r)
            lg.setColor(el.borderColor)
            lg.line(x, y + h - 26, x + w, y + h - 26)
            lg.setColor(tc)
            lg.print(el.subtitle or "", x + 12, y + h - 20)
        end
    elseif el.kind == "scroll_area" then
        self:_drawBox(x, y, w, h, r, el.color, el.borderColor)
        local sm = self:_scrollMetrics(el, x, y, w, h)
        local sx, sy, sw, sh = lg.getScissor()
        lg.intersectScissor(x + 1, y + 1, math.max(1, sm.viewW - 2), math.max(1, sm.viewH - 2))
        if el.text and #el.text > 0 then
            lg.setColor(tc)
            lg.print(el.text, x + 8 - el.scrollX, y + 6 - el.scrollY)
        end
        if self.handlers.draw[el.id] then
            self.handlers.draw[el.id](x, y, sm.viewW, sm.viewH, el.scrollX, el.scrollY, el)
        end
        for _, child in ipairs(self.elements) do
            if child.parent == el.id and child.visible ~= false then
                self:_drawElement(child, openCombos)
            end
        end
        if sx then lg.setScissor(sx, sy, sw, sh) else lg.setScissor() end

        if sm.hasV then
            lg.setColor(0.06, 0.07, 0.10, 0.85)
            lg.rectangle("fill", sm.vTrack.x, sm.vTrack.y, sm.vTrack.w, sm.vTrack.h)
            lg.setColor(el.borderColor)
            lg.rectangle("fill", sm.vThumb.x, sm.vThumb.y, sm.vThumb.w, sm.vThumb.h, 3, 3)
        end
        if sm.hasH then
            lg.setColor(0.06, 0.07, 0.10, 0.85)
            lg.rectangle("fill", sm.hTrack.x, sm.hTrack.y, sm.hTrack.w, sm.hTrack.h)
            lg.setColor(el.borderColor)
            lg.rectangle("fill", sm.hThumb.x, sm.hThumb.y, sm.hThumb.w, sm.hThumb.h, 3, 3)
        end
    elseif el.kind == "button" then
        local fill = el.color
        if self.hoverId == el.id then
            fill = {
                math.min(1, fill[1] * 1.15 + 0.04),
                math.min(1, fill[2] * 1.15 + 0.04),
                math.min(1, fill[3] * 1.15 + 0.04),
                fill[4] or 1,
            }
        end
        self:_drawBox(x, y, w, h, r, fill, el.borderColor)
        lg.setColor(tc)
        lg.printf(el.text or "", x + 4, y + math.floor((h - font:getHeight()) * 0.5), w - 8, el.alignment or "center")
    elseif el.kind == "panel" or el.kind == "label" then
        self:_drawBox(x, y, w, h, r, el.color, el.borderColor)
        if el.text and #el.text > 0 then
            lg.setColor(tc)
            local ty = y + 8
            if el.kind == "label" then
                -- Vertically center single-line labels; keep multi-line labels top-aligned with padding.
                local _, lines = font:getWrap(el.text, math.max(1, w - 16))
                local textH = #lines * font:getHeight()
                if textH < h then
                    ty = y + math.floor((h - textH) * 0.5)
                end
            end
            lg.printf(el.text, x + 8, ty, math.max(1, w - 16), el.alignment or "left")
        end
    elseif el.kind == "combo" then
        self:_drawBox(x, y, w, h, r, el.color, el.borderColor)
        lg.setColor(tc)
        local ty = y + math.floor((h - font:getHeight()) * 0.5)
        lg.print(el.selected or el.text or "", x + 8, ty)
        lg.print(el.isOpen and "^" or "v", x + w - 18, ty)
        if el.isOpen then
            openCombos[#openCombos + 1] = { el = el, x = x, y = y, w = w, h = h }
        end
    elseif el.kind == "window" then
        self:_drawBox(x, y, w, h, r, el.color, el.borderColor)
        lg.setColor(el.titleBarColor or el.borderColor)
        lg.rectangle("fill", x + 1, y + 1, w - 2, 26, r, r)
        lg.setColor(el.borderColor)
        lg.line(x, y + 28, x + w, y + 28)
        lg.setColor(tc)
        lg.print(el.text or "", x + 10, y + 7)
        lg.print("X", x + w - 20, y + 7)
    elseif el.kind == "input" then
        local focused = (self.focusedId == el.id)
        self:_drawBox(x, y, w, h, r, el.color, focused and { 0.35, 0.72, 1.0, 1 } or el.borderColor)
        local ty = y + math.floor((h - font:getHeight()) * 0.5)
        local hasVal = el.value and #el.value > 0
        local blink = focused and (math.floor(love.timer.getTime() * 2) % 2 == 0)
        local display = (hasVal or focused) and ((el.value or "") .. (blink and "|" or "")) or (el.placeholder or "")
        if hasVal or focused then
            lg.setColor(tc)
        else
            lg.setColor(tc[1], tc[2], tc[3], 0.45)
        end
        if el.alignment == "center" or el.alignment == "right" then
            lg.printf(display, x + 4, ty, math.max(1, w - 8), el.alignment)
        else
            lg.print(display, x + 8, ty)
        end
    elseif el.kind == "checkbox" then
        local boxS = math.min(20, math.max(14, h - 6))
        local bx, by = x + 2, y + math.floor((h - boxS) * 0.5)
        self:_drawBox(bx, by, boxS, boxS, r, el.checked and el.borderColor or el.color, el.borderColor)
        if el.checked then
            lg.setColor(0.06, 0.10, 0.12, 1)
            lg.setLineWidth(2)
            lg.line(bx + 4, by + boxS * 0.52, bx + boxS * 0.42, by + boxS - 4, bx + boxS - 4, by + 4)
            lg.setLineWidth(1)
        end
        lg.setColor(tc)
        lg.print(el.text or "", bx + boxS + 8, y + math.floor((h - font:getHeight()) * 0.5))
    elseif el.kind == "slider" then
        local minV, maxV = el.min or 0, el.max or 100
        local frac = (maxV > minV) and math.max(0, math.min(1, ((el.value or minV) - minV) / (maxV - minV))) or 0
        lg.setColor(tc)
        lg.print(string.format("%s: %.0f", el.text or "Slider", el.value or 0), x, y)
        local ty = y + h - 12
        self:_drawBox(x, ty, w, 8, 3, el.color, el.borderColor)
        lg.setColor(el.borderColor)
        lg.rectangle("fill", x, ty, w * frac, 8, 3, 3)
        lg.setColor(1, 1, 1, 1)
        lg.rectangle("fill", x + w * frac - 5, ty - 4, 10, 16, 3, 3)
    elseif el.kind == "progress" then
        local frac = math.max(0, math.min(1, el.value or 0))
        self:_drawBox(x, y, w, h, r, el.color, el.borderColor)
        lg.setColor(el.fillColor or { 0.22, 0.72, 0.42, 1 })
        lg.rectangle("fill", x + 2, y + 2, math.max(0, (w - 4) * frac), math.max(0, h - 4), r, r)
        lg.setColor(tc)
        local lbl = (el.text and #el.text > 0)
            and string.format("%s (%d%%)", el.text, math.floor(frac * 100 + 0.5))
            or string.format("%d%%", math.floor(frac * 100 + 0.5))
        lg.printf(lbl, x, y + math.floor((h - font:getHeight()) * 0.5), w, "center")
    end
end

function Instance:update(dt) end

-- Draws all visible root elements in declaration order, followed by open dropdown menus.
function Instance:draw()
    if not self.visible then return end
    local lg = love.graphics
    local openCombos = {}
    for _, el in ipairs(self.elements) do
        if el.visible ~= false and not el.parent then
            self:_drawElement(el, openCombos)
        end
    end
    for _, item in ipairs(openCombos) do
        local el = item.el
        for i, opt in ipairs(el.options or {}) do
            local oy = item.y + item.h + (i - 1) * 26
            self:_drawBox(item.x, oy, item.w, 26, 0, el.color, el.borderColor)
            lg.setColor(el.textColor or { 1, 1, 1, 1 })
            lg.print(opt, item.x + 8, oy + 6)
        end
    end
    lg.setColor(1, 1, 1, 1)
end

-- Updates a slider's value from a horizontal screen coordinate and dispatches change callbacks.
function Instance:_updateSlider(el, mx)
    local x, _, w = self:_resolveRect(el)
    local frac = math.max(0, math.min(1, (mx - x) / math.max(1, w)))
    local minV, maxV = el.min or 0, el.max or 100
    el.value = minV + frac * (maxV - minV)
    if self.handlers.change[el.id] then self.handlers.change[el.id](el.value, el) end
    if self._globalChange then self._globalChange(el.id, el.value, el) end
end

-- Handles primary mouse button clicks in reverse Z-order (topmost element wins).
function Instance:mousepressed(mx, my, button)
    if not self.visible or button ~= 1 then return false end

    -- Process open combo dropdown lists before regular elements.
    for i = #self.elements, 1, -1 do
        local el = self.elements[i]
        if el.visible ~= false and el.kind == "combo" and el.isOpen then
            local x, y, w, h = self:_resolveRect(el)
            for oIdx, opt in ipairs(el.options or {}) do
                local oy = y + h + (oIdx - 1) * 26
                if isIn(mx, my, x, oy, w, 26) then
                    el.selected = opt
                    el.isOpen = false
                    if self.handlers.select[el.id] then self.handlers.select[el.id](opt, el) end
                    if self._globalSelect then self._globalSelect(el.id, opt, el) end
                    return true
                end
            end
            el.isOpen = false
        end
    end

    self.focusedId = nil

    for i = #self.elements, 1, -1 do
        local el = self.elements[i]
        if el.visible ~= false then
            local parentOk = true
            if el.parent then
                local p = self.byId[el.parent]
                if not p or p.visible == false then
                    parentOk = false
                else
                    local px, py, pw, ph = self:_resolveRect(p)
                    local sm = self:_scrollMetrics(p, px, py, pw, ph)
                    parentOk = isIn(mx, my, px, py, sm.viewW, sm.viewH)
                end
            end

            if parentOk then
                local x, y, w, h = self:_resolveRect(el)
                if isIn(mx, my, x, y, w, h) then
                    if el.kind == "button" then
                        if self.handlers.click[el.id] then self.handlers.click[el.id](el) end
                        if self._globalClick then self._globalClick(el.id, el) end
                        return true
                    elseif el.kind == "combo" then
                        el.isOpen = not el.isOpen
                        return true
                    elseif el.kind == "input" then
                        self.focusedId = el.id
                        return true
                    elseif el.kind == "checkbox" then
                        el.checked = not el.checked
                        if self.handlers.change[el.id] then self.handlers.change[el.id](el.checked, el) end
                        if self._globalChange then self._globalChange(el.id, el.checked, el) end
                        return true
                    elseif el.kind == "slider" then
                        self.activeDrag = { type = "slider", el = el }
                        self:_updateSlider(el, mx)
                        return true
                    elseif el.kind == "window" and mx >= x + w - 26 and my <= y + 28 then
                        el.visible = false
                        return true
                    elseif el.kind == "scroll_area" then
                        local sm = self:_scrollMetrics(el, x, y, w, h)
                        if sm.hasV and isIn(mx, my, sm.vTrack.x, sm.vTrack.y, sm.vTrack.w, sm.vTrack.h) then
                            self.activeDrag = { type = "scroll_v", el = el, offset = my - sm.vThumb.y }
                            return true
                        elseif sm.hasH and isIn(mx, my, sm.hTrack.x, sm.hTrack.y, sm.hTrack.w, sm.hTrack.h) then
                            self.activeDrag = { type = "scroll_h", el = el, offset = mx - sm.hThumb.x }
                            return true
                        end
                    end
                end
            end
        end
    end

    return false
end

-- Updates active slider/scrollbar drags or button hover highlights.
function Instance:mousemoved(mx, my)
    if not self.visible then return false end

    if self.activeDrag then
        local d = self.activeDrag
        if d.type == "slider" then
            self:_updateSlider(d.el, mx)
        elseif d.type == "scroll_v" then
            local x, y, w, h = self:_resolveRect(d.el)
            local sm = self:_scrollMetrics(d.el, x, y, w, h)
            local ratio = (my - y - d.offset) / math.max(1, sm.viewH - sm.vThumb.h)
            d.el.scrollY = math.max(0, math.min(sm.maxY, ratio * sm.maxY))
        elseif d.type == "scroll_h" then
            local x, y, w, h = self:_resolveRect(d.el)
            local sm = self:_scrollMetrics(d.el, x, y, w, h)
            local ratio = (mx - x - d.offset) / math.max(1, sm.viewW - sm.hThumb.w)
            d.el.scrollX = math.max(0, math.min(sm.maxX, ratio * sm.maxX))
        end
        return true
    end

    self.hoverId = nil
    for i = #self.elements, 1, -1 do
        local el = self.elements[i]
        if el.visible ~= false and el.kind == "button" then
            local x, y, w, h = self:_resolveRect(el)
            if isIn(mx, my, x, y, w, h) then
                self.hoverId = el.id
                break
            end
        end
    end
    return false
end

function Instance:mousereleased(_, _, button)
    if button == 1 and self.activeDrag then
        self.activeDrag = nil
        return true
    end
    return false
end

-- Routes mouse wheel deltas to the topmost hovered scroll_area.
function Instance:wheelmoved(dx, dy)
    if not self.visible then return false end
    local mx, my = love.mouse.getPosition()
    local shift = love.keyboard.isDown("lshift", "rshift")
    for i = #self.elements, 1, -1 do
        local el = self.elements[i]
        if el.visible ~= false and el.kind == "scroll_area" then
            local x, y, w, h = self:_resolveRect(el)
            if isIn(mx, my, x, y, w, h) then
                local sm = self:_scrollMetrics(el, x, y, w, h)
                if (shift or dx ~= 0) and sm.hasH then
                    local step = (dx ~= 0) and dx or dy
                    el.scrollX = math.max(0, math.min(sm.maxX, el.scrollX - step * 36))
                    return true
                elseif sm.hasV then
                    el.scrollY = math.max(0, math.min(sm.maxY, el.scrollY - dy * 36))
                    return true
                elseif sm.hasH then
                    el.scrollX = math.max(0, math.min(sm.maxX, el.scrollX - dy * 36))
                    return true
                end
            end
        end
    end
    return false
end

-- Appends typed UTF-8 characters to the currently focused input widget.
function Instance:textinput(t)
    if not self.visible or not self.focusedId then return false end
    local el = self.byId[self.focusedId]
    if el and el.kind == "input" then
        el.value = (el.value or "") .. t
        if self.handlers.change[el.id] then self.handlers.change[el.id](el.value, el) end
        if self._globalChange then self._globalChange(el.id, el.value, el) end
        return true
    end
    return false
end

-- Handles Backspace, Enter/Return (submit), and Escape while an input widget is focused.
function Instance:keypressed(k)
    if not self.visible then return false end
    if self.focusedId then
        local el = self.byId[self.focusedId]
        if el and el.kind == "input" then
            if k == "backspace" then
                el.value = popUTF8(el.value)
                if self.handlers.change[el.id] then self.handlers.change[el.id](el.value, el) end
                if self._globalChange then self._globalChange(el.id, el.value, el) end
                return true
            elseif k == "return" or k == "kpenter" then
                if self.handlers.submit[el.id] then self.handlers.submit[el.id](el.value, el) end
                if self._globalSubmit then self._globalSubmit(el.id, el.value, el) end
                self.focusedId = nil
                return true
            elseif k == "escape" then
                self.focusedId = nil
                return true
            end
        end
    end

    for _, el in ipairs(self.elements) do
        if el.kind == "window" and el.shortcut and el.shortcut ~= "" and k == el.shortcut then
            el.visible = not el.visible
            return true
        end
    end
    return false
end

-- Wraps an existing scene table or the global `love` table with non-destructive UI callbacks.
function Module.wrap(target, opts)
    local ui             = Module.new(opts)
    local origDraw       = target.draw
    local origUpd        = target.update
    local origMP         = target.mousepressed
    local origMR         = target.mousereleased
    local origMM         = target.mousemoved
    local origWM         = target.wheelmoved
    local origKP         = target.keypressed
    local origTI         = target.textinput

    target.update        = function(...)
        if origUpd then origUpd(...) end; ui:update(...)
    end
    target.draw          = function(...)
        if origDraw then origDraw(...) end; ui:draw()
    end
    target.mousepressed  = function(x, y, b, ...)
        if ui:mousepressed(x, y, b) then return end; if origMP then origMP(x, y, b, ...) end
    end
    target.mousereleased = function(x, y, b, ...)
        if ui:mousereleased(x, y, b) then return end; if origMR then origMR(x, y, b, ...) end
    end
    target.mousemoved    = function(x, y, dx, dy, ...)
        if ui:mousemoved(x, y) then return end; if origMM then origMM(x, y, dx, dy, ...) end
    end
    target.wheelmoved    = function(dx, dy, ...)
        if ui:wheelmoved(dx, dy) then return end; if origWM then origWM(dx, dy, ...) end
    end
    target.keypressed    = function(k, ...)
        if ui:keypressed(k) then return end; if origKP then origKP(k, ...) end
    end
    target.textinput     = function(t, ...)
        if ui:textinput(t) then return end; if origTI then origTI(t, ...) end
    end
    return ui
end

function Module.hookLove(opts)
    return Module.wrap(love, opts)
end

-- Backwards-compatible singleton interface delegating to a default instance.
local defaultInstance = Module.new()
Module.elements = defaultInstance.elements
function Module.get(id) return defaultInstance:get(id) end

function Module.draw() defaultInstance:draw() end

function Module.update(dt) defaultInstance:update(dt) end

function Module.mousepressed(x, y, b)
    defaultInstance._globalClick  = Module.onClick
    defaultInstance._globalChange = Module.onChange
    defaultInstance._globalSelect = Module.onSelect
    defaultInstance._globalSubmit = Module.onSubmit
    return defaultInstance:mousepressed(x, y, b)
end

function Module.mousereleased(x, y, b) return defaultInstance:mousereleased(x, y, b) end

function Module.mousemoved(x, y) return defaultInstance:mousemoved(x, y) end

function Module.wheelmoved(dx, dy) return defaultInstance:wheelmoved(dx, dy) end

function Module.keypressed(k) return defaultInstance:keypressed(k) end

function Module.textinput(t) return defaultInstance:textinput(t) end

return Module
