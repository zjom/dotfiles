# Lets `ssh remote.jin.mx` go through Cloudflare Access. The first connection
# opens a browser to log in.
let
  ssh =
    { lib, pkgs, ... }:
    {
      programs.ssh.extraConfig = ''
        Host remote.jin.mx
          ProxyCommand ${lib.getExe pkgs.cloudflared} access ssh --hostname %h
      '';
    };
in
{
  flake.modules.nixos.base = ssh;
  flake.modules.darwin.base = ssh;
}
