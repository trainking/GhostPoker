local GameState = require("src.gameplay.game_state")
local Rules = require("src.gameplay.rules")
local HandEval = require("src.gameplay.hand_eval")
local Tuning = require("src.data.tuning")
local Components = require("src.ui.components")
local CardView = require("src.ui.card_view")

local Table = {}

local CARD_W = 62
local CARD_H = 88

function Table.new(context)
    local scene = {
        context = context,
        game = nil,
        selected = {},
        cardRects = {},
        buttons = {},
        aiTimer = 0,
        message = "",
        time = 0
    }

    return setmetatable(scene, { __index = Table })
end

function Table:enter()
    self.game = GameState.new()
    self.selected = {}
    self.aiTimer = 0
    self.time = 0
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
            x = width - 316,
            y = height - 70,
            w = 136,
            h = 50,
            variant = "primary"
        },
        {
            id = "pass",
            label = "跳过",
            x = width - 164,
            y = height - 70,
            w = 136,
            h = 50,
            variant = "secondary"
        }
    }
end

function Table:update(dt)
    self.time = self.time + dt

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
            return eval.label .. "  ×" .. tostring(eval.multiplier)
        end
        return eval.label .. "  " .. tostring(reason)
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

    Components.background(theme, width, height, self.time)
    self:drawHud(theme, width, height)
    self:drawPlayers(theme, width, height)
    self:drawCenter(theme, width, height)
    self:drawHumanHand(theme, width, height)
    self:drawControls(theme, width, height)
end

