local Components = require("src.ui.components")

local Placeholder = {}

function Placeholder.new(context, options)
    local scene = {
        context = context,
        title = options.title or "场景",
        body = options.body or "",
        nextScene = options.nextScene or "main_menu",
        buttons = {},
        time = 0
    }

    return setmetatable(scene, { __index = Placeholder })
end

function Placeholder:enter()
    self.time = 0
    self:layout()
end

function Placeholder:resize()
    self:layout()
end

function Placeholder:layout()
    local width, height = self.context.getSize()
    local buttonW = 240
    local buttonH = 52
    local y = height * 0.69

    self.buttons = {
        {
            id = "next",
            label = "继续",
            x = width * 0.5 - buttonW - 12,
            y = y,
            w = buttonW,
            h = buttonH,
            variant = "primary"
        },
        {
            id = "menu",
            label = "主菜单",
            x = width * 0.5 + 12,
            y = y,
            w = buttonW,
            h = buttonH,
            variant = "secondary"
        }
    }
end

function Placeholder:update(dt)
    self.time = self.time + dt
end

function Placeholder:draw()
    local theme = self.context.theme
    local width, height = self.context.getSize()
    local panelW = math.min(760, width - 96)
    local panelH = 350
    local panelX = width * 0.5 - panelW * 0.5
    local panelY = height * 0.5 - panelH * 0.5

    Components.background(theme, width, height, self.time)
    Components.panel(theme, panelX, panelY, panelW, panelH, {
        fill = "bg_panel",
        border = "purple",
        glow = "purple"
    })

    Components.drawGhostCard(theme, panelX + 42, panelY + 78, 92, 128, "待启用", {
        border = "purple",
        edition = "SOON"
    })

    love.graphics.setFont(theme:font("title"))
    Components.textShadow(theme, self.title, theme:font("title"), panelX + 156, panelY + 56, panelW - 196, "left", "gold")

    love.graphics.setFont(theme:font("body"))
    love.graphics.setColor(theme:color("text_primary"))
    love.graphics.printf(self.body, panelX + 160, panelY + 138, panelW - 210, "left")

    love.graphics.setFont(theme:font("small"))
    love.graphics.setColor(theme:color("text_secondary"))
    love.graphics.printf("占位场景。玩法模块稍后接入。", panelX + 160, panelY + panelH - 56, panelW - 210, "left")

    local i
    for i = 1, #self.buttons do
        Components.button(theme, self.buttons[i])
    end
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
