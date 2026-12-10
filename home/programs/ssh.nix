{
  config,
  lib,
  pkgs,
  ...
}:
lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    settings."*" = {
      ForwardAgent = false;
      AddKeysToAgent = "no";
      Compression = false;
      ServerAliveInterval = 60;
      ServerAliveCountMax = 3;
      HashKnownHosts = true;
      KexAlgorithms = "^mlkem768x25519-sha256,sntrup761x25519-sha512,sntrup761x25519-sha512@openssh.com";
      UserKnownHostsFile = "~/.ssh/known_hosts_pinned ~/.ssh/known_hosts";
      ControlMaster = "no";
      ControlPersist = "no";
      IdentityAgent = "\"${config.home.homeDirectory}/Library/Group Containers/2BUA8C4S2C.com.1password/t/agent.sock\"";
    };
    settings."github.com" = {
      HostName = "github.com";
      User = "git";
    };
    settings."intersect" = {
      HostName = "intersect";
      User = "jackson";
      Port = 22;
      IdentityFile = "~/.ssh/intersect.pub";
      IdentitiesOnly = true;
      ForwardAgent = false;
    };
  };

  # Listing keys here replaces 1Password's default (Personal vault only), so every key the agent should serve must be named.
  home.file.".config/1Password/ssh/agent.toml".text = ''
    [[ssh-keys]]
    item = "GitHub SSH Key"

    [[ssh-keys]]
    item = "Intersect SSH Key"
  '';

  home.file.".ssh/known_hosts_pinned".text = ''
    github.com ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOMqqnkVzrm0SdG6UOoqKLsabgH5C9okWi0dh2l9GKJl
    github.com ecdsa-sha2-nistp256 AAAAE2VjZHNhLXNoYTItbmlzdHAyNTYAAAAIbmlzdHAyNTYAAABBBEmKSENjQEezOmxkZMy7opKgwFB9nkt5YRrYMjNuG5N87uRgg6CLrbo5wAdT/y6v0mKV0U2w0WZ2YB/++Tpockg=
    intersect ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOqMA4EGQjwouQRV8jsej6Duw35PCkb4dv6qZH4RoTJG
  '';

  home.file.".ssh/intersect.pub".text = ''
    ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJ/YY33gy1VKT1WV192IycMRCuQZLnumqFqtVt0TpyIl Intersect SSH Key
  '';
}
