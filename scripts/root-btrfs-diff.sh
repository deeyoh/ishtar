#!/usr/bin/env bash

set -euo pipefail

if [ "$EUID" -ne 0 ]; then
  echo "Run this script with sudo" >&2
  exit 1
fi

top=$(mktemp -d /run/root-diff.XXXXXX)

cleanup() {
  if mountpoint -q "$top"; then
    umount "$top" || return
  fi
  rmdir "$top"
}
trap cleanup EXIT

# temporarily mount the @root-blank subvolume as ro
mount -o ro,subvolid=5 /dev/mapper/enc "$top"

old_transid=$(
  btrfs subvolume find-new "$top/@root-blank" 9999999 |
    sed -n 's/^transid marker was //p'
)


if [[ ! "$old_transid" =~ ^[0-9]+$ ]]; then
  echo "Could not determine baseline transaction ID" >&2
  exit 1
fi

btrfs subvolume find-new "$top/@root" "$old_transid" |
  sed '$d' |
  cut -f17- -d' ' |
  sort -u |
  while IFS= read -r path; do
    actual="$top/@root/$path"

    if [ -L "$actual" ] || [ -d "$actual" ]; then
      continue
    fi

    printf '/%s\n' "$path"
  done
