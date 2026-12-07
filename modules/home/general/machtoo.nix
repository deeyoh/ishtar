{ inputs, ... }: {
  flake.modules.homeManager.machtoo = {
    imports = [
      inputs.machtoo.homeManagerModules.default
    ];

    programs.machtoo.enable = true;
  };
}
