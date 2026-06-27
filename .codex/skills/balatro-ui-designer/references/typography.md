# Balatro Typography System

Balatro uses bold pixel-serif fonts for a retro casino-card aesthetic.
Typography is the second most important visual element after cards.

## Contents

- Font Selection
- Type Scale
- Text Effects
- Text Placement & Layout
- Accessibility Notes
- Love2D Implementation
- Anti-Patterns

## Font Selection

### Primary Font Style

Balatro uses a bold pixel-serif typeface reminiscent of classic casino
signage and playing card typography. The key characteristics:

- **Serif pixel font** with strong weight contrast
- **Chunky terminals** (ball-shaped stroke endings)
- **Tight letter spacing** (1-2px tracking)
- **Clear numbers** with distinct glyphs (1 vs l, 0 vs O)
- **All-caps for UI labels**, mixed case for card text

### Recommended Font Assets

These pixel fonts approximate the Balatro style. Choose based on what's
available:

| Font | Size Range | Best For |
|------|------------|----------|
| m6x11 plus | 11px | UI labels, button text, card stats |
| Pico-8 Serif | 8-16px | Card effect text, tooltips |
| Mini Pixel | 7-14px | Small UI, deck counts, values |
| Pixel Operator | 8-16px | Monospaced numbers, score |
| Press Start 2P | 8px (too large, avoid) | Only for title screens |

**Important**: The font must include the card suit symbols
(♥ ♦ ♣ ♠) and common poker symbols.

### Font Atlas Format

Use a sprite-sheet font atlas with `love.graphics.newImageFont`:

```lua
-- Load pixel font from image atlas
local font_image = love.graphics.newImage("assets/fonts/m6x11.png")
local font_glyphs = " abcdefghijklmnopqrstuvwxyz" ..
                     "ABCDEFGHIJKLMNOPQRSTUVWXYZ" ..
                     "0123456789!?,.:;'\"-+=()[]{}<>/\\|@#$%^&*_" ..
                     "♥♦♣♠×★♪"
local font = love.graphics.newImageFont(font_image, font_glyphs)
```

The glyph string defines the character order in the sprite sheet.
Characters are rendered left-to-right in the image, monospaced by
dividing image width by character count.

## Type Scale

| Level | Size (px) | Weight | Usage |
|-------|-----------|--------|-------|
| **Hero** | 48-64 | Bold | Game title, win/loss result |
| **Display** | 32-40 | Bold | Screen titles, ante number |
| **Score** | 24-32 | Bold Mono | Current score, chips, multiplier |
| **Heading** | 18-22 | Bold | Section labels, card names |
| **Body** | 11-14 | Regular | Card effect text, descriptions |
| **Label** | 9-11 | Bold | Button text, UI labels, tabs |
| **Caption** | 7-8 | Regular | Small counts, deck info |

## Text Effects

### Drop Shadow

Every UI text should have a 1-2px dark drop shadow for readability
against varied backgrounds:

```lua
local function drawTextWithShadow(text, font, x, y, color, shadowOffset)
  shadowOffset = shadowOffset or 1
  -- Shadow passes
  love.graphics.setColor(0, 0, 0, 0.5)
  love.graphics.print(text, font, x + shadowOffset, y + shadowOffset)
  -- Main text
  love.graphics.setColor(color)
  love.graphics.print(text, font, x, y)
end
```

### Outline (Titles Only)

Titles and hero text use a 4-direction outline for extra punch:

```lua
local function drawTextWithOutline(text, font, x, y, color, outlineColor)
  outlineColor = outlineColor or {0, 0, 0, 0.6}
  local offsets = {{-1,0},{1,0},{0,-1},{0,1}}
  love.graphics.setColor(outlineColor)
  for _, off in ipairs(offsets) do
    love.graphics.print(text, font, x + off[1], y + off[2])
  end
  love.graphics.setColor(color)
  love.graphics.print(text, font, x, y)
end
```

### Neon Glow (Special Elements)

Gold text (score, money) and edition names get a soft glow:

- Draw text at larger size, low alpha, expanded offset
- Layer 3-4 times with decreasing alpha
- Final pass: full opacity, correct size

### Color Tinting

Numbers use color to encode meaning:

- **Score totals**: Gold `#f5c842`
- **Chips added**: Blue `#4a9eff`
- **Multiplier**: Red `#e74c3c`
- **Money gained**: Green `#2ecc71`
- **Money spent**: Red `#e74c3c`
- **Damage/penalty**: Red flash

## Text Placement & Layout

### Alignment

- **Score numbers**: Right-aligned for digit consistency
- **Card names**: Centered on card
- **Button text**: Centered in button
- **Body text**: Left-aligned with consistent padding
- **Stat labels**: Left-aligned, values right-aligned

### Maximum Line Lengths

- Card effect text: max 28 characters before wrap
- Tooltip: max 40 characters before wrap
- Toast message: max 50 characters before truncation
- Modal body: max 52 characters before wrap

### Line Height

- Body text: 1.4x font size
- Card text: 1.2x font size (tight on cards)
- UI labels: 1.0x font size (single line)

## Accessibility Notes

- High contrast mode: increase text-primary to `(1,1,1,1)` and use
  thicker outlines.
- Screen reader placeholders: provide text descriptions for all
  card art (for future accessibility implementations).
- Don't rely on color alone for meaning — pair with icons and
  position.

## Love2D Implementation

```lua
-- Font manager module
local FontManager = {}

local fonts = {}

function FontManager.load(assetPath)
  -- Load multiple sizes from atlas or different font files
  fonts.hero    = love.graphics.newImageFont(assetPath .. "font_48.png", glyphs)
  fonts.display = love.graphics.newImageFont(assetPath .. "font_32.png", glyphs)
  fonts.score   = love.graphics.newImageFont(assetPath .. "font_24_mono.png", glyphs_mono)
  fonts.heading = love.graphics.newImageFont(assetPath .. "font_18.png", glyphs)
  fonts.body    = love.graphics.newImageFont(assetPath .. "font_11.png", glyphs)
  fonts.label   = love.graphics.newImageFont(assetPath .. "font_9.png", glyphs)
  fonts.caption = love.graphics.newImageFont(assetPath .. "font_7.png", glyphs)
end

function FontManager.get(level)
  return fonts[level] or fonts.body
end

function FontManager.set(level)
  love.graphics.setFont(fonts[level] or fonts.body)
end

return FontManager
```

## Anti-Patterns

- ❌ Using `love.graphics.newFont(n)` with system TTF as final UI
- ❌ Mixing anti-aliased vectors with pixel art
- ❌ Using all-caps for body/card text (use for labels only)
- ❌ Font sizes that don't align to pixel grid (use integer sizes)
- ❌ White text on dark without shadow — reduces readability
- ❌ More than 3 font sizes on one screen
- ❌ Changing font family mid-screen
