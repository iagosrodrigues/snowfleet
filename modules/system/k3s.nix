_: {
  flake.modules.nixos.k3s = {
    # Dedicated resolv.conf for kubelet/CoreDNS because host /etc/resolv.conf
    # points at loopback dnsmasq (127.0.0.1), which pods cannot reach.
    environment.etc."rancher/k3s/resolv.conf".text = ''
      nameserver 192.168.2.1
      nameserver 1.1.1.1
    '';

    services.k3s = {
      enable = true;
      role = "server";
      extraFlags = [
        "--disable=traefik"
        "--node-ip=192.168.2.174"
        "--write-kubeconfig-mode=0640"
        "--resolv-conf=/etc/rancher/k3s/resolv.conf"
        # Default percentage thresholds (10-15%) require ~190-280 GiB free on a
        # 1.9 TB disk; use absolute GiB thresholds instead.
        "--kubelet-arg=eviction-hard=nodefs.available<10Gi,imagefs.available<10Gi,nodefs.inodesFree<5%"
        "--kubelet-arg=eviction-minimum-reclaim=nodefs.available=2Gi,imagefs.available=2Gi"
        "--kubelet-arg=image-gc-high-threshold=98"
        "--kubelet-arg=image-gc-low-threshold=95"
      ];
    };

    # Trust pod/CNI interfaces so firewall rules do not block CoreDNS or
    # cluster-internal pod traffic, and expose 80/443 on LAN for Envoy Gateway
    # and webhooks from super (192.168.2.239).
    networking.firewall = {
      trustedInterfaces = [
        "cni0"
        "flannel.1"
      ];
      interfaces.eno1.allowedTCPPorts = [
        80
        443
      ];
    };

    environment.persistence."/persist".directories = [
      "/var/lib/rancher/k3s"
    ];
  };
}
