{
  networking.hostName = "kaku-laptop";

  networking.networkmanager.ensureProfiles.profiles.home-ethernet = {
    connection = {
      id = "home-ethernet";
      uuid = "3ab22ab9-051c-4fa7-8e45-0e5e15716a49";
      type = "ethernet";
      interface-name = "enp3s0";
      autoconnect = true;
      autoconnect-priority = 100;
    };
    ipv4 = {
      method = "manual";
      address1 = "192.168.1.101/24,192.168.1.1";
      dns = "192.168.1.1;";
    };
    ipv6.method = "auto";
  };
}
