# Love2D Implementation Guide

How to implement the Balatro UI design system in Love2D 11.x with proper
canvas architecture, shaders, batching, and performance.

## Contents

- Project Structure
- Canvas Architecture
- Shader System
- Sprite Batching
- Performance Guidelines
- conf.lua Template
- Virtual Canvas Scaling

## Project Structure

```
game/
├── main.lua              # Entry point, love callbacks
├── conf.lua              # LÖVE config, virtual canvas
├── src/
│   ├── colors.lua        # Color palette module
│   ├── fonts.lua         # Font loading/management
│   ├── layout.lua        # Layout helpers, virtual canvas
│   ├── assets.lua        # Asset loading/caching
│   ├── tween.lua         # Tween/animation system
│   ├── particles.lua     # Particle system
│   ├── shaders.lua       # Shader management
│   ├── postprocess.lua   # CRT/post-processing stack
│   ├── ui/
│   │   ├── init.lua      # UI registry
│   │   ├── button.lua
│   │   ├── card.lua
│   │   ├── score.lua
│   │   ├── tooltip.lua
│   │   ├── toast.lua
│   │   ├── modal.lua
│   │   ├── progress.lua
│   │   └── tabbar.lua
│   ├── screens/
│   │   ├── menu.lua
│   │   ├── gameplay.lua
│   │   ├── shop.lua
│   │   ├── blindselect.lua
│   │   ├── collection.lua
│   │   └── result.lua
│   └── canvas_layers.lua # Canvas layer management
└── assets/
    ├── sprites/           # Sprite sheets
    └── fonts/             # Font atlases
```

## Canvas Architecture

Balatro uses a multi-canvas layer system to minimize redraws:

```lua
-- canvas_layers.lua
local CanvasLayers = {}

function CanvasLayers.init()
  local VW, VH = 540, 960  -- Virtual canvas size

  CanvasLayers.background = love.graphics.newCanvas(VW, VH)
  CanvasLayers.gameplay    = love.graphics.newCanvas(VW, VH)
  CanvasLayers.ui          = love.graphics.newCanvas(VW, VH)
  CanvasLayers.overlay     = love.graphics.newCanvas(VW, VH)
  CanvasLayers.final       = love.graphics.newCanvas(VW, VH)  -- post-processed output

  -- Set filtering for all canvases
  for _, canvas in pairs(CanvasLayers) do
    if type(canvas) == "userdata" then
      canvas:setFilter("nearest", "nearest")
    end
  end
end

function CanvasLayers.beginLayer(layer)
  love.graphics.setCanvas(layer)
  love.graphics.clear()
end

function CanvasLayers.endLayer()
  love.graphics.setCanvas()
end

-- Redraw a layer only when its content changes
function CanvasLayers.redrawBackground(backgroundData)
  CanvasLayers.beginLayer(CanvasLayers.background)
  -- Draw dark background, vignette, static elements
  love.graphics.setColor(Colors.bg_deep)
  love.graphics.rectangle("fill", 0, 0, 540, 960)
  -- ... additional background elements
  CanvasLayers.endLayer()
end

return CanvasLayers
```

### Render Pipeline (love.draw)

```lua
function love.draw()
  -- 1. Clear final canvas
  love.graphics.setCanvas(CanvasLayers.final)
  love.graphics.clear()

  -- 2. Composite layers bottom-to-top
  love.graphics.setColor(1, 1, 1, 1)
  love.graphics.draw(CanvasLayers.background)
  love.graphics.draw(CanvasLayers.gameplay)
  love.graphics.draw(CanvasLayers.ui)
  love.graphics.draw(CanvasLayers.overlay)

  love.graphics.setCanvas()

  -- 3. Apply post-processing to final canvas
  if PostProcess.enabled then
    PostProcess.apply(CanvasLayers.final)
  end

  -- 4. Scale and draw final output to screen
  love.graphics.setColor(1, 1, 1, 1)
  local scale, ox, oy = calculateLetterboxScale()
  love.graphics.draw(CanvasLayers.final, ox, oy, 0, scale, scale)
end
```

## Shader System

### Edition Shaders

