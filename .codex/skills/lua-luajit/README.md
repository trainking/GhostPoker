# lua-luajit

`lua-luajit` is an Agent Skills-compatible skill for AI coding agents such as Codex and Claude Code.

It is distributed as part of the `love2d-game-dev-skills` repository. The sibling `love2d` skill is intended to cover LÖVE / Love2D framework-specific rules.

It provides conservative Lua style, compatibility notes, common pitfalls, and review checks for writing Lua intended for LuaJIT 2.1 / Lua 5.1-compatible runtimes. It is especially useful for game projects such as LÖVE / Love2D projects that use LuaJIT or Lua 5.1-style Lua, where AI agents can accidentally mix in Lua 5.2/5.3/5.4 syntax or fragile Lua patterns.

## Purpose

This skill helps AI agents write Lua that:

- Targets LuaJIT 2.1 / Lua 5.1-compatible runtimes.
- Avoids accidental globals.
- Uses `local` by default.
- Keeps `:` and `.` method syntax consistent.
- Handles tables, arrays, `nil`, and multiple return values predictably.
- Stays conservative enough for many Love2D projects.

## What This Is Not

This is not a Love2D API skill.

Rules for `love.load`, `love.update`, `love.draw`, images, audio, input, save data, and distribution should live in a separate `love2d` skill.

## Public-Release Notes

This is an unofficial project. It is not affiliated with OpenAI, Anthropic, LuaJIT, Lua, or the LÖVE / Love2D project.

This skill is a practical guardrail for AI coding agents, not a guarantee that code will run in every Lua, LuaJIT, or LÖVE environment. Verify the target project's LÖVE version, LuaJIT availability, and platform behavior when those details matter.

## Structure

```text
lua-luajit/
├── SKILL.md                         # Skill instructions
├── README.md                        # This file
├── LICENSE                          # MIT License
├── CHANGELOG.md
├── CONTRIBUTING.md
├── docs/
│   └── installation.md              # Codex / Claude Code setup notes
├── references/
│   ├── compatibility.md             # LuaJIT 2.1 / Lua 5.1 compatibility stance
│   ├── style-guide.md               # Lua style guide for AI agents
│   ├── common-pitfalls.md           # Common pitfalls
│   ├── review-checklist.md          # Review checklist
│   └── sources.md                   # Source references
├── examples/
│   ├── clean-module.lua
│   ├── method-syntax.lua
│   └── multiple-returns.lua
└── evals/
    └── manual-eval.md               # Manual evaluation tasks
```

## Codex Setup

From the root of this repository, copy this folder to:

```sh
mkdir -p ~/.agents/skills
cp -R lua-luajit ~/.agents/skills/lua-luajit
```

For a repository-scoped skill, place it under:

```text
.agents/skills/lua-luajit/SKILL.md
```

## Claude Code Setup

From the root of this repository, copy this folder to:

```sh
mkdir -p ~/.claude/skills
cp -R lua-luajit ~/.claude/skills/lua-luajit
```

For a project-scoped skill, place it under:

```text
.claude/skills/lua-luajit/SKILL.md
```

Claude Code can invoke the skill explicitly with `/lua-luajit`. Codex can select it explicitly or implicitly when the task matches the skill description.

## Example Prompts

- "Review this Lua code for LuaJIT / Lua 5.1 compatibility."
- "Refactor this function into conservative Lua that works well in Love2D."
- "Check whether this code mixes in Lua 5.4-style syntax."
- "Find accidental globals and `:` / `.` method mistakes in this AI-written Lua."

## Design Principles

This skill does not try to use every LuaJIT extension by default. It prioritizes Lua code that is easy to keep compatible with LuaJIT 2.1 / Lua 5.1.

This matters because AI agents often misread the target runtime and introduce Lua 5.2+ syntax or APIs. For LÖVE / Love2D projects in particular, conservative Lua plus explicit runtime checks tends to be more stable.

## License

MIT License.

This license applies to the original text, examples, and repository structure in this project. It does not change the license of Lua, LuaJIT, LÖVE, OpenAI documentation, Anthropic documentation, or any linked third-party documentation.

## Sources

Primary references are listed in `references/sources.md`.
