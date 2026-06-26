local GameState = require("src.gameplay.game_state")
local Rules = require("src.gameplay.rules")
local HandEval = require("src.gameplay.hand_eval")
local Tuning = require("src.data.tuning")
local Components = require("src.ui.components")
local CardView = require("src.ui.card_view")

local Table = {}

local CARD_W = 58
local CARD_H = 82

function Table.new(context)
    local scene = {
        context = context,
        game = nil,
        selected = {},
        cardRects = {},
        buttons = {},
        aiTimer = 0,
        message = ""
    }

    return setmetatable(scene, { __index = Table })
end

function Table:enter()
    self.game = GameState.new()
    self.selected = {}
    self.aiTimer = 0
    self.message = "选择手牌后点击出牌。电脑玩家会自动行动。"
    self:layout()
end

function Table:resize()
    self:layout()
end

function Table:layout()
    local width, height = self.context.getSize()
    self.buttons = {
        {
            id = "play",
            label = "出牌",
            x = width - 300,
            y = height - 128,
            w = 126,
            h = 50
        },
        {
            id = "pass",
            label = "跳过",
            x = width - 158,
            y = height - 128,
            w = 126,
            h = 50
        }
    }
end

function Table:update(dt)
    if self.game.gameOver then
        self:finishGame()
        return
    end

    local player = self.game.players[self.game.currentPlayer]
    if player and not player.isHuman then
        self.aiTimer = self.aiTimer + dt
        if self.aiTimer >= Tuning.aiThinkTime then
            self.aiTimer = 0
            local ok, reason = self.game:aiAct()
            if not ok and reason then
                self.message = reason
            end
        end
    else
        self.aiTimer = 0
    end
end

function Table:finishGame()
    local winner = self.game.players[self.game.winner]
    local result = {
        winnerName = winner and winner.name or "未知玩家",
        reason = self.game.winReason,
        score = winner and winner.score or 0,
        highestScoreGain = self.game.stats.highestScoreGain,
        biggestHand = self.game.stats.biggestHand
    }
    self.context.lastResult = result
    self.context.sceneManager:switch("result", result)
end

