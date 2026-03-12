{ config, pkgs, lib, inputs, ... }: {

  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
  };
  nixpkgs.config.allowUnfree = true;

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  boot.kernelPackages = pkgs.linuxPackages_hardened;
  boot.consoleLogLevel = 0;
  boot.initrd.verbose = false;

  boot.kernel.sysctl = {
    "net.ipv4.icmp_echo_ignore_all" = 1;
  };

  nix-mineral = {
    enable = true;
    preset = "compatibility";
  };

  fileSystems."/" = {
    device = "none";
    fsType = "tmpfs";
    options = [ "defaults" "size=2G" "mode=755" ];
    neededForBoot = true;
  };

  fileSystems."/persist" = {
    device = "/dev/disk/by-label/persist";
    fsType = "ext4";
    neededForBoot = true;
  };

  fileSystems."/boot" = {
    device = "/dev/disk/by-label/boot";
    fsType = "vfat";
  };

  fileSystems."/var".neededForBoot = true;
  fileSystems."/var/lib".neededForBoot = true;
  fileSystems."/home".neededForBoot = true;

  environment.persistence."/persist" = {
    hideMounts = true;
    directories = [
      "/var/lib/nixos"
      "/var/log"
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
    gnome-tour gnome-connections gnome-user-docs baobab epiphany
    gnome-text-editor gnome-calculator gnome-calendar gnome-characters
    gnome-clocks gnome-console gnome-contacts gnome-font-viewer
    gnome-logs gnome-maps gnome-music gnome-system-monitor gnome-weather
    loupe nautilus totem yelp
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

  networking.networkmanager.enable = true;
  networking.firewall.enable = true;

  system.stateVersion = "24.11";
}
