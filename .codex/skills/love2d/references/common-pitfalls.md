# Common Pitfalls

## 1. Asset loading in `love.draw`

Problem:

```lua
function love.draw()
  local image = love.graphics.newImage("player.png")
  love.graphics.draw(image, 100, 100)
end
```

Fix:

- Load once in `love.load`, or
- Use an explicit asset cache.

## 2. Moving objects in `love.draw`

Problem:

```lua
function love.draw()
  player.x = player.x + 1
  love.graphics.rectangle("fill", player.x, player.y, 16, 16)
end
```

Fix:

- Move in `love.update(dt)`.
- Draw only in `love.draw`.

## 3. Frame-rate dependent movement

Problem:

```lua
player.x = player.x + 5
```

Fix:

```lua
player.x = player.x + player.speed * dt
```

## 4. Old 0..255 colors in LÖVE 11.x

Problem:

```lua
love.graphics.setColor(255, 255, 255)
```

Fix:

```lua
love.graphics.setColor(1, 1, 1)
```

## 5. Repeated one-shot input

Problem:

```lua
function love.update(dt)
  if love.keyboard.isDown("space") then
    shoot()
  end
end
```

This fires every frame while held. That may be correct for auto-fire, but wrong for a single shot.

Fix:

- Use `love.keypressed` for one-shot actions.
- Or implement an explicit cooldown/repeat policy.

## 6. Text input through key names

Problem:

Using `love.keypressed` to build typed text directly.

Fix:

Use `love.textinput(text)` for typed text. Use `love.keypressed` for control keys such as backspace, return, and escape.

## 7. Save data with raw `io.open`

Problem:

Raw file I/O can break portability in packaged builds and across platforms.

Fix:

Use `love.filesystem.write/read` and set `t.identity`.

## 8. Graphics state leak

Problem:

```lua
love.graphics.setColor(1, 0, 0)
love.graphics.draw(playerImage, x, y)
-- Later UI is accidentally red.
```

Fix:

Set the intended color before each draw block, or scope drawing helpers so state is restored/known.

## 9. `main.lua` grows into everything

Problem:

Every new feature gets appended to `main.lua`, making AI edits increasingly risky.

Fix:

Split stable responsibilities into small modules: assets, input, state, entities, UI, saves, debug.

## 10. Disabling modules too early

Problem:

Disabling modules in `conf.lua` before confirming dependencies.

Fix:

Disable only after reviewing the project and libraries. Keep mandatory/dependent modules enabled.
