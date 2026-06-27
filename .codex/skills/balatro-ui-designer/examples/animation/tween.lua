-- tween.lua — dt-based tween/animation system for Balatro-style UI
-- Provides easing functions, tween runner, timer, and common animation presets.

local Tween = {}

-- ============================================================
-- Easing Functions
-- All take t (0..1) and return eased value (0..1)
-- ============================================================

Tween.Ease = {}

function Tween.Ease.linear(t) return t end

-- Quad
function Tween.Ease.inQuad(t) return t * t end
function Tween.Ease.outQuad(t) return 1 - (1 - t) * (1 - t) end
function Tween.Ease.inOutQuad(t)
  return t < 0.5 and 2 * t * t or 1 - math.pow(-2 * t + 2, 2) / 2
end

-- Cubic
function Tween.Ease.inCubic(t) return t * t * t end
function Tween.Ease.outCubic(t) return 1 - math.pow(1 - t, 3) end
function Tween.Ease.inOutCubic(t)
  return t < 0.5 and 4 * t * t * t or 1 - math.pow(-2 * t + 2, 3) / 2
end

-- Quart
function Tween.Ease.outQuart(t) return 1 - math.pow(1 - t, 4) end

-- Quint
function Tween.Ease.outQuint(t) return 1 - math.pow(1 - t, 5) end

-- Back (overshoot)
function Tween.Ease.inBack(t)
  local c1 = 1.70158
  local c3 = c1 + 1
  return c3 * t * t * t - c1 * t * t
end

function Tween.Ease.outBack(t)
  local c1 = 1.70158
  local c3 = c1 + 1
  return 1 + c3 * math.pow(t - 1, 3) + c1 * math.pow(t - 1, 2)
end

function Tween.Ease.inOutBack(t)
  local c1 = 1.70158
  local c2 = c1 * 1.525
  return t < 0.5
    and (math.pow(2 * t, 2) * ((c2 + 1) * 2 * t - c2)) / 2
    or (math.pow(2 * t - 2, 2) * ((c2 + 1) * (t * 2 - 2) + c2) + 2) / 2
end

-- Elastic
function Tween.Ease.outElastic(t)
  if t == 0 or t == 1 then return t end
  return math.pow(2, -10 * t) * math.sin((t - 0.075) * (2 * math.pi) / 0.3) + 1
end

function Tween.Ease.inElastic(t)
  if t == 0 or t == 1 then return t end
  return math.pow(2, 10 * t - 10) * math.sin((t * 10 - 10.75) * (2 * math.pi) / 3)
end

-- Bounce
function Tween.Ease.outBounce(t)
  local n1 = 7.5625
  local d1 = 2.75
  if t < 1 / d1 then
    return n1 * t * t
  elseif t < 2 / d1 then
    t = t - 1.5 / d1
    return n1 * t * t + 0.75
  elseif t < 2.5 / d1 then
    t = t - 2.25 / d1
    return n1 * t * t + 0.9375
  else
    t = t - 2.625 / d1
    return n1 * t * t + 0.984375
  end
end

function Tween.Ease.inBounce(t)
  return 1 - Tween.Ease.outBounce(1 - t)
end

-- Exponential
function Tween.Ease.outExpo(t)
  return t == 1 and 1 or 1 - math.pow(2, -10 * t)
end

-- Sine
function Tween.Ease.inOutSine(t)
  return -(math.cos(math.pi * t) - 1) / 2
end

-- ============================================================
-- Active Tween Storage
-- ============================================================

local activeTweens = {}

-- ============================================================
-- Tween.to — animate object properties
-- ============================================================

