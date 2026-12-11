{ ... }:

{
  users.users."liam" = {
    extraGroups = [ "docker" "vboxusers" "libvirtd" "render" "video"];
  };

  home-manager.users.liam = import ../home.nix;
}
