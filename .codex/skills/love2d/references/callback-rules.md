# Callback Rules

Love2D projects should keep callback responsibilities clear. This is one of the highest-value guardrails for AI-generated game code.

## `love.load`

Use for one-time setup:

- Initialize game state.
- Load assets.
- Initialize modules.
- Create fonts, images, sources, canvases, shaders, and other reusable objects.
- Set initial window/audio/input settings if needed.

Do not use `love.load` for per-frame simulation.

## `love.update(dt)`

Use for game simulation:

- Movement.
- Timers and cooldowns.
- Animation state.
- Collision checks.
- Scene/state transitions.
- Continuous input polling.
- Particle or physics updates.

`dt` is time in seconds since the previous update. Use it for time-dependent changes.

Good default mental model:

```text
position = position + velocity_per_second * dt
timer = timer - dt
```

## `love.draw`

Use for rendering only:

- Draw world objects.
- Draw UI and debug overlays.
- Calculate local layout values when needed.
- Temporarily change graphics state, then restore it.

Do not mutate gameplay state here. If a value needs to change over time, update it in `love.update` and draw the result in `love.draw`.

## Input callbacks

Use callbacks for events:

- `love.keypressed` / `love.keyreleased` for one-shot keyboard events.
- `love.mousepressed` / `love.mousereleased` for one-shot mouse events.
- `love.textinput` for text input.
- `love.textedited` for IME composition if implementing serious text input.

## Window/focus callbacks

Use these when the project needs them:

- `love.resize(w, h)` to respond to resizable window layouts.
- `love.focus(focus)` to pause, mute, or adjust behavior when focus is lost.
- `love.quit()` to save or clean up before exit. Do not perform slow blocking operations unless necessary.

## Default review questions

- Is gameplay state changed in `draw`?
- Are assets created in `draw` or `update`?
- Is input polling done in `update` and event handling done in callbacks?
- Are window-resize calculations separated from drawing when they affect persistent state?
