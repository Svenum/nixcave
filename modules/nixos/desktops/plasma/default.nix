{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.snowball.desktops.plasma;

  inherit (lib) mkEnableOption mkIf;
in
{
  options.snowball.desktops.plasma = {
    enable = mkEnableOption "Enable the plasma desktop.";
  };

  config = mkIf cfg.enable {

    services = {
      desktopManager.plasma6.enable = true;
      displayManager.plasma-login-manager.enable = true;
    };

    environment = {
      plasma6.excludePackages = with pkgs.kdePackages; [
        elisa
        khelpcenter
        kwrited
        oxygen
        plasma-workspace-wallpapers
        kwin-x11
        okular
        kate
        ktexteditor
      ];
      systemPackages = with pkgs; [
        # Backup
        kdePackages.kup
        bup

        # KDE integrations
        kdePackages.korganizer
        kdePackages.kdepim-addons
        kdePackages.kdepim-runtime
        kdePackages.kaccounts-providers
        kdePackages.kaccounts-providers
        kdePackages.signond
        kdePackages.qtwebengine
        kdePackages.krfb

        # System information
        mesa-demos
        vulkan-tools
        playerctl
        wayland-utils
        aha
      ];
    };

    programs = {
      kdeconnect.enable = true;
      partition-manager.enable = true;
    };

    networking.firewall.allowedTCPPorts = [ 3389 ];
  };
}
