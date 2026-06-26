# Web Preview

Use this reference only when a project needs browser preview or web distribution through a Love2D-to-web runtime such as love.js.

This skill does not bundle love.js and does not require every Love2D project to support web preview.

## When web preview is useful

Web preview can help with:

- Sharing quick builds.
- Testing touch controls on phones or tablets.
- Running lightweight demos without asking testers to install LÖVE.

It also adds runtime differences, packaging requirements, and browser security constraints. Keep it optional.

## Runtime assumptions

For browser builds:

- Do not assume desktop LuaJIT or JIT behavior.
- Do not assume raw OS filesystem access.
- Bundle fonts that the game needs; system fonts may not exist.
- Test shaders, canvases, audio autoplay, fullscreen, and input on the target browser.
- Treat `love.filesystem` persistence as browser-managed storage, not a normal local folder.
- Check the chosen web runtime's documentation for unsupported modules or behavioral differences.

## Packaging rules

When creating a web preview:

- Build a `.love` archive from source files.
- Exclude generated web output from the archive.
- Exclude local-only notes, `.git`, build folders, logs, and secrets.
- Preserve third-party license notices for the web runtime and any bundled libraries.
- Do not copy web runtime binaries into this repository or another project unless the user explicitly approves that dependency.

## Browser serving

Modern browser runtimes may require specific HTTP headers, especially when `SharedArrayBuffer` or threaded WebAssembly is involved.

Useful headers often include:

```text
Cross-Origin-Opener-Policy: same-origin
Cross-Origin-Embedder-Policy: require-corp
Cache-Control: no-cache
```

Cautions:

- `file://` is usually not enough for browser preview.
- A plain static server may need header configuration.
- Avoid exposing development servers publicly unless the user explicitly asks.

## Fonts

For text-heavy games or non-Latin text:

- Bundle a font with a clear license.
- Load it through project-relative paths.
- Avoid hard-coded system font paths.
- Keep font files out of this skill unless their license and size are intentional.

## Touch and mobile browsers

When using web preview for phone testing:

- Add touch controls intentionally; do not assume keyboard input exists.
- Avoid using browser-reserved gestures as core controls.
- Test orientation, viewport scaling, and fullscreen behavior.
- Keep virtual-coordinate conversion consistent with screen scaling.

## Review checks

- Is web preview optional rather than mandatory?
- Are third-party runtime licenses preserved?
- Does the build exclude local and generated files correctly?
- Are COOP/COEP or other required headers documented for the chosen runtime?
- Are fonts bundled when the game needs them?
- Are web-specific limitations stated honestly?
