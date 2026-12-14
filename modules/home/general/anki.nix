{
  flake.modules.homeManager.anki = { lib, pkgs, ... }:
    let
      ankiConnect = pkgs.ankiAddons.anki-connect.withConfig {
        config = {
          apiKey = null;
          apiLogPath = null;
          webBindAddress = "127.0.0.1";
          webBindPort = 8765;
          webCorsOriginList = [
            "http://localhost"
            "app://obsidian.md"
          ];
        };
      };
    in {
      programs.anki = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
        enable = true;
        addons = [ ankiConnect ];
      };

      # Homebrew Anki doesn't use the nixpkgs addon wrapper. Install into
      # its standard addon directory, using AnkiConnect's AnkiWeb ID.
      home.file."Library/Application Support/Anki2/addons21/2055492159" =
        lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
          # Anki writes meta.json itself, so exclude it from the read-only links.
          source = pkgs.runCommand "anki-connect-code" {} ''
            mkdir -p "$out"
            cp -RL ${ankiConnect}/share/anki/addons/anki-connect/. "$out/"
            chmod -R u+w "$out"
            rm -f "$out/meta.json"
          '';
          recursive = true;
        };

      home.activation.ankiConnectMetadata =
        lib.mkIf pkgs.stdenv.hostPlatform.isDarwin (
          lib.hm.dag.entryAfter [ "linkGeneration" ] ''
            addonDir="$HOME/Library/Application Support/Anki2/addons21/2055492159"
            run mkdir -p "$addonDir"
            # Replace rather than follow any old store symlink. This file must
            # remain writable for Anki's addon settings and enabled state.
            run install -m 600 \
              ${ankiConnect}/share/anki/addons/anki-connect/meta.json \
              "$addonDir/meta.json.hm-new"
            run mv -f "$addonDir/meta.json.hm-new" "$addonDir/meta.json"
          ''
        );
    };

  flake.modules.darwin.anki = {
    homebrew = {
      enable = true;
      casks = [ "anki" ];
    };
  };
}
