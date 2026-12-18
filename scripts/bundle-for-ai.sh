#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT_FILE="${HOME}/.cache/vpnctl-ai-bundle.txt"

{
  echo "# vpnctl Full Context Bundle"
  echo ""
  while IFS= read -r -d '' file; do
    rel="${file#"${REPO_DIR}/"}"
    echo "========================================"
    echo "FILE: ${rel}"
    echo "========================================"
    cat "${file}"
    echo ""
  done < <(
    find "${REPO_DIR}" \
      -path "${REPO_DIR}/.git" -prune -o \
      -name ".env" -prune -o \
      -type f -print0 | sort -z
  )
} > "${OUT_FILE}"

echo "Bundle written to: ${OUT_FILE}"
if [[ -n "${WAYLAND_DISPLAY:-}" ]] && command -v wl-copy >/dev/null 2>&1; then
  wl-copy < "${OUT_FILE}" >/dev/null 2>&1
  echo "Copied vpnctl bundle to Wayland clipboard."
fi
