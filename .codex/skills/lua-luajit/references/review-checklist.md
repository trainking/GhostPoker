# Review Checklist

Use this checklist when reviewing Lua intended for LuaJIT 2.1 / Lua 5.1.

## Compatibility

- [ ] No `_ENV` usage unless explicitly supported.
- [ ] No Lua 5.3-style native bitwise operators.
- [ ] No `//` integer division.
- [ ] No Lua 5.4 attributes such as `<const>` or `<close>`.
- [ ] No reliance on `table.pack`, `table.unpack`, or `utf8` unless the runtime provides them.
- [ ] Bit operations use `require("bit")` when targeting LuaJIT.

## Scope and globals

- [ ] Variables are local by default.
- [ ] Imported modules are local.
- [ ] Helper functions are local unless intentionally exported.
- [ ] Any global writes are intentional and documented.
- [ ] No typo-created globals.

## Modules

- [ ] Module returns a table or follows the existing project convention.
- [ ] Top-level side effects are minimal.
- [ ] Module state is intentional, not accidental.
- [ ] Dependency loading is not repeated in hot loops.

## Functions and methods

- [ ] `:` definitions are called with `:`.
- [ ] `.` definitions are called with `.` unless `self` is passed explicitly.
- [ ] Function names and return values are clear.
- [ ] Multiple return values are handled intentionally.

## Tables

- [ ] Dense arrays stay dense if `#` or `ipairs` is used.
- [ ] Sparse data uses map-style tables or explicit counters.
- [ ] Code does not rely on `pairs` order.
- [ ] Table mutation during iteration is safe.

## Logic

- [ ] Code remembers that only `nil` and `false` are false.
- [ ] Checks distinguish `nil`, `false`, and `0` where needed.
- [ ] Defaults do not accidentally override valid `false` values.

## Risky APIs

- [ ] No casual use of `debug`.
- [ ] No casual use of `ffi`.
- [ ] No casual use of `load`, `loadstring`, or bytecode loading.
- [ ] No shell execution unless explicitly requested and reviewed.

## Final response

When reporting review findings:

1. Mention concrete issues first.
2. Tie each issue to a compatibility or maintainability risk.
3. Suggest the smallest fix.
4. Avoid rewriting the whole file unless requested.
