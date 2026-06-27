local Theme = {}

function Theme.new(fonts)
    local theme = {
        fonts = fonts,
        colors = {
            bg_deep = { 0.039, 0.039, 0.078, 1 },
            bg_panel = { 0.071, 0.071, 0.118, 1 },
            bg_elevated = { 0.102, 0.102, 0.180, 1 },
            bg_surface = { 0.133, 0.133, 0.251, 1 },

            text_primary = { 0.961, 0.941, 0.910, 1 },
            text_secondary = { 0.722, 0.690, 0.627, 1 },
            text_dim = { 0.416, 0.396, 0.376, 1 },
            text_inverse = { 0.039, 0.039, 0.078, 1 },

            gold = { 0.961, 0.784, 0.259, 1 },
            gold_dark = { 0.769, 0.604, 0.102, 1 },
            red = { 0.906, 0.298, 0.235, 1 },
            red_dark = { 0.659, 0.137, 0.125, 1 },
            blue = { 0.290, 0.620, 1.000, 1 },
            blue_dark = { 0.145, 0.388, 0.659, 1 },
            green = { 0.180, 0.800, 0.443, 1 },
            green_dark = { 0.102, 0.541, 0.271, 1 },
            purple = { 0.608, 0.349, 0.714, 1 },
            purple_dark = { 0.424, 0.204, 0.514, 1 },
            cyan = { 0.000, 0.941, 1.000, 1 },
            neon_pink = { 1.000, 0.176, 0.584, 1 },
            orange = { 0.953, 0.612, 0.071, 1 },

            -- Compatibility names used by existing scenes.
            background = { 0.039, 0.039, 0.078, 1 },
            table = { 0.071, 0.071, 0.118, 1 },
            tableEdge = { 0.290, 0.620, 1.000, 1 },
            panel = { 0.071, 0.071, 0.118, 0.96 },
            panelLight = { 0.102, 0.102, 0.180, 1 },
            text = { 0.961, 0.941, 0.910, 1 },
            muted = { 0.722, 0.690, 0.627, 1 },
            ghost = { 0.000, 0.941, 1.000, 1 },
            black = { 0.039, 0.039, 0.078, 1 },
            white = { 0.961, 0.941, 0.910, 1 }
        },
        spacing = {
            xs = 4,
            sm = 8,
            md = 12,
            lg = 16,
            xl = 20,
            xxl = 32
        },
        radius = 6,
        cardRadius = 6,
        lineWidth = 2
    }

    return setmetatable(theme, { __index = Theme })
end

function Theme:color(name, alpha)
    local color = self.colors[name] or self.colors.text_primary

    if alpha ~= nil then
        return color[1], color[2], color[3], alpha
    end

    return color[1], color[2], color[3], color[4] or 1
end

function Theme:font(name)
    return self.fonts[name] or self.fonts.body or love.graphics.getFont()
end

return Theme
