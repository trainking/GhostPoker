# GhostPoker UI Art Baseline Pack

## Goal

Create the first cohesive UI art kit for GhostPoker: haunted casino, readable card table, premium poker materials, and spectral ghost accents.

## Visual Direction

- Theme: haunted casino poker duel.
- Mood: dangerous, playful, occult, readable.
- Palette: ink black, dark burgundy, bone white, antique gold, spectral teal.
- Materials: polished dark wood, worn casino felt, parchment cards, wax seals, brass/gold trim, ghost-fire glow.
- Avoid: generic horror gore, modern neon casino, busy backgrounds under cards, unreadable text baked into assets, copyrighted motifs.

## Asset List

| Asset | Size | Final path |
| --- | --- | --- |
| Main menu background | 2048x1152 | `assets/images/ui_baseline/menu-bg.png` |
| Table background | 2048x1152 | `assets/images/ui_baseline/table-bg.png` |
| Ghost slot cutout | 1024x1024 | `assets/images/ui_baseline/ghost-slot.png` |
| Card front template | 1024x1536 | `assets/images/ui_baseline/card-front-template.png` |
| Ordinary card back | 1024x1536 | `assets/images/ui_baseline/card-back.png` |
| Ghost card back | 1024x1536 | `assets/images/ui_baseline/ghost-card-back.png` |
| UI panel frame | 1536x512 | `assets/images/ui_baseline/ui-panel-frame.png` |
| Hunt overlay | 2048x1152 | `assets/images/ui_baseline/hunt-overlay.png` |

## Generation Status

Prompts are prepared at `assets/images/ui_baseline/prompts.jsonl`.

Bitmap generation is currently blocked because this Codex session does not expose the built-in image generation tool and `OPENAI_API_KEY` is not set for the fallback CLI.

## CLI Generation Steps

After setting `OPENAI_API_KEY`, run the fallback CLI from the repo root:

```powershell
$env:IMAGE_GEN = "$env:USERPROFILE\.codex\skills\.system\imagegen\scripts\image_gen.py"
python $env:IMAGE_GEN generate-batch `
  --input assets/images/ui_baseline/prompts.jsonl `
  --out-dir output/imagegen/ghostpoker-ui-baseline `
  --concurrency 3
```

For chroma-key cutouts, convert the generated green-background source image to alpha:

```powershell
python "$env:USERPROFILE\.codex\skills\.system\imagegen\scripts\remove_chroma_key.py" `
  --input output/imagegen/ghostpoker-ui-baseline/image_3.png `
  --out assets/images/ui_baseline/ghost-slot.png `
  --auto-key border `
  --soft-matte `
  --transparent-threshold 12 `
  --opaque-threshold 220 `
  --despill
```

Repeat chroma-key removal for:

- `ghost-slot.png`
- `card-front-template.png`
- `ui-panel-frame.png`

Opaque generated assets can be copied directly into `assets/images/ui_baseline/` with the final filenames from the asset list.

## Integration Notes

- Use `menu-bg.png` in `src/scenes/main_menu.lua`.
- Use `table-bg.png` in `src/scenes/table.lua` before drawing cards and HUD.
- Use `ghost-slot.png` in the central ghost-slot area.
- Use `card-front-template.png`, `card-back.png`, and `ghost-card-back.png` in `src/ui/card_view.lua`.
- Use `ui-panel-frame.png` later for player status bars and modal panels.
- Use `hunt-overlay.png` as a multiply/alpha overlay when `game.hunting` is true.
