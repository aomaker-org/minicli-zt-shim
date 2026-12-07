# Slice S3: Capability Matrix & Path Confinement

## 1. Path Confinement (`RelPath`)
A valid `RelPath` is a `List Segment` where every `Segment` satisfies:
1. `val != ""` (non-empty)
2. `c != '/'` and `c != '\'` and `c != ':'` and `c != '\x00'` for all characters `c`
3. `val != "."` and `val != ".."`
4. Canonical resolved path must have `.zt-shim/out/<plane_id>/` as a strict prefix, rejecting symlinks or junctions pointing outside the sandbox.

## 2. Default `SafeBin` Allowlist

| Binary | `agy-wsl` (Linux/WSL2) | `copilot-ps7` (Windows PS7) | Permitted Role |
| :--- | :---: | :---: | :--- |
| `uv` | Allowed | Allowed | Ephemeral Python tool runner (`uv run`) |
| `python3` / `python` | Allowed (`python3`) | Allowed (`python`) | Deterministic IR/SVG/JSON generators |
| `lean` | Allowed | Allowed | Kernel type-checking & proof verification |
| `lake` | Allowed | Allowed | Lean 4 build & dependency-free audit |
| `sha256sum` | Allowed | N/A (native .NET SHA256) | Content attestation |

## 3. Resource Quotas
* Max single `write_file` payload: `1 MiB` (`1,048,576` bytes)
* Max `run_cmd` wall-clock timeout: `30` seconds
* Max `for_each` iteration bound: `1,024` items
* Cross-plane access: **DENIED** (Plane A cannot read/write Plane B directories)
