{ lib, pkgs, ... }:
{
  boot = {
    loader = {
      systemd-boot.enable = lib.mkForce false;
      raspberry-pi.bootloader = "kernel";
    };
    kernelParams = [
      "usb-storage.quirks=152d:0578:u"
    ];
    kernelPackages = pkgs.linuxPackages_latest;
    supportedFilesystems = {
      zfs = lib.mkForce false;
    };
  };

  hardware.raspberry-pi.config.all = {
    options = {
      hdmi_force_hotplug = {
        enable = true;
        value = true;
      };
      hdmi_safe = {
        enable = true;
        value = true;
      };
      disable_fw_kms_setup = {
        enable = true;
        value = false;
      };
    };
    dt-overlays.vc4-kms-v3d.enable = false;
  };
}
