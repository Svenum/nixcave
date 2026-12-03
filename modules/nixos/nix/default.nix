{ config, lib, ... }:

let
  cfg = config.snowball.nix;

  inherit (lib) mkIf mkEnableOption;
in
{
  options.snowball.nix.enable = mkEnableOption "Enable the default nix options.";

  config = mkIf cfg.enable {
    nix = {
      gc = {
        automatic = true;
        dates = "weekly";
        options = "--delete-older-than 14d";
      };
      settings = {
        auto-optimise-store = true;

        substituters = [
          # nix community's cache server
          "https://nix-community.cachix.org"
        ];

        trusted-substituters = [
          # nix community's cache server
          "https://nix-community.cachix.org"
        ];

        trusted-public-keys = [
          # nix community's cache server public key
          "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
        ];

        experimental-features = [
          "flakes"
          "nix-command"
          "auto-allocate-uids"
        ];

        auto-allocate-uids = true;
      };
    };
    system.stateVersion = config.system.nixos.release;
  };
}
