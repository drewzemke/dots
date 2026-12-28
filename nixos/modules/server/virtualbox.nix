{
  virtualisation.virtualbox.host = {
    enable = true;
    headless = true;
  };

  users.users.drew.extraGroups = [ "vboxusers" ];
}
