{ config, lib, ... }:

let
  cfg = config.snowball.networking;

  isServer = config.snowball.roles.server.enable;
  inherit (lib) mkEnableOption mkIf mkForce;
in
{
  options.snowball.networking.enable = mkEnableOption "Enable default networking options.";

  config = mkIf cfg.enable {
    networking = {
      nftables.enable = true;
      networkmanager = {
        enable = true;
        plugins = mkIf isServer (mkForce [ ]);
      };
    };
  };
}
