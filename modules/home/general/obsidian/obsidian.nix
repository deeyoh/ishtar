{
  flake.modules.homeManager.obsidian = { lib, pkgs, ...}: let
    vault = "ishtar-vault";
    plugins = import ./plugins.pkg.nix { inherit pkgs; };
  in {
    home.file."${vault}/Housekeeping/Templates" = {
      source = ./templates;
      recursive = true;
    };

    home.activation.obsidianDirectories =
      lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        run mkdir -p \
          "$HOME/${vault}/Raw" \
          "$HOME/${vault}/2026" \
          "$HOME/${vault}/2027" \
          "$HOME/${vault}/Housekeeping/Attachments"
      '';

    programs.obsidian = {
      enable = true;

      package =
        if pkgs.stdenv.hostPlatform.isDarwin
        then null
        else pkgs.obsidian;

      vaults.ishtar-vault = {
        target = vault;
      };

      defaultSettings = {
        corePlugins = [
          "file-explorer"
          "global-search"
          "switcher"
          "graph"
          "backlink"
          "outgoing-link"
          "tag-pane"
          "properties"
          "page-preview"
          "daily-notes"
          "note-composer"
          "command-palette"
          "editor-status"
          "bookmarks"
          "outline"
          "word-count"
          {
            name = "templates";
            settings = {
              folder = "Housekeeping/Templates";
            };
          }
        ];

        communityPlugins = [
          plugins.fast-note-sync
          plugins.obsidian-to-anki
        ];

        app = {
          vimMode = true;
          newFileLocation = "folder";
          newFileFolderPath = "Raw";
          attachmentFolderPath = "Housekeeping/Attachments";
          showUnsupportedFiles = true;
          alwaysUpdateLinks = true;
        };
      };
    };
  };

  flake.modules.darwin.obsidian = {
    homebrew = {
      enable = true;
      casks = [ "obsidian" ];
    };
  };
}
