# Animation System

Balatro's UI animation system gives every interaction weight and satisfaction.
All animations are frame-rate independent (dt-based) and respect a global
animation speed multiplier for accessibility.

## Contents

- Core Principles
- Tween System
- Animation Catalog
- Staggered Reveals
- Global Speed Control
- Particle Effects
- Anti-Patterns

## Core Principles

1. **Every interaction has feedback.** Buy, sell, score, select, discard —
   each has a distinct motion signature.
2. **Motion hierarchy.** Score > Cards > UI chrome > Background.
   Most important events get the most dramatic animation.
3. **Stagger reveals.** Cards appear in sequence, not all at once.
   Typical stagger: 0.05-0.15s between items.
4. **Overshoot on important changes.** Score changes, level-ups, and
   legendary reveals use elastic/back easing for emphasis.
5. **Keep it fast.** Animations should never delay gameplay.
   Max 0.5s for interactive elements, 1.0s for dramatic reveals.

## Tween System

### Easing Functions

All easing functions map `t` (0..1) to output (0..1):

```lua
local Ease = {}

function Ease.linear(t) return t end

-- Quadratic
function Ease.inQuad(t) return t * t end
function Ease.outQuad(t) return 1 - (1 - t) * (1 - t) end
function Ease.inOutQuad(t)
  return t < 0.5 and 2*t*t or 1 - (-2*t+2)^2 / 2
end

-- Cubic (sharper acceleration)
function Ease.outCubic(t) return 1 - (1 - t)^3 end
function Ease.inOutCubic(t)
  return t < 0.5 and 4*t^3 or 1 - (-2*t+2)^3 / 2
end

-- Back (overshoot)
function Ease.outBack(t)
  local c1 = 1.70158
  local c3 = c1 + 1
  return 1 + c3 * (t - 1)^3 + c1 * (t - 1)^2
end

-- Elastic
function Ease.outElastic(t)
  if t == 0 or t == 1 then return t end
  return math.pow(2, -10 * t) * math.sin((t - 0.075) * (2*math.pi) / 0.3) + 1
end

-- Bounce
function Ease.outBounce(t)
  if t < 1/2.75 then return 7.5625*t*t
  elseif t < 2/2.75 then t=t-1.5/2.75; return 7.5625*t*t+0.75
  elseif t < 2.5/2.75 then t=t-2.25/2.75; return 7.5625*t*t+0.9375
  else t=t-2.625/2.75; return 7.5625*t*t+0.984375
  end
end

-- Exponential (smooth decay)
function Ease.outExpo(t) return t == 1 and 1 or 1 - math.pow(2, -10 * t) end

return Ease
```

### Tween Runner

```lua
-- Simple tween system
local Tween = {}
local activeTweens = {}

function Tween.to(target, props, duration, easing, onComplete)
  easing = easing or Ease.outQuad
  local tween = {
    target = target,
    startValues = {},
    endValues = props,
    duration = duration,
    elapsed = 0,
    easing = easing,
    onComplete = onComplete,
    alive = true,
  }
  -- Capture start values
  for k, v in pairs(props) do
    tween.startValues[k] = target[k] or 0
  end
  table.insert(activeTweens, tween)
  return tween
end

function Tween.update(dt)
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
        t.alive = false
        if t.onComplete then t.onComplete() end
      end
    end
  end
  -- Cleanup dead tweens
  for i = #activeTweens, 1, -1 do
    if not activeTweens[i].alive then
      table.remove(activeTweens, i)
    end
  end
end

function Tween.cancel(target)
  for _, t in ipairs(activeTweens) do
    if t.target == target then t.alive = false end
  end
end

return Tween
```

## Animation Catalog

### Card Animations

| Event | Duration | Easing | Description |
|-------|----------|--------|-------------|
| **Deal** | 0.15s | `outBack` | Card flies from deck position to hand, slight overshoot |
| **Flip** | 0.20s | `inOutCubic` | Scale X to 0 → change face → Scale X back |
| **Select** | 0.10s | `outQuad` | Lift 6px, scale 1.05, glow on |
| **Deselect** | 0.10s | `inQuad` | Drop back, scale 1.0, glow off |
| **Score (in hand)** | 0.25s | `outElastic` | Quick bounce to acknowledge scoring |
| **Discard** | 0.20s | `inCubic` | Slide down + fade out |
| **Destroy** | 0.30s | `outQuad` | Shake → shatter into particles → fade |

```lua
-- Card flip animation
function animateCardFlip(card, newFace, onComplete)
  -- Phase 1: Scale X to 0
  Tween.to(card, {scaleX = 0}, 0.10, Ease.inCubic, function()
    card.face = newFace  -- Swap the face while invisible
    -- Phase 2: Scale X back to 1
    Tween.to(card, {scaleX = 1}, 0.10, Ease.outCubic, onComplete)
  end)
end
```

### Score Animations

| Event | Duration | Easing | Description |
|-------|----------|--------|-------------|
| **Score count-up** | 0.3-0.8s* | `outQuad` | Numbers roll up to new value |
| **Chip add** | 0.25s | `outBack` | Individual card chips fly to total |
| **Multiplier pop** | 0.30s | `outElastic` | xMult increases with bounce |
| **Money gain** | 0.20s | `outBack` | Gold number pop-up, float away |
| **Final score** | 1.0-1.5s | `outExpo` | Dramatic slow reveal of final total |

