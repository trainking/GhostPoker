# UI Components

Reusable Love2D UI component library for Balatro-style interfaces.
Every component follows the dark-background + neon-accent visual language
and uses `dt`-based animations.

## Contents

- Component Architecture
- Button
- Card Component
- Score Display
- Tooltip
- Toast Notification
- Modal Dialog
- Progress Bar
- Deck View
- Tab Bar
- Toggle / Checkbox
- Component Registry
- Component Interaction Rules
- Common Patterns

## Component Architecture

All components follow a consistent pattern:

```lua
-- Component template
local Component = {}
Component.__index = Component

function Component:new(props)
  local this = setmetatable({
    x = props.x or 0,
    y = props.y or 0,
    width = props.width or 100,
    height = props.height or 40,
    state = "normal",  -- normal, hover, press, disabled, selected
    visible = true,
    alpha = 1,
    scale = 1,
    -- tween state
    _hoverAmount = 0,
    _pressAmount = 0,
  }, Component)
  return this
end

function Component:update(dt)
  -- Animate state transitions
  local targetHover = (self.state == "hover" or self.state == "selected") and 1 or 0
  self._hoverAmount = self._hoverAmount + (targetHover - self._hoverAmount) * dt * 10

  local targetPress = (self.state == "press") and 1 or 0
  self._pressAmount = self._pressAmount + (targetPress - self._pressAmount) * dt * 20
end

function Component:draw()
  if not self.visible then return end
  love.graphics.push()
  -- Component-specific drawing
  love.graphics.pop()
end

function Component:contains(px, py)
  return px >= self.x and px <= self.x + self.width
     and py >= self.y and py <= self.y + self.height
end

return Component
```

## 1. Button

### Variants
- **Primary**: Gold border, dark fill, bold text — main actions
- **Secondary**: Gray border, dark fill, smaller text — auxiliary actions
- **Danger**: Red border, dark fill — destructive actions
- **Icon**: Small square/round, icon-only — compact actions
- **Tab**: Rectangular, bottom-border highlight when active

### States
| State | Visual |
|-------|--------|
| Normal | Dark fill, subtle border |
| Hover | Border glows, slight lift (scale 1.03) |
| Press | Squash (scale 0.95), fill lightens |
| Selected | Gold border, persistent glow |
| Disabled | Gray, no border glow, dimmed text |

### Specs
- **Height**: 48px (primary), 36px (secondary), 28px (small)
- **Width**: Content + 32px padding (min 120px)
- **Corner**: 4px pixel corners (rounded via pixel art)
- **Font**: Label level (9-11px bold)

```lua
-- Button component excerpt
function Button:draw()
  love.graphics.push()
  love.graphics.translate(self.x + self.width/2, self.y + self.height/2)

  -- Apply hover/press transforms
  local s = 1 + self._hoverAmount * 0.03 - self._pressAmount * 0.05
  love.graphics.scale(s, s)
  love.graphics.translate(-self.width/2, -self.height/2)

  -- Draw nine-slice background
  local bgSlice = ButtonSlices[self.variant][self.state] or ButtonSlices.default
  drawNineSlice(bgSlice, 0, 0, self.width, self.height)

  -- Draw label with shadow
  love.graphics.setColor(Colors.text_primary)
  drawTextWithShadow(self.label, Fonts.label,
    self.width/2 - Fonts.label:getWidth(self.label)/2,
    self.height/2 - Fonts.label:getHeight()/2,
    Colors.text_primary)

  love.graphics.pop()
end
```

## 2. Card Component

Renders any card type (playing, joker, tarot, planet, spectral).

```lua
-- Card component excerpt
function Card:new(props)
  local this = {
    cardData = props.cardData,  -- Card data object
    x = props.x, y = props.y,
    width = CARD_WIDTH,         -- 71 default
    height = CARD_HEIGHT,       -- 95 default
    state = "normal",
    -- Animation state
    _flipProgress = 0,          -- 0 = face down, 1 = face up
    _liftOffset = 0,
    _glowAmount = 0,
  }
  setmetatable(this, Card)
  return this
end

function Card:draw()
  love.graphics.push()
  love.graphics.translate(self.x + self.width/2, self.y + self.height/2)

  -- Lift on hover/select
  love.graphics.translate(0, -self._liftOffset)

  -- Flip animation (scale X for flip effect)
  local sx = math.cos(self._flipProgress * math.pi)
  love.graphics.scale(math.abs(sx) or 0.001, 1)  -- prevent zero scale
  if sx < 0 then love.graphics.scale(-1, 1) end  -- mirror if needed

  love.graphics.translate(-self.width/2, -self.height/2)

  -- Layer 1: Background
  drawCardBackground(self.cardData, self.width, self.height)

  -- Layer 2: Edition shader
  if self.cardData.edition then
    love.graphics.setShader(EditionShaders[self.cardData.edition])
  end

  -- Layer 3: Rarity border
  drawRarityBorder(self.cardData.rarity, self.width, self.height, love.timer.getTime())

  -- Layer 4: Art
  if self.cardData.art then
    love.graphics.draw(self.cardData.art, artX, artY)
  end

  -- Layer 5-9: Enhancement, Text, Seal, Highlight, Price
  -- (as defined in card-design.md layer order)

  love.graphics.setShader()
  love.graphics.pop()
end
```

