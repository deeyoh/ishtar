#!/usr/bin/env bash

# Copies content in preparation for root erasure. This script
# is intended to be executed as a one-time migration script.
# It will refuse to run if any source has already become a 
# symblink. The script copies over the following content that is 
# shared among all Darling Erasure + Btrfs machines:
#
# - NetworkManager
# - machine-id

set -euo pipefail

if [ "$EUID" -ne 0 ]; then
  echo "Run this script with sudo" >&2
  exit 1
fi

if ! mountpoint -q /persist; then
  echo "/persist must be mounted before migration" >&2
  exit 1
fi

for source in \
  /etc/NetworkManager/systemc-connections \
  /etc/machine-id \
  /var/lib/NetworkManager/secret_key \
  /var/lib/NetworkManager/seen-bssids \
  /var/lib/NetworkManager/timestamps
do
  if [ -L "$source" ]; then
    echo "Refusing migration: $source is already a symlink." >&2
    echo "Check its target; persistence may already be active. Try readlink -f $source" >&2
    exit 1
  fi
done

install -d -m 700 \
  /persist/etc/NetworkManager/system-connections \
  /persist/var/lib/NetworkManager

cp -a /etc/NetworkManager/system-connections/. \
  /persist/etc/NetworkManager/system-connections/

for file in secret_key seen-bssids timestamps; do
  if test -f "/var/lib/NetworkManager/$file"; then
   cp -a "/var/lib/NetworkManager/$file" \
      "/persist/var/lib/NetworkManager/$file"
  fi
done

cp -a /etc/machine-id /persist/etc/machine-id
