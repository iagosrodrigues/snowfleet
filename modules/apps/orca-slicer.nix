_: {
  flake.modules.homeManager.orca-slicer =
    { pkgs, ... }:
    {
      home.packages = [ pkgs.orca-slicer ];

      # Printer/filament/process presets, user settings and network plugin.
      home.persistence."/persist".directories = [ ".config/OrcaSlicer" ];
    };
}
