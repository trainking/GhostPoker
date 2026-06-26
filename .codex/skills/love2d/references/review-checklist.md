# Love2D Review Checklist

Use this checklist when reviewing AI-generated or human-written Love2D code.

## Version and compatibility

- [ ] Does the project target LÖVE 11.x or another version?
- [ ] Does `conf.lua` specify `t.version`?
- [ ] Are color values appropriate for the target version?
- [ ] Does the code avoid Lua 5.2+ syntax unless the project supports it?

## Game loop

- [ ] `love.load` is setup-only.
- [ ] `love.update(dt)` updates gameplay state.
- [ ] `love.draw` draws only.
- [ ] Time-based movement and timers use `dt`.
- [ ] Long `dt` jumps are handled if relevant.

## Assets

- [ ] Images/fonts/audio/shaders/canvases are not created every frame.
- [ ] Assets are loaded once or cached explicitly.
- [ ] Missing assets are handled honestly.
- [ ] Short SFX and long music use appropriate audio source types.
- [ ] Overlapping SFX uses cloned or pooled sources when needed.

## Input

- [ ] Continuous input is polled in update.
- [ ] One-shot actions use callbacks or explicit debouncing.
- [ ] Text entry uses `love.textinput`.
- [ ] IME needs are considered when building text fields.

## Filesystem and config

- [ ] Saves use `love.filesystem`.
- [ ] `t.identity` is stable and not an absolute path.
- [ ] `conf.lua` window settings match the project.
- [ ] Modules are not disabled unless verified unused.

## Graphics

- [ ] Colors use `0..1` for LÖVE 11.x.
- [ ] Transform state is scoped with push/pop.
- [ ] Shader/canvas/scissor/blend/font changes are restored or reset.
- [ ] Debug rendering is not accidentally enabled in release.

## Maintainability

- [ ] `main.lua` is not unnecessarily bloated.
- [ ] Existing architecture was preserved.
- [ ] New modules return tables and avoid globals.
- [ ] The change is small enough to review.
