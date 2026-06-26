local Components = {}

local function pointInRect(px, py, rect)
    return px >= rect.x and px <= rect.x + rect.w and py >= rect.y and py <= rect.y + rect.h
end

function Components.button(theme, button)
    local mx, my = love.mouse.getPosition()
    local hovered = pointInRect(mx, my, button)
    local enabled = button.enabled ~= false
    local fill = "panelLight"
    local border = "gold"
    local text = "text"

    if not enabled then
        fill = "panel"
        border = "muted"
        text = "muted"
    elseif hovered then
        fill = "tableEdge"
        border = "ghost"
    end

    love.graphics.setColor(theme:color(fill))
    love.graphics.rectangle("fill", button.x, button.y, button.w, button.h, theme.radius, theme.radius)
    love.graphics.setLineWidth(theme.lineWidth)
    love.graphics.setColor(theme:color(border))
    love.graphics.rectangle("line", button.x, button.y, button.w, button.h, theme.radius, theme.radius)

    love.graphics.setFont(theme.fonts.body)
    love.graphics.setColor(theme:color(text))
    love.graphics.printf(button.label, button.x, button.y + button.h * 0.5 - 10, button.w, "center")

    return hovered and enabled
end

function Components.panel(theme, x, y, w, h)
    love.graphics.setColor(theme:color("panel"))
    love.graphics.rectangle("fill", x, y, w, h, theme.radius, theme.radius)
    love.graphics.setLineWidth(theme.lineWidth)
    love.graphics.setColor(theme:color("tableEdge"))
    love.graphics.rectangle("line", x, y, w, h, theme.radius, theme.radius)
end

function Components.drawGhostCard(theme, x, y, w, h, label)
    love.graphics.setColor(0.12, 0.12, 0.14, 1)
    love.graphics.rectangle("fill", x, y, w, h, 10, 10)
    love.graphics.setLineWidth(4)
    love.graphics.setColor(theme:color("ghost"))
    love.graphics.rectangle("line", x, y, w, h, 10, 10)
    love.graphics.setColor(theme:color("gold"))
    love.graphics.circle("line", x + w * 0.5, y + h * 0.43, w * 0.22)
    love.graphics.setFont(theme.fonts.body)
    love.graphics.setColor(theme:color("text"))
    love.graphics.printf(label, x + 8, y + h - 44, w - 16, "center")
end

function Components.hitButton(button, x, y)
    return button.enabled ~= false and pointInRect(x, y, button)
end

return Components
