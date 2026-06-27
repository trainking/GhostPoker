-- score-hud.lua — Balatro-style score/chip/multiplier display for Love2D
-- Animated number rolling, color-coded values, and score pop effects.

local ScoreHUD = {}
ScoreHUD.__index = ScoreHUD

-- Helper: Format a number with commas
local function formatScore(num)
  local formatted = tostring(math.floor(num))
  local result = ""
  local len = #formatted
  for i = 1, len do
    result = result .. formatted:sub(i, i)
    if (len - i) % 3 == 0 and i < len then
      result = result .. ","
    end
  end
  return result
end

-- Balatro color palette (LÖVE 11.x 0..1)
local Colors = {
  bg_panel    = {0.071, 0.071, 0.118, 1},
  bg_elevated = {0.102, 0.102, 0.180, 1},
  gold        = {0.961, 0.784, 0.259, 1},
  red         = {0.906, 0.298, 0.235, 1},
  blue        = {0.290, 0.620, 1.000, 1},
  green       = {0.180, 0.800, 0.443, 1},
  text_primary   = {0.961, 0.941, 0.910, 1},
  text_secondary = {0.722, 0.690, 0.627, 1},
  text_dim    = {0.416, 0.396, 0.376, 1},
}

-- Create a new score display
-- props: { x, y, width, height }
function ScoreHUD:new(props)
  local this = setmetatable({
    x = props.x or 0,
    y = props.y or 0,
    width = props.width or 500,   -- full content width
    height = props.height or 80,  -- panel height

    -- Actual values
    score = 0,
    chips = 0,
    multiplier = 1,

    -- Display values (animated — these are what's drawn)
    _displayScore = 0,
    _displayChips = 0,
    _displayMult = 1,

    -- Animation config
    _scoreAnimSpeed = 0,    -- dynamic based on magnitude
    _scoreAnimDuration = 0,  -- total duration
    _scoreAnimElapsed = 0,

    -- Pop effect (when values change)
    _scorePop = 0,
    _chipsPop = 0,
    _multPop = 0,

    visible = true,
    alpha = 1,
  }, ScoreHUD)
  return this
end

-- Set new values with animation
function ScoreHUD:setScore(newScore, newChips, newMult)
  newScore = newScore or self.score
  newChips = newChips or self.chips
  newMult = newMult or self.multiplier

  -- Detect changes for pop effects
  if newScore ~= self.score then
    self._scorePop = 1.0
    self._scoreAnimDuration = self:_calculateDuration(self.score, newScore)
    self._scoreAnimElapsed = 0
    self._scoreAnimStart = self._displayScore
    self._scoreAnimTarget = newScore
  end
  if newChips ~= self.chips then
    self._chipsPop = 1.0
  end
  if newMult ~= self.multiplier then
    self._multPop = 1.0
  end

  self.score = newScore
  self.chips = newChips
  self.multiplier = newMult
end

-- Direct set without animation (for initialization)
function ScoreHUD:setScoreInstant(score, chips, mult)
  self.score = score
  self.chips = chips
  self.multiplier = mult
  self._displayScore = score
  self._displayChips = chips
  self._displayMult = mult
end

-- Calculate animation duration based on score magnitude
function ScoreHUD:_calculateDuration(oldVal, newVal)
  local diff = math.abs(newVal - oldVal)
  if diff < 100 then return 0.25
  elseif diff < 1000 then return 0.4
  elseif diff < 10000 then return 0.6
  elseif diff < 100000 then return 0.8
  else return 1.0
  end
end

-- Update animations (call every frame)
function ScoreHUD:update(dt)
  -- Score count-up animation
  if self._scoreAnimElapsed < self._scoreAnimDuration then
    self._scoreAnimElapsed = math.min(
      self._scoreAnimElapsed + dt,
      self._scoreAnimDuration
    )
    local progress = self._scoreAnimElapsed / self._scoreAnimDuration
    -- Ease-out for satisfying deceleration
    local eased = 1 - (1 - progress) * (1 - progress)
    self._displayScore = self._scoreAnimStart
      + (self._scoreAnimTarget - self._scoreAnimStart) * eased
  else
    self._displayScore = self.score
  end

  -- Chips: smooth interpolation
  self._displayChips = self._displayChips
    + (self.chips - self._displayChips) * dt * 8

  -- Multiplier: smooth interpolation
  self._displayMult = self._displayMult
    + (self.multiplier - self._displayMult) * dt * 10

  -- Pop effect decay
  self._scorePop = self._scorePop * math.pow(0.02, dt)
  self._chipsPop = self._chipsPop * math.pow(0.02, dt)
  self._multPop = self._multPop * math.pow(0.02, dt)
end

-- Main draw
function ScoreHUD:draw(fonts)
  if not self.visible then return end
  if self.alpha <= 0.01 then return end

  fonts = fonts or {}
  local scoreFont = fonts.score or love.graphics.getFont()
  local labelFont = fonts.label or love.graphics.getFont()
  local bodyFont = fonts.body or love.graphics.getFont()

  love.graphics.push()
  love.graphics.setColor(1, 1, 1, self.alpha)

  -- Panel background
  love.graphics.setColor(Colors.bg_panel)
  love.graphics.rectangle("fill", self.x, self.y, self.width, self.height, 6, 6)

  -- Panel border
  love.graphics.setColor(1, 1, 1, 0.08)
  love.graphics.rectangle("line", self.x, self.y, self.width, self.height, 6, 6)

  -- Inner glow line
  love.graphics.setColor(Colors.gold[1], Colors.gold[2], Colors.gold[3], 0.15)
  love.graphics.rectangle("line", self.x + 2, self.y + 2,
    self.width - 4, self.height - 4, 5, 5)

  -- Divider lines to separate sections
  local thirdW = self.width / 3
  love.graphics.setColor(1, 1, 1, 0.08)
  love.graphics.line(self.x + thirdW, self.y + 12, self.x + thirdW, self.y + self.height - 12)
  love.graphics.line(self.x + thirdW * 2, self.y + 12, self.x + thirdW * 2, self.y + self.height - 12)

  -- === SCORE (center section) ===
  love.graphics.setColor(Colors.text_secondary)
  love.graphics.print("SCORE", labelFont,
    self.x + thirdW + (thirdW - labelFont:getWidth("SCORE")) / 2,
    self.y + 6)

  local scoreStr = formatScore(self._displayScore)
  local scoreScale = 1 + self._scorePop * 0.15
  local scoreW = scoreFont:getWidth(scoreStr)
  local scoreH = scoreFont:getHeight()
  local scoreX = self.x + thirdW + (thirdW - scoreW * scoreScale) / 2
  local scoreY = self.y + self.height / 2 - scoreH * scoreScale / 2 + 4

  love.graphics.push()
  love.graphics.translate(scoreX + scoreW * scoreScale / 2, scoreY + scoreH * scoreScale / 2)
  love.graphics.scale(scoreScale, scoreScale)
  love.graphics.translate(-scoreW / 2, -scoreH / 2)

  -- Score glow
  love.graphics.setColor(Colors.gold[1], Colors.gold[2], Colors.gold[3], 0.2)
  love.graphics.print(scoreStr, scoreFont, -1, 0)
  love.graphics.print(scoreStr, scoreFont, 1, 0)
  love.graphics.print(scoreStr, scoreFont, 0, -1)
  love.graphics.print(scoreStr, scoreFont, 0, 1)

  -- Score main
  love.graphics.setColor(Colors.gold)
  love.graphics.print(scoreStr, scoreFont, 0, 0)
  love.graphics.pop()

  -- === CHIPS (left section) ===
  love.graphics.setColor(Colors.text_secondary)
  local chipsLabel = "CHIPS"
  love.graphics.print(chipsLabel, labelFont,
    self.x + (thirdW - labelFont:getWidth(chipsLabel)) / 2,
    self.y + 6)

  local chipsStr = formatScore(self._displayChips)
  local chipsScale = 1 + self._chipsPop * 0.1
  love.graphics.setColor(Colors.blue)
  self:_drawValuePopup(chipsStr, bodyFont,
    self.x + thirdW / 2,
    self.y + self.height / 2 + 4,
    chipsScale, Colors.blue)

  -- === MULTIPLIER (right section) ===
  love.graphics.setColor(Colors.text_secondary)
  local multLabel = "MULT"
  love.graphics.print(multLabel, labelFont,
    self.x + thirdW * 2 + (thirdW - labelFont:getWidth(multLabel)) / 2,
    self.y + 6)

  local multStr = "x" .. formatScore(self._displayMult)
  local multScale = 1 + self._multPop * 0.15
  love.graphics.setColor(Colors.red)
  self:_drawValuePopup(multStr, bodyFont,
    self.x + thirdW * 2 + thirdW / 2,
    self.y + self.height / 2 + 4,
    multScale, Colors.red)

  love.graphics.pop()
end

-- Draw a value with pop animation
function ScoreHUD:_drawValuePopup(text, font, cx, cy, scale, color)
  local tw = font:getWidth(text)
  local th = font:getHeight()

  love.graphics.push()
  love.graphics.translate(cx, cy)
  love.graphics.scale(scale, scale)
  love.graphics.translate(-tw / 2, -th / 2)

  -- Drop shadow
  love.graphics.setColor(0, 0, 0, 0.4)
  love.graphics.print(text, font, 1, 1)

  -- Main text
  love.graphics.setColor(color)
  love.graphics.print(text, font, 0, 0)

  love.graphics.pop()
end

-- Position the HUD
function ScoreHUD:setPosition(x, y)
  self.x = x
  self.y = y
end

return ScoreHUD
