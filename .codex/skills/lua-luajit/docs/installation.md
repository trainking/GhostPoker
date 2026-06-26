# Installation

This skill is a plain Agent Skills-compatible folder with a `SKILL.md` file and supporting references/examples.

This is an unofficial project. It is not affiliated with OpenAI, Anthropic, LuaJIT, Lua, or the LÖVE / Love2D project.

## Codex

From the root of the `love2d-game-dev-skills` repository, copy the `lua-luajit` folder to:

```sh
mkdir -p ~/.agents/skills
cp -R lua-luajit ~/.agents/skills/lua-luajit
```

For a repository-scoped skill, place it under:

```text
your-project/
└── .agents/
    └── skills/
        └── lua-luajit/
            ├── SKILL.md
            ├── references/
            └── examples/
```

## Claude Code

From the root of the `love2d-game-dev-skills` repository, copy the folder to:

```sh
mkdir -p ~/.claude/skills
cp -R lua-luajit ~/.claude/skills/lua-luajit
```

For a project-scoped skill, place it under:

```text
your-project/
└── .claude/
    └── skills/
        └── lua-luajit/
            ├── SKILL.md
            ├── references/
            └── examples/
```

Claude Code can invoke the skill explicitly with:

```text
/lua-luajit Review this Lua code for LuaJIT / Lua 5.1 compatibility.
```

## OpenAI API / Hosted Environments

For OpenAI API skill uploads, package the skill as a ZIP file containing a single top-level `lua-luajit/` folder.

```sh
zip -r lua-luajit.zip lua-luajit
```

## Smoke-Test Prompts

After installation, use prompts like these to confirm the skill is selected:

```text
Review this Lua code from a LuaJIT 2.1 / Lua 5.1 compatibility perspective.
```

```text
Write a Lua module for Love2D. Do not use Lua 5.4 syntax.
```

```text
Check this Lua code for accidental globals, self handling, and table-array issues.
```
