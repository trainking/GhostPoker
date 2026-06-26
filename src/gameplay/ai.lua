local Rules = require("src.gameplay.rules")
local Card = require("src.gameplay.card")

local Ai = {}

local function combinations(hand, size, startIndex, current, out)
    if #current == size then
        local combo = {}
        local i
        for i = 1, #current do
            combo[i] = current[i]
        end
        out[#out + 1] = combo
        return
    end

    local i
    for i = startIndex, #hand do
        current[#current + 1] = hand[i]
        combinations(hand, size, i + 1, current, out)
        current[#current] = nil
    end
end

local function comboCost(combo)
    local total = #combo * 100
    local i
    for i = 1, #combo do
        total = total + Card.sortValue(combo[i])
    end
    return total
end

function Ai.choosePlay(player, currentBest)
    local hand = player.hand
    local choices = {}
    local size
    for size = 1, math.min(5, #hand) do
        local combos = {}
        combinations(hand, size, 1, {}, combos)
        local i
        for i = 1, #combos do
            local ok, eval = Rules.canPlay(combos[i], currentBest)
            if ok then
                choices[#choices + 1] = {
                    cards = combos[i],
                    eval = eval,
                    cost = comboCost(combos[i])
                }
            end
        end
    end

    table.sort(choices, function(a, b)
        if a.eval.strength == b.eval.strength then
            return a.cost < b.cost
        end
        return a.eval.strength < b.eval.strength
    end)

    return choices[1]
end

return Ai