```lua
-- shaders.lua
local Shaders = {}

-- Foil shader: subtle rainbow sheen
Shaders.foil = love.graphics.newShader([[
  extern float time;
  vec4 effect(vec4 color, Image tex, vec2 tex_coords, vec2 screen_coords) {
    vec4 pixel = Texel(tex, tex_coords);
    float r = sin(time * 1.7) * 0.05;
    float g = sin(time * 2.1 + 1.0) * 0.05;
    float b = sin(time * 1.9 + 2.0) * 0.05;
    pixel.r += r;
    pixel.g += g;
    pixel.b += b;
    return pixel * color;
  }
]])

-- Holographic shader: color sweep + light band
Shaders.holographic = love.graphics.newShader([[
  extern float time;
  extern float cardWidth;
  extern float cardHeight;

  vec3 hsv2rgb(vec3 c) {
    vec4 K = vec4(1.0, 2.0/3.0, 1.0/3.0, 3.0);
    vec3 p = abs(fract(c.xxx + K.xyz) * 6.0 - K.www);
    return c.z * mix(K.xxx, clamp(p - K.xxx, 0.0, 1.0), c.y);
  }

  vec4 effect(vec4 color, Image tex, vec2 tex_coords, vec2 screen_coords) {
    vec4 pixel = Texel(tex, tex_coords);

    // Color cycle based on time
    float hue = fract(time / 3.0);
    vec3 baseColor = hsv2rgb(vec3(hue, 0.6, 1.0));

    // Sweeping light band
    float band = fract(time / 2.0);
    float dist = abs(tex_coords.y - band);
    float bandMask = 1.0 - smoothstep(0.0, 0.2, dist);

    pixel.rgb = mix(pixel.rgb, baseColor, 0.3);
    pixel.rgb += bandMask * 0.3;

    return pixel * color;
  }
]])

-- Polychrome shader: aggressive color + chromatic aberration
Shaders.polychrome = love.graphics.newShader([[
  extern float time;
  extern float cardWidth;
  extern float cardHeight;

  vec4 effect(vec4 color, Image tex, vec2 tex_coords, vec2 screen_coords) {
    float t = time * 2.5;
    float pixelW = 1.0 / cardWidth;

    // Chromatic aberration: RGB split
    float rOffset = sin(t) * 1.5 * pixelW;
    float bOffset = -sin(t) * 1.5 * pixelW;

    float r = Texel(tex, tex_coords + vec2(rOffset, 0)).r;
    float g = Texel(tex, tex_coords).g * (0.8 + 0.2 * sin(t * 1.3));
    float b = Texel(tex, tex_coords + vec2(bOffset, 0)).b;

    return vec4(r, g, b, 1.0) * color * 1.2;
  }
]])

-- Negative shader: invert with mask for border
Shaders.negative = love.graphics.newShader([[
  vec4 effect(vec4 color, Image tex, vec2 tex_coords, vec2 screen_coords) {
    vec4 pixel = Texel(tex, tex_coords);
    // Invert RGB but keep alpha
    pixel.rgb = 1.0 - pixel.rgb;
    return pixel * color;
  }
]])

return Shaders
```

### Post-Processing (CRT Effect)

```lua
-- postprocess.lua
local PostProcess = {}
PostProcess.enabled = true

PostProcess.scanlines = love.graphics.newShader([[
  extern float time;
  extern float intensity;
  vec4 effect(vec4 color, Image tex, vec2 tex_coords, vec2 screen_coords) {
    vec4 pixel = Texel(tex, tex_coords);

    // Scanlines
    float scanline = sin(screen_coords.y * 2.5) * 0.04 * intensity;
    pixel.rgb -= scanline;

    // Subtle vignette
    vec2 uv = tex_coords - 0.5;
    float vignette = 1.0 - dot(uv, uv) * 0.5;
    pixel.rgb *= vignette;

    return pixel;
  }
]])

PostProcess.bloom = love.graphics.newShader([[
  extern float threshold;
  extern float intensity;
  vec4 effect(vec4 color, Image tex, vec2 tex_coords, vec2 screen_coords) {
    vec4 pixel = Texel(tex, tex_coords);

    // Bloom: bright areas bleed slightly
    float brightness = (pixel.r + pixel.g + pixel.b) / 3.0;
    if (brightness > threshold) {
      float bleed = (brightness - threshold) * intensity;
      pixel.rgb += bleed * 0.2;
    }

    return pixel;
  }
]])

function PostProcess.apply(canvas)
  -- Apply in order: bloom → scanlines → chromatic aberration
  love.graphics.setShader(PostProcess.bloom)
  PostProcess.bloom:send("threshold", 0.7)
  PostProcess.bloom:send("intensity", 0.3)
  love.graphics.draw(canvas)

  -- Note: multi-pass requires ping-pong canvases for proper chaining
  -- Simplified single-pass version shown for brevity
  love.graphics.setShader()
end

return PostProcess
```

## Sprite Batching

For cards and UI elements, use sprite batches to reduce draw calls:

