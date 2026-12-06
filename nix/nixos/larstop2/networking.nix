{ pkgs, ... }:
{
  networking.hostName = "larstop2"; # Define your hostname.
  # networking.useDHCP = false;
  # networking.interfaces.enp57s0f1.useDHCP = true;
  # networking.interfaces.wlp58s0.useDHCP = true;

  persist.directories = [
    "/etc/NetworkManager/system-connections"
  ];
  networking.wireguard.enable = true;

  # networking.hosts = {
  #   "192.168.122.76" = [
  #     "www.ister.local"
  #     "auth.ister.local"
  #     "forum.ister.local"
  #     "ister.local"
  #   ];
  # };
  # security.pki.certificateFiles = [ ../../../minica.pem ];

  # Or disable the firewall altogether.
  # networking.firewall.enable = false;
}
