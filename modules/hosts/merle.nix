{ config, lib, inputs, ... }: let
  system ="x86_64-linux";
  ishtarConfig = config;
in {
  flake.modules.nixos.merle = { config, pkgs, ... }: {
    imports =
    [
      inputs.sops-nix.nixosModules.sops
      ../../machines/merle/hardware-configuration.nix
      ishtarConfig.flake.modules.nixos.home-manager
    ];

    environment.systemPackages = with pkgs; [
      git
      ghostty.terminfo
      vim
    ];

    nix = {
      gc = {
        automatic = true;
        dates = "weekly";
        options = "--delete-older-than 7d";
      };
      settings = {
        experimental-features = "nix-command flakes";
        auto-optimise-store = true;
      };
    };
    nixpkgs.hostPlatform = system;
    nixpkgs.config.allowUnfree = true;

    boot = {
      supportedFilesystems = {
        btrfs = true;
        zfs = pkgs.lib.mkForce false;
      };
      loader = {
        efi = {
          canTouchEfiVariables = true;
          efiSysMountPoint = "/boot";
        };
        
        limine = {
          enable = true;
efiSupport = true;
          biosSupport = false;
          maxGenerations = 5;
          enableEditor = false;

          extraEntries = ''
            /Windows 11
              protocol: efi
              path: guid(b46b5952-5969-43de-a587-6766734b99e9):/EFI/Microsoft/Boot/bootmgfw.efi
          '';
        };
      };
    };

    sops = {
      defaultSopsFile = ../../secrets/merle.yaml;
      age = {
        keyFile = "/persist/var/lib/sops-nix/key.txt";
        sshKeyPaths = [];
        generateKey = false;
      };

      secrets.dio-password= {
        neededForUsers = true;
      };
    };

    networking.hostName = "merle";
    networking.networkmanager.enable = true;

    time.timeZone = "America/New_York";

    users.mutableUsers = false;
    users.users.dio = {
      isNormalUser = true;
      extraGroups = [ "wheel" "networkmanager" ];

      hashedPasswordFile = config.sops.secrets.dio-password.path;
    };

    home-manager = {
      backupFileExtension = "hm-backup";
      useGlobalPkgs = true;
      users.dio = {
        home.stateVersion = "26.05";
        imports = [
          ishtarConfig.flake.modules.homeManager.neovim
        ];
      };
    };

    system.stateVersion = "26.05";
  };

  flake.nixosConfigurations.merle = inputs.nixpkgs.lib.nixosSystem {
    modules = [
      config.flake.modules.nixos.merle
    ];
  };
}
