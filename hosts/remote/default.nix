# The headless server. SSH is available only through the tailnet, and at
# remote.jin.mx through a Cloudflare Tunnel behind Cloudflare Access.
{ config, inputs, ... }:

let
  inherit (config.flake.modules) nixos;
  inherit (config) nodes;
in
{
  flake.nixosConfigurations.remote = inputs.nixpkgs.lib.nixosSystem {
    modules = [
      nixos.base
      nodes.env

      # `nixos-generate-config` generates this file on the machine. See
      # README.md.
      ./_hardware-configuration.nix

      (
        { config, pkgs, ... }:
        {
          nixpkgs.hostPlatform = "x86_64-linux";
          my.username = "zi";
          my.hostName = "remote";

          boot.loader.systemd-boot.enable = true;
          boot.loader.efi.canTouchEfiVariables = true;

          zramSwap.enable = true;

          networking.hostName = "remote";
          networking.networkmanager.enable = true;

          # For SSH from kitty without tmux, which sets TERM=xterm-kitty.
          environment.systemPackages = [ pkgs.kitty.terminfo ];

          # After the first switch, join the tailnet one time with
          # `sudo tailscale up --ssh`. Then disable the key expiry of the
          # machine in the admin console, or it leaves the tailnet when the key
          # expires.
          services.tailscale = {
            enable = true;
            openFirewall = true;
            # Tailscale SSH: tailscaled answers port 22 on the tailnet, and the
            # tailnet identity replaces the SSH key. The access rules are in the
            # `ssh` section of the tailnet policy.
            extraSetFlags = [ "--ssh" ];
          };

          # Only for the tunnel, which connects to localhost. The port stays
          # closed on all interfaces.
          services.openssh = {
            enable = true;
            openFirewall = false;
            settings = {
              PermitRootLogin = "no";
              PasswordAuthentication = false;
              KbdInteractiveAuthentication = false;
            };
          };

          # cloudflared reads the ID of the tunnel from the credentials file, so
          # the name is sufficient here.
          services.cloudflared = {
            enable = true;
            tunnels.remote = {
              credentialsFile = "/var/lib/cloudflared/remote.json";
              ingress."remote.jin.mx" = "ssh://localhost:22";
              default = "http_status:404";
            };
          };
          # systemd must not stop the restarts, for example when DNS is not
          # ready after a power cut.
          systemd.services.cloudflared-tunnel-remote = {
            startLimitIntervalSec = 0;
            serviceConfig.RestartSec = 5;
          };

          users.users.${config.my.username} = {
            isNormalUser = true;
            description = "Zihan Jin";
            extraGroups = [
              "wheel"
              "networkmanager"
            ];
            openssh.authorizedKeys.keys = [
              "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOd95q72Q/KtoAI+p4N48drKPCaNZN9dH/8FhcanuJVh zi@loq"
            ];
          };

          # The NixOS release of the first installation. Do not change this
          # value after that.
          system.stateVersion = "26.11";

          # The Home Manager release of the first activation on this host. Do
          # not change this value after that.
          home-manager.users.${config.my.username}.home.stateVersion = "26.11";
        }
      )
    ];
  };
}
