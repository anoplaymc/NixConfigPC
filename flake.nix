{
  description = "NixOS Flake Configuration";

  nixConfig = {
    extra-substituters = [
      "https://nix-community.cachix.org"
      "https://install.determinate.systems"
      "https://cache.lantian.pub/lantian"
    ];
    extra-trusted-public-keys = [
      "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      "cache.flakehub.com-3:hJuILl5sVK4iKm86JzgdXW12Y2Hwd5G07qKtHTOcDCM="
      "lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ="
    ];
  };

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    determinate.url = "https://flakehub.com/f/DeterminateSystems/determinate/3";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/master";

    # Ядро CachyOS (без follows nixpkgs, чтобы попадать в бинарный кэш)
    nix-cachyos-kernel.url = "github:xddxdd/nix-cachyos-kernel/release";

    # Добавляем твой репозиторий сюда:
    fetch.url = "github:areofyl/fetch";

    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    noctalia = {
      url = "github:noctalia-dev/noctalia";
      inputs.nixpkgs.follows = "nixpkgs"; # this line is optional, prevents downloading two versions of nixpkgs but d>
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      nix-cachyos-kernel,
      fetch,
      ...
    }@inputs:
    {
      nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
        specialArgs = { inherit inputs; };
        modules = [
          { nixpkgs.hostPlatform = "x86_64-linux"; }
          ./configuration.nix
          ./hardware-configuration.nix
          inputs.determinate.nixosModules.default
        ];
      };
    };
}
