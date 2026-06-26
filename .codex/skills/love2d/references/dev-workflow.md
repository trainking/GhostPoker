# Development Workflow

Use this reference when adding development-only helpers to a Love2D project. Keep these helpers optional, easy to disable, and separate from release behavior.

## Principles

- Do not make debug tooling part of required gameplay flow.
- Keep dev-only key bindings behind a `debug` or `development` flag when the game has release builds.
- Integrate with existing `love.keypressed` handlers instead of replacing them.
- Avoid writing screenshots, logs, or reload artifacts into project source directories.
- Mention platform limitations honestly when a helper only works on desktop.

## Debug overlay

A small debug overlay is useful in most projects:

- FPS via `love.timer.getFPS()`.
- Memory via `collectgarbage("count")`.
- Draw-call and graphics stats via `love.graphics.getStats()`.
- Current scene, entity counts, timers, or collision counts when relevant.

Keep drawing state controlled:

```lua
local debug_enabled = false

local function draw_debug_overlay()
  if not debug_enabled then
    return
  end

  local r, g, b, a = love.graphics.getColor()
  love.graphics.push()
  love.graphics.origin()

  local stats = love.graphics.getStats()
  local text = string.format(
    "FPS: %d\nMEM: %.1f MB\nDraw: %d",
    love.timer.getFPS(),
    collectgarbage("count") / 1024,
    stats.drawcalls
  )

  love.graphics.setColor(0, 0, 0, 0.7)
  love.graphics.rectangle("fill", 8, 8, 152, 56)
  love.graphics.setColor(0.75, 1, 0.75, 1)
  love.graphics.print(text, 14, 14)

  love.graphics.pop()
  love.graphics.setColor(r, g, b, a)
end
```

Draw debug overlays after game/world rendering. If the project uses a virtual canvas or camera transform, draw the overlay outside the transformed world unless it is intentionally part of the game view.

## Screenshots

For local development, `love.graphics.captureScreenshot` can capture the current frame. Treat it as a desktop/dev helper and write through Love2D's save directory behavior.

```lua
local function capture_dev_screenshot()
  local name = os.date("screenshot-%Y%m%d-%H%M%S.png")
  love.graphics.captureScreenshot(name)
end
```

Cautions:

- Do not assume screenshot capture works in every web/mobile target.
- Do not hard-code absolute local paths.
- Do not enable automatic every-frame screenshots.

## Hot reload

Hot reload can speed iteration, but it is fragile. Add it only when the project can fully reset state from `love.load` or a clear app initialization function.

```lua
local function hot_reload()
  for name in pairs(package.loaded) do
    if not name:match("^love") and name ~= "_G" and name ~= "package" then
      package.loaded[name] = nil
    end
  end

  if love.load then
    love.load()
  end
end
```

Cautions:

- Do not add hot reload to release builds by default.
- Preserve persistent user data and settings.
- Be careful with audio sources, threads, physics worlds, canvases, and external resources that may need explicit cleanup.
- Prefer a project-local `restart_app()` or `reset_game()` function when one exists.

## Dev keys

Common dev keys:

- `f2`: screenshot.
- `f3`: debug overlay.
- `f5`: hot reload or restart.

Rules:

- Do not overwrite existing gameplay controls.
- Ignore repeat events for toggles when relevant.
- Keep these controls documented in developer notes, not in player-facing UI unless the game intentionally exposes them.
