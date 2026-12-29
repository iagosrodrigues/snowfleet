_: {
  flake.modules.nixos.audio =
    { pkgs, ... }:
    {
      services = {
        pulseaudio.enable = false;
        pipewire = {
          enable = true;
          alsa.enable = true;
          alsa.support32Bit = true;
          pulse.enable = true;
        };
      };

      # `services.pipewire.jack.enable` is deprecated (global LD_LIBRARY_PATH);
      # expose `pw-jack` for apps that need JACK emulation on demand.
      environment.systemPackages = [ pkgs.pipewire.jack ];

      security.rtkit.enable = true;

      environment.persistence."/persist".directories = [
        "/var/lib/pipewire"
      ];
    };

  flake.modules.homeManager.audio = _: {
    home.persistence."/persist".directories = [
      ".local/state/wireplumber"
    ];
  };
}
