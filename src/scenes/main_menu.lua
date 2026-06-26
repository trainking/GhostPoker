local Components = require("src.ui.components")

local MainMenu = {}

function MainMenu.new(context)
    local scene = {
        context = context,
        buttons = {},
        pulse = 0
    }

    return setmetatable(scene, { __index = MainMenu })
end

function MainMenu:enter()
    self:layout()
end

function MainMenu:resize()
    self:layout()
end

function MainMenu:layout()
    local width, height = self.context.getSize()
    local buttonW = 260
    local buttonH = 52
    local startX = width * 0.5 - buttonW * 0.5
    local startY = height * 0.52
    local gap = 14

    self.buttons = {
        {
            id = "start",
            label = "开始游戏",
            x = startX,
            y = startY,
            w = buttonW,
            h = buttonH,
            scene = "table"
        },
        {
            id = "rules",
            label = "规则",
            x = startX,
            y = startY + (buttonH + gap),
            w = buttonW,
            h = buttonH,
            scene = "rules"
        },
        {
            id = "gallery",
            label = "鬼牌图鉴",
            x = startX,
            y = startY + (buttonH + gap) * 2,
            w = buttonW,
            h = buttonH,
            scene = "ghost_gallery"
        },
        {
            id = "quit",
            label = "退出",
            x = startX,
            y = startY + (buttonH + gap) * 3,
            w = buttonW,
            h = buttonH
        }
    }
end

function MainMenu:update(dt)
    self.pulse = self.pulse + dt
end

function MainMenu:draw()
    local theme = self.context.theme
    local width, height = self.context.getSize()
    local glow = 0.55 + math.sin(self.pulse * 2.0) * 0.12

    love.graphics.setColor(theme:color("background"))
    love.graphics.rectangle("fill", 0, 0, width, height)

    love.graphics.setColor(theme:color("table"))
    love.graphics.ellipse("fill", width * 0.5, height * 0.56, width * 0.38, height * 0.30)
    love.graphics.setLineWidth(8)
    love.graphics.setColor(theme:color("tableEdge"))
    love.graphics.ellipse("line", width * 0.5, height * 0.56, width * 0.38, height * 0.30)

    Components.drawGhostCard(theme, width * 0.5 - 62, height * 0.24, 124, 170, "鬼牌")

    love.graphics.setFont(theme.fonts.title)
    love.graphics.setColor(theme:color("gold"))
    love.graphics.printf("鬼牌", 0, height * 0.12, width, "center")

    love.graphics.setFont(theme.fonts.subtitle)
    love.graphics.setColor(theme:color("ghost", glow))
    love.graphics.printf("四人参与的闹鬼扑克对决", 0, height * 0.205, width, "center")

    local i
    for i = 1, #self.buttons do
        Components.button(theme, self.buttons[i])
    end

    love.graphics.setFont(theme.fonts.small)
    love.graphics.setColor(theme:color("muted"))
    love.graphics.printf("F3 调试  |  Esc 返回", 0, height - 32, width, "center")
end

function MainMenu:mousepressed(x, y, button)
    if button ~= 1 then
        return
    end

    local i
    for i = 1, #self.buttons do
        local menuButton = self.buttons[i]
        if Components.hitButton(menuButton, x, y) then
            if menuButton.id == "quit" then
                love.event.quit()
                return
            end

            self.context.sceneManager:switch(menuButton.scene)
            return
        end
    end
end

function MainMenu:keypressed(key)
    if key == "return" or key == "space" then
        self.context.sceneManager:switch("table")
    end
end

return MainMenu
