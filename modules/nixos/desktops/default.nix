{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.snowball.desktops;
  inherit (lib) mkIf mkEnableOption;
in
{
  options.snowball.desktops.enable = mkEnableOption "Enable default desktops options.";

  config = mkIf cfg.enable {
    assertions = [
      {
        assertion = cfg.plasma.enable || cfg.noctalia.enable;
        message = "You have to enable at least one desktop with `snowball.desktops.<desktop>.enable = true`.";
      }
    ];

    fonts = {
      packages = with pkgs; [
        corefonts
        nerd-fonts.liberation
        nerd-fonts._0xproto
      ];
      enableDefaultPackages = true;
    };

    services = {
      pipewire = {
        enable = true;
        alsa = {
          enable = true;
          support32Bit = true;
        };
        pulse.enable = true;
      };

      upower.enable = true;
      power-profiles-daemon.enable = true;
    };

    hardware.bluetooth.enable = true;

    programs.xwayland.enable = true;

    snowball.themes.enable = true;
  };
}
