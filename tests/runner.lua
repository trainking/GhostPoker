local HandEval = require("src.gameplay.hand_eval")
local Rules = require("src.gameplay.rules")
local GameState = require("src.gameplay.game_state")

local Runner = {}

local function card(id, rank, suit, suitIndex)
    local labels = {
        [11] = "J",
        [12] = "Q",
        [13] = "K",
        [14] = "A"
    }

    return {
        id = id,
        kind = "normal",
        rank = rank,
        rankLabel = labels[rank] or tostring(rank),
        suit = suit,
        suitLabel = string.sub(suit, 1, 1),
        suitIndex = suitIndex or 1,
        red = suit == "hearts" or suit == "diamonds"
    }
end

local function assertEqual(failures, actual, expected, label)
    if actual ~= expected then
        failures[#failures + 1] = label .. ": expected " .. tostring(expected) .. ", got " .. tostring(actual)
    end
end

local function assertTrue(failures, value, label)
    if not value then
        failures[#failures + 1] = label
    end
end

function Runner.run()
    local failures = {}
    local pairEval = HandEval.evaluate({
        card(1, 9, "spades", 1),
        card(2, 9, "hearts", 2)
    })
    assertEqual(failures, pairEval and pairEval.type, "pair", "pair evaluates")

    local lowStraight = HandEval.evaluate({
        card(3, 14, "spades", 1),
        card(4, 2, "hearts", 2),
        card(5, 3, "diamonds", 3),
        card(6, 4, "clubs", 4),
        card(7, 5, "spades", 1)
    })
    assertEqual(failures, lowStraight and lowStraight.type, "straight", "A2345 evaluates as straight")
    assertEqual(failures, lowStraight and lowStraight.compare[1], 5, "A2345 compares as 5-high")

    local current = {
        eval = pairEval
    }
    local okSame = Rules.canPlay({
        card(8, 10, "spades", 1),
        card(9, 10, "hearts", 2)
    }, current)
    assertTrue(failures, okSame, "higher pair can beat pair")

    local okMismatch = Rules.canPlay({
        card(10, 11, "spades", 1)
    }, current)
    assertTrue(failures, not okMismatch, "single cannot beat pair")

    local state = GameState.new()
    assertEqual(failures, #state.players, 4, "game creates four players")
    assertEqual(failures, #state.players[1].hand, 7, "player starts with seven cards")
    assertTrue(failures, state.deck:remaining() > 0, "deck has remaining cards")

    return failures
end

return Runner
