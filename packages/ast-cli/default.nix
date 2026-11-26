{
  lib,
  buildGoModule,
  fetchFromGitHub,
  installShellFiles,
  nix-update-script,
}:

buildGoModule rec {
  pname = "ast-cli";
  version = "2.3.72-sevrity-threshold";

  src = fetchFromGitHub {
    owner = "Checkmarx";
    repo = "ast-cli";
    rev = version;
    hash = "sha256-McoNGZm9LIfloGG5uI2Av04Jj2wyPjFKJEOrb4o0bEw=";
  };

  vendorHash = "sha256-HafgjqgzjMgV14DLZZfDj9yiEXmIOGeyodAJA1gGUWA=";

  ldflags = [
    "-s"
    "-w"
    "-X=github.com/checkmarx/ast-cli/internal/params.Version=${version}"
  ];

  # Upstream's tests are not sandbox-safe: they use production polling delays,
  # download the ASCA engine, and compare maps with assert.Equal.
  doCheck = false;

  nativeBuildInputs = [ installShellFiles ];

  postInstall = ''
    mv "$out/bin/cmd" "$out/bin/cx"

    installShellCompletion --cmd cx \
      --bash <("$out/bin/cx" completion bash) \
      --zsh <("$out/bin/cx" completion zsh) \
      --fish <("$out/bin/cx" completion fish)

    mkdir -p "$out/share/powershell"
    "$out/bin/cx" completion powershell \
      > "$out/share/powershell/cx.Completion.ps1"
  '';

  passthru.updateScript = nix-update-script {
    attrPath = "ast-cli";
    extraArgs = [
      "--file"
      "packages/ast-cli/update.nix"
    ];
  };

  meta = {
    description = "A CLI project wrapping application security testing (AST) APIs";
    homepage = "https://github.com/Checkmarx/ast-cli";
    license = lib.licenses.asl20;
    # maintainers = with lib.maintainers; [ ];
    mainProgram = "cx";
  };
}
