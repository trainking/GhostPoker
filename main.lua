local App = require("src.core.app")

local app = nil
local testExitCode = nil

local function hasArg(args, expected)
    local i
    for i = 1, #args do
        if args[i] == expected then
            return true
        end
    end
    return false
end

function love.load(args)
    if hasArg(args or {}, "--test") or hasArg(_G.arg or {}, "--test") or os.getenv("GHOSTPOKER_TEST") == "1" then
        local TestRunner = require("tests.runner")
        local failures = TestRunner.run()
        if #failures > 0 then
            local i
            for i = 1, #failures do
                print("FAIL " .. failures[i])
            end
            testExitCode = 1
            os.exit(testExitCode)
        else
            print("PASS tests")
            testExitCode = 0
            os.exit(testExitCode)
        end
        return
    end

    app = App.new()
    app:load(args)
end

function love.update(dt)
    if testExitCode ~= nil then
        love.event.quit(testExitCode)
        return
    end

    if app then
        app:update(dt)
    end
end

function love.draw()
    if app then
        app:draw()
    end
end

function love.resize(width, height)
    if app then
        app:resize(width, height)
    end
end

function love.keypressed(key, scancode, isrepeat)
    if app then
        app:keypressed(key, scancode, isrepeat)
    end
end

function love.mousemoved(x, y, dx, dy, istouch)
    if app then
        app:mousemoved(x, y, dx, dy, istouch)
    end
end

function love.mousepressed(x, y, button, istouch, presses)
    if app then
        app:mousepressed(x, y, button, istouch, presses)
    end
end

function love.mousereleased(x, y, button, istouch, presses)
    if app then
        app:mousereleased(x, y, button, istouch, presses)
    end
end
