# Target Sheet: `tjdevries/syntax_objects.vim`

## 1. Repository & Upstream Policy

- **Upstream:** `https://github.com/tjdevries/syntax_objects.vim`
- **Fork:** `https://github.com/offlineartisan/syntax_objects.vim`
- **Base branch:** `master` (`4b14480`)
- **License:** MIT (`LICENSE` at repo root, Copyright (c) 2017 TJ DeVries). All Lua/Vim files (`lua/syntax_objects/init.lua`, `autoload/syntax_objects.vim`, `test/syntax_objects.vader`) are MIT with no copyleft headers.
- **Open PRs:** None.
- **AI policy / CONTRIBUTING:** None in repository.
- **Existing tests:** `test/syntax_objects.vader` (6 Vader test cases).

## 2. Execution Environments & Build Matrix

| Target | Hot-Path Backend | Runtime / Arch | Verification Method |
|---|---|---|---|
| Neovim (Linux x86-64) | LuaJIT 2.1 (`nvim v0.12.6`) | x86-64 Linux (AMD Ryzen 9 7900X3D) | Native run (`nvim --headless`) |
| Standalone LuaJIT | LuaJIT 2.1.1795877850 | x86-64 Linux | Native FFI parity |
| Neovim (macOS / ARM64 / Windows) | LuaJIT / Lua 5.1 | Not tested on this host | Not tested |

## 3. Configuration Options

`syntax_objects.get_group(arg_group, options, start_line, start_column)` supports options: `direction` (`-1`, `0`, `1`), `ignore_current` (`bool`), `fast` (`false`, `'start'`, `'finish'`), `force` (`bool`), and `check_trans` (`bool`).

## 4. Shipped-Build Impact Truth Table

| File / Function | Callers | Reached in shipped builds? |
|---|---|---|
| `lua/syntax_objects/init.lua`: `table.copy`, `search_group`, `in_group`, `get_groups_at_position` | `autoload/syntax_objects.vim` (`syntax_objects#get_group`, `syntax_objects#move_to_group`, `syntax_objects#groups_at_cursor`) | Yes (every syntax-object motion/search) |

## 5. Exactness Contract

- **Regime A (Exact discrete equivalence):**
  - Correctness fix PR (`fix/options-copy-and-ignore-current`): fixes `table.copy` dropping dictionary keys (`check_trans`, `force`, `fast`) and fixes double `column = column + direction` skipping every other column in `ignore_current`.
  - Optimization PR (`perf/cache-synid-and-avoid-allocs`): for every `(group, options, start_line, start_column)` query, returns the exact same `{start, finish}` table (or `nil`) and `plugin.count` as unmodified `master` (`4b14480`).

## 6. Role of Rattle

- x86-64 Linux (`rattle-opt` branch): proves (`#![total]`, `0` axioms) that memoized `synID -> bool` lookup (`build_match_lut_opt` + `synstack_contains_cached_opt`) returns the exact same boolean as per-cell `synstack_contains_base` for all `synstack` slices.
- Upstream PR branches: two clean pure-Lua branches (`fix/options-copy-and-ignore-current` and `perf/cache-synid-and-avoid-allocs`) with disjoint hunks and zero Rattle artifacts.
