{ config, ... }:
{
  ##########################################################################
  #
  #  hop - ⌘Space launcher (github:jp-roisin/hop), replaces Alfred
  #
  #  Type a keyword to open a bookmark, `lock`/`sleep`/`restart`/... for
  #  system commands, or a leading space to search files. The package comes
  #  from the `hop` flake input; the login agent lives in modules/system.nix.
  #
  ##########################################################################

  # Out-of-store symlink so edits to hop-bookmarks.json apply on the next
  # ⌘Space (hop re-reads it on every open), no rebuild needed.
  home.file.".config/hop/bookmarks.json" = {
    force = true;
    source = config.lib.file.mkOutOfStoreSymlink "/etc/nix-darwin/home/hop-bookmarks.json";
  };

  # Bookmark icons: hop-icons/<keyword>.png, falls back to a globe.
  home.file.".config/hop/icons" = {
    force = true;
    source = config.lib.file.mkOutOfStoreSymlink "/etc/nix-darwin/home/hop-icons";
  };
}
