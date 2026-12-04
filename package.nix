{ stdenvNoCC }:
stdenvNoCC.mkDerivation {
  pname = "custom-plymouth-theme";
  version = "0.1.0";
  src = ./src;

  dontBuild = true;

  installPhase = let
    nome-do-tema = "custom";
  in ''
    runHook preInstall
    themes=$out/share/plymouth/themes
    themeName=${nome-do-tema}
    themeFolder=$themes/$themeName
    mkdir -p $themes
    cp -r custom $themeFolder
    mv $themeFolder/custom.plymouth $themeFolder/$themeName.plymouth || true
    substituteInPlace $themeFolder/$themeName.plymouth \
      --replace-fail '@theme-folder@' "$themeFolder" \
      --replace-fail '@theme-name@' "$themeName"
    runHook postInstall
  '';
}
