#!/usr/bin/env bash
set -euo pipefail

# bin/zt_shim_agy.sh (v0.0.1) — Independent Zero-Trust Shim for agy on WSL2 Ubuntu
AGENT_ID="agy-wsl"
ROOT_DIR="${ZT_ROOT:-$(pwd)/.zt-shim}"
OUT_DIR="${ROOT_DIR}/out/${AGENT_ID}"
AUDIT_LOG="${ROOT_DIR}/audit/${AGENT_ID}.ndjson"

mkdir -p "${OUT_DIR}" "${ROOT_DIR}/audit"

if [[ "${1:-}" == "--intercept" ]]; then
  OUT_DIR="${OUT_DIR}" AUDIT_LOG="${AUDIT_LOG}" AGENT_ID="${AGENT_ID}" python3 - << 'PY'
import hashlib, json, os, pathlib, subprocess, sys
from datetime import datetime, timezone

out_dir = pathlib.Path(os.environ["OUT_DIR"]).resolve()
audit_log = pathlib.Path(os.environ["AUDIT_LOG"])
agent_id = os.environ["AGENT_ID"]
ALLOW_BINS = {"uv", "python3", "lean", "lake", "sha256sum"}

def audit(op, rel_path, digest, status, detail=""):
    rec = {
        "schema": "zt-shim.v0.0.1",
        "ts": datetime.now(timezone.utc).isoformat(),
        "agent": agent_id,
        "op": op,
        "rel_path": rel_path,
        "sha256": digest,
        "status": status,
        "detail": detail,
    }
    with audit_log.open("a", encoding="utf-8") as f:
        f.write(json.dumps(rec, separators=(",", ":")) + "\n")
    print(json.dumps(rec))

def validate_relpath(raw: str) -> pathlib.Path:
    if not raw or "\x00" in raw or raw.startswith(("/", "\\")) or ":" in raw:
        raise ValueError("unsafe_root_or_drive")
    parts = pathlib.PurePosixPath(raw.replace("\\", "/")).parts
    if any(p in ("..", ".") for p in parts):
        raise ValueError("path_traversal_blocked")
    target = (out_dir / pathlib.Path(*parts)).resolve()
    if out_dir not in target.parents and target != out_dir:
        raise ValueError("sandbox_escape_blocked")
    return target

try:
    call = json.loads(sys.stdin.read())
    op = call.get("op", "")

    if op == "write_file":
        rel = call["path"]
        target = validate_relpath(rel)
        data = call["content"].encode("utf-8")
        target.parent.mkdir(parents=True, exist_ok=True)
        target.write_bytes(data)
        digest = hashlib.sha256(data).hexdigest()
        audit("write_file", rel, digest, "OK")

    elif op == "run_cmd":
        b = call["bin"]
        args = [str(a) for a in call.get("args", [])]
        if b not in ALLOW_BINS:
            raise ValueError(f"disallowed_binary:{b}")
        res = subprocess.run([b, *args], cwd=out_dir, capture_output=True, text=True, timeout=30)
        digest = hashlib.sha256(res.stdout.encode("utf-8")).hexdigest()
        audit("run_cmd", b, digest, "OK" if res.returncode == 0 else f"EXIT_{res.returncode}", res.stderr[:200])

    else:
        raise ValueError(f"unknown_op:{op}")

except Exception as e:
    audit("reject", "", "", "DENIED", str(e))
    sys.exit(1)
PY
  exit 0
fi

export ZT_SHIM_VERSION="0.0.0"
export ZT_AGENT_ID="${AGENT_ID}"
export ZT_OUT_DIR="${OUT_DIR}"
export ZT_AUDIT_LOG="${AUDIT_LOG}"

echo "[zt-shim v0.0.1] Launching agy (namespace=${AGENT_ID}, sandbox=${OUT_DIR})"
exec agy "$@"
