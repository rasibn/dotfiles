{
  description = "NixOs configuration";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    zen-browser.url = "github:0xc000022070/zen-browser-flake";
    herdr = {
      url = "github:herdrdev/herdr";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    hex = {
      url = "github:anomalyco/hex";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };
  };

  outputs = {
    nixpkgs,
    home-manager,
    zen-browser,
    herdr,
    ...
  } @ inputs: let
    system = "x86_64-linux";
    nonNixosStateVersion = "25.05";
    desktopStateVersion = "24.11";
    laptopStateVersion = "25.05";
    pkgs = import nixpkgs {
      inherit system;
      config.allowUnfree = true;
      overlays = [
        (final: prev: {
          herdr = herdr.packages.${system}.herdr;
        })
      ];
    };
  in {
    homeConfigurations = {
      "rasib-debian" = home-manager.lib.homeManagerConfiguration {
        inherit pkgs;
        extraSpecialArgs = {
          inherit inputs system;
          username = "rasib-popos";
          homeDirectory = "/home/rasib-popos";
          stateVersion = nonNixosStateVersion;
        };
        modules = [./non-nixos/home.nix];
      };
    };

    nixosConfigurations = {
      desktop = nixpkgs.lib.nixosSystem {
        specialArgs = {
          stateVersion = desktopStateVersion;
        };
        modules = [
          ./hosts/desktop/hardware.nix
          ./configuration.nix
          home-manager.nixosModules.home-manager
          {
            networking.hostName = "nixos-desktop";
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.backupFileExtension = "backup";
            home-manager.extraSpecialArgs = {
              stateVersion = desktopStateVersion;
              inherit inputs;
              inherit system;
            };
            home-manager.users.rasib = {
              imports = [
                ./home.nix
                ./hosts/desktop/default.nix
              ];
            };
          }
        ];
      };

      laptop = nixpkgs.lib.nixosSystem {
        specialArgs = {
          stateVersion = laptopStateVersion;
        };
        modules = [
          ./hosts/laptop/hardware.nix
          ./hosts/laptop/webcam.nix
          ./configuration.nix
          home-manager.nixosModules.home-manager
          {
            networking.hostName = "nixos-laptop";
            powerManagement.enable = true;
            services.auto-cpufreq = {
              enable = true;
              settings = {
                battery = {
                  governor = "balanced";
                  turbo = "auto";
                };
                charger = {
                  governor = "performance";
                  turbo = "auto";
                };
              };
            };
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.backupFileExtension = "backup";
            home-manager.extraSpecialArgs = {
              stateVersion = laptopStateVersion;
              inherit inputs;
              inherit system;
            };
            home-manager.users.rasib = {
              imports = [
                ./home.nix
                ./hosts/laptop/default.nix
              ];
            };
          }
        ];
      };
    };
  };
}
