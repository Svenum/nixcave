{ config, lib, ... }:

let
  cfg = config.snowball.services.ssh;
  inherit (lib) mkEnableOption mkIf mkDefault;
in
{
  options.snowball.services.ssh.enable = mkEnableOption "Enable SSH and its default options.";

  config = mkIf cfg.enable {
    services.openssh = {
      enable = true;
      openFirewall = mkDefault true;
      settings = {
        PermitRootLogin = "no";
        PasswordAuthentication = false;
        KbdInteractiveAuthentication = false;
        MaxAuthTries = 3;
        LogLevel = "VERBOSE";
        KexAlgorithms = [ "mlkem768x25519-sha256" ];
      };
    };
  };
}
