# Joker Card Design System

Jokers are the signature game element of Balatro. Each joker has a unique
illustration, effect, and personality. The design system ensures visual
consistency across 150+ jokers while allowing each to feel distinct.

## Contents

- Joker Card Anatomy
- Joker Visual Categories
- Joker Art Specifications
- Joker Name & Effect Text
- Rarity Distribution
- Joker State Machine
- Joker UI Slots
- Joker Design Checklist

## Joker Card Anatomy

```
┌──────────────────────────────┐
│ ╔══════════════════════════╗ │  ← Rarity border (1-3px)
│ ║ ┌──────────────────────┐ ║ │
│ ║ │                      │ ║ │  ← Art area (padded 8px)
│ ║ │    Joker Artwork     │ ║ │     Pixel illustration
│ ║ │    (centered)        │ ║ │     48×56 art space
│ ║ │                      │ ║ │
│ ║ └──────────────────────┘ ║ │
│ ╠══════════════════════════╣ │  ← Divider line
│ ║ Joker Name               ║ │  ← Name (bold, 11px)
│ ║                           ║ │
│ ║ +4 Mult                   ║ │  ← Effect text (9-11px)
│ ║ (brief effect desc)       ║ │     Max 2 lines
│ ╚══════════════════════════╝ │
│                          [🔴] │  ← Seal (if applicable)
│ [EDITION TEXT]                │  ← Edition name (small)
└──────────────────────────────┘
```

**Total dimensions**: 71 × 95 pixels
**Art area**: 55 × 46 pixels (centered)
**Name area**: 8px padding, one line
**Effect area**: 8px padding, up to two lines

## Joker Visual Categories

Jokers are grouped into visual families that share design motifs:

### Face Jokers (Humanoid)

Jokers with faces, expressions, and personality.

- **Style**: Expressive pixel faces, exaggerated features
- **Colors**: Varied, clothing often matches effect type
- **Examples**: Joker (classic court jester), Greedy Joker, Juggler
- **Key feature**: The face is the focal point, filling 60%+ of art area

### Object Jokers (Items)

Jokers depicting physical objects related to poker/casino.

- **Style**: Pixel art objects with slight personality
- **Colors**: Realistic-ish object colors
- **Examples**: Credit Card, Golden Ticket, Business Card
- **Key feature**: Object centered, often with glow or highlight

### Abstract Jokers (Symbols/Patterns)

Jokers based on abstract concepts, patterns, or symbols.

- **Style**: Geometric, symbolic, pattern-based
- **Colors**: Often restricted palette, high contrast
- **Examples**: Fibonacci, DNA, The Order
- **Key feature**: Recognizable symbol or pattern at small size

### Animal Jokers (Creatures)

Animal-themed jokers.

- **Style**: Pixel animals with slight anthropomorphism
- **Colors**: Natural animal colors + accent
- **Examples**: Lucky Cat, Turtle Bean, Bull
- **Key feature**: Animal silhouette must be readable at card size

### Food Jokers (Edible)

Food-themed jokers.

- **Style**: Pixel food items, appetizing colors
- **Colors**: Warm food colors (reds, browns, golds, greens)
- **Examples**: Popcorn, Ice Cream, Ramen
- **Key feature**: Food item centered with appetizing highlights

## Joker Art Specifications

### Art Constraints

- **Canvas**: 48 × 56 pixels (the art area within the card)
- **Color count**: Max 8-12 colors per joker (pixel art palette limit)
- **Outline**: 1px dark outline for readability at small size
- **Contrast**: Minimum 3:1 against card background
- **Readability**: Must be recognizable at 71×95 (gameplay size) and 35×47
  (collection thumbnail)

### Art Positioning

- Centered horizontally and vertically in art area
- 4px padding from art area edges to actual artwork
- Main subject takes 60-80% of art area
- Eyes/face (if present) at upper-center third

### Color Palette Per Rarity

