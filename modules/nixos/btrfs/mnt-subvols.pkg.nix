# MOUNTS BTRFS DEFAULT SUBVOLS DEFINED IN LAYOUT + EMPTY SNAPSHOT FOR DARLING ERASURE
#
# This expects that the core subvolumes have already been
# created (in this collection done via systemd-repart).
#
#
# https://wiki.nixos.org/wiki/Btrfs
# https://mt-caret.github.io/blog/posts/2020-06-29-optin-state.html
{ pkgs }: pkgs.writeShellApplication {
  name = "mnt-subvols";

  runtimeInputs = with pkgs; [
    btrfs-progs
    coreutils
    util-linux
  ];

  text = ''
    DEVICE="''${1:?Provide BTRFS partition}"
    TARGET="/mnt"

    if mountpoint -q "$TARGET"; then
      echo "$TARGET is already mounted" >&2
      exit 1
    fi

    mount "$DEVICE" "$TARGET"

    btrfs subvolume snapshot -r \
      "$TARGET/root" "$TARGET/root-blank"

    umount "$TARGET"
  '';
}
