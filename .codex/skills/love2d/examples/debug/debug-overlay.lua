local DebugOverlay = {
  enabled = false,
}

function DebugOverlay.toggle()
  DebugOverlay.enabled = not DebugOverlay.enabled
end

function DebugOverlay.draw(lines)
  if not DebugOverlay.enabled then
    return
  end

  local r, g, b, a = love.graphics.getColor()

  love.graphics.push()
  love.graphics.origin()
  love.graphics.setColor(0, 0, 0, 0.65)
  love.graphics.rectangle("fill", 8, 8, 260, 24 + (#lines * 18))

  love.graphics.setColor(1, 1, 1, 1)
  love.graphics.print("FPS: " .. love.timer.getFPS(), 16, 16)

  for i, line in ipairs(lines) do
    love.graphics.print(line, 16, 16 + i * 18)
  end

  love.graphics.pop()
  love.graphics.setColor(r, g, b, a)
end

return DebugOverlay
