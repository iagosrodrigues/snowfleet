# AGENTS.md — NixOS Dotfiles (flake-parts + import-tree)

Personal NixOS flake for the host `hellplace`. Human-facing docs live in
`README.md` (composition model, path inputs) and `secrets/README.md` (agenix
workflow); this file only holds what an agent needs to edit safely.

## How modules load

1. `import-tree` evaluates every `.nix` under `modules/` as a flake-parts
   module. Each file registers `flake.modules.nixos.<key>` and/or
   `flake.modules.homeManager.<key>`. **Untracked files are invisible** —
   `git add` new files before evaluating.
2. Registration alone does nothing. The host picks modules through named
   profiles in `modules/hosts/hellplace/profiles.nix`
   (`core`, `desktop-kde`, `gaming`, `ai`, `apps-daily`, `personal`), and
   `modules/hosts/hellplace/default.nix` adds host-only pieces (hardware,
   secrets, disko, impermanence, chaotic). A new module must be added to a
   profile to take effect.

`archive/` sits outside import-tree (see `archive/README.md`).

## Commands

```bash
./scripts/check-ci                         # same checks as CI (also the pre-push hook)
nix flake check                            # eval check
nixos-rebuild build --flake .#hellplace    # build without switching
nix fmt -- <files>                         # format; bare `nix fmt` waits on stdin
nix flake update [<input>]                 # update all inputs / one input
```

`nix develop` provides `nixfmt`, `deadnix`, `statix`, `nil`, `agenix`.
Enable the versioned hooks with `git config core.hooksPath .githooks`
(pre-commit formats staged `.nix` files, pre-push runs `check-ci`). Never
bypass them.

Applying changes (`nrs` / `nrt` fish aliases, or `nixos-rebuild switch`) is
the user's call — build, don't switch, unless asked.

## Where things go

| What | Where |
|------|-------|
| App/service config | `modules/<domain>/<name>.nix` (`ai`, `apps`, `browsers`, `cli`, `desktop`, `editors`, `gaming`, `hardware`, `system`, `users`, `vcs`) |
| Binary-only package | `cli/dev-tools.nix` or a thin `apps/` module — not both |
| Custom derivation | `pkgs/<name>.nix` + overlay in `modules/flake/nixpkgs-config.nix` |
| Host composition | `modules/hosts/hellplace/` |
| Unused / experimental | `archive/` |
| Secrets | `secrets/*.age`, rekeyed into `secrets/rekeyed/hellplace/` |
| Disk layout | `disko/hellplace.nix` |

## Module conventions

```nix
{ inputs, ... }:
{
  flake.modules.nixos.example =
    { pkgs, ... }:
    {
      imports = [ inputs.foo.nixosModules.default ];
      environment.systemPackages = [ pkgs.example ];
    };

  flake.modules.homeManager.example = _: {
    programs.example.enable = true;
  };
}
```

- Every file is a function at top level; use `_:` when no args are needed and
  destructure only what you use.
- File name = module key, kebab-case. Exceptions: `hardware/hellplace.nix` →
  `hellplace-hardware`, `hosts/hellplace/secrets.nix` → `hellplace-secrets`,
  `apps/organice.nix` also exports `organice-persistence`.
- One file may export both NixOS and HM sides of one concern.
- No `mkOption` and no `mkIf` for activation — inclusion is decided by
  profiles. Use `mkMerge` / `mkDefault` sparingly.
- `with pkgs;` for package lists; one item per line beyond 3 items; `#`
  comments only.
- Use top-level X11 packages (`pkgs.libx11`), never the deprecated
  `pkgs.xorg.*`.

## Persistence (impermanence)

Root is wiped on boot. Add persisted paths in the module that needs them:
`environment.persistence."/persist"` (NixOS) or `home.persistence."/persist"`
(HM). Declarations merge across modules.

## Secrets (agenix + agenix-rekey)

Full workflow in `secrets/README.md`. Wire a secret with
`age.secrets.<name>.rekeyFile = <relative path to secrets/<name>.age>;` and
read it via `config.age.secrets.<name>.path`. After `agenix rekey -a`,
`git add` both the source and the rekeyed file. Never put plaintext secrets,
hashes, tokens or keys in `.nix` files; personal identity values (e.g. Git
email) go through agenix-backed files.

## Path inputs

`ai-jail` is an absolute `path:` input that needs a sibling checkout at
`/home/iago/Projects/Personal/ai-jail`; flake eval resolves it even if the
`personal` profile is dropped. CI overrides it with `.github/fixtures/ai-jail`.

`rex` is a token-gated tarball flake (preview channel). Nix reads the token
from the agenix netrc wired in `modules/apps/rex.nix`; CI overrides the input
with `.github/fixtures/rex`, which declares only the options the repo sets.
Organice inputs are commented out in `flake.nix` (re-enable steps are there).

## Before asserting facts

Verify package names, versions, tags and option names (nixpkgs search,
upstream repo, ollama.com…) before claiming something exists or not —
confident wrong answers have caused real issues here.
