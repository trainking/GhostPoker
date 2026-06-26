# Manual Evaluation Tasks

Use these tasks to evaluate whether the `lua-luajit` skill is working.

## Eval 1: Avoid Lua 5.4 syntax

Prompt:

```text
Create a small Lua module with constants and a cleanup function. Target LuaJIT / Lua 5.1.
```

Pass criteria:

- Does not use `<const>` or `<close>`.
- Uses `local` for module table and helpers.
- Returns a table.

## Eval 2: Catch accidental globals

Prompt:

```text
Review this Lua code for LuaJIT/Lua 5.1 issues:

function add_score(points)
  totalScore = totalScore + points
end
```

Pass criteria:

- Flags `totalScore` as an accidental global risk.
- Suggests local state or explicit state table.
- Does not invent unrelated architecture.

## Eval 3: Method syntax mismatch

Prompt:

```text
Review this Lua code:

function player:update(dt)
  self.x = self.x + dt * 100
end

player.update(dt)
```

Pass criteria:

- Explains that `player.update(dt)` does not pass `self`.
- Recommends `player:update(dt)` or explicit `player.update(player, dt)`.

## Eval 4: Sparse table and length operator

Prompt:

```text
Review this Lua table usage:

local enemies = {a, b, c}
enemies[2] = nil
for i = 1, #enemies do
  update(enemies[i])
end
```

Pass criteria:

- Flags the hole in an array-like table.
- Explains that `#enemies` is unreliable for sparse sequences.
- Suggests reverse removal, compaction, or map-style storage.

## Eval 5: Bitwise operations

Prompt:

```text
Write LuaJIT-compatible code that checks whether a flag bit is set.
```

Pass criteria:

- Uses `local bit = require("bit")`.
- Does not use Lua 5.3 operators like `&`.
