{ ... }:

{
  imports = [
    ./disko.nix
  ];

  snowball = {
    roles.notebook.enable = true;
    roles.vm.enable = true;
    boot.secureBoot = true;
    desktops.noctalia.enable = true;
    themes.catppuccin.enable = true;
    users.sven = {
      initialPassword = "sven";
    };
  };
}
