-- shop.lua — Balatro-style shop screen for Love2D
-- Card grid layout with buy animations, reroll, money display, and hover states.

local ShopScreen = {}
ShopScreen.__index = ShopScreen

-- Dependencies (require in actual use)
-- local Card = require("src.ui.card")
-- local Button = require("src.ui.button")

-- Shop layout constants (virtual canvas: 540×960)
local VW, VH = 540, 960
local CARD_W, CARD_H = 130, 185
local GRID_COLS = 3
local GRID_GAP = 12
local GRID_ORIGIN_X = (VW - (CARD_W * GRID_COLS + GRID_GAP * (GRID_COLS - 1))) / 2
local GRID_ORIGIN_Y = 80

-- Balatro colors
local Colors = {
  bg_deep     = {0.039, 0.039, 0.078, 1},
  bg_panel    = {0.071, 0.071, 0.118, 1},
  bg_elevated = {0.102, 0.102, 0.180, 1},
  gold        = {0.961, 0.784, 0.259, 1},
  green       = {0.180, 0.800, 0.443, 1},
  red         = {0.906, 0.298, 0.235, 1},
  text_primary   = {0.961, 0.941, 0.910, 1},
  text_secondary = {0.722, 0.690, 0.627, 1},
  text_dim    = {0.416, 0.396, 0.376, 1},
}

-- Create a new shop screen
-- props: { cards = {...}, money = 24, voucherActive = false, onBuy, onReroll, onSkip }
function ShopScreen:new(props)
  local this = setmetatable({
    -- Shop state
    cards = props.cards or {},       -- Array of card data objects
    money = props.money or 0,
    voucherActive = props.voucherActive or false,
    voucherData = props.voucherData,

    -- Callbacks
    onBuy = props.onBuy or function(card) end,
    onReroll = props.onReroll or function() end,
    onSkip = props.onSkip or function() end,

    -- UI state
    hoveredCard = nil,               -- Index of hovered card
    selectedCard = nil,              -- Index of selected card (for buy confirm)
    cardsVisible = false,            -- Entrance animation control
    _entranceProgress = 0,
    _entranceDelay = 0.06,           -- Per-card stagger

    -- Reroll cost
    rerollCost = props.rerollCost or 5,

    -- Transition state
    exiting = false,
    _exitProgress = 0,
  }, ShopScreen)
  return this
end

