{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.snowball.desktops.noctalia;

  inherit (lib) mkEnableOption mkIf;
in
{
  options.snowball.desktops.noctalia = {
    enable = mkEnableOption "Enable the noctalia desktop.";
  };

  config = mkIf cfg.enable {
    nix.settings = {
      extra-substituters = [ "https://noctalia.cachix.org" ];
      extra-trusted-public-keys = [
        "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
      ];
    };

    services = {
      displayManager.noctalia-greeter = {
        enable = true;
        settings = {
          sessionDefault = "noctalia";
          cursor = {
            path = config.snowball.themes.cursor.package;
            theme = config.snowball.themes.cursor.name;
          };
        };
      };

      gvfs.enable = true;
    };

    programs = {
      noctalia = {
        enable = true;
        systemd.enable = true;
      };
      umbriel.enable = true;
      luciole.enable = true;
    };
    environment = {
      sessionVariables.WLR_RENDERER_ALLOW_SOFTWARE = "1";
      systemPackages = with pkgs; [
        kitty
      ];
    };
  };
}
