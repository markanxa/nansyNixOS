{ pkgs, config, pkgs2, spkgs, inputs, ... }:

let
  username = "nansy";
in {
  imports = [
    ./core/hardware-configuration.nix
    inputs.home-manager.nixosModules.default
    ./user/packages.nix
  ];

  services = {
    xserver.enable = true;
    displayManager.sddm.enable = true;
    desktopManager.plasma6.enable = true;
    v2raya.enable = true;

    # ДОБАВЛЕНО: Включаем PipeWire (обязательно для захвата экрана в Wayland)
    pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
    };
  };

  # Глобальные переменные системы
  environment.variables = {
    XKB_CONFIG_ROOT = "${pkgs.xkeyboard_config}/share/X11/xkb";
  };

  networking.networkmanager.enable = true;

  boot = {
    kernelPackages = pkgs.linuxPackages_latest;
    kernelParams = [ "snd_hda_intel.power_save=0" "snd_hda_intel.power_save_controller=N" ];

    loader = {
      grub = {
        enable = true;
        device = "nodev";
        efiSupport = true;
        useOSProber = true;
      };
      efi.canTouchEfiVariables = true;
    };
  };

  users = {
    defaultUserShell = pkgs.zsh;
    users.${username} = {
      isNormalUser = true;
      description = username;
      # ДОБАВЛЕНО: группа "render" (критично для OBS и аппаратного ускорения)
      extraGroups = [ "networkmanager" "wheel" "input" "libvirtd" "storage" "docker" "video" "render" ];
    };
  };

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "backup";
    extraSpecialArgs = { inherit spkgs; inherit pkgs2; inherit inputs; };
    users.${username} = import ./home.nix;
  };

  security.polkit.enable = true;

  programs.hyprland = {
    enable = true;
    xwayland.enable = true;
  };

  xdg.portal = {
    enable = true;
    # ИСПРАВЛЕНО: Добавлен xdg-desktop-portal-gtk. Без него OBS часто не видит источники.
    extraPortals = with pkgs; [
      xdg-desktop-portal-gtk
      xdg-desktop-portal-hyprland
      kdePackages.xdg-desktop-portal-kde
    ];
    # Настройка "по умолчанию" для всех порталов
    config.common.default = "*";
  };

  nix.settings = {
    experimental-features = ["nix-command" "flakes"];
    substituters = ["https://nix-gaming.cachix.org"];
    trusted-public-keys = ["nix-gaming.cachix.org-1:nbjlureqMbRAxR1gJ/f3hxemL9svXaZF/Ees8vCUUs4="];
  };

  programs.nix-ld.enable = true;
  programs.nix-ld.libraries = with pkgs; [
    kdePackages.wayland
    libxkbcommon
    libGL
    gtk3
    glib
    xkeyboard_config
    qt6.qtwayland
    qt5.qtwayland
    kdePackages.qtstyleplugin-kvantum
  ];

  system.stateVersion = "24.05";
}
