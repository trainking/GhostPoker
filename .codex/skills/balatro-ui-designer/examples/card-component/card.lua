-- card.lua — Balatro-style card component for Love2D
-- Demonstrates the card rendering layer system with rarity, edition, and states.

local Card = {}
Card.__index = Card

local hsvToRgb

-- Card constants
Card.WIDTH  = 71
Card.HEIGHT = 95
Card.ART_W  = 48
Card.ART_H  = 56
Card.CORNER = 4

-- Rarity definitions
Card.Rarity = {
  COMMON    = { border = {0.541, 0.541, 0.541, 1}, glow = nil,         width = 1 },
  UNCOMMON  = { border = {0.424, 0.624, 1.000, 1}, glow = {0,0,1,0.15},width = 2 },
  RARE      = { border = {0.961, 0.784, 0.259, 1}, glow = {1,0.8,0,0.25},width = 2 },
  LEGENDARY = { border = "rainbow",                glow = {1,0.2,0.6,0.4},width = 3 },
}

-- Color helpers (Balatro palette, LÖVE 11.x 0..1 range)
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

-- Create a new card instance
-- props: {
--   cardData = { name, rarity, edition, art, effectText, enhancement, seal, price },
--   x, y = position,
-- }
function Card:new(props)
  local this = setmetatable({
    cardData = props.cardData or {},
    x = props.x or 0,
    y = props.y or 0,
    width = Card.WIDTH,
    height = Card.HEIGHT,
    state = "normal",  -- normal, hover, selected, disabled, confirming, destroying
    visible = true,
    alpha = 1,
    -- Animation state (smoothed)
    _hoverAmount = 0,
    _pressAmount = 0,
    _liftOffset = 0,
    _glowAmount = 0,
    _shakeAmount = 0,
    _flipProgress = 1,  -- 0 = face down, 1 = face up
  }, Card)
  return this
end

-- Update animations (call every frame)
function Card:update(dt)
  -- Smooth hover transition
  local targetHover = (self.state == "hover" or self.state == "selected") and 1 or 0
  self._hoverAmount = self._hoverAmount + (targetHover - self._hoverAmount) * dt * 12

  -- Smooth press transition
  local targetPress = (self.state == "press") and 1 or 0
  self._pressAmount = self._pressAmount + (targetPress - self._pressAmount) * dt * 20

  -- Lift on hover/selected
  local targetLift = (self.state == "hover" and 4) or (self.state == "selected" and 8) or 0
  self._liftOffset = self._liftOffset + (targetLift - self._liftOffset) * dt * 10

  -- Glow on selected
  local targetGlow = (self.state == "selected") and 1 or 0
  self._glowAmount = self._glowAmount + (targetGlow - self._glowAmount) * dt * 8

  -- Shake decay
  self._shakeAmount = self._shakeAmount * math.pow(0.05, dt)

  -- Disabled: desaturate and dim
  if self.state == "disabled" then
    self._hoverAmount = 0
    self._glowAmount = 0
  end
end

-- Main draw function
function Card:draw(fonts)
  if not self.visible then return end
  if self.alpha <= 0.01 then return end

  love.graphics.push()
  love.graphics.setColor(1, 1, 1, self.alpha)

  -- Center origin for transforms
  local cx = self.x + self.width / 2
  local cy = self.y + self.height / 2
  love.graphics.translate(cx, cy)

  -- Shake effect
  if self._shakeAmount > 0.01 then
    local sx = (math.random() - 0.5) * self._shakeAmount * 6
    local sy = (math.random() - 0.5) * self._shakeAmount * 6
    love.graphics.translate(sx, sy)
  end

  -- Lift
  love.graphics.translate(0, -self._liftOffset)

  -- Flip animation: scale X
  local flipSx = math.cos(self._flipProgress * math.pi)
  if math.abs(flipSx) < 0.001 then flipSx = 0.001 end  -- avoid zero scale
  love.graphics.scale(math.abs(flipSx), 1)

  -- Hover/Press scale
  local scale = 1 + self._hoverAmount * 0.05 - self._pressAmount * 0.05
  love.graphics.scale(scale, scale)

  -- Draw layers
  love.graphics.translate(-self.width / 2, -self.height / 2)
  self:_drawBackground()
  self:_drawEditionLayer()
  self:_drawRarityBorder()
  self:_drawArt()
  self:_drawEnhancement()
  self:_drawText(fonts)
  self:_drawSeal()
  self:_drawStateHighlight()
  self:_drawPriceTag(fonts)

  love.graphics.pop()
end

-- Layer 1: Card background
function Card:_drawBackground()
  local isNegative = self.cardData.edition == "negative"
  local bgColor = isNegative and {1 - Colors.bg_panel[1], 1 - Colors.bg_panel[2], 1 - Colors.bg_panel[3], 1}
                  or Colors.bg_panel

  -- Drop shadow
  love.graphics.setColor(0, 0, 0, 0.3)
  love.graphics.rectangle("fill", 2, 2, self.width, self.height, Card.CORNER, Card.CORNER)

  -- Card fill
  love.graphics.setColor(bgColor)
  love.graphics.rectangle("fill", 0, 0, self.width, self.height, Card.CORNER, Card.CORNER)

  -- Subtle inner border
  love.graphics.setColor(1, 1, 1, 0.05)
  love.graphics.rectangle("line", 2, 2, self.width - 4, self.height - 4, Card.CORNER - 1, Card.CORNER - 1)