```lua
-- Card rendering with sprite batch
local cardBatch = love.graphics.newSpriteBatch(cardAtlas, 100)

function addCardsToBatch(cards)
  cardBatch:clear()
  for _, card in ipairs(cards) do
    local quad = getCardQuad(card.type, card.face)
    cardBatch:add(quad, card.x, card.y)
  end
end

function love.draw()
  -- Batch-draw all cards in one call
  love.graphics.draw(cardBatch)
end
```

**When to batch:**
- Playing cards (52 per deck, but only 8 in hand at once)
- Joker collection grid (many small cards)
- UI icon strips
- Particle sprites

**When NOT to batch:**
- Cards needing per-card shaders (editions) — batch the common case,
  draw edition cards individually
- Animated/scaling cards (use individual draws with transforms)
- Cards with different alpha values

## Performance Guidelines

### Target FPS: 60 at all times

1. **Canvas invalidation**: Only redraw canvases when content changes.
   Background canvas: once. Gameplay canvas: on card state changes.
   UI canvas: on score/state updates. Overlay: on tooltips/toasts.

2. **Draw call budget**: ~50-100 per frame max for 2D pixel art game.
   Use sprite batches for static card grids.

3. **Shader cost**: Edition shaders run on individual cards (max 5-8
   active jokers + hand). Post-process runs once on final composite.

4. **Font rendering**: Cache frequently-used text as images if needed
   (rarely necessary for pixel fonts which are lightweight).

5. **Particle cap**: Max 200 particles at any time. Kill particles when
   off-screen or lifetime expired.

6. **Memory**: Unload unused screen assets. Card sprites for 52 standard
   cards + 150 jokers + 22 tarot + 12 planets + 18 spectral ≈ reasonable
   for modern systems at pixel-art resolutions.

### Profiling

```lua
-- Development-only FPS/stats overlay
local stats = {
  drawCalls = 0,
  particles = 0,
  canvasesUpdated = 0,
}

function love.draw()
  stats.drawCalls = love.graphics.getStats().drawcalls
  -- Draw stats overlay in debug mode
  if DEBUG then
    love.graphics.setColor(1, 1, 1, 0.8)
    love.graphics.print(string.format(
      "FPS: %d | Draws: %d | Particles: %d",
      love.timer.getFPS(), stats.drawCalls, stats.particles
    ), 8, 8)
  end
end
```

## conf.lua Template

```lua
function love.conf(t)
  t.version = "11.5"
  t.identity = "my-balatro-game"

  t.window.title = "My Roguelike"
  t.window.icon = nil  -- Set to icon image path
  t.window.width = 540
  t.window.height = 960
  t.window.resizable = true
  t.window.minwidth = 270
  t.window.minheight = 480
  t.window.highdpi = false  -- We handle scaling ourselves

  -- Keep modules we use
  t.modules.audio = true
  t.modules.event = true
  t.modules.font = true
  t.modules.graphics = true
  t.modules.image = true
  t.modules.keyboard = true
  t.modules.math = true
  t.modules.mouse = true
  t.modules.sound = true
  t.modules.system = true
  t.modules.timer = true
  t.modules.touch = true
  t.modules.window = true

  -- Disable unused modules
  t.modules.data = false
  t.modules.joystick = false
  t.modules.physics = false
  t.modules.thread = false
  t.modules.video = false
end
```

## Virtual Canvas Scaling

```lua
-- In main.lua
local VIRTUAL_W, VIRTUAL_H = 540, 960

function love.load()
  love.graphics.setDefaultFilter("nearest", "nearest")
  -- ... load assets, init layers
end

function love.resize(w, h)
  -- Recalculate letterbox
  local scale = math.min(w / VIRTUAL_W, h / VIRTUAL_H)
  letterboxScale = math.floor(scale)  -- integer scale for pixel art
  letterboxX = math.floor((w - VIRTUAL_W * letterboxScale) / 2)
  letterboxY = math.floor((h - VIRTUAL_H * letterboxScale) / 2)
end

function love.draw()
  love.graphics.setColor(0, 0, 0, 1)
  love.graphics.rectangle("fill", 0, 0,
    love.graphics.getWidth(), love.graphics.getHeight())

  love.graphics.setColor(1, 1, 1, 1)
  love.graphics.draw(finalCanvas,
    letterboxX, letterboxY, 0,
    letterboxScale, letterboxScale)
end

-- Convert screen coordinates to virtual coordinates for input
function screenToVirtual(sx, sy)
  return (sx - letterboxX) / letterboxScale,
         (sy - letterboxY) / letterboxScale
end

function love.mousepressed(sx, sy, button)
  local vx, vy = screenToVirtual(sx, sy)
  -- Route to UI components in virtual coordinates
  UIRegistry.mousepressed(vx, vy, button)
end
```
