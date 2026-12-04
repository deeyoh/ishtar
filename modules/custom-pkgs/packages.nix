{ ... }: {
  perSystem = { pkgs, system, lib, ... }: {
    packages = lib.optionalAttrs (system == "x86_64-linux") {
      btrfs-repart =
        pkgs.callPackage ../nixos/btrfs/repart.pkg.nix {};
    };
  };
}
