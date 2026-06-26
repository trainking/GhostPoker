-- Examples of Lua multiple-return behavior that AI agents should handle carefully.

local function position()
  return 10, 20
end

local function wrap(a, b)
  return a, b
end

-- Good: captures both values.
local x, y = position()

-- Good: both values from position() are passed because the call is last.
local wx, wy = wrap(position())

-- Only the first return value is used because the function call is not last.
local a, b, c = position(), 30

-- Parentheses collapse multiple returns to the first value.
local px, py = (position())

return {
  x = x,
  y = y,
  wx = wx,
  wy = wy,
  a = a,
  b = b,
  c = c,
  px = px,
  py = py,
}
