# Stand-in for the token-gated Rex flake: declares only the options this
# repository sets, so CI can evaluate without the package token.
{
  outputs = _: {
    homeManagerModules.default =
      { lib, ... }:
      {
        options = {
          programs.rex.enable = lib.mkEnableOption "Rex";
          services.rex = {
            enable = lib.mkEnableOption "the Rex server";
            tailscale = {
              enable = lib.mkEnableOption "Rex's Tailscale node";
              hostname = lib.mkOption { type = lib.types.str; };
            };
          };
        };
      };
  };
}
