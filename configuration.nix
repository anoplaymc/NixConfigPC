{ config, pkgs, inputs, ... }:

{
  imports = [
    ./hardware-configuration.nix
    inputs.noctalia.nixosModules.default
  ];

  boot.kernelPackages = inputs.nix-cachyos-kernel.legacyPackages.x86_64-linux.linuxPackages-cachyos-latest;

  nixpkgs.config.allowUnfree = true;

  # Nix-ld: compatibility with generic Linux binaries (ALVR)
  programs.nix-ld = {
    enable = true;

    libraries = with pkgs; [
      stdenv.cc.cc
      zlib
      glib
      openssl
      curl

      # GTK
      gtk3
      dbus
      fontconfig
      freetype

      # Graphics / OpenGL / Vulkan
      libGL
      libglvnd
      vulkan-loader
      libdrm
      libgbm

      # VA-API
      libva

      # Wayland
      wayland
      wayland.dev
      libxkbcommon

      # X11
      libx11
      libxext
      libxrender
      libxcb

      # Audio
      alsa-lib
      libpulseaudio

      # Device support
      libudev-zero
    ];
  };

  # Networking
  networking.hostName = "nixos";
  networking.networkmanager.enable = true;

  networking.firewall = {
    enable = true;
    allowedTCPPorts = [ 8000 11434 ];
    allowedUDPPorts = [ 27015 ];
  };

  # Zsh
  programs.zsh = {
    enable = true;
    syntaxHighlighting.enable = true;
    autosuggestions.enable = true;
  };

  # Time and locale
  time.timeZone = "Asia/Almaty";

  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "kk_KZ.UTF-8";
    LC_IDENTIFICATION = "kk_KZ.UTF-8";
    LC_MEASUREMENT = "kk_KZ.UTF-8";
    LC_MONETARY = "kk_KZ.UTF-8";
    LC_NAME = "kk_KZ.UTF-8";
    LC_NUMERIC = "kk_KZ.UTF-8";
    LC_PAPER = "kk_KZ.UTF-8";
    LC_TELEPHONE = "kk_KZ.UTF-8";
    LC_TIME = "kk_KZ.UTF-8";
  };

  # X11 compatibility and SDDM
  services.xserver.enable = true;
  services.displayManager.sddm.enable = true;
  services.desktopManager.plasma6.enable = true;

  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  # SSH
  services.openssh = {
    enable = true;
    settings = {
      PermitRootLogin = "no";
      PasswordAuthentication = true;
    };
  };

  # Tailscale
  services.tailscale.enable = true;

  # Sound
  services.printing.enable = true;
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  # User
  users.users."anoplay" = {
    isNormalUser = true;
    description = "anoplay";

    extraGroups = [
      "networkmanager"
      "wheel"
      "adbusers"
      "libvirtd"
      "video"
      "render"
      "vboxusers"
    ];

    packages = with pkgs; [
      kdePackages.kate
    ];
  };

  # Applications
  programs.firefox.enable = true;
  programs.noctalia.enable = true;

  # Wayland compositors
  programs.niri.enable = true;

  programs.hyprland = {
    enable = true;
    xwayland.enable = true;
  };

  programs.xwayland.enable = true;

  # Steam
  programs.steam = {
    enable = true;
    gamescopeSession.enable = true;
    remotePlay.openFirewall = true;
    dedicatedServer.openFirewall = true;
  };

  # Waydroid
  virtualisation.waydroid.enable = true;
  virtualisation.waydroid.package = pkgs.waydroid-nftables;

  # VirtualBox
  virtualisation.virtualbox.host = {
    enable = true;
  };

  # Graphics
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  # NVIDIA
  services.xserver.videoDrivers = [ "nvidia" ];

  hardware.nvidia = {
    modesetting.enable = true;
    open = false;
    nvidiaSettings = true;
    package = config.boot.kernelPackages.nvidiaPackages.production;
  };

  # Ollama - unstable + NVIDIA CUDA 
  services.ollama = {
    enable = true;

    package = (import inputs.nixpkgs-unstable {
      system = pkgs.stdenv.hostPlatform.system;
      config.allowUnfree = true;
    }).ollama-cuda;

    host = "0.0.0.0";
    port = 11434;
  };

  # Starship
  programs.starship = {
      enable = true;
      # Настройки внешнего вида (опционально, создаст ~/.config/starship.toml или заменит его)
      settings = {
        add_newline = false;
        # Можешь добавить любые другие параметры из документации Starship
      };
  };

  # Flatpak
  services.flatpak.enable = true;

  # System packages
  environment.systemPackages = with pkgs; [
    zsh
    qemu
    virt-manager
    OVMF
    gnumake
    gcc
    awww
    vim
    cairomm_1_16
    wget
    waybar
    steamcmd
    steam-run
    tmux
    flatpak
    xwayland-satellite
    wineWowPackages.stable
    winetricks
    wofi
    btop
    telegram-desktop
    discord
    hyprlock
    opencode
    rustdesk
    waydroid
    jdk25
    kitty
    fastfetch
    python3
    git
    android-tools

    # ALVR-related diagnostics
    vulkan-tools
    pciutils
    mesa-demos

    inputs.fetch.defaultPackage.${pkgs.system}
      or inputs.fetch.${pkgs.system}.default
      or inputs.fetch

    inputs.noctalia.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];

  # Portals
  xdg.portal = {
    enable = true;
    extraPortals = [
      pkgs.xdg-desktop-portal-gnome
    ];
  };

  # Fonts
  fonts = {
    fontconfig.enable = true;

    packages = with pkgs; [
      nerd-fonts.jetbrains-mono
    ];
  };

  # Virtualisation (KVM / QEMU)
  virtualisation.libvirtd.enable = true;
  programs.virt-manager.enable = true;

  # Bootloader
  boot.loader = {
    efi = {
      canTouchEfiVariables = true;
      efiSysMountPoint = "/boot";
    };

    grub = {
      enable = true;
      efiSupport = true;
      device = "nodev";
      useOSProber = true;
    };
  };

  services.displayManager.defaultSession = "niri";

  system.stateVersion = "26.05";
}
