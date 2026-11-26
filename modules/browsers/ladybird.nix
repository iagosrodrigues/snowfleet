_: {
  flake.modules.homeManager.ladybird =
    { pkgs, ... }:
    {
      home = {
        packages = [ pkgs.ladybird ];
        persistence."/persist".directories = [
          ".config/Ladybird"
          ".local/share/Ladybird"
        ];
      };
    };
}
