# Flow Ledger: `tjdevries/syntax_objects.vim`

## Upstream Audit (Step 1)
- Base commit: `upstream/master` (`4b14480`)
- License: MIT (root `LICENSE`, all source files MIT; permissive only, `rattle-opt` publishable)
- AI policy: none declared
- Open PRs: none

## Proved Rattle Kernels (Steps 2-3)
- `//base:syntax_objects_base` (`#![total]`, `proved = True`, 0 axioms): `synstack_contains_base`, `skip_current_run_base` (proving single-step advancement stops at the exact first non-matching column).
- `//opt:syntax_objects_opt` (`#![total]`, `proved = True`, 0 axioms): `build_match_lut_opt`, `synstack_contains_cached_opt`.
- Bridge: `//:syntax_objects_bridge` -> `//:libsyntax_objects_rattle.so`.
- Planted-bug check (Rattle): removed `check_trans &&` in `opt/src/lib.rt` -> rejected by `bazel test //opt:syntax_objects_opt_test`; restored and re-passed.

## Correctness Fix PR (`fix/options-copy-and-ignore-current`)
- Unmodified upstream RED failures recorded on `master` (`4b14480`):
  - `get_group('statement', { check_trans = true }, 1, 1)` returned `{ start = {-1,-1}, finish = {-1,-1} }` because `table.copy` iterated with `ipairs` instead of `pairs`, dropping all string-keyed options.
  - `get_group('vimvar', { ignore_current = true, direction = 1 }, 1, 5)` on `let a=b` returned `nil` instead of `{ start = {1,7}, finish = {1,7} }` because `ignore_current` incremented `column = column + direction` twice per iteration, jumping over the 1-character `=` separator directly onto `b`.
- Fix verified GREEN (`test/syntax_objects_fix_spec.lua`, 3/3 pass) and 2/2 planted bugs caught.

## Discarded Optimization Candidate (`synID` caching)
- Pinned CPU-0 Neovim v0.12.6 measurement on 100-line Vim script buffer (5,699 cells): upstream `504.607 ms` vs cached-synID `500.253 ms` (**1.01x**, within noise).
- Root cause: Vim's `synstack(line, col)` C syntax engine accounts for >99% of scan time (~88 us/cell), while `synIDattr` accounts for <1%.
- Decision: discarded as a non-win per rattlecage Step 3; only the verified correctness fix PR is submitted upstream.
