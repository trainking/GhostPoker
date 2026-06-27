# Card Design System

Cards are the visual core of Balatro. Every card type follows a consistent
frame-and-layer system for instant readability.

## Contents

- Layer Order (Bottom to Top)
- Card Types
- Rarity System
- Edition System
- Seal System
- Card States
- Card Rendering Module

## Layer Order (Bottom to Top)

Every card is drawn in this exact layer order:

```
1. Card background fill (rounded rect)
2. Edition effect layer (Foil/Holographic/Polychrome shader)
3. Rarity border (colored outline + optional glow)
4. Card art / illustration (centered in art slot)
5. Enhancement overlay (Bonus/Mult/Stone/Steel/Glass/Lucky/Wild)
6. Card text block (name, effect, numbers)
7. Seal icon (top-right corner if present)
8. Selection / hover highlight
9. Price tag (shop only, bottom-right)
```

## Card Types

### Playing Cards

Standard 52-card deck + enhancements. Grid layout.

**Dimensions**: 71 × 95 pixels (standard poker ratio ~2.5:3.5)
**Corner radius**: 6px pixel corners

```
┌──────────┐
│A         │  ← Rank + suit (top-left)
│   ♥      │  ← Large center suit
│         A│  ← Rank + suit (bottom-right, inverted)
└──────────┘
```

**Enhancement Overlays** (applied on layer 5):
- **Bonus**: +30 chips, gold sparkle dots on card
- **Mult**: +4 multiplier, red glow from edges
- **Wild**: Any suit, rainbow shimmer on suit icon
- **Stone**: +50 chips, gray desaturation + stone texture
- **Steel**: ×1.5 mult, metallic silver sheen
- **Glass**: ×2 mult, 1-in-4 break chance, glass transparency effect
- **Lucky**: +20 mult OR +$20 (1-in-5), green clover sparkle
- **Gold**: +$3 if held at round end, gold foil overlay

### Joker Cards

The signature card type. Wide format, always visible during gameplay.

**Dimensions**: 71 × 95 pixels (same as playing cards)
**Joker slots**: Up to 5 visible in a row (compact when more)

```
┌──────────────┐
│ ╔══════════╗ │  ← Rarity border
│ ║ [Joker  ]║ │  ← Joker illustration
│ ║ [Art    ]║ │
│ ║         ║ │
│ ╠══════════╣ │  ← Divider
│ ║ Joker    ║ │  ← Name
│ ║ +4 Mult  ║ │  ← Effect text
│ ╚══════════╝ │
│              │
│  [Edition]   │  ← Edition indicator (if Foil/Holo/Poly)
└──────────────┘
```

**Joker states**:
- **Normal**: Standard render
- **Disabled** (by boss blind): Grayed out, desaturated, × overlay
- **Sold**: Fade + shrink animation
- **Eternal**: Lock icon in corner, can't be destroyed
- **Rental**: $ icon, costs per round
- **Perishable**: Timer icon, degrades over rounds

### Tarot Cards

Tall mystical cards. Consumable, single-use.

**Dimensions**: 62 × 90 pixels (slightly narrower than playing cards)

```
┌────────┐
│ ╔════╗ │  ← Ornate top border
│ ║ ☽  ║ │  ← Tarot icon
│ ║    ║ │
│ ║ art║ │  ← Tarot illustration
│ ╚════╝ │
│ Tarot  │  ← "TAROT" label
│ Name   │  ← Card name
│ Effect │  ← Effect description
│ [Use]  │  ← Use button (clickable)
└────────┘
```

### Planet Cards

Celestial cards. Boost hand levels.

**Dimensions**: 62 × 90 pixels

```
┌────────┐
│ ╭────╮ │  ← Circular frame
│ │ ☀  │ │  ← Planet icon
│ │    │ │
│ │ art│ │  ← Planet illustration
│ ╰────╯ │
│ Planet │  ← "PLANET" label
│ Name   │  ← Planet name
│ Level ↑│  ← Level up indicator
│ [Use]  │
└────────┘
```

### Spectral Cards

Ghostly, ethereal treatment. Powerful but often with downsides.

**Dimensions**: 62 × 90 pixels

```
┌────────┐
│ ~ ~ ~  │  ← Wavy border
│  ☠ art │  ← Spectral illustration
│ ~ ~ ~  │
│SPECTRAL│  ← Label with ghostly color
│ Name   │
│ Effect │
│ (Cost) │  ← May have non-money cost
│ [Use]  │
└────────┘
```

**Spectral visual treatment**:
- Ghostly cyan/purple color palette
- Subtle floating animation (sine-wave Y offset)
- Border has wavy/ethereal edge
- Semi-transparent background (0.7-0.8 alpha)

## Rarity System

### Visual Hierarchy

| Rarity | Border | Glow | Inner Tint | Particles |
|--------|--------|------|------------|-----------|
| **Common** | 1px `#8a8a8a` | None | None | None |
| **Uncommon** | 2px `#6c9fff` | Faint blue pulse | None | None |
| **Rare** | 2px `#f5c842` | Gold pulse (1.5s cycle) | None | Occasional sparkle |
| **Legendary** | 3px rainbow | Rainbow cycle (3s) | Warm gold wash | Sparkle trail |

### Rarity Rendering

