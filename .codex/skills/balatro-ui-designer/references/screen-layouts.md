# Screen Layouts

Every Balatro screen follows a defined layout grid with consistent spacing,
alignment, and visual hierarchy. All dimensions assume a virtual canvas of
**540 × 960** (9:16 portrait aspect ratio), the game's native orientation.

## Contents

- Virtual Canvas
- Screen Templates
- Spacing Scale
- Responsive Notes
- Layout Implementation Pattern
- Screen Transition Animation

## Virtual Canvas

```
Virtual: 540 × 960
Scale to fit window, maintaining aspect ratio
Padding: 20px safe area on all sides
Content area: 500 × 920
```

Use the `love2d` skill's screen-scaling reference for `love.graphics.push("all")`
/ `pop()` setup with letterboxing.

## Screen Templates

### 1. Main Menu

```
┌──────────────────────────────────┐
│          (safe area 20px)        │
│                                  │
│         [Background Art]         │
│         (subtle CRT +            │
│          vignette, dark)         │
│                                  │
│       ╔══════════════════╗       │
│       ║    BALATRO       ║       │  ← Title: 220×80, centered
│       ║  (pixel wordmark) ║       │     neon glow animation
│       ╚══════════════════╝       │
│                                  │
│     ┌────────────────────┐       │
│     │     NEW RUN        │       │  ← Buttons: 360×56
│     └────────────────────┘       │     spaced 16px apart
│     ┌────────────────────┐       │     centered horizontally
│     │     CONTINUE       │       │
│     └────────────────────┘       │
│     ┌────────────────────┐       │
│     │     COLLECTION     │       │
│     └────────────────────┘       │
│     ┌────────────────────┐       │
│     │     SETTINGS       │       │
│     └────────────────────┘       │
│                                  │
│       v0.9.0          ♪ ON      │  ← Bottom bar: small text
└──────────────────────────────────┘
```

**Layout specs:**
- Title Y: 200px from top
- First button Y: 420px
- Button spacing: 16px gap
- Version text: bottom 20px, left-aligned
- Sound toggle: bottom 20px, right-aligned

### 2. Gameplay HUD

```
┌──────────────────────────────────┐
│ Round 3/8     ♠ Ante 2          │  ← Top bar: H=32, full width
│ Hands: 4  Disc: 3  Deck: 46    │     bg-panel background
├──────────────────────────────────┤
│ ┌──────────────────────────────┐ │
│ │         Blind Display        │ │  ← Blind info: H=60
│ │   Small Blind: 600 chips     │ │     centered
│ └──────────────────────────────┘ │
├──────────────────────────────────┤
│                                  │
│    [Playing Cards Row]           │  ← Selected cards: H=100
│    5+ cards, centered            │     cards overlap slightly
│                                  │
├──────────────────────────────────┤
│    [Joker Cards Row]             │  ← Joker slots: H=100
│    Up to 5 visible jokers        │     horizontal scroll if >5
│                                  │
├──────────────────────────────────┤
│ ┌──────────────────────────────┐ │
│ │  SCORE      CHIPS   xMULT   │ │  ← Score panel: H=80
│ │  12,450     350     x35     │ │     full width with padding
│ └──────────────────────────────┘ │
├──────────────────────────────────┤
│ [Consumable Slots: 2 slots]      │  ← Consumables: H=70
│                                  │
│ [Play Hand]  [Discard]  [Sort]  │  ← Action buttons: H=56
└──────────────────────────────────┘
```

**Vertical split (approximate):**
- Top bar: 0-32 (32px)
- Blind info: 40-100 (60px)
- Playing cards: 120-220 (100px)
- Joker cards: 250-350 (100px)
- Score panel: 380-460 (80px)
- Consumables: 480-550 (70px)
- Action buttons: 630-686 (56px)
- Remaining: deck preview, run info

### 3. Shop Screen

```
┌──────────────────────────────────┐
│  SHOP                    $24     │  ← Header: H=40
│                                  │
│ ┌───────┐ ┌───────┐ ┌───────┐  │
│ │ Joker │ │ Joker │ │ Tarot │  │  ← Card grid: 2×N or 3×N
│ │  $5   │ │  $8   │ │  $3   │  │     cards: 140×190 each
│ └───────┘ └───────┘ └───────┘  │     gap: 12px
│ ┌───────┐ ┌───────┐ ┌───────┐  │
│ │ Boos. │ │ Plan. │ │ Play. │  │
│ │  $6   │ │  $4   │ │  $2   │  │
│ └───────┘ └───────┘ └───────┘  │
│                                  │
│ ┌──────────────────────────────┐ │
│ │  Voucher Slot                │ │  ← Voucher: full width, H=70
│ └──────────────────────────────┘ │
│                                  │
│  [Reroll $5]        [Skip]      │  ← Actions: H=48
└──────────────────────────────────┘
```

**Layout specs:**
- Grid: 3 columns × 2 rows (or fewer based on stock)
- Card cell: 150×200, actual card 130×185
- Shop refreshes animate cards sliding in from right
- Bought cards: lift + scale + coin → remove
- Voucher: always present if available, below grid

### 4. Blind Select

