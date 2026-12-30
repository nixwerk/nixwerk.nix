{
  lib,
  stdenvNoCC,
  fetchurl,
  autoPatchelfHook,
}:
let
  version = "0.0.28";
  sources = {
    x86_64-linux = {
      arch = "x86_64";
      hash = "sha256-ZyL0jsBAcBdZXAU5aCB3EyOFYHcQ8WV+N2aISmSDNls=";
    };
    aarch64-linux = {
      arch = "arm64";
      hash = "sha256-ZXYQ82osCwQUimUfLxMI9Y7zBOEfKZGkt+CtIgfbG84=";
    };
  };
  source = sources.${stdenvNoCC.hostPlatform.system};
in
stdenvNoCC.mkDerivation {
  pname = "blood";
  inherit version;

  src = fetchurl {
    url = "https://github.com/anomalyco/blood/releases/download/v${version}/blood-${version}-linux-${source.arch}.tar.gz";
    inherit (source) hash;
  };

  nativeBuildInputs = [ autoPatchelfHook ];
  dontUnpack = true;
  dontStrip = true;
  dontPatchELF = true;
  dontAutoPatchelf = true;

  installPhase = ''
    runHook preInstall
    mkdir -p "$out/libexec/blood" "$out/bin"
    tar -xzf "$src" -C "$out/libexec/blood"
    autoPatchelf "$out/libexec/blood/blood" "$out/libexec/blood/blood-dev"
    ln -s "$out/libexec/blood/blood" "$out/bin/blood"
    ln -s "$out/libexec/blood/blood-dev" "$out/bin/blood-dev"
    runHook postInstall
  '';

  passthru.category = "Utilities";

  meta = with lib; {
    description = "Blood programming language compiler";
    homepage = "https://blood-lang.org";
    changelog = "https://github.com/anomalyco/blood/releases/tag/v${version}";
    license = licenses.mit;
    sourceProvenance = with sourceTypes; [ binaryNativeCode ];
    platforms = builtins.attrNames sources;
    mainProgram = "blood";
  };
}
