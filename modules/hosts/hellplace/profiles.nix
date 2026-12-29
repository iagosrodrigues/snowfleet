# Named module profiles for hellplace composition.
# flake-parts-safe: import-tree evaluates every .nix under modules/ as a
# flake-parts module — this file must not set NixOS/HM options directly.
# Membership must stay identical to the pre-profile host lists.
{ config, ... }:
let
  nixos = config.flake.modules.nixos;
  hm = config.flake.modules.homeManager;
in
{
  flake.profiles.hellplace = {
    core = {
      nixos = with nixos; [
        agenix
        home-manager-base
        iago
        impermanence-base
        networking
        nix-settings
        nixpkgs-config
        # hardware / platform
        coolercontrol
        io-schedulers
        lact
        yubikey
        magic-keyboard
        # services
        printing
        shell
        neovim
        ssh
        tailscale
        virtualisation
        # k3s
        platform-dns
      ];
      hm = with hm; [
        shell
        neovim
        ssh
        dev-tools
        essentials
        user-persistence
        tmux
        tailscale
        virtualisation
        coolercontrol
      ];
    };

    desktop-kde = {
      nixos = with nixos; [
        kde
        niri
        gnome
        immersed
        audio
        bluetooth
        fonts
        sunshine
      ];
      hm = with hm; [
        kde
        gnome
        immersed
        ashell
        audio
        sunshine
      ];
    };

    gaming = {
      nixos = with nixos; [
        steam
        gamemode
        vr
      ];
      hm = with hm; [
        steam
        eden
        vr
        godot
      ];
    };

    ai = {
      nixos = with nixos; [
        ollama
        # paperclip
      ];
      hm = with hm; [
        # claude-desktop omitted: main installs via llm-agents (e9ba5d9)
        ai-memory
        ai-tools
        claude-work
        chatgpt-desktop
        comfyui
        delta
        # hex
        lmstudio
        ollama
        # paperclip
        wispr-flow
        zcode
      ];
    };

    apps-daily = {
      nixos = with nixos; [
        firefox-nightly
        onepassword
      ];
      hm = with hm; [
        # vcs
        git
        personal-git
        work-git
        jujutsu
        hunk
        # terminal / editors
        ghostty
        zed
        intellij
        amp
        # browsers
        brave
        firefox-nightly
        google-chrome
        helium-browser
        ladybird
        # apps / media
        discord
        telegram
        onepassword
        qbittorrent
        rclone
        proton-drive-cli
        obs-studio
        davinci-resolve
        blender
        bambu-studio
        orca-slicer
        mongodb-compass
        reverse-engineering
      ];
    };

    # Non-portable: modules that need local sibling flake checkouts
    # (see flake.nix path inputs + README "Personal flake").
    personal = {
      nixos = with nixos; [
        ai-jail
        rex
      ];
      hm = with hm; [
        organice-persistence
        rex
        # TEMPORARILY DISABLED (disk space): re-enable together with the
        # organice inputs in flake.nix + overlay in nixpkgs-config.nix.
        # organice
      ];
    };
  };
}
