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

  # Personal server as a systemd user service; remote clients connect over SSH
  # through the system tailscaled instead of running a second Tailscale node.
  flake.modules.homeManager.rex = _: {
    imports = [ inputs.rex.homeManagerModules.default ];

    services.rex.enable = true;

    # Server state ($XDG_STATE_HOME/rex).
    home.persistence."/persist".directories = [ ".local/state/rex" ];
  };
}
