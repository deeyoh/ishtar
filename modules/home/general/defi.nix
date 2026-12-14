{ inputs, ... }: {
  flake.modules.darwin.defi = {
    nix-homebrew.taps."qeude/homebrew-tap" = inputs.qeude-tap;
    homebrew.casks = [ "qeude/tap/defi" ];
  };
}
