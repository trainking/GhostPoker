# Version and Scope

## Default target

The default target for this skill is LÖVE / Love2D 11.x. As of 2026-05-06, use LÖVE 11.5 as the reference release unless the project states another version.

## Check the project version first

Before making version-sensitive changes, inspect:

- `conf.lua`, especially `t.version`.
- README or project docs.
- Existing API style.
- Existing color ranges.
- Existing third-party libraries that may target an older LÖVE version.

## LÖVE 11.x assumptions

For LÖVE 11.x:

- Color components for drawing APIs are in the `0..1` range.
- Lua should be written with LuaJIT / Lua 5.1 compatibility in mind.
- `conf.lua` can set `t.version`, `t.identity`, `t.window`, and modules.
- `love.filesystem` is the default path for portable game save data.

## Avoid old-version habits

Do not emit old Love2D 0.10-era assumptions unless the project explicitly targets those versions. Common old habits include:

- `love.graphics.setColor(255, 255, 255)` style color values.
- Deprecated callback signatures from older versions.
- Old `conf.lua` names such as `t.screen`.

## Do not overfit to one project

This skill should set framework guardrails, not force a specific game architecture. If the project uses a clear pattern, preserve it unless the user asks for a refactor.
