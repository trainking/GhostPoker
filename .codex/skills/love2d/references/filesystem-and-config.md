# Filesystem and Config

## `conf.lua`

`conf.lua` runs before LÖVE modules are loaded and defines project-level configuration.

Common fields:

- `t.version`: intended LÖVE version.
- `t.identity`: save directory name for the game.
- `t.window.title`: window title.
- `t.window.width` / `t.window.height`: default window size.
- `t.window.resizable`: whether the window can be resized.
- `t.window.highdpi`: high-DPI behavior.
- `t.modules.*`: enable/disable modules.

## Version

Set `t.version` to the version the game targets, for example `11.5`, when creating a new project. If modifying an existing project, preserve its target unless the user asks to upgrade.

## Identity

Use a stable `t.identity` before writing saves. This helps keep save data organized and portable.

Do not set `t.identity` to an absolute path. It is a directory name, not a full filesystem location.

## Module disabling

Do not disable modules casually. Only disable a module if the project definitely does not use it.

Important constraints:

- `love.filesystem` is mandatory.
- The `love` module itself is mandatory.
- `love.graphics` needs `love.window`.

## Save data

Use `love.filesystem` for portable save data:

- `love.filesystem.write`
- `love.filesystem.read`
- `love.filesystem.append`
- `love.filesystem.createDirectory`
- `love.filesystem.getInfo`
- `love.filesystem.getSaveDirectory` for debugging/logging only

Avoid raw `io.open` for normal game saves.

## Data format

For simple beginner-friendly saves, prefer a small explicit serializer or simple line/key-value format. Avoid unsafe `load` of save data unless the project deliberately accepts the risk.

For JSON, only use a JSON library that already exists in the project or is explicitly added by the user.
