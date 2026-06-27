local Components = {}

local function pointInRect(px, py, rect)
    return px >= rect.x and px <= rect.x + rect.w and py >= rect.y and py <= rect.y + rect.h
end

local function setColor(theme, name, alpha)
    love.graphics.setColor(theme:color(name, alpha))
end

local function drawTextWithShadow(theme, text, font, x, y, limit, align, colorName, alpha)
    love.graphics.setFont(font)
    setColor(theme, "bg_deep", 0.72 * (alpha or 1))
    love.graphics.printf(text, x + 2, y + 2, limit, align)
    setColor(theme, colorName or "text_primary", alpha)
    love.graphics.printf(text, x, y, limit, align)
end

function Components.textShadow(theme, text, font, x, y, limit, align, colorName, alpha)
    drawTextWithShadow(theme, text, font, x, y, limit, align, colorName, alpha)
end

function Components.background(theme, width, height, time)
    time = time or 0

    love.graphics.push("all")
    setColor(theme, "bg_deep")
    love.graphics.rectangle("fill", 0, 0, width, height)

    local pulse = 0.06 + math.sin(time * 1.6) * 0.015
    setColor(theme, "bg_surface", 0.46)
    love.graphics.ellipse("fill", width * 0.5, height * 0.52, width * 0.41, height * 0.31)
    setColor(theme, "blue_dark", 0.60)
    love.graphics.setLineWidth(5)
    love.graphics.ellipse("line", width * 0.5, height * 0.52, width * 0.41, height * 0.31)
    setColor(theme, "cyan", 0.18 + pulse)
    love.graphics.setLineWidth(2)
    love.graphics.ellipse("line", width * 0.5, height * 0.52, width * 0.36, height * 0.26)

    local y
    for y = 0, height, 4 do
        setColor(theme, "text_primary", 0.018)
        love.graphics.rectangle("fill", 0, y, width, 1)
    end

    setColor(theme, "bg_deep", 0.32)
    love.graphics.rectangle("fill", 0, 0, width, 18)
    love.graphics.rectangle("fill", 0, height - 24, width, 24)
    love.graphics.pop()
end

function Components.panel(theme, x, y, w, h, options)
    options = options or {}
    local radius = options.radius or theme.radius
    local fill = options.fill or "bg_panel"
    local border = options.border or "blue_dark"
    local alpha = options.alpha or 0.94

    love.graphics.push("all")
    setColor(theme, "bg_deep", 0.55)
    love.graphics.rectangle("fill", x + 5, y + 6, w, h, radius, radius)

    setColor(theme, fill, alpha)
    love.graphics.rectangle("fill", x, y, w, h, radius, radius)

    love.graphics.setLineWidth(options.lineWidth or theme.lineWidth)
    setColor(theme, border, options.borderAlpha or 0.82)
    love.graphics.rectangle("line", x, y, w, h, radius, radius)

    if options.glow then
        love.graphics.setLineWidth(1)
        setColor(theme, options.glow, 0.28)
        love.graphics.rectangle("line", x - 3, y - 3, w + 6, h + 6, radius + 3, radius + 3)
    end

    setColor(theme, "text_primary", 0.06)
    love.graphics.rectangle("line", x + 4, y + 4, w - 8, h - 8, math.max(1, radius - 2), math.max(1, radius - 2))

    if options.title then
        local font = options.titleFont or theme:font("small")
        drawTextWithShadow(theme, options.title, font, x + 12, y + 8, w - 24, "left", options.titleColor or "gold")
    end

    love.graphics.pop()
end

