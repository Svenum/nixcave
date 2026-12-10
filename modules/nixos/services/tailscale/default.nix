{
  lib,
  config,
  pkgs,
  ...
}:

let
  cfg = config.snowball.services.tailscale;
  isServer = config.snowball.roles.server.enable;
  isPlasma = config.snowball.desktops.plasma.enable;

  inherit (lib)
    mkEnableOption
    mkIf
    types
    mkOption
    literalExpression
    optional
    ;
in
{
  options.snowball.services.tailscale = {
    enable = mkEnableOption "Enable Tailscale service and its default optinos.";
    useAuthKeyFile = mkEnableOption "Use an auth key to authentikate against tailscale.";
    advertiseRoutes = mkOption {
      type = with types; listOf str;
      default = [ ];
      description = "Routes that should be advertised.";
    };
    acceptDNS = mkEnableOption "Accept tailscale's dns servers.";
    advertiseExitNode = mkEnableOption "Advertise as exit node.";
    overrideHostname = mkOption {
      type = types.bool;
      default = isServer;
      defaultText = literalExpression "config.snowball.roles.server.enable";
      description = "Override the tailscale hostname.";
    };
  };

  config = mkIf cfg.enable {
    sops.secrets = mkIf cfg.useAuthKeyFile {
      "services/tailscale/authKey".restartUnits = [
        "tailscaled.service"
      ];
    };
    services.tailscale = {
      enable = true;
      useRoutingFeatures = if isServer then "server" else "both";
      authKeyFile = mkIf cfg.useAuthKeyFile config.sops.secrets."services/tailscale/authKey".path;
      extraUpFlags = mkIf cfg.useAuthKeyFile (
        [
          "--accept-dns=${lib.boolToString cfg.acceptDNS}"
        ]
        ++ optional cfg.advertiseExitNode "--advertise-exit-node"
        ++ optional cfg.overrideHostname "--hostname=srv-${config.networking.hostName}"
        ++
          optional (cfg.advertiseRoutes != [ ])
            "${lib.concatStringsSep " " (map (x: "--advertise-routes=" + x) cfg.advertiseRoutes)}"
      );
      extraSetFlags = mkIf (!cfg.useAuthKeyFile) (
        optional cfg.advertiseExitNode "--advertise-exit-node"
        ++ optional cfg.overrideHostname "--hostname=srv-${config.networking.hostName}"
        ++ optional cfg.acceptDNS "--accept-dns=true"
        ++
          optional (cfg.advertiseRoutes != [ ])
            "${lib.concatStringsSep " " (map (x: "--advertise-routes=" + x) cfg.advertiseRoutes)}"
      );
    };
    networking.firewall = {
      trustedInterfaces = [ "tailscale0" ];
      checkReversePath = "loose";
    };
    environment.systemPackages = mkIf isPlasma [
      pkgs.tail-tray
    ];
  };
}
