{ config, pkgs, lib, ... }: {
  nix-mineral.enable = true;
  boot.kernelPackages = pkgs.linuxPackages_hardened;
  boot.consoleLogLevel = 0;
  boot.initrd.verbose = false;

  boot.kernel.sysctl = {
    "net.ipv4.icmp_echo_ignore_all" = 1;
    "net.ipv4.conf.all.rp_filter" = 1;
    "net.ipv4.conf.default.rp_filter" = 1;
    "net.ipv4.conf.all.accept_source_route" = 0;
    "net.ipv4.conf.default.accept_source_route" = 0;
  };

  fileSystems."/" = {
    device = "none";
    fsType = "tmpfs";
    options = [ "defaults" "size=2G" "mode=755" ];
  };

  fileSystems."/persist" = {
    device = "/dev/disk/by-label/persist";
    fsType = "ext4";
    neededForBoot = true;
  };

  environment.persistence."/persist" = {
    hideMounts = true;
    directories = [
      "/var/lib/nixos"
      "/var/lib/systemd/coredump"
    ];
    users.user = {
      directories = [
        "projects"
      ];
    };
  };

  services.journald.extraConfig = "Storage=volatile";

  services.xserver.enable = true;
  services.xserver.displayManager.gdm.enable = true;
  services.xserver.desktopManager.gnome.enable = true;

  environment.gnome.excludePackages = with pkgs; [
    gnome-tour
    gnome-connections
    gnome-user-docs
    baobab
    epiphany
    gnome-text-editor
    gnome-calculator
    gnome-calendar
    gnome-characters
    gnome-clocks
    gnome-console
    gnome-contacts
    gnome-font-viewer
    gnome-logs
    gnome-maps
    gnome-music
    gnome-system-monitor
    gnome-weather
    loupe
    nautilus
    totem
    yelp
  ];

  users.users.user = {
    isNormalUser = true;
    extraGroups = [ "wheel" "networkmanager" ];
  };

  environment.systemPackages = with pkgs; [
    mullvad-browser
    git
    firejail
  ];

  programs.firejail = {
    enable = true;
    wrappedBinaries = {
      mullvad-browser = {
        executable = "${pkgs.mullvad-browser}/bin/mullvad-browser";
        profile = "${pkgs.firejail}/etc/firejail/mullvad-browser.profile";
      };
    };
  };

  programs.git.enable = false;
  networking.firewall.enable = true;

  system.stateVersion = "24.11";
}