function Components.button(theme, button)
    local mx, my = love.mouse.getPosition()
    local hovered = pointInRect(mx, my, button)
    local enabled = button.enabled ~= false
    local variant = button.variant or "primary"
    local fill = "bg_elevated"
    local border = "gold"
    local text = "text_primary"

    if variant == "secondary" then
        border = "blue"
    elseif variant == "danger" then
        border = "red"
    elseif variant == "ghost" then
        border = "cyan"
    end

    if not enabled then
        fill = "bg_panel"
        border = "text_dim"
        text = "text_dim"
    elseif hovered then
        fill = "bg_surface"
        if variant == "secondary" then
            border = "cyan"
        end
    end

    local lift = hovered and enabled and -2 or 0
    local x = button.x
    local y = button.y + lift
    local radius = button.radius or theme.radius

    love.graphics.push("all")
    setColor(theme, "bg_deep", 0.58)
    love.graphics.rectangle("fill", x + 4, y + 5, button.w, button.h, radius, radius)

    if hovered and enabled then
        love.graphics.setLineWidth(1)
        setColor(theme, border, 0.28)
        love.graphics.rectangle("line", x - 4, y - 4, button.w + 8, button.h + 8, radius + 4, radius + 4)
    end

    setColor(theme, fill, enabled and 0.96 or 0.72)
    love.graphics.rectangle("fill", x, y, button.w, button.h, radius, radius)
    love.graphics.setLineWidth(theme.lineWidth)
    setColor(theme, border, enabled and 0.95 or 0.55)
    love.graphics.rectangle("line", x, y, button.w, button.h, radius, radius)

    local font = button.font or theme:font("body")
    local textY = y + button.h * 0.5 - font:getHeight() * 0.5
    drawTextWithShadow(theme, button.label, font, x, textY, button.w, "center", text, enabled and 1 or 0.65)
    love.graphics.pop()

    return hovered and enabled
end

function Components.statPill(theme, x, y, w, h, label, value, colorName)
    love.graphics.push("all")
    Components.panel(theme, x, y, w, h, {
        fill = "bg_elevated",
        border = colorName or "blue",
        borderAlpha = 0.72,
        radius = 5
    })

    love.graphics.setFont(theme:font("small"))
    setColor(theme, "text_secondary")
    love.graphics.print(label, x + 10, y + 7)
    love.graphics.setFont(theme:font("body"))
    setColor(theme, colorName or "gold")
    love.graphics.printf(tostring(value), x + 10, y + h - theme:font("body"):getHeight() - 7, w - 20, "right")
    love.graphics.pop()
end

function Components.drawGhostCard(theme, x, y, w, h, label, options)
    options = options or {}
    local border = options.border or "cyan"
    local edition = options.edition or "HOLO"
    local radius = options.radius or theme.cardRadius

    love.graphics.push("all")
    setColor(theme, "bg_deep", 0.62)
    love.graphics.rectangle("fill", x + 5, y + 6, w, h, radius, radius)
    setColor(theme, "bg_elevated")
    love.graphics.rectangle("fill", x, y, w, h, radius, radius)

    love.graphics.setLineWidth(3)
    setColor(theme, border)
    love.graphics.rectangle("line", x, y, w, h, radius, radius)
    love.graphics.setLineWidth(1)
    setColor(theme, "gold", 0.72)
    love.graphics.rectangle("line", x + 5, y + 5, w - 10, h - 10, math.max(1, radius - 2), math.max(1, radius - 2))

    local artX = x + w * 0.18
    local artY = y + h * 0.16
    local artW = w * 0.64
    local artH = h * 0.44
    setColor(theme, "bg_deep", 0.52)
    love.graphics.rectangle("fill", artX, artY, artW, artH, 4, 4)
    setColor(theme, "neon_pink", 0.30)
    love.graphics.circle("line", x + w * 0.50, y + h * 0.38, math.min(w, h) * 0.18)
    setColor(theme, "cyan", 0.30)
    love.graphics.circle("line", x + w * 0.50, y + h * 0.38, math.min(w, h) * 0.27)

    setColor(theme, "text_primary", 0.09)
    love.graphics.line(x + 10, y + h * 0.66, x + w - 10, y + h * 0.66)

    drawTextWithShadow(theme, label or "鬼牌", theme:font("body"), x + 8, y + h * 0.68, w - 16, "center", "text_primary")
    drawTextWithShadow(theme, edition, theme:font("small"), x + 8, y + h - 28, w - 16, "center", "gold")
    love.graphics.pop()
end

function Components.hitButton(button, x, y)
    return button.enabled ~= false and pointInRect(x, y, button)
end

function Components.pointInRect(px, py, rect)
    return pointInRect(px, py, rect)
end

return Components
