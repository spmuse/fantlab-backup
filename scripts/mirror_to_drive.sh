#!/bin/sh
# Mirror one FantLab backup snapshot to Google Drive.
# Usage: mirror_to_drive.sh <snapshot-dir> [YYYY-MM-DD]
# Creates "FantLab Backups/<date>/" in Drive and uploads the 5 data files
# (ratings.json, reviews.json, ratings.csv, profile.json, diff.json).
# The raw/ HTML folder is intentionally NOT mirrored — it stays local.
# Re-running is safe: files already present in the date folder are skipped.
set -eu

SNAPSHOT_DIR=${1:?usage: mirror_to_drive.sh <snapshot-dir> [date]}
DATE=${2:-$(basename "$SNAPSHOT_DIR")}
PARENT_ID="1reGKNvib0rNTZK-KkArSuHdDYDjfoQM2"  # "FantLab Backups" in Drive
CLI=/opt/hatch/bin/hatch_gws_cli

# Find the date subfolder, or create it.
PARAMS="{\"q\":\"name = '$DATE' and '$PARENT_ID' in parents and mimeType = 'application/vnd.google-apps.folder' and trashed=false\",\"pageSize\":5}"
FOLDER_ID=$($CLI drive files list --params "$PARAMS" | python3 -c "import json,sys; fs=json.load(sys.stdin).get('files',[]); print(fs[0]['id'] if fs else '')")
if [ -z "$FOLDER_ID" ]; then
  FOLDER_ID=$($CLI drive files create --params '{"ignoreDefaultVisibility":true}' --json "{\"name\":\"$DATE\",\"mimeType\":\"application/vnd.google-apps.folder\",\"parents\":[\"$PARENT_ID\"]}" | python3 -c "import json,sys; print(json.load(sys.stdin)['id'])")
  echo "created Drive folder $DATE ($FOLDER_ID)"
fi

for f in ratings.json reviews.json ratings.csv profile.json diff.json; do
  EXISTS=$($CLI drive files list --params "{\"q\":\"name = '$f' and '$FOLDER_ID' in parents and trashed=false\",\"pageSize\":5}" | python3 -c "import json,sys; print(len(json.load(sys.stdin).get('files',[])))")
  if [ "$EXISTS" != "0" ]; then
    echo "skip $DATE/$f (already in Drive)"
    continue
  fi
  $CLI drive files create --params '{"ignoreDefaultVisibility":true}' --json "{\"name\":\"$f\",\"parents\":[\"$FOLDER_ID\"]}" --upload "$SNAPSHOT_DIR/$f" >/dev/null
  echo "uploaded $DATE/$f"
done

echo "Drive folder: https://drive.google.com/drive/folders/$FOLDER_ID"