*Duration scales with score magnitude: 0.3s for <1000, 0.8s for >1M.

```lua
-- Number roll animation helper
function animateNumberRoll(target, key, newValue, duration)
  target["_" .. key .. "_display"] = target[key] or 0
  Tween.to(target, {["_" .. key .. "_display"] = newValue}, duration,
    Ease.outCubic)
end

-- In draw:
-- local displayScore = math.floor(scoreTarget._score_display or 0)
-- love.graphics.print(tostring(displayScore), ...)
```

### UI Element Animations

| Element | Event | Duration | Easing |
|---------|-------|----------|--------|
| Button | Hover | 0.10s | `outQuad` |
| Button | Press | 0.05s | `inQuad` |
| Button | Release | 0.10s | `outBack` |
| Modal | Open | 0.25s | `outBack` |
| Modal | Close | 0.15s | `inQuad` |
| Toast | Enter | 0.30s | `outBack` |
| Toast | Exit | 0.20s | `inCubic` |
| Tooltip | Appear | 0.15s | `outQuad` |
| Tab | Switch | 0.20s | `inOutQuad` |
| Progress | Fill | 0.40s | `outQuad` |

### Shop Animations

| Event | Duration | Stagger | Description |
|-------|----------|---------|-------------|
| Shop open | 0.35s | 0.06s/card | Cards slide in from right |
| Buy card | 0.25s | — | Lift + coin icon + gold flash + remove |
| Reroll | 0.30s | — | Cards drop down, fade out, new cards slide in |
| Skip shop | 0.20s | — | Cards slide left, screen transition |

### Screen Transitions

| Transition | Duration | Description |
|------------|----------|-------------|
| Menu → Game | 0.5s | Crossfade |
| Game ↔ Shop | 0.35s | Slide horizontal |
| Game → Blind Select | 0.4s | Slide up |
| Any → Result | 0.6s | Fade to black → reveal |
| Pause | 0.25s | Darken + modal scale |

## Staggered Reveals

For lists and grids, stagger item animations:

```lua
function animateStaggeredReveal(items, baseDuration, staggerDelay)
  for i, item in ipairs(items) do
    item.alpha = 0
    item.y_offset = 20
    local delay = (i - 1) * staggerDelay
    -- Fade in + slide up after delay
    Timer.after(delay, function()
      Tween.to(item, {alpha = 1, y_offset = 0}, baseDuration, Ease.outBack)
    end)
  end
end
```

## Global Speed Control

Respect a global animation speed multiplier (for accessibility):

```lua
local AnimConfig = {
  speed = 1.0,  -- 0.0 = no animation, 1.0 = normal, 2.0 = fast
}

-- Wrap Tween.to to respect speed
local function tweenTo(target, props, duration, easing, onComplete)
  local scaledDuration = duration / AnimConfig.speed
  if AnimConfig.speed <= 0 then
    -- Instant: directly set values
    for k, v in pairs(props) do target[k] = v end
    if onComplete then onComplete() end
    return nil
  end
  return Tween.to(target, props, scaledDuration, easing, onComplete)
end
```

## Particle Effects

For score chips, sparkles, and VFX:

```lua
local ParticleSystem = {}

function ParticleSystem.emit(x, y, config)
  -- config: count, colors, lifetime, speed, spread, gravity
  for i = 1, config.count do
    local angle = math.random() * math.pi * 2
    local speed = config.speed * (0.5 + math.random())
    table.insert(particles, {
      x = x, y = y,
      vx = math.cos(angle) * speed,
      vy = math.sin(angle) * speed,
      life = config.lifetime * (0.7 + math.random() * 0.3),
      maxLife = config.lifetime,
      color = config.colors[math.random(#config.colors)],
      size = config.size or 3,
    })
  end
end

-- Common particle configs
ParticleSystem.presets = {
  scoreChips = {
    count = 8, lifetime = 0.6, speed = 80, size = 4,
    colors = {{0.961, 0.784, 0.259}, {0.953, 0.612, 0.071}}, -- gold
  },
  sparkle = {
    count = 5, lifetime = 0.4, speed = 40, size = 2,
    colors = {{1, 1, 1}, {0.961, 0.784, 0.259}}, -- white + gold
  },
  multiplierPop = {
    count = 12, lifetime = 0.5, speed = 100, size = 3,
    colors = {{0.906, 0.298, 0.235}, {1, 0.176, 0.584}}, -- red + pink
  },
  moneyGain = {
    count = 6, lifetime = 0.5, speed = 60, size = 3,
    colors = {{0.180, 0.800, 0.443}, {0.961, 0.784, 0.259}}, -- green + gold
  },
}
```

## Anti-Patterns

- ❌ Frame-count-based animation (60fps assumptions)
- ❌ Animation blocking input (always allow skip/cancel)
- ❌ Animation > 1 second for interactive elements
- ❌ Every element moving at once (stagger or prioritize)
- ❌ No reduced-motion fallback
- ❌ Particle systems without cleanup/limits (memory leak)
- ❌ Animation state mixed into gameplay logic
