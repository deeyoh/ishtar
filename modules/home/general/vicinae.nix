{
  flake.modules.homeManager.vicinae = { lib, pkgs, ... }: {
    home.packages = lib.optionals pkgs.stdenv.hostPlatform.isLinux [
      pkgs.vicinae
    ];
  };

  flake.modules.darwin.vicinae = {
    homebrew = {
      enable = true;
      casks = [ "vicinae" ];
    };
  };
}
