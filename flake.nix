{
  description = "Nix for macOS configuration";

  inputs = {
    nixpkgs-darwin.url = "github:nixos/nixpkgs/nixpkgs-unstable";

    # Stable channel for third-party flakes that break on bleeding-edge unstable.
    nixpkgs-stable.url = "github:nixos/nixpkgs/nixos-25.11";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs-darwin";
    };

    darwin = {
      url = "github:lnl7/nix-darwin";
      inputs.nixpkgs.follows = "nixpkgs-darwin";
    };

    # Last unstable rev (2026-09-28) where these still build; the 2026-12-24 bump broke:
    #   - zig_0_16 (herdr dep): bootstrap fails under newer clang (-Wincompatible-pointer-types)
    #   - moon: vendored git-url-parse fails under newer rustc (E0038)
    # Drop once both build on nixpkgs-darwin again.
    nixpkgs-lastgood.url = "github:nixos/nixpkgs/f45c6f04c2f013f004bf94e284e95d72898d9393";

    # herdr — terminal workspace manager for AI coding agents
    herdr = {
      url = "github:ogulcancelik/herdr";
      inputs.nixpkgs.follows = "nixpkgs-lastgood";
    };

    # openspec — AI-native spec-driven development CLI
    # Pinned to stable nixpkgs: its flake hardcodes pnpm_9, which unstable now
    # marks insecure (and can't be overridden — its flake uses legacyPackages).
    openspec = {
      url = "github:Fission-AI/OpenSpec";
      inputs.nixpkgs.follows = "nixpkgs-stable";
    };

    # hop — ⌘Space launcher (bookmarks, system commands, file search)
    hop = {
      url = "github:jp-roisin/hop";
      inputs.nixpkgs.follows = "nixpkgs-darwin";
    };

    # rust-overlay — up-to-date Rust toolchains (nixpkgs lags behind stable)
    rust-overlay = {
      url = "github:oxalica/rust-overlay";
      inputs.nixpkgs.follows = "nixpkgs-darwin";
    };

    # pi — coding agent (no official flake; community-maintained)
    pi = {
      url = "github:lukasl-dev/pi.nix";
      inputs.nixpkgs.follows = "nixpkgs-darwin";
    };
  };

  outputs =
    inputs@{
      self,
      nixpkgs-darwin,
      darwin,
      home-manager,
      ...
    }:
    let
      # Shared across all machines; only the hostname differs.
      username = "jp";
      useremail = "72938245+jp-roisin@users.noreply.github.com";
      system = "aarch64-darwin";
      hostnames = [
        "macbook"
        "macbook-pro-m5"
      ];

      # Generate configurations for all machines dynamically
      darwinConfigurations = builtins.listToAttrs (
        map (hostname: {
          name = hostname;
          value = darwin.lib.darwinSystem {
            inherit system;
            specialArgs = inputs // {
              inherit username useremail hostname;
            };
            modules = [
              ./modules/nix-core.nix
              ./modules/system.nix
              ./modules/apps.nix
              ./modules/host-users.nix
              { nixpkgs.overlays = [ inputs.rust-overlay.overlays.default ]; }

              # home manager
              home-manager.darwinModules.home-manager
              {
                home-manager.useGlobalPkgs = true;
                home-manager.useUserPackages = true;
                home-manager.extraSpecialArgs = inputs // {
                  inherit username useremail hostname;
                };
                home-manager.users.${username} = import ./home/default.nix;
              }
            ];
          };
        }) hostnames
      );
    in
    {
      inherit darwinConfigurations;
      # nix code formatter
      formatter."aarch64-darwin" = nixpkgs-darwin.legacyPackages."aarch64-darwin".alejandra;
    };
}
