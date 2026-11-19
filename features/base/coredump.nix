# Caps how much disk systemd-coredump may use. Without a cap it may take 10% of
# the disk, and one QEMU crash leaves a dump of about 2G.
{
  flake.modules.nixos.base = {
    systemd.coredump.settings.Coredump = {
      MaxUse = "1G";
      # Bigger dumps are logged in the journal but not stored.
      ExternalSizeMax = "200M";
    };
  };
}
