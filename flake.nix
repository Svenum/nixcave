{
  description = "NixOS flake to manage some sysems in my home.";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    snowball.url = "github:iglu-sh/snowball";

    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixos-hardware = {
      url = "github:NixOS/nixos-hardware";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    lanzaboote = {
      url = "github:nix-community/lanzaboote/v1.2.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    noctalia.url = "github:noctalia-dev/noctalia/cachix";
    umbriel.url = "github:noctalia-dev/umbriel/cachix";
    luciole.url = "github:noctalia-dev/luciole/cachix";
    noctalia-greeter.url = "github:noctalia-dev/noctalia-greeter/cachix";

    catppuccin.url = "github:catppuccin/nix";
  };

  outputs =
    inputs:
    inputs.snowball.lib.mkFlake {
      inherit inputs;
      root = ./.;

      nixpkgs.config = {
        allowUnfree = true;
      };

      systems = {
        all.modules = with inputs; [
          disko.nixosModules.disko
          lanzaboote.nixosModules.lanzaboote

          home-manager.nixosModules.home-manager

          # Noctalia
          luciole.nixosModules.default
          noctalia.nixosModules.default
          umbriel.nixosModules.default
          noctalia-greeter.nixosModules.default

          catppuccin.nixosModules.catppuccin
        ];

        yon.modules = with inputs; [ nixos-hardware.nixosModules.framework-16-7040-amd ];
      };

      homes.all.modules = with inputs; [
        catppuccin.homeModules.catppuccin
      ];

    };
}
