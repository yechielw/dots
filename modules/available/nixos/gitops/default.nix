_: {
  system.autoUpgrade = {
    enable = true;
    flake = "github:yechielw/dots";
    dates = "*:0/5";
    persistent = true;
  };
}
