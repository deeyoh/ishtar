{ inputs, ... }: {
  flake.modules.nixos.niri = { pkgs, ... }: {
    imports = [
      inputs.niri.nixosModules.niri
    ];

    xdg.portal = {
      enable = true;
      extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
      config.niri = {
        "org.freedesktop.impl.portal.FileChooser" = [ "gtk" ];
      };
    };

    programs.niri.enable = true;
    programs.uwsm = {
      enable = true;

      waylandCompositors.niri = {
        prettyName = "Niri";
        binPath = "/run/current-system/sw/bin/niri";
      };
    };
  };

  flake.modules.homeManager.niri-config = { config, lib, ... }: let
    mod = "Ctrl+Alt";
  in {
      options.ishtarUser.niri.defaultApps = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [];
        description = "Default programs to enable. Typically used for Niri initial setup";
      }; 
      config.programs = lib.mkMerge [
        {
          niri.settings = {
            input.keyboard = {
              xkb.layout = "us";
              numlock = true;
            };

             # STARTUP
            spawn-at-startup = [
              { argv = [ "uwsm" "finalize" ]; }
              { argv = [ "${config.home.homeDirectory}/.local/bin/start-awww" ]; }
            ];
            hotkey-overlay.skip-at-startup = false;

            # LAYOUT + RULES
            overview = {
              backdrop-color = "#050510cc";
              workspace-shadow.enable = false;
            };

            layout = {
              default-column-width = { proportion = 1. / 2.; };
              background-color = "transparent";
            };

            layer-rules = [
              {
                matches = [ { namespace = "^wallpaper$"; } ];
                place-within-backdrop = true;
              }
            ];

            window-rules = [
              {
                matches = [ { app-id = "com.deeyoh.machtoo"; } ];
                open-floating = true;
                focus-ring.enable = false;
              }
            ];

            # BINDS
            binds = {
              "${mod}+T".action.spawn = [ "ghostty" ];
              "${mod}+semicolon".action.spawn = [ "vicinae" "toggle" ];
              "${mod}+C".action.spawn = [ "machtoo" ];
              "${mod}+F".action.maximize-column = {};
              "${mod}+Shift+f".action.fullscreen-window = {};

              "${mod}+Q".action.close-window = {};
              "${mod}+O".action.toggle-overview = {};

              "${mod}+H".action.focus-column-left = {};
              "${mod}+L".action.focus-column-right = {};
              "${mod}+K".action.focus-window-up = {};
              "${mod}+J".action.focus-window-down = {};

              "${mod}+U".action.focus-workspace-down = {};
              "${mod}+I".action.focus-workspace-up = {};
              "${mod}+Shift+U".action.move-workspace-down = {};
              "${mod}+Shift+I".action.move-workspace-up = {};

              "${mod}+Shift+H".action.focus-monitor-left = {};
              "${mod}+Shift+L".action.focus-monitor-right = {};

              "${mod}+BracketLeft".action.consume-or-expel-window-left = {};
              "${mod}+BracketRight".action.consume-or-expel-window-right = {};
              "${mod}+Minus".action.set-column-width = "-10%";
              "${mod}+Equal".action.set-column-width = "+10%";
            };
          };
        }
        (lib.genAttrs config.ishtarUser.niri.defaultApps (_: { enable = true; }))
      ];
  };
}
