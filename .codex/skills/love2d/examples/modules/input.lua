local Input = {
  pressed = {},
}

function Input.keypressed(key)
  Input.pressed[key] = true
end

function Input.wasPressed(key)
  return Input.pressed[key] == true
end

function Input.clearFrame()
  -- Call this after the current update has consumed wasPressed values.
  for key in pairs(Input.pressed) do
    Input.pressed[key] = nil
  end
end

function Input.direction()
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

  return dx, dy
end

return Input
