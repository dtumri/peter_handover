#!/usr/bin/env bash
#
# move_pulseq_files.sh – minimal deploy with toppeN.entry → toppe0.entry
#
set -euo pipefail
shopt -s nullglob dotglob

BASE="/export/home/sdc/pulseq"
TMP_DIR="${BASE}/tmp"
DEST_ENTRY="${BASE}/sequence_files/v6"
DEST_OTHER="${BASE}/sequence_files/seq2ge"

# -------------------------------------------------------------------------
# locate *.tar
mapfile -t tarballs < <(find "$TMP_DIR" -maxdepth 1 -type f -name '*.tar' | sort)
(( ${#tarballs[@]} )) || { echo "No tar files in $TMP_DIR"; exit 1; }

# -------------------------------------------------------------------------
echo "Deleting old contents ..."
rm -rf "${DEST_ENTRY:?}"/* "${DEST_OTHER:?}"/*

# -------------------------------------------------------------------------
for tarfile in "${tarballs[@]}"; do
    echo "Extracting $(basename "$tarfile")"
    tar -xf "$tarfile" -C "$TMP_DIR"
done

# -------------------------------------------------------------------------
echo "Moving .entry files → v6/   (toppeN.entry ⇒ toppe0.entry)"
find "$TMP_DIR" -maxdepth 1 -type f -name '*.entry' -print0 |
while IFS= read -r -d '' file; do
    base=$(basename "$file")
    if [[ $base == toppeN.entry || $base =~ ^toppe[0-9]+\.entry$ ]]; then
        mv -f "$file" "${DEST_ENTRY}/toppe0.entry"
    else
        mv -f "$file" "$DEST_ENTRY/"
    fi
done

echo "Moving remaining files → seq2ge/"
find "$TMP_DIR" -maxdepth 1 -type f ! -name '*.entry' -exec mv -t "$DEST_OTHER" {} +

# -------------------------------------------------------------------------
echo "Cleaning up $TMP_DIR"
rm -rf "${TMP_DIR:?}"/*

echo "Pulseq sequence deployment completed successfully."
exit 0
