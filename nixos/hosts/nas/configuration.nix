# hp proliant microserver n54l. storage box, not a k3s node
{ pkgs, ... }:

{
  imports = [
    ./hardware.nix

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

  fileSystems = {
    "/mnt/parity1" = {
      device = "/dev/disk/by-label/parity1";
      fsType = "ext4";
      options = [ "nofail" ];
    };
      
    "/mnt/data1" = {
      device = "/dev/disk/by-label/data1";
      fsType = "ext4";
      options = [ "nofail" ];
    };

    "/mnt/data2" = {
      device = "/dev/disk/by-label/data2";
      fsType = "ext4";
      options = [ "nofail" ];
    };
      
    "/mnt/pool" = {
      device = "/mnt/data*";
      fsType = "fuse.mergerfs";
      options = [
        "allow_other"
        "category.create=mfs"
        "fsname=mergerfs"
        "inodecalc=path-hash"
        "lazy-umount-mountpoint=false"
        "never-forget-nodes=true"
        "nofail"
        "x-systemd.requires-mounts-for=/mnt/data1"
        "x-systemd.requires-mounts-for=/mnt/data2"
      ];
    };
  };

  services.snapraid = {
    enable = true;
    parityFiles = [ "/mnt/parity1/snapraid.parity" ];
    contentFiles = [
      "/var/snapraid.content"
      "/mnt/data1/.snapraid.content"
      "/mnt/data2/.snapraid.content"
    ];
    dataDisks = {
      # The order is relevant for parity, do not change it
      d01 = "/mnt/data1/";
      d02 = "/mnt/data2/";
    };
    sync.interval = "03:00";
    scrub.interval = "weekly";
    exclude = [
      "*.tmp"
      "/tmp/"
      "/lost+found/"
      "/k8s/frigate/frigate-media/recordings/"
    ];
  };

  services.nfs.server = {
    enable = true;
    exports = ''
      /mnt/pool 192.168.1.101(rw,sync,no_subtree_check,all_squash,anonuid=2000,anongid=2000,fsid=ae22afcd-71c1-4d72-aa3e-137f3f4e9b92)
    '';
  };

  users.users.nfsdata = {
    isSystemUser = true;
    uid = 2000;
    group = "nfsdata";
    description = "NFS Data Owner";
  };

  users.groups.nfsdata = {
    gid = 2000;
  };

  systemd.tmpfiles.rules = [
    "d /mnt/pool/archive 0755 nfsdata nfsdata -"
    "d /mnt/pool/k8s 0755 nfsdata nfsdata -"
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
      allowedTCPPorts = [ 22 2049 ];
    };
  };

  # onboard nic; the dual intel card is unused
  services.avahi.allowInterfaces = [ "enp3s0" ];

  # watches all drives, logs smart problems to the journal
  services.smartd.enable = true;

  environment.systemPackages = with pkgs; [
    hdparm
    lshw
    parted
    mergerfs
    pciutils
    smartmontools
    usbutils
  ];

  # do NOT bump this. it's the release the nas was installed with
  system.stateVersion = "26.05";
}
