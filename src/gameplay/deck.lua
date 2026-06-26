local Card = require("src.gameplay.card")

local Deck = {}

local function shuffle(cards)
    local i
    for i = #cards, 2, -1 do
        local j = love.math.random(i)
        cards[i], cards[j] = cards[j], cards[i]
    end
end

function Deck.new()
    local deck = {
        cards = {},
        discard = {},
        nextId = 1
    }

    local copy
    for copy = 1, 2 do
        local r
        for r = 1, #Card.ranks do
            local s
            for s = 1, #Card.suits do
                local rank = Card.ranks[r]
                local suit = Card.suits[s]
                deck.cards[#deck.cards + 1] = {
                    id = deck.nextId,
                    kind = "normal",
                    rank = rank.value,
                    rankLabel = rank.label,
                    suit = suit.id,
                    suitLabel = suit.label,
                    suitIndex = s,
                    red = suit.red,
                    copy = copy
                }
                deck.nextId = deck.nextId + 1
            end
        end
    end

    shuffle(deck.cards)
    return setmetatable(deck, { __index = Deck })
end

function Deck:draw()
    if #self.cards == 0 then
        return nil
    end

    return table.remove(self.cards)
end

function Deck:discardCards(cards)
    local i
    for i = 1, #cards do
        self.discard[#self.discard + 1] = cards[i]
    end
end

function Deck:remaining()
    return #self.cards
end

return Deck
