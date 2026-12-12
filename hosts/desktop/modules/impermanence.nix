{ ... }:

{
  boot.initrd.supportedFilesystems = [ "btrfs" ];

  boot.initrd.systemd.services.rollback = {
    description = "Roll back btrfs @root and @home subvolumes";
    wantedBy = [ "initrd.target" ];
    requires = [ "dev-mapper-root.device" ];
    after = [ "dev-mapper-root.device" "systemd-cryptsetup@root.service" ];
    before = [ "sysroot.mount" ];
    unitConfig.DefaultDependencies = "no";
    serviceConfig.Type = "oneshot";
    script = ''
      mkdir -p /btrfs_tmp
      mount -t btrfs -o subvol=/ /dev/mapper/root /btrfs_tmp

      for sub in root home; do
        if [ -e "/btrfs_tmp/@$sub" ]; then
          mkdir -p "/btrfs_tmp/old_roots/$sub"
          timestamp=$(date --date="@$(stat -c %Y "/btrfs_tmp/@$sub")" "+%Y-%m-%d_%H:%M:%S")
          mv "/btrfs_tmp/@$sub" "/btrfs_tmp/old_roots/$sub/$timestamp"
        fi
        btrfs subvolume create "/btrfs_tmp/@$sub"
      done

      delete_subvolume_recursively() {
        IFS=$'\n'
        for i in $(btrfs subvolume list -o "$1" | cut -f 9- -d ' '); do
          delete_subvolume_recursively "/btrfs_tmp/$i"
        done
        btrfs subvolume delete "$1"
      }

      for snap in /btrfs_tmp/old_roots/*/*; do
        [ -e "$snap" ] || continue
        if [ $(( $(date +%s) - $(stat -c %Y "$snap") )) -gt $(( 7 * 24 * 60 * 60 )) ]; then
          delete_subvolume_recursively "$snap"
        fi
      done

      umount /btrfs_tmp
    '';
  };

  security.sudo.extraConfig = ''
    Defaults lecture = never
  '';

  environment.persistence."/persist" = {
    hideMounts = true;
    directories = [
      "/etc/nixos"
      "/var/lib/nixos"
      "/var/lib/systemd"
      "/var/lib/sops-nix"
      "/var/lib/sbctl"

      "/etc/NetworkManager/system-connections"
      "/var/lib/NetworkManager"
      "/var/lib/tailscale"
      "/etc/mullvad-vpn"
      "/var/cache/mullvad-vpn"
      "/var/lib/bluetooth"

      "/var/lib/docker"
      "/var/lib/libvirt"

      "/var/lib/flatpak"

      {
        directory = "/var/lib/private";
        mode = "0700";
      }
      "/etc/lact"
    ];
    files = [
      "/etc/machine-id"
      "/etc/ssh/ssh_host_mldsa44_ed25519_key"
      "/etc/ssh/ssh_host_mldsa44_ed25519_key.pub"
    ];
    
    users.liam = {
      directories = [
        "persistent"
        ".aider"
        ".claude"
        ".config"
        ".docker"
        ".kube"
        ".local"
        ".mozilla"
        ".nix-defexpr"
        ".ssh"
        ".steam"
        ".talos"
        ".var"
        ".vscode-oss"
        ".vscode-oss-shared"
      ];
      files = [
        ".bash_history"
        ".claude.json"
        ".nix-profile"
        ".steampath"
      ];
    };
  };
}