-- Update (call every frame)
function ShopScreen:update(dt, mouseX, mouseY)
  if self.exiting then
    self._exitProgress = math.min(self._exitProgress + dt * 3, 1)
    return
  end

  -- Entrance animation
  if not self.cardsVisible then
    self._entranceProgress = math.min(self._entranceProgress + dt * 4, #self.cards * self._entranceDelay + 0.3)
    if self._entranceProgress >= #self.cards * self._entranceDelay + 0.3 then
      self.cardsVisible = true
    end
  end

  -- Update hover state
  self.hoveredCard = nil
  if mouseX and mouseY then
    for i, cardData in ipairs(self.cards) do
      local cx, cy = self:_cardPosition(i)
      if mouseX >= cx and mouseX <= cx + CARD_W
         and mouseY >= cy and mouseY <= cy + CARD_H then
        self.hoveredCard = i
        break
      end
    end
  end
end

-- Get screen position of a card by index
function ShopScreen:_cardPosition(index)
  local col = (index - 1) % GRID_COLS
  local row = math.floor((index - 1) / GRID_COLS)
  return GRID_ORIGIN_X + col * (CARD_W + GRID_GAP),
         GRID_ORIGIN_Y + row * (CARD_H + GRID_GAP)
end

-- Get entrance progress for a specific card (with stagger)
function ShopScreen:_cardEntranceProgress(index)
  if self.cardsVisible then return 1 end
  local cardStart = (index - 1) * self._entranceDelay
  local cardEnd = cardStart + 0.3
  if self._entranceProgress < cardStart then return 0 end
  if self._entranceProgress > cardEnd then return 1 end
  return (self._entranceProgress - cardStart) / (cardEnd - cardStart)
end

-- Mouse press handler
function ShopScreen:mousepressed(x, y, button)
  if self.exiting then return false end

  -- Check card clicks
  if self.hoveredCard then
    self.selectedCard = self.hoveredCard
    local card = self.cards[self.selectedCard]
    if card.price and self.money >= card.price then
      -- Buy the card
      self.money = self.money - card.price
      self.onBuy(card)
      table.remove(self.cards, self.selectedCard)
      self.selectedCard = nil
      return true
    end
  end

  -- Check reroll button
  if self:_isRerollHit(x, y) then
    if self.money >= self.rerollCost then
      self.money = self.money - self.rerollCost
      self.onReroll()
      return true
    end
  end

  -- Check skip button
  if self:_isSkipHit(x, y) then
    self.onSkip()
    return true
  end

  return false
end

-- Reroll button hit test
function ShopScreen:_isRerollHit(x, y)
  local btnY = VH - 80
  return x >= 20 and x <= 160 and y >= btnY and y <= btnY + 48
end

-- Skip button hit test
function ShopScreen:_isSkipHit(x, y)
  local btnY = VH - 80
  return x >= VW - 120 and x <= VW - 20 and y >= btnY and y <= btnY + 48
end

-- Main draw
function ShopScreen:draw(fonts, cardRenderer)
  fonts = fonts or {}
  local headingFont = fonts.heading or love.graphics.getFont()
  local labelFont = fonts.label or love.graphics.getFont()
  local bodyFont = fonts.body or love.graphics.getFont()
  local captionFont = fonts.caption or love.graphics.getFont()

  love.graphics.push()

  -- Exit transition
  local exitOffset = 0
  if self.exiting then
    exitOffset = self:_easeInQuad(self._exitProgress) * VW
  end

  love.graphics.translate(-exitOffset, 0)

  -- === Background ===
  love.graphics.setColor(Colors.bg_deep)
  love.graphics.rectangle("fill", 0, 0, VW, VH)

  -- === Header ===
  -- "SHOP" title
  love.graphics.setColor(Colors.gold)
  local titleText = "SHOP"
  local titleW = headingFont:getWidth(titleText)
  love.graphics.print(titleText, headingFont, (VW - titleW) / 2, 16)

  -- Money display
  love.graphics.setColor(Colors.gold)
  local moneyText = "$" .. tostring(self.money)
  local moneyW = bodyFont:getWidth(moneyText)
  love.graphics.print(moneyText, bodyFont, VW - moneyW - 20, 16)

  -- Money icon (simple gold circle)
  love.graphics.setColor(Colors.gold)
  love.graphics.circle("fill", VW - moneyW - 30, 24, 5)

  -- === Card Grid ===
  for i, cardData in ipairs(self.cards) do
    local cx, cy = self:_cardPosition(i)
    local progress = self:_cardEntranceProgress(i)

    if progress > 0 then
      -- Animate entrance: slide in from right + fade
      local slideOffset = (1 - self:_easeOutBack(progress)) * 200
      local fadeAlpha = math.min(progress / 0.3, 1.0)

      love.graphics.push()
      love.graphics.translate(cx + slideOffset, cy)
      love.graphics.setColor(1, 1, 1, fadeAlpha)

      -- Draw card using card renderer
      if cardRenderer then
        local isHovered = (i == self.hoveredCard)
        local state = isHovered and "hover" or "normal"
        cardRenderer:draw(cardData, 0, 0, state, love.timer.getTime())
      else
        -- Fallback: draw card placeholder
        self:_drawCardPlaceholder(cardData, i == self.hoveredCard)
      end

      -- Price tag
      if cardData.price then
        self:_drawPriceTag(cardData.price, CARD_W - 4, CARD_H - 4, captionFont)
      end

      love.graphics.pop()
    end
  end

  -- === Voucher Slot ===
  if self.voucherActive and self.voucherData then
    local vy = GRID_ORIGIN_Y + math.ceil(#self.cards / GRID_COLS) * (CARD_H + GRID_GAP) + GRID_GAP
    love.graphics.setColor(Colors.bg_elevated)
    love.graphics.rectangle("fill", 20, vy, VW - 40, 70, 4, 4)
    love.graphics.setColor(Colors.gold)
    love.graphics.rectangle("line", 20, vy, VW - 40, 70, 4, 4)
    love.graphics.setColor(Colors.text_primary)
    love.graphics.print(self.voucherData.name or "Voucher", labelFont, 32, vy + 10)
    love.graphics.setColor(Colors.text_secondary)
    love.graphics.print(self.voucherData.effect or "", captionFont, 32, vy + 30)
  end

  -- === Bottom Actions ===
  local btnY = VH - 80

  -- Reroll button
  local canReroll = self.money >= self.rerollCost
  self:_drawActionButton(
    "REROLL $" .. self.rerollCost,
    20, btnY, 140, 48,
    canReroll, labelFont
  )

  -- Skip button
  self:_drawActionButton(
    "SKIP",
    VW - 120, btnY, 100, 48,
    true, labelFont
  )

  love.graphics.pop()
end

-- Card placeholder (when card renderer not available)
function ShopScreen:_drawCardPlaceholder(cardData, isHovered)
  -- Shadow
  love.graphics.setColor(0, 0, 0, 0.3)
  love.graphics.rectangle("fill", 3, 3, CARD_W, CARD_H, 4, 4)

  -- Card body
  love.graphics.setColor(Colors.bg_elevated)
  love.graphics.rectangle("fill", 0, 0, CARD_W, CARD_H, 4, 4)

  -- Rarity border
  local rarityColors = {
    Common    = {0.541, 0.541, 0.541},
    Uncommon  = {0.424, 0.624, 1.000},
    Rare      = {0.961, 0.784, 0.259},
    Legendary = {1.000, 0.176, 0.584},
  }
  local rc = rarityColors[cardData.rarity] or rarityColors.Common
  love.graphics.setColor(rc)
  love.graphics.rectangle("line", 0, 0, CARD_W, CARD_H, 4, 4)

  -- Hover highlight
  if isHovered then
    love.graphics.setColor(1, 1, 1, 0.08)
    love.graphics.rectangle("fill", 0, 0, CARD_W, CARD_H, 4, 4)
  end

  -- Card name
  love.graphics.setColor(Colors.text_primary)
  love.graphics.printf(cardData.name or "Card", love.graphics.getFont(),
    6, 12, CARD_W - 12, "center")

  -- Card type label
  love.graphics.setColor(Colors.text_secondary)
  love.graphics.printf(cardData.type or "", love.graphics.getFont(),
    6, CARD_H / 2, CARD_W - 12, "center")
end

-- Price tag overlay
function ShopScreen:_drawPriceTag(price, x, y, font)
  local priceStr = "$" .. tostring(price)
  local tw = font:getWidth(priceStr)
  local pad = 6
  local tagW = tw + pad * 2
  local tagH = 16

  -- Tag bg
  love.graphics.setColor(Colors.bg_panel)
  love.graphics.rectangle("fill", x - tagW, y - tagH, tagW, tagH, 3, 3)

  -- Tag border
  love.graphics.setColor(Colors.gold)
  love.graphics.rectangle("line", x - tagW, y - tagH, tagW, tagH, 3, 3)

  -- Price text
  love.graphics.setColor(Colors.gold)
  love.graphics.print(priceStr, font,
    x - tagW + (tagW - tw) / 2,
    y - tagH + (tagH - font:getHeight()) / 2)
end

-- Action button
function ShopScreen:_drawActionButton(label, x, y, w, h, enabled, font)
  love.graphics.push()

  -- Body
  love.graphics.setColor(enabled and Colors.bg_elevated or Colors.bg_deep)
  love.graphics.rectangle("fill", x, y, w, h, 4, 4)

  -- Border
  love.graphics.setColor(enabled and Colors.gold or Colors.text_dim)
  love.graphics.rectangle("line", x, y, w, h, 4, 4)

  -- Label
  local textColor = enabled and Colors.text_primary or Colors.text_dim
  love.graphics.setColor(textColor)
  local tw = font:getWidth(label)
  local th = font:getHeight()
  love.graphics.print(label, font,
    x + (w - tw) / 2,
    y + (h - th) / 2)

  love.graphics.pop()
end

-- Easing helpers
function ShopScreen:_easeOutBack(t)
  local c1 = 1.70158
  local c3 = c1 + 1
  return 1 + c3 * (t - 1)^3 + c1 * (t - 1)^2
end

function ShopScreen:_easeInQuad(t)
  return t * t
end

-- Refresh shop with new cards
function ShopScreen:refresh(newCards)
  self.cards = newCards or {}
  self.cardsVisible = false
  self._entranceProgress = 0
  self.hoveredCard = nil
  self.selectedCard = nil
end

-- Start exit transition
function ShopScreen:exit()
  self.exiting = true
  self._exitProgress = 0
end

-- Check if exit animation is complete
function ShopScreen:isExitComplete()
  return self.exiting and self._exitProgress >= 1
end

return ShopScreen
