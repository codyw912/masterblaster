{
  lib,
  buildGoModule,
  apple-sdk_15,
  stdenv,
  rev ? "unknown",
}:

buildGoModule {
  pname = "masterblaster";
  version = "unstable";

  src = lib.fileset.toSource {
    root = ../.;
    fileset = lib.fileset.unions [
      ../go.mod
      ../go.sum
      ../main.go
      ../cmd
      ../pkg
    ];
  };

  vendorHash = "sha256-eB8BHIWuIqVgweUYaO6pb/dUs6GM5nxv/wJwWiPF0pM=";

  env = {
    # On darwin/arm64, CGO is required for Code-Hex/vz (Apple Virtualization.framework ObjC bindings).
    # On Linux, CGO is disabled upstream (Dagger builds set CGO_ENABLED=0).
    CGO_ENABLED = if stdenv.hostPlatform.isDarwin then "1" else "0";
  };

  # Virtualization.framework requires macOS 15+ SDK for complete API coverage
  buildInputs = lib.optionals stdenv.hostPlatform.isDarwin [
    apple-sdk_15
  ];

  # Only build the root package; .dagger/ has its own module
  subPackages = [ "." ];

  ldflags = [
    "-s"
    "-w"
    "-X" "github.com/papercomputeco/masterblaster/pkg/utils.Version=${rev}"
    "-X" "github.com/papercomputeco/masterblaster/pkg/utils.Sha=${rev}"
    "-X" "github.com/papercomputeco/masterblaster/pkg/utils.Buildtime=nix-build"
  ];

  # Skip tests that require VM/network access
  doCheck = false;

  # Upstream binary is named 'mb' (not 'masterblaster')
  postInstall = ''
    mv $out/bin/masterblaster $out/bin/mb
  '';

  meta = {
    description = "Host-side VM orchestrator for Paper Compute (stereOS + agentd)";
    homepage = "https://github.com/papercomputeco/masterblaster";
    mainProgram = "mb";
  };
}
