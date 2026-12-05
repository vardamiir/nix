{
  description = "nix-darwin";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-homebrew = {
      url = "github:zhaofengli/nix-homebrew";
      inputs.brew-src.follows = "brew-src";
    };

    brew-src = {
      url = "github:Homebrew/brew";
      flake = false;
    };

    homebrew-core = {
      url = "github:homebrew/homebrew-core";
      flake = false;
    };
    homebrew-cask = {
      url = "github:homebrew/homebrew-cask";
      flake = false;
    };
    homebrew-tinycast = {
      url = "github:abue-ammar/homebrew-tinycast";
      flake = false;
    };

    rex.url = "https://pkgs.superlogical.com/rex/nix/stable.tar.gz";

    claude-code = {
      url = "github:sadjow/claude-code-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = {
    nix-darwin,
    home-manager,
    nix-homebrew,
    homebrew-core,
    homebrew-cask,
    homebrew-tinycast,
    rex,
    claude-code,
    ...
  }: let
    user = "jackson";
    hostname = "Jacksons-MacBook-Pro";
    themeName = "heliotrope-haze";
    theme = import ./lib/theme.nix {name = themeName;};
  in {
    darwinConfigurations."${hostname}" = nix-darwin.lib.darwinSystem {
      specialArgs = {inherit user hostname theme;};

      modules = [
        ./modules/darwin

        {nixpkgs.overlays = [claude-code.overlays.default];}

        nix-homebrew.darwinModules.nix-homebrew
        ({config, ...}: {
          nix-homebrew = {
            enable = true;
            user = user;
            autoMigrate = true;
            enableRosetta = false;
            enableFishIntegration = false;
            enableZshIntegration = false;
            enableBashIntegration = false;
            mutableTaps = false;
            taps = {
              "homebrew/homebrew-core" = homebrew-core;
              "homebrew/homebrew-cask" = homebrew-cask;
              "abue-ammar/homebrew-tinycast" = homebrew-tinycast;
            };
            extraEnv = {
              HOMEBREW_NO_ANALYTICS = "1";
              HOMEBREW_NO_ENV_HINTS = "1";
            };
          };

          homebrew.taps =
            map (name: {
              inherit name;
              trusted = true;
            })
            (builtins.attrNames config.nix-homebrew.taps);
        })

        home-manager.darwinModules.home-manager
        {
          home-manager.useGlobalPkgs = true;
          home-manager.useUserPackages = true;
          home-manager.extraSpecialArgs = {
            inherit user theme rex;
          };
          home-manager.users.${user} = import ./home;
          home-manager.backupFileExtension = "backup";
        }
      ];
    };
  };
}
