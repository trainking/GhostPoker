# Screen Scaling

Use this reference when a Love2D project needs resize-aware layout, virtual coordinates, high-DPI behavior, or mobile-sized window support.

## Start with the target

Before adding scaling code, identify:

- The intended logical game size, if any.
- Whether the window is resizable.
- Whether pixel-perfect rendering matters.
- Whether the game targets desktop only, web preview, mobile, or multiple targets.
- Whether the project already uses a camera or scaling library.

Do not replace an existing working scaling system without a specific reason.

## Basic resize-aware layout

For simple UI and games, using the current drawable dimensions may be enough:

```lua
local screen_w, screen_h = 800, 600

function love.load()
  screen_w, screen_h = love.graphics.getDimensions()
end

function love.resize(w, h)
  screen_w, screen_h = w, h
end
```

Use anchors and margins instead of hard-coded absolute positions when UI should adapt:

```lua
local margin = 24
local button_x = screen_w - margin - button_w
local button_y = screen_h - margin - button_h
```

## Virtual canvas

A virtual canvas lets game code draw in stable logical coordinates while the renderer scales to the actual window.

Good uses:

- Arcade games with a fixed logical resolution.
- Pixel art.
- Games that need consistent world/UI layout across window sizes.
- Browser or mobile preview where physical screen sizes vary.

Core calculations:

```lua
local virtual_w, virtual_h = 800, 450
local scale = 1
local offset_x, offset_y = 0, 0

local function update_scale()
  local w, h = love.graphics.getDimensions()
  scale = math.min(w / virtual_w, h / virtual_h)
  offset_x = math.floor((w - virtual_w * scale) / 2)
  offset_y = math.floor((h - virtual_h * scale) / 2)
end
```

Apply the transform around world rendering:

```lua
function love.draw()
  love.graphics.push()
  love.graphics.translate(offset_x, offset_y)
  love.graphics.scale(scale, scale)

  -- Draw game in virtual coordinates here.

  love.graphics.pop()

  -- Draw native-resolution debug overlays or platform UI here if needed.
end
```

When converting mouse/touch coordinates back to virtual coordinates:

```lua
local function to_virtual(x, y)
  return (x - offset_x) / scale, (y - offset_y) / scale
end
```

## High-DPI

If `t.window.highdpi` or platform DPI scaling matters:

- Test on the target platform.
- Use Love2D's dimension APIs consistently.
- Avoid mixing raw pixel dimensions with logical draw coordinates unless the code is explicitly handling pixel-perfect rendering, shaders, or canvases.
- Keep high-DPI behavior documented in `conf.lua` or project notes.

## Optional scaling libraries

Libraries such as `push.lua` can simplify virtual-resolution rendering. Treat them as optional dependencies.

Before adding a scaling library:

- Check whether the project already uses one.
- Confirm the user wants a new dependency.
- Record the source URL and license.
- Keep the wrapper small so the project can replace it later if needed.

Do not make any scaling library mandatory for all Love2D projects.

## Review checks

- Does the game rely on hard-coded window size?
- Does `love.resize` update persistent layout state when needed?
- Are camera/world transforms scoped with `love.graphics.push()` / `love.graphics.pop()`?
- Are UI and debug overlays intentionally drawn in virtual or native coordinates?
- Are mouse/touch coordinates converted correctly when the game uses scaling?
- Is high-DPI behavior tested or clearly marked as an assumption?
