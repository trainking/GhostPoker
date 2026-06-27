---
name: balatro-ui-designer
description: >
  Use this skill when designing, implementing, or reviewing Balatro-style game UI
  for Love2D. Covers Joker-card visual language, neon-casino color palettes,
  retro-pixel typography, card frames with rarity/edition treatments, animated
  score counters, shop screens, CRT/post-processing effects, and Love2D-specific
  UI component patterns. Use for player-facing UI screens: main menus, HUDs,
  card selection, shop, upgrade, result screens, toast prompts, and joker
  collection views. Built on Love2D 11.x with LuaJIT/Lua 5.1 compatibility.
---

# Balatro UI Designer Skill

Design and implement user interfaces that match the Balatro visual identity —
a dark, neon-lit casino-card aesthetic with pixel-art warmth, retro typography,
and satisfying card-game feedback. This skill covers the full UI design system
for Balatro-style roguelike deckbuilder games built on Love2D.

When available, pair this skill with the `love2d` skill for Love2D framework
guardrails and the `lua-luajit` skill for language-level rules.

## Scope

This skill covers:

- **Visual identity**: Balatro's color palettes, typography, pixel-art style,
  panel treatments, border languages, and mood definition.
- **Card design system**: Playing cards, joker cards, tarot/planet/spectral
  cards — frames, rarity borders, edition treatments (Foil, Holographic,
  Polychrome, Negative), seal markers, and card-state rendering.
- **Screen layouts**: Main menu, gameplay HUD (hands/score/multiplier), shop,
  booster pack, blind select, collection, and result screens.
- **UI components**: Buttons (primary/secondary/icon), score counters, chip
  counters, multiplier displays, card slots, deck view, consumable slots,
  tooltips, toast prompts, modal dialogs, progress bars.
- **Animation patterns**: Card flip, deal, discard, score-pop, shake, glow,
  shimmer, slide transitions, bounce, stagger reveals, number-roll counters,
  CRT scanlines.
- **Love2D implementation**: Canvas layers, sprite batching, nine-slice
  panels, font atlases, shader effects (Foil/Polychrome/Holographic),
  particle systems for score chips, and post-processing stack.
- **Responsive layout**: Virtual canvas scaling, safe areas, and resize
  handling for Balatro's portrait-first, landscape-tolerant approach.

This skill does **not** cover:

- Core gameplay logic (scoring, poker hand evaluation, blind mechanics).
- Game balance, joker effect design, or deck composition strategy.
- Steam publishing, store assets, or platform deployment.
- Full Love2D API reference — use the `love2d` skill or official wiki.
- Non-Balatro art styles or non-card-game UI patterns.
- Audio/sound design (though UI SFX trigger points are noted).

## Operating Principles

When designing or implementing Balatro-style UI:

1. **Start from the mood.** Every screen should feel like a neon-lit casino
   card room at night — dark backgrounds, vibrant accents, retro warmth.
2. **Cards are the hero.** Jokers, playing cards, and consumables are the
   visual centerpiece. Frames, rarities, and editions must be instantly
   readable.
3. **Numbers matter.** Score, chips, and multiplier are the player's
   feedback loop. They need weight, animation, and visual priority.
4. **Use pixel art for everything player-visible.** Anti-aliased vector
   shapes and default fonts break the aesthetic. Use sprite-based UI.
5. **Motion communicates.** Every interaction (buy, sell, score, discard,
   select) has a distinct, satisfying animation signature.
6. **Dark backgrounds, bright UI.** The game board is dark (10-15%
   luminance). UI panels sit at 20-30%. Active elements glow at 80-100%.
7. **CRT warmth is part of the signature.** Subtle scanlines, chromatic
   aberration, and bloom contribute to the retro monitor feel.
8. **Preserve existing project conventions.** When the project already has
   a UI system, extend it; don't rewrite it.

## Non-Negotiable Rules

### 1. Use the Balatro Color Palette

All UI must use the defined color system (see `references/color-palette.md`):

