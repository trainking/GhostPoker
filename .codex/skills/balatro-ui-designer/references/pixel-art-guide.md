# Pixel Art Guide for Balatro UI

All visual assets in Balatro use pixel art. This guide covers the technical
and stylistic standards for pixel-art UI assets.

## Contents

- Art Direction
- Asset Specifications
- Color Ramp Rules
- Nine-Slice Scaling
- Sprite Sheet Organization
- Drawing Pixel Art in Love2D
- Asset Checklist

## Art Direction

Balatro's pixel art style:

- **Resolution**: Assets designed at native pixel scale (no downscaling from
  high-res).
- **Palette**: Limited palettes per asset (8-16 colors max). Consistent
  ramps across the game.
- **Outlines**: Dark outlines (1px) for readability at small sizes.
- **Shading**: Flat or 2-3 shade levels. No dithering in UI elements;
  minimal dithering in backgrounds.
- **Anti-aliasing**: Manual pixel AA only where critical. No automated AA.
- **Style era**: Late-80s/early-90s arcade + casino machine pixel art.

## Asset Specifications

### Card Art (Joker Illustrations)

| Property | Spec |
|----------|------|
| Resolution | 48 × 56 pixels |
| Colors | 8-12 max |
| Outline | 1px dark outline around subject |
| Background | Transparent (card bg shows through) |
| File format | PNG, indexed color encouraged |

### Card Backs

| Property | Spec |
|----------|------|
| Resolution | 71 × 95 pixels |
| Colors | 4-8 (pattern-based) |
| Design | Repeating geometric or card motif |
| States | Default, selected (brighter), disabled (dark) |

### Suit & Rank Icons

| Property | Spec |
|----------|------|
| Resolution | 12 × 12 pixels (suit), 8 × 10 (rank) |
| Colors | 2-3 (suit color + black + highlight) |
| Suits | ♥ ♦ ♣ ♠ — distinct, readable at small size |

### Seal Icons

| Property | Spec |
|----------|------|
| Resolution | 12 × 12 pixels |
| Colors | 2-3 (seal color + white + shadow) |
| Types | Red, Blue, Gold, Purple circles with inner icons |

### UI Buttons

| Property | Spec |
|----------|------|
| Resolution | Variable (nine-slice scalable) |
| Corners | 6×6 pixel corner pieces |
| Border | 1px gold/dark outline |
| Fill | Dark gradient (top-down, 2-3 shade steps) |
| States | Normal, hover (brighter), press (darker), disabled (gray) |

### Panels & Frames

| Property | Spec |
|----------|------|
| Construction | Nine-slice for scalable panels |
| Border | 1-2px matching theme |
| Corner style | Pixel-perfect, no anti-aliased curves |
| Fill | Solid or subtle 2-step gradient |

### Icons (Gameplay)

| Property | Spec |
|----------|------|
| Resolution | 16×16 or 24×24 |
| Colors | 3-6 max |
| Style | Clear silhouette, 1px outline |

### Particle Textures

| Property | Spec |
|----------|------|
| Resolution | 4×4 to 8×8 |
| Colors | 1-3 (often white + glow color) |
| Types | Square (chip), circle (sparkle), star (legendary) |

## Color Ramp Rules

For each asset, define a color ramp:

```
Base color → Shadow (×0.6 brightness) → Highlight (×1.4 brightness)
            → Outline (darkest, ~×0.3)
```

- **No pillow shading**: Light source consistent from top-left.
- **No banding**: Hue-shift shadows (colder) and highlights (warmer),
  don't just darken/lighten.
- **Outline consistency**: All card art uses the same outline color
  (`#1a1a2e` or similar dark card-bg tone).

## Nine-Slice Scaling

UI panels and buttons use nine-slice for resolution-independent sizing:

