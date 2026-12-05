{pkgs, ...}: {
  home.packages = [pkgs.uv];

  xdg.configFile."uv/uv.toml".text = ''
    python-preference = "system"
    python-downloads = "never"
  '';
}
