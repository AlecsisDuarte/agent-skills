#!/usr/bin/env bash
# Registers this repository's skills/, rules/, and agents/ directories globally
# in Antigravity via ~/.gemini/config/{skills,rules,agents}.json.
#
# Usage:
#   ./setup.sh             Register this repo globally (idempotent)
#   ./setup.sh --status    Show registration status
#   ./setup.sh --uninstall Remove this repo's entries from global manifests

set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
CONFIG_DIR="${HOME}/.gemini/config"
ACTION="install"

case "${1:-}" in
  ""|--install)
    ACTION="install"
    ;;
  --status)
    ACTION="status"
    ;;
  --uninstall)
    ACTION="uninstall"
    ;;
  -h|--help)
    sed -n '2,8p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
    exit 0
    ;;
  *)
    echo "Unknown option: $1 (try --help)" >&2
    exit 1
    ;;
esac

if ! command -v python3 >/dev/null 2>&1; then
  echo "Error: python3 is required to safely update JSON manifests." >&2
  exit 1
fi

mkdir -p "${CONFIG_DIR}"

python3 - "${ACTION}" "${REPO_DIR}" "${CONFIG_DIR}" <<'PY'
import json
import os
import sys
import tempfile

action, repo_dir, config_dir = sys.argv[1], sys.argv[2], sys.argv[3]
kinds = ("skills", "rules", "agents")


def load_manifest(manifest_path):
    if not os.path.exists(manifest_path):
        return None
    with open(manifest_path, "r", encoding="utf-8") as f:
        data = json.load(f)
    if not isinstance(data, dict):
        raise ValueError(f"{manifest_path} must contain a JSON object")
    return data


def write_manifest_atomic(manifest_path, data):
    fd, tmp_path = tempfile.mkstemp(prefix=".manifest-", suffix=".tmp", dir=config_dir)
    try:
        with os.fdopen(fd, "w", encoding="utf-8") as f:
            json.dump(data, f, indent=2)
            f.write("\n")
        os.replace(tmp_path, manifest_path)
    except Exception:
        if os.path.exists(tmp_path):
            os.unlink(tmp_path)
        raise


def has_entry(data, target_path):
    entries = data.get("entries", [])
    return any(
        isinstance(e, dict) and os.path.normpath(e.get("path", "")) == os.path.normpath(target_path)
        for e in entries
    )


for kind in kinds:
    target_path = os.path.join(repo_dir, kind)
    manifest_path = os.path.join(config_dir, f"{kind}.json")
    data = load_manifest(manifest_path)

    if action == "status":
        registered = bool(data and has_entry(data, target_path))
        state = "registered" if registered else "not registered"
        print(f"[{state}] {manifest_path} -> {target_path}")
        continue

    if action == "install":
        if not os.path.isdir(target_path):
            print(f"[skipped] {target_path} does not exist")
            continue
        if data is None:
            data = {"entries": []}
        entries = data.setdefault("entries", [])
        if not isinstance(entries, list):
            raise ValueError(f"'entries' in {manifest_path} must be a list")
        if has_entry(data, target_path):
            print(f"[ok] already registered in {manifest_path}")
        else:
            entries.append({"path": target_path})
            write_manifest_atomic(manifest_path, data)
            print(f"[added] {target_path} -> {manifest_path}")
        continue

    if action == "uninstall":
        if data is None or not has_entry(data, target_path):
            print(f"[ok] not present in {manifest_path}")
            continue
        data["entries"] = [
            e
            for e in data.get("entries", [])
            if not (
                isinstance(e, dict)
                and os.path.normpath(e.get("path", "")) == os.path.normpath(target_path)
            )
        ]
        # Clean up file if no other entries or keys remain
        remaining_keys = {k for k, v in data.items() if v}
        if not remaining_keys:
            os.unlink(manifest_path)
            print(f"[removed] deleted now-empty {manifest_path}")
        else:
            write_manifest_atomic(manifest_path, data)
            print(f"[removed] {target_path} from {manifest_path}")
PY

if [[ "${ACTION}" == "install" ]]; then
  echo ""
  echo "Done! Antigravity will pick up changes from ${REPO_DIR} on your next turn."
fi
