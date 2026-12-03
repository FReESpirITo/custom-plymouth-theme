{
  description = "nyancat NixOS Plymouth Theme";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { nixpkgs, flake-utils, ... }:
    with flake-utils.lib; eachDefaultSystem (system: let
      pkgs = import nixpkgs {
        inherit system;
      };
    in {
      packages = {
        default = pkgs.callPackage ./package.nix {};
        nyancat-plymouth = pkgs.callPackage ./package.nix {};
      };
    });
}