end

-- Layer 2: Edition effect (placeholder — real implementation uses shaders)
function Card:_drawEditionLayer()
  if not self.cardData.edition then return end

  local editionColors = {
    foil     = {0.961, 0.784, 0.259, 0.15},
    holographic = {0, 0.941, 1, 0.2},
    polychrome  = {1, 0.176, 0.584, 0.25},
    negative    = {0, 0, 0, 0},
  }

  local ec = editionColors[self.cardData.edition]
  if ec and ec[4] > 0 then
    love.graphics.setColor(ec)
    love.graphics.rectangle("fill", 2, 2, self.width - 4, self.height - 4, Card.CORNER - 1, Card.CORNER - 1)
  end

  -- Edition label
  local editionLabels = {
    foil = "FOIL", holographic = "HOLO", polychrome = "POLY", negative = "NEG"
  }
  local label = editionLabels[self.cardData.edition]
  if label then
    love.graphics.setColor(Colors.text_secondary)
    love.graphics.print(label, 4, self.height - 14)
  end
  love.graphics.setColor(1, 1, 1, 1)
end

-- Layer 3: Rarity border
function Card:_drawRarityBorder()
  local rarity = Card.Rarity[self.cardData.rarity] or Card.Rarity.COMMON

  -- Glow
  if rarity.glow and self._glowAmount > 0.01 then
    local alpha = rarity.glow[4] * self._glowAmount
    love.graphics.setColor(rarity.glow[1], rarity.glow[2], rarity.glow[3], alpha)
    for i = 1, 3 do
      love.graphics.rectangle("line",
        -i, -i,
        self.width + i * 2, self.height + i * 2,
        Card.CORNER + i, Card.CORNER + i)
    end
  end

  -- Border
  if rarity.border == "rainbow" then
    -- Simplified rainbow: cycle hue via time
    local t = love.timer.getTime()
    local hue = (t * 0.5) % 1.0
    love.graphics.setColor(hsvToRgb(hue, 0.8, 1.0))
  else
    love.graphics.setColor(rarity.border)
  end

  for i = 1, rarity.width do
    love.graphics.rectangle("line",
      i - 1, i - 1,
      self.width - (i - 1) * 2, self.height - (i - 1) * 2,
      Card.CORNER, Card.CORNER)
  end
  love.graphics.setColor(1, 1, 1, 1)
end

-- Layer 4: Card art
function Card:_drawArt()
  local artX = (self.width - Card.ART_W) / 2
  local artY = 6  -- top padding

  -- Art background area
  love.graphics.setColor(0, 0, 0, 0.2)
  love.graphics.rectangle("fill", artX, artY, Card.ART_W, Card.ART_H, 2, 2)

  if self.cardData.art then
    -- Center the art image in the art area
    local aw, ah = self.cardData.art:getDimensions()
    local scaleX = (Card.ART_W - 4) / aw
    local scaleY = (Card.ART_H - 4) / ah
    local scale = math.min(scaleX, scaleY, 1.0)  -- don't upscale beyond 1x
    local drawX = artX + (Card.ART_W - aw * scale) / 2
    local drawY = artY + (Card.ART_H - ah * scale) / 2
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.draw(self.cardData.art, drawX, drawY, 0, scale, scale)
  else
    -- Placeholder: question mark or pattern
    love.graphics.setColor(Colors.text_dim)
    love.graphics.print("?", artX + Card.ART_W/2 - 4, artY + Card.ART_H/2 - 7)
  end
end

-- Layer 5: Enhancement overlay (playing card enhancements)
function Card:_drawEnhancement()
  if not self.cardData.enhancement then return end

  local enhOverlays = {
    bonus  = {0.961, 0.784, 0.259, 0.2},   -- Gold sparkle
    mult   = {0.906, 0.298, 0.235, 0.2},   -- Red glow
    wild   = {0.608, 0.349, 0.714, 0.2},   -- Purple shimmer
    steel  = {0.722, 0.753, 0.812, 0.25},  -- Silver metallic
    glass  = {0.8, 0.9, 1.0, 0.2},          -- Transparent blue-white
    stone  = {0.541, 0.541, 0.541, 0.3},   -- Gray rocky
    lucky  = {0.180, 0.800, 0.443, 0.2},   -- Green clover
    gold_enh = {0.961, 0.784, 0.259, 0.3}, -- Gold foil
  }

  local ec = enhOverlays[self.cardData.enhancement]
  if ec then
    love.graphics.setColor(ec)
    love.graphics.rectangle("fill", 2, 2, self.width - 4, self.height - 4, Card.CORNER - 1, Card.CORNER - 1)
    love.graphics.setColor(1, 1, 1, 1)
  end
end

