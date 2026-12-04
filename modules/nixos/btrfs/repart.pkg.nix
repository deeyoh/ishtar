# PARTITION PROVISIONING VIA SYSTEMD-REPART
#
# systemd-repart allows for creating subvolumes
# for btrfs. This partioning schema takes up rest
# of available disk space by default.
{ pkgs, lib }: let
  layout = import ./layout.pkg.nix;

  subvols = lib.concatStringsSep " " (
    map (name: "/${name}") (builtins.attrNames layout)
  );

  definition = ( pkgs.formats.ini {} ).generate "10.nixos.conf" {
    Partition = {
      Type = "root";
      Label = "nixos";
      Format = "btrfs";

      # omit `SizeMaxBytes` to allow the partition to occupy the remaining
      # unalloacted disk space in dual boot environment. `Weight` is also 
      # absent since it is redundant since this assumes 1 partition.
      SizeMinBytes = "64G";

      MakeDirectories = subvols;
      Subvolumes = subvols;
    };
  };
in
pkgs.runCommand "nixos-repart-definitions" {} ''
  mkdir -p $out
  cp ${definition} $out/10-nixos.conf
''
