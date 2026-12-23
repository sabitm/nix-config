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
      hash = "sha256-kzviiYGCNc6vl4UesWkP6rzoq6bArRT3UUhznkie4Lg=";
    };
    aarch64-linux = {
      arch = "arm64";
      hash = "sha256-3ylnj2nX6h64jQvtje3QLI9Y9yhBZohB+YJ2Z9HC7qw=";
    };
  };
  asset = assets.${platform.system} or (throw "Unsupported system for Gopeed Web: ${platform.system}");
in
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "gopeed-web";
  version = "2.0.0-sabitm.3";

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
