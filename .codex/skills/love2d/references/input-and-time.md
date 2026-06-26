# Input and Time

## Continuous input

Use polling in `love.update(dt)` for actions that should continue while a key/button is held:

- Player movement.
- Charging.
- Aiming.
- Holding a menu direction if repeat behavior is intentionally implemented.

Use APIs such as `love.keyboard.isDown` for keyboard state.

## One-shot input

Use input callbacks for one-time events:

- Jump press.
- Confirm/cancel menu action.
- Fire a single shot on press.
- Toggle pause.
- Mouse click.

Avoid polling one-shot actions every frame unless debouncing/repeat behavior is explicit.

## Text input

Use `love.textinput(text)` for typed characters. Do not build text boxes from `love.keypressed` alone because keyboard layouts, shifted characters, and IME input need text events.

Use `love.textedited` when implementing input fields that must support IME composition.

## `dt` rules

Treat `dt` as seconds since the previous update.

Use `dt` for:

- Movement.
- Timers.
- Cooldowns.
- Animation state.
- Camera interpolation.
- Particle updates.

Avoid using `dt` for:

- Immediate input events.
- Pure drawing calculations.
- Values that should change exactly once per event.

## Clamping `dt`

If losing focus or resizing causes large time jumps, clamp `dt` in the gameplay update layer:

```text
safe_dt = min(dt, max_step)
```

Do not hide the original `dt` if the project needs it for diagnostics.

## Fixed timestep caution

A fixed timestep can be useful for physics, deterministic simulation, or high-speed collision. Do not introduce it by default for small games unless there is a concrete need.

If adding a fixed timestep, keep rendering interpolation and simulation step logic understandable.
