_: {
  flake.modules.homeManager.wispr-flow =
    { pkgs, ... }:
    {
      home.packages = [ pkgs.wispr-flow ];

      # wispr-flow-helper checks $XDG_DATA_HOME/applications/ai.wispr.Flow.desktop
      # and writes a NoDisplay=true / Exec=/bin/true portal stub if absent,
      # shadowing the package's real desktop entry in launchers.
      xdg.dataFile."applications/ai.wispr.Flow.desktop" = {
        source = "${pkgs.wispr-flow}/share/applications/ai.wispr.Flow.desktop";
        force = true;
      };

      home.persistence."/persist".directories = [
        ".config/Wispr Flow"
      ];
    };
}
