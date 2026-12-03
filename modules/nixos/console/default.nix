{ lib, config, ... }:

let
  cfg = config.snowball.console;
  inherit (lib) mkIf mkEnableOption;
in
{
  options.snowball.console.enable = mkEnableOption "Enable derfault options for the console.";
  config = mkIf cfg.enable {

  };
}
