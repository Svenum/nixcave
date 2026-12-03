{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.snowball.boot;

  isDesktop = config.snowball.roles.desktop.enable;

  inherit (lib)
    mkEnableOption
    mkIf
    mkForce
    optional
    hiPrio
    ;
in
{
  options.snowball.boot = {
    enable = mkEnableOption "Enable the default boot options.";
    secureBoot = mkEnableOption "Enable secureboot utilising lanzaboote.";
  };

  config = mkIf cfg.enable {
    environment.systemPackages = with pkgs; [ tpm2-tools ] ++ optional cfg.secureBoot sbctl;
    boot = {
      loader = {
        systemd-boot = {
          enable = !cfg.secureBoot;
          editor = false;
        };
        timeout = mkIf isDesktop 0;
        efi.canTouchEfiVariables = true;
      };
      kernelPackages = mkIf isDesktop pkgs.linuxPackages_latest;

      supportedFilesystems = {
        zfs = mkIf isDesktop (mkForce false);
      };

      # Patches the Creatieve Soundblaster Katana
      extraModulePackages = optional isDesktop (
        hiPrio (config.boot.kernelPackages.callPackage ./snd-usb-audio.nix { })
      );

      kernelParams = [
        "quiet"
        "udev.log_level=3"
      ];

      plymouth.enable = isDesktop;

      lanzaboote = mkIf cfg.secureBoot {
        enable = true;
        pkiBundle = "/var/lib/sbctl";
      };
    };
  };
}
