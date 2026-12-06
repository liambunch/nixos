{ config, ... }:

{
  networking.networkmanager.enable = true;

  # Contains LN1_PSK=<password>
  sops.secrets.wifi-env = { };

  networking.networkmanager.ensureProfiles = {
    environmentFiles = [ config.sops.secrets.wifi-env.path ];

    profiles.LN1 = {
      connection = {
        id = "LN1";
        type = "wifi";
      };
      wifi = {
        mode = "infrastructure";
        ssid = "LN1";
      };
      wifi-security = {
        key-mgmt = "wpa-psk";
        psk = "$LN1_PSK";
      };
      ipv4.method = "auto";
      ipv6.method = "auto";
    };
  };
}
