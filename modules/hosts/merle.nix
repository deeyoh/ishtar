{ config, lib, inputs, ... }:
{
  flake.modules.nixos.merle = { config, pkgs, ... }: {
    imports =
    [
      inputs.sops-nix.nixosModules.sops
      ../../machines/merle/hardware-configuration.nix
    ];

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
      defaultSopsFile = ../../secrets/ishtar-secrets.yaml;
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

    system.stateVersion = "26.11";
  };

  flake.nixosConfigurations.merle = inputs.nixpkgs.lib.nixosSystem {
    modules = [
      config.flake.modules.nixos.merle
    ];
  };
}
