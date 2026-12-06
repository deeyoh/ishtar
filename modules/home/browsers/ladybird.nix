{ moduleWithSystem, ... }: {
  flake.modules.homeManager.ladybird = moduleWithSystem (
    perSystem@{ inputs', ... }: let
      ladybird = inputs'.nixpkgs-unstable.legacyPackages.ladybird.overrideAttrs (old: {
        cmakeFlags = (old.cmakeFlags or []) ++ [
          "-DLADYBIRD_BASELINE_CPU_TARGET=ON"
        ];
      });
    in {
      home.packages = [
        ladybird
      ];
    }
  );
}
