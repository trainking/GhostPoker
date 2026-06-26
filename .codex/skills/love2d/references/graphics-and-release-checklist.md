# Graphics and Release Checklist

## LÖVE 11.x color values

In LÖVE 11.x, color components are in the range `0..1`.

Review old code carefully:

- `love.graphics.setColor(255, 255, 255)` is likely wrong in LÖVE 11.x.
- `love.graphics.clear(0, 0, 0)` is fine.
- `love.graphics.setColor(1, 1, 1, 1)` is white.

## Graphics state hygiene

Graphics state can leak between draw calls. When changing state, scope it.

Check for:

- Color not reset before drawing images/UI.
- Transform without matching push/pop.
- Canvas not reset.
- Shader not reset.
- Scissor/stencil not reset.
- Blend mode not restored.
- Font changes unexpectedly affecting later UI.

## Transforms

Use `love.graphics.push()` and `love.graphics.pop()` when applying camera or local transforms.

Translations using whole numbers can reduce blurring/tearing for images and fonts in some cases.

## DPI and sizing

Use `love.graphics.getDimensions()` for drawing coordinate calculations in normal cases. Use pixel-specific APIs only when dealing with raw pixel calculations such as shader or pixel-perfect rendering.

Do not enable `highdpi` by default for a game unless the project tests for it or wants Retina/mobile behavior.

## Release-oriented checks

Before release or distribution, check:

- `conf.lua` has an appropriate title, identity, and version.
- Unused modules are disabled only after verification.
- No debug overlay is enabled by default.
- No absolute local file paths are hardcoded.
- No missing asset paths exist.
- Save data writes to `love.filesystem`.
- Window sizing and resize behavior are reasonable.
- Error messages do not expose local machine paths in user-facing flows.
- Licenses for bundled assets and libraries are included.

## When reviewing AI output

Flag code that:

- Creates assets in `love.draw`.
- Uses 0..255 colors for LÖVE 11.x.
- Changes transforms without restoring them.
- Draws tinted images accidentally because color was not reset.
- Uses OS-specific file paths.