--- Tween properties on a target object
-- @param target table — the object to animate
-- @param props table — { key = endValue, ... }
-- @param duration number — in seconds
-- @param easing function|string — easing function or name
-- @param onComplete function|nil — callback when done
-- @return table — the tween object (can be cancelled)
function Tween.to(target, props, duration, easing, onComplete)
  -- Resolve easing by name
  if type(easing) == "string" then
    easing = Tween.Ease[easing] or Tween.Ease.outQuad
  end
  easing = easing or Tween.Ease.outQuad
  duration = duration or 0.3

  local tween = {
    target = target,
    startValues = {},
    endValues = {},
    duration = duration,
    elapsed = 0,
    easing = easing,
    onComplete = onComplete,
    alive = true,
  }

  -- Capture start values
  for k, v in pairs(props) do
    tween.startValues[k] = target[k] or 0
    tween.endValues[k] = v
  end

  table.insert(activeTweens, tween)
  return tween
end

-- ============================================================
-- Tween.from — animate from values (reverse .to)
-- ============================================================

function Tween.from(target, props, duration, easing, onComplete)
  -- Set target to end values, animate from props
  local startValues = {}
  for k, v in pairs(props) do
    startValues[k] = v
    props[k] = target[k] or 0
  end

  if type(easing) == "string" then
    easing = Tween.Ease[easing] or Tween.Ease.outQuad
  end
  easing = easing or Tween.Ease.outQuad
  duration = duration or 0.3

  local tween = {
    target = target,
    startValues = startValues,
    endValues = {},
    duration = duration,
    elapsed = 0,
    easing = easing,
    onComplete = onComplete,
    alive = true,
  }

  -- Capture current values as targets (they were swapped)
  for k, v in pairs(props) do
    tween.endValues[k] = v
    target[k] = startValues[k]  -- Reset to start
  end

  table.insert(activeTweens, tween)
  return tween
end

-- ============================================================
-- Tween.update — call every frame with dt
-- ============================================================

function Tween.update(dt)
  -- Update all active tweens
  for _, t in ipairs(activeTweens) do
    if t.alive then
      t.elapsed = t.elapsed + dt
      local progress = math.min(t.elapsed / t.duration, 1.0)
      local eased = t.easing(progress)

      for k, endVal in pairs(t.endValues) do
        local startVal = t.startValues[k]
        t.target[k] = startVal + (endVal - startVal) * eased
      end

      if progress >= 1.0 then
        -- Snap to exact end values
        for k, endVal in pairs(t.endValues) do
          t.target[k] = endVal
        end
        t.alive = false
        if t.onComplete then
          t.onComplete()
        end
      end
    end
  end

  -- Cleanup dead tweens (reverse iterate)
  for i = #activeTweens, 1, -1 do
    if not activeTweens[i].alive then
      table.remove(activeTweens, i)
    end
  end
end

-- ============================================================
-- Tween.cancel — cancel all tweens on a target
-- ============================================================

function Tween.cancel(target)
  for _, t in ipairs(activeTweens) do
    if t.target == target then
      t.alive = false
    end
  end
end

-- ============================================================
-- Tween.cancelAll — cancel everything
-- ============================================================

function Tween.cancelAll()
  for _, t in ipairs(activeTweens) do
    t.alive = false
  end
  activeTweens = {}
end

-- ============================================================
-- Timers — one-shot delayed callbacks
-- ============================================================

local activeTimers = {}

--- Schedule a callback after a delay
-- @param delay number — seconds
-- @param callback function
-- @return table — timer object
function Tween.after(delay, callback)
  local timer = {
    delay = delay,
    elapsed = 0,
    callback = callback,
    alive = true,
  }
  table.insert(activeTimers, timer)
  return timer
end

-- Update timers (called from Tween.update)
local originalUpdate = Tween.update
function Tween.update(dt)
  originalUpdate(dt)

  -- Update timers
  for _, timer in ipairs(activeTimers) do
    if timer.alive then
      timer.elapsed = timer.elapsed + dt
      if timer.elapsed >= timer.delay then
        timer.alive = false
        if timer.callback then
          timer.callback()
        end
      end
    end
  end

  -- Cleanup dead timers
  for i = #activeTimers, 1, -1 do
    if not activeTimers[i].alive then
      table.remove(activeTimers, i)
    end
  end
end

-- ============================================================
-- Animation Presets — common Balatro UI animations
-- ============================================================

Tween.Presets = {}

