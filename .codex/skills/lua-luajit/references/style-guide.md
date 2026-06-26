# LuaJIT / Lua 5.1 Style Guide for AI Coding Agents

This guide defines default coding conventions for AI-generated Lua targeting LuaJIT 2.1 / Lua 5.1.

## 1. Scoping

### Prefer locals

Use `local` for:

- imported modules
- helper functions
- constants
- temporary variables
- module tables

Avoid assigning to global variables unless the codebase intentionally uses a documented global namespace.

### Local helper functions

For private helpers:

```lua
local function clamp(value, min_value, max_value)
  if value < min_value then
    return min_value
  end
  if value > max_value then
    return max_value
  end
  return value
end
```

For mutually recursive local functions in Lua 5.1, declare first:

```lua
local parse_expression
local parse_term

function parse_expression(input)
  return parse_term(input)
end

function parse_term(input)
  return input
end
```

## 2. Modules

Prefer a table-returning module:

```lua
local M = {}

function M.do_something(value)
  return value
end

return M
```

Avoid relying on deprecated Lua 5.1-era `module(...)` patterns.

## 3. Method syntax

Use colon syntax only when the function expects `self`:

```lua
function player:update(dt)
  self.x = self.x + self.vx * dt
end

player:update(dt)
```

Use dot syntax for functions that do not need `self`:

```lua
function math_util.clamp(value, min_value, max_value)
  -- ...
end
```

Do not mix them accidentally.

## 4. Tables as arrays and maps

### Dense arrays

Use 1-based dense arrays for ordered lists:

```lua
local enemies = {}
enemies[#enemies + 1] = enemy
```

Do not create holes if you rely on `#enemies` or `ipairs(enemies)`.

### Maps

Use maps when keys are not dense integers:

```lua
local by_id = {}
by_id[player.id] = player
```

Do not assume `pairs(by_id)` has a stable order.

## 5. Nil and false

Only `nil` and `false` are false.

Do not use checks like this if `0` is a meaningful value:

```lua
if value then
  -- value can be 0 and still pass
end
```

Use explicit checks when needed:

```lua
if value ~= nil then
  -- distinguishes nil from false and 0
end
```

## 6. Error handling

For ordinary internal assertions, `assert` is acceptable.

For external input or recoverable operations, prefer explicit validation and clear return values:

```lua
if type(config) ~= "table" then
  return nil, "config must be a table"
end
```

## 7. String building

For many pieces, prefer table accumulation and `table.concat` over repeated concatenation in a loop.

```lua
local parts = {}
for i = 1, count do
  parts[#parts + 1] = tostring(i)
end
return table.concat(parts, ",")
```

## 8. Performance defaults

Do not micro-optimize prematurely.

Reasonable defaults:

- Avoid allocating many short-lived tables in hot loops if easy to avoid.
- Avoid loading modules inside tight loops.
- Avoid creating closures inside hot per-frame loops unless needed.
- Keep code readable first, then optimize measured bottlenecks.

## 9. Comments

Use comments to explain intent, not to restate syntax.

Good:

```lua
-- Keep the entity alive for one extra frame so death effects can spawn.
```

Less useful:

```lua
-- Add x velocity to x.
```

## 10. Preserve project conventions

If a project already uses a consistent naming or module style, follow it. This guide provides defaults, not a reason to rewrite everything.
