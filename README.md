# snowfleet

NixOS configuration for my personal workstation, built with
[flake-parts](https://flake.parts/) and
[import-tree](https://github.com/vic/import-tree) for automatic module
discovery.

> **This is a personal flake.** Patterns, layout, and module style are the
> useful reference for third parties. A clean clone will not evaluate
> universally: the absolute `path:` input (`ai-jail`) expects a sibling
> checkouts on this machine. See [Personal flake / path inputs](#personal-flake--path-inputs).

## Highlights

- **Impermanence** -- tmpfs root (`/`) with selective persistence on encrypted
  btrfs via [disko](https://github.com/nix-community/disko)
- **LUKS + FIDO2** -- full-disk encryption unlocked by YubiKey
- **Secrets** -- [agenix](https://github.com/ryantm/agenix) +
  [agenix-rekey](https://github.com/oddlama/agenix-rekey) (YubiKey master
  identity)
- **Desktop** -- KDE Plasma 6 (`plasma-login-manager`) with plasma-manager,
  plus Niri with Ashell; GNOME lives under `archive/desktop/`
- **Gaming** -- Steam with Proton-GE, GameMode, WiVRn (wireless VR)
- **AI/ML** -- Ollama (ROCm), Open WebUI, ComfyUI
- **AMD GPU** -- ROCm runtime, LACT control, hardware video acceleration

## Architecture

```
flake.nix                         # Minimal entry point (inputs + import-tree)
modules/
├── flake/                        # Flake infrastructure (nixpkgs, devshell, home-manager base)
├── hosts/
│   └── hellplace/                # Main workstation
│       ├── default.nix           # nixosConfigurations.hellplace (profiles + host stack)
│       ├── profiles.nix          # Named module profiles (core, desktop-kde, gaming, …)
│       └── secrets.nix           # Host age secrets
├── hardware/                     # Machine-specific hardware (hellplace → hellplace-hardware)
├── users/                        # User definitions + user-persistence
├── system/                       # NixOS system modules (audio, fonts, networking, agenix, …)
├── desktop/                      # Active desktops and bar (kde, niri, ashell)
├── gaming/                       # steam, gamemode, vr
├── editors/                      # zed, vscode, intellij, amp, opencode
├── browsers/                     # brave, firefox-nightly, helium-browser
├── ai/                           # ollama, comfyui, lmstudio, ai-tools, ai-jail
├── vcs/                          # git, jujutsu, personal-git, work-git
├── apps/                         # Remaining GUI apps (discord, telegram, godot, obs, …)
└── cli/                          # CLI + terminal (ghostty, shell, tmux, essentials, …)
pkgs/                             # Custom packages (callPackage); overlaid via flake/nixpkgs-config
archive/                          # Outside import-tree: experimental / unused modules & pkgs
├── desktop/                      # gnome
├── apps/                         # nixvim
└── pkgs/                         # zed-editor (custom FHS wrapper)
secrets/                          # agenix source secrets + rekeyed/<host>/
disko/                            # Declarative disk partitioning (hellplace.nix)
```

### Composition flow

```mermaid
flowchart TD
  flake[flake.nix import-tree modules] --> reg[flake.modules.nixos / homeManager]
  reg --> profiles[hosts/hellplace/profiles.nix]
  profiles --> host[nixosConfigurations.hellplace]
  host --> disko[disko/hellplace.nix]
  host --> secrets[hosts/hellplace/secrets.nix]
  host --> hw[hardware/hellplace-hardware]
```

### Where does X go?

| What | Where |
|------|--------|
| Preferences / config for an app | Module under `modules/<domain>/` |
| Binary-only package (no real config) | `cli/dev-tools` or a thin `apps/` module — **never** both plus the user module |
| Custom package derivation | `pkgs/<name>.nix` + overlay in `flake/nixpkgs-config.nix` |
| Host composition | `modules/hosts/<name>/` (profiles + host-only stack) |
| Experimental / not used on the default host | `archive/` (outside import-tree) **or** a profile the host does not import |
| Encrypted secrets | `secrets/*.age` + rekey under `secrets/rekeyed/<host>/` |
| Disk layout | `disko/<host>.nix` (imported from the host) |

Domains today: `system/`, `desktop/`, `gaming/`, `cli/`, `editors/`, `browsers/`,
`ai/`, `vcs/`, `apps/`, `users/`, `hardware/`, `hosts/`, `flake/`.

## How it works

### Two-step module loading

1. **`import-tree` discovers** every `.nix` file under `modules/` and registers
   it as a flake-parts module. Each file exports to
   `flake.modules.nixos.<key>` and/or `flake.modules.homeManager.<key>`.

2. **Hosts selectively compose** which registered modules to include. A module
   that is registered but not listed in a host's module list has no effect on
   the built system.

### Host composes profiles

Hellplace does not list every module inline. Named profiles live in
`modules/hosts/hellplace/profiles.nix` as `flake.profiles.hellplace.*` (NixOS
+ Home-Manager lists per bundle). The host concatenates those lists and adds
host-only pieces (hardware, secrets, disko, impermanence, hostname).

Profiles today: `core`, `desktop-kde`, `gaming`, `ai`, `apps-daily`, `personal`.

- **`personal`** — non-portable modules that depend on local path flake inputs
  (`ai-jail`, `organice`). Still enabled on hellplace; split so portability is
  obvious.

```nix
# modules/hosts/hellplace/default.nix (simplified)
let
  inherit (config.flake.modules) nixos;
  profiles = config.flake.profiles.hellplace;

  sharedNixosModules =
    profiles.core.nixos
    ++ profiles.desktop-kde.nixos
    ++ profiles.gaming.nixos
    ++ profiles.ai.nixos
    ++ profiles.apps-daily.nixos
    ++ profiles.personal.nixos;
in {
  flake.nixosConfigurations.hellplace = inputs.nixpkgs.lib.nixosSystem {
    system = "x86_64-linux";
    modules =
      sharedNixosModules
      ++ [ nixos.hellplace-hardware nixos.hellplace-secrets /* disko, … */ ]
      ++ [{ home-manager.sharedModules = /* same pattern for .hm lists */; }];
  };
}
```

Every `.nix` under `modules/` is a flake-parts module (import-tree). Profile
data is therefore exposed via `flake.profiles.*`, not as a pure function file
or raw NixOS module.

### Module patterns

Every file is a flake-parts module. The outer function receives flake-level
args, the inner function receives NixOS/HM module args:

```nix
# NixOS module
_: {
  flake.modules.nixos.audio = {
    services.pipewire.enable = true;
  };
}

# Home-Manager module
_: {
  flake.modules.homeManager.ghostty = _: {
    programs.ghostty.enable = true;
  };
}

# Combined (NixOS + HM in one file)
{ inputs, ... }: {
  flake.modules.nixos.kde = { pkgs, ... }: { ... };
  flake.modules.homeManager.kde = { lib, ... }: { ... };
}
```

## Personal flake / path inputs

This repository is maintained as a **personal** NixOS flake. Absolute local
path inputs are intentional:

| Input | Expected checkout | Consumed by |
|-------|-------------------|-------------|
| `ai-jail` | `/home/iago/Projects/Personal/ai-jail` | `modules/ai/ai-jail.nix` → profile `personal` |

The CI overrides `ai-jail` with `.github/fixtures/ai-jail` to validate the
rest of the configuration from a clean checkout. Local builds use the real
input. Organice is currently disabled in the flake and host profile.

To evaluate or build on another machine you must either:

1. Clone that repo at the same absolute path, or
2. Override the inputs (`--override-input ai-jail …`, or edit `flake.nix`), or
3. Drop `profiles.personal` from `modules/hosts/hellplace/default.nix` **and**
   remove or override the absolute `path:` inputs in `flake.nix`. Dropping the
   profile alone does not skip input resolution.

Public value is the **composition model** (import-tree → registered modules →
named profiles → host), not a hydra-pure `nix build` for arbitrary clones.

Unused archive code is outside import-tree under `archive/`.

### Non-redistributable assets

Some packages use `requireFile`: the repo pins only the hash, and the file
itself must be added to the Nix store once per machine before building.

| Package | File | Register with |
|---------|------|---------------|
| `macos-goldengate-cursor` (cursor theme extracted from macOS) | `~/Downloads/Cursors/macOS-GoldenGate.tar.gz` | `nix-store --add-fixed sha256 ~/Downloads/Cursors/macOS-GoldenGate.tar.gz` |

The store path stays alive as long as a system generation references it; after
a reinstall, register it again.

## Commands

```bash
# Validate the flake (primary check)
nix flake check

# Run the same checks as GitHub Actions locally
./scripts/check-ci

# Build without switching (safe, no system changes)
nixos-rebuild build --flake .#hellplace

# Apply changes
sudo nixos-rebuild switch --flake .#hellplace

# Test temporarily (reverts on reboot)
sudo nixos-rebuild test --flake .#hellplace

# Format all Nix files
nix fmt

# Enter dev shell (nixfmt, deadnix, statix, nil, agenix)
nix develop

# Lint
nix develop -c statix check .
nix develop -c deadnix .

# Update all flake inputs
nix flake update
```

### Preview an update before switching

From this checkout, run `nix flake update`, then `nrp` to compare the running
system with the candidate configuration. The `nrp` alias is available in
fish and nushell; the command is also installed as `nix-preview`.
Before installing this change, use `bash scripts/nix-preview` directly.
An optional flake path is accepted, for example `nrp /path/to/snowfleet`.
The terminal report uses colors; set `NO_COLOR` to disable them. Redirected output is plain text.

The preview evaluates package versions without building or downloading candidate
packages. It lists versions found in the running system's closure → versions
selected by `environment.systemPackages` and each Home Manager user's
`home.packages`, including packages added by enabled program modules.
Only candidate versions absent from the running closure are reported.

This is a scoped preview: it does not report removals or compare every
transitive dependency. An existing dependency can satisfy a version match;
a no-change result does not prove the explicit installed package lists are
identical. Multiple current versions are shown when a candidate version changes.
Package sizes are not measured because that requires realized outputs.

Evaluation may download flake inputs, but candidate package builds and
fetches are disabled, including import-from-derivation. The command does not
change `flake.lock`, activate the configuration, or require sudo. Without a
prior `nix flake update`, it compares against the inputs already locked in
the checkout. Evaluation failures stop the preview without a partial report.

After reviewing, use `nrs` to build and switch. Keep the configuration and lock
file unchanged between preview and switch to use the same selected versions.

To enable the versioned Git hooks in this repository:

```bash
git config core.hooksPath .githooks
```

With that in place, `pre-commit` formats staged `.nix` files and `pre-push`
runs the same checks as `.github/workflows/check.yml`.

## Secrets management

Secrets are encrypted with [agenix](https://github.com/ryantm/agenix) +
[agenix-rekey](https://github.com/oddlama/agenix-rekey). The master identity
is a YubiKey; host keys are ed25519.

```bash
# Edit/create a secret
nix develop -c agenix edit secrets/<name>.age

# Rekey for all hosts after adding a new secret
nix develop -c agenix rekey -a
```

Wire it in a module:

```nix
age.secrets.<name>.rekeyFile = ../../secrets/<name>.age;
# Then use: config.age.secrets.<name>.path
```

See `secrets/README.md` for the full workflow.

## Adding a new module

1. Create a file under the appropriate domain (see [Where does X go?](#where-does-x-go))
2. Export to `flake.modules.nixos.<key>` and/or `flake.modules.homeManager.<key>`
   (prefer **filename = key**, kebab-case)
3. `git add` the file (flake evaluation only sees tracked files)
4. Add the module key to a profile in
   `modules/hosts/hellplace/profiles.nix` (or to the host-only stack in
   `modules/hosts/hellplace/default.nix` for machine-specific pieces)
5. `nix flake check && nixos-rebuild build --flake .#hellplace`

## License

[MIT](LICENSE)
