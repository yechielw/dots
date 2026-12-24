{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
{
  imports = [ inputs.omniflake.flakes.agenix.homeManagerModules.default ];

  age = {
    # rage supports graphical PIN entry when run by systemd without a terminal.
    package = pkgs.writeShellApplication {
      name = "age-yubikey";
      runtimeInputs = [
        pkgs.age-plugin-yubikey
        pkgs.pinentry-gnome3
      ];
      text = ''
        # agenix sets 0377, which makes rage's plugin directory inaccessible.
        umask 077
        exec ${lib.getExe pkgs.rage} "$@"
      '';
    };
    identityPaths = [ "${config.xdg.configHome}/age/secret-test-yubikey.identity" ];
    secrets.secret-test = {
      file = ./secret-test.age;
      path = "${config.xdg.configHome}/secret-test";
      mode = "0600";
    };
  };

  systemd.user.services.agenix.Install.WantedBy = lib.mkForce [ "graphical-session.target" ];
}
