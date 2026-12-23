{
  pkgs,
  ...
}:
{
  programs.wireshark.enable = true;

  environment.systemPackages = with pkgs; [
    # vm
    yechiel.ast-cli
    badsecrets
    android-tools
    nuclei
    trufflehog
    #buprp.pro
    jython
    #python3Packages.bloodhound-py
    metasploit
    caido-cli
    yechiel.netexec
    seclists
    (pkgs.wordlists.override {
      lists = with pkgs; [
        rockyou
        seclists
      ];
    })
    feroxbuster
    nmap
    termshark
    wireshark
    #android-studio
    apktool
    frida-tools
    netcat
    sqlmap
    hashcat
    jadx
    httpx
    amass
    (pkgs.androidenv.composeAndroidPackages { }).androidsdk
  ];

  #environment.etc."usr/share/seclists".source = "${pkgs.seclists}/share/wordlists/seclists";
}
