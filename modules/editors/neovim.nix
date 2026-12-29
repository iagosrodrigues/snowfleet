_: {
  flake.modules.nixos.neovim =
    { pkgs, ... }:
    {
      environment.systemPackages = [ pkgs.neovim ];
    };

  flake.modules.homeManager.neovim =
    { config, pkgs, ... }:
    {
      xdg.configFile."nvim".source =
        config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/Projects/Personal/snowfleet/config/nvim";

      home.packages = with pkgs; [
        git
        stylua
        nixfmt
        clang
        tree-sitter
        curl
        gnutar
        ripgrep
        fd
        ruff
        biome
        prettier
        xmlformat
      ];

      home.persistence."/persist".directories = [
        ".cache/nvim"
        ".local/share/nvim"
        ".local/state/nvim"
      ];
    };
}
