{ config, ... }:

let
  cifsOptions = [
    "x-systemd.automount"
    "noauto"
    "x-systemd.idle-timeout=60"
    "x-systemd.device-timeout=5s"
    "x-systemd.mount-timeout=5s"

    "credentials=${config.sops.secrets.smb-credentials.path}"

    "uid=1000"
    "gid=100"
  ];
in
{
  # Contains:
  #   username=<user>
  #   password=<password>
  sops.secrets.smb-credentials = { };

  fileSystems."/mnt/unas/personal" = {
    device = "//10.64.0.4/Personal-Drive";
    fsType = "cifs";
    options = cifsOptions;
  };

  fileSystems."/mnt/unas/media" = {
    device = "//10.64.0.4/Media";
    fsType = "cifs";
    options = cifsOptions;
  };

  fileSystems."/mnt/unas/tmp" = {
    device = "//10.64.0.4/tmp";
    fsType = "cifs";
    options = cifsOptions;
  };
}
