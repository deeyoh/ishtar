{ pkgs }: {
  fast-note-sync = pkgs.stdenv.mkDerivation {
    pname = "fast-note-sync";
    version = "2.4.0";

    dontUnpack = true;

    manifest = pkgs.fetchurl {
      url = "https://github.com/haierkeys/obsidian-fast-note-sync/releases/download/2.4.0/manifest.json";
      hash = "sha256:ae291d946cf147ed23a9336c998e597077e2a1de0200a762f353c1f2f3defe81";
    };
    main = pkgs.fetchurl {
      url = "https://github.com/haierkeys/obsidian-fast-note-sync/releases/download/2.4.0/main.js";
      hash = "sha256:24fdef9efb9da7efcc0b2e1df09308e48a53522d768da4705e9bc35422b7bc4f";
    };
    styles = pkgs.fetchurl {
      url = "https://github.com/haierkeys/obsidian-fast-note-sync/releases/download/2.4.0/styles.css";
      hash = "sha256:bce9ead5a96daea52ab573eff9e7f3a4824828835bd778ddd4424803f2655cb9";
    };

    installPhase = ''
      mkdir -p $out
      cp $manifest $out/manifest.json
      cp $main $out/main.js
      cp $styles $out/styles.css
    '';
  };

  # omnisearch = pkgs.stdenv.mkDerivation {
  #   pname = "omnisearch";
  #   version = "1.32.0";
  #
  #   dontUnpack = true;
  # };

  obsidian-to-anki = pkgs.stdenv.mkDerivation {
    pname = "obsidian-to-anki";
    version = "3.6.0";

    dontUnpack = true;

    manifest = pkgs.fetchurl {
      url = "https://github.com/ObsidianToAnki/Obsidian_to_Anki/releases/download/3.6.0/manifest.json";
      hash = "sha256-SzzKQjJmqKyIKTVAXvCDRS/tVJmzOBGohke1NkWX+z4=";
    };
    main = pkgs.fetchurl {
      url = "https://github.com/ObsidianToAnki/Obsidian_to_Anki/releases/download/3.6.0/main.js";
      hash = "sha256-3MpVnIABoEH/EaXe9Mb5CWlpUUJJ0ZONt47Gp+5Vv+8=";
    };
    styles = pkgs.fetchurl {
      url = "https://github.com/ObsidianToAnki/Obsidian_to_Anki/releases/download/3.6.0/styles.css";
      hash = "sha256-iv3uGArAQeYdLA0FPhyVOqR22VxjKiu+Yz6lfD7/LBM=";
    };

    installPhase = ''
      mkdir -p $out
      cp $manifest $out/manifest.json
      cp $main $out/main.js
      cp $styles $out/styles.css
    '';
  };
}
