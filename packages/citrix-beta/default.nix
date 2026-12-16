{
  callPackage,
  citrix-workspace,
  lib,
  python3,
  requireFile,
  writeShellScript,
}:

let
  inherit (lib.importJSON ./release.json) version hash;
  updatePython = python3.withPackages (ps: [ ps.beautifulsoup4 ]);
  homepage = "https://www.citrix.com/downloads/workspace-app/betas-and-tech-previews/workspace-app-tp-for-linux.html";
in
callPackage ../citrix-auto-download {
  citrix-workspace = citrix-workspace.overrideAttrs (previousAttrs: {
    pname = "citrix-workspace-beta";
    inherit version;

    src = requireFile {
      name = "linuxx64-${version}.tar.gz";
      url = homepage;
      inherit hash;
    };

    postInstall = (previousAttrs.postInstall or "") + ''
      # Citrix ships the OpenCV 5 libraries without their .so.500 links.
      opencvDir="$out/opt/citrix-icaclient/lib/third_party"
      for component in core flann geometry imgcodecs imgproc; do
        ln -s "libopencv_$component.so.5.0.0" "$opencvDir/libopencv_$component.so.500"
      done
    '';

    passthru = (previousAttrs.passthru or { }) // {
      updateScript = writeShellScript "update-citrix-beta" ''
        exec ${lib.getExe updatePython} ${./update.py} \
          ${lib.escapeShellArg homepage} packages/citrix-beta/release.json
      '';
    };

    meta = previousAttrs.meta // {
      inherit homepage;
      description = "Citrix Workspace Technology Preview";
    };
  });
}
