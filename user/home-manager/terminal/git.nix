{ config, pkgs, ... }:

let
  # Используем абсолютный путь к файлу секретов
  secrets = import /etc/nixos/secrets.nix;
in
{
  programs.git = {
    enable = true;
    settings = {
      user = {
        name = secrets.gitName;
        email = secrets.gitEmail;
      };
    };
  };

  programs.gitui = {
    enable = true;
  };
}
