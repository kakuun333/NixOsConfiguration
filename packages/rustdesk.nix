{
  lib, stdenv, fetchurl, dpkg, autoPatchelfHook, wrapGAppsHook3, makeWrapper,
  gtk3, libepoxy, libpulseaudio, libxtst, libxcb, libxkbcommon, libdrm,
  libva, xdotool, pam, pipewire, gst_all_1, addDriverRunpath, xdg-user-dirs,
  libglvnd, libayatana-appindicator,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "rustdesk";
  version = "1.5.5";

  src = fetchurl {
    url = "https://github.com/rustdesk/rustdesk/releases/download/${finalAttrs.version}/rustdesk-${finalAttrs.version}-x86_64.deb";
    hash = "sha256-NRrYThAELgYRcCh+9TMsn9jSyKQVlkQeof77xFL08m8=";
  };

  nativeBuildInputs = [ dpkg autoPatchelfHook wrapGAppsHook3 makeWrapper ];
  buildInputs = [
    stdenv.cc.cc.lib gtk3 libepoxy libpulseaudio libxtst libxcb libxkbcommon
    libdrm pipewire gst_all_1.gstreamer gst_all_1.gst-plugins-base
  ];
  # RustDesk also loads the capture and input libraries at runtime via dlopen.
  appendRunpaths = [
    "${placeholder "out"}/lib/rustdesk"
    "${lib.getLib libva}/lib"
    "${lib.getLib xdotool}/lib"
    "${lib.getLib pam}/lib"
    "${lib.getLib pipewire}/lib"
    "${lib.getLib libglvnd}/lib"
    "${lib.getLib libayatana-appindicator}/lib"
    "${addDriverRunpath.driverLink}/lib"
  ];

  dontUnpack = true;
  dontWrapGApps = true;
  installPhase = ''
    runHook preInstall
    dpkg-deb -x "$src" .
    # Keep the Dart AOT snapshot byte-for-byte intact through ELF fixups.
    mv usr/share/rustdesk/lib/libapp.so libapp.so
    mkdir -p "$out/bin"
    mv usr/share usr/lib "$out/"
    runHook postInstall
  '';
  postPhases = [ "installDartSnapshotPhase" ];
  installDartSnapshotPhase = ''
    install -m 0444 libapp.so "$out/share/rustdesk/lib/libapp.so"
  '';
  preFixup = ''
    makeWrapper "$out/share/rustdesk/rustdesk" "$out/bin/rustdesk" \
      "''${gappsWrapperArgs[@]}" \
      --prefix PATH : "${lib.makeBinPath [ xdg-user-dirs ]}"
  '';

  meta = {
    description = "RustDesk remote desktop client and host";
    homepage = "https://rustdesk.com";
    license = lib.licenses.agpl3Only;
    mainProgram = "rustdesk";
    platforms = [ "x86_64-linux" ];
  };
})
