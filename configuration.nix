{ config, pkgs, inputs, ... }:

let
  anowmSession =
    (pkgs.runCommand "anowm-session" {} ''
      mkdir -p $out/bin $out/share/wayland-sessions

      cat > $out/bin/anowm-session <<'EOF'
#!/bin/sh
mkdir -p "$HOME/.local/state"
exec ${inputs.anowm.packages.${pkgs.system}.default}/bin/anowm --backend udev >>"$HOME/.local/state/anowm-native.log" 2>&1
EOF
      chmod +x $out/bin/anowm-session

      cat > $out/share/wayland-sessions/anowm.desktop <<EOF
[Desktop Entry]
Name=AnoWM
Comment=Minimal tiling Wayland compositor
Type=Application
DesktopNames=AnoWM
Exec=$out/bin/anowm-session
EOF
    '') // {
      providedSessions = [ "anowm" ];
    };
in
{
  imports = [
    ./hardware-configuration.nix
    inputs.noctalia.nixosModules.default
  ];

  boot.kernelPackages = pkgs.linuxPackages;

  nixpkgs.config.allowUnfree = true;
 
  networking.hostName = "nixos";
  networking.networkmanager.enable = true;

  networking.firewall = {
    enable = true;
    allowedTCPPorts = [ 8000 ];
  };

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
  services.displayManager.sessionPackages = [ anowmSession ];
  services.desktopManager.plasma6.enable = true;

  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  services.openssh = {
    enable = true;
    settings = {
      PermitRootLogin = "no";
      PasswordAuthentication = true;
    };
  };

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
    ];

    packages = with pkgs; [
      kdePackages.kate
    ];
  };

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
    host = "127.0.0.1";
    port = 11434;
  };

  # System packages
  environment.systemPackages = with pkgs; [
    zsh
    qemu
    virt-manager
    OVMF
    awww
    vim
    cairomm_1_16
    wget
    waybar
    flatpak
    xwayland-satellite
    wofi
    btop
    telegram-desktop
    discord
    hyprlock
    jdk25
    kitty
    fastfetch
    python3
    git
    android-tools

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

  fonts = {
    fontconfig.enable = true;
    packages = with pkgs; [
      nerd-fonts.jetbrains-mono
    ];
  };

  # Virtualisation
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
