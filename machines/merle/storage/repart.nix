# @NOTE: This file, as of right now, is unique to this machine,
# which is why it is defined here. However, in order to be
# exposed as a package for execution, it is exposed in
# `modules/packages.nix` since using flake-parts.
#
# If this systemd-repart definition becomes needed elsewhere,
# should be moved into a module.
{ pkgs, lib }: let
  subvolumes = lib.concatStringsSep " " [
    "/@root"
    "/@nix"
    "/@home"
    "/@persist"
    "/@log"
    "/@snapshots"
  ];

  definition = ( pkgs.formats.ini {} ).generate "10.nixos.conf" {
    Partition = {
      Type = "root";
      Label = "nixos";
      Format = "btrfs";

      # omit `SizeMaxBytes` to allow the partition to occupy the remaining
      # unalloacted disk space in dual boot environment
      SizeMinBytes = "64G";
      Weight = 100;

      MakeDirectories = subvolumes;
      Subvolumes = subvolumes;
    };
  };
in
pkgs.runCommand "nixos-repart-definitions" {} ''
  mkdir -p $out
  cp ${definition} $out/10-nixos.conf
''
