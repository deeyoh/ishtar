{ inputs, ... }: {
  flake.modules.nixos.niri = {
    imports = [
      inputs.niri.nixosModules.niri
    ];

    programs.niri.enable = true;
    programs.uwsm = {
      enable = true;

      waylandCompositors.niri = {
        prettyName = "Niri";
        binPath = "/run/current-system/sw/bin/niri";
      };
    };
  };

  flake.modules.homeManager.niri-config = { config, lib, ... }: {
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
              "Mod+T".action.spawn = [ "ghostty" ];
              "Mod+D".action.spawn = [ "fuzzel" ];
              "Mod+C".action.spawn = [ "machtoo" ];
              "Mod+F".action.maximize-column = {};
              "Mod+Shift+f".action.fullscreen-window = {};

              "Mod+Q".action.close-window = {};
              "Mod+O".action.toggle-overview = {};

              "Mod+H".action.focus-column-left = {};
              "Mod+L".action.focus-column-right = {};
              "Mod+K".action.focus-window-up = {};
              "Mod+J".action.focus-window-down = {};

              "Mod+U".action.focus-workspace-down = {};
              "Mod+I".action.focus-workspace-up = {};
              "Mod+Shift+U".action.move-workspace-down = {};
              "Mod+Shift+I".action.move-workspace-up = {};

              "Mod+Shift+H".action.focus-monitor-left = {};
              "Mod+Shift+L".action.focus-monitor-right = {};

              "Mod+BracketLeft".action.consume-or-expel-window-left = {};
              "Mod+BracketRight".action.consume-or-expel-window-right = {};
              "Mod+Minus".action.set-column-width = "-10%";
              "Mod+Equal".action.set-column-width = "+10%";
            };
          };
        }
        (lib.genAttrs config.ishtarUser.niri.defaultApps (_: { enable = true; }))
      ];
  };
}
