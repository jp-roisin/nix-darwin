{
  username,
  hostname,
  lib,
  pkgs,
  ...
}: {
  # import sub modules
  imports = [
    ./shell.nix
    ./core.nix
    ./git.nix
    ./borders.nix
    ./sketchybar.nix
    ./hop.nix
  ];

  home.file.".config/aerospace/aerospace.toml" = {
    force = true; # overwrite existing file
    # Notchless built-in screens (macbook = M2 Pro) don't reserve the top
    # strip, so they need the full sketchybar clearance like externals do.
    text = let
      notchRule = ''{ monitor."(Built-in|Retina|Liquid|Color LCD)" = 12 },'';
    in
      if hostname == "macbook"
      then builtins.replaceStrings [notchRule] [''{ monitor."(Built-in|Retina|Liquid|Color LCD)" = 45 },''] (builtins.readFile ./aerospace.toml)
      else builtins.readFile ./aerospace.toml;
  };

  # Sends new windows of custom Chromium builds to workspace 5 (see
  # on-window-detected in aerospace.toml). The newest window id is the
  # window that triggered the rule.
  home.file.".config/aerospace/chromium-builds.sh" = {
    force = true;
    executable = true;
    text = ''
      #!/bin/sh
      set -- $(aerospace list-windows --all --format '%{window-id} %{app-bundle-id}' | sort -n | tail -1)
      case "$2" in org.chromium.Chromium-*) aerospace move-node-to-workspace --window-id "$1" 5 ;; esac
    '';
  };

  home.file.".config/herdr/config.toml" = {
    force = true; # overwrite existing file
    source = ./herdr.toml;
  };

  # Claude detection manifest + a rule keeping the pane "working" while
  # background shells/agents run. A local override shadows herdr's remote
  # manifest updates for claude, so re-sync from
  # ~/.local/state/herdr/agent-detection/remote/claude.toml when it bumps.
  home.file.".config/herdr/agent-detection/claude.toml" = {
    force = true; # replace the hand-copied test file
    source = ./herdr-claude.toml;
  };

  home.file.".config/helix/config.toml" = {
    force = true; # overwrite existing file
    source = ./helix.toml;
  };

  # opencode config. Managed declaratively so `make build` always resets it to
  # this known-good version — opencode's own plugin/schema migrations otherwise
  # rewrite the file in place (leaving the .bak / .tui-migration.bak droppings).
  #
  # NOTE: this becomes a read-only symlink into the nix store, so opencode can no
  # longer migrate it on a schema bump. When opencode changes its schema, edit
  # the JSON here and rebuild rather than letting opencode rewrite it.
  home.file.".config/opencode/opencode.json" = {
    force = true; # overwrite the existing hand-managed file
    source = ./opencode.json;
  };

  # Docker config: merge our keys in rather than symlinking, because Docker
  # Desktop / `docker login` / `docker context use` rewrite this file.
  home.activation.dockerConfig = lib.hm.dag.entryAfter ["writeBoundary"] ''
    CFG="$HOME/.docker/config.json"
    $DRY_RUN_CMD mkdir -p "$HOME/.docker"
    [ -s "$CFG" ] || echo '{}' > "$CFG"
    $DRY_RUN_CMD ${lib.getExe pkgs.jq} '.psFormat = "table {{.ID}}\t{{.Image}}\t{{.Status}}\t{{.Ports}}"' "$CFG" > "$CFG.tmp" && $DRY_RUN_CMD mv "$CFG.tmp" "$CFG"
  '';

  # Clone alacritty-theme repository if it doesn't exist (for new machines)
  home.activation.cloneAlacrittyThemes = lib.hm.dag.entryAfter ["writeBoundary"] ''
    REPO_DIR="$HOME/.config/alacritty/alacritty-theme"

    if [ ! -d "$REPO_DIR/.git" ]; then
      $VERBOSE_ECHO "Cloning alacritty-theme repository..."
      $DRY_RUN_CMD mkdir -p "$HOME/.config/alacritty"
      $DRY_RUN_CMD ${lib.getExe pkgs.git} clone https://github.com/alacritty/alacritty-theme.git "$REPO_DIR"
    fi
  '';

  # Run theme switcher on home-manager activation to set initial theme
  home.activation.alacrittyThemeSetup = lib.hm.dag.entryAfter ["cloneAlacrittyThemes"] ''
    $DRY_RUN_CMD /etc/nix-darwin/scripts/alacritty_theme_switcher.sh 2>/dev/null || true
  '';

  home = {
    username = username;
    homeDirectory = "/Users/${username}";
    stateVersion = "24.05";
  };

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;
}
