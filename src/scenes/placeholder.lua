local Components = require("src.ui.components")

local Placeholder = {}

function Placeholder.new(context, options)
    local scene = {
        context = context,
        title = options.title or "场景",
        body = options.body or "",
        nextScene = options.nextScene or "main_menu",
        buttons = {}
    }

    return setmetatable(scene, { __index = Placeholder })
end

function Placeholder:enter()
    self:layout()
end

function Placeholder:resize()
    self:layout()
end

function Placeholder:layout()
    local width, height = self.context.getSize()
    local buttonW = 240
    local buttonH = 52
    local y = height * 0.68

    self.buttons = {
        {
            id = "next",
            label = "继续",
            x = width * 0.5 - buttonW - 8,
            y = y,
            w = buttonW,
            h = buttonH
        },
        {
            id = "menu",
            label = "主菜单",
            x = width * 0.5 + 8,
            y = y,
            w = buttonW,
            h = buttonH
        }
    }
end

function Placeholder:update(dt)
end

function Placeholder:draw()
    local theme = self.context.theme
    local width, height = self.context.getSize()
    local panelW = math.min(720, width - 80)
    local panelH = 340
    local panelX = width * 0.5 - panelW * 0.5
    local panelY = height * 0.5 - panelH * 0.5

    love.graphics.setColor(theme:color("background"))
    love.graphics.rectangle("fill", 0, 0, width, height)

    Components.panel(theme, panelX, panelY, panelW, panelH)

    love.graphics.setFont(theme.fonts.title)
    love.graphics.setColor(theme:color("gold"))
    love.graphics.printf(self.title, panelX + 24, panelY + 48, panelW - 48, "center")

    love.graphics.setFont(theme.fonts.body)
    love.graphics.setColor(theme:color("text"))
    love.graphics.printf(self.body, panelX + 56, panelY + 130, panelW - 112, "center")

    local i
    for i = 1, #self.buttons do
        Components.button(theme, self.buttons[i])
    end

    love.graphics.setFont(theme.fonts.small)
    love.graphics.setColor(theme:color("muted"))
    love.graphics.printf("占位场景。玩法模块稍后接入。", 0, height - 32, width, "center")
end

function Placeholder:mousepressed(x, y, button)
    if button ~= 1 then
        return
    end

    local i
    for i = 1, #self.buttons do
        local uiButton = self.buttons[i]
        if Components.hitButton(uiButton, x, y) then
            if uiButton.id == "next" then
                self.context.sceneManager:switch(self.nextScene)
            elseif uiButton.id == "menu" then
                self.context.sceneManager:switch("main_menu")
            end
            return
        end
    end
end

function Placeholder:keypressed(key)
    if key == "return" or key == "space" then
        self.context.sceneManager:switch(self.nextScene)
    end
end

return Placeholder
