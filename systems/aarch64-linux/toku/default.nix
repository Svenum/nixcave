_: {
  imports = [ ./hardware.nix ];

  snowball = {
    themes = {
      enable = true;
      catppuccin.enable = true;
    };
    roles.server.enable = true;
    users.holyadmin = {
      isSudoUser = true;
      initialPassword = "holyadmin";
      authorizedKeys = [
        "ecdsa-sha2-nistp521 AAAAE2VjZHNhLXNoYTItbmlzdHA1MjEAAAAIbmlzdHA1MjEAAACFBABz8jUkUacu8PahA+mlDCCp3780yrcpAcNZIJ1CFswAbgbWoK+FZxdQ3P43X4cBjKVtz8tthf4xHhkGe6eNC1+ofgHq5bXfIP15ba7AEncdUvreQzPx2Aao7yZFw94piTiZqlQA193SZTw8ggbYPwn3hnXkFT/6ttIEr+18xUMGFM9c1A=="
      ];
    };
    sops.enable = true;

    services = {
      tailscale = {
        enable = true;
        useAuthKeyFile = true;
        advertiseExitNode = true;
      };
    };
  };
}
