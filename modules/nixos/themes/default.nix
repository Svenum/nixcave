{ config, lib, ... }:

let
  cfg = config.snowball.themes;

  inherit (lib)
    mkEnableOption
    mkIf
    mkOption
    types
    ;
in
{
  options.snowball.themes = {
    enable = mkEnableOption "Enable themes.";
    cursor = {
      package = mkOption {
        type = with types; nullOr package;
        default = null;
        description = "Set the cursor package global.";
      };
      name = mkOption {
        type = with types; nullOr str;
        default = null;
        description = "Set the name of the cursor.";
      };
    };
  };

  config = mkIf cfg.enable {
    assertions = [
      {
        assertion = cfg.catppuccin.enable;
        message = "You have to enable at least one theme with `snowball.themes.<theme>.enable`.";
      }
    ];
  };
}
