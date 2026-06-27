# Balatro Color Palette

The Balatro color system is built around a dark, neon-lit casino aesthetic
with warm retro-pixel undertones. Every color serves a specific semantic
purpose. Never introduce arbitrary colors — choose from the defined roles
or extend the palette through tint/shade of existing colors.

## Contents

- Design Principle
- Base Palette
- Color Usage Rules
- CRT Color Adjustments
- LÖVE 11.x Helper

## Design Principle

> Dark backgrounds (luminance 5-15%), mid-tone panels (15-30%), bright
> interactive elements (70-100%). The contrast creates visual hierarchy
> and the neon-casino mood.

## Base Palette

### Backgrounds

| Token | Hex | LÖVE 11.x (r,g,b) | Usage |
|-------|-----|-------------------|-------|
| `bg-deep` | `#0a0a14` | `0.039, 0.039, 0.078` | Deepest background, main board |
| `bg-panel` | `#12121e` | `0.071, 0.071, 0.118` | Panel base, card back |
| `bg-elevated` | `#1a1a2e` | `0.102, 0.102, 0.180` | Elevated panels, modals |
| `bg-surface` | `#222240` | `0.133, 0.133, 0.251` | Card surfaces, input fields |

### Accent Colors

| Token | Hex | LÖVE 11.x (r,g,b) | Usage |
|-------|-----|-------------------|-------|
| `gold` | `#f5c842` | `0.961, 0.784, 0.259` | Score, money, legendary, premium |
| `gold-dark` | `#c49a1a` | `0.769, 0.604, 0.102` | Gold shadow/outline |
| `red` | `#e74c3c` | `0.906, 0.298, 0.235` | Multiplier, hearts, danger, delete |
| `red-dark` | `#a82320` | `0.659, 0.137, 0.125` | Red shadow/outline |
| `blue` | `#4a9eff` | `0.290, 0.620, 1.000` | Chips, spades, info, links |
| `blue-dark` | `#2563a8` | `0.145, 0.388, 0.659` | Blue shadow/outline |
| `green` | `#2ecc71` | `0.180, 0.800, 0.443` | Money, clubs, success, buy |
| `green-dark` | `#1a8a45` | `0.102, 0.541, 0.271` | Green shadow/outline |
| `purple` | `#9b59b6` | `0.608, 0.349, 0.714` | Rare, spectral, mystery, tarot |
| `purple-dark` | `#6c3483` | `0.424, 0.204, 0.514` | Purple shadow/outline |
| `cyan` | `#00f0ff` | `0.000, 0.941, 1.000` | Holographic, tech, boosters |
| `neon-pink` | `#ff2d95` | `1.000, 0.176, 0.584` | Polychrome, special edition |
| `orange` | `#f39c12` | `0.953, 0.612, 0.071` | Warning, uncommon, diamonds |

### Text Colors

| Token | Hex | LÖVE 11.x (r,g,b) | Usage |
|-------|-----|-------------------|-------|
| `text-primary` | `#f5f0e8` | `0.961, 0.941, 0.910` | Primary body text |
| `text-secondary` | `#b8b0a0` | `0.722, 0.690, 0.627` | Secondary, descriptions |
| `text-dim` | `#6a6560` | `0.416, 0.396, 0.376` | Disabled, placeholder |
| `text-inverse` | `#0a0a14` | `0.039, 0.039, 0.078` | Text on bright backgrounds |

### Rarity Colors

| Rarity | Border Color | Glow Color | Inner Tint |
|--------|-------------|------------|------------|
| Common | `#8a8a8a` (gray) | None | None |
| Uncommon | `#6c9fff` (blue) | Subtle `#4a9eff` 20% | None |
| Rare | `#f5c842` (gold) | `#f5c842` 30% pulse | None |
| Legendary | Rainbow cycle | `#ff2d95` 50% sparkle | Subtle gold wash |

### Suit Colors

| Suit | Primary | Dark | Glow |
|------|---------|------|------|
| Hearts ♥ | `#e74c3c` | `#a82320` | `#ff6b6b` |
| Diamonds ♦ | `#f39c12` | `#c0780a` | `#ffb347` |
| Clubs ♣ | `#2ecc71` | `#1a8a45` | `#5dff9e` |
| Spades ♠ | `#4a9eff` | `#2563a8` | `#80c4ff` |

### Edition Colors (Shader Targets)

| Edition | Primary Hue | Secondary | Effect |
|---------|-------------|-----------|--------|
| Foil | Subtle rainbow | n/a | `sin(time*2)*0.1` hue shift across R/G/B channels |
| Holographic | Full spectrum | `#00f0ff` highlight | Color wheel sweep + light band |
| Polychrome | `#ff2d95` → `#00f0ff` | Full cycle | Aggressive color cycling + chromatic aberration |
| Negative | Inverted palette | `#f5f0e8` text | Invert RGB, dark→light, light→dark |

## Color Usage Rules

1. **Foreground/background contrast ratio**: Minimum 4.5:1 for text, 3:1 for
   large text (score, titles).
2. **Never use pure black** `(0,0,0)` — use `bg-deep` for "black".
3. **Never use pure white** `(1,1,1)` — use `text-primary` for "white".
4. **Gold is reserved** for premium/value elements: score, money, legendary.
   Don't use gold for common UI chrome.
5. **Red means multiplier or danger** — never use red for neutral info.
6. **Blue means chips or info** — never use blue for destructive actions.
7. **Suit colors are only for card suits** — don't use them for general UI.

## CRT Color Adjustments

When applying CRT post-processing:

- Overall contrast: +5-10%
- Saturation: +5%
- Black point: lifted slightly (scanlines visible)
- Bloom threshold: 0.7 (only bright elements bloom)
- Chromatic aberration: 0.5-1.5px RGB split at screen edges

## LÖVE 11.x Helper

```lua
-- Convert hex to LÖVE 11.x color table
local function hexToLove(hex)
  hex = hex:gsub("#", "")
  return {
    tonumber("0x" .. hex:sub(1,2)) / 255,
    tonumber("0x" .. hex:sub(3,4)) / 255,
    tonumber("0x" .. hex:sub(5,6)) / 255,
    1.0
  }
end

-- Named color accessor
local Colors = {
  bg_deep    = {0.039, 0.039, 0.078, 1},
  bg_panel   = {0.071, 0.071, 0.118, 1},
  bg_elevated = {0.102, 0.102, 0.180, 1},
  gold       = {0.961, 0.784, 0.259, 1},
  red        = {0.906, 0.298, 0.235, 1},
  blue       = {0.290, 0.620, 1.000, 1},
  green      = {0.180, 0.800, 0.443, 1},
  purple     = {0.608, 0.349, 0.714, 1},
  cyan       = {0.000, 0.941, 1.000, 1},
  neon_pink  = {1.000, 0.176, 0.584, 1},
  text_primary   = {0.961, 0.941, 0.910, 1},
  text_secondary = {0.722, 0.690, 0.627, 1},
  text_dim    = {0.416, 0.396, 0.376, 1},
}

return Colors
```
