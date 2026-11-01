{ inputs, ... }:
{
  # Rex's flake is token-gated until its first release. Nix reads the token
  # from this netrc when it fetches the `rex` input; the evaluating client
  # runs as iago, so iago owns it.
  flake.modules.nixos.rex =
    { config, ... }:
    {
      age.secrets.rex-netrc = {
        rekeyFile = ../../secrets/rex-netrc.age;
        owner = "iago";
        group = "users";
        mode = "0400";
      };

      nix.settings.netrc-file = config.age.secrets.rex-netrc.path;
    };

  # Personal server as a systemd user service; programs.rex (terminfo, SSH
  # fallback via programs.ssh) comes with it.
  flake.modules.homeManager.rex = _: {
    imports = [ inputs.rex.homeManagerModules.default ];

    services.rex = {
      enable = true;
      # Rex runs its own tailnet node inside the server (not the system
      # tailscaled), at https://hellplace-rex.<tailnet>.ts.net. Only the
      # account that enrolled it may connect; its identity lives in the
      # persisted state directory, so enrollment happens once.
      tailscale = {
        enable = true;
        hostname = "hellplace-rex";
      };
    };

    # Server state ($XDG_STATE_HOME/rex), e.g. its Tailscale identity.
    home.persistence."/persist".directories = [ ".local/state/rex" ];
  };
}
