{
  lib,
  stdenvNoCC,
  fetchurl,
}:

let
  platform = stdenvNoCC.hostPlatform;
  assets = {
    x86_64-linux = {
      arch = "amd64";
      hash = "sha256-TRXCnjVWHc/5dt/lRESJRzO66Hc0Zr0yjo3Bpwt2FO4=";
    };
    aarch64-linux = {
      arch = "arm64";
      hash = "sha256-w1ommLtM4N41bP1ORKu2mxmSmmh1q5/FS/d5MLA6zh8=";
    };
  };
  asset = assets.${platform.system} or (throw "Unsupported system for Gopeed Web: ${platform.system}");
in
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "gopeed-web";
  version = "2.0.0-sabitm.2";

  src = fetchurl {
    url = "https://github.com/sabitm/gopeed/releases/download/v${finalAttrs.version}/gopeed-server-v${finalAttrs.version}-linux-${asset.arch}.tar.gz";
    inherit (asset) hash;
  };

  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall
    install -Dm755 gopeed "$out/bin/gopeed-web"
    runHook postInstall
  '';

  meta = {
    description = "Headless Gopeed download server with a web interface";
    homepage = "https://gopeed.com";
    license = lib.licenses.gpl3Plus;
    platforms = builtins.attrNames assets;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    mainProgram = "gopeed-web";
  };
})