function Table:selectedCards()
    local hand = self.game.players[Tuning.humanPlayer].hand
    local cards = {}
    local i
    for i = 1, #hand do
        if self.selected[hand[i].id] then
            cards[#cards + 1] = hand[i]
        end
    end
    return cards
end

function Table:selectedEvalText()
    local cards = self:selectedCards()
    if #cards == 0 then
        return "未选择手牌"
    end

    local ok, eval, reason = Rules.canPlay(cards, self.game.currentBest)
    if eval then
        if ok then
            return eval.label .. " " .. tostring(eval.multiplier) .. "倍"
        end
        return eval.label .. " - " .. tostring(reason)
    end

    local rawEval = HandEval.evaluate(cards)
    if rawEval then
        return rawEval.label
    end

    return reason or "非法牌型"
end

function Table:draw()
    local theme = self.context.theme
    local width, height = self.context.getSize()

    love.graphics.setColor(theme:color("background"))
    love.graphics.rectangle("fill", 0, 0, width, height)
    love.graphics.setColor(theme:color("table"))
    love.graphics.ellipse("fill", width * 0.5, height * 0.47, width * 0.39, height * 0.28)
    love.graphics.setColor(theme:color("tableEdge"))
    love.graphics.setLineWidth(6)
    love.graphics.ellipse("line", width * 0.5, height * 0.47, width * 0.39, height * 0.28)

    self:drawHud(theme, width, height)
    self:drawPlayers(theme, width, height)
    self:drawCenter(theme, width, height)
    self:drawHumanHand(theme, width, height)
    self:drawControls(theme, width, height)
end

function Table:drawHud(theme, width, height)
    love.graphics.setFont(theme.fonts.small)
    love.graphics.setColor(theme:color("muted"))
    local phase = self.game.hunting and "追猎" or "常规"
    love.graphics.print("回合 " .. tostring(self.game.round) .. "  |  牌堆 " .. tostring(self.game.deck:remaining()) .. "  |  弃牌 " .. tostring(#self.game.deck.discard) .. "  |  " .. phase, 24, 18)

    love.graphics.setColor(theme:color("ghost"))
    love.graphics.printf(self.game.lastMessage, width * 0.5 - 330, 18, 660, "center")
end

function Table:drawPlayers(theme, width, height)
    local positions = {
        { x = width * 0.5 - 130, y = height - 214, w = 260, h = 64 },
        { x = 26, y = height * 0.5 - 72, w = 236, h = 64 },
        { x = width * 0.5 - 130, y = 66, w = 260, h = 64 },
        { x = width - 262, y = height * 0.5 - 72, w = 236, h = 64 }
    }

    local i
    for i = 1, #self.game.players do
        local player = self.game.players[i]
        local pos = positions[i]
        love.graphics.setColor(theme:color("panel"))
        love.graphics.rectangle("fill", pos.x, pos.y, pos.w, pos.h, theme.radius, theme.radius)
        love.graphics.setLineWidth(i == self.game.currentPlayer and 4 or 2)
        if i == self.game.currentPlayer then
            love.graphics.setColor(theme:color("gold"))
        else
            love.graphics.setColor(theme:color("tableEdge"))
        end
        love.graphics.rectangle("line", pos.x, pos.y, pos.w, pos.h, theme.radius, theme.radius)

        love.graphics.setFont(theme.fonts.body)
        if player.eliminated then
            love.graphics.setColor(theme:color("muted"))
        else
            love.graphics.setColor(theme:color("text"))
        end
        love.graphics.print(player.name, pos.x + 14, pos.y + 10)

        love.graphics.setFont(theme.fonts.small)
        love.graphics.setColor(theme:color("muted"))
        love.graphics.print("分数 " .. tostring(player.score) .. "  手牌 " .. tostring(#player.hand), pos.x + 14, pos.y + 38)

        if i == self.game.dealer then
            love.graphics.setColor(theme:color("gold"))
            love.graphics.print("庄家", pos.x + pos.w - 74, pos.y + 12)
        end

        if player.lastAction ~= "" then
            love.graphics.setColor(theme:color("ghost"))
            love.graphics.print(player.lastAction, pos.x + pos.w - 82, pos.y + 38)
        end
    end
end

function Table:drawCenter(theme, width, height)
    local centerX = width * 0.5
    local centerY = height * 0.45
    Components.drawGhostCard(theme, centerX - 45, centerY - 150, 90, 120, "开启")

    love.graphics.setFont(theme.fonts.small)
    love.graphics.setColor(theme:color("muted"))
    love.graphics.printf("首个可玩版本暂未启用鬼牌槽", centerX - 190, centerY - 22, 380, "center")

    if self.game.currentBest then
        local cards = self.game.currentBest.cards
        local startX = centerX - (#cards * (CARD_W + 8) - 8) * 0.5
        local i
        for i = 1, #cards do
            CardView.draw(theme, cards[i], startX + (i - 1) * (CARD_W + 8), centerY + 8, CARD_W, CARD_H)
        end
        love.graphics.setFont(theme.fonts.body)
        love.graphics.setColor(theme:color("gold"))
        love.graphics.printf(self.game.currentBest.eval.label .. " - " .. self.game.players[self.game.currentBest.player].name, centerX - 260, centerY + CARD_H + 20, 520, "center")
    else
        love.graphics.setFont(theme.fonts.body)
        love.graphics.setColor(theme:color("gold"))
        love.graphics.printf("可打出任意合法牌型", centerX - 220, centerY + 24, 440, "center")
    end

    love.graphics.setFont(theme.fonts.small)
    love.graphics.setColor(theme:color("muted"))
    love.graphics.printf("跳过 " .. tostring(self.game.passCount) .. " / " .. tostring(math.max(1, #self.game.players - 1)), centerX - 120, centerY + 138, 240, "center")
end

function Table:drawHumanHand(theme, width, height)
    local hand = self.game.players[Tuning.humanPlayer].hand
    local gap = 10
    local totalW = #hand * CARD_W + math.max(0, #hand - 1) * gap
    local startX = math.max(24, width * 0.5 - totalW * 0.5)
    local y = height - CARD_H - 32
    self.cardRects = {}

    local i
    for i = 1, #hand do
        local x = startX + (i - 1) * (CARD_W + gap)
        local selected = self.selected[hand[i].id] == true
        CardView.draw(theme, hand[i], x, y, CARD_W, CARD_H, { selected = selected })
        self.cardRects[#self.cardRects + 1] = {
            card = hand[i],
            x = x,
            y = selected and y - 18 or y,
            w = CARD_W,
            h = CARD_H + (selected and 18 or 0)
        }
    end
end

function Table:drawControls(theme, width, height)
    local isHumanTurn = self.game.currentPlayer == Tuning.humanPlayer
    local i
    for i = 1, #self.buttons do
        self.buttons[i].enabled = isHumanTurn
        Components.button(theme, self.buttons[i])
    end

    love.graphics.setFont(theme.fonts.small)
    if isHumanTurn then
        love.graphics.setColor(theme:color("text"))
    else
        love.graphics.setColor(theme:color("muted"))
    end
    love.graphics.printf(self:selectedEvalText(), 24, height - 144, width - 360, "center")

    love.graphics.setColor(theme:color("muted"))
    love.graphics.printf(self.message, 24, height - 116, width - 360, "center")
end

function Table:mousepressed(x, y, button)
    if button ~= 1 or self.game.currentPlayer ~= Tuning.humanPlayer then
        return
    end

    local i
    for i = 1, #self.cardRects do
        local rect = self.cardRects[i]
        if CardView.hit(rect, x, y) then
            self.selected[rect.card.id] = not self.selected[rect.card.id]
            return
        end
    end

    for i = 1, #self.buttons do
        local uiButton = self.buttons[i]
        if Components.hitButton(uiButton, x, y) then
            if uiButton.id == "play" then
                self:playSelected()
            elseif uiButton.id == "pass" then
                local ok, reason = self.game:pass(Tuning.humanPlayer)
                if not ok then
                    self.message = reason or "不能跳过"
                else
                    self.selected = {}
                end
            end
            return
        end
    end
end

function Table:playSelected()
    local cards = self:selectedCards()
    local ok, reason = self.game:playCards(Tuning.humanPlayer, cards)
    if ok then
        self.selected = {}
        self.message = "已出牌。"
    else
        self.message = reason or "不能打出这些牌"
    end
end

function Table:keypressed(key)
    if key == "space" then
        self:playSelected()
    elseif key == "p" then
        local ok, reason = self.game:pass(Tuning.humanPlayer)
        if not ok then
            self.message = reason or "不能跳过"
        else
            self.selected = {}
        end
    elseif key == "r" then
        self:enter()
    end
end

return Table
