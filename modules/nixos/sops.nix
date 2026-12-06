{ ... }:

{
  sops = {
    defaultSopsFile = ../../secrets/secrets.yaml;

    # Host decryption key (age). Not in the repo — must exist on the machine.
    age.keyFile = "/var/lib/sops-nix/key.txt";
  };
}
