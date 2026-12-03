{ config, lib, ... }:

let
  cfg = config.snowball.roles.notebook;

  inherit (lib) mkEnableOption mkIf;
in
{
  options.snowball.roles.notebook = {
    enable = mkEnableOption "Enable the notebook role.";
  };

  config = mkIf cfg.enable {
    snowball = {
      roles.desktop.enable = true;
    };
  };
}