function Table:drawHud(theme, width, height)
    local phase = self.game.hunting and "追猎" or "常规"
    local current = self.game.players[self.game.currentPlayer]
    local currentName = current and current.name or "未知"

    Components.panel(theme, 20, 16, width - 40, 70, {
        fill = "bg_panel",
        border = "blue",
        glow = "cyan"
    })

    love.graphics.setFont(theme:font("small"))
    love.graphics.setColor(theme:color("text_secondary"))
    love.graphics.print("回合 " .. tostring(self.game.round) .. " / " .. phase, 38, 28)
    love.graphics.print("牌堆 " .. tostring(self.game.deck:remaining()) .. "   弃牌 " .. tostring(#self.game.deck.discard), 38, 56)

    love.graphics.setFont(theme:font("body"))
    love.graphics.setColor(theme:color("gold"))
    love.graphics.printf("当前行动: " .. currentName, width * 0.5 - 220, 26, 440, "center")

    love.graphics.setFont(theme:font("small"))
    love.graphics.setColor(theme:color("cyan"))
    love.graphics.printf(self.game.lastMessage or "", width - 480, 54, 440, "right")
end

function Table:drawPlayers(theme, width, height)
    local bottomY = height - CARD_H - 202
    local positions = {
        { x = width * 0.5 - 150, y = bottomY, w = 300, h = 68 },
        { x = 24, y = height * 0.50 - 42, w = 252, h = 74 },
        { x = width * 0.5 - 150, y = 104, w = 300, h = 68 },
        { x = width - 276, y = height * 0.50 - 42, w = 252, h = 74 }
    }

    local i
    for i = 1, #self.game.players do
        local player = self.game.players[i]
        local pos = positions[i]
        local active = i == self.game.currentPlayer
        local border = active and "gold" or "blue_dark"
        local glow = active and "gold" or nil

        Components.panel(theme, pos.x, pos.y, pos.w, pos.h, {
            fill = active and "bg_elevated" or "bg_panel",
            border = border,
            glow = glow,
            borderAlpha = active and 0.96 or 0.60
        })

        love.graphics.setFont(theme:font("body"))
        love.graphics.setColor(theme:color(player.eliminated and "text_dim" or "text_primary"))
        love.graphics.print(player.name, pos.x + 14, pos.y + 10)

        love.graphics.setFont(theme:font("small"))
        love.graphics.setColor(theme:color("text_secondary"))
        love.graphics.print("分数", pos.x + 14, pos.y + 40)
        love.graphics.setColor(theme:color("gold"))
        love.graphics.print(tostring(player.score), pos.x + 58, pos.y + 40)

        love.graphics.setColor(theme:color("blue"))
        love.graphics.print("手牌 " .. tostring(#player.hand), pos.x + 128, pos.y + 40)

        if i == self.game.dealer then
            love.graphics.setColor(theme:color("neon_pink"))
            love.graphics.print("庄家", pos.x + pos.w - 58, pos.y + 12)
        end

        if player.lastAction ~= "" then
            love.graphics.setColor(theme:color("cyan"))
            love.graphics.printf(player.lastAction, pos.x + pos.w - 126, pos.y + 42, 110, "right")
        end
    end
end

function Table:drawCenter(theme, width, height)
    local centerX = width * 0.5
    local panelW = math.min(640, width - 360)
    local panelH = 210
    local panelX = centerX - panelW * 0.5
    local panelY = height * 0.39 - 72

    Components.panel(theme, panelX, panelY, panelW, panelH, {
        title = "当前牌面",
        fill = "bg_panel",
        border = "purple",
        glow = "purple"
    })

    Components.drawGhostCard(theme, panelX + 20, panelY + 48, 78, 112, "鬼牌", {
        border = "cyan",
        edition = "LOCK"
    })

    love.graphics.setFont(theme:font("small"))
    love.graphics.setColor(theme:color("text_secondary"))
    love.graphics.printf("鬼牌槽将在后续版本启用", panelX + 12, panelY + 166, 96, "center")

    local playAreaX = panelX + 126
    local playAreaW = panelW - 150

    if self.game.currentBest then
        local cards = self.game.currentBest.cards
        local gap = 8
        local totalW = #cards * CARD_W + math.max(0, #cards - 1) * gap
        local startX = playAreaX + playAreaW * 0.5 - totalW * 0.5
        local cardY = panelY + 56
        local i
        for i = 1, #cards do
            CardView.draw(theme, cards[i], startX + (i - 1) * (CARD_W + gap), cardY, CARD_W, CARD_H)
        end

        love.graphics.setFont(theme:font("body"))
        love.graphics.setColor(theme:color("gold"))
        love.graphics.printf(self.game.currentBest.eval.label .. "  /  " .. self.game.players[self.game.currentBest.player].name,
            playAreaX, panelY + 156, playAreaW, "center")
    else
        love.graphics.setFont(theme:font("subtitle"))
        love.graphics.setColor(theme:color("gold"))
        love.graphics.printf("任意合法牌型均可开局", playAreaX, panelY + 78, playAreaW, "center")
        love.graphics.setFont(theme:font("small"))
        love.graphics.setColor(theme:color("text_secondary"))
        love.graphics.printf("选择手牌后，出牌区会显示当前压制目标。", playAreaX, panelY + 118, playAreaW, "center")
    end

    Components.statPill(theme, panelX + panelW - 138, panelY + 18, 112, 52, "跳过", tostring(self.game.passCount) .. " / " .. tostring(math.max(1, #self.game.players - 1)), "red")
end

function Table:drawHumanHand(theme, width, height)
    local hand = self.game.players[Tuning.humanPlayer].hand
    local panelX = 24
    local panelY = height - CARD_H - 124
    local panelW = width - 48
    local panelH = CARD_H + 36
    local gap = 10

    if #hand > 1 then
        gap = math.min(10, math.max(4, (panelW - 42 - #hand * CARD_W) / (#hand - 1)))
    end

    local totalW = #hand * CARD_W + math.max(0, #hand - 1) * gap
    local startX = panelX + panelW * 0.5 - totalW * 0.5
    local y = panelY + 22
    self.cardRects = {}

    Components.panel(theme, panelX, panelY, panelW, panelH, {
        title = "你的手牌",
        fill = "bg_panel",
        border = "blue",
        glow = "cyan"
    })

    local i
    for i = 1, #hand do
        local x = startX + (i - 1) * (CARD_W + gap)
        local selected = self.selected[hand[i].id] == true
        CardView.draw(theme, hand[i], x, y, CARD_W, CARD_H, { selected = selected })
        self.cardRects[#self.cardRects + 1] = {
            card = hand[i],
            x = x,
            y = selected and y - 14 or y,
            w = CARD_W,
            h = CARD_H + (selected and 14 or 0)
        }
    end
end

function Table:drawControls(theme, width, height)
    local isHumanTurn = self.game.currentPlayer == Tuning.humanPlayer
    local panelX = 24
    local panelY = height - 74
    local panelW = width - 370

    Components.panel(theme, panelX, panelY, panelW, 54, {
        fill = "bg_elevated",
        border = isHumanTurn and "gold" or "blue_dark",
        borderAlpha = isHumanTurn and 0.90 or 0.55
    })

    love.graphics.setFont(theme:font("body"))
    love.graphics.setColor(theme:color(isHumanTurn and "gold" or "text_secondary"))
    love.graphics.printf(self:selectedEvalText(), panelX + 14, panelY + 8, panelW - 28, "left")

    love.graphics.setFont(theme:font("small"))
    love.graphics.setColor(theme:color("text_secondary"))
    love.graphics.printf(self.message, panelX + 14, panelY + 33, panelW - 28, "left")

    local i
    for i = 1, #self.buttons do
        self.buttons[i].enabled = isHumanTurn
        Components.button(theme, self.buttons[i])
    end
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
