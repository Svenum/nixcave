{ ... }:

{
  snowball = {
    roles.notebook.enable = true;
    roles.vm.enable = true;
    desktops.plasma.enable = true;
    themes.catppuccin = {
      enable = true;
      accent = "red";
      flavor = "latte";
    };
    users.carmen = {
      initialPassword = "carmen";
      isSudoUser = true;
    };
  };
}
