# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ config, lib, pkgs, inputs, mangowm, llm-agents, ... }:

{
  imports = [
    # Local machine hardware scan
    /etc/nixos/hardware-configuration.nix
    mangowm.nixosModules.mango
    inputs.luciole.nixosModules.default
  ];

  # File manager: Luciole + GVfs (for Trash & network folders)
  programs.luciole.enable = true;
  services.gvfs.enable = true;
  # Optional if using network folder discovery:
  # services.avahi.enable = true;

  # Bootloader
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Use latest kernel + early KMS for AMD Radeon RX 780M (RDNA 3)
  boot.kernelPackages = pkgs.linuxPackages_latest;
  boot.initrd.kernelModules = [ "amdgpu" ];

  boot.initrd.luks.devices."luks-57dfa703-85db-4261-b340-5fd8385791c9".device = "/dev/disk/by-uuid/57dfa703-85db-4261-b340-5fd8385791c9";
  networking.hostName = "nixos";

  # Enable networking & reliable DNS (bare-metal NetworkManager equivalent of your WSL 1.1.1.1 / 9.9.9.9 setup)
  networking.networkmanager.enable = true;
  networking.nameservers = [ "1.1.1.1" "9.9.9.9" ];
  networking.networkmanager.dns = "default";

  # Set your time zone
  time.timeZone = "Europe/Bucharest";

  # Select internationalisation properties
  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "ro_RO.UTF-8";
    LC_IDENTIFICATION = "ro_RO.UTF-8";
    LC_MEASUREMENT = "ro_RO.UTF-8";
    LC_MONETARY = "ro_RO.UTF-8";
    LC_NAME = "ro_RO.UTF-8";
    LC_NUMERIC = "ro_RO.UTF-8";
    LC_PAPER = "ro_RO.UTF-8";
    LC_TELEPHONE = "ro_RO.UTF-8";
    LC_TIME = "ro_RO.UTF-8";
  };

  # Enable the X11 windowing system & AMDGPU video driver
  services.xserver.enable = true;
  services.xserver.videoDrivers = [ "amdgpu" ];

  # Primary Compositor: Mango (MangoWC)
  programs.mango = {
    enable = true;
    addLoginEntry = true;
  };

  # Seat management so greetd/wlroots can acquire DRM master cleanly
  services.seatd.enable = true;

  # Login Manager: Noctalia Greeter (via greetd)
  # SDDM stays disabled so greetd owns the login screen.
  # Both "mango" and "plasma" sessions appear in Noctalia Greeter's session picker.
  # services.displayManager.sddm.enable = true;
  services.displayManager.noctalia-greeter = {
    enable = true;
    settings = {
      session.default = "mango";
      clock.enabled = true;
      keyboard.layout = "us";
    };
  };

  # Backup Desktop Environment: KDE Plasma 6
  services.desktopManager.plasma6.enable = true;

 # XDG Portals (Luciole file picker + wlr for Mango + kde/gtk fallbacks)
 xdg.portal = {
   enable = true;
   wlr.enable = true;
   extraPortals = [
     inputs.luciole.packages.${pkgs.stdenv.hostPlatform.system}.default
     pkgs.xdg-desktop-portal-gtk
     pkgs.kdePackages.xdg-desktop-portal-kde
   ];
   config = {
     common = {
       default = [ "kde" ];
       "org.freedesktop.impl.portal.FileChooser" = [ "luciole" "gtk" ];
     };
   };
 };

 
  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  # Enable CUPS to print documents
  services.printing.enable = true;

  # Enable sound with PipeWire
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  # Graphics & Hardware Acceleration
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  # Define a user account (with render and seat groups for /dev/dri access)
  users.users.d_d = {
    isNormalUser = true;
    description = "d_d";
    extraGroups = [ "networkmanager" "wheel" "video" "render" "seat" ];
    packages = with pkgs; [
      kdePackages.kate
    ];
  };

  # Bluetooth
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };
  services.blueman.enable = true;

  # Install Firefox
  programs.firefox.enable = true;

  # Enable Flakes, Binary Caches (Numtide + Noctalia) & allow unfree packages
  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    extra-substituters = [
      "https://cache.numtide.com"
      "https://noctalia.cachix.org"
    ];
    extra-trusted-public-keys = [
      "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
      "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
    ];
  };
  nixpkgs.config.allowUnfree = true;

  # Run unpatched dynamically linked binaries (from WSL config)
  programs.nix-ld.enable = true;

  # Flatpak Support (from WSL config)
  services.flatpak.enable = true;

  # System packages (Bare-metal desktop + all WSL CLI tools & Numtide coding agents)
  environment.systemPackages = with pkgs; [
    # Noctalia Shell & Mango Wayland utilities
    noctalia
    kitty
    wl-clipboard
    grim
    slurp
    vivaldi
    ghostty

    # CLI & Dev Tools (merged from WSL config + bare-metal config)
    neovim
    wget
    micro
    git
    tmux
    gh
    fastfetch
    cmatrix
    cbonsai
    vim
    btop

    # Coding agents from numtide/llm-agents.nix
    #llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.claude-code
    llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.opencode2
    #llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.codex
    llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.antigravity-cli
  ];

  system.stateVersion = "25.05";
}