```lua
local Rarity = {
  COMMON    = { border = {0.541, 0.541, 0.541}, glow = nil,          width = 1 },
  UNCOMMON  = { border = {0.424, 0.624, 1.000}, glow = {0,0,1,0.15}, width = 2 },
  RARE      = { border = {0.961, 0.784, 0.259}, glow = {1,0.8,0,0.25},width = 2 },
  LEGENDARY = { border = "rainbow",              glow = {1,0.2,0.6,0.4},width = 3 },
}
```

## Edition System

Editions are applied via shader on layer 2, before rarity border.

### Foil

- Subtle rainbow sheen across card surface
- Hue shift of ±0.05 on R, G, B channels at different frequencies
- Time-based: each channel oscillates at slightly different speeds
- Frequency: R=1.7Hz, G=2.1Hz, B=1.9Hz
- Amplitude: 5-8% shift

```
Foil shader pseudocode:
  r_offset = sin(time * 1.7) * 0.05
  g_offset = sin(time * 2.1 + 1.0) * 0.05
  b_offset = sin(time * 1.9 + 2.0) * 0.05
  output.rgb += vec3(r_offset, g_offset, b_offset)
```

### Holographic

- Pronounced color-shift with horizontal light-sweep band
- Base color cycles through hue wheel (full rotation over 3 seconds)
- Bright horizontal band sweeps top-to-bottom (2s cycle)
- Band is 20% of card height, soft-edged
- Band brightness: +30% on affected pixels

```
Holographic shader pseudocode:
  hue = fract(time / 3.0)
  base_color = hsv2rgb(hue, 0.6, 1.0)
  band_pos = fract(time / 2.0)
  band_mask = smoothstep(band_pos-0.1, band_pos, uv.y)
            * (1.0 - smoothstep(band_pos, band_pos+0.1, uv.y))
  output.rgb = base_color + band_mask * 0.3
```

### Polychrome

- Aggressive full-spectrum color cycling
- Chromatic aberration (RGB split) that shifts over time
- Higher frequency than Foil (2-3x speed)
- RGB channels displaced: R +1.5px, B -1.5px (oscillating)
- Overall saturation boost: +20%

```
Polychrome shader pseudocode:
  time_factor = time * 2.5
  r_uv = uv + vec2(sin(time_factor) * 1.5, 0)
  b_uv = uv + vec2(-sin(time_factor) * 1.5, 0)
  r = texture(tex, r_uv).r
  g = texture(tex, uv).g * (0.8 + 0.2*sin(time_factor*1.3))
  b = texture(tex, b_uv).b
  output.rgb = vec3(r, g, b) * 1.2
```

### Negative

- Invert RGB: `output.rgb = 1.0 - input.rgb`
- Text becomes light on dark
- Card background becomes light
- Rarity border stays colored (masked from inversion)

## Seal System

Seals appear as small icons in the top-right corner of a card:

| Seal | Icon | Color | Effect |
|------|------|-------|--------|
| **Red** | 🔴 circle | `#e74c3c` | Retrigger card 1 time |
| **Blue** | 🔵 circle | `#4a9eff` | Creates planet card if in final hand |
| **Gold** | 🟡 circle | `#f5c842` | Earn $3 if card is in final hand |
| **Purple** | 🟣 circle | `#9b59b6` | Creates tarot card when discarded |

Seal rendering:
- 12×12 pixel icon
- Positioned 4px from top-right corner
- Small glow matching seal color
- Rendered on layer 7 (above text, below selection highlight)

## Card States

Every card must render these states:

| State | Visual Treatment |
|-------|-----------------|
| **Normal** | Standard render |
| **Hover** | Scale 1.05, lift shadow, brightness +10% |
| **Selected** | Glowing border (gold), scale 1.08, elevation shadow |
| **Disabled** | Desaturate 80%, darken 30%, no interaction |
| **Confirming** | Brief flash white (0.1s), then scale to 1.1, return |
| **Destroying** | Shake → shatter particles → fade out (0.4s) |
| **Purchasing** | Lift + coin icon + gold flash → settle (0.3s) |

## Card Rendering Module

```lua
-- Card renderer skeleton
local CardRenderer = {}

function CardRenderer.draw(card, x, y, state, time)
  love.graphics.push()
  love.graphics.translate(x, y)

  -- 1. Background
  love.graphics.setColor(card.colors.bg)
  love.graphics.rectangle("fill", 0, 0, card.width, card.height, 4, 4)

  -- 2. Edition shader
  if card.edition then
    love.graphics.setShader(EditionShaders[card.edition])
    love.graphics.setShaderUniforms(card.editionParams)
  end

  -- 3. Rarity border
  drawRarityBorder(card.rarity, card.width, card.height, time)

  -- 4. Card art
  love.graphics.draw(card.artImage, artX, artY)

  -- 5. Enhancement overlay
  if card.enhancement then
    drawEnhancement(card.enhancement, card.width, card.height)
  end

  -- 6. Text
  love.graphics.setShader() -- reset shader before text
  drawCardText(card)

  -- 7. Seal
  if card.seal then
    drawSeal(card.seal, card.width - 16, 4)
  end

  -- 8. State highlight
  drawStateOverlay(state, card.width, card.height, time)

  -- 9. Price tag
  if card.price then
    drawPriceTag(card.price, card.width - 4, card.height + 4)
  end

  love.graphics.pop()
end

return CardRenderer
```
