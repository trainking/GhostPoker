local HandEval = require("src.gameplay.hand_eval")

local Rules = {}

local POWER_TYPES = {
    bomb = true,
    straight_flush = true,
    royal_flush = true,
    five_kind = true
}

function Rules.canPlay(cards, currentBest)
    local eval = HandEval.evaluate(cards)
    if not eval then
        return false, nil, "不是合法牌型"
    end

    if not currentBest then
        return true, eval
    end

    local currentEval = currentBest.eval
    if eval.type == currentEval.type then
        if HandEval.compare(eval, currentEval) > 0 then
            return true, eval
        end
        return false, eval, "必须大过当前牌型"
    end

    if POWER_TYPES[eval.type] and not POWER_TYPES[currentEval.type] then
        return true, eval
    end

    return false, eval, "必须同牌型压制，或打出强力牌型"
end

return Rules
