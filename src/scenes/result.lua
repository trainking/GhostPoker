local Components = require("src.ui.components")

local Result = {}

function Result.new(context)
    local scene = {
        context = context,
        buttons = {},
        time = 0
    }

    return setmetatable(scene, { __index = Result })
end

function Result:enter(params)
    self.result = params or self.context.lastResult or {}
    self.time = 0
    self:layout()
end

function Result:resize()
    self:layout()
end

function Result:layout()
    local width, height = self.context.getSize()
    local buttonW = 240
    local buttonH = 54
    local y = height * 0.72

    self.buttons = {
        {
            id = "again",
            label = "再来一局",
            x = width * 0.5 - buttonW - 14,
            y = y,
            w = buttonW,
            h = buttonH,
            variant = "primary"
        },
        {
            id = "menu",
            label = "主菜单",
            x = width * 0.5 + 14,
            y = y,
            w = buttonW,
            h = buttonH,
            variant = "secondary"
        }
    }
end

function Result:update(dt)
    self.time = self.time + dt
end

function Result:draw()
    local theme = self.context.theme
    local width, height = self.context.getSize()
    local winner = self.result.winnerName or "未知玩家"
    local reason = self.result.reason or "游戏结束"
    local score = self.result.score or 0
    local panelW = math.min(760, width - 96)
    local panelH = 360
    local panelX = width * 0.5 - panelW * 0.5
    local panelY = height * 0.22
    local glow = 0.48 + math.sin(self.time * 2.0) * 0.12

    Components.background(theme, width, height, self.time)

    love.graphics.setFont(theme:font("title"))
    love.graphics.setColor(theme:color("neon_pink", 0.22 + glow * 0.20))
    love.graphics.printf("RUN COMPLETE", -2, height * 0.105 + 2, width, "center")
    love.graphics.setColor(theme:color("gold"))
    love.graphics.printf(winner .. " 获胜", 0, height * 0.10, width, "center")

    Components.panel(theme, panelX, panelY, panelW, panelH, {
        fill = "bg_panel",
        border = "gold",
        glow = "gold"
    })

    love.graphics.setFont(theme:font("subtitle"))
    Components.textShadow(theme, reason, theme:font("subtitle"), panelX + 30, panelY + 34, panelW - 60, "center", "cyan")

    Components.statPill(theme, panelX + 52, panelY + 104, panelW - 104, 72, "最终分数", tostring(score), "gold")

    local rowY = panelY + 206
    Components.statPill(theme, panelX + 52, rowY, panelW * 0.5 - 68, 62, "最高单回合", tostring(self.result.highestScoreGain or 0), "blue")
    Components.statPill(theme, panelX + panelW * 0.5 + 16, rowY, panelW * 0.5 - 68, 62, "最大牌型", tostring(self.result.biggestHand or "无"), "neon_pink")

    love.graphics.setFont(theme:font("small"))
    love.graphics.setColor(theme:color("text_secondary"))
    love.graphics.printf("战绩已记录。按 Enter 立即再开一局。", panelX + 40, panelY + panelH - 46, panelW - 80, "center")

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
