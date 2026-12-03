# nyan cat Boot Theme
<img width="2560" height="1650" alt="test" src="https://github.com/user-attachments/assets/97952e68-1b89-4ce8-910b-1fbe9cb076dd" />

Tema animado do plymouth com o nyan cat.

### Instalação Flake

Adicione nos inputs de seu `flake.nix`:

```nix
{
  inputs = {
    plymouth-nyancat = {
      url = "github:chrisrnj/nyancat-plymouth-theme";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };
}
```

Use o Tema 🥳

```nix
{ pkgs, inputs, ...}:

{
  boot.plymouth = {
    enable = true;
    theme = "nyancat";
    themePackages = [ inputs.plymouth-nyancat.packages.${pkgs.stdenv.hostPlatform.system}.default ];
  };
}
```
