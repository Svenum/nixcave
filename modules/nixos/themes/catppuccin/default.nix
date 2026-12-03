{
  config,
  lib,
  inputs,
  pkgs,
  ...
}:

let
  cfg = config.snowball.themes.catppuccin;

  inherit (lib)
    mkEnableOption
    mkIf
    types
    mkOption
    ;
in
{
  options.snowball.themes.catppuccin = {
    enable = mkEnableOption "Enable the catppuccin theme.";
    flavor = mkOption {
      type = types.enum [
        "latte"
        "frappe"
        "macchiato"
        "mocha"
      ];
      default = "mocha";
      description = "Set the catppuccin flavor.";
    };
    accent = mkOption {
      type = types.enum [
        "blue"
        "flamingo"
        "green"
        "lavender"
        "maroon"
        "mauve"
        "peach"
        "pink"
        "red"
        "rosewater"
        "sapphire"
        "sky"
        "teal"
        "yellow"
      ];
      default = "teal";
      description = "Set the catppuccin accent color.";
    };
  };

  config = mkIf cfg.enable {
    catppuccin = {
      inherit (cfg) accent flavor;
      enable = true;
      autoEnable = true;
      cache.enable = true;
    };

    snowball.themes.cursor = {
      name = "catppuccin-${cfg.flavor}-${cfg.accent}-cursors";
      package =
        inputs.catppuccin.packages."${pkgs.stdenv.hostPlatform.system
        }".cursors."${cfg.flavor}${lib.toSentenceCase cfg.accent}";
    };

    home-manager.users = builtins.listToAttrs (
      map (user: {
        name = user;
        value = {
          catppuccin = {
            inherit (cfg) accent flavor;
            enable = true;
            autoEnable = true;
          };

        };
      }) (builtins.attrNames config.snowball.users)
    );
  };
}
