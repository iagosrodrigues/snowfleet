_: {
  flake.modules.nixos.vr =
    { lib, pkgs, ... }:
    {
      services.wivrn = {
        enable = true;
        openFirewall = true;
        autoStart = false;
        steam = {
          enable = true;
        };
      };

      # nixpkgs' wivrn module still sets the obsolete `avahi.publish.*`
      # options; null them out and declare the equivalent settings.
      services.avahi = {
        publish = {
          enable = lib.mkForce null;
          userServices = lib.mkForce null;
        };
        settings.publish = {
          disable-publishing = false;
          disable-user-service-publishing = false;
          publish-addresses = true;
        };
      };

      environment.systemPackages = with pkgs; [
        wayvr
      ];
    };

  flake.modules.homeManager.vr = _: {
    home.persistence."/persist".directories = [
      ".config/wivrn"
      ".local/state/wivrn"
    ];
  };
}
