# Installation

This skill is a plain Agent Skills-compatible folder with a `SKILL.md` file and supporting references/examples.

This is an unofficial project. It is not affiliated with OpenAI, Anthropic, LuaJIT, Lua, or the LÖVE / Love2D project.

## Codex

Codex reads skills from repository, user, admin, and system locations. From the root of the `love2d-game-dev-skills` repository, copy the `love2d` folder to:

```sh
mkdir -p ~/.agents/skills
cp -R love2d ~/.agents/skills/love2d
```

For a repository-scoped skill, place it under:

```text
.agents/skills/love2d/SKILL.md
```

Codex can invoke skills explicitly or implicitly based on the `description` in `SKILL.md`.

## Claude Code

From the root of the `love2d-game-dev-skills` repository, copy the folder to:

```sh
mkdir -p ~/.claude/skills
cp -R love2d ~/.claude/skills/love2d
```

For a project-scoped skill, place it under:

```text
.claude/skills/love2d/SKILL.md
```

Claude Code can invoke the skill explicitly with:

```text
/love2d
```

It may also load the skill automatically when the task matches the skill description.

## Recommended pairing

For Love2D code, pair this skill with a LuaJIT / Lua 5.1 compatibility skill such as `lua-luajit`. This Love2D skill focuses on framework-specific behavior, while `lua-luajit` focuses on language-level safety.

## Updating

Replace the copied `love2d` folder with the newer version. If your agent does not detect the update, restart the agent session.