-- Card flip
function Tween.Presets.cardFlip(card, duration, onComplete)
  duration = duration or 0.2
  -- Phase 1: shrink X to 0
  Tween.to(card, {_flipProgress = 0}, duration / 2, Tween.Ease.inCubic, function()
    -- Swap card face
    if card.onFlip then card:onFlip() end
    -- Phase 2: expand X to 1
    Tween.to(card, {_flipProgress = 1}, duration / 2, Tween.Ease.outCubic, onComplete)
  end)
end

-- Card deal (fly from position to target)
function Tween.Presets.cardDeal(card, fromX, fromY, toX, toY, delay)
  card.x = fromX
  card.y = fromY
  card.alpha = 0
  card._flipProgress = 0

  local function animateDeal()
    Tween.to(card, {alpha = 1}, 0.05, Tween.Ease.linear)
    Tween.to(card, {x = toX, y = toY}, 0.2, Tween.Ease.outBack)
    Tween.Presets.cardFlip(card, 0.2)
  end

  if delay and delay > 0 then
    Tween.after(delay, animateDeal)
  else
    animateDeal()
  end
end

-- Score pop (scale up and back)
function Tween.Presets.scorePop(target, key, popAmount, duration)
  popAmount = popAmount or 1.3
  duration = duration or 0.3
  target[key] = 1.0
  Tween.to(target, {[key] = popAmount}, duration / 3, Tween.Ease.outQuad, function()
    Tween.to(target, {[key] = 1.0}, duration * 2/3, Tween.Ease.outElastic)
  end)
end

-- Number roll (animated count-up)
function Tween.Presets.numberRoll(target, displayKey, from, to, duration)
  duration = duration or 0.5
  target[displayKey] = from
  Tween.to(target, {[displayKey] = to}, duration, Tween.Ease.outCubic)
end

-- Button press feedback
function Tween.Presets.buttonPress(target)
  Tween.cancel(target)
  -- Quick squash
  Tween.to(target, {_pressAmount = 1}, 0.05, Tween.Ease.inQuad, function()
    -- Release back
    Tween.to(target, {_pressAmount = 0}, 0.15, Tween.Ease.outBack)
  end)
end

-- Toast enter (slide in from top)
function Tween.Presets.toastEnter(toast)
  toast.y = -toast.height  -- Start above screen
  toast.alpha = 0
  local targetY = toast._targetY or 20
  Tween.to(toast, {y = targetY, alpha = 1}, 0.35, Tween.Ease.outBack)
end

-- Toast exit (slide out + fade)
function Tween.Presets.toastExit(toast, onComplete)
  Tween.to(toast, {y = -toast.height, alpha = 0}, 0.25, Tween.Ease.inCubic, onComplete)
end

-- Modal open
function Tween.Presets.modalOpen(modal)
  modal._fadeIn = 0
  modal._slideOffset = 40
  Tween.to(modal, {_fadeIn = 1}, 0.2, Tween.Ease.outQuad)
  Tween.to(modal, {_slideOffset = 0}, 0.3, Tween.Ease.outBack)
end

-- Modal close
function Tween.Presets.modalClose(modal, onComplete)
  Tween.to(modal, {_fadeIn = 0, _slideOffset = 20}, 0.2, Tween.Ease.inQuad, onComplete)
end

-- Staggered reveal (for lists/grids)
function Tween.Presets.staggeredReveal(items, propTable, duration, staggerDelay)
  staggerDelay = staggerDelay or 0.06
  duration = duration or 0.25
  for i, item in ipairs(items) do
    local delay = (i - 1) * staggerDelay
    item.alpha = 0
    item.y_offset = 20
    Tween.after(delay, function()
      Tween.to(item, {alpha = 1, y_offset = 0}, duration, Tween.Ease.outBack)
    end)
  end
end

-- Shake
function Tween.Presets.shake(target, intensity, duration)
  intensity = intensity or 1
  duration = duration or 0.3
  target._shakeAmount = intensity
  Tween.to(target, {_shakeAmount = 0}, duration, Tween.Ease.outExpo)
end

return Tween
