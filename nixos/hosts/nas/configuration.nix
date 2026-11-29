# hp proliant microserver n54l. storage box, not a k3s node
{ pkgs, ... }:

{
  imports = [
    ./hardware.nix

    ../../modules/base/dev-toolchain.nix
    ../../modules/base/fish.nix
    ../../modules/base/nix-maintenance.nix
    ../../modules/base/packages.nix
    ../../modules/base/timezone.nix
    ../../modules/base/unfree.nix
    ../../modules/base/user-drew.nix

    ../../modules/server/avahi.nix
    ../../modules/server/fail2ban.nix
    ../../modules/server/ssh.nix
  ];

  # legacy bios only, no uefi. grub goes in the mbr of the os drive (1tb wd green)
  boot.loader.grub = {
    enable = true;
    device = "/dev/disk/by-id/ata-WDC_WD10EACS-00D6B1_WD-WCAU44506698";
    configurationLimit = 10;
  };

  networking = {
    hostName = "nas";
    # dhcp; reserve its address on the router
    firewall = {
      enable = true;
      allowedTCPPorts = [ 22 ];
    };
  };

  # onboard nic; the dual intel card is unused
  services.avahi.allowInterfaces = [ "enp3s0" ];

  # watches all drives, logs smart problems to the journal
  services.smartd.enable = true;

  environment.systemPackages = with pkgs; [
    hdparm
    lshw
    pciutils
    smartmontools
    usbutils
  ];

  # do NOT bump this. it's the release the nas was installed with
  system.stateVersion = "26.05";
}
