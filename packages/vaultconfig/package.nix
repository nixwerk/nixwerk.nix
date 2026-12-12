{
  lib,
  fetchPypi,
  python3Packages,
}:

python3Packages.buildPythonApplication rec {
  pname = "vaultconfig";
  version = "0.4.3";
  pyproject = true;

  src = fetchPypi {
    inherit pname version;
    hash = "sha256-YYfS9kxB+JdlPWCCkVVsRNkvzoZ0Ml9h9IUfa766u7U=";
  };

  nativeBuildInputs = with python3Packages; [
    setuptools
    setuptools-scm
    wheel
  ];

  propagatedBuildInputs = with python3Packages; [
    click
    rich
    cryptography
    pynacl
    tomli-w
    pydantic
  ];

  pythonImportsCheck = [ "vaultconfig" ];

  doInstallCheck = true;
  installCheckPhase = ''
    runHook preInstallCheck
    $out/bin/vaultconfig --help > /dev/null
    runHook postInstallCheck
  '';

  passthru.category = "Utilities";

  meta = with lib; {
    description = "Secure configuration management library with encryption support for Python";
    homepage = "https://github.com/holgern/vaultconfig";
    changelog = "https://github.com/holgern/vaultconfig/releases/tag/v${version}";
    license = licenses.mit;
    sourceProvenance = with sourceTypes; [ fromSource ];
    mainProgram = "vaultconfig";
    platforms = platforms.unix;
  };
}
