{ ... }: {
  perSystem = { pkgs, system, lib, ... }: {
    packages = lib.optionalAttrs (system == "x86_64-linux") {

      dualboot-btrfs-repart =
        pkgs.callPackage ./nixos/btrfs/dualboot-repart.pkg.nix {};

      mnt-btrfs-subvols =
        pkgs.callPackage ./nixos/btrfs/mnt-subvols.pkg.nix {};
    };
  };
}
