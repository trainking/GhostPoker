local Card = require("src.gameplay.card")

local HandEval = {}

local TYPES = {
    single = { label = "单张", multiplier = 1, strength = 1 },
    pair = { label = "对子", multiplier = 2, strength = 2 },
    triple = { label = "三条", multiplier = 3, strength = 3 },
    straight = { label = "顺子", multiplier = 4, strength = 4 },
    flush = { label = "同花", multiplier = 4, strength = 5 },
    full_house = { label = "葫芦", multiplier = 5, strength = 6 },
    bomb = { label = "炸弹", multiplier = 8, strength = 7 },
    straight_flush = { label = "同花顺", multiplier = 12, strength = 8 },
    royal_flush = { label = "皇家同花顺", multiplier = 20, strength = 9 },
    five_kind = { label = "五同", multiplier = 30, strength = 10 }
}

local function cloneAndSort(cards)
    local out = {}
    local i
    for i = 1, #cards do
        out[i] = cards[i]
    end
    Card.sortHand(out)
    return out
end

local function rankCounts(cards)
    local counts = {}
    local i
    for i = 1, #cards do
        local rank = cards[i].rank
        counts[rank] = (counts[rank] or 0) + 1
    end
    return counts
end

local function isFlush(cards)
    local suit = cards[1].suit
    local i
    for i = 2, #cards do
        if cards[i].suit ~= suit then
            return false
        end
    end
    return true
end

local function straightHigh(cards)
    local ranks = {}
    local i
    for i = 1, #cards do
        ranks[#ranks + 1] = cards[i].rank
    end
    table.sort(ranks)

    for i = 2, #ranks do
        if ranks[i] == ranks[i - 1] then
            return nil
        end
    end

    if ranks[1] == 2 and ranks[2] == 3 and ranks[3] == 4 and ranks[4] == 5 and ranks[5] == 14 then
        return 5
    end

    for i = 2, #ranks do
        if ranks[i] ~= ranks[i - 1] + 1 then
            return nil
        end
    end

    return ranks[#ranks]
end

local function highRanks(cards)
    local ranks = {}
    local i
    for i = 1, #cards do
        ranks[#ranks + 1] = cards[i].rank
    end
    table.sort(ranks, function(a, b) return a > b end)
    return ranks
end

local function makeResult(typeId, compare, cards)
    local meta = TYPES[typeId]
    return {
        type = typeId,
        label = meta.label,
        multiplier = meta.multiplier,
        strength = meta.strength,
        compare = compare,
        cards = cards
    }
end

function HandEval.evaluate(cards)
    if #cards < 1 or #cards > 5 then
        return nil
    end

    local sorted = cloneAndSort(cards)
    local count = #sorted
    local counts = rankCounts(sorted)

    if count == 1 then
        return makeResult("single", { sorted[1].rank }, sorted)
    end

    if count == 2 then
        if sorted[1].rank == sorted[2].rank then
            return makeResult("pair", { sorted[1].rank }, sorted)
        end
        return nil
    end

    if count == 3 then
        if sorted[1].rank == sorted[3].rank then
            return makeResult("triple", { sorted[1].rank }, sorted)
        end
        return nil
    end

    if count == 4 then
        local rank
        for rank in pairs(counts) do
            if counts[rank] == 4 then
                return makeResult("bomb", { rank }, sorted)
            end
        end
        return nil
    end

    local flush = isFlush(sorted)
    local highStraight = straightHigh(sorted)
    local ranksDesc = highRanks(sorted)

    if highStraight and flush and highStraight == 14 then
        return makeResult("royal_flush", { 14 }, sorted)
    end

    if highStraight and flush then
        return makeResult("straight_flush", { highStraight }, sorted)
    end

    local tripleRank = nil
    local pairRank = nil
    local fiveRank = nil
    local rank
    for rank in pairs(counts) do
        if counts[rank] == 5 then
            fiveRank = rank
        elseif counts[rank] == 3 then
            tripleRank = rank
        elseif counts[rank] == 2 then
            pairRank = rank
        end
    end

    if fiveRank then
        return makeResult("five_kind", { fiveRank }, sorted)
    end

    if tripleRank and pairRank then
        return makeResult("full_house", { tripleRank, pairRank }, sorted)
    end

    if flush then
        return makeResult("flush", ranksDesc, sorted)
    end

    if highStraight then
        return makeResult("straight", { highStraight }, sorted)
    end

    return nil
end

function HandEval.compare(a, b)
    local i
    for i = 1, math.max(#a.compare, #b.compare) do
        local av = a.compare[i] or 0
        local bv = b.compare[i] or 0
        if av > bv then
            return 1
        elseif av < bv then
            return -1
        end
    end
    return 0
end

function HandEval.typeMeta(typeId)
    return TYPES[typeId]
end

return HandEval
