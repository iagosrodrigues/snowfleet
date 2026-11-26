{ inputs, ... }:
{
  flake.modules.homeManager.hex = _: {
    imports = [ inputs.hex.homeManagerModules.hex ];

    programs.hex.enable = true;

    # Models, settings and socket live in Hex's data directory.
    home.persistence."/persist".directories = [ ".local/share/hex" ];
  };
}
