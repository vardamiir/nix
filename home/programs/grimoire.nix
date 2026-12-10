{
  config,
  lib,
  ...
}: let
  grimoire = "${config.home.homeDirectory}/.grimoire";
  link = config.lib.file.mkOutOfStoreSymlink;

  memory = {
    nix = ".config/nix";
  };

  project = checkout: lib.replaceStrings ["/" "."] ["-" "-"] "${config.home.homeDirectory}/${checkout}";
in {
  home.file =
    {
      ".claude/CLAUDE.md".source = link "${grimoire}/rules.md";
      ".gemini/config/GEMINI.md".source = link "${grimoire}/rules.md";
      ".gemini/config/skills".source = link "${grimoire}/skills";
    }
    // lib.mapAttrs' (name: checkout:
      lib.nameValuePair ".claude/projects/${project checkout}/memory" {
        source = link "${grimoire}/${name}";
      })
    memory;

  home.activation.grimoireSkills = lib.hm.dag.entryAfter ["writeBoundary"] ''
    skills="$HOME/.claude/skills"
    run mkdir -p "$skills"
    for link in "$skills"/*; do
      if [ -L "$link" ] && [[ "$(readlink "$link")" == ${lib.escapeShellArg grimoire}/skills/* ]] && [ ! -e "$link" ]; then
        run rm "$link"
      fi
    done
    for skill in ${lib.escapeShellArg grimoire}/skills/*/; do
      [ -d "$skill" ] || continue
      name="$(basename "$skill")"
      target="$skills/$name"
      if [ -e "$target" ] && [ ! -L "$target" ]; then
        warnEcho "grimoire: $target exists and is not a link, skipping"
        continue
      fi
      run ln -sfn "''${skill%/}" "$target"
    done
  '';
}
