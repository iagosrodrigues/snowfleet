{
  inputs = {
    # Track nyx's pinned nixpkgs: its prebuilt linux_cachyos must match the
    # host's kernel tooling (e.g. the module aggregator expects `modules.cer`
    # only from kernels built by the same nixpkgs).
    nixpkgs.follows = "chaotic/nixpkgs";

    flake-parts.url = "github:hercules-ci/flake-parts";
    import-tree.url = "github:vic/import-tree";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    wrapper-modules.url = "github:BirdeeHub/nix-wrapper-modules";

    nur.url = "github:nix-community/NUR";
    niri.url = "github:sodiboo/niri-flake";
    ghostty.url = "github:ghostty-org/ghostty";
    firefox-nightly.url = "github:nix-community/flake-firefox-nightly";
    ashell.url = "github:MalpenZibo/ashell";
    rust-overlay.url = "github:oxalica/rust-overlay";

    agenix.url = "github:ryantm/agenix";
    agenix-rekey = {
      url = "github:oddlama/agenix-rekey";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    disko.url = "github:nix-community/disko";
    impermanence.url = "github:nix-community/impermanence";
    # Chaotic-Nyx: binary cache + bleeding-edge packages (linux_cachyos, mesa_git, ...).
    # IMPORTANT: no `inputs.nixpkgs.follows` — the root nixpkgs follows nyx's
    # instead, so the binary cache matches (see nyx "cache troubleshooting").
    chaotic.url = "github:chaotic-cx/nyx/nyxpkgs-unstable";
    plasma-manager = {
      url = "github:nix-community/plasma-manager";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };
    comfyui-nix = {
      url = "github:utensils/comfyui-nix";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-parts.follows = "flake-parts";
    };
    # Rex (superlogical.com): release-binary flake, token-gated until the first
    # release; the token reaches Nix through the netrc in modules/apps/rex.nix.
    # CI overrides it with .github/fixtures/rex.
    rex = {
      url = "https://pkgs.superlogical.com/rex/nix/preview.tar.gz";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # No `inputs.nixpkgs.follows`: its own pin keeps cache.numtide.com hits
    # (codex and other Rust/Node builds are too heavy to build locally).
    llm-agents.url = "github:numtide/llm-agents.nix";
    opencode = {
      url = "github:anomalyco/opencode";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Delta (delta.dev, by Zed) — official flake wrapping the Linux binaries.
    delta = {
      url = "github:zed-industries/delta-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Personal path inputs (not portable). Require sibling checkouts at the
    # absolute paths below. Consumed only by modules in the hellplace
    # `personal` profile (ai-jail, organice). See README "Personal flake".
    ai-jail = {
      url = "path:/home/iago/Projects/Personal/ai-jail";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # TEMPORARILY DISABLED (disk space): organice commented out. To re-enable,
    # uncomment these two inputs, the organice-proton-sidecar overlay entry in
    # modules/flake/nixpkgs-config.nix, and the organice line in the hellplace
    # `personal` profile, then `nix flake update organice organice-proton-sidecar-bin`.
    # organice = {
    #   url = "path:/home/iago/Projects/Personal/organice";
    #   inputs.nixpkgs.follows = "nixpkgs";
    # };
    # Locally built Organice Proton sidecar daemon (`bun run build` output of
    # organice's tools/proton-sidecar/; see organice
    # docs/superpowers/specs/2026-07-21-proton-sidecar-transport-design.md).
    # After rebuilding the binary, re-pin with:
    #   nix flake update organice-proton-sidecar-bin
    # organice-proton-sidecar-bin = {
    #   url = "path:/home/iago/Projects/Personal/organice/tools/proton-sidecar/release";
    #   flake = false;
    # };
  };

  outputs =
    inputs:
    inputs.flake-parts.lib.mkFlake
      {
        inherit inputs;
      }
      {
        imports = [
          inputs.agenix-rekey.flakeModule
          (inputs.import-tree ./modules)
        ];
      };
}
