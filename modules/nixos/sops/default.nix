{ config, lib, ... }:

let
  cfg = config.snowball.sops;
  inherit (lib) mkEnableOption mkIf;
in
{
  options.snowball.sops.enable = mkEnableOption "Enable sops-nix and all its default options.";

  config = mkIf cfg.enable {
    sops = {
      defaultSopsFile = ../../../secrets + "/${config.networking.hostName}.yaml";
      age = {
        sshKeyPaths = [
          "/etc/ssh/ssh_host_ed25519_key"
        ];
        keyFile = "/var/lib/sops-nix/key.txt";
        generateKey = true;
      };
    };
  };
}
