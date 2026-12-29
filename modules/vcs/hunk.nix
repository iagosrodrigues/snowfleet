{ inputs, ... }:
{
  flake.modules.homeManager.hunk = _: {
    imports = [ inputs.hunk.homeManagerModules.default ];

    programs.hunk = {
      enable = true;
      enableGitIntegration = true;
    };
  };
}
