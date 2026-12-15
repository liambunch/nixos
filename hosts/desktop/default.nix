{ ... }:

{
  imports = [
    ./hardware-configuration.nix
    ./modules

    ../../modules/nixos
  ];

  #7
  system.stateVersion = "26.05";
}
