_: {
  flake.modules.nixos.immersed =
    { pkgs, ... }:
    {
      environment.systemPackages = [ pkgs.immersed ];

      networking.firewall = {
        allowedTCPPorts = [ 21000 ];
        allowedUDPPorts = [
          21000
          21010
        ];
      };
    };

  flake.modules.homeManager.immersed = {
    xdg.desktopEntries.immersed = {
      name = "Immersed";
      exec = "immersed";
      terminal = false;
      categories = [ "Utility" ];
    };

    home.persistence."/persist" = {
      directories = [ ".Immersed" ];
      files = [
        {
          file = ".ImmersedConf";
          method = "symlink";
        }
      ];
    };
  };
}
