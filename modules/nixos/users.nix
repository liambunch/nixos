{ config, ... }:

{
  users.mutableUsers = false;

  users.users."liam" = {
    isNormalUser = true;
    description = "Liam Bunch";
    extraGroups = [ "networkmanager" "wheel" ];
    hashedPasswordFile = config.sops.secrets.liam-password.path;
  };

  sops.secrets.liam-password.neededForUsers = true;
  users.users.root.hashedPassword = "!";

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "backup";
  };
}
