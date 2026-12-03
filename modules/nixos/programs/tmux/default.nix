{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.snowball.programs.tmux;
  inherit (lib) mkIf mkEnableOption;
in
{
  options.snowball.programs.tmux.enable = mkEnableOption "Enable tmux with its default options.";

  config = mkIf cfg.enable {
    programs.tmux = {
      enable = true;
      newSession = true;
      historyLimit = 5000;
      escapeTime = 100;
      clock24 = true;
      terminal = "screen-256color";
      plugins =
        with pkgs.tmuxPlugins;
        [
          vim-tmux-navigator
        ]
        ++ lib.optional config.snowball.themes.catppuccin.enable catppuccin;
      extraConfig = ''
        # TMUX
        set -as terminal-overrides ',*:indn@'

        set -g repeat-time 700
        set -g mouse on

        set -g set-clipboard on

        bind-key c new-window -c "#{pane_current_path}"
        bind-key '"' split-window -c "#{pane_current_path}"
        bind-key % split-window -p 33 -h -c "#{pane_current_path}"

        bind-key ! break-pane -d -n _hidden_pane
        bind-key @ join-pane -s $.0 -h -l 33%

        ${lib.optionalString config.snowball.themes.catppuccin.enable "source-file ${
          pkgs.substitute {
            src = ./catppuccin.conf;
            inherit (config.snowball.themes.catppuccin) accent;
          }
        }"}
      '';
    };
  };
}