| Role | Description | Approximate Value |
|------|-------------|-------------------|
| Background | Deep dark, near-black with blue/purple tint | `#0a0a14` |
| Panel bg | Dark card-like surfaces | `#1a1a2e` to `#16213e` |
| Text primary | Off-white, warm | `#f5f0e8` |
| Gold accent | Score, legendary, premium | `#f5c842` |
| Red accent | Danger, hearts, multiplier | `#e74c3c` |
| Blue accent | Chips, spades, info | `#4a9eff` |
| Green accent | Money, clubs, success | `#2ecc71` |
| Purple accent | Rare, spectral, mystery | `#9b59b6` |
| Cyan accent | Holographic, tech | `#00f0ff` |
| Neon pink | Polychrome, special | `#ff2d95` |

Convert all color values to LÖVE 11.x `0..1` range for implementation.

### 2. Use Pixel-Art Typography

- Primary font: bold pixel serif (m6x11 / mini-pixel style) at appropriate
  sizes (typically 8px, 11px, 14px, 18px base).
- Numbers must be monospaced for score readability.
- Outline/shadow on text for readability against dark backgrounds.
- Use `love.graphics.newImageFont` with pixel font sprite sheets.
- Never use `love.graphics.newFont` with system TTF as final UI.
- Text size hierarchy: Title > Score > Label > Body > Tiny/Caption.

### 3. Cards Must Follow the Frame System

Every card type has a defined frame template (see `references/card-design.md`):

- **Playing cards**: Standard poker card layout, suit + rank, 4 suits.
- **Joker cards**: Wider frame with joker illustration, name, effect text,
  rarity border, edition overlay, seal icon.
- **Tarot cards**: Tall narrow frame, mystical border, tarot illustration.
- **Planet cards**: Circular/oval accent, planet illustration, level number.
- **Spectral cards**: Ghostly border treatment, ethereal glow, unique effects.

Every card renders these layers in order:
1. Card background fill
2. Edition effect shader (Foil/Holographic/Polychrome)
3. Rarity border (Common/Uncommon/Rare/Legendary)
4. Card art/illustration
5. Card text (name, effect, numbers)
6. Seal icon if present
7. Selection/hover highlight

### 4. Animation Must Be Frame-Rate Independent

All UI animations use `dt`-based interpolation. See `references/animation-system.md`:

- Use tween functions (ease-in, ease-out, elastic, bounce) parameterized by time.
- Card flips: 0.15-0.25s duration.
- Score pop: 0.3-0.5s with overshoot.
- Shop transitions: 0.3-0.4s slide/fade.
- Number roll: 0.3-0.8s depending on magnitude.
- Never hardcode frame counts or assume 60 FPS.

### 5. Separate Gameplay Canvas from UI Canvas

Use Love2D canvas layers (see `references/love2d-implementation.md`):

- **Background canvas**: Static/dark background, rarely redrawn.
- **Gameplay canvas**: Cards, chips, board state.
- **UI canvas**: HUD, buttons, score display, menus.
- **Overlay canvas**: Tooltips, modals, toast prompts, CRT effects.
- **Post-processing stack**: Bloom, scanlines, chromatic aberration, vignette
  applied as final pass.

Use dirty flags for canvas redraws. Static layers redraw only when their
content changes; animated UI layers stay dirty while tweens, shimmer,
number-roll, particles, hover glow, or transitions are active.

### 6. Rarity and Edition Must Be Instantly Readable

Players must identify card value at a glance:

- **Common**: No border glow, standard card back.
- **Uncommon**: Subtle blue-purple border pulse.
- **Rare**: Gold border with slow shimmer.
- **Legendary**: Rainbow border with sparkle particles.
- **Foil**: Subtle rainbow sheen across card surface.
- **Holographic**: Pronounced color-shift with light-sweep animation.
- **Polychrome**: Aggressive color cycling + chromatic aberration.
- **Negative**: Inverted color treatment, dark card with light text.

### 7. Score Display Is Sacred

The score/chip/multiplier display is the player's primary feedback:

