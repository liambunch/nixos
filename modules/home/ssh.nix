{ ... }:

{
  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;   # silences the third warning
    settings = {
      "github.com" = {
        IdentityFile = "~/.ssh/id_ecdsa_p384";
        IdentitiesOnly = "yes";
      };
      "*" = {
        IdentityFile = [ "~/.ssh/id_mldsa44_ed25519" "~/.ssh/id_ecdsa_p384" ];
        IdentitiesOnly = "yes";
        KexAlgorithms = "mlkem768x25519-sha256,sntrup761x25519-sha512";
        HostKeyAlgorithms = "^ssh-mldsa44-ed25519";
      };
    };
  };
}