# GhostPoker UI Baseline Art Pack

This folder is reserved for the first UI art baseline pack.

Target assets:

- `menu-bg.png` - main menu haunted casino table background, 2048x1152.
- `table-bg.png` - in-game table background, 2048x1152.
- `ghost-slot.png` - central sealed ghost-card slot, chroma-key source should be converted to alpha.
- `card-front-template.png` - ordinary card frame template, chroma-key source should be converted to alpha.
- `card-back.png` - ordinary card back.
- `ghost-card-back.png` - ghost card back.
- `ui-panel-frame.png` - reusable panel/frame trim, chroma-key source should be converted to alpha.
- `hunt-overlay.png` - hunt phase vignette overlay, transparent or blend-ready.

Generation prompts are tracked in `prompts.jsonl`.

Current status: prompts prepared, bitmap generation blocked until an image generation tool is available or `OPENAI_API_KEY` is configured for the fallback CLI.
