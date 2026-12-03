{ config, lib, ... }:

let
  cfg = config.snowball.roles.vm;

  inherit (lib) mkEnableOption mkIf;
in
{
  options.snowball.roles.vm = {
    enable = mkEnableOption "Enable the vm role.";
  };

  config = mkIf cfg.enable {
    # Qemu VM
    virtualisation.vmVariant.virtualisation = {
      useNixStoreImage = true;
      writableStore = true;
      memorySize = 4096;
      cores = 2;
    };
  };
}