## 3. Score Display

The signature score/chip/multiplier panel.

```
┌────────────────────────────────────────┐
│                                        │
│  12,450       350 chips    ×35 mult   │
│  (score)      (blue)       (red)      │
│                                        │
└────────────────────────────────────────┘
```

```lua
function ScoreDisplay:draw()
  love.graphics.push()
  -- Panel background
  drawNineSlice(PanelSlices.score, self.x, self.y, self.width, self.height)

  local cx = self.x + self.width / 2
  local cy = self.y + self.height / 2

  -- Score (center, largest)
  Fonts.score:set()
  local scoreText = formatNumber(self._displayScore)
  drawTextWithGlow(scoreText, Fonts.score,
    cx - Fonts.score:getWidth(scoreText)/2,
    cy - Fonts.score:getHeight()/2,
    Colors.gold, 3)

  -- Chips (left)
  Fonts.label:set()
  local chipsText = formatNumber(self._displayChips) .. " chips"
  love.graphics.setColor(Colors.blue)
  love.graphics.print(chipsText, Fonts.label,
    self.x + 16, self.y + self.height - 22)

  -- Multiplier (right)
  local multText = "×" .. formatNumber(self._displayMult)
  love.graphics.setColor(Colors.red)
  love.graphics.print(multText, Fonts.label,
    self.x + self.width - Fonts.label:getWidth(multText) - 16,
    self.y + self.height - 22)

  love.graphics.pop()
end
```

## 4. Tooltip

Appears on hover after 0.5s delay. Shows card details, prices, descriptions.

```lua
function Tooltip:new(props)
  return setmetatable({
    text = props.text,
    x = props.x, y = props.y,
    width = 200,  -- auto-sized
    height = 60,  -- auto-sized
    visible = false,
    _delayTimer = 0,
    _delayThreshold = 0.5,
    _fadeIn = 0,
  }, Tooltip)
end

function Tooltip:update(dt, mouseX, mouseY, hoverTarget)
  if self._hoverTarget == hoverTarget then
    self._delayTimer = self._delayTimer + dt
  else
    self._delayTimer = 0
    self._hoverTarget = hoverTarget
  end

  self.visible = self._delayTimer >= self._delayThreshold
  self._fadeIn = self._fadeIn + ((self.visible and 1 or 0) - self._fadeIn) * dt * 8

  -- Position near mouse, clamp to screen edges
  self.x = math.min(mouseX + 12, CANVAS_W - self.width - 8)
  self.y = math.min(mouseY + 16, CANVAS_H - self.height - 8)
end

function Tooltip:draw()
  if self._fadeIn < 0.01 then return end
  love.graphics.push()
  love.graphics.setColor(1, 1, 1, self._fadeIn * 0.95)
  -- Dark panel with pixel border
  drawNineSlice(PanelSlices.tooltip, self.x, self.y, self.width, self.height)
  -- Text content
  love.graphics.setColor(Colors.text_primary)
  love.graphics.printf(self.text, Fonts.caption,
    self.x + 6, self.y + 4, self.width - 12, "left")
  love.graphics.pop()
end
```

## 5. Toast Notification

Slide-in notification from top of screen. Auto-dismisses after 2s.

```lua
-- Toast types and their colors
local ToastType = {
  info    = { bg = {0.071, 0.071, 0.118}, border = Colors.blue },
  success = { bg = {0.071, 0.118, 0.071}, border = Colors.green },
  warning = { bg = {0.118, 0.102, 0.071}, border = Colors.orange },
  error   = { bg = {0.118, 0.071, 0.071}, border = Colors.red },
  reward  = { bg = {0.118, 0.102, 0.071}, border = Colors.gold },
}
```

## 6. Modal Dialog

Dark overlay + centered panel. Blocks interaction with background.

```lua
function Modal:draw()
  -- Overlay
  love.graphics.setColor(0, 0, 0, 0.6 * self._fadeIn)
  love.graphics.rectangle("fill", 0, 0, CANVAS_W, CANVAS_H)

  -- Panel
  love.graphics.setColor(1, 1, 1, self._fadeIn)
  local px = (CANVAS_W - self.width) / 2
  local py = (CANVAS_H - self.height) / 2 + self._slideOffset
  drawNineSlice(PanelSlices.modal, px, py, self.width, self.height)

  -- Title
  love.graphics.setColor(Colors.text_primary)
  drawTextWithShadow(self.title, Fonts.heading,
    px + (self.width - Fonts.heading:getWidth(self.title))/2,
    py + 16, Colors.text_primary)

  -- Content / children rendered here
end
```

