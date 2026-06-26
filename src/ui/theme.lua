local Theme = {}

function Theme.new(fonts)
    local theme = {
        fonts = fonts,
        colors = {
            background = { 0.045, 0.035, 0.045, 1 },
            table = { 0.12, 0.08, 0.075, 1 },
            tableEdge = { 0.32, 0.12, 0.10, 1 },
            panel = { 0.09, 0.075, 0.09, 0.94 },
            panelLight = { 0.18, 0.14, 0.16, 1 },
            text = { 0.92, 0.86, 0.75, 1 },
            muted = { 0.58, 0.52, 0.46, 1 },
            gold = { 0.95, 0.68, 0.25, 1 },
            red = { 0.78, 0.16, 0.18, 1 },
            ghost = { 0.17, 0.82, 0.72, 1 },
            black = { 0, 0, 0, 1 },
            white = { 1, 1, 1, 1 }
        },
        spacing = {
            xs = 6,
            sm = 10,
            md = 16,
            lg = 24,
            xl = 36
        },
        radius = 8,
        lineWidth = 3
    }

    return setmetatable(theme, { __index = Theme })
end

function Theme:color(name, alpha)
    local color = self.colors[name] or self.colors.white

    if alpha ~= nil then
        return color[1], color[2], color[3], alpha
    end

    return color[1], color[2], color[3], color[4]
end

return Theme