```lua
-- Nine-slice quad generation
local function nineSliceQuad(image, x, y, w, h, cornerSize)
  local iw, ih = image:getDimensions()
  local c = cornerSize

  -- Quads: top-left, top-center, top-right,
  --         mid-left, mid-center, mid-right,
  --         bot-left, bot-center, bot-right

  local quads = {
    -- Top-left (fixed size)
    { src = {0,0,c,c},         dst = {x,y,c,c} },
    -- Top-center (stretch X)
    { src = {c,0,iw-2*c,c},    dst = {x+c,y,w-2*c,c} },
    -- Top-right (fixed size)
    { src = {iw-c,0,c,c},      dst = {x+w-c,y,c,c} },
    -- Mid-left (stretch Y)
    { src = {0,c,c,ih-2*c},    dst = {x,y+c,c,h-2*c} },
    -- Mid-center (stretch both)
    { src = {c,c,iw-2*c,ih-2*c}, dst = {x+c,y+c,w-2*c,h-2*c} },
    -- Mid-right (stretch Y)
    { src = {iw-c,c,c,ih-2*c}, dst = {x+w-c,y+c,c,h-2*c} },
    -- Bottom-left (fixed)
    { src = {0,ih-c,c,c},      dst = {x,y+h-c,c,c} },
    -- Bottom-center (stretch X)
    { src = {c,ih-c,iw-2*c,c}, dst = {x+c,y+h-c,w-2*c,c} },
    -- Bottom-right (fixed)
    { src = {iw-c,ih-c,c,c},   dst = {x+w-c,y+h-c,c,c} },
  }

  for _, q in ipairs(quads) do
    love.graphics.draw(image,
      love.graphics.newQuad(
        q.src[1], q.src[2], q.src[3], q.src[4],
        iw, ih
      ),
      q.dst[1], q.dst[2], 0,
      q.dst[3] / q.src[3], q.dst[4] / q.src[4]
    )
  end
end
```

## Sprite Sheet Organization

Group related assets into sprite sheets for efficient rendering:

```
assets/sprites/
├── cards.png          # Playing card faces (52+ cards)
├── jokers.png         # Joker illustrations (all jokers)
├── ui.png             # Buttons, panels, frames (nine-slice)
├── icons.png          # Suits, seals, edition markers
├── particles.png      # Particle textures
├── tarots.png         # Tarot card art
├── planets.png        # Planet card art
├── spectral.png       # Spectral card art
├── backgrounds.png    # Screen backgrounds
└── fonts/
    ├── m6x11.png      # Font atlas
    └── m6x11_bold.png
```

**Sheet rules:**
- Fixed cell size per sheet type
- 2px padding between cells (prevents edge bleeding)
- Power-of-2 sheet dimensions (512, 1024, 2048)
- Index by row/col (not pixel coords)

## Drawing Pixel Art in Love2D

```lua
-- CRITICAL: Disable linear filtering for pixel art
local function loadPixelImage(path)
  local image = love.graphics.newImage(path)
  image:setFilter("nearest", "nearest")
  return image
end

-- All pixel art images MUST use nearest-neighbor filtering.
-- Linear filtering destroys pixel art readability.

-- In love.load:
love.graphics.setDefaultFilter("nearest", "nearest")
```

### Pixel-Perfect Rendering

```lua
-- When scaling pixel art, use integer scale factors
local scale = math.floor(screenHeight / CANVAS_H)

-- Avoid subpixel positioning — round to integers
local function drawPixelArt(image, x, y, r, sx, sy)
  love.graphics.draw(image,
    math.floor(x), math.floor(y),
    r or 0,
    sx or 1, sy or sx or 1
  )
end
```

## Asset Checklist

Before using a pixel art asset:

- [ ] Nearest-neighbor filtering enabled
- [ ] Integer scaling (no fractional scale)
- [ ] Rounded pixel positions (no subpixel blur)
- [ ] Color palette consistent with game's color system
- [ ] 1px dark outline for readability (cards, icons)
- [ ] Correct resolution for asset type
- [ ] Nine-slice capable (UI panels/buttons)
- [ ] Sprite sheet properly indexed
- [ ] File format: PNG with transparency where needed
