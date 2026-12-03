{ ... }: {
  perSystem = { pkgs, system, lib, ... }: {
    packages = lib.optionalAttrs (system == "x86_64-linux") {
      dualboot-repart =
        pkgs.callPackage  ../../machines/merle/storage/repart.nix {};
    };
  };
}
