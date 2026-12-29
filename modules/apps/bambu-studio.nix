_: {
  flake.modules.homeManager.bambu-studio =
    { pkgs, ... }:
    {
      home.packages = [ pkgs.bambu-studio ];

      # Printer/filament/process presets, account session and network plugin.
      home.persistence."/persist".directories = [ ".config/BambuStudio" ];
    };
}
