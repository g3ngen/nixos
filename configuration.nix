{ config, pkgs, ... }: {
  boot.kernelPackages = pkgs.linuxPackages_hardened;
  boot.consoleLogLevel = 0;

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

  services.journald.extraConfig = "Storage=volatile";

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
  networking.stealth = true;

  system.stateVersion = "24.11";
}
