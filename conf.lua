function love.conf(t)
    t.identity = "ghost_poker"
    t.version = "11.0"
    t.console = false
    t.accelerometerjoystick = true
    t.externalstorage = false
    t.gammacorrect = false

    t.window.title = "鬼牌"
    t.window.width = 1280
    t.window.height = 720
    t.window.minwidth = 960
    t.window.minheight = 540
    t.window.resizable = true
    t.window.fullscreen = false
    t.window.highdpi = true
    t.window.vsync = 1
end
