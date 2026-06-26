local Card = require("src.gameplay.card")

local CardView = {}

function CardView.draw(theme, card, x, y, w, h, options)
    options = options or {}

    local selected = options.selected == true
    local disabled = options.disabled == true
    local faceDown = options.faceDown == true
    local radius = 7

    if selected then
        y = y - 18
    end

    love.graphics.setColor(0.94, 0.90, 0.80, disabled and 0.45 or 1)
    love.graphics.rectangle("fill", x, y, w, h, radius, radius)

    love.graphics.setLineWidth(selected and 4 or 2)
    if selected then
        love.graphics.setColor(theme:color("ghost"))
    else
        love.graphics.setColor(0.12, 0.09, 0.09, disabled and 0.5 or 1)
    end
    love.graphics.rectangle("line", x, y, w, h, radius, radius)

    if faceDown then
        love.graphics.setColor(0.13, 0.10, 0.13, 1)
        love.graphics.rectangle("fill", x + 8, y + 8, w - 16, h - 16, 5, 5)
        love.graphics.setColor(theme:color("ghost"))
        love.graphics.circle("line", x + w * 0.5, y + h * 0.5, math.min(w, h) * 0.22)
        return
    end

    local colorName = card.red and "red" or "black"
    love.graphics.setFont(theme.fonts.body)
    love.graphics.setColor(theme:color(colorName))
    love.graphics.printf(card.rankLabel, x + 6, y + 7, w - 12, "left")

    love.graphics.setFont(theme.fonts.small)
    love.graphics.printf(card.suitLabel, x + 6, y + 32, w - 12, "left")

    love.graphics.setFont(theme.fonts.body)
    love.graphics.printf(Card.display(card), x, y + h * 0.5 - 11, w, "center")
end

function CardView.hit(rect, x, y)
    return x >= rect.x and x <= rect.x + rect.w and y >= rect.y and y <= rect.y + rect.h
end

return CardView
