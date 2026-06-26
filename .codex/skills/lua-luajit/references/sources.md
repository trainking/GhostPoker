# Sources

This skill was built from the following primary references and conservative LuaJIT/Lua 5.1 practices. Links are references only; official documentation text is summarized, not copied.

## Agent Skills format

- OpenAI Developers — Skills / Agent Skills documentation
  https://developers.openai.com/api/docs/guides/tools-skills

- OpenAI Developers — Agent Skills for Codex
  https://developers.openai.com/codex/skills

- Claude Code Docs — Extend Claude with skills
  https://code.claude.com/docs/en/skills

- Agent Skills overview
  https://agentskills.io/home

## Lua / LuaJIT

- LuaJIT 2.1 Extensions
  https://luajit.org/extensions.html

- Lua 5.1 Reference Manual
  https://www.lua.org/manual/5.1/manual.html

## LÖVE / Love2D

- LÖVE Wiki — Main Page
  https://love2d.org/wiki/Main_Page

- LÖVE Wiki — Source Obfuscation
  https://love2d.org/wiki/Source_Obfuscation

## Notes

- LuaJIT 2.1 is described by its official documentation as fully upwards-compatible with Lua 5.1 and partially compatible with later Lua features.
- The skill intentionally defaults to Lua 5.1-compatible code even when LuaJIT supports selected later-version extensions.
- LÖVE / Love2D projects should still verify their target LÖVE version, LuaJIT availability, and platform behavior before relying on LuaJIT-specific features or bytecode.
- This repository is not affiliated with OpenAI, Anthropic, LuaJIT, Lua, or LÖVE / Love2D.
