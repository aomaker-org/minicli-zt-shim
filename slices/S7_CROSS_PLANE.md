# Slice S7: Cross-Plane Reconciliation Protocol (Future Bridge)

## 1. Non-Interference Invariant
During normal execution, `agy-wsl` and `copilot-ps7` share no locks, sockets, or mutable files.

## 2. Read-Only Convergence & Verification
A future reconciler (`zt-reconcile`) operates strictly read-only across `.zt-shim/audit/*.ndjson` and `.zt-shim/out/*/`:
1. **Hash Parity Check:** Compares `sha256` digests for identical `rel_path` targets generated independently on `agy-wsl` and `copilot-ps7`.
2. **Deterministic Promotion:** Artifacts whose `SHA-256` digests match across both planes (or pass Lean 4 witness checks) are promoted into a read-only release bundle with a combined `SHA256SUMS.txt`.
3. **Conflict Handling:** Divergent digests for the same `rel_path` halt promotion and emit a structured diff report without overwriting either plane's output.
