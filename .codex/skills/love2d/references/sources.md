# Sources

Checked on: 2026-05-06

Primary references used while building this skill:

- LÖVE official site: https://love2d.org/
  - Free/open-source status.
  - Current download version as of the checked date.
  - Commercial-use note.
  - Platform support.
- LÖVE License: https://love2d.org/wiki/License
  - LÖVE software license.
  - LÖVE documentation license notes.
- LÖVE 11.5 API reference: https://love2d-community.github.io/love-api/
  - `love.conf`
  - `love.load`
  - `love.update(dt)`
  - `love.draw`
  - input callbacks
  - `love.filesystem`
  - `love.graphics`
  - `love.audio`
  - `Source:clone`
- LÖVE Wiki: https://love2d.org/wiki/Main_Page
- LÖVE Wiki — `love.graphics.captureScreenshot`: https://love2d.org/wiki/love.graphics.captureScreenshot
- LÖVE GitHub repository: https://github.com/love2d/love
- love.js project: https://github.com/2dengine/love.js
  - Browser-preview runtime and loader reference.
- push.lua project: https://github.com/Ulydev/push
  - Optional virtual-resolution scaling approach.
- MDN — Cross-Origin-Opener-Policy: https://developer.mozilla.org/en-US/docs/Web/HTTP/Reference/Headers/Cross-Origin-Opener-Policy
- MDN — Cross-Origin-Embedder-Policy: https://developer.mozilla.org/en-US/docs/Web/HTTP/Reference/Headers/Cross-Origin-Embedder-Policy
- Codex Agent Skills documentation: https://developers.openai.com/codex/skills
- OpenAI Skills API documentation: https://developers.openai.com/api/docs/guides/tools-skills
- Claude Code Skills documentation: https://code.claude.com/docs/ja/skills

Notes:

- This repository does not copy large portions of the LÖVE wiki. It summarizes practical rules for AI coding agents and links to sources.
- The official LÖVE documentation is the source of truth for exact API signatures.
- Some LÖVE wiki pages are community-maintained; verify version-sensitive APIs against the project target version before making changes.
- This repository is not affiliated with OpenAI, Anthropic, LuaJIT, Lua, or the LÖVE / Love2D project.
- The MIT License in this repository applies to this repository's original text, examples, and structure. Linked external projects and documentation keep their own licenses.
- Third-party libraries or runtimes such as love.js and push.lua are optional references, not bundled dependencies. Preserve their licenses and ask the user before adding dependencies to a project.
