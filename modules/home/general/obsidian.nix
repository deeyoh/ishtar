{
  flake.modules.homeManager.obsidian = { lib, pkgs, ... }: {
    home.packages = lib.optionals pkgs.stdenv.hostPlatform.isLinux [
      pkgs.obsidian
    ];
  };

  flake.modules.darwin.obsidian = {
    homebrew = {
      enable = true;
      casks = [ "obsidian" ];
    };
  };
}