- Always visible, never obscured by gameplay.
- Number changes animate with a count-up/down roll effect.
- Significant score events (e.g., xMult triggers) have particle burst.
- Final score after hand has dramatic reveal animation.
- Never skip or truncate score animation on critical hands.

### 8. Keep Love2D Graphics State Clean

Follow `love2d` skill rules for graphics state:

- `love.graphics.push()/pop()` around every UI component draw.
- Restore color to `(1,1,1,1)` after tinted draws.
- Reset font after local font changes.
- Use explicit scissor/clip for scrollable lists and card grids.
- Batch draw calls with sprite batches when possible.

## Screen Design Templates

### Main Menu

```
┌──────────────────────────────┐
│                              │
│      [Game Title Art]        │
│                              │
│     ┌─────────────────┐      │
│     │   NEW RUN       │      │
│     └─────────────────┘      │
│     ┌─────────────────┐      │
│     │   CONTINUE      │      │
│     └─────────────────┘      │
│     ┌─────────────────┐      │
│     │   COLLECTION    │      │
│     └─────────────────┘      │
│     ┌─────────────────┐      │
│     │   SETTINGS      │      │
│     └─────────────────┘      │
│                              │
│       v0.9.0  ♪ ON          │
└──────────────────────────────┘
```

Background: Deep dark with subtle CRT scanlines and vignette.
Title: Large pixel-art "BALATRO" wordmark with neon glow.
Buttons: Wide pill-shaped pixel buttons, gold border, dark fill.
Bottom bar: Version + music toggle, small text.

### Gameplay HUD

```
┌──────────────────────────────┐
│  Round 3/8  ♠ Ante 2        │
│  ┌──────┐                    │
│  │Blind │   Hands: 4        │
│  │ 600  │   Discards: 3     │
│  └──────┘   Deck: 46 cards  │
│                              │
│   [Playing Cards Row]        │
│   [Joker Cards Row]          │
│                              │
│  ┌────────────────────────┐  │
│  │  SCORE    CHIPS  xMULT │  │
│  │  12,450   350    x35   │  │
│  └────────────────────────┘  │
│                              │
│  [Consumable Slots]          │
│  [Play] [Discard] [Sort]    │
└──────────────────────────────┘
```

Top bar: Round info, ante, blind target.
Center: Card display area (playing cards selected, jokers active).
Bottom panel: Score breakdown with chips and multiplier.
Action buttons: Play Hand, Discard, Sort Hand.

### Shop Screen

```
┌──────────────────────────────┐
│  SHOP                 $24    │
│  ┌─────┐ ┌─────┐ ┌─────┐   │
│  │Joker│ │Joker│ │Tarot│   │
│  │ $5  │ │ $8  │ │ $3  │   │
│  └─────┘ └─────┘ └─────┘   │
│  ┌─────┐ ┌─────┐ ┌─────┐   │
│  │Boos.│ │Plan.│ │Play.│   │
│  │ $6  │ │ $4  │ │ $2  │   │
│  └─────┘ └─────┘ └─────┘   │
│                              │
│  [Voucher Slot]             │
│  [Reroll $5]  [Skip]        │
└──────────────────────────────┘
```

Top: "SHOP" title, current money in gold.
Grid: 2-4 item cards with prices.
Bottom: Voucher display, action buttons.
Cards have buy animation (lift + scale + coin sound trigger).

### Collection / Result Screen

```
┌──────────────────────────────┐
│      RUN COMPLETE!           │
│      Ante: 8  Score: 1.2M   │
│                              │
│  [Jokers Used - Grid View]  │
│  [Tarots Used - Grid View]  │
│  [Planets Used - Grid View] │
│                              │
│  Stats:                      │
│  Hands Played: 42           │
│  Most Played: Flush (18)    │
│  Best Joker: [[Card]]       │
│                              │
│  [New Game]  [Main Menu]    │
└──────────────────────────────┘
```

Result reveal with staggered card reveals, stat roll-ups, and actionable
next steps.

## UI Component Reference

Quick reference for common components. See `references/ui-components.md` for details.

