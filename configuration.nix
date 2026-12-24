{ config, pkgs, lib, ... }:
let
  homeManager = builtins.fetchTarball {
    url = "https://github.com/nix-community/home-manager/archive/release-26.11.tar.gz";
  };
  impermanence = builtins.fetchTarball
    "https://github.com/nix-community/impermanence/archive/master.tar.gz";
  rpi = import ./vendor/nixos-raspberrypi;
in
{
  _module = {
    args = {
      nixos-raspberrypi = rpi;
    };
  };
  boot = {
    binfmt = {
      emulatedSystems = [
      ];
      preferStaticEmulators = true;
    };
    consoleLogLevel = 4;
    initrd = {
      availableKernelModules = [
        "dwc3"
        "uas"
        "usb_storage"
        "xhci_pci"
        "xhci_plat_hcd"
      ];
      secrets = {
      };
      supportedFilesystems = [
        "btrfs"
      ];
    };
    kernel = {
      sysctl = {
        "vm.mmap_rnd_bits" = 30;
      };
    };
    kernelPackages = pkgs.linuxPackages_rpi5;
    kernelModules = [
    ];
    kernelPatches = lib.optional
      (pkgs.kernelPatches ? tools_128bit_types)
      pkgs.kernelPatches.tools_128bit_types;
    kernelParams = [
    ];
    loader = {
      raspberry-pi = {
        enable = true;
        bootloader = "kernel";
        firmwarePath = "/boot/firmware";
        configurationLimit = 8;
      };
      systemd-boot = {
        enable = false;
      };
      efi = {
      };
    };
    supportedFilesystems = [
      "btrfs"
    ];
    zfs = {
      extraPools = [ ];
      forceImportRoot = false;
    };
  };
  console = {
    enable = true;
    keyMap = "us";
  };
  environment = {
    persistence."/persist" = {
      users.xychelsea = {
        directories = [
          ".config"
          ".local"
          ".ssh"
          "Documents"
          "Downloads"
        ];
        files = [
        ];
      };
      directories = [
        "/etc/NetworkManager/system-connections"
        "/etc/nixos"
        "/etc/ssh"
        "/projects"
        "/var/lib/bluetooth"
        "/var/lib/docker"
        "/var/lib/nixos"
        "/var/lib/systemd/coredump"
      ];
      files = [
        "/etc/machine-id"
        "/root/.nix-channels"
      ];
    };
    sessionVariables = {
      NIXOS_OZONE_WL = "1";
      WLR_NO_HARDWARE_CURSORS = "1";
    };
    systemPackages = with pkgs; [
      curl
      clang
      docker
      docker-compose
      eza
      filmcraft
      gcc
      git
      glab
      glib
      home-manager
      jq
      kitty.terminfo
      libsecret
      llvm
      neovim
      python3
      rustup
      screen
      wget
    ];
  };

  fileSystems = {
    "/" = {
      device = "none";
      fsType = "tmpfs";
      neededForBoot = true;
      options = [ "defaults" ];
    };
    "/boot/firmware" = {
      device = "/dev/disk/by-label/FIRMWARE";
      fsType = "vfat";
      neededForBoot = true;
      options = [
        "fmask=0022"
        "dmask=0022"
      ];
    };
    "/home" = {
      device = "none";
      fsType = "tmpfs";
      neededForBoot = true;
      options = [ "defaults" ];
    };
    "/nix" = {
      device = "/dev/disk/by-label/nixos";
      fsType = "btrfs";
      neededForBoot = true;
      options = [
        "subvol=@nix"
        "compress=zstd"
        "noatime"
        "discard=async"
      ];
    };
    "/persist" = {
      device = "/dev/disk/by-label/nixos";
      fsType = "btrfs";
      neededForBoot = true;
      options = [
        "subvol=@persist"
        "compress=zstd"
        "noatime"
        "discard=async"
      ];
    };
  };
  fonts = {
  };
  hardware = {
    cpu = {
      amd = {
        updateMicrocode = lib.mkForce false;
      };
      intel = {
        updateMicrocode = lib.mkForce false;
      };
    };
  };
  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    users = {
      xychelsea = import ./home-manager/home.nix;
    };
  };
  i18n = {
    defaultLocale = "en_US.UTF-8";
    extraLocaleSettings = {
      LC_ADDRESS = "en_US.UTF-8";
      LC_IDENTIFICATION = "en_US.UTF-8";
      LC_MEASUREMENT = "en_US.UTF-8";
      LC_MONETARY = "en_US.UTF-8";
      LC_NAME = "en_US.UTF-8";
      LC_NUMERIC = "en_US.UTF-8";
      LC_PAPER = "en_US.UTF-8";
      LC_TELEPHONE = "en_US.UTF-8";
      LC_TIME = "en_US.UTF-8";
    };
  };
  imports = [
    ./hardware-configuration.nix
    (import "${homeManager}/nixos")
    (import "${impermanence}/nixos.nix")

    rpi.lib.inject-overlays
    rpi.nixosModules.nixpkgs-rpi
    rpi.nixosModules.trusted-nix-caches
    rpi.nixosModules."raspberry-pi-5".base
    rpi.nixosModules."raspberry-pi-5"."page-size-16k"
  ];
  networking = {
    firewall = {
      allowedTCPPorts = [ 36122 ];
    };
    hostName = "pibox";
    hostId = "1a2b3c4d";
    interfaces = {
      end0 = {
        useDHCP = true;
      };
    };
    networkmanager = {
      enable = true;
    };
    useDHCP = false;
  };
  nix = {
    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 14d";
    };
    settings = {
      auto-optimise-store = true;
      experimental-features = [ "nix-command" "flakes" ];
      max-jobs = 1;
      cores = 2;
    };
  };
  nixpkgs = {
    config = {
      allowUnfree = true;
    };
    hostPlatform = lib.mkDefault "aarch64-linux";
    overlays = [
      (import "${homeManager}/overlay.nix")
    ];
  };
  programs = {
  };
  security = {
    rtkit = {
      enable = true;
    };
    sudo = {
      enable = true;
      wheelNeedsPassword = false;
    };
  };
  services = {
    btrfs = {
      autoScrub = {
        enable = true;
        fileSystems = [ "/persist" ];
      };
    };
    fstrim = {
      enable = true;
    };
    openssh = {
      enable = true;
      ports = [ 36122 ];
      settings = {
        PasswordAuthentication = false;
        PermitRootLogin = "no";
      };
    };
  };
  system = {
    stateVersion = "26.11";
  };
  systemd = {
    tmpfiles = {
      rules = [
        "z / 0755 root root - -"
      ];
    };
  };
  time = {
    timeZone = "America/New_York";
  };
  users.users = {
    xychelsea = {
      description = "Chelsea E. Manning";
      extraGroups = [
        "docker"
        "networkmanager"
        "wheel"
      ];
      group = "users";
      hashedPasswordFile = "/persist/secrets/xychelsea.passwd";
      isNormalUser = true;
      packages = with pkgs; [
      ];
      shell = pkgs.bashInteractive;
      uid = 1000;
    };
  };
  virtualisation.docker = {
    daemon.settings = {
      "data-root" = "/persist/var/lib/docker";
      default-address-pools = [
        {
          base = "10.82.0.0/16";
          size = 24;
        }
      ];
    };
    enable = true;
    rootless = {
      enable = true;
    };
  };
}

