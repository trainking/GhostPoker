# Contributing

Contributions are welcome.

This repository is intentionally conservative. It is not trying to be a complete Lua textbook or a universal style guide. The goal is to help AI coding agents write safer Lua for LuaJIT 2.1 / Lua 5.1-compatible runtimes.

## Contribution guidelines

Please prefer changes that are:

- Grounded in LuaJIT 2.1 / Lua 5.1 compatibility.
- Useful for AI coding agents.
- Practical for real projects, especially small game projects.
- Clear about trade-offs and exceptions.
- Small enough to review.

## Avoid

Please avoid adding:

- Project-specific preferences presented as universal rules.
- Large copied sections from official documentation.
- Advanced FFI or metatable-heavy patterns as default guidance.
- Lua 5.4-oriented advice unless it is clearly marked as out of scope for LuaJIT/Lua 5.1.

## Suggested issue types

- Compatibility correction
- Missing pitfall
- Better review checklist item
- Better example
- Skill triggering/description improvement
