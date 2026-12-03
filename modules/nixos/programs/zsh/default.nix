{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.snowball.programs.zsh;
  inherit (lib) mkEnableOption mkIf;
in
{
  options.snowball.programs.zsh.enable = mkEnableOption "Enable zsh with its default options.";

  config = mkIf cfg.enable {
    users.defaultUserShell = pkgs.zsh;

    environment.etc."zsh/p10k.zsh".source = ./p10k.zsh;

    programs.zsh = {
      enable = true;
      autosuggestions.enable = true;
      enableBashCompletion = true;
      syntaxHighlighting = {
        enable = true;
        highlighters = [
          "main"
          "brackets"
        ];
      };
      shellInit = mkIf config.snowball.programs.tmux.enable "ZSH_TMUX_AUTOSTART=true";
      promptInit = ''
        source ${pkgs.zsh-powerlevel10k}/share/zsh-powerlevel10k/powerlevel10k.zsh-theme
        source /etc/zsh/p10k.zsh

        if [[ -r "$${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-$${(%):-%n}.zsh" ]]; then
          source "$${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-$${(%):-%n}.zsh"
        fi

        # Lines configured by zsh-newuser-install
        HISTFILE=~/.histfile
        HISTSIZE=10000
        SAVEHIST=10000
        bindkey -e
        # End of lines configured by zsh-newuser-install
        # The following lines were added by compinstall
        zstyle :compinstall filename $HOME/.zshrc

        autoload -Uz compinit
        compinit
        # End of lines added by compinstall

        # To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
        [[ ! -f /etc/zsh/p10k.zsh ]] || source /etc/zsh/p10k.zsh

        # Change history settings
        setopt noincappendhistory
        setopt nosharehistory
      '';

      ohMyZsh = {
        enable = true;
        plugins = [
          "git"
        ]
        ++ lib.optional config.snowball.programs.tmux.enable "tmux";
      };
    };
  };
}
