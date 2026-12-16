# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{ config, lib, pkgs, ... }:

{
  imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
    ];

  # Use the systemd-boot EFI boot loader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  networking.hostName = "nixos"; # Define your hostname.

  # Configure network connections interactively with nmcli or nmtui.
  networking.networkmanager.enable = true;

  # Set your time zone.
  time.timeZone = "Asia/Shanghai";

  # Select internationalisation properties.
  i18n.defaultLocale = "zh_CN.UTF-8";

  # 开启新版 nix-command 与 flakes 特性
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  # 物理机固件与通用图形加速支持
  hardware.enableRedistributableFirmware = true;
  hardware.graphics.enable = true;

  # 虚拟机增强工具（VMware guest 模块仅支持 x86，QEMU/SPICE 全架构通用）
  virtualisation.vmware.guest.enable = lib.mkIf pkgs.stdenv.hostPlatform.isx86 true;
  services.qemuGuest.enable = true;
  services.spice-vdagentd.enable = true;

  # X11 与通用显卡驱动（x86 附加 vmware 驱动，ARM64 仅使用 modesetting 与 fbdev）
  services.xserver = {
    enable = true;
    videoDrivers = [ "modesetting" "fbdev" ]
      ++ lib.optionals pkgs.stdenv.hostPlatform.isx86 [ "vmware" ];
    xkb.layout = "us";
    xkb.options = "eurosign:e,caps:escape";
  };

  # Enable the KDE Plasma 6 Desktop Environment.
  services.displayManager.sddm = {
    enable = true;
    wayland.enable = true;
  };
  services.desktopManager.plasma6.enable = true;

  # 中文输入法（Fcitx5 + 雾凇拼音 rime-ice）
  i18n.inputMethod = {
    enable = true;
    type = "fcitx5";
    fcitx5 = {
      waylandFrontend = true;
      addons = with pkgs; [
        fcitx5-rime
        rime-ice
        qt6Packages.fcitx5-chinese-addons
        kdePackages.fcitx5-qt
        fcitx5-gtk
      ];
    };
  };

  # 禁用 Fcitx5 的系统级 XDG 自启动，防止 KDE Wayland 下与 KWin 虚拟键盘冲突
  environment.etc."xdg/autostart/org.fcitx.Fcitx5.desktop".text = ''
    [Desktop Entry]
    Hidden=true
  '';

  # 输入法及 Wayland 环境变量
  environment.sessionVariables = {
    XMODIFIERS = "@im=fcitx";
    NIXOS_OZONE_WL = "1";
  };

  # Enable CUPS to print documents.
  services.printing.enable = true;

  # Enable sound.
  services.pipewire = {
    enable = true;
    pulse.enable = true;
  };

  # 中文字体与默认字体映射
  fonts = {
    enableDefaultPackages = true;
    packages = with pkgs; [
      noto-fonts
      noto-fonts-cjk-sans
      noto-fonts-cjk-serif
      noto-fonts-color-emoji
      jetbrains-mono
    ];
    fontconfig = {
      defaultFonts = {
        serif = [ "Noto Serif CJK SC" "Noto Serif" ];
        sansSerif = [ "Noto Sans CJK SC" "Noto Sans" ];
        monospace = [ "JetBrains Mono" "Noto Sans Mono CJK SC" ];
      };
    };
  };

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.creationwong = {
    isNormalUser = true;
    extraGroups = [ "wheel" "networkmanager" "video" ];
    packages = with pkgs; [
      tree
    ];
  };

  programs.firefox.enable = true;

  # List packages installed in system profile.
  environment.systemPackages = with pkgs; [
    vim
    wget
    git
  ];

  # Enable the OpenSSH daemon.
  services.openssh.enable = true;

  # Copy the NixOS configuration file to /run/current-system/configuration.nix
  system.copySystemConfiguration = true;

  system.stateVersion = "26.05"; # Did you read the comment?
}
