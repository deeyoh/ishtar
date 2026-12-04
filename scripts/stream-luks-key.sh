#!/bin/bash

# Streams the luks key over SSH to specified IP.
# Adds the key to `/run/nixos-luks.key`.

set -euo pipefail

if [ "$#" -ne 2 ]; then
  echo "Usage: $0 <key.enc> <ip>" >&2
  exit 1
fi

key="$1"
ip="$2"

umask 077
socket_dir=$(mktemp -d)
socket="$socket_dir/ssh"
remote="root@$ip"

cleanup() {
  ssh -S "$socket" -O exit "$remote" >/dev/null 2>&1 || true
  rm -rf -- "$socket_dir"
}
trap cleanup EXIT

ssh -M -S "$socket" -o ControlPersist=yes -fnNT "$remote"

age --decrypt "$key" |
  ssh -S "$socket" -o BatchMode=yes -T "$remote" '
    set -eu
    umask 077

    key_file=$(mktemp /run/nixos-luks.key.XXXXXX)
    trap '\''rm -f "$key_file"'\'' EXIT

    cat > "$key_file"
    if [ "$(wc -c < "$key_file")" -ne 64 ]; then
      echo "Invalid key length" >&2
      exit 1
    fi

    mv -f "$key_file" /run/nixos-luks.key
  '
