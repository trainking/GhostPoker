# LuaJIT 2.1 / Lua 5.1 Compatibility Notes

This reference summarizes the compatibility stance used by the `lua-luajit` skill.

## Default target

Assume code should target:

- LuaJIT 2.1
- Lua 5.1-compatible runtimes
- LÖVE/Love2D projects that use LuaJIT or Lua 5.1-style Lua

The safe default is **Lua 5.1 core syntax plus carefully chosen LuaJIT-supported APIs**.

## Why conservative compatibility matters

LuaJIT 2.1 is compatible with Lua 5.1 and also includes some extensions from later Lua versions. However, partial support does not mean full Lua 5.2, 5.3, or 5.4 compatibility.

For AI-generated code, this matters because models often mix Lua versions. This skill should prevent that by defaulting to Lua 5.1-compatible code.

## Avoid by default

Avoid these unless the project explicitly permits them:

- `_ENV`
- `goto`
- `table.pack`
- `table.unpack` as a default assumption; prefer global `unpack` for Lua 5.1 compatibility when needed
- `utf8` standard library
- `//` integer division
- native bitwise operators such as `&`, `|`, `~`, `<<`, `>>`
- to-be-closed variables and `<close>`
- Lua 5.4 attributes such as `<const>`
- Lua 5.4 warning APIs

## Bit operations

LuaJIT provides the `bit` module. When bitwise operations are needed, prefer:

```lua
local bit = require("bit")
```

Then use:

- `bit.band`
- `bit.bor`
- `bit.bxor`
- `bit.bnot`
- `bit.lshift`
- `bit.rshift`
- `bit.arshift`

Do not use Lua 5.3-style bitwise operators by default.

## FFI

LuaJIT FFI is powerful but should not be introduced automatically.

Use FFI only when:

- The user explicitly asks for it.
- The target runtime supports it.
- The platform and packaging implications are understood.
- The codebase already uses FFI or has a clear reason to adopt it.

## LÖVE / Love2D note

Do not assume every LÖVE build has the same LuaJIT version, JIT behavior, or bytecode compatibility. For ordinary source-level Lua, prefer Lua 5.1-compatible code and check the target LÖVE version/platform before relying on LuaJIT-specific details.

## Loading code

Avoid `loadstring`, `load`, bytecode loading, and dynamic code evaluation unless explicitly needed. If used, limit accepted input and explain the risk.

## Practical compatibility rule

When uncertain, write code that would be acceptable in plain Lua 5.1.

Then, only use LuaJIT extensions when they are clearly beneficial and the project target is known.
