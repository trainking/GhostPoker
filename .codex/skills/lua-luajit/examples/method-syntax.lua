-- Dot syntax: no implicit self.

local Vec2 = {}

function Vec2.new(x, y)
  return { x = x or 0, y = y or 0 }
end

function Vec2.length_squared(v)
  return v.x * v.x + v.y * v.y
end

-- Colon syntax: implicit self.

local Player = {}
Player.__index = Player

function Player.new(x, y)
  local self = setmetatable({}, Player)
  self.x = x or 0
  self.y = y or 0
  self.speed = 120
  return self
end

function Player:update(dt)
  self.x = self.x + self.speed * dt
end

local player = Player.new(10, 20)
player:update(1 / 60)

return {
  Vec2 = Vec2,
  Player = Player,
}
