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
    local buttonW = math.min(360, width - 96)
    local buttonH = 54
    local startX = width * 0.5 - buttonW * 0.5
    local startY = height * 0.53
    local gap = 13

    self.buttons = {
        {
            id = "start",
            label = "开始游戏",
            x = startX,
            y = startY,
            w = buttonW,
            h = buttonH,
            scene = "table",
            variant = "primary"
        },
        {
            id = "rules",
            label = "规则",
            x = startX,
            y = startY + (buttonH + gap),
            w = buttonW,
            h = buttonH,
            scene = "rules",
            variant = "secondary"
        },
        {
            id = "gallery",
            label = "鬼牌图鉴",
            x = startX,
            y = startY + (buttonH + gap) * 2,
            w = buttonW,
            h = buttonH,
            scene = "ghost_gallery",
            variant = "ghost"
        },
        {
            id = "quit",
            label = "退出",
            x = startX,
            y = startY + (buttonH + gap) * 3,
            w = buttonW,
            h = buttonH,
            variant = "danger"
        }
    }
end

function MainMenu:update(dt)
    self.pulse = self.pulse + dt
end

function MainMenu:draw()
    local theme = self.context.theme
    local width, height = self.context.getSize()
    local glow = 0.48 + math.sin(self.pulse * 2.2) * 0.12
    local titleY = height * 0.12
    local cardW = 132
    local cardH = 178

    Components.background(theme, width, height, self.pulse)

    Components.drawGhostCard(theme, width * 0.5 - cardW * 0.5, height * 0.25, cardW, cardH, "鬼牌", {
        border = "neon_pink",
        edition = "POLY"
    })

    love.graphics.setFont(theme:font("title"))
    love.graphics.setColor(theme:color("neon_pink", 0.18 + glow * 0.18))
    love.graphics.printf("鬼牌", -2, titleY + 2, width, "center")
    love.graphics.setColor(theme:color("cyan", 0.18 + glow * 0.16))
    love.graphics.printf("鬼牌", 2, titleY - 1, width, "center")
    love.graphics.setColor(theme:color("gold"))
    love.graphics.printf("鬼牌", 0, titleY, width, "center")

    love.graphics.setFont(theme:font("subtitle"))
    Components.textShadow(theme, "四人参与的闹鬼扑克对决", theme:font("subtitle"), 0, height * 0.205, width, "center", "cyan", 0.92)

    local i
    for i = 1, #self.buttons do
        Components.button(theme, self.buttons[i])
    end

    love.graphics.setFont(theme:font("small"))
    love.graphics.setColor(theme:color("text_secondary"))
    love.graphics.print("v0.1.0", 24, height - 32)
    love.graphics.printf("F3 调试  |  Esc 返回", 0, height - 32, width - 24, "right")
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
