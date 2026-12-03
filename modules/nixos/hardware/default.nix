{ config, lib, ... }:

let
  cfg = config.snowball.hardware;

  inherit (lib) mkEnableOption mkIf;
in
{
  options.snowball.hardware.enable = mkEnableOption "Enable the default hardware settings.";

  config = mkIf cfg.enable {
    hardware.enableRedistributableFirmware = true;
  };
}
