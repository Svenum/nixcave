{ config, lib, ... }:

let
  cfg = config.snowball.roles.server;

  inherit (lib) mkEnableOption mkIf;
in
{
  options.snowball.roles.server = {
    enable = mkEnableOption "Enable the server role.";
  };

  config = mkIf cfg.enable {
    snowball = {
      services = {
        ssh.enable = true;
      };
    };
  };
}
