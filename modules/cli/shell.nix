_: {
  # NixOS side: shells available system-wide (login shell stays fish via home-manager)
  flake.modules.nixos.shell =
    { pkgs, ... }:
    {
      environment = {
        shells = [
          pkgs.fish
          pkgs.nushell
        ];
        systemPackages = [
          pkgs.fish
          pkgs.nushell
        ];
      };
    };

  # Home-manager side: fish (login/SSH), nushell (Ghostty), atuin, carapace, starship, zoxide
  flake.modules.homeManager.shell =
    { lib, pkgs, ... }:
    let
      nixPreview = pkgs.writeShellApplication {
        name = "nix-preview";
        runtimeInputs = with pkgs; [
          nix
          jq
          coreutils
        ];
        text = builtins.readFile ../../scripts/nix-preview;
      };

      ezaAliases = {
        # ls = "eza --icons=always";
        # ll = "eza --icons=always -l";
        # la = "eza --icons=always -la";
      };

      nixRebuildAliases = {
        nrp = lib.getExe nixPreview;
        nrs = "nixos-rebuild switch --sudo --flake .#hellplace";
        nrt = "nixos-rebuild test --sudo --flake .#hellplace";
      };
    in
    {
      systemd.user.sessionVariables.EDITOR = "nvim";

      programs = {
        fish = {
          enable = true;
          shellAliases = ezaAliases // nixRebuildAliases;
        };

        nushell = {
          enable = true;
          loadSessionVariables = true;
          shellAliases =
            ezaAliases
            // nixRebuildAliases
            // {
              # Drop into fish when a script or habit still expects it
              fish = "fish";
            };
          extraEnv = ''
            # PATH is already a list here (nushell's default ENV_CONVERSIONS)
            $env.PATH = ($env.PATH | prepend $"($env.HOME)/.cargo/bin" | uniq)
          '';
          # Carapace falls back to fish/zsh/bash completions for commands it lacks
          environmentVariables.CARAPACE_BRIDGES = "fish,zsh,bash";
          settings = {
            show_banner = false;
            status_line.enable = false;
            history = {
              file_format = "sqlite";
              sync_on_enter = true;
              isolation = true;
            };
            completions = {
              algorithm = "fuzzy";
              case_sensitive = false;
            };
          };
        };

        atuin = {
          enable = true;
          enableNushellIntegration = true;
          enableFishIntegration = true;
          settings = {
            auto_sync = false;
            update_check = false;
            workspaces = true;
            style = "compact";
            filter_mode = "global";
            filter_mode_shell_up_key_binding = "session";
          };
        };

        carapace = {
          enable = true;
          enableNushellIntegration = true;
          # Keep fish's native completions when in fish
          enableFishIntegration = false;
        };

        starship = {
          enable = true;
          enableNushellIntegration = true;
        };

        zoxide = {
          enable = true;
          enableNushellIntegration = true;
        };
      };

      home = {
        packages = [ nixPreview ];
        sessionVariables.EDITOR = "nvim";
        persistence."/persist" = {
          directories = [
            ".local/share/atuin"
            ".local/share/fish"
            ".local/share/zoxide"
          ];
          # Persist history only — not the whole dir, so HM can deploy config.nu/env.nu
          files = [
            ".config/nushell/history.txt"
            ".config/nushell/history.sqlite3"
            ".config/nushell/history.sqlite3-wal"
            ".config/nushell/history.sqlite3-shm"
          ];
        };
      };
    };
}
