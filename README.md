# NixOS Custom Plymouth Themes
Um flake para o NixOS que facilita criar temas animados para o plymouth.  

# Tutorial
## Criando um tema customizado no nix.
1. Crie um fork e clone o repositório  
Substitua o endereço do clone com o do seu fork.

```console
$ cd ~
$ git clone https://github.com/USUARIO/custom-plymouth-theme
$ cd custom-plymouth-theme
```

2. Prepare as imagens a serem utilizadas no plymouth  
O nome do gif precisa ser `original.gif`.

```console
$ rm src/custom/*.png
$ nix-shell -p ffmpeg --run "ffmpeg -i original.gif -fps_mode passthrough src/custom/%d.png"
```

3. Mude o nome do tema no arquivo package.nix  

`package.nix`
```nix
...
  dontBuild = true;

  installPhase = let
    nome-do-tema = "custom"; # MUDE O CUSTOM PARA O QUE DESEJAR
  in ''
...
```

4. OPCIONAL: Caso necessário, edite o arquivo de script  

`src/custom/custom.script`
```javascript
fps           = 12;           // velocidade da animação (1 a 50)
mode          = "contain";    // "contain" | "cover" | "center"
size_fraction = 0.5;          // só vale para mode = "center"
bg_r = 0.0;  bg_g = 0.2;  bg_b = 0.4; // fundo azul
```

## Testando o tema.
1. Instale o tema no flake.nix do seu sistema  

`/etc/nixos/flake.nix`
```nix
{
  inputs = {
    custom-plymouth-theme = {
      url = "path:/home/tux/custom-plymouth-theme"; # Edite o caminho caso necessario
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };
}
```

2. Defina o tema do plymouth na sua configuração  

`/etc/nixos/configuration.nix`
```nix
{ pkgs, inputs, ... }: # Não esqueça de adicionar inputs aos argumentos no cabeçalho do arquivo

{
  boot.plymouth = {
    enable = true;
    theme = "custom"; # Mude para o nome que você colocou anteriormente.
    themePackages = [ inputs.custom-plymouth-theme.packages.${pkgs.stdenv.hostPlatform.system}.default ];
  };
}
```

3. Teste com o seguinte comando

```console
$ sudo plymouthd && sudo plymouth --show-splash; sleep 5 && sudo plymouth quit
```

4. Caso seja feita alguma alteração no `/home/tux/custom-plymouth-theme`, é necessário atualizar o flake.lock do sistema:

```console
$ cd /etc/nixos
$ nix flake update custom-plymouth-theme
```

## Enviando ao GitHub.
1. Envie suas alterações do fork ao repositório remoto. Pode fazer por comandos, ou só arrastar os arquivos para upload no próprio site do GitHub.
```console
$ cd ~/custom-plymouth-theme
$ git commit -am "Meu tema"
$ git push
```

## Instalando no sistema.
Basta ir no arquivo flake.nix e substituir o url do input custom-plymouth-theme com o do seu fork:  

`/etc/nixos/flake.nix`
```nix
{
  inputs = {
    custom-plymouth-theme = {
      url = "github:USUARIO/custom-plymouth-theme"; # Edite para o endereço do seu fork
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };
}
```

Mantenha a configuração do plymouth como no teste.  

`/etc/nixos/configuration.nix`
```nix
{ pkgs, inputs, ... }:

{
  boot.plymouth = {
    enable = true;
    theme = "custom"; # Mude para o nome que você colocou anteriormente.
    themePackages = [ inputs.custom-plymouth-theme.packages.${pkgs.stdenv.hostPlatform.system}.default ];
  };
}
```
