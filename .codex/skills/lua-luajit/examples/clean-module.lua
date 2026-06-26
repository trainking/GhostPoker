-- A conservative LuaJIT / Lua 5.1-compatible module shape.
-- This example avoids implicit globals and returns a table.

local M = {}

local DEFAULT_SPEED = 120

local function clamp(value, min_value, max_value)
  if value < min_value then
    return min_value
  end
  if value > max_value then
    return max_value
  end
  return value
end

function M.new_player(x, y)
  return {
    x = x or 0,
    y = y or 0,
    speed = DEFAULT_SPEED,
  }
end

function M.move_player(player, dx, dy, dt)
  player.x = player.x + dx * player.speed * dt
  player.y = player.y + dy * player.speed * dt
  player.x = clamp(player.x, 0, 800)
  player.y = clamp(player.y, 0, 600)
end

return M
