# Common LuaJIT / Lua 5.1 Pitfalls

Use this file when reviewing or debugging Lua code.

## Accidental globals

Problem:

```lua
score = score + 1
```

If `score` was not intentionally global, this mutates global state.

Safer:

```lua
local score = 0
score = score + 1
```

Or keep state inside a table passed explicitly.

## `:` and `.` mismatch

Problem:

```lua
function player:update(dt)
  self.x = self.x + 10 * dt
end

player.update(dt) -- wrong: self becomes dt
```

Safer:

```lua
player:update(dt)
```

## Sparse arrays and `#`

Problem:

```lua
local items = { "a", "b", "c" }
items[2] = nil
print(#items) -- not reliable for a sequence with a hole
```

Safer:

- Remove by shifting elements when order matters.
- Use a map if sparse keys are intended.
- Track count explicitly when needed.

## Assuming `pairs` order

Problem:

```lua
for key, value in pairs(map) do
  -- order is not guaranteed
end
```

Safer:

- Use an array if order matters.
- Store keys in a sorted list if deterministic traversal is needed.

## Truthiness mistakes

Problem:

```lua
if count then
  -- count = 0 still enters this branch
end
```

Safer:

```lua
if count > 0 then
  -- explicit intent
end
```

## Multiple return values

Problem:

```lua
local values = { get_position() }
```

This may intentionally collect all returned values, but often AI does this accidentally.

Also remember that wrapping in parentheses collapses to one value:

```lua
local x, y = (get_position()) -- y becomes nil
```

Safer:

```lua
local x, y = get_position()
```

## `require` caching

`require` caches loaded modules. Module initialization code generally runs once.

Avoid assuming a module's top-level code reruns every time it is required.

## Mutating tables while iterating

Removing items while iterating forward can skip elements.

Safer for arrays:

```lua
for i = #items, 1, -1 do
  if items[i].dead then
    table.remove(items, i)
  end
end
```

For maps, collect keys to remove, then remove after traversal.

## Dynamic code execution

Avoid `loadstring`, `load`, bytecode loading, and debug APIs unless explicitly required. They can introduce security and portability problems.

## Overusing metatables

Metatables can be useful, but AI-generated code often makes them harder to maintain. Prefer plain tables and explicit functions unless the project already uses metatable-based classes.
