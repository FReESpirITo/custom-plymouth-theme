# NixOS Custom Plymouth Themes
Um flake para o NixOS que facilita criar temas animados para o plymouth.  

# Tutorial
## Criando um tema customizado no nix
1. Crie um fork e clone o repositório.  
Substitua o endereço do clone com o do seu fork.

```console
$ cd ~
$ git clone https://github.com/USUARIO/custom-plymouth-theme
$ cd custom-plymouth-theme
```

2. Crie um pacote para seu tema na pasta packages, usando o pacote existente do nyancat como base.

```console
$ cp -r packages/nyancat packages/MEUTEMA
```

3. Cole seu GIF na pasta do tema e, em seguida, converta-o em imagens PNG.  
Substitua MEUTEMA pelo nome escolhido.  
Substitua original.gif pelo GIF que você escolheu.

```console
$ cd packages/MEUTEMA
$ rm theme/*.png
$ nix-shell -p ffmpeg --run "ffmpeg -i original.gif -fps_mode passthrough theme/%d.png"
```

4. Mude o nome do tema no arquivo default.nix  

`default.nix`
```nix
...
  let
    themeName = "nyancat"; # Mude o nome do tema aqui.
  in
...
```

5. OPCIONAL: Caso necessário, edite o arquivo de script  

`theme/custom.script`
```javascript
fps           = 12;           // velocidade da animação (1 a 50)
mode          = "contain";    // "contain" | "cover" | "center"
size_fraction = 0.5;          // só vale para mode = "center"
bg_r = 0.0;  bg_g = 0.2;  bg_b = 0.4; // fundo azul
```

## Testando o tema
1. Instale o tema no flake.nix do seu sistema.  
Primeiro inclua o input:  

`/etc/nixos/flake.nix`
```nix
  inputs = {
    custom-plymouth-theme = {
      url = "path:/home/tux/custom-plymouth-theme"; # Edite o caminho caso necessário
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };
```

Depois adicione o módulo em outputs:  

`/etc/nixos/flake.nix`
```nix
  outputs = inputs@{ self, nixpkgs, ... }: {
    nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
      modules = [
        
        # Adicione o módulo e a configuração do plymouth na seção 'modules'.
        inputs.custom-plymouth-theme.nixosModules.default
        
      ];
    };
  };
```

Mude o tema do plymouth na configuration.nix:  
`/etc/nixos/configuration.nix`
```nix
  boot = {
    plymouth = {
      enable = true;
      theme = "nyancat"; # !! Mude para o nome que você colocou anteriormente. !!
      themePackages = with pkgs; [ nyancat ];
    };
  };
```

2. Faça o rebuild e teste com os seguintes comandos

```console
$ sudo nixos-rebuild test
$ nix run ~/custom-plymouth-theme#test
```

Rode o teste em um terminal dentro do ambiente gráfico, **sem** `sudo` (a senha é pedida pelo próprio comando). O tema aparece em uma janela por 5 segundos. Para mudar a duração:

```
$ nix run ~/custom-plymouth-theme#test -- 15
```

O comando testa o tema ativo no sistema, por isso faça o rebuild antes. Ele permite temporariamente que o `root` abra janelas na sua sessão (`xhost +si:localuser:root`), o que é necessário no COSMIC, e remove essa permissão ao terminar.

Caso seja feita alguma alteração no `/home/tux/custom-plymouth-theme`, é necessário atualizar o flake.lock do sistema e dar rebuild:

```console
$ cd /etc/nixos
$ nix flake update custom-plymouth-theme
$ sudo nixos-rebuild test
```

## Enviando ao GitHub
1. Envie suas alterações do fork ao repositório remoto. Pode fazer por comandos, ou só arrastar os arquivos para upload no próprio site do GitHub.

```console
$ cd ~/custom-plymouth-theme
$ git commit -am "Meu tema"
$ git push
```

2. Opcionalmente faça uma pull request para adicionar seu tema ao repositório principal.

## Instalando no sistema
Basta ir no arquivo flake.nix e substituir o url do input custom-plymouth-theme com o do seu fork:  

`/etc/nixos/flake.nix`
```nix
  inputs = {
    custom-plymouth-theme = {
      url = "github:USUARIO/custom-plymouth-theme"; # Edite para o endereço do seu fork
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };
```

Mantenha as outras configurações como estavam no teste.  

`/etc/nixos/flake.nix`
```nix
  outputs = inputs@{ self, nixpkgs, ... }: {
    nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
      modules = [
        inputs.custom-plymouth-theme.nixosModules.default
      ];
    };
  };
```

`/etc/nixos/configuration.nix`
```nix
  boot = {
    plymouth = {
      enable = true;
      theme = "nyancat";
      themePackages = with pkgs; [ nyancat ];
    };
  };
```

Por fim, faça o rebuild switch:  

```console
$ sudo nixos-rebuild switch
```
