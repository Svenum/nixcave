{ config, lib, ... }:

let
  cfg = config.snowball.sops;
  inherit (lib) mkEnableOption mkIf;
in
{
  options.snowball.sops.enable = mkEnableOption "Enable sops-nix and all its default options.";

  config = mkIf cfg.enable {
    sops = {
      inherit (cfg) defaultSopsFile;
      age = {
        sshKeyPaths = [
          "/etc/ssh/ssh_host_ed25519_key"
        ];
        defaultSopsFile = ../../../secrets + "/${config.networking.hostName}.yaml";
        keyFile = "/var/lib/sops-nix/key.txt";
        generateKey = true;
      };
    };
  };
}
