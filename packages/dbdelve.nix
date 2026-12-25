{
  lib,
  stdenv,
  fetchurl,
  addDriverRunpath,
  autoPatchelfHook,
  dbus,
  fontconfig,
  freetype,
  libglvnd,
  libx11,
  libxcb,
  libxkbcommon,
  unixodbc,
  vulkan-loader,
  wayland,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "dbdelve";
  version = "0.9.0";

  src = fetchurl {
    url = "https://github.com/ShayanAbbas1/dbdelve/releases/download/v${finalAttrs.version}/dbdelve-${finalAttrs.version}-linux-x86_64.tar.gz";
    hash = "sha256-npDawozGlQCUJgcWlWLoNNdjCB9qiAaFAjqZaz9szqQ=";
  };

  nativeBuildInputs = [
    addDriverRunpath
    autoPatchelfHook
  ];

  buildInputs = [
    libxcb
    libxkbcommon
    stdenv.cc.cc.lib
    unixodbc
  ];

  dontConfigure = true;
  dontBuild = true;
  dontAutoPatchelf = true;

  installPhase = ''
    runHook preInstall

    install -Dm755 dbdelve "$out/libexec/dbdelve/dbdelve"
    # DBDelve looks for plugins next to the resolved executable.
    cp -r plugins "$out/libexec/dbdelve/"
    mkdir -p "$out/bin"
    ln -s ../libexec/dbdelve/dbdelve "$out/bin/dbdelve"

    install -Dm644 dbdelve.desktop "$out/share/applications/dbdelve.desktop"
    substituteInPlace "$out/share/applications/dbdelve.desktop" \
      --replace-fail 'Exec=dbdelve ' "Exec=$out/bin/dbdelve "
    for size in 16 32 64 128 256 512; do
      install -Dm644 "icons/dbdelve-$size.png" \
        "$out/share/icons/hicolor/''${size}x''${size}/apps/dbdelve.png"
    done

    install -Dm644 LICENSE NOTICES.md -t "$out/share/doc/dbdelve"
    cp -r licenses "$out/share/doc/dbdelve/"

    runHook postInstall
  '';

  postFixup = ''
    autoPatchelf "$out"

    # Add libraries loaded at runtime after autoPatchelf sets the search path.
    patchelf --add-rpath '${lib.makeLibraryPath [
      dbus
      fontconfig
      freetype
      libglvnd
      libx11
      vulkan-loader
      wayland
    ]}' "$out/libexec/dbdelve/dbdelve"
    addDriverRunpath "$out/libexec/dbdelve/dbdelve"
  '';

  meta = {
    description = "Fast, native, multi-engine database client";
    homepage = "https://github.com/ShayanAbbas1/dbdelve";
    license = lib.licenses.gpl3Only;
    platforms = [ "x86_64-linux" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    mainProgram = "dbdelve";
  };
})
