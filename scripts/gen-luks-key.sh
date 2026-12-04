#!/bin/bash

set -o pipefail

printf "Enter ENC key filename: "
read -r filename

head -c 64 /dev/urandom |
  age --passphrase --output "secrets/${filename}"
