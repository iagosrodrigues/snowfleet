_: {
  flake.modules.nixos.sunshine = {
    services.sunshine = {
      enable = true;
      autoStart = true;
      openFirewall = true;
      # XDG Desktop Portal + VAAPI on the RX 7800 XT: avoids KMS + hevc_vulkan
      # black-screen bug on AMD/Mesa 26.3.1 (LizardByte/Sunshine#6153) and
      # pins the dGPU by PCI path so boot order cannot swap renderD128/129
      # with the Ryzen iGPU.
      settings = {
        capture = "portal";
        encoder = "vaapi";
        adapter_name = "/dev/dri/by-path/pci-0000:03:00.0-render";
      };
    };
  };

  flake.modules.homeManager.sunshine = _: {
    # Web UI credentials + paired Moonlight clients.
    home.persistence."/persist".directories = [
      ".config/sunshine"
    ];
  };
}
