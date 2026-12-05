{
  config,
  lib,
  pkgs,
  theme,
  ...
}: let
  c = theme.colors;
in {
  programs.git = {
    enable = true;
    ignores = [".DS_Store"];
    signing = {
      format = "ssh";
      signByDefault = true;
      key = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOUfVjN3hYmmXaDlfw0si0aKKHnjViSW5fQ5KynxVcZC";
      signer = "/Applications/1Password.app/Contents/MacOS/op-ssh-sign";
    };
    settings = {
      user.name = "jackson";
      user.email = "j@jacksonwc.com";

      gpg.ssh.allowedSignersFile = "${config.home.homeDirectory}/.ssh/allowed_signers";

      init.defaultBranch = "main";
      fetch.prune = true;
      push.autoSetupRemote = true;
      pull.rebase = true;

      core.autocrlf = "input";
      merge.conflictstyle = "zdiff3";
      rerere.enabled = true;
      commit.verbose = true;
      diff.algorithm = "histogram";
      diff.colorMoved = "default";

      # Always talk to GitHub over SSH, even for https:// remotes/clones.
      url."git@github.com:".insteadOf = "https://github.com/";
    };
  };

  home.file.".config/nix/.git/hooks/pre-commit".source = pkgs.writeShellScript "pre-commit" ''
    exec ${lib.getExe pkgs.alejandra} --check --quiet .
  '';

  home.file.".ssh/allowed_signers".text = ''
    j@jacksonwc.com namespaces="git" ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOUfVjN3hYmmXaDlfw0si0aKKHnjViSW5fQ5KynxVcZC
    jacksonwc@proton.me namespaces="git" ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOUfVjN3hYmmXaDlfw0si0aKKHnjViSW5fQ5KynxVcZC
  '';

  home.file."Library/Application Support/lazygit/config.yml".text = ''
    gui:
      theme:
        activeBorderColor: ['${c.border_highlight}', bold]
        inactiveBorderColor: ['${c.comment}']
        searchingActiveBorderColor: ['${c.accent}', bold]
        optionsTextColor: ['${c.accent}']
        selectedLineBgColor: ['${c.bg_visual}']
        inactiveViewSelectedLineBgColor: ['${c.bg_highlight}']
        cherryPickedCommitFgColor: ['${c.blue}']
        cherryPickedCommitBgColor: ['${c.cyan}']
        markedBaseCommitFgColor: ['${c.bg_dark}']
        markedBaseCommitBgColor: ['${c.yellow}']
        unstagedChangesColor: ['${c.red}']
        defaultFgColor: ['${c.fg}']
  '';
}
