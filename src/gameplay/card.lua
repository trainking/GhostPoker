local Card = {}

Card.ranks = {
    { value = 2, label = "2" },
    { value = 3, label = "3" },
    { value = 4, label = "4" },
    { value = 5, label = "5" },
    { value = 6, label = "6" },
    { value = 7, label = "7" },
    { value = 8, label = "8" },
    { value = 9, label = "9" },
    { value = 10, label = "10" },
    { value = 11, label = "J" },
    { value = 12, label = "Q" },
    { value = 13, label = "K" },
    { value = 14, label = "A" }
}

Card.suits = {
    { id = "spades", label = "黑", red = false },
    { id = "hearts", label = "红", red = true },
    { id = "diamonds", label = "方", red = true },
    { id = "clubs", label = "梅", red = false }
}

function Card.display(card)
    if card.kind == "ghost" then
        return card.name or "鬼牌"
    end

    return card.rankLabel .. card.suitLabel
end

function Card.sortValue(card)
    return card.rank * 10 + (card.suitIndex or 0)
end

function Card.sortHand(hand)
    table.sort(hand, function(a, b)
        if a.rank == b.rank then
            return (a.suitIndex or 0) < (b.suitIndex or 0)
        end

        return a.rank < b.rank
    end)
end

return Card
