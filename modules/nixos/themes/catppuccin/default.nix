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
    optional
    optionals
    ;

  plasmaEnabled = config.snowball.desktops.plasma.enable;
  isDesktop = config.snowball.roles.desktop.enable;
  catppuccinPkgs = inputs.catppuccin.packages."${pkgs.stdenv.hostPlatform.system}";

  kdeThemePackage = pkgs.catppuccin-kde.override {
    flavour = [ cfg.flavor ];
    accents = [ cfg.accent ];
  };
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
      package = catppuccinPkgs.cursors."${cfg.flavor}${lib.toSentenceCase cfg.accent}";
    };

    environment.systemPackages =
      optional plasmaEnabled kdeThemePackage
      ++ optionals isDesktop [
        config.snowball.themes.cursor.package
        (pkgs.catppuccin-papirus-folders.override {
          inherit (cfg) accent flavor;
        })
      ];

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
