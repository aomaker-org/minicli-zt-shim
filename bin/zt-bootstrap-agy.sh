#!/usr/bin/env bash
set -euo pipefail
IFS=$'\n\t'

# bin/zt-bootstrap-agy.sh (v0.0.1) — Native WSL2 Ubuntu zero-trust bootstrap for agy
PLANE_ID="agy-wsl"
SPEC_VER="v0.0.1"
BUNDLE="minicli-zt-shim-${SPEC_VER}"
RCLONE_REMOTE="${RCLONE_REMOTE:-gdrive:transfer/${BUNDLE}}"

ZT_ROOT="$(pwd)/.zt-shim"
SPEC_DIR="${ZT_ROOT}/spec/${BUNDLE}"
OUT_DIR="${ZT_ROOT}/out/${PLANE_ID}"
AUDIT_LOG="${ZT_ROOT}/audit/${PLANE_ID}.ndjson"

mkdir -p "${ZT_ROOT}/spec" "${OUT_DIR}" "${ZT_ROOT}/audit"

echo "[${PLANE_ID}] Fetching ${BUNDLE}.zip from ${RCLONE_REMOTE}..."
rclone copyto "${RCLONE_REMOTE}/${BUNDLE}.zip" "${ZT_ROOT}/spec/${BUNDLE}.zip"

rm -rf "${SPEC_DIR}"
unzip -q "${ZT_ROOT}/spec/${BUNDLE}.zip" -d "${ZT_ROOT}/spec"

echo "[${PLANE_ID}] Verifying SHA256SUMS.txt..."
(
  cd "${SPEC_DIR}"
  sha256sum -c SHA256SUMS.txt
)

export ZT_PLANE_ID="${PLANE_ID}"
export ZT_SPEC_DIR="${SPEC_DIR}"
export ZT_OUT_DIR="${OUT_DIR}"
export ZT_AUDIT_LOG="${AUDIT_LOG}"

echo "[${PLANE_ID}] Verified. Entry protocol (${SPEC_DIR}/AI.md):"
cat "${SPEC_DIR}/AI.md"
