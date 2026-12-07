{
  description = "macOS configuration managed with nix-darwin";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    darwin.url = "github:LnL7/nix-darwin";
    darwin.inputs.nixpkgs.follows = "nixpkgs";
    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    nix-homebrew.url = "github:zhaofengli/nix-homebrew";
    nix-homebrew.inputs.brew-src.follows = "brew-src";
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
  };

  outputs =
    inputs@{ darwin, ... }:
    let
      mkDarwinSystem = import ./lib/mkDarwinSystem.nix;

      hosts = {
        watts = {
          username = "osh";
          system = "aarch64-darwin";
        };

        work = {
          username = "osh";
          system = "aarch64-darwin";
        };

        chet = {
          username = "chet";
          system = "aarch64-darwin";
        };
      };
    in
    {
      darwinConfigurations = builtins.mapAttrs (
        hostname: host:
        mkDarwinSystem {
          inherit inputs darwin hostname;
          inherit (host) username system;
        }
      ) hosts;
    };
}
