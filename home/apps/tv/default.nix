{
  pkgs,
  colors,
  ...
}: {
  programs = {
    television = {
      enable = true;
      # see: https://alexpasmantier.github.io/television/user-guide/configuration
      settings = {
        keybindings = {
          ctrl-l = "cycle_sources";
          ctrl-s = "";
          ctrl-u = "select_prev_history";
          ctrl-d = "select_next_history";
        };
      };
      channels = {
        busted = builtins.fromTOML (builtins.readFile ./cable/busted.toml);
        channels = builtins.fromTOML (builtins.readFile ./cable/channels.toml);
        dirs = builtins.fromTOML (builtins.readFile ./cable/dirs.toml);
        fish-history = builtins.fromTOML (builtins.readFile ./cable/fish-history.toml);
        just-recipes = builtins.fromTOML (builtins.readFile ./cable/just-recipes.toml);
        make-targets = builtins.fromTOML (builtins.readFile ./cable/make-targets.toml);
        mise-tasks = builtins.fromTOML (builtins.readFile ./cable/mise-tasks.toml);
        norg = builtins.fromTOML (builtins.readFile ./cable/norg.toml);
      };
    };

    sesh = {
      enable = true;
      tmuxKey = "s";
      settings = {
        dir_length = 2;
        blacklist = ["quake" "popup-.*"];
        session = [
          {
            name = "notes";
            path = "~/notes/";
            startup_command = "nvim";
          }
          {
            name = "btop";
            path = "~/";
            startup_command = "btop";
          }
        ];
      };
    };
  };

  home.file = {
    ".local/share/scripts/tv-action-busted-run.lua" = {
      source = ./scripts/tv-action-busted-run.lua;
    };
  };
}
