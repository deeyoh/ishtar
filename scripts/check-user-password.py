#!/usr/bin/env python3
"""Read-only password check from a live ISO; requires Python 3.12 and sops."""

import argparse
import crypt
import getpass
import hmac
import os
from pathlib import Path
import subprocess
import sys


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", type=Path, default=Path("/mnt"))
    parser.add_argument("--user", default="dio")
    parser.add_argument(
        "--secret-file", type=Path,
        default=Path(__file__).resolve().parent.parent / "secrets/merle.yaml",
    )
    parser.add_argument("--secret-key", default="dio-password")
    args = parser.parse_args()

    # Force this check to use the installed machine's identity, not the
    # administrator's default SOPS identity.
    env = os.environ.copy()
    env.pop("SOPS_AGE_KEY", None)
    env.pop("SOPS_AGE_KEY_CMD", None)
    env["SOPS_AGE_KEY_FILE"] = str(
        args.root / "persist/var/lib/sops-nix/key.txt"
    )

    # JSON quoting produces a valid SOPS extraction path for the key.
    import json
    secret = subprocess.check_output(
        ["sops", "--decrypt", "--extract", f"[{json.dumps(args.secret_key)}]",
         str(args.secret_file)],
        env=env, text=True,
    ).strip()

    with (args.root / "etc/shadow").open() as shadow:
        installed = next(
            (line.rstrip("\n").split(":")[1]
             for line in shadow if line.startswith(args.user + ":")),
            None,
        )
    if installed is None:
        raise ValueError(f"User {args.user!r} not found in target /etc/shadow")

    password = getpass.getpass(f"Enter the intended {args.user} password: ")

    def matches(stored):
        if not stored or stored.startswith(("!", "*")):
            return False
        calculated = crypt.crypt(password, stored)
        return bool(calculated) and hmac.compare_digest(calculated, stored)

    print("Secret is a yescrypt hash:", secret.startswith("$y$"))
    print("Password matches SOPS hash:", matches(secret))
    print("Installed hash matches SOPS hash:",
          hmac.compare_digest(installed, secret))
    print("Password matches installed hash:", matches(installed))
    print("Installed password is locked:", installed.startswith(("!", "*")))
    print("Installed password is empty:", not installed)


if __name__ == "__main__":
    try:
        main()
    except (OSError, ValueError, subprocess.CalledProcessError) as error:
        print(f"Check failed: {error}", file=sys.stderr)
        sys.exit(1)
