# MiniCLI & zt-shim Genesis Snapshot (v0.0.1)

**A Formally Verifiable, Infinite-Agnostic Intermediate Representation, Zero-Trust Execution Boundary, and Self-Bootstrapping Onion Protocol**

* **Document ID:** `AOM-SPEC-261206-000`
* **Release Tag:** `v0.0.1` (Genesis / Immutable Design Archive)
* **Next Milestone (`v0.0.1`):** Split into dual repositories:
  * **Primary Public Repository:** `github.com/aomaker-org/minicli-zt-shim` (CC0 1.0 / MIT)
  * **Secondary Experimental Fork:** `github.com/fekerr/minicli-zt-shim-exp` (Private lab/scratch)
* **Session Date:** December 6, 2026
* **Author:** Frederick Everett Kerr (`fekerr` / Aomaker)
* **Verification Target:** Lean 4 (Zero-Mathlib, auditing strictly to `[propext, Quot.sound]`)
* **Infinite-Agnostic Invariant:** Agent-agnostic (`agy`, `copilot-cli`, local `Ollama`, MCP), OS-agnostic (Linux/WSL2, Windows, macOS, bare-metal), Filesystem-agnostic (POSIX, NTFS, object stores), Shell-agnostic (`bash`, `pwsh.exe` v7.7+, POSIX `sh`).
