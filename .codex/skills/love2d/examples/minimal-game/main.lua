local player = {
  x = 400,
  y = 225,
  size = 24,
  speed = 220,
}

local score = 0
local showDebug = false

function love.load()
  love.graphics.setBackgroundColor(0.08, 0.08, 0.1)
end

function love.update(dt)
  local dx = 0
  local dy = 0

  if love.keyboard.isDown("left", "a") then
    dx = dx - 1
  end
  if love.keyboard.isDown("right", "d") then
    dx = dx + 1
  end
  if love.keyboard.isDown("up", "w") then
    dy = dy - 1
  end
  if love.keyboard.isDown("down", "s") then
    dy = dy + 1
  end

  if dx ~= 0 or dy ~= 0 then
    local length = math.sqrt(dx * dx + dy * dy)
    player.x = player.x + (dx / length) * player.speed * dt
    player.y = player.y + (dy / length) * player.speed * dt
  end

  local width, height = love.graphics.getDimensions()
  player.x = math.max(player.size, math.min(width - player.size, player.x))
  player.y = math.max(player.size, math.min(height - player.size, player.y))
end

function love.keypressed(key)
  if key == "space" then
    score = score + 1
  elseif key == "f3" then
    showDebug = not showDebug
  elseif key == "escape" then
    love.event.quit()
  end
end

function love.draw()
  love.graphics.setColor(0.2, 0.8, 1.0, 1.0)
  love.graphics.rectangle("fill", player.x - player.size / 2, player.y - player.size / 2, player.size, player.size)

  love.graphics.setColor(1, 1, 1, 1)
  love.graphics.print("Move: WASD / Arrows", 16, 16)
  love.graphics.print("Score with Space: " .. score, 16, 36)

  if showDebug then
    love.graphics.print("FPS: " .. love.timer.getFPS(), 16, 56)
  end
end
