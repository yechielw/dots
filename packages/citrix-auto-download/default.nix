{
  cacert,
  citrix-workspace,
  curl,
  htmlq,
  stdenvNoCC,
}:

let
  upstreamSrc = citrix-workspace.src;
  inherit (citrix-workspace.meta) homepage;

  src = stdenvNoCC.mkDerivation {
    inherit (upstreamSrc)
      name
      outputHash
      outputHashAlgo
      outputHashMode
      ;

    nativeBuildInputs = [
      curl
      htmlq
    ];

    dontUnpack = true;

    buildCommand = ''
      set -o pipefail
      downloadUrl="$(${curl}/bin/curl \
        --cacert ${cacert}/etc/ssl/certs/ca-bundle.crt \
        --fail \
        --location \
        --silent \
        --show-error \
        "${homepage}" \
        | ${htmlq}/bin/htmlq -a rel 'a.ctx-dl-link[rel*="/${upstreamSrc.name}?"]')"

      case "$downloadUrl" in
        //downloads.citrix.com/*/${upstreamSrc.name}\?*) ;;
        *)
          echo "Could not find ${upstreamSrc.name} on ${homepage}" >&2
          exit 1
          ;;
      esac

      ${curl}/bin/curl \
        --cacert ${cacert}/etc/ssl/certs/ca-bundle.crt \
        --fail \
        --location \
        --retry 3 \
        --show-error \
        "https:$downloadUrl" \
        --output "$out"
    '';
  };
in
citrix-workspace.overrideAttrs (_: {
  inherit src;
})
