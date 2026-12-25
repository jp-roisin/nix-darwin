{ pkgs, nixpkgs-lastgood, ... }:
{
  home.sessionVariables.EDITOR = "nvim";

  home.packages = with pkgs; [
    # archives
    zip
    xz
    unzip
    p7zip

    # utils
    neovim # editor; config lives in ~/.config/nvim (NvChad, not managed by home-manager)
    ripgrep # recursively searches directories for a regex pattern
    jq # A lightweight and flexible command-line JSON processor
    yq-go # yaml processer https://github.com/mikefarah/yq
    fzf # A command-line fuzzy finder

    aria2 # A lightweight multi-protocol & multi-source command-line download utility
    socat # replacement of openbsd-netcat
    nmap # A utility for network discovery and security auditing

    # misc
    tree
    fastfetch
    bat
    chafa # print images in the terminal (`chafa -f kitty img.png` in ghostty)

    # productivity
    glow # markdown previewer in terminal

    # coding agent (pinned by the flake lock; `make upgrade` bumps it)
    # TODO: Opus 5.6 needs claude-code >= 2.1.354; `make upgrade` once nixpkgs-unstable has it (2.1.347 on 2026-12-22)
    # Check: curl -sL https://raw.githubusercontent.com/NixOS/nixpkgs/nixpkgs-unstable/pkgs/by-name/cl/claude-code/manifest.zst.json | jq -r .version
    claude-code
    bun # runtime for the claude discord channel plugin

    # expo tooling
    eas-cli

    # rust toolchain (latest stable via rust-overlay; `nix flake update rust-overlay` bumps it)
    # default profile = rustc, cargo, clippy, rustfmt, rust-std, rust-docs
    (rust-bin.stable.latest.default.override {
      extensions = [
        "rust-src"
        "rust-analyzer"
      ];
    })
    diesel-cli

    # go toolchain
    go
    gopls

    # gleam toolchain (erlang needed by lustre dev tools)
    gleam
    beamPackages.erlang
    rebar3

    # swift tooling (compiler and sourcekit-lsp come from Xcode)
    swiftformat
    swiftlint

    # kotlin toolchain (JDK via programs.java below)
    kotlin
    kotlin-language-server
    ktlint
    gradle

    # moon monorepo tooling (moon delegates toolchain installs to proto, into ~/.proto)
    nixpkgs-lastgood.legacyPackages.${pkgs.stdenv.hostPlatform.system}.moon # pinned, see flake.nix
    proto
  ];

  programs = {
    # Sets JAVA_HOME so gradle/kotlin use nix's JDK
    java.enable = true;

    alacritty = {
      enable = true;
      # The app itself comes from the homebrew cask; home-manager only writes
      # the config so alacritty isn't installed twice.
      package = null;
      settings = {
        # Theme automatically switches based on macOS appearance
        # Managed by scripts/alacritty_theme_switcher.sh
        general.import = [ "~/.config/alacritty/alacritty-theme/themes/active-theme.toml" ];
        # nushell as the terminal's shell. Launched via a login zsh (no .zshrc, ~5ms) so it
        # inherits the nix-darwin/home-manager environment; $SHELL stays zsh for other tools.
        terminal.shell = {
          program = "/bin/zsh";
          args = [ "-l" "-c" "exec nu" ];
        };
        window = {
          dimensions = {
            columns = 80;
            lines = 24;
          };
          padding = {
            x = 12;
            y = 12;
          };
          dynamic_padding = false;
          decorations = "Buttonless";
          startup_mode = "Windowed";
          title = "Alacritty";
          class = {
            instance = "Alacritty";
            general = "Alacritty";
          };
        };

        env = {
          TERM = "xterm-256color";
        };

        font = {
          normal = {
            family = "JetBrainsMono Nerd Font";
            style = "Regular";
          };
          bold = {
            family = "JetBrainsMono Nerd Font";
            style = "Bold";
          };
          italic = {
            family = "JetBrainsMono Nerd Font";
            style = "Italic";
          };
          bold_italic = {
            family = "JetBrainsMono Nerd Font";
            style = "Bold Italic";
          };
          size = 16.0;
        };

        cursor = {
          style = "Block";
        };

        bell = {
          animation = "Ease";
        };

        scrolling = {
          history = 10000;
          multiplier = 3;
        };

        keyboard.bindings = [
          {
            key = "V";
            mods = "Control|Shift";
            action = "Paste";
          }
          {
            key = "C";
            mods = "Control|Shift";
            action = "Copy";
          }
          {
            key = "Plus";
            mods = "Control";
            action = "IncreaseFontSize";
          }
          {
            key = "Minus";
            mods = "Control";
            action = "DecreaseFontSize";
          }
          {
            key = "Equals";
            mods = "Control";
            action = "ResetFontSize";
          }
          {
            key = "F";
            mods = "Control";
            action = "SearchForward";
          }
          {
            key = "B";
            mods = "Control";
            action = "SearchBackward";
          }
        ];
      };
    };

    # Mirrors the alacritty config above
    ghostty = {
      enable = true;
      # The app comes from environment.systemPackages (ghostty-bin in modules/apps.nix);
      # home-manager only writes ~/.config/ghostty/config.
      package = null;
      installBatSyntax = false;
      settings = {
        # Built-in themes; ghostty follows macOS appearance natively, so no
        # switcher script is needed (unlike alacritty_theme_switcher.sh).
        theme = "light:Ayu Light,dark:Ayu Mirage";
        # Same nushell-via-login-zsh trick as alacritty
        command = "/bin/zsh -l -c 'exec nu'";
        window-width = 80;
        window-height = 24;
        window-padding-x = 12;
        window-padding-y = 12;
        window-padding-balance = false;
        # Closest match to alacritty's "Buttonless" decorations
        macos-titlebar-style = "hidden";
        font-family = "JetBrainsMono Nerd Font";
        font-size = 16;
        cursor-style = "block";
        cursor-style-blink = false;
        # Keep the block cursor at the prompt (shell integration switches it to a bar)
        shell-integration-features = "no-cursor";
        mouse-scroll-multiplier = 3;
        # Quit the app like alacritty does, instead of the macOS default of staying open with no windows
        quit-after-last-window-closed = true;
        keybind = [
          "ctrl+shift+v=paste_from_clipboard"
          "ctrl+shift+c=copy_to_clipboard"
          "ctrl+plus=increase_font_size:1"
          "ctrl+minus=decrease_font_size:1"
          "ctrl+equal=reset_font_size"
          "ctrl+f=start_search"
          "ctrl+b=start_search"
        ];
      };
    };

    # terminal file manager
    yazi = {
      enable = true;
      shellWrapperName = "yy";
      enableZshIntegration = true;
      settings = {
        manager = {
          show_hidden = true;
          sort_dir_first = true;
        };
      };
    };
  };
}
