# Slice S1: MiniCLI Core AST & Cross-Shell Equivalence

## 1. Design Constraints
`MiniCLI` is a total, terminating, side-effect-bounded IR. Every `Stmt` terminates structurally without fuel parameters or unbounded loops.

## 2. Core Primitives & Equivalence Matrix

| MiniCLI Opcode | Arguments | POSIX `bash` Equivalent | `pwsh.exe` (v7.7+) Equivalent |
| :--- | :--- | :--- | :--- |
| `skip` | `()` | `:` | `$null` |
| `seq` | `s1, s2` | `s1; s2` (`set -e`) | `s1; s2` (`$ErrorActionPreference='Stop'`) |
| `assign` | `var, expr` | `var='<escaped>'` | `$var = '<escaped>'` |
| `mkdir_p` | `dir: RelPath` | `mkdir -p -- '<rel>'` | `New-Item -ItemType Directory -Force -Path '<rel>'` |
| `write_file` | `path: RelPath, expr` | `printf '%s' '<esc>' > '<rel>'` | `[IO.File]::WriteAllBytes($p, [Text.Encoding]::UTF8.GetBytes($s))` |
| `run_cmd` | `bin: SafeBin, args: List Expr` | `'<bin>' '<arg1>' ...` | `& '<bin>' @('<arg1>', ...)` |
| `attest_sha256` | `files: List RelPath, out: RelPath` | `sha256sum -- ... > '<out>'` | `Get-FileHash -Algorithm SHA256 ...` |
| `if_eq` | `lhs, rhs, tBranch, fBranch` | `if [ "$a" = "$b" ]; then ...` | `if ($a -ceq $b) { ... } else { ... }` |
| `for_each` | `var, items: List String, body` | `for var in '<i1>' ...; do ...` | `foreach ($var in @('<i1>', ...)) { ... }` |

## 3. Built-In Pure Expressions
* `lit (s : String)` — UTF-8 string literal.
* `var (name : String)` — Scoped environment lookup.
* `concat (a b : Expr)` — Associative string concatenation.
* `rot90 (x y deg : Nat)` — Closed-form integer lattice rotation around `(50, 50)` for `deg mod 360 in {0, 90, 180, 270}`.
