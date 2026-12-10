{
  fileSystems."/var/lib/docker" = {
    device = "/dev/zvol/tank0/arch/DATA/default/docker";
    fsType = "ext4";
  };
}
