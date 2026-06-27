local Card = require("src.gameplay.card")

local CardView = {}

local function setThemeColor(theme, name, alpha, disabled)
    if disabled then
        love.graphics.setColor(theme:color(name, (alpha or 1) * 0.42))
        return
    end

    love.graphics.setColor(theme:color(name, alpha))
end

local function setColor(r, g, b, alpha, disabled)
    if disabled then
        love.graphics.setColor(r, g, b, (alpha or 1) * 0.42)
        return
    end

    love.graphics.setColor(r, g, b, alpha or 1)
end

local function suitColorName(card)
    if card.suit == "hearts" then
        return "red"
    elseif card.suit == "diamonds" then
        return "orange"
    elseif card.suit == "clubs" then
        return "green"
    end

    return "blue"
end

local function suitColor(theme, card, alpha, disabled)
    local name = suitColorName(card)
    local r, g, b = theme:color(name, alpha or 1)
    if disabled then
        return r, g, b, (alpha or 1) * 0.42
    end
    return r, g, b, alpha or 1
end

local function drawTextWithShadow(theme, text, x, y, limit, align, colorName, disabled)
    love.graphics.setColor(theme:color("bg_deep", disabled and 0.22 or 0.55))
    love.graphics.printf(text, x + 1, y + 1, limit, align)
    setThemeColor(theme, colorName, 1, disabled)
    love.graphics.printf(text, x, y, limit, align)
end

local function drawSuitIcon(theme, card, cx, cy, size, disabled)
    local r, g, b, a = suitColor(theme, card, 1, disabled)
    setColor(r, g, b, a, false)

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
    setThemeColor(theme, "bg_elevated", 1, disabled)
    love.graphics.rectangle("fill", x, y, w, h, radius, radius)

    love.graphics.setLineWidth(3)
    setThemeColor(theme, "cyan", 1, disabled)
    love.graphics.rectangle("line", x + 5, y + 5, w - 10, h - 10, radius - 2, radius - 2)

    local step = math.max(8, w * 0.17)
    local i
    for i = -h, w, step do
        setThemeColor(theme, "purple", 0.34, disabled)
        love.graphics.line(x + i, y + h - 8, x + i + h, y + 8)
    end

    setThemeColor(theme, "gold", 0.90, disabled)
    love.graphics.circle("line", x + w * 0.5, y + h * 0.43, math.min(w, h) * 0.22)
    love.graphics.setFont(theme:font("small"))
    drawTextWithShadow(theme, "鬼牌", x + 6, y + h - 29, w - 12, "center", "text_primary", disabled)
end

function CardView.draw(theme, card, x, y, w, h, options)
    options = options or {}

    local selected = options.selected == true
    local disabled = options.disabled == true
    local faceDown = options.faceDown == true
    local radius = theme.cardRadius or 6

    if selected then
        y = y - 14
    end

    love.graphics.push("all")

    love.graphics.setColor(theme:color("bg_deep", disabled and 0.22 or 0.54))
    love.graphics.rectangle("fill", x + 4, y + 5, w, h, radius, radius)

    if selected then
        love.graphics.setLineWidth(4)
        love.graphics.setColor(theme:color("cyan", 0.50))
        love.graphics.rectangle("line", x - 5, y - 5, w + 10, h + 10, radius + 5, radius + 5)
        love.graphics.setLineWidth(2)
        love.graphics.setColor(theme:color("gold", 0.95))
        love.graphics.rectangle("line", x - 2, y - 2, w + 4, h + 4, radius + 2, radius + 2)
    end

    setColor(0.925, 0.875, 0.745, 1, disabled)
    love.graphics.rectangle("fill", x, y, w, h, radius, radius)

    love.graphics.setLineWidth(3)
    setThemeColor(theme, "bg_deep", 0.95, disabled)
    love.graphics.rectangle("line", x, y, w, h, radius, radius)

    love.graphics.setLineWidth(1)
    setThemeColor(theme, "gold", 0.85, disabled)
    love.graphics.rectangle("line", x + 5, y + 5, w - 10, h - 10, math.max(1, radius - 2), math.max(1, radius - 2))

    if faceDown then
        drawCardBack(theme, x + 8, y + 8, w - 16, h - 16, 4, disabled)
        love.graphics.pop()
        return
    end

    local colorName = suitColorName(card)
    love.graphics.setFont(theme:font("body"))
    drawTextWithShadow(theme, card.rankLabel, x + 7, y + 5, w - 14, "left", colorName, disabled)
    drawSuitIcon(theme, card, x + 16, y + 33, math.min(w, h) * 0.25, disabled)

    setThemeColor(theme, "bg_panel", 0.11, disabled)
    love.graphics.rectangle("fill", x + 11, y + h * 0.47, w - 22, h * 0.25, 4, 4)
    drawSuitIcon(theme, card, x + w * 0.5, y + h * 0.59, math.min(w, h) * 0.35, disabled)

    love.graphics.setFont(theme:font("small"))
    drawTextWithShadow(theme, Card.display(card), x + 4, y + h - 26, w - 8, "center", colorName, disabled)

    if disabled then
        setThemeColor(theme, "bg_deep", 0.48, false)
        love.graphics.rectangle("fill", x, y, w, h, radius, radius)
    end

    love.graphics.pop()
end

function CardView.hit(rect, x, y)
    return x >= rect.x and x <= rect.x + rect.w and y >= rect.y and y <= rect.y + rect.h
end

return CardView
