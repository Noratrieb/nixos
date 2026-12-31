{ ... }: {
  imports = [
    ./laptop-hardware-configuration.nix
    ./configuration.nix
  ];

  networking = {
    hostName = "scrap";
  };


  services.openssh = {
    enable = true;
    settings.PermitRootLogin = "no";
    settings.PasswordAuthentication = false;
  };

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  system.stateVersion = "25.11";
}
