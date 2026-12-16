{
  pkgs,
  inputs,
  ...
}:
{
  imports = [
    inputs.omniflake.pinned.lanzaboote.nixosModules.lanzaboote
    inputs.omniflake.pinned.nyx.nixosModules.default
  ];

  boot = {
    loader = {
      systemd-boot.enable = false;
      efi.canTouchEfiVariables = true;
    };
    # plymouth.enable = true;
    #    plymouth.themePackages = [ (pkgs.catppuccin-plymouth.override { variant = "mocha"; }) ];
    # plymouth.theme = "catppuccin-mocha";

    # Secure Boot-enabled systemd-boot replacement.
    lanzaboote = {
      enable = true;
      configurationLimit = 4;
      pkiBundle = "/var/lib/sbctl";
      autoGenerateKeys.enable = true;
      autoEnrollKeys = {
        enable = true;
        # autoReboot = true;
      };
      measuredBoot = {
        enable = true;
        pcrs = [
          0
          4
          7
        ];
      };
    };

    kernelPackages = pkgs.linuxPackages_cachyos;
    # kernelPackages = pkgs.linuxPackages_zen;
  };
  services.bootvine.enable = true;
}
