{ lib, stdenv, fetchurl, autoPatchelfHook, qt6, libglvnd, desktop-file-utils }:

stdenv.mkDerivation (finalAttrs: {
  pname = "7zip-qt";
  version = "26.01";
  src = fetchurl {
    url = "https://github.com/MSteam/7zip-qt/releases/download/v${finalAttrs.version}-qt/7zip-qt-${finalAttrs.version}-linux-x86_64.tar.gz";
    hash = "sha256-BGah8+7OHs0/Uui/I/czYgqv1SIkoV9FC8O4n7G190Y=";
  };

  nativeBuildInputs = [ autoPatchelfHook qt6.wrapQtAppsHook desktop-file-utils ];
  buildInputs = [ qt6.qtbase qt6.qtwayland libglvnd stdenv.cc.cc.lib ];
  dontWrapQtApps = true;

  installPhase = ''
    runHook preInstall
    # 語系與輔助程式必須放在執行檔旁。
    appDir="$out/libexec/7zip-qt"
    install -Dm755 -t "$appDir" 7zqt_fm 7zqt 7zz
    cp -r Lang "$appDir/"
    install -Dm644 LICENSE.txt "$out/share/doc/7zip-qt/LICENSE.txt"
    mkdir -p "$out/bin"
    for app in 7zqt_fm 7zqt; do
      makeQtWrapper "$appDir/$app" "$out/bin/$app"
    done
    install -Dm644 7zip-qt.png "$out/share/icons/hicolor/48x48/apps/7zip-qt.png"
    desktop="$out/share/applications/7zip-qt.desktop"
    install -Dm644 7zip-qt.desktop "$desktop"
    substituteInPlace "$desktop" --replace-fail '@EXEC@' "$out/bin/7zqt_fm"
    desktop-file-edit --add-mime-type=application/x-bzip2-compressed-tar \
      --add-mime-type=application/x-zstd-compressed-tar "$desktop"
    runHook postInstall
  '';

  meta = {
    description = "Linux Qt port of the 7-Zip File Manager";
    homepage = "https://github.com/MSteam/7zip-qt";
    mainProgram = "7zqt_fm";
    platforms = [ "x86_64-linux" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    license = with lib.licenses; [ lgpl21Plus bsd2 bsd3 publicDomain unfreeRedistributable ];
  };
})
