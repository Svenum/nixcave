{ config, lib, ... }:

let
  cfg = config.snowball.roles;

  inherit (lib) mkIf types mkOption;
in
{
  options.snowball.roles = {
    enable = mkOption {
      type = types.bool;
      default = true;
      description = "Enable role system.";
    };
  };

  config = mkIf cfg.enable {
    assertions = [
      {
        assertion = cfg.server.enable || cfg.desktop.enable || cfg.notebook.enable;
        message = "You have to enabel at least one role with `snowball.roles.<role>.enable = true`.";
      }
    ];
    snowball = {
      boot.enable = true;
      nix.enable = true;
      hardware.enable = true;
      networking.enable = true;
      programs = {
        zsh.enable = true;
        tmux.enable = true;
        neovim.enable = true;
      };
      console.enable = true;
    };
  };
}
