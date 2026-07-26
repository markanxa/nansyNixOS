{ config, pkgs, inputs, lib, ... }: {

  programs.home-manager.enable = true;

  imports = [
    inputs.stylix.homeModules.stylix
    ./user/home-manager/bundle.nix
    ./user/hyprland.nix
  ];

  # ВСТАВЬТЕ БЛОК XDG СЮДА (на уровень home или рядом с ним)
  xdg.configFile."mimeapps.list" = {
    source = "/etc/nixos/assets/configs/shit/mimeapps.list"; #
    force = true;
  };

  home = {
    username = "nansy";
    homeDirectory = "/home/nansy";

    # Здесь только простые пакеты без настроек
    packages = with pkgs; [
      vscode
    ];

    sessionVariables = {
      EDITOR = "nvim";
      BROWSER = "librewolf";
      TERMINAL = "alacritty";
      TERM = "alacritty";

      # Объединяем оба пути в одну переменную
      PATH = "$HOME/.grok/bin:${config.home.homeDirectory}/go/bin:$PATH";

      # Переменная для плагина захвата игр (vkcapture)
      OBS_VKCAPTURE_QUIET = "1";
    };

    stateVersion = "24.05";
  };

  # МОДУЛЬ OBS (должен быть ВНЕ блока home)
  programs.obs-studio = {
    enable = true;
    plugins = with pkgs.obs-studio-plugins; [
      wlrobs
      obs-vkcapture
      obs-pipewire-audio-capture
    ];
  };

  gtk = lib.mkIf (pkgs.stdenv.hostPlatform.isLinux) {
    iconTheme = {
      name = "Papirus-Dark";
    };
  };

  stylix = {
    enable = true;
    polarity = "dark";
    base16Scheme = "${pkgs.base16-schemes}/share/themes/gruvbox-dark-medium.yaml";
    image = ./user/home-manager/nix-glow-gruvbox.jpg;

    targets.mpv.enable = false;
    targets.qt.enable = false;
    targets.kde.enable = false;

    cursor = {
      package = pkgs.bibata-cursors;
      name = "Bibata-Modern-Ice";
      size = 24;
    };

    fonts = {
      monospace = {
        package = pkgs.nerd-fonts.jetbrains-mono;
        name = "JetBrainsMonoNL Nerd Font Mono";
      };
      emoji = {
        package = pkgs.noto-fonts-color-emoji;
        name = "Noto Color Emoji";
      };
      sansSerif = {
        package = pkgs.nerd-fonts.noto;
        name = "NotoSans Nerd Font";
      };
      serif = {
        package = pkgs.dejavu_fonts;
        name = "DejaVu Serif";
      };
    };
  };

  qt = {
    enable = true;
    style.name = lib.mkForce "kvantum";
    platformTheme.name = lib.mkForce "kde";
  };
}