-- Layer 6: Card text (name + effect)
function Card:_drawText(fonts)
  fonts = fonts or {}
  local bodyFont = fonts.body or love.graphics.getFont()
  local labelFont = fonts.label or love.graphics.getFont()

  -- Divider line
  local dividerY = Card.ART_H + 10
  love.graphics.setColor(1, 1, 1, 0.15)
  love.graphics.line(8, dividerY, self.width - 8, dividerY)

  -- Name
  love.graphics.setColor(Colors.text_primary)
  local name = self.cardData.name or "Card"
  love.graphics.printf(name, labelFont, 6, dividerY + 3, self.width - 12, "left")

  -- Effect text
  if self.cardData.effectText then
    love.graphics.setColor(Colors.text_secondary)
    love.graphics.printf(self.cardData.effectText, bodyFont,
      6, dividerY + 18, self.width - 12, "left")
  end
end

-- Layer 7: Seal icon
function Card:_drawSeal()
  if not self.cardData.seal then return end

  local sealColors = {
    red    = {0.906, 0.298, 0.235},
    blue   = {0.290, 0.620, 1.000},
    gold   = {0.961, 0.784, 0.259},
    purple = {0.608, 0.349, 0.714},
  }

  local sc = sealColors[self.cardData.seal] or {1, 1, 1}
  local sx = self.width - 16
  local sy = 4

  -- Seal glow
  love.graphics.setColor(sc[1], sc[2], sc[3], 0.4)
  love.graphics.circle("fill", sx + 6, sy + 6, 8)

  -- Seal circle
  love.graphics.setColor(sc[1], sc[2], sc[3], 1)
  love.graphics.circle("fill", sx + 6, sy + 6, 5)

  -- Inner highlight
  love.graphics.setColor(1, 1, 1, 0.3)
  love.graphics.circle("fill", sx + 5, sy + 4, 2)

  love.graphics.setColor(1, 1, 1, 1)
end

-- Layer 8: State highlight overlay
function Card:_drawStateHighlight()
  if self._hoverAmount < 0.01 and self._glowAmount < 0.01 then return end

  -- Hover highlight
  if self._hoverAmount > 0.01 then
    love.graphics.setColor(1, 1, 1, 0.08 * self._hoverAmount)
    love.graphics.rectangle("fill", 0, 0, self.width, self.height, Card.CORNER, Card.CORNER)
  end

  -- Selection glow
  if self._glowAmount > 0.01 then
    love.graphics.setColor(Colors.gold[1], Colors.gold[2], Colors.gold[3], 0.3 * self._glowAmount)
    love.graphics.rectangle("line", -2, -2, self.width + 4, self.height + 4, Card.CORNER + 2, Card.CORNER + 2)
  end

  -- Disabled overlay
  if self.state == "disabled" then
    love.graphics.setColor(0.1, 0.1, 0.1, 0.6)
    love.graphics.rectangle("fill", 0, 0, self.width, self.height, Card.CORNER, Card.CORNER)
    -- Red X
    love.graphics.setColor(Colors.red[1], Colors.red[2], Colors.red[3], 0.7)
    love.graphics.setLineWidth(2)
    love.graphics.line(8, 8, self.width - 8, self.height - 8)
    love.graphics.line(self.width - 8, 8, 8, self.height - 8)
    love.graphics.setLineWidth(1)
  end

  love.graphics.setColor(1, 1, 1, 1)
end

-- Layer 9: Price tag (shop cards)
function Card:_drawPriceTag(fonts)
  if not self.cardData.price then return end

  local labelFont = fonts.label or love.graphics.getFont()
  local priceStr = "$" .. tostring(self.cardData.price)
  local textW = labelFont:getWidth(priceStr)
  local tagW = textW + 12
  local tagH = 16
  local tagX = self.width - tagW + 4
  local tagY = self.height - 4

  -- Tag background
  love.graphics.setColor(Colors.bg_elevated)
  love.graphics.rectangle("fill", tagX, tagY, tagW, tagH, 3, 3)

  -- Tag border
  love.graphics.setColor(Colors.gold)
  love.graphics.rectangle("line", tagX, tagY, tagW, tagH, 3, 3)

  -- Price text
  love.graphics.setColor(Colors.gold)
  love.graphics.print(priceStr, labelFont,
    tagX + (tagW - textW) / 2,
    tagY + (tagH - labelFont:getHeight()) / 2)

  love.graphics.setColor(1, 1, 1, 1)
end

-- Hit test
function Card:contains(px, py)
  return px >= self.x and px <= self.x + self.width
     and py >= self.y and py <= self.y + self.height
end

-- HSV to RGB helper (for rainbow border)
hsvToRgb = function(h, s, v)
  h = h * 6
  local c = v * s
  local x = c * (1 - math.abs((h % 2) - 1))
  local m = v - c
  local r, g, b
  if h < 1 then r, g, b = c, x, 0
  elseif h < 2 then r, g, b = x, c, 0
  elseif h < 3 then r, g, b = 0, c, x
  elseif h < 4 then r, g, b = 0, x, c
  elseif h < 5 then r, g, b = x, 0, c
  else r, g, b = c, 0, x
  end
  return {r + m, g + m, b + m, 1}
end

return Card
