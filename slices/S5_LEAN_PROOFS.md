# Slice S5: Lean 4 Formal Verification Obligations

## 1. Axiom Budget
All modules in `MiniCLI` must compile under Lean 4 without Mathlib and pass `#print axioms` auditing strictly to `[propext, Quot.sound]` (no `sorryAx`, no `Classical.choice` unless explicitly isolated).

## 2. Core Theorem Targets
1. **`parseRelPath_sound`:** If `parseRelPath raw = some p`, then every segment in `p` satisfies `nonEmpty`, `noSlash`, `noColon`, `noNul`, and `notDotDot`.
2. **`exec_workspace_confined`:** For any initial state `st`, program `prog : Stmt`, and resulting state `st'`, any modified file key `q` in `st'.files` is a valid `RelPath`.
3. **`rot90_order4`:** For all `x y : Nat`, applying `rot90` four consecutive times with `deg = 90` yields `(x, y)` identically (`100 - (100 - x) = x` for `x <= 100`).
4. **`rot90_port_closure`:** The cardinal port set `{(50,0), (100,50), (50,100), (0,50)}` is closed under `rot90 _ _ 90`.
5. **`quotePosix_roundtrip` & `quotePwsh_roundtrip`:** Lexing `quotePosix s` (resp. `quotePwsh s`) produces a single literal token equal to `s` for every valid UTF-8 string `s`.
