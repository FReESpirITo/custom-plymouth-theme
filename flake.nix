{
  description = "Custom Plymouth Themes";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

  outputs = { self, nixpkgs }:
    let
      inherit (nixpkgs) lib;

      systems = [ "x86_64-linux" "aarch64-linux" ];

      # Cada diretório em ./packages é um tema
      themeDirs = lib.filterAttrs
        (_: type: type == "directory")
        (builtins.readDir ./packages);

      themesFor = pkgs: lib.mapAttrs'
        (name: _: lib.nameValuePair
          "${name}-plymouth-theme"
          (pkgs.callPackage (./packages + "/${name}") { }))
        themeDirs;
    in
    {
      overlays.default = final: _prev: themesFor final;

      nixosModules.default = {
        nixpkgs.overlays = [ self.overlays.default ];
      };

      packages = lib.genAttrs systems
        (system: themesFor nixpkgs.legacyPackages.${system});
    };
}
