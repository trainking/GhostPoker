-- button.lua — Balatro-style button component for Love2D
-- Nine-slice pixel button with hover/press/disabled states and glow feedback.

local Button = {}
Button.__index = Button

-- Button variants
Button.Variants = {
  primary   = { border = {0.961, 0.784, 0.259, 1}, text = {0.961, 0.941, 0.910, 1} },  -- Gold
  secondary = { border = {0.541, 0.541, 0.541, 1}, text = {0.722, 0.690, 0.627, 1} },  -- Gray
  danger    = { border = {0.906, 0.298, 0.235, 1}, text = {0.906, 0.298, 0.235, 1} },  -- Red
  success   = { border = {0.180, 0.800, 0.443, 1}, text = {0.180, 0.800, 0.443, 1} },  -- Green
}

-- Balatro color palette
local Colors = {
  bg_panel    = {0.071, 0.071, 0.118},
  bg_elevated = {0.102, 0.102, 0.180},
  bg_surface  = {0.133, 0.133, 0.251},
  gold        = {0.961, 0.784, 0.259},
  text_primary   = {0.961, 0.941, 0.910},
  text_secondary = {0.722, 0.690, 0.627},
  text_dim    = {0.416, 0.396, 0.376},
}

-- Create a new button
-- props: {
--   label = "Button Text",
--   x, y = position,
--   width = 200,  -- or nil for auto-width
--   height = 48,  -- default: 48 (primary), 36 (secondary), 28 (small)
--   variant = "primary",
--   fontSize = "label",  -- "label" (default), "small"
--   onClick = function() end,
-- }
function Button:new(props)
  local this = setmetatable({
    label = props.label or "",
    x = props.x or 0,
    y = props.y or 0,
    width = props.width or 200,
    height = props.height or 48,
    variant = props.variant or "primary",
    fontSize = props.fontSize or "label",
    state = "normal",  -- normal, hover, press, selected, disabled
    visible = true,
    alpha = 1,
    onClick = props.onClick,
    -- Animation state
    _hoverAmount = 0,
    _pressAmount = 0,
    _glowPulse = math.random() * math.pi * 2,  -- random phase
  }, Button)
  return this
end

-- Update animations
function Button:update(dt)
  if self.state == "disabled" then
    self._hoverAmount = 0
    self._pressAmount = 0
    return
  end

  -- Smooth hover
  local targetHover = (self.state == "hover" or self.state == "selected") and 1 or 0
  self._hoverAmount = self._hoverAmount + (targetHover - self._hoverAmount) * dt * 14

  -- Smooth press
  local targetPress = (self.state == "press") and 1 or 0
  self._pressAmount = self._pressAmount + (targetPress - self._pressAmount) * dt * 22

  -- Glow pulse for selected/primary buttons
  self._glowPulse = self._glowPulse + dt * 2.5
end

-- Main draw
function Button:draw(font)
  if not self.visible then return end
  if self.alpha <= 0.01 then return end

  font = font or love.graphics.getFont()

  love.graphics.push()

  -- Center for transforms
  local cx = self.x + self.width / 2
  local cy = self.y + self.height / 2
  love.graphics.translate(cx, cy)

  -- Hover lift and press squash
  local hoverLift = self._hoverAmount * 2
  local pressScale = 1 - self._pressAmount * 0.05
  love.graphics.translate(0, -hoverLift)
  love.graphics.scale(1 * pressScale, 1 * pressScale)

  love.graphics.translate(-self.width / 2, -self.height / 2)

  -- Drop shadow
  love.graphics.setColor(0, 0, 0, 0.3 + self._hoverAmount * 0.1)
  love.graphics.rectangle("fill", 2, 2, self.width, self.height, 4, 4)

  -- Draw button body
  self:_drawBody()

  -- Draw border
  self:_drawBorder()

  -- Draw label
  self:_drawLabel(font)

  love.graphics.pop()
end

-- Button body (dark fill with subtle gradient)
function Button:_drawBody()
  -- Base fill
  local fillColor
  if self.state == "disabled" then
    fillColor = {0.05, 0.05, 0.08}
  else
    local brightness = 0.071 + self._hoverAmount * 0.03 + self._pressAmount * 0.04
    fillColor = {brightness, brightness, brightness * 1.6}
  end
  love.graphics.setColor(fillColor)
  love.graphics.rectangle("fill", 0, 0, self.width, self.height, 4, 4)
end

-- Button border with glow
function Button:_drawBorder()
  local variant = Button.Variants[self.variant] or Button.Variants.primary
  local borderColor = variant.border

  if self.state == "disabled" then
    love.graphics.setColor(Colors.text_dim)
  else
    -- Base border
    local glowAlpha = 1.0 + self._hoverAmount * 0.3
    love.graphics.setColor(borderColor[1], borderColor[2], borderColor[3], borderColor[4] * glowAlpha)
  end
  love.graphics.rectangle("line", 0, 0, self.width, self.height, 4, 4)

  -- Outer glow on hover/selected
  if self._hoverAmount > 0.01 then
    local glowAlpha = 0.2 * self._hoverAmount
    if self.state == "selected" then
      -- Pulsing glow for selected
      glowAlpha = 0.25 + math.sin(self._glowPulse) * 0.1
    end
    love.graphics.setColor(borderColor[1], borderColor[2], borderColor[3], glowAlpha)
    for i = 1, 3 do
      love.graphics.rectangle("line", -i, -i, self.width + i * 2, self.height + i * 2, 4 + i, 4 + i)
    end
  end

  love.graphics.setColor(1, 1, 1, 1)
end

-- Button label with drop shadow
function Button:_drawLabel(font)
  local textColor
  if self.state == "disabled" then
    textColor = Colors.text_dim
  else
    local variant = Button.Variants[self.variant] or Button.Variants.primary
    textColor = variant.text
  end

  local textW = font:getWidth(self.label)
  local textH = font:getHeight()
  local tx = (self.width - textW) / 2
  local ty = (self.height - textH) / 2

  -- Drop shadow
  love.graphics.setColor(0, 0, 0, 0.5)
  love.graphics.print(self.label, font, tx + 1, ty + 1)

  -- Main text
  love.graphics.setColor(textColor)
  love.graphics.print(self.label, font, tx, ty)

  love.graphics.setColor(1, 1, 1, 1)
end

-- Hit test
function Button:contains(px, py)
  return px >= self.x and px <= self.x + self.width
     and py >= self.y and py <= self.y + self.height
end

-- Handle press
function Button:onPress(x, y, button)
  if self.state == "disabled" then return false end
  self.state = "press"
  return true
end

-- Handle release (returns true if click was consumed)
function Button:onRelease(x, y, button)
  if self.state == "disabled" then return false end
  if self.state == "press" then
    self.state = "hover"
    if self.onClick then self:onClick() end
    return true
  end
  return false
end

-- Handle hover enter
function Button:onHover()
  if self.state == "disabled" then return end
  if self.state ~= "selected" then
    self.state = "hover"
  end
end

-- Handle hover leave
function Button:onLeave()
  if self.state == "disabled" then return end
  if self.state ~= "selected" and self.state ~= "press" then
    self.state = "normal"
  end
end

return Button
