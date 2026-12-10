{
  lib,
  fetchurl,
  stdenv,
  makeWrapper,
  pinentry-tty,
}:

let
  hashes = {
    x86_64-linux = "sha256-qdmqy0qK+Ok7flODOnvkKScLnPi4e9mt54CX6wXSMwc=";
    aarch64-linux = "sha256-zEZpDECcTZKxFSuO0M4NiLgQjH7Ses6Tny2HshbqSsg=";
  };
  platform = stdenv.hostPlatform;
in
stdenv.mkDerivation (finalAttrs: {
  pname = "rbw";
  version = "1.20.0";

  src = fetchurl {
    url = "https://github.com/TimotheFCN/rbw-ng/releases/download/${finalAttrs.version}/rbw-ng-${finalAttrs.version}-${platform.parsed.cpu.name}-unknown-linux-musl.tar.gz";
    hash = hashes.${platform.system} or (throw "Unsupported system for rbw: ${platform.system}");
  };

  nativeBuildInputs = [ makeWrapper ];
  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall
    install -Dm755 rbw $out/bin/rbw
    install -Dm755 rbw-agent $out/bin/rbw-agent
    install -Dm644 completion/bash $out/share/bash-completion/completions/rbw
    install -Dm644 completion/fish $out/share/fish/vendor_completions.d/rbw.fish
    install -Dm644 completion/zsh $out/share/zsh/site-functions/_rbw
    wrapProgram $out/bin/rbw --prefix PATH : ${lib.makeBinPath [ pinentry-tty ]}
    runHook postInstall
  '';

  meta = {
    description = "Unofficial Bitwarden and Vaultwarden CLI";
    homepage = "https://github.com/TimotheFCN/rbw-ng";
    license = lib.licenses.mit;
    platforms = builtins.attrNames hashes;
    maintainers = [ "sabitm" ];
    mainProgram = "rbw";
  };
})
