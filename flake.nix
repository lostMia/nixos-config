{
  description = "Mia's (WIP) NixOS Flake :3";

  # - - - - - - - - - - - - - - - - - - - - - - - - Inputs - - - - - - - - - - - - - - - - - - - - - - - - #

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11"; # Stable
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable"; # Unstable
    nixpkgs-very-unstable.url = "github:NixOS/nixpkgs/nixos-unstable-small"; # Unstable - Small (Living on the edqe....)
    nurpkgs.url = "github:nix-community/NUR"; # NUR Repo
    hardware.url = "github:NixOS/nixos-hardware"; # NixOS Hardware
    home-manager = {
      # Home-Manager
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    codex-desktop = {
      url = "github:ilysenko/codex-desktop-linux/";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  # - - - - - - - - - - - - - - - - - - - - - - - - Outputs - - - - - - - - - - - - - - - - - - - - - - - #

  outputs = {
    self,
    nixpkgs,
    nixpkgs-unstable,
    nixpkgs-very-unstable,
    nurpkgs,
    hardware,
    home-manager,
    ...
  } @ inputs: let
    stable = import nixpkgs {
      system = "x86_64-linux";
      config.allowUnfree = true;
    };
    unstable = import nixpkgs-unstable {
      system = "x86_64-linux";
      config.allowUnfree = true;
      config.allowInsecurePredicate = pkg: nixpkgs-unstable.lib.getName pkg == "ventoy";
    };
    very-unstable = import nixpkgs-very-unstable {
      system = "x86_64-linux";
      config.allowUnfree = true;
    };

    nur = import nurpkgs {};

    specialArgs = {
      inherit inputs self stable unstable very-unstable nur;
      system = "x86_64-linux";
    };
  in {
    # Collection of NixOS System Configurations.
    nixosConfigurations = {
      "ming" = nixpkgs.lib.nixosSystem {
        inherit specialArgs;
        system = "x86_64-linux";
        modules = [
          ./hosts/framework-13.nix
          nurpkgs.modules.nixos.default
          hardware.nixosModules.framework-13-7040-amd
          # agenix.nixosModules.default
        ];
      };
      "minimal" = nixpkgs.lib.nixosSystem {
        inherit specialArgs;
        modules = [
          ./hosts/minimal.nix
          nurpkgs.modules.nixos.default
        ];
      };
      "desktop" = nixpkgs.lib.nixosSystem {
        inherit specialArgs;
        modules = [
          ./hosts/desktop.nix
          nurpkgs.modules.nixos.default
        ];
      };
    };

    # Home Manager Configuration.
    homeConfigurations = {
      mia = home-manager.lib.homeManagerConfiguration {
        pkgs = stable;
        extraSpecialArgs = specialArgs;
        modules = [
          ./home.nix # Home-Manager top-level config file
        ];
      };
    };

    # Collection of custom Nix Packages. (No clue how to actually integrate these into my nixpkgs)
    packages = {
      # x86_64-linux.flameshot = stable.callPackage ./src/flameshot.nix {
      #   enableWlrSupport = true;
      # };
      # x86_64-linux.rmatrix =
      #   stable.callPackage ./src/rmatrix.nix {
      #   };
      # x86_64-linux.shell-script =
      #   stable.callPackage ./src/shell-test.nix {
      #   };
      # x86_64-linux.idle-master =
      #   stable.callPackage ./src/idle-master.nix {
      #   };
      x86_64-linux.waybar-timer =
        stable.callPackage ./src/waybar-timer.nix {
        };
    };
  };
}
