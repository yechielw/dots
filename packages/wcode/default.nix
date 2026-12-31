{
  lib,
  stdenvNoCC,
  fetchurl,
  requireFile,
  makeWrapper,
  nodejs_24,
}:

let
  # Runtime dependencies not bundled into dist/: highlight.js is loaded with
  # require(), and pi-tui is a peer dependency, so both are resolved from
  # node_modules along with pi-tui's own dependencies.
  npmDeps = {
    "highlight.js" = {
      version = "11.11.1";
      hash = "sha512-Xwwo44whKBVCYoliBQwaPvtd/2tYFkRQtXDWj1nackaV2JPXx3L0+Jvd8/qCJ2p+ML0/XVkJ2q+Mr+UVdpJK5w==";
    };
    "@earendil-works/pi-tui" = {
      version = "1.10.0";
      hash = "sha512-EGXnXCExtIJ8Zl0VjSyeFz64rJ7Zu4Myheknr53R2AsfcPOrnoKbC1NlrNFK5H92B8S9SInXbOQVCMOWcsPIdg==";
    };
    "get-east-asian-width" = {
      version = "1.6.0";
      hash = "sha512-QRbvDIbx6YklUe6RxeTeleMR0yv3cYH6PsPZHcnVn7xv7zO1BHN8r0XETu8n6Ye3Q+ahtSarc3WgtNWmehIBfA==";
    };
    "marked" = {
      version = "18.0.11";
      hash = "sha512-HnslJfsZkRPBDJRHvVtAaWlZHEpSu7u8LgQuJCELjRKuWR+hpq4A7sLq3p8HaI9ypVoXDXxV34CsQJEe1+J5Aw==";
    };
    "marked-cjk-friendly" = {
      version = "0.1.2";
      hash = "sha512-GUj8HjiEbur9yhgUo52FBgKizggF1QtT6gVdrYdWW6ZB4lVVjgS3EyyXPyfyRD0V4ghGRPlO7MO80rgSWbm0eA==";
    };
  };

  fetchNpm =
    name:
    { version, hash }:
    fetchurl {
      url = "https://registry.npmjs.org/${name}/-/${baseNameOf name}-${version}.tgz";
      inherit hash;
    };
in
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "wcode";
  version = "1.0.2415";
  __structuredAttrs = true;

  # Not publicly downloadable; add it to the store first with
  #   nix-prefetch-url file://$PWD/wonderful-code-wcode-1.0.2415.tgz
  src = requireFile {
    name = "wonderful-code-wcode-${finalAttrs.version}.tgz";
    url = "https://wonderful.ai";
    hash = "sha256-Ze7YK8fX7I9hIJRiol4EewCWHPrSTt1pdoQDuqVG5l0=";
  };

  nativeBuildInputs = [ makeWrapper ];

  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall

    pkgDir=$out/lib/node_modules/@wonderful-code/wcode
    mkdir -p $pkgDir
    cp -r dist package.json README.md $pkgDir/

    ${lib.concatStrings (
      lib.mapAttrsToList (name: dep: ''
        mkdir -p $pkgDir/node_modules/${name}
        tar -xzf ${fetchNpm name dep} --strip-components=1 \
          -C $pkgDir/node_modules/${name}
      '') npmDeps
    )}

    makeWrapper ${lib.getExe nodejs_24} $out/bin/wcode \
      --add-flags $pkgDir/dist/bin.mjs

    runHook postInstall
  '';

  meta = {
    description = "Wonderful Code's terminal client";
    homepage = "https://wonderful.ai";
    license = lib.licenses.unfree;
    maintainers = with lib.maintainers; [ ];
    mainProgram = "wcode";
  };
})
