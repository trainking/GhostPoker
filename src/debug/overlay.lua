local DebugOverlay = {}

function DebugOverlay.new(context)
    local overlay = {
        context = context,
        fps = 0
    }

    return setmetatable(overlay, { __index = DebugOverlay })
end

function DebugOverlay:update(dt)
    self.fps = love.timer.getFPS()
end

function DebugOverlay:draw(sceneName)
    local theme = self.context.theme
    local width, height = self.context.getSize()
    local sceneLabels = {
        main_menu = "主菜单",
        setup = "设置",
        rules = "规则",
        ghost_gallery = "鬼牌图鉴",
        ghost_select = "选择鬼牌",
        table = "牌桌",
        result = "结算"
    }
    local sceneLabel = sceneLabels[sceneName] or tostring(sceneName)
    local text = string.format("帧率：%d\n场景：%s\n尺寸：%dx%d", self.fps, sceneLabel, width, height)

    love.graphics.setFont(theme.fonts.small)
    love.graphics.setColor(0, 0, 0, 0.68)
    love.graphics.rectangle("fill", 12, 12, 190, 72, 6, 6)
    love.graphics.setColor(theme:color("ghost"))
    love.graphics.printf(text, 22, 20, 170, "left")
end

return DebugOverlay
