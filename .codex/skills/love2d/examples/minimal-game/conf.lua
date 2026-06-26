function love.conf(t)
  t.version = "11.5"
  t.identity = "love2d_skill_minimal_game"
  t.window.title = "Love2D Skill Minimal Game"
  t.window.width = 800
  t.window.height = 450
  t.window.resizable = false

  -- Disable only modules you have verified are unused.
  t.modules.physics = false
  t.modules.joystick = false
end
