# Empties /tmp on each boot. Without this, nix-shell and direnv leave a directory
# in /tmp on each run, and these directories filled over 10G of disk.
{
  flake.modules.nixos.base = {
    boot.tmp.cleanOnBoot = true;
  };
}
