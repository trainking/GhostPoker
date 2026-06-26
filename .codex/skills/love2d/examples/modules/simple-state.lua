local State = {}
State.__index = State

function State.new()
  return setmetatable({
    current = "title",
  }, State)
end

function State:change(nextState)
  self.current = nextState
end

function State:update(dt)
  if self.current == "title" then
    -- Title updates go here.
  elseif self.current == "play" then
    -- Gameplay updates go here.
  elseif self.current == "result" then
    -- Result updates go here.
  end
end

function State:draw()
  if self.current == "title" then
    love.graphics.print("Title", 32, 32)
  elseif self.current == "play" then
    love.graphics.print("Playing", 32, 32)
  elseif self.current == "result" then
    love.graphics.print("Result", 32, 32)
  end
end

function State:keypressed(key)
  if self.current == "title" and key == "return" then
    self:change("play")
  elseif self.current == "result" and key == "return" then
    self:change("title")
  end
end

return State
