-- Window dimensions match the 1000x648 main UI frame with symmetrical margins (24px horizontal, 16px vertical).

function love.conf(t)
    t.identity = "iconsCC"
    t.version = "11.5"

    t.window.title = "ICONS Character Creator"
    t.window.width = 1048
    t.window.height = 680
    t.window.minwidth = 1048
    t.window.minheight = 680
    t.window.resizable = true
    t.window.vsync = 1
end
