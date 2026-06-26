local Tuning = require("src.data.tuning")
local Deck = require("src.gameplay.deck")
local Card = require("src.gameplay.card")
local Rules = require("src.gameplay.rules")
local Ai = require("src.gameplay.ai")

local GameState = {}

local function playerName(index)
    return "玩家 " .. string.char(64 + index)
end

local function removeCards(hand, cards)
    local remove = {}

    local i
    for i = 1, #cards do
        remove[cards[i].id] = true
    end

    for i = #hand, 1, -1 do
        if remove[hand[i].id] then
            table.remove(hand, i)
        end
    end
end

local function activeCount(players)
    local count = 0
    local i
    for i = 1, #players do
        if not players[i].eliminated then
            count = count + 1
        end
    end
    return count
end

function GameState.new()
    local state = {
        players = {},
        deck = Deck.new(),
        baseScore = Tuning.baseScore,
        dealer = love.math.random(Tuning.playerCount),
        currentPlayer = 1,
        currentBest = nil,
        passCount = 0,
        round = 1,
        hunting = false,
        gameOver = false,
        winner = nil,
        winReason = nil,
        log = {},
        lastMessage = "",
        stats = {
            highestScoreGain = 0,
            biggestHand = "无"
        }
    }

    setmetatable(state, { __index = GameState })

    local i
    for i = 1, Tuning.playerCount do
        state.players[i] = {
            id = i,
            name = playerName(i),
            isHuman = i == Tuning.humanPlayer,
            score = Tuning.startingScore,
            hand = {},
            drawnThisRound = false,
            huntTicks = 0,
            eliminated = false,
            lastAction = ""
        }
    end

    state.currentPlayer = state.dealer

    for i = 1, Tuning.startingHandSize do
        local p
        for p = 1, #state.players do
            state:drawCardFor(p)
        end
    end

    for i = 1, #state.players do
        Card.sortHand(state.players[i].hand)
    end

    state:addLog(state.players[state.dealer].name .. " 是庄家。")
    return state
end

function GameState:addLog(message)
    self.lastMessage = message
    self.log[#self.log + 1] = message
    while #self.log > 6 do
        table.remove(self.log, 1)
    end
end

function GameState:drawCardFor(playerIndex)
    local card = self.deck:draw()
    if not card then
        self.hunting = true
        return false
    end

    local player = self.players[playerIndex]
    player.hand[#player.hand + 1] = card
    Card.sortHand(player.hand)
    return true
end

function GameState:prepareAction(player)
    if player.drawnThisRound or player.eliminated or self.gameOver then
        return
    end

    player.drawnThisRound = true

    if self.hunting then
        self:applyHuntPenalty(player)
        return
    end

    if not self:drawCardFor(player.id) then
        self:addLog("牌堆已空。追猎开始。")
        self:applyHuntPenalty(player)
    end
end

function GameState:applyHuntPenalty(player)
    player.huntTicks = player.huntTicks + 1
    local penalty = self.baseScore ^ player.huntTicks
    player.score = player.score - penalty
    player.lastAction = "-" .. tostring(penalty)
    self:addLog(player.name .. " 在追猎中失去 " .. penalty .. " 分。")

    if player.score <= 0 then
        player.eliminated = true
        self.deck:discardCards(player.hand)
        player.hand = {}
        self:addLog(player.name .. " 被淘汰。")
        self:checkSurvivorWin()
    end
end

function GameState:checkSurvivorWin()
    if activeCount(self.players) ~= 1 then
        return
    end

    local i
    for i = 1, #self.players do
        if not self.players[i].eliminated then
            self.gameOver = true
            self.winner = i
            self.winReason = "最后幸存"
            return
        end
    end
end

function GameState:playCards(playerIndex, cards)
    local player = self.players[playerIndex]
    self:prepareAction(player)
    if self.gameOver or player.eliminated then
        return false, "玩家无法行动"
    end

    local ok, eval, reason = Rules.canPlay(cards, self.currentBest)
    if not ok then
        return false, reason or "非法出牌"
    end

    removeCards(player.hand, cards)
    self.deck:discardCards(cards)
    self.currentBest = {
        player = playerIndex,
        eval = eval,
        cards = cards
    }
    self.passCount = 0
    player.lastAction = eval.label
    self:addLog(player.name .. " 打出 " .. eval.label .. "。")

    if #player.hand == 0 then
        self.gameOver = true
        self.winner = playerIndex
        self.winReason = "手牌出尽"
        return true
    end

    self:advanceTurn()
    return true
end

function GameState:pass(playerIndex)
    local player = self.players[playerIndex]
    self:prepareAction(player)
    if self.gameOver or player.eliminated then
        return false, "玩家无法行动"
    end

    if not self.currentBest then
        return false, "首家必须出牌"
    end

    self.passCount = self.passCount + 1
    player.lastAction = "跳过"
    self:addLog(player.name .. " 跳过。")

    if self.passCount >= activeCount(self.players) - 1 then
        self:endRound()
    else
        self:advanceTurn()
    end

    return true
end

function GameState:endRound()
    if not self.currentBest then
        self:advanceTurn()
        return
    end

    local winnerIndex = self.currentBest.player
    local gain = self.baseScore * self.currentBest.eval.multiplier
    local winner = self.players[winnerIndex]
    winner.score = winner.score + gain
    winner.lastAction = "+" .. tostring(gain)
    self.stats.highestScoreGain = math.max(self.stats.highestScoreGain, gain)
    self.stats.biggestHand = self.currentBest.eval.label
    self:addLog(winner.name .. " 赢得本轮 +" .. gain .. "。")

    self.round = self.round + 1
    self.dealer = winnerIndex
    self.currentPlayer = winnerIndex
    self.currentBest = nil
    self.passCount = 0

    local i
    for i = 1, #self.players do
        self.players[i].drawnThisRound = false
        self.players[i].lastAction = ""
    end
end

function GameState:advanceTurn()
    local nextPlayer = self.currentPlayer
    repeat
        nextPlayer = nextPlayer + 1
        if nextPlayer > #self.players then
            nextPlayer = 1
        end
    until not self.players[nextPlayer].eliminated

    self.currentPlayer = nextPlayer
end

function GameState:chooseAiPlay()
    local player = self.players[self.currentPlayer]
    return Ai.choosePlay(player, self.currentBest)
end

function GameState:aiAct()
    local choice = self:chooseAiPlay()
    if choice then
        return self:playCards(self.currentPlayer, choice.cards)
    end

    return self:pass(self.currentPlayer)
end

return GameState