## 7. Progress Bar

Used for blind progress, round progress, boss timers.

```lua
function ProgressBar:draw()
  -- Track
  love.graphics.setColor(Colors.bg_deep)
  love.graphics.rectangle("fill", self.x, self.y, self.width, self.height, 2, 2)

  -- Fill
  local fillWidth = self.width * math.min(self.progress, 1.0)
  love.graphics.setColor(self.fillColor)
  love.graphics.rectangle("fill", self.x, self.y, fillWidth, self.height, 2, 2)

  -- Glow edge at fill tip
  if self.progress > 0 and self.progress < 1 then
    love.graphics.setColor(self.fillColor[1], self.fillColor[2], self.fillColor[3], 0.4)
    love.graphics.rectangle("fill", self.x + fillWidth - 4, self.y, 8, self.height)
  end

  -- Border
  love.graphics.setColor(Colors.text_dim)
  love.graphics.rectangle("line", self.x, self.y, self.width, self.height)
end
```

## 8. Deck View

Grid of mini card-backs showing remaining deck.

```lua
-- 5 columns, scrollable rows
-- Each mini-card: 20×28px
-- Gap: 2px
-- Selected cards: highlighted border
```

## 9. Tab Bar

Horizontal tab selector.

```lua
function TabBar:draw()
  for i, tab in ipairs(self.tabs) do
    local tx = self.x + (i-1) * (self.tabWidth + self.gap)
    local isActive = (i == self.activeIndex)

    -- Tab background
    love.graphics.setColor(isActive and Colors.bg_elevated or Colors.bg_panel)
    love.graphics.rectangle("fill", tx, self.y, self.tabWidth, self.height, 3, 3)

    -- Active underline
    if isActive then
      love.graphics.setColor(Colors.gold)
      love.graphics.rectangle("fill", tx + 4, self.y + self.height - 3,
        self.tabWidth - 8, 3)
    end

    -- Label
    love.graphics.setColor(isActive and Colors.text_primary or Colors.text_secondary)
    Fonts.label:set()
    love.graphics.print(tab.label, Fonts.label,
      tx + (self.tabWidth - Fonts.label:getWidth(tab.label))/2,
      self.y + (self.height - Fonts.label:getHeight())/2)
  end
end
```

## 10. Toggle / Checkbox

On/off switch for settings.

```
OFF: [  ] (dark box, no fill)
ON:  [✓] (dark box, gold checkmark)
Hover: border glows slightly
```

## Component Registry

Manage all UI components through a registry for update/draw/input routing:

```lua
local UIRegistry = {}
UIRegistry.components = {}

function UIRegistry.add(component)
  table.insert(UIRegistry.components, component)
  return component
end

function UIRegistry.updateAll(dt)
  for _, c in ipairs(UIRegistry.components) do
    if c.update then c:update(dt) end
  end
end

function UIRegistry.drawAll()
  -- Sort by z-index before drawing
  table.sort(UIRegistry.components, function(a, b)
    return (a.z or 0) < (b.z or 0)
  end)
  for _, c in ipairs(UIRegistry.components) do
    if c.draw then c:draw() end
  end
end

function UIRegistry.mousepressed(x, y, button)
  -- Route to topmost component containing point
  for i = #UIRegistry.components, 1, -1 do
    local c = UIRegistry.components[i]
    if c.contains and c:contains(x, y) and c.onPress then
      c:onPress(x, y, button)
      return true  -- consumed
    end
  end
  return false
end

return UIRegistry
```

## Component Interaction Rules

1. **Click target**: Topmost visible component consumes the event.
2. **Hover state**: Only one component in hover state at a time.
3. **Tab order**: For keyboard navigation, components have an optional
   `tabIndex` property. Tab cycles forward, Shift+Tab backward.
4. **Focus indicator**: Glowing border on focused component (controller
   / keyboard navigation).
5. **Disabled components**: Do not receive hover/click/focus events.
6. **Tooltips**: Only the hovered component's tooltip shows.

## Common Patterns

### Conditional draw (no wasted rendering)

```lua
function Component:draw()
  if not self.visible then return end
  if self.alpha <= 0.01 then return end
  -- ...
end
```

### Nine-slice draw helper

```lua
function drawNineSlice(image, x, y, w, h, cornerSize)
  cornerSize = cornerSize or 6
  -- Render 9 quads from the slice image
  -- (full implementation in pixel-art-guide.md)
end
```

### Compound components

Build complex UI from simple components:

```lua
-- Card with tooltip
local card = Card:new({...})
local tooltip = Tooltip:new({text = card.effectDescription})
card.tooltip = tooltip

-- Button bar
local buttonBar = {
  Button:new({label = "Play", variant = "primary", ...}),
  Button:new({label = "Discard", variant = "secondary", ...}),
  Button:new({label = "Sort", variant = "icon", ...}),
}
```
