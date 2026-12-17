{ config, lib, inputs, ... }: let
  system ="x86_64-linux";
  ishtarConfig = config;
  merleSettings = builtins.fromJSON (
    builtins.readFile ../../machines/merle/homeSettings.json
  );
in {
  flake.modules.nixos.merle = { config, pkgs, ... }: {
    imports =
    [
      inputs.sops-nix.nixosModules.sops
      ../../machines/merle/hardware-configuration.nix
      ishtarConfig.flake.modules.nixos.home-manager
      ishtarConfig.flake.modules.nixos.niri
      ishtarConfig.flake.modules.nixos.tailscale-non-headless
      ishtarConfig.flake.modules.nixos.xremap
      ishtarConfig.flake.modules.nixos.thunar
    ];

    environment.systemPackages = with pkgs; [
      git
      ghostty.terminfo
      vim
    ];

    security.rtkit.enable = true;
    services.pipewire = {
      enable = true;
      pulse.enable = true;
    };

    #@NOTE: `NetworkManager` + `machine-id` state is part of initial machine setup (nixpkgs, etc.). 
    # The expected sequence is to migrate this initial state after adding the darling erasure script
    # via migration script: `scripts/erasure/core-copy.sh`. Other files / directories other than these
    # two are not considered to be essential and can be added explicitly, such as it does here:
    #
    # REFER TO `systemd.tmpfiles.rules`.
    environment.etc = {
      "NetworkManager/system-connections".source = "/persist/etc/NetworkManager/system-connections";
      machine-id.source = "/persist/etc/machine-id";
    };

    systemd = {
      tmpfiles.rules = [
        "L /var/lib/NetworkManager/secret_key - - - - /persist/var/lib/NetworkManager/secret_key"
        "L /var/lib/NetworkManager/seen-bssids - - - - /persist/var/lib/NetworkManager/seen-bssids"
        "L /var/lib/NetworkManager/timestamps - - - - /persist/var/lib/NetworkManager/timestamps"

        "d /persist/var/lib/tailscale 0700 root root -"
        "L /var/lib/tailscale - - - - /persist/var/lib/tailscale"
      ];
      defaultUnit = "graphical.target";

      services.tailscaled.serviceConfig = {
        # prevents it from managing /var/lib/tailscale, which has been made into a symlink
        StateDirectory = lib.mkForce "";
        ReadWritePaths = [ "/persist/var/lib/tailscale" ];
      };
    };

    environment.loginShellInit = ''
      if [ "$USER" = "dio" ] && [ "$(tty)" = "/dev/tty1" ]; then
        mkdir -p "$HOME/.local/state"

        {
          printf '\nTTY1 login hook reached\n'
          printf 'TTY: %s\n' "$(tty)"
          command -v uwsm
          command -v niri

          if uwsm check may-start -v; then
            printf 'Startup check passed; launching Niri\n'
            exec uwsm start -F -- /run/current-system/sw/bin/niri
          else
            status=$?
            printf 'Startup check rejected launch: exit %s\n' "$status"
          fi
        } >> "$HOME/.local/state/uwsm-start.log" 2>&1
      fi
    '';

    security.sudo.extraConfig = ''
      Defaults lecture = never
    '';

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
      initrd.systemd = {
        enable = true;

        # Destructive: reset only @root, preserving its sibling subvolumes.
        services.root-rollback = {
          description = "Reset the Btrfs root subvolume (Darling erasure)";
          requiredBy = [ "sysroot.mount" ];
          before = [ "sysroot.mount" ];
          requires = [ "dev-mapper-enc.device" ];
          after = [ "dev-mapper-enc.device" ];
          unitConfig.DefaultDependencies = false;
          serviceConfig = {
            Type = "oneshot";
            # Keep the dependency satisfied after success: never rerun rollback
            # merely because another boot transaction requires sysroot.mount.
            RemainAfterExit = true;
          };

          path = with pkgs; [
            btrfs-progs
            coreutils
            gnugrep
            gnused
            util-linux
          ];

          script = ''
            set -euo pipefail

            # Refuse a destructive rerun against the root already used by boot.
            if mountpoint -q /sysroot; then
              echo "Refusing rollback: /sysroot is already mounted" >&2
              exit 1
            fi

            top=/run/root-rollback
            mkdir -p "$top"
            mount -o subvolid=5 /dev/mapper/enc "$top"
            trap 'umount "$top"' EXIT

            # Fail before deleting anything if the baseline is unavailable.
            btrfs subvolume show "$top/@root-blank" >/dev/null
            btrfs property get -ts "$top/@root-blank" ro |
              grep -qx 'ro=true'
            btrfs subvolume show "$top/@root" >/dev/null

            # Prepare a writable replacement before destroying the old root.
            # A leftover staging subvolume requires manual inspection/recovery.
            if [ -e "$top/@root-next" ]; then
              echo "Refusing rollback: @root-next already exists" >&2
              exit 1
            fi
            btrfs subvolume snapshot "$top/@root-blank" "$top/@root-next"

            # Delete nested subvolumes deepest first. Paths are relative to
            # the Btrfs top level; this assumes names without embedded newlines.
            btrfs subvolume list -o "$top/@root" |
              sed 's/^.* path //' |
              sort -r |
              while IFS= read -r subvolume; do
                case "$subvolume" in
                  @root/*)
                    btrfs subvolume delete "$top/$subvolume"
                    ;;
                  *)
                    echo "Unexpected subvolume path: $subvolume" >&2
                    exit 1
                    ;;
                esac
              done

            btrfs subvolume delete "$top/@root"
            mv "$top/@root-next" "$top/@root"
          '';
        };
      };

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
      shell = pkgs.zsh;

      hashedPasswordFile = config.sops.secrets.dio-password.path;
    };

    programs.zsh.enable = true;

    home-manager = {
      backupFileExtension = "hm-backup";
      useGlobalPkgs = true;
      users.dio = {
        home.stateVersion = "26.05";
        ishtarUser.niri.defaultApps = merleSettings.defaultNiriApps or [];
        ishtarUser.awww.wallpaper = merleSettings.wallpaper or "";
        imports = [
          ishtarConfig.flake.modules.homeManager.neovim
          ishtarConfig.flake.modules.homeManager.niri-config
          ishtarConfig.flake.modules.homeManager.bitwarden
          ishtarConfig.flake.modules.homeManager.bitwarden-ssh
          ishtarConfig.flake.modules.homeManager.chrome
          ishtarConfig.flake.modules.homeManager.ladybird
          ishtarConfig.flake.modules.homeManager.jujutsu
          ishtarConfig.flake.modules.homeManager.pi
          ishtarConfig.flake.modules.homeManager.direnv
          ishtarConfig.flake.modules.homeManager.tuxedo
          ishtarConfig.flake.modules.homeManager.awww
          ishtarConfig.flake.modules.homeManager.zsh
          ishtarConfig.flake.modules.homeManager.machtoo
          ishtarConfig.flake.modules.homeManager.ghostty
          ishtarConfig.flake.modules.homeManager.vicinae
          ishtarConfig.flake.modules.homeManager.obsidian
          ishtarConfig.flake.modules.homeManager.anki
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
