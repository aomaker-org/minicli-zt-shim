# Slice S2: zt-shim Wire Envelope & Audit Format

## 1. Inbound Request Frame (UTF-8 JSON)
Every intercepted tool call must conform to a single JSON object:
* `schema` *(string, required)*: Schema identifier (`"zt-shim.v0.0.1"` in Genesis snapshot; `"zt-shim.v0.0.1"` in v0.0.1 release).
* `plane_id` *(string, optional)*: Expected namespace (`"agy-wsl"`, `"copilot-ps7"`, or custom plane token).
* `op` *(string, required)*: One of `"mkdir_p"`, `"write_file"`, `"run_cmd"`, `"attest_sha256"`.
* `path` *(string)*: Relative POSIX-normalized target path (for `mkdir_p`, `write_file`).
* `content` *(string)*: UTF-8 payload (for `write_file`, max `1,048,576` bytes).
* `bin` *(string)* & `args` *(array of strings)*: Executable and argument vector (for `run_cmd`).

## 2. Outbound Audit Record (NDJSON, `utf8NoBOM`, LF)
Every accepted or rejected call appends one JSON line to `.zt-shim/audit/<plane_id>.ndjson`:
* `schema`: Active schema tag
* `ts`: ISO-8601 UTC timestamp (`YYYY-MM-DDTHH:MM:SS.ffffffZ`)
* `agent`: Active `<plane_id>`
* `op`: Executed opcode or `"reject"`
* `rel_path`: Normalized relative path or binary name
* `sha256`: Lowercase 64-hex-digit `SHA-256` digest of written bytes or `stdout`
* `status`: `"OK"`, `"DENIED"`, `"YIELDED"`, or `"EXIT_<int>"`
* `detail`: Canonical error code or truncated `stderr` (`<= 200` chars)

## 3. Canonical Error Codes (Fail-Closed)
* `invalid_schema` — Missing or mismatched `schema` version.
* `unsafe_root_or_drive` — Leading `/`, `\`, drive colon `:`, or NUL byte `\x00`.
* `path_traversal_blocked` — Segment equals `.` or `..` or escapes `out/<plane_id>/`.
* `disallowed_binary` — `bin` not present in active plane's `SafeBin` allowlist.
* `unknown_op` — `op` outside `MiniCLI` primitive set.
* `payload_limit_exceeded` — Content exceeds configured byte cap.
* `ownership_yielded` — Directory `.aom` tail reports `owned-status: <other_plane_id>`.
