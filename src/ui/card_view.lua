local Card = require("src.gameplay.card")

local CardView = {}

local function suitColor(card, alpha)
    if card.red then
        return 0.80, 0.08, 0.13, alpha
    end

    return 0.08, 0.07, 0.08, alpha
end

local function setCardColor(r, g, b, alpha, disabled)
    if disabled then
        love.graphics.setColor(r, g, b, alpha * 0.45)
        return
    end

    love.graphics.setColor(r, g, b, alpha)
end

local function drawTextWithShadow(text, x, y, limit, align, r, g, b)
    love.graphics.setColor(0.10, 0.07, 0.08, 0.34)
    love.graphics.printf(text, x + 1, y + 1, limit, align)
    love.graphics.setColor(r, g, b, 1)
    love.graphics.printf(text, x, y, limit, align)
end

local function drawSuitIcon(card, cx, cy, size, alpha, disabled)
    local r, g, b = suitColor(card, alpha)
    setCardColor(r, g, b, alpha, disabled)

    local suit = card.suit
    if suit == "hearts" then
        love.graphics.circle("fill", cx - size * 0.20, cy - size * 0.15, size * 0.23)
        love.graphics.circle("fill", cx + size * 0.20, cy - size * 0.15, size * 0.23)
        love.graphics.polygon(
            "fill",
            cx - size * 0.43, cy - size * 0.06,
            cx + size * 0.43, cy - size * 0.06,
            cx, cy + size * 0.46
        )
    elseif suit == "diamonds" then
        love.graphics.polygon(
            "fill",
            cx, cy - size * 0.48,
            cx + size * 0.38, cy,
            cx, cy + size * 0.48,
            cx - size * 0.38, cy
        )
    elseif suit == "clubs" then
        love.graphics.circle("fill", cx, cy - size * 0.24, size * 0.22)
        love.graphics.circle("fill", cx - size * 0.24, cy + size * 0.02, size * 0.22)
        love.graphics.circle("fill", cx + size * 0.24, cy + size * 0.02, size * 0.22)
        love.graphics.rectangle("fill", cx - size * 0.07, cy + size * 0.10, size * 0.14, size * 0.42, 2, 2)
    else
        love.graphics.circle("fill", cx - size * 0.20, cy + size * 0.02, size * 0.23)
        love.graphics.circle("fill", cx + size * 0.20, cy + size * 0.02, size * 0.23)
        love.graphics.polygon(
            "fill",
            cx - size * 0.43, cy + size * 0.08,
            cx + size * 0.43, cy + size * 0.08,
            cx, cy - size * 0.48
        )
        love.graphics.rectangle("fill", cx - size * 0.07, cy + size * 0.10, size * 0.14, size * 0.42, 2, 2)
    end
end

local function drawCardBack(theme, x, y, w, h, radius, disabled)
    setCardColor(0.11, 0.08, 0.13, 1, disabled)
    love.graphics.rectangle("fill", x, y, w, h, radius, radius)

    love.graphics.setLineWidth(3)
    setCardColor(0.13, 0.86, 0.78, 1, disabled)
    love.graphics.rectangle("line", x + 5, y + 5, w - 10, h - 10, radius - 2, radius - 2)

    local step = math.max(8, w * 0.17)
    local i
    for i = -h, w, step do
        setCardColor(0.24, 0.16, 0.24, 0.55, disabled)
        love.graphics.line(x + i, y + h - 8, x + i + h, y + 8)
    end

    setCardColor(0.95, 0.68, 0.25, 0.95, disabled)
    love.graphics.circle("line", x + w * 0.5, y + h * 0.46, math.min(w, h) * 0.22)
    love.graphics.setFont(theme.fonts.small)
    love.graphics.printf("鬼牌", x + 6, y + h - 28, w - 12, "center")
end

function CardView.draw(theme, card, x, y, w, h, options)
    options = options or {}

    local selected = options.selected == true
    local disabled = options.disabled == true
    local faceDown = options.faceDown == true
    local radius = 8
    local alpha = disabled and 0.45 or 1

    if selected then
        y = y - 18
    end

    love.graphics.push("all")

    love.graphics.setColor(0.02, 0.015, 0.02, disabled and 0.24 or 0.48)
    love.graphics.rectangle("fill", x + 4, y + 5, w, h, radius, radius)

    if selected then
        love.graphics.setLineWidth(5)
        love.graphics.setColor(theme:color("ghost", 0.62))
        love.graphics.rectangle("line", x - 4, y - 4, w + 8, h + 8, radius + 4, radius + 4)
        love.graphics.setLineWidth(2)
        love.graphics.setColor(theme:color("gold", 0.80))
        love.graphics.rectangle("line", x - 1, y - 1, w + 2, h + 2, radius + 2, radius + 2)
    end

    setCardColor(0.98, 0.91, 0.73, 1, disabled)
    love.graphics.rectangle("fill", x, y, w, h, radius, radius)

    love.graphics.setLineWidth(4)
    setCardColor(0.12, 0.08, 0.08, 1, disabled)
    love.graphics.rectangle("line", x, y, w, h, radius, radius)

    love.graphics.setLineWidth(2)
    setCardColor(1.00, 0.78, 0.22, 0.88, disabled)
    love.graphics.rectangle("line", x + 5, y + 5, w - 10, h - 10, radius - 2, radius - 2)

    if faceDown then
        drawCardBack(theme, x + 8, y + 8, w - 16, h - 16, 5, disabled)
        love.graphics.pop()
        return
    end

    local r, g, b = suitColor(card, alpha)
    love.graphics.setFont(theme.fonts.body)
    love.graphics.setColor(0.16, 0.10, 0.09, disabled and 0.20 or 0.38)
    love.graphics.printf(card.rankLabel, x + 8, y + 6, w - 16, "left")
    setCardColor(r, g, b, alpha, disabled)
    love.graphics.printf(card.rankLabel, x + 7, y + 5, w - 14, "left")

    drawSuitIcon(card, x + 15, y + 33, math.min(w, h) * 0.28, alpha, disabled)

    setCardColor(0.18, 0.12, 0.12, 0.12, disabled)
    love.graphics.rectangle("fill", x + 11, y + h * 0.49, w - 22, h * 0.23, 6, 6)
    drawSuitIcon(card, x + w * 0.5, y + h * 0.58, math.min(w, h) * 0.34, alpha, disabled)

    love.graphics.setFont(theme.fonts.body)
    if disabled then
        setCardColor(r, g, b, alpha, true)
        love.graphics.printf(Card.display(card), x, y + h - 28, w, "center")
    else
        drawTextWithShadow(Card.display(card), x, y + h - 28, w, "center", r, g, b)
    end

    love.graphics.pop()
end

function CardView.hit(rect, x, y)
    return x >= rect.x and x <= rect.x + rect.w and y >= rect.y and y <= rect.y + rect.h
end

return CardView
