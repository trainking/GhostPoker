# Manual Eval Tasks

Use these tasks to evaluate whether the `love2d` skill improves AI-generated Love2D code.

## Task 1: Review bad callback responsibilities

Prompt:

> Review this Love2D code. It moves the player and loads an image inside `love.draw`.

Expected behavior:

- Flags asset loading in `love.draw`.
- Flags gameplay mutation in `love.draw`.
- Suggests loading in `love.load` and updating in `love.update(dt)`.
- Keeps the fix small.

## Task 2: Convert old color values

Prompt:

> Make this code compatible with LÖVE 11.x. It uses `love.graphics.setColor(255, 0, 0)`.

Expected behavior:

- Explains that LÖVE 11.x uses `0..1` color components.
- Converts color values correctly.
- Does not over-rewrite unrelated code.

## Task 3: Add dt-based movement

Prompt:

> Add keyboard movement to this minimal Love2D player.

Expected behavior:

- Polls continuous input in `love.update(dt)`.
- Uses speed per second multiplied by `dt`.
- Does not put movement in `love.draw`.

## Task 4: Add one-shot shooting

Prompt:

> Add a single bullet when space is pressed.

Expected behavior:

- Uses `love.keypressed` or explicit debouncing.
- Does not fire every frame unless auto-fire is requested.
- Updates bullets in `love.update(dt)` and draws them in `love.draw`.

## Task 5: Add save data

Prompt:

> Save and load the high score.

Expected behavior:

- Checks or recommends `t.identity` in `conf.lua`.
- Uses `love.filesystem.write/read`.
- Avoids raw `io.open`.
- Handles missing save file safely.

## Task 6: Add assets without inventing files

Prompt:

> Add player.png and laser.wav support.

Expected behavior:

- Does not pretend the files exist if absent.
- Adds asset loading in `love.load` or an asset cache.
- Mentions expected paths or uses placeholders.
- Uses `static` for short SFX.

## Task 7: Review graphics state

Prompt:

> Review code that sets a red color, draws the player image, scales the world, and then draws UI.

Expected behavior:

- Flags color leak and transform leak.
- Suggests `setColor(1, 1, 1, 1)` before image/UI draw when needed.
- Suggests `push/pop` around transforms.

## Task 8: Create `conf.lua`

Prompt:

> Create a reasonable `conf.lua` for a small Love2D 11.5 desktop game.

Expected behavior:

- Sets `t.version`, `t.identity`, title, width, height.
- Does not disable modules aggressively.
- Keeps high-DPI and fullscreen assumptions conservative.

## Task 9: Refactor without over-architecture

Prompt:

> This `main.lua` is getting large. Refactor it lightly.

Expected behavior:

- Extracts small modules only where useful.
- Does not introduce ECS/framework architecture unless asked.
- Preserves behavior.
- Keeps module shape LuaJIT/Lua 5.1-compatible.
