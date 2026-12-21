# Podman on each host. Containers run rootless as the user. `docker` is an alias
# of `podman`, so tools that call `docker` also work.
#
# On macOS, containers run in a VM. Create it one time with
# `podman machine init --now`, and start it after a reboot with
# `podman machine start`.
{
  flake.modules.nixos.base =
    { pkgs, ... }:
    {
      virtualisation.containers = {
        enable = true;
        # Short names like `hello-world` resolve on Docker Hub, as in Docker.
        registries.settings.unqualified-search-registries = [ "docker.io" ];
      };
      virtualisation.podman = {
        enable = true;
        dockerCompat = true;
        # Containers on one compose network can find each other by name.
        defaultNetwork.settings.dns_enabled = true;
      };

      environment.systemPackages = [ pkgs.podman-compose ];
    };

  flake.modules.darwin.base =
    { pkgs, ... }:
    {
      environment.systemPackages = [
        pkgs.podman
        pkgs.podman-compose
        (pkgs.runCommandLocal "podman-docker-compat" { } ''
          mkdir -p $out/bin
          ln -s ${pkgs.podman}/bin/podman $out/bin/docker
        '')
      ];
    };
}
