{
  config,
  lib,
  modulesPath,
  ...
}:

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
      memorySize = 8192;
      cores = 8;

      qemu = {
        forceAccel = true;
        options = [
          "-vga none"
          "-display qt,gl=on"
          "-device virtio-vga-gl"
          "-device usb-tablet"
        ];
      };
    };

    boot.initrd.availableKernelModules = [
      "virtio_net"
      "virtio_pci"
      "virtio_mmio"
      "virtio_blk"
      "virtio_scsi"
      "9p"
      "9pnet_virtio"
      "virtiofs"
    ];
    boot.initrd.kernelModules = [
      "virtio_balloon"
      "virtio_console"
      "virtio_rng"
      "virtio_gpu"
    ];

    services = {
      qemuGuest.enable = true;
      spice-vdagentd.enable = true;
    };
  };
}
