# The bare metal NixOS machine, a Lenovo LOQ 15IRH8. Intel Raptor Lake graphics
# drive the panel. An RTX 4050 is the second GPU.
{ config, inputs, ... }:

let
  inherit (config.flake.modules) nixos;
  inherit (config) nodes;
in
{
  flake.nixosConfigurations.loq = inputs.nixpkgs.lib.nixosSystem {
    modules = [
      nixos.base
      nixos.desktop
      nixos.intel-cpu
      nixos.laptop
      nixos.audio
      nixos.printing
      nixos.libreoffice
      nixos.nvidia-prime
      nixos.mx-master-3
      nodes.env
      inputs.claude-desktop.nixosModules.default

      # `nixos-generate-config` generates this file on the machine. See
      # README.md.
      ./_hardware-configuration.nix

      (
        { config, pkgs, ... }:
        let
          zen-draw = inputs.zen-draw.packages.${pkgs.stdenv.hostPlatform.system}.default;
        in
        {
          nixpkgs.hostPlatform = "x86_64-linux";
          my.username = "zi";
          my.hostName = "loq";

          environment.systemPackages = with pkgs; [
            anki
            aseprite
            google-chrome
            obs-studio
            zen-draw
          ];

          # Cowork runs tasks in a local KVM virtual machine.
          programs.claude-desktop = {
            enable = true;
            cowork.enable = true;
          };

          boot.loader.systemd-boot.enable = true;
          boot.loader.efi.canTouchEfiVariables = true;
          boot.kernelPackages = pkgs.linuxPackages_latest;

          zramSwap.enable = true;

          # This machine has 15 GB of memory. By default, Nix compiles with every
          # core and with one job for each core, so one large build (Node.js, for
          # example) can use all of it.
          nix.settings = {
            cores = 4;
            max-jobs = 2;
          };
          # Builds run in the daemon's cgroup, so this also limits them. Above
          # MemoryHigh they slow down. Above MemoryMax the kernel stops one of
          # their processes, and no other program's.
          systemd.services.nix-daemon.serviceConfig = {
            MemoryHigh = "8G";
            MemoryMax = "10G";
          };
          # When the kernel stops one process in a tmux window to free memory,
          # systemd by default then stops all the others in that window.
          systemd.user.settings.Manager.DefaultOOMPolicy = "continue";

          networking.hostName = "loq";
          networking.networkmanager.enable = true;

          # After the first switch, join the tailnet one time with
          # `sudo tailscale up`.
          services.tailscale = {
            enable = true;
            openFirewall = true;
            # Makes the reverse path filter less strict, so advertised subnet
            # routes work.
            useRoutingFeatures = "client";
            # `tailscale set` applies these flags on each boot. extraUpFlags
            # applies only together with an authKeyFile.
            extraSetFlags = [
              "--operator=${config.my.username}"
              "--accept-routes"
            ];
          };
          # Tailscale sends traffic for peers outside the LAN through the WARP
          # tunnel (MTU 1300). A full 1280-byte Tailscale packet plus the
          # WireGuard overhead does not fit, and WireGuard hides the
          # "packet too big" errors, so large packets are dropped silently.
          # For example, SSH stops at the key exchange.
          systemd.services.tailscaled.environment.TS_DEBUG_MTU = "1200";

          # Cloudflare WARP (1.1.1.1). After the first switch, register the
          # device one time with `warp-cli registration new`, then connect with
          # `warp-cli connect`.
          services.cloudflare-warp.enable = true;

          # WARP replaces /etc/resolv.conf with its own stub resolver, which
          # bypasses MagicDNS. This sends tailnet names to WARP's fallback
          # resolver, which is 100.100.100.100 when Tailscale wrote
          # resolv.conf first. Check with `warp-cli dns default-fallbacks`.
          # The daemon stores the setting, and adding it again is a no-op.
          systemd.services.cloudflare-warp-tailnet-dns = {
            description = "Route tailnet DNS through Tailscale MagicDNS in WARP";
            after = [ "cloudflare-warp.service" ];
            requires = [ "cloudflare-warp.service" ];
            wantedBy = [ "multi-user.target" ];
            path = [ config.services.cloudflare-warp.package ];
            serviceConfig.Type = "oneshot";
            # warp-cli fails until the daemon socket is ready.
            script = ''
              for _ in $(seq 30); do
                warp-cli --accept-tos dns fallback add ts.net && exit 0
                sleep 1
              done
              exit 1
            '';
          };

          # SSH is available only through the tailnet. The port stays closed on
          # all other interfaces.
          services.openssh = {
            enable = true;
            openFirewall = false;
            settings.PermitRootLogin = "no";
          };
          networking.firewall.interfaces.${config.services.tailscale.interfaceName}.allowedTCPPorts = [ 22 ];

          services.xserver.xkb = {
            layout = "us";
            options = "ctrl:nocaps";
          };
          console.useXkbConfig = true;

          # After the first boot, set a password with `passwd`.
          users.users.${config.my.username} = {
            isNormalUser = true;
            description = "Zihan Jin";
            extraGroups = [
              "wheel"
              "networkmanager"
              "video"
            ];
          };

          # From /sys/class/drm/card*/device: 0000:00:02.0 and 0000:01:00.0.
          hardware.nvidia.prime = {
            intelBusId = "PCI:0@0:2:0";
            nvidiaBusId = "PCI:1@0:0:0";
          };

          programs.firefox.enable = true;

          # The NixOS release that created the stateful data of this system. Set
          # this value to the release of the first installation.
          # `nixos-generate-config` writes this value into its
          # configuration.nix. Do not change this value after that.
          system.stateVersion = "26.05";

          # The Home Manager release of the first activation on this host. Do
          # not change this value after that.
          home-manager.users.${config.my.username}.home.stateVersion = "26.05";
        }
      )
    ];
  };
}
