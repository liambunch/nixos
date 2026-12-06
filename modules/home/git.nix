{ ... }:

{
  programs.git = {
    enable = true;

    signing = {
      key = "~/.ssh/id_ecdsa_p384.pub";
      signByDefault = true;
    };

    settings = {
      user = {
        name = "Liam Bunch";
        email = "liam@liambunch.com";
      };
      gpg.format = "ssh";
      init.defaultBranch = "main";
      pull.rebase = true;
    };
  };
}
