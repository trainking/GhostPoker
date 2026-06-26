local SceneManager = {}

function SceneManager.new(context)
    local manager = {
        context = context,
        scenes = {},
        current = nil,
        currentName = nil
    }

    return setmetatable(manager, { __index = SceneManager })
end

function SceneManager:register(name, scene)
    self.scenes[name] = scene
end

function SceneManager:switch(name, params)
    local nextScene = self.scenes[name]
    assert(nextScene, "Unknown scene: " .. tostring(name))

    if self.current and self.current.leave then
        self.current:leave()
    end

    self.current = nextScene
    self.currentName = name

    if self.current.enter then
        self.current:enter(params)
    end
end

function SceneManager:update(dt)
    if self.current and self.current.update then
        self.current:update(dt)
    end
end

function SceneManager:draw()
    if self.current and self.current.draw then
        self.current:draw()
    end
end

function SceneManager:resize(width, height)
    if self.current and self.current.resize then
        self.current:resize(width, height)
    end
end

function SceneManager:keypressed(key, scancode, isrepeat)
    if self.current and self.current.keypressed then
        self.current:keypressed(key, scancode, isrepeat)
    end
end

function SceneManager:mousemoved(x, y, dx, dy, istouch)
    if self.current and self.current.mousemoved then
        self.current:mousemoved(x, y, dx, dy, istouch)
    end
end

function SceneManager:mousepressed(x, y, button, istouch, presses)
    if self.current and self.current.mousepressed then
        self.current:mousepressed(x, y, button, istouch, presses)
    end
end

function SceneManager:mousereleased(x, y, button, istouch, presses)
    if self.current and self.current.mousereleased then
        self.current:mousereleased(x, y, button, istouch, presses)
    end
end

return SceneManager
