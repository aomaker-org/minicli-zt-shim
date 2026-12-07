# Slice S8: `.aom` Folder Ownership Droppings & Graceful Race Protocol

## 1. Hierarchical Ownership Scope
A `<dir>/.aom` file governs `<dir>` and all subdirectories beneath it. Before mutating any path `<target>`, an agent walks upward from `<target>` to the workspace root checking for `.aom` droppings.

## 2. O(1) Token Tail-Read Rule (`Last 256 Bytes`)
Agents MUST NOT read the full `.aom` history. Read **only the last 256 bytes** (`tail -c 256` on POSIX; `Seek(-256, End)` in .NET) and inspect the final non-empty line (`owned-status: <state>`):
* **No `.aom` exists:** Atomically create `<dir>/.aom` (`O_CREAT | O_EXCL` on POSIX; `[IO.FileMode]::CreateNew` in .NET) and write:
  `<ISO8601-UTC> | owned-status: <plane_id>`
* **Last line is `owned-status: <your_plane_id>`:** Claim verified; proceed.
* **Last line is `owned-status: FREE`:** Append `<ISO8601-UTC> | owned-status: <your_plane_id>`, re-read the last 256 bytes to confirm you won the race, and proceed.
* **Last line is `owned-status: <other_plane_id>`:** **Yield gracefully**; do not mutate `<dir>` or any descendant path, and log `YIELDED` to `.zt-shim/audit/<plane_id>.ndjson`.

## 3. Release / Handoff
Upon completing work in `<dir>`, append `<ISO8601-UTC> | owned-status: FREE` (LF, `utf8NoBOM`) so another `*-cli` plane can claim the subtree.
