local Components = require("src.ui.components")

local Result = {}

function Result.new(context)
    local scene = {
        context = context,
        buttons = {}
    }

    return setmetatable(scene, { __index = Result })
end

function Result:enter(params)
    self.result = params or self.context.lastResult or {}
    self:layout()
end

function Result:resize()
    self:layout()
end

function Result:layout()
    local width, height = self.context.getSize()
    self.buttons = {
        {
            id = "again",
            label = "再来一局",
            x = width * 0.5 - 260,
            y = height * 0.72,
            w = 240,
            h = 54
        },
        {
            id = "menu",
            label = "主菜单",
            x = width * 0.5 + 20,
            y = height * 0.72,
            w = 240,
            h = 54
        }
    }
end

function Result:update(dt)
end

function Result:draw()
    local theme = self.context.theme
    local width, height = self.context.getSize()
    local winner = self.result.winnerName or "未知玩家"
    local reason = self.result.reason or "游戏结束"
    local score = self.result.score or 0

    love.graphics.setColor(theme:color("background"))
    love.graphics.rectangle("fill", 0, 0, width, height)

    love.graphics.setColor(theme:color("table"))
    love.graphics.ellipse("fill", width * 0.5, height * 0.48, width * 0.34, height * 0.24)

    love.graphics.setFont(theme.fonts.title)
    love.graphics.setColor(theme:color("gold"))
    love.graphics.printf(winner .. " 获胜", 0, height * 0.20, width, "center")

    love.graphics.setFont(theme.fonts.subtitle)
    love.graphics.setColor(theme:color("ghost"))
    love.graphics.printf(reason .. "  |  最终分数 " .. tostring(score), 0, height * 0.33, width, "center")

    love.graphics.setFont(theme.fonts.body)
    love.graphics.setColor(theme:color("text"))
    love.graphics.printf("最高单回合得分：" .. tostring(self.result.highestScoreGain or 0), 0, height * 0.45, width, "center")
    love.graphics.printf("最大牌型：" .. tostring(self.result.biggestHand or "无"), 0, height * 0.51, width, "center")

    local i
    for i = 1, #self.buttons do
        Components.button(theme, self.buttons[i])
    end
end

function Result:mousepressed(x, y, button)
    if button ~= 1 then
        return
    end

    local i
    for i = 1, #self.buttons do
        local uiButton = self.buttons[i]
        if Components.hitButton(uiButton, x, y) then
            if uiButton.id == "again" then
                self.context.sceneManager:switch("table")
            elseif uiButton.id == "menu" then
                self.context.sceneManager:switch("main_menu")
            end
            return
        end
    end
end

function Result:keypressed(key)
    if key == "return" or key == "space" then
        self.context.sceneManager:switch("table")
    end
end

return Result
