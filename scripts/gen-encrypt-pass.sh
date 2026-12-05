#!/bin/bash

set -euo pipefail
set -o noclobber

hash=$(mkpasswd --method=yescrypt)

printf 'dio-password: "%s"\n' "$hash" |
  sops --encrypt \
    --filename-override secrets/merle.yaml \
    --input-type yaml \
    --output-type  yaml \
    /dev/stdin > secrets/merle.yaml
