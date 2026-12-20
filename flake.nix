{

  description = "JesusMtnez's dotfiles flake";

  inputs = {

    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";

    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixos-unstable";

    home = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-flatpak.url = "github:gmodena/nix-flatpak/?ref=latest";

    nix-vscode-extensions = {
      url = "github:nix-community/nix-vscode-extensions";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    catppuccin = {
      url = "github:catppuccin/nix/main";
      # inputs.nixpkgs.follows = "nixpkgs";
    };

    autofirma = {
      url = "github:nix-community/autofirma-nix/main";
      # inputs.nixpkgs.follows = "nixpkgs";
      # inputs.home-manager.follows = "home";
    };

    nixos-hardware = {
      url = "github:NixOS/nixos-hardware/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      nixpkgs,
      nixpkgs-unstable,
      home,
      nix-flatpak,
      nix-vscode-extensions,
      catppuccin,
      autofirma,
      nixos-hardware,
      ...
    }:
    let
      allSystems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];

      forAllSystems =
        f:
        nixpkgs.lib.genAttrs allSystems (
          system:
          f {
            pkgs = import nixpkgs { inherit system; };
            latest = import nixpkgs-unstable { inherit system; };
          }
        );

      mkPkgsFor =
        system: pkgset:
        import pkgset {
          inherit system;
          config = {
            allowUnfree = true;
          };
        };
    in
    {
      nixosConfigurations = {
        albus = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = { };
          modules = [
            ./hosts/common.nix
            ./hosts/albus/configuration.nix

            home.nixosModules.home-manager
            {
              home-manager = {
                useUserPackages = true;
                backupFileExtension = ".bak";
                extraSpecialArgs = {
                  latestPkgs = mkPkgsFor "x86_64-linux" nixpkgs-unstable;
                  nix-vscode-extensions-overlay = nix-vscode-extensions.overlays.default;
                };
                users.jesus = {
                  imports = [
                    catppuccin.homeModules.catppuccin
                    autofirma.homeManagerModules.default
                    nix-flatpak.homeManagerModules.nix-flatpak
                    ./hosts/albus/default.nix
                  ];
                };
              };
            }
          ];
        };

        sirius = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = { };
          modules = [
            ./hosts/common.nix
            ./hosts/sirius/configuration.nix
            nixos-hardware.nixosModules.apple-macbook-pro-12-1

            home.nixosModules.home-manager
            {
              home-manager = {
                useUserPackages = true;
                backupFileExtension = ".bak";
                users.user = {
                  imports = [
                    catppuccin.homeModules.catppuccin
                    autofirma.homeManagerModules.default
                    nix-flatpak.homeManagerModules.nix-flatpak
                    ./hosts/sirius/default.nix
                  ];
                };
              };
            }
          ];
        };
      };

      homeConfigurations = {
        work = home.lib.homeManagerConfiguration {
          pkgs = mkPkgsFor "x86_64-linux" nixpkgs;
          modules = [
            ./hosts/work/home.nix
            catppuccin.homeModules.catppuccin
          ];
          extraSpecialArgs = {
            latestPkgs = mkPkgsFor "x86_64-linux" nixpkgs-unstable;
          };
        };
      };

      formatter = forAllSystems ({ pkgs, latest }: pkgs.nixfmt-tree);

      devShell = forAllSystems (
        { pkgs, latest }:
        pkgs.mkShell {
          nativeBuildInputs = with pkgs; [
            nixfmt-tree
          ];
        }
      );
    };
}
