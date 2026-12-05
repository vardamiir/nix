{
  pkgs,
  user,
  ...
}: {
  nix.enable = false;
  nixpkgs.config.allowUnfree = true;
  nixpkgs.hostPlatform = "aarch64-darwin";
  system.primaryUser = user;
  users.users.${user} = {
    home = "/Users/${user}";
    shell = pkgs.fish;
  };
  programs.fish.enable = true;
  environment.shells = [pkgs.fish];

  launchd.user.envVariables.PATH = "/etc/profiles/per-user/${user}/bin:/run/current-system/sw/bin:/usr/bin:/bin:/usr/sbin:/sbin";
  launchd.user.envVariables.NODE_EXTRA_CA_CERTS = "/etc/ssl/certs/ca-certificates.crt";

  security.pam.services.sudo_local = {
    touchIdAuth = true;
    reattach = true;
  };

  environment.etc."nix/nix.custom.conf" = {
    text = ''
      use-xdg-base-directories = true
    '';
    knownSha256Hashes = ["3bd68ef979a42070a44f8d82c205cfd8e8cca425d91253ec2c10a88179bb34aa"];
  };

  system.activationScripts.postActivation.text = ''
    mkdir -p /nix/.fseventsd
    touch /nix/.fseventsd/ignore
    rm -f /nix/.fseventsd/no_log
  '';

  system.stateVersion = 6;
}
