{ ... }:

{
  disko.devices.disk.main = {
    type = "disk";
    device = "/dev/disk/by-id/nvme-CT2000E100SSD8_2531EAED4303";
    content = {
      type = "gpt";
      partitions = {
        ESP = {
          size = "1G";
          type = "EF00";
          content = {
            type = "filesystem";
            format = "vfat";
            mountpoint = "/boot";
            mountOptions = [ "umask=0077" ];
          };
        };
        luks = {
          size = "100%";
          content = {
            type = "luks";
            name = "root";
            settings = {
              allowDiscards = true;
              crypttabExtraOpts = [ "tpm2-device=auto" ];
            };
            content = {
              type = "btrfs";
              extraArgs = [ "-f" ];
              subvolumes =
                let
                  opts = [ "compress=zstd" "noatime" ];
                in
                {
                  "@root" = { mountpoint = "/"; mountOptions = opts; };
                  "@home" = { mountpoint = "/home"; mountOptions = opts; };
                  "@nix" = { mountpoint = "/nix"; mountOptions = opts; };
                  "@persist" = { mountpoint = "/persist"; mountOptions = opts; };
                  "@log" = { mountpoint = "/var/log"; mountOptions = opts; };
                };
            };
          };
        };
      };
    };
  };

  fileSystems."/home".neededForBoot = true;
  fileSystems."/persist".neededForBoot = true;
  fileSystems."/var/log".neededForBoot = true;
}
