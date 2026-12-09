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
          name
          (pkgs.callPackage (./packages + "/${name}") { }))
        themeDirs;
      # Testa o tema ativo do sistema em uma janela: nix run .#test
      testFor = pkgs: pkgs.writeShellApplication {
        name = "test-plymouth";
        runtimeInputs = [ pkgs.xhost pkgs.gnugrep ];
        text = ''
          seconds="''${1:-5}"

          if [ "$(id -u)" -eq 0 ]; then
            echo "Rode sem sudo, como seu usuário. A senha será pedida quando necessário." >&2
            exit 1
          fi
          if [ -z "''${DISPLAY:-}" ]; then
            echo "DISPLAY vazio: rode em um terminal dentro do ambiente gráfico." >&2
            exit 1
          fi

          sudo -v
          added=0

          cleanup() {
            sudo plymouth quit --wait 2>/dev/null || true
            if [ "$added" -eq 1 ]; then
              xhost -si:localuser:root >/dev/null
            fi
          }
          trap cleanup EXIT

          # Só concede (e depois remove) a permissão se o root ainda não a tiver.
          if ! xhost | grep -qix 'SI:localuser:root'; then
            xhost +si:localuser:root >/dev/null
            added=1
          fi

          sudo plymouth quit 2>/dev/null || true
          sudo env DISPLAY="$DISPLAY" XAUTHORITY="''${XAUTHORITY:-}" plymouthd --tty=/dev/tty3
          sudo plymouth show-splash
          sleep "$seconds"
        '';
      };
    in
    {
      overlays.default = final: _prev: themesFor final;

      nixosModules.default = {
        nixpkgs.overlays = [ self.overlays.default ];
      };

      packages = lib.genAttrs systems
        (system: themesFor nixpkgs.legacyPackages.${system});

      apps = lib.genAttrs systems (system: {
        test = {
          type = "app";
          program = lib.getExe (testFor nixpkgs.legacyPackages.${system});
          meta.description = "Testa o tema do Plymouth em uma janela";
        };
      });
    };
}
