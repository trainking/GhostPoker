# love2d

`love2d` is an Agent Skills-compatible skill for AI coding agents such as Codex and Claude Code.

It is distributed as part of the `love2d-game-dev-skills` repository. The sibling `lua-luajit` skill is intended to cover LuaJIT / Lua 5.1 language-level rules.

It provides practical implementation guardrails for building games with LÖVE / Love2D 11.x. The goal is to reduce common AI-generated mistakes such as mixing `love.load` / `love.update` / `love.draw` responsibilities, loading assets every frame, using old `0..255` color values, or writing save logic that bypasses `love.filesystem`.

## Purpose

This skill helps AI agents write Love2D code that:

- Separates `love.load`, `love.update(dt)`, and `love.draw` responsibilities.
- Uses `dt` for frame-rate-independent movement, timers, and cooldowns.
- Avoids recreating images, audio sources, fonts, shaders, and canvases every frame.
- Uses LÖVE 11.x `0..1` color component ranges.
- Separates continuous input, one-shot input events, and text input.
- Treats `conf.lua` and `love.filesystem` as part of release-safe game code.
- Stays compatible with LuaJIT / Lua 5.1-style Lua where possible.

## What This Is Not

This skill is not a complete Love2D API reference. It does not replace the official LÖVE wiki or API documentation. It is a compact set of implementation rules and review checks for AI coding agents.

It is also not a Steam publishing guide, a game design framework, a marketing playbook, or a mandatory architecture for every game.

## Scope

- The main target is LÖVE / Love2D 11.x.
- As of 2026-05-06, LÖVE 11.5 is used as the reference release when a project does not specify another version.
- For Lua language-level style, this skill is intended to pair with a separate `lua-luajit` skill.

## Public-Release Notes

This is an unofficial project. It is not affiliated with OpenAI, Anthropic, LuaJIT, Lua, or the LÖVE / Love2D project.

The rules in this repository are practical guardrails, not guarantees. Always verify version-sensitive behavior against the target LÖVE version and platform.

## Structure

```text
love2d/
├── SKILL.md                                      # Skill instructions
├── README.md                                     # This file
├── LICENSE                                      # MIT License
├── CHANGELOG.md
├── CONTRIBUTING.md
├── agents/
│   └── openai.yaml                              # Optional Codex UI metadata
├── docs/
│   └── installation.md                          # Codex / Claude Code setup notes
├── references/
│   ├── version-and-scope.md                     # Target version and compatibility boundaries
│   ├── callback-rules.md                        # love.load/update/draw responsibilities
│   ├── asset-lifecycle.md                       # Asset loading and caching rules
│   ├── input-and-time.md                        # Input, dt, and timer rules
│   ├── filesystem-and-config.md                 # conf.lua and love.filesystem
│   ├── graphics-and-release-checklist.md        # Graphics state, colors, DPI, release checks
│   ├── screen-scaling.md                        # Virtual canvas, resize, high-DPI
│   ├── dev-workflow.md                          # Debug overlay, screenshots, hot reload
│   ├── web-preview.md                           # Optional browser-preview cautions
│   ├── common-pitfalls.md                       # Common pitfalls
│   ├── review-checklist.md                      # Review checklist
│   └── sources.md                               # Source references
├── examples/
│   ├── minimal-game/
│   │   ├── conf.lua
│   │   └── main.lua
│   ├── modules/
│   │   ├── asset-cache.lua
│   │   ├── input.lua
│   │   └── simple-state.lua
│   └── debug/
│       └── debug-overlay.lua
└── evals/
    └── manual-eval.md                           # Manual evaluation tasks
```

## Codex Setup

From the root of this repository, copy this folder to:

```sh
mkdir -p ~/.agents/skills
cp -R love2d ~/.agents/skills/love2d
```

For a repository-scoped skill, place it under:

```text
.agents/skills/love2d/SKILL.md
```

## Claude Code Setup

From the root of this repository, copy this folder to:

```sh
mkdir -p ~/.claude/skills
cp -R love2d ~/.claude/skills/love2d
```

For a project-scoped skill, place it under:

```text
.claude/skills/love2d/SKILL.md
```

Claude Code can invoke the skill explicitly with `/love2d`. Codex can select it explicitly or implicitly when the task matches the skill description.

## Example Prompts

- "Review this Love2D code."
- "Check whether this code mutates state inside `love.draw`."
- "Update these colors for LÖVE 11.x."
- "Add high-score saving using `love.filesystem`."
- "Refactor this so images and audio are not loaded every frame."
- "Change this player movement to use `dt`."

## Design Principles

This skill does not define an entire AI-driven Love2D development workflow. It focuses on framework rules where the correct default is relatively clear:

- Callback responsibilities.
- `dt` usage.
- Asset loading lifecycle.
- Input handling separation.
- `conf.lua` and `love.filesystem`.
- LÖVE 11.x color values.
- Graphics state restoration.
- Resize-aware screen scaling.
- Development-only helper behavior.
- Optional web-preview caveats.

## License

MIT License.

This license applies to the original text, examples, and repository structure in this project. It does not change the license of LÖVE, Lua, LuaJIT, OpenAI documentation, Anthropic documentation, or any linked third-party documentation.

## Sources

Primary references are listed in `references/sources.md`.
