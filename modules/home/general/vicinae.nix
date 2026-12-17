{
  flake.modules.homeManager.vicinae = { lib, pkgs, ... }:
    let
      settings = {
        "$schema" = "https://vicinae.com/schemas/config.json";
        global_shortcuts.toggle = "control+;";
        theme.dark.name = "vicinae-dark";
      };
    in {
      programs.vicinae = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
        enable = true;
        package = pkgs.vicinae;
        systemd.enable = true;
        inherit settings;
      };

      # The Home Manager program module currently only supports Linux.
      xdg.configFile."vicinae/settings.json" =
        lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
          text = builtins.toJSON settings;
        };
    };

  flake.modules.darwin.vicinae = {
    homebrew = {
      enable = true;
      casks = [ "vicinae" ];
    };
  };
}
