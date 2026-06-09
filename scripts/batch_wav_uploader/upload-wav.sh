#!/usr/bin/env bash
# Upload all .wav files under a directory to Ali OSS via the admin API.
#
# Usage:
#   cd /path/to/wav/files
#   /path/to/upload-wav.sh
#
#   # or pass a directory explicitly:
#   ./upload-wav.sh /path/to/wav/files
#
# Environment overrides:
#   API_URL   default: http://localhost:8000/admin/oss/upload
#   PASSWORD  admin password
#   BUCKET    default: dimsum-audio
#   DIR       OSS prefix, default: wu/

set -euo pipefail

ROOT="${1:-.}"
API_URL="${API_URL:-http://localhost:8000/admin/oss/upload}"
PASSWORD="${PASSWORD:-123456}"
BUCKET="${BUCKET:-dimsum-audio}"
DIR="${DIR:-wu/}"

if [[ ! -d "$ROOT" ]]; then
  echo "Error: not a directory: $ROOT" >&2
  exit 1
fi

files=()
while IFS= read -r -d '' file; do
  files+=("$file")
done < <(find "$ROOT" -type f \( -iname '*.wav' -o -iname '*.WAV' \) -print0)

if [ ${#files[@]} -eq 0 ]; then
  echo "No .wav files found under: $ROOT"
  exit 0
fi

echo "Found ${#files[@]} file(s). Uploading to ${API_URL} (bucket=${BUCKET}, dir=${DIR})"
echo

ok=0
fail=0

for file in "${files[@]}"; do
  echo "[$((ok + fail + 1))/${#files[@]}] Uploading: $file"

  if http_code=$(curl -sS -w "%{http_code}" -o /tmp/upload-wav-response.txt \
    -X POST "$API_URL" \
    -F "password=${PASSWORD}" \
    -F "bucket=${BUCKET}" \
    -F "dir=${DIR}" \
    -F "file=@${file}"); then
    if [[ "$http_code" =~ ^2 ]]; then
      echo "  OK ($http_code)"
      cat /tmp/upload-wav-response.txt
      echo
      ((ok++)) || true
    else
      echo "  FAILED (HTTP $http_code)" >&2
      cat /tmp/upload-wav-response.txt >&2
      echo >&2
      ((fail++)) || true
    fi
  else
    echo "  FAILED (curl error)" >&2
    ((fail++)) || true
  fi
done

echo "Done. success=$ok failed=$fail"
[[ "$fail" -eq 0 ]]
