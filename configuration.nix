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
    # Include the results of the hardware scan.
    ./hardware-configuration.nix
#   ./disk.nix
  ];

  # Use latest kernel.
  boot.kernelPackages = pkgs.linuxPackages_7_2;

  networking.hostName = "nixos"; # Define your hostname.

  # Enable networking
  networking.networkmanager.enable = true;

  # Разрешить доступ к NEXUS из локальной сети
  networking.firewall = {
    enable = true;
    allowedTCPPorts = [ 8000 ];
  };

  # Set your time zone.
  time.timeZone = "Asia/Almaty";

  # Select internationalisation properties.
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

  # Enable the X11 windowing system.
  services.xserver.enable = true;

  # Enable the KDE Plasma Desktop Environment.
  services.displayManager.sddm.enable = true;
  services.displayManager.sessionPackages = [ anowmSession ];
  services.desktopManager.plasma6.enable = true;

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  # Enable CUPS to print documents.
  services.printing.enable = true;

  # Enable sound with pipewire.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  # Define a user account.
  users.users."anoplay" = {
    isNormalUser = true;
    description = "anoplay";
    extraGroups = [ "networkmanager" "wheel" "adbusers" ];
    packages = with pkgs; [
      kdePackages.kate
    ];
  };

  # Install firefox.
  programs.firefox.enable = true;

  # Enable Niri Wayland Compositor
  programs.niri = {
    enable = true;
    # Package defaults to pkgs.niri
  };

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # List packages installed in system profile.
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
    wofi
    btop
    telegram-desktop
    discord
    hyprlock
    jdk25
    kitty
    fastfetch
    steam-run
    python3
    git
    android-tools # <--- Added ADB/fastboot commands here
    # Переписано под использование inputs через флейк
    inputs.fetch.defaultPackage.${pkgs.system} or inputs.fetch.${pkgs.system}.default or inputs.fetch
  ];

  system.stateVersion = "26.05";

  # Включаем Hyprland и XWayland
  programs.hyprland = {
    enable = true;
    xwayland.enable = true;
  };

  # Поддержка порталов для нормальной работы окон и скриншотов
  xdg.portal = {
    enable = true;
    extraPortals = [
      pkgs.xdg-desktop-portal-gnome # Recommended portal backend for Niri
    ];
  };

  # Enable OpenGL / graphics
  hardware.graphics.enable = true;

  # Load nvidia driver for Xorg and Wayland
  services.xserver.videoDrivers = [ "nvidia" ];

  hardware.nvidia = {
    modesetting.enable = true;
    open = false;
    nvidiaSettings = true;
    package = config.boot.kernelPackages.nvidiaPackages.production;
  };

  fonts = {
    fontconfig.enable = true;
    packages = with pkgs; [
      nerd-fonts.jetbrains-mono
    ];
  };

  virtualisation.libvirtd.enable = true;
  programs.virt-manager.enable = true;

# virtualisation.virtualbox.host.enable = true;
# users.extraGroups.vboxusers.members = [ "anoplay" ];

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
}