| Component | Key Traits |
|-----------|------------|
| **Card** | Frame + rarity border + edition shader + art + text + seal + state |
| **Button** | Rounded pixel rect, gold border, dark fill, hover glow, press squash |
| **Score Display** | Large monospaced numbers, roll animation, color-coded (blue=chips, red=xMult) |
| **Chip Counter** | Blue-tinted number with chip icon, count-up animation |
| **Multiplier** | Red-tinted number with × prefix, dramatic pop on increase |
| **Tooltip** | Dark panel, pixel border, appears on hover after 0.5s delay |
| **Toast** | Slide-in from top, auto-dismiss 2s, contextual color |
| **Modal** | Dark overlay 50%, centered panel, blur/fade background |
| **Progress Bar** | Dark track, colored fill, pixel corners, glow on complete |
| **Deck View** | Grid of mini card-backs, scrollable, selection highlight |
| **Tab Bar** | Horizontal pixel tabs, active = highlighted + underline glow |

## When to Load References

Load references only when the task needs them:

- `references/color-palette.md` — choosing colors, creating new screens, or reviewing visual consistency.
- `references/typography.md` — setting up fonts, text hierarchy, or pixel-font rendering.
- `references/card-design.md` — designing card frames, rarities, editions, or seals.
- `references/screen-layouts.md` — laying out menus, HUDs, shop, or result screens.
- `references/animation-system.md` — adding or reviewing UI animations, tween curves, or motion timing.
- `references/joker-design.md` — designing joker illustrations, effect text layout, or joker-specific UI.
- `references/pixel-art-guide.md` — creating or reviewing pixel-art assets for UI.
- `references/ui-components.md` — building or extending reusable UI widgets.
- `references/love2d-implementation.md` — canvas architecture, shaders, sprite batching, CRT effects, or performance.

## When to Load Examples

Load example code only when it helps implementation or review. Treat examples
as adaptable patterns, not drop-in replacements:

- `examples/card-component/card.lua` — implementing card rendering, rarity borders, editions, seals, hover/press/disabled states, or price tags.
- `examples/button-component/button.lua` — implementing pixel buttons, variants, hover/press animation, disabled states, or click handlers.
- `examples/hud-score/score-hud.lua` — implementing score/chip/multiplier displays, count-up rolls, score pops, or label hierarchy.
- `examples/shop-screen/shop.lua` — implementing shop layouts, item grids, voucher slots, reroll/skip buttons, buy affordances, or staggered entrance animation.
- `examples/animation/tween.lua` — implementing LuaJIT/Lua 5.1-compatible tweens, easing functions, timers, staggered reveals, shakes, and UI animation presets.

## Quick Outputs

For most tasks, prefer concise output:

- What was changed/designed
- Which screen/component affected
- Visual hierarchy note
- Animation timing if relevant
- Love2D-specific implementation note

## Review Checklist

Before finalizing Balatro-style UI:

- [ ] Colors match the defined palette (not arbitrary RGB values).
- [ ] Typography uses pixel fonts, not system TTF.
- [ ] Cards follow the layer order (back → edition → rarity → art → text → seal → highlight).
- [ ] Rarity and edition are visually distinct at gameplay size.
- [ ] Score/chip/multiplier display is prominent and animates.
- [ ] Canvas layers are separated (background/gameplay/UI/overlay/post).
- [ ] Graphics state is cleaned up after each component draw.
- [ ] Animations use `dt`-based tweens, not frame counts.
- [ ] Dark background + bright accents principle maintained.
- [ ] CRT effects (scanlines/bloom/vignette) are toggleable or not forced.
- [ ] Layout accounts for safe areas and virtual canvas scaling.
- [ ] Components are reusable (not hardcoded per screen).
- [ ] Button states (normal/hover/press/disabled) are all implemented.
- [ ] Tooltips and toasts follow the notification hierarchy.
- [ ] Color values are in LÖVE 11.x `0..1` range.
- [ ] Code is LuaJIT/Lua 5.1 compatible.
