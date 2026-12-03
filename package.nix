{ stdenvNoCC }:
stdenvNoCC.mkDerivation {
  pname = "plymouth-theme-nyancat";
  version = "0.1.0";
  src = ./src;

  dontBuild = true;

  installPhase = ''
    runHook preInstall
    themeDir=$out/share/plymouth/themes/nyancat
    mkdir -p $themeDir
    cp nyancat/*.png nyancat/nyancat.plymouth nyancat/nyancat.script $themeDir/
    substituteInPlace $themeDir/nyancat.plymouth --replace-fail '@out@' "$out"
    runHook postInstall
  '';
}
