{ config, lib, ... }:

let
  cfg = config.snowball.roles.desktop;

  inherit (lib) mkEnableOption mkIf;
in
{
  options.snowball.roles.desktop = {
    enable = mkEnableOption "Enable the desktop role.";
  };

  config = mkIf cfg.enable {
    snowball = {
      desktops.enable = true;
      themes.enable = true;
    };
  };
}
