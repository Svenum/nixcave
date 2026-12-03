{ lib, config, ... }:

let
  cfg = config.snowball.users;
  inherit (lib)
    mkIf
    mkOption
    types
    optionals
    optional
    mkEnableOption
    ;

  isDesktop = config.snowball.roles.desktop.enable;

  mkUser = name: user: {
    isNormalUser = true;
    description = name;
    inherit (user) password initialPassword uid;
    extraGroups = [
      "networkmanager"
      "network"
      "sys"
    ]
    ++ optionals (user.extraGroups != null) user.extraGroups
    ++ optionals isDesktop [
      "video"
      "audio"
      "optical"
      "lp"
      "input"
    ]
    ++ optional user.isSudoUser "wheel";

    openssh.authorizedKeys.keys = mkIf (user.authorizedKeys != null) user.authorizedKeys;
  };

  mkHomeManagerConfig = name: user: {
    home = {
      inherit (config.system) stateVersion;
    };

    programs.git = mkIf user.git.enable {
      enable = true;
      settings = {
        user = {
          email = user.git.userEmail;
          name = user.git.userName;
        };
        safe.directory = "/etc/nixos";
        pager.branch = false;
      };
    };

    # XDG Config
    xdg.userDirs = mkIf isDesktop {
      enable = true;
      createDirectories = true;
      extraConfig = {
        XDG_GAMES_DIR = "${config.home-manager.users.${name}.home.homeDirectory}/Games";
        XDG_GITHUB_DIR = "${config.home-manager.users.${name}.home.homeDirectory}/GitHub";
      };
    };
  };
in
{
  options.snowball.users = mkOption {
    default = { };
    description = "Option to create users with default options.";
    type = types.attrsOf (
      types.submodule (
        { ... }: {
          options = {
            isSudoUser = mkOption {
              type = types.bool;
              default = false;
              description = "Makes the user a sudo user.";
            };
            isKvmUser = mkOption {
              type = types.bool;
              default = false;
              description = "Adds the user to all required groups to utilise kvm/libvirt.";
            };
            authorizedKeys = mkOption {
              type = with types; nullOr (listOf str);
              default = null;
              description = "Authorized keys to add to user.";
            };
            uid = mkOption {
              type = with types; nullOr int;
              default = null;
              description = "UID which the user should own.";
            };
            password = mkOption {
              type = with types; nullOr str;
              default = null;
              description = "The clear text password the user should use.";
            };
            initialPassword = mkOption {
              type = with types; nullOr str;
              default = null;
              description = "The initial password the user should have.";
            };
            extraGroups = mkOption {
              type = with types; nullOr (listOf singleLineStr);
              default = null;
              description = "Extra groups the user should be in.";
            };
            git = {
              enable = mkEnableOption "Enable git for the user.";
              userName = mkOption {
                type = with types; nullOr str;
                default = null;
                description = "The username which git should use.";
              };
              userEmail = mkOption {
                type = with types; nullOr str;
                default = null;
                description = "The email which git should use.";
              };
            };
          };
        }
      )
    );
  };

  config = mkIf (cfg != { }) {
    users.users = builtins.mapAttrs mkUser cfg;

    home-manager = {
      useGlobalPkgs = true;
      useUserPackages = true;
      users = builtins.mapAttrs mkHomeManagerConfig cfg;
      extraSpecialArgs = {
        nixosConfig = config;
      };
    };
  };
}