```
┌──────────────────────────────────┐
│  SELECT BLIND                    │  ← Header
│                                  │
│ ┌──────────────────────────────┐ │
│ │  Small Blind                 │ │  ← Blind card: H=180
│ │  300 chips                   │ │
│ │  Reward: $3                  │ │
│ └──────────────────────────────┘ │
│ ┌──────────────────────────────┐ │
│ │  Big Blind                   │ │
│ │  450 chips                   │ │
│ │  Reward: $5                  │ │
│ └──────────────────────────────┘ │
│                                  │
│  [Skip Blind] (if available)     │
└──────────────────────────────────┘
```

**Blind cards:**
- Full width with 20px horizontal padding
- Stacked vertically, 12px gap
- Highlight on hover
- Boss blind: special red/ominous frame treatment

### 5. Collection Screen

```
┌──────────────────────────────────┐
│  COLLECTION                      │
│ ┌──┐ ┌──┐ ┌──┐ ┌──┐ ┌──┐      │
│ │J1│ │J2│ │J3│ │J4│ │J5│      │  ← Card grid: 5 cols
│ └──┘ └──┘ └──┘ └──┘ └──┘      │     mini cards: 80×110
│ ┌──┐ ┌──┐ ┌──┐ ┌──┐ ┌──┐      │     gap: 6px
│ │J6│ │??│ │??│ │??│ │??│      │     undiscovered: ??? overlay
│ └──┘ └──┘ └──┘ └──┘ └──┘      │
│ ...                              │
│                                  │
│  52/150 Jokers Discovered       │  ← Progress
└──────────────────────────────────┘
```

### 6. Run Result Screen

```
┌──────────────────────────────────┐
│                                  │
│     RUN COMPLETE!                │  ← Hero text, staggered reveal
│                                  │
│     Ante: 8  Score: 1,245,000   │  ← Stats, count-up animation
│     Best Hand: Flush House       │
│                                  │
│  ┌─────┐ ┌─────┐ ┌─────┐       │
│  │Joker│ │Joker│ │Joker│       │  ← Jokers used
│  └─────┘ └─────┘ └─────┘       │
│  ┌─────┐ ┌─────┐               │
│  │Tarot│ │Tarot│               │  ← Consumables used
│  └─────┘ └─────┘               │
│                                  │
│  Stats:                          │
│  Hands Played:    42            │  ← Stat rows: left label, right value
│  Discards Used:   18            │
│  Money Earned:   $124           │
│  Favorite Card:  [[Joker]]      │
│                                  │
│  [New Run]      [Main Menu]     │  ← Actions
└──────────────────────────────────┘
```

**Result animation sequence:**
1. "RUN COMPLETE!" fades in (0.5s)
2. Stats count up (0.8s each, staggered 0.2s apart)
3. Jokers appear one by one (staggered 0.15s)
4. Consumables appear one by one
5. Score final roll-up (1.0s)
6. Buttons fade in (0.3s after everything else)

## Spacing Scale

Consistent spacing across all screens:

| Token | Value | Usage |
|-------|-------|-------|
| `space-xs` | 4px | Inside cards, icon gaps |
| `space-sm` | 8px | Between card elements, inline |
| `space-md` | 12px | Card grid gap, section padding |
| `space-lg` | 16px | Button gaps, panel margins |
| `space-xl` | 20px | Screen edge padding |
| `space-2xl` | 32px | Major section separation |

## Responsive Notes

- All layouts center horizontally on wider screens.
- On landscape (width > height), the virtual canvas centers with
  dark letterbox bars.
- Touch targets minimum 44×44px (cards, buttons).
- Controller navigation: grid-based focus movement with visible
  focus indicator (glowing border).
- Text scales with virtual canvas; no fluid typography.

## Layout Implementation Pattern

```lua
-- Layout helper: centers content in a region
local Layout = {}

function Layout.centerX(contentWidth, regionWidth)
  return (regionWidth - contentWidth) / 2
end

function Layout.centerY(contentHeight, regionHeight)
  return (regionHeight - contentHeight) / 2
end

function Layout.gridPosition(col, row, cellW, cellH, gapX, gapY, offsetX, offsetY)
  return {
    x = offsetX + (col - 1) * (cellW + gapX),
    y = offsetY + (row - 1) * (cellH + gapY),
    w = cellW,
    h = cellH,
  }
end

-- Virtual canvas constants
Layout.CANVAS_W = 540
Layout.CANVAS_H = 960
Layout.SAFE = 20
Layout.CONTENT_W = 500
Layout.CONTENT_H = 920

return Layout
```

## Screen Transition Animation

| Transition | Direction | Duration | Easing |
|------------|-----------|----------|--------|
| Menu → Game | Fade out → Fade in | 0.5s total | Ease-in-out |
| Game → Shop | Slide left | 0.35s | Ease-out |
| Shop → Game | Slide right | 0.35s | Ease-out |
| Game → Blind Select | Slide up (cards from bottom) | 0.4s | Ease-out-back |
| Any → Result | Fade to black → Reveal | 0.6s total | Ease-in-out |
| Pause modal | Darken + modal scale-up | 0.25s | Ease-out-back |
