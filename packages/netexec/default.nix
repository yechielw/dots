{ netexec, python313 }:

(netexec.override { python312 = python313; }).overrideAttrs (old: {
  # The pinned Impacket lacks signing and the mutable CBT probe API.
  postPatch = (old.postPatch or "") + ''
    substituteInPlace nxc/protocols/ldap.py \
      --replace-fail 'dstIp=self.host, signing=False' 'dstIp=self.host' \
      --replace-fail 'dstIp=self.host, signing=self.auth_choice != "simple"' 'dstIp=self.host' \
      --replace-fail 'self.check_ldaps_cbt()' 'self.cbt_status = "Unknown"'
  '';
})
