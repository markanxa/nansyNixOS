{ pkgs, config, lib, ... }:

let
  # Твоя любимая клавиша Win (Mod4)
  mainMod = "Mod4";
in {
  # 1. Список программ, которые нужны для работы Hyprland
  home.packages = with pkgs; [
    waybar           # Панель сверху
    #rofi             # Меню приложений (в новых версиях он один для всего)
    swww             # Обои
    grim             # Скриншоты
    slurp            # Выбор области экрана
    wl-clipboard     # Работа с буфером обмена (нужно для скриптов)
    mako             # Уведомления (проще в настройке, чем dunst)
    pavucontrol      # Управление звуком
  ];

  # 2. Настройка самой оболочки
  wayland.windowManager.hyprland = {
    enable = true;
    xwayland.enable = true;
    configType = "hyprlang"; # Убирает варнинг про Lua в версии 26.11

    # lib.mkForce гарантирует, что эти настройки перебьют любые другие конфиги
    settings = lib.mkForce {
      "$mainMod" = "${mainMod}";

      monitor = ", preferred, auto, 1";

      # --- Автозапуск сервисов ---
      "exec-once" = [
        "swww-daemon"                      # Запуск движка обоев
        "waybar"                           # Запуск панели
        "mako"                             # Запуск уведомлений
        # Ставим твои обои (проверь, что путь верный)
        "swww img ${config.home.homeDirectory}/nixos-private-dots/nixos/nix-glow-gruvbox.jpg"
      ];

      # --- Внешний вид (Берем цвета из Stylix/Gruvbox) ---
      general = {
        gaps_in = 5;
        gaps_out = 10;
        border_size = 2;
        # Автоматическая покраска границ окон в цвета темы:
        "col.active_border" = "rgba(${config.lib.stylix.colors.base09}ee) rgba(${config.lib.stylix.colors.base0E}ee) 45deg";
        "col.inactive_border" = "rgba(${config.lib.stylix.colors.base00}aa)";
        layout = "dwindle";
      };

      decoration = {
        rounding = 10;
        blur = {
          enabled = true;
          size = 3;
          passes = 1;
        };
        shadow = {
          enabled = true;
          range = 4;
          render_power = 3;
          color = "rgba(1a1a1aee)";
        };
      };

      # --- Твои новые плавные анимации ---
      animations = {
        enabled = "yes";
        bezier = "myBezier, 0.05, 0.9, 0.1, 1.05";
        animation = [
          "windows, 1, 7, myBezier"
          "windowsOut, 1, 7, default, popin 80%"
          "border, 1, 10, default"
          "fade, 1, 7, default"
          "workspaces, 1, 6, default"
        ];
      };

      # --- Горячие клавиши (Binds) ---
      bind = [
        "$mainMod, T, exec, alacritty"          # Терминал
        "$mainMod, Q, killactive,"             # Закрыть окно
        "$mainMod, M, exit,"                   # Выйти из Hyprland (в меню логина)
        "$mainMod, E, exec, thunar"            # Файловый менеджер
        "$mainMod, V, togglefloating,"         # Плавающее окно
        "$mainMod, A, exec, rofi -show drun"   # Поиск программ
        "$mainMod, F, fullscreen,"             # На весь экран
        "$mainMod, P, exec, grim -g \"$(slurp)\" - | wl-copy" # Скриншот области в буфер

        # Управление фокусом стрелочками
        "$mainMod, left, movefocus, l"
        "$mainMod, right, movefocus, r"
        "$mainMod, up, movefocus, u"
        "$mainMod, down, movefocus, d"

        # Переключение рабочих столов (1-10)
        "$mainMod, 1, workspace, 1"
        "$mainMod, 2, workspace, 2"
        "$mainMod, 3, workspace, 3"
        "$mainMod, 4, workspace, 4"
        "$mainMod, 5, workspace, 5"
        "$mainMod, 6, workspace, 6"
        "$mainMod, 7, workspace, 7"
        "$mainMod, 8, workspace, 8"
        "$mainMod, 9, workspace, 9"
        "$mainMod, 0, workspace, 10"

        # Перемещение окна на другой стол (Shift + цифра)
        "$mainMod SHIFT, 1, movetoworkspace, 1"
        "$mainMod SHIFT, 2, movetoworkspace, 2"
        "$mainMod SHIFT, 3, movetoworkspace, 3"
        "$mainMod SHIFT, 4, movetoworkspace, 4"
        "$mainMod SHIFT, 5, movetoworkspace, 5"
        "$mainMod SHIFT, 6, movetoworkspace, 6"
        "$mainMod SHIFT, 7, movetoworkspace, 7"
        "$mainMod SHIFT, 8, movetoworkspace, 8"
        "$mainMod SHIFT, 9, movetoworkspace, 9"
        "$mainMod SHIFT, 0, movetoworkspace, 10"
      ];

      # Управление окнами мышкой (Mod4 + ЛКМ/ПКМ)
      bindm = [
        "$mainMod, mouse:272, movewindow"
        "$mainMod, mouse:273, resizewindow"
      ];
    };
  };
}
