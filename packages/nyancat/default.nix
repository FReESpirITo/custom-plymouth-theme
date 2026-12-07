{ stdenvNoCC }:

let
  themeName = "nyancat"; # Mude o nome do tema aqui.
in
stdenvNoCC.mkDerivation {
  pname = "${themeName}-plymouth-theme";
  version = "0.1.0";
  src = ./theme;

  dontBuild = true;

  installPhase = ''
    runHook preInstall

    themeFolder=$out/share/plymouth/themes/${themeName}
    mkdir -p $themeFolder
    cp -r . $themeFolder
    mv $themeFolder/custom.plymouth $themeFolder/${themeName}.plymouth || true
    substituteInPlace $themeFolder/${themeName}.plymouth \
      --replace-fail '@theme-folder@' "$themeFolder" \
      --replace-fail '@theme-name@' '${themeName}'

    runHook postInstall
  '';
}
