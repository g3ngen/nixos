{ config, pkgs, lib, inputs, ... }: {
  
  # ==========================================
  # 1. Bootloader & Kernel (검증 완료)
  # ==========================================
  boot.loader.systemd-boot.enable = true; # 
  boot.loader.efi.canTouchEfiVariables = true;
  
  boot.kernelPackages = pkgs.linuxPackages_hardened;
  boot.consoleLogLevel = 0;
  boot.initrd.verbose = false;

  # ICMP(Ping) 무시 설정
  boot.kernel.sysctl = {
    "net.ipv4.icmp_echo_ignore_all" = 1;
  };

  # ==========================================
  # 2. Nix-Mineral Hardening (오류 수정 완료)
  # ==========================================
  # 공식 문서에 따라 'nix-mineral' attribute set으로 묶어야 합니다. 
  nix-mineral = {
    enable = true; # 
    preset = "compatibility"; # 무난한 하드닝 프리셋 적용 (필요시 제거 가능) 
  };

  # ==========================================
  # 3. FileSystems & Impermanence (검증 완료)
  # ==========================================
  fileSystems."/" = {
    device = "none";
    fsType = "tmpfs";
    options = [ "defaults" "size=2G" "mode=755" ]; # 
  };

  fileSystems."/boot" = {
    device = "/dev/disk/by-label/boot";
    fsType = "vfat";
  };

  fileSystems."/persist" = {
    device = "/dev/disk/by-label/persist";
    fsType = "ext4";
    neededForBoot = true; # 
  };

  environment.persistence."/persist" = {
    hideMounts = true; # 
    directories = [
      "/var/lib/nixos"
      "/var/log"
      "/var/lib/systemd/coredump" # 
    ];
    users.user = {
      directories = [
        "projects" # 
      ];
    };
  };

  services.journald.extraConfig = "Storage=volatile";

  # ==========================================
  # 4. GNOME Desktop (유지)
  # ==========================================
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

  # ==========================================
  # 5. User & Packages
  # ==========================================
  users.users.user = {
    isNormalUser = true;
    extraGroups = [ "wheel" "networkmanager" ];
  };

  environment.systemPackages = with pkgs; [
    mullvad-browser # derivation 확인됨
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
  
  # ==========================================
  # 6. Networking (검증 완료)
  # ==========================================
  networking.firewall.enable = true; # 

  system.stateVersion = "24.11";
}
