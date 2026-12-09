{ config, pkgs, ... }: {
    services.tailscale = {
        enable = true;
        extraDaemonFlags = ["--no-logs-no-support"]; # Disable logging and telemetry
        package = pkgs.tailscale;
        extraSetFlags = ["--operator=armorynode"];
    };

    systemd.services.tailscaled-set.wantedBy = [ "multi-user.target" ];

    # Sandbox tailscaled. Not compatible with Tailscale SSH.
    # Drop RestrictNamespaces/NoNewPrivileges/ProtectHome to enable it.
    systemd.services.tailscaled.serviceConfig = {
        NoNewPrivileges = true;
        ProtectSystem = true; # /usr and /boot read-only; /etc must stay writable for resolv.conf
        ProtectHome = true;
        PrivateTmp = true;
        DevicePolicy = "closed";
        DeviceAllow = [ "/dev/net/tun rw" ];
        ProtectKernelTunables = true;
        ProtectKernelLogs = true;
        ProtectControlGroups = true;
        ProtectClock = true;
        ProtectHostname = true;
        RestrictNamespaces = true;
        RestrictRealtime = true;
        RestrictSUIDSGID = true;
        LockPersonality = true;
        MemoryDenyWriteExecute = true;
        SystemCallArchitectures = "native";
        SystemCallFilter = [ "~@clock @cpu-emulation @debug @obsolete @reboot @swap @raw-io @mount" ];
        RestrictAddressFamilies = [ "AF_UNIX" "AF_INET" "AF_INET6" "AF_NETLINK" "AF_PACKET" ];
        CapabilityBoundingSet = "~CAP_SYS_BOOT CAP_SYS_TIME CAP_SYS_PTRACE CAP_SYS_RAWIO CAP_SYSLOG CAP_MKNOD CAP_LINUX_IMMUTABLE CAP_IPC_LOCK CAP_WAKE_ALARM CAP_BLOCK_SUSPEND CAP_LEASE CAP_SYS_PACCT CAP_SYS_TTY_CONFIG CAP_MAC_ADMIN CAP_MAC_OVERRIDE CAP_BPF CAP_SYS_CHROOT CAP_AUDIT_CONTROL CAP_AUDIT_READ";
    };

    environment.systemPackages = with pkgs; [
        tailscale-systray
    ];

    networking.firewall = {
        enable = true;
        allowedUDPPorts = [ config.services.tailscale.port ];
        checkReversePath = "loose";
    };
}