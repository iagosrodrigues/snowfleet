_: {
  flake.modules.nixos.virtualisation =
    { pkgs, ... }:
    {
      programs.virt-manager.enable = true;

      virtualisation = {
        libvirtd = {
          enable = true;
          qemu = {
            package = pkgs.qemu_kvm;
            swtpm.enable = true;
            vhostUserPackages = [ pkgs.virtiofsd ];
          };
        };

        spiceUSBRedirection.enable = true;

        docker = {
          enable = true;
          enableOnBoot = false;
          extraPackages = [ pkgs.kata-runtime ];
          daemon.settings.runtimes.kata = {
            runtimeType = "io.containerd.kata.v2";
          };
        };
      };

      # Trust traffic from docker bridges only. Containers already sit behind
      # the host; this adds no external exposure.
      networking.firewall.trustedInterfaces = [
        "docker0"
        "br-+"
      ];

      environment.systemPackages = with pkgs; [
        freerdp
        kata-runtime
      ];

      environment.persistence."/persist".directories = [
        "/var/lib/docker"
        "/var/lib/libvirt"
      ];

      systemd.tmpfiles.rules = [
        # Disable Btrfs CoW (+C) on new VM disk images to avoid fragmentation
        # and write amplification on @persist.
        "d /var/lib/libvirt/images 0711 root root -"
        "h /var/lib/libvirt/images - - - - +C"
      ];

      systemd.services.virt-secret-init-encryption.serviceConfig.ExecStart = [
        "" # clear upstream /usr/bin/sh
        "${pkgs.bash}/bin/sh -c 'umask 0077 && (dd if=/dev/random status=none bs=32 count=1 | ${pkgs.systemd}/bin/systemd-creds encrypt --name=secrets-encryption-key - /var/lib/libvirt/secrets/secrets-encryption-key)'"
      ];
    };

  flake.modules.homeManager.virtualisation =
    { config, pkgs, ... }:
    let
      win11 = pkgs.writeShellApplication {
        name = "win11";
        runtimeInputs = with pkgs; [
          bash
          coreutils
          freerdp
          gawk
          libvirt
        ];
        text = ''
          domain="win11"
          uri="qemu:///system"
          share="${config.home.homeDirectory}/VMShare"

          case "''${1:-}" in
            stop|off|shutdown)
              exec virsh -c "$uri" shutdown "$domain"
              ;;
            status)
              virsh -c "$uri" domstate "$domain"
              virsh -c "$uri" domifaddr "$domain"
              exit 0
              ;;
          esac

          state=$(virsh -c "$uri" domstate "$domain" | tr -d '[:space:]')
          if [ "$state" != "running" ]; then
            echo "Starting $domain..."
            virsh -c "$uri" start "$domain"
          fi

          echo "Waiting for $domain IP..."
          ip=""
          for _ in $(seq 1 60); do
            ip=$(virsh -c "$uri" domifaddr "$domain" 2>/dev/null | awk '/ipv4/ { split($4, a, "/"); print a[1]; exit }' || true)
            if [ -n "$ip" ]; then
              break
            fi
            sleep 1
          done

          if [ -z "$ip" ]; then
            echo "Timed out waiting for $domain IP address." >&2
            exit 1
          fi

          echo "Waiting for RDP on $ip:3389..."
          ready=0
          for _ in $(seq 1 60); do
            if timeout 1 bash -c "exec 3<>/dev/tcp/$ip/3389" 2>/dev/null; then
              ready=1
              break
            fi
            sleep 1
          done

          if [ "$ready" -ne 1 ]; then
            echo "Timed out waiting for RDP on $ip:3389." >&2
            exit 1
          fi

          mkdir -p "$share"

          user_args=()
          has_user=0
          for arg in "$@"; do
            case "$arg" in
              /u:*) has_user=1 ;;
            esac
          done
          if [ "$has_user" -eq 0 ]; then
            user_args=("/u:''${WIN11_USER:-${config.home.username}}")
          fi

          exec sdl-freerdp \
            "/v:$ip" \
            "''${user_args[@]}" \
            /gfx:RFX \
            /network:lan \
            +dynamic-resolution \
            /cert:tofu \
            /clipboard \
            /sound:sys:pulse \
            /microphone:sys:pulse \
            "/drive:VMShare,$share" \
            "$@"
        '';
      };
    in
    {
      home.packages = [ win11 ];

      home.persistence."/persist".directories = [
        ".config/libvirt"
      ];
    };
}
