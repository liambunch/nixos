{ ... }:

{
  imports = [
    ./boot.nix
    ./networking.nix
    ./locale.nix
    ./desktop.nix
    ./audio.nix
    ./bluetooth.nix
    ./services.nix
    ./flatpak.nix
    ./sops.nix
    ./smb.nix
    ./ssh.nix
    ./tailscale.nix
    ./users.nix
    ./nix-ld.nix
    ./nix.nix
  ];
}
