# Asset Lifecycle

AI agents frequently put asset construction in per-frame code. Avoid that unless the user explicitly requests dynamic creation and a cache/lifetime policy exists.

## General rules

Load or create reusable objects once:

- Images: `love.graphics.newImage`
- Fonts: `love.graphics.newFont`
- Audio sources: `love.audio.newSource`
- Shaders: `love.graphics.newShader`
- Canvases: `love.graphics.newCanvas`
- SpriteBatches, Meshes, ParticleSystems, Quads, Text objects

Prefer either:

1. Eager loading in `love.load`, or
2. Lazy loading via an explicit asset cache module.

## Images

- Load images once.
- Use `Quad` for sprite sheets.
- Use `SpriteBatch` when drawing many repeated sprites from the same image.
- For pixel art, set filters deliberately instead of assuming defaults.

## Fonts

- Create fonts once.
- Do not create fonts in `love.draw` for each label.
- Set the font before a UI draw block and restore or reset when needed.

## Audio

Use source type deliberately:

- `static`: short sound effects.
- `stream`: music or longer ambience.

For overlapping short sound effects, prefer cloning a loaded static source instead of repeatedly loading the same file.

## Shaders and canvases

- Create shaders/canvases during load or a controlled resize/rebuild path.
- When setting a canvas, restore it afterward.
- When setting a shader, reset it afterward.
- If a canvas depends on window size, rebuild it in a resize-aware function.

## Missing assets

If an asset path is not present in the project:

- Do not invent a filename as if it exists.
- Either use a shape-based placeholder, or clearly tell the user which asset path is expected.
- Keep placeholder code easy to remove later.

## Review questions

- Are constructors called inside `love.draw`?
- Are constructors called every `love.update` without caching?
- Are fonts/audio/images reused?
- Are generated objects released/replaced carefully during resize or scene transitions?
