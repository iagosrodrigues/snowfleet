_: {
  flake.modules.nixos.networking = {
    networking = {
      networkmanager.enable = true;
      firewall = {
        # LocalSend discovery and file transfers.
        allowedTCPPorts = [ 53317 ];
        allowedUDPPorts = [ 53317 ];
      };
    };

    environment.persistence."/persist".directories = [
      "/var/lib/NetworkManager"
      "/etc/NetworkManager/system-connections"
    ];

    time.timeZone = "Etc/GMT+3";

    i18n = {
      defaultLocale = "C.UTF-8";
    };

    console.keyMap = "us";

    services.timesyncd.enable = true;
  };
}