Each rarity has a recommended accent palette for the joker art:

| Rarity | Art Accent | Background Tint |
|--------|-----------|-----------------|
| Common | Any colors | Standard card bg |
| Uncommon | Include blue/purple accent | Slight cool tint |
| Rare | Include gold accent | Warm undertone |
| Legendary | Full spectrum, vibrant | Rainbow subtle wash |

## Joker Name & Effect Text

### Name Conventions

- Max 20 characters including spaces
- All caps for UI, mixed case for card display
- Descriptive: "Greedy Joker", "Lucky Cat", "Fibonacci"
- No duplicate names (each joker name is unique)

### Effect Text Format

```
[Trigger condition]
[Effect]
```

Examples:
- **Simple**: "+4 Mult"
- **Conditional**: "If played hand contains a Pair, +2 Mult"
- **Accumulative**: "Gains +2 Mult when a face card is scored"
- **Sacrificial**: "Destroy a random joker, gain ×3 Mult"

### Text Layout Rules

- Max 2 lines of effect text on card face
- Line 1: trigger/condition (if any), aligns top
- Line 2: numerical effect, aligns bottom-right
- Numbers use bold monospaced font
- Keyword highlights: **+Chips** (blue), **+Mult** (red), **×Mult** (bold red),
  **$** (green/gold)

## Rarity Distribution

Expected rarity distribution across the joker pool:

| Rarity | % of Pool | Count (150 total) |
|--------|-----------|-------------------|
| Common | ~55% | ~82 |
| Uncommon | ~25% | ~38 |
| Rare | ~15% | ~22 |
| Legendary | ~5% | ~8 |

## Joker State Machine

```
                    ┌─────────┐
         buy/draw ─→│  Owned  │←─ sell/sacrifice
                    └────┬────┘
                         │ equip
                    ┌────▼────┐
                    │  Active │
                    └────┬────┘
              ┌──────────┼──────────┐
         disable    eternal    perishable
         (boss)     (cannot     (timer
          │         destroy)     expires)
     ┌────▼────┐        │      ┌────▼────┐
     │Disabled │        │      │ Expired │
     └─────────┘        │      └─────────┘
                         │
                    rental ($/round)
```

### State Visuals

| State | Visual Treatment |
|-------|-----------------|
| **Owned (inactive)** | Full color, no glow, sits in collection |
| **Active** | Full color, rarity glow, effect text active |
| **Disabled** | Grayscale 80%, dimmed 50%, red × overlay |
| **Eternal** | 🔒 lock icon top-right |
| **Perishable** | ⏳ timer icon + countdown number |
| **Rental** | 💲 rental icon + per-round cost text |
| **Sold** | Gold flash → shrink → particle burst → remove |

## Joker UI Slots

In gameplay, jokers appear in a horizontal row:

```
┌─────┐ ┌─────┐ ┌─────┐ ┌─────┐ ┌─────┐
│ J1  │ │ J2  │ │ J3  │ │ J4  │ │ J5  │
└─────┘ └─────┘ └─────┘ └─────┘ └─────┘
  ←  ─  ─  ─  ─  centered row  ─  ─  ─  →
```

- Max 5+ jokers visible (scroll horizontally beyond 5)
- Cards overlap slightly at narrow widths
- Click/hover shows full card tooltip
- New joker added: slide in from right, others shift left

## Joker Design Checklist

Before finalizing a joker design:

- [ ] Art readable at 71×95 and 35×47 sizes
- [ ] Rarity border matches joker's tier
- [ ] Effect text fits in 2 lines max
- [ ] Name is unique and descriptive
- [ ] Color palette suits rarity category
- [ ] Visual category assigned (face/object/abstract/animal/food)
- [ ] State visuals defined (disabled/eternal/perishable/rental)
- [ ] Card frame follows layer order
- [ ] Edition interaction tested (Foil/Holo/Poly looks good on this art)
