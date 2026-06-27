local SceneManager = require("src.core.scene_manager")
local Theme = require("src.ui.theme")
local MainMenuScene = require("src.scenes.main_menu")
local PlaceholderScene = require("src.scenes.placeholder")
local TableScene = require("src.scenes.table")
local ResultScene = require("src.scenes.result")
local DebugOverlay = require("src.debug.overlay")

local App = {}
local NOTO_CJK_FONT_PATH = "assets/fonts/NotoSansCJKsc-Regular.otf"
local ARK_PIXEL_FONT_PATH = "assets/fonts/ark-pixel-16px-proportional-zh_cn.ttf"
local FONT_PATHS = {
    ARK_PIXEL_FONT_PATH,
    NOTO_CJK_FONT_PATH
}
local FONT_GLYPH_CHECK = "鬼牌中文测试开始游戏规则"

function App.new()
    local app = {
        width = 1280,
        height = 720,
        fonts = {},
        fontWarning = nil,
        theme = nil,
        sceneManager = nil,
        debugOverlay = nil,
        debugVisible = false
    }

    return setmetatable(app, { __index = App })
end

function App:load(args)
    self.width, self.height = love.graphics.getDimensions()
    self.fonts = self:loadFonts()
    self.theme = Theme.new(self.fonts)

    local context = {
        app = self,
        theme = self.theme,
        getSize = function()
            return self.width, self.height
        end
    }

    self.sceneManager = SceneManager.new(context)
    context.sceneManager = self.sceneManager

    self.sceneManager:register("main_menu", MainMenuScene.new(context))
    self.sceneManager:register("setup", PlaceholderScene.new(context, {
        title = "新游戏设置",
        body = "这里将配置基础分、初始分、玩家座位和电脑席位。",
        nextScene = "ghost_select"
    }))
    self.sceneManager:register("rules", PlaceholderScene.new(context, {
        title = "规则",
        body = "规则说明将展示目标、牌型、鬼牌和追猎阶段。",
        nextScene = "main_menu"
    }))
    self.sceneManager:register("ghost_gallery", PlaceholderScene.new(context, {
        title = "鬼牌图鉴",
        body = "鬼牌图鉴将展示卡牌美术、触发条件、效果和自毁倒计时。",
        nextScene = "main_menu"
    }))
    self.sceneManager:register("ghost_select", PlaceholderScene.new(context, {
        title = "选择鬼牌",
        body = "牌堆生成前，四名玩家将秘密选择五张鬼牌。",
        nextScene = "table"
    }))
    self.sceneManager:register("table", TableScene.new(context))
    self.sceneManager:register("result", ResultScene.new(context))

    self.debugOverlay = DebugOverlay.new(context)
    self.sceneManager:switch("main_menu")
end

function App:loadFontData()
    local i
    for i = 1, #FONT_PATHS do
        local path = FONT_PATHS[i]
        if love.filesystem.getInfo(path) then
            local ok, dataOrError = pcall(love.filesystem.newFileData, path)
            if ok then
                return dataOrError, path
            end

            self.fontWarning = "无法读取字体：" .. tostring(dataOrError)
        end
    end

    self.fontWarning = "缺少可用中文字体。"
    return nil, nil
end

function App:loadFonts()
    local fontData, fontPath = self:loadFontData()

    local function newUiFont(size)
        local font
        local fallback

        if fontData then
            local ok, fontOrError = pcall(love.graphics.newFont, fontData, size)
            if ok then
                font = fontOrError
            else
                self.fontWarning = "无法加载字体：" .. tostring(fontOrError)
            end
        end

        if not font then
            font = love.graphics.newFont(size)
        end

        font:setFilter("nearest", "nearest")

        if fontPath ~= NOTO_CJK_FONT_PATH and love.filesystem.getInfo(NOTO_CJK_FONT_PATH) then
            local ok, notoData = pcall(love.filesystem.newFileData, NOTO_CJK_FONT_PATH)
            if ok then
                local fallbackOk, fallbackOrError = pcall(love.graphics.newFont, notoData, size)
                if fallbackOk then
                    fallback = fallbackOrError
                    fallback:setFilter("nearest", "nearest")
                end
            end
        end

        if font.setFallbacks then
            pcall(font.setFallbacks, font, fallback or love.graphics.newFont(size))
        end

        if font.hasGlyphs and not font:hasGlyphs(FONT_GLYPH_CHECK) then
            self.fontWarning = "当前字体缺少部分中文字符：" .. tostring(fontPath)
        end

        return font
    end

    return {
        hero = newUiFont(60),
        title = newUiFont(52),
        subtitle = newUiFont(22),
        score = newUiFont(26),
        body = newUiFont(18),
        label = newUiFont(16),
        small = newUiFont(14),
        default = newUiFont(18)
    }
end

function App:update(dt)
    local clampedDt = math.min(dt, 1 / 20)
    self.sceneManager:update(clampedDt)

    if self.debugOverlay then
        self.debugOverlay:update(clampedDt)
    end
end

function App:draw()
    self.sceneManager:draw()

    if self.debugVisible and self.debugOverlay then
        self.debugOverlay:draw(self.sceneManager.currentName)
    end
end

function App:resize(width, height)
    self.width = width
    self.height = height
    self.sceneManager:resize(width, height)
end

function App:keypressed(key, scancode, isrepeat)
    if key == "f3" and not isrepeat then
        self.debugVisible = not self.debugVisible
        return
    end

    if key == "escape" and self.sceneManager.currentName ~= "main_menu" then
        self.sceneManager:switch("main_menu")
        return
    end

    self.sceneManager:keypressed(key, scancode, isrepeat)
end

function App:mousemoved(x, y, dx, dy, istouch)
    self.sceneManager:mousemoved(x, y, dx, dy, istouch)
end

function App:mousepressed(x, y, button, istouch, presses)
    self.sceneManager:mousepressed(x, y, button, istouch, presses)
end

function App:mousereleased(x, y, button, istouch, presses)
    self.sceneManager:mousereleased(x, y, button, istouch, presses)
end

return App
