# 桌面会话：ly 登录 → niri 26.04，以及门户和文件管理器依赖的后台服务
{ pkgs, ... }:

{
  services.xserver.enable = false;
  services.displayManager.ly.enable = true;

  # 用 nixpkgs 自带的 programs.niri 模块（已不依赖 niri-flake）。
  # 模块会顺带开启：polkit、gnome-keyring、xdg-desktop-portal-gnome（截屏/录屏）、
  # dconf，以及 niri.service 的 systemd 用户单元。
  programs.niri = {
    enable = true;
    package = pkgs.niri;
    # 不要 Nautilus：文件选择对话框走 xdg-desktop-portal-gtk
    # （设为 false 后模块会把 portal 的 FileChooser 指向 gtk）
    useNautilus = false;
  };

  # 门户：gtk 后端用于文件选择等；gnome 后端由 programs.niri 模块添加
  xdg.portal = {
    enable = true;
    extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
  };

  # PolicyKit 图形认证代理（virt-manager / clash-verge 等提权时弹窗）。
  # 原本由 niri-flake 的 niri-flake-polkit 服务提供，nixpkgs 模块不带，这里自己补上。
  systemd.user.services.polkit-kde-agent = {
    description = "PolicyKit Authentication Agent (KDE)";
    wantedBy = [ "niri.service" ];
    after = [ "graphical-session.target" ];
    partOf = [ "graphical-session.target" ];
    serviceConfig = {
      Type = "simple";
      ExecStart = "${pkgs.kdePackages.polkit-kde-agent-1}/libexec/polkit-kde-authentication-agent-1";
      Restart = "on-failure";
      RestartSec = 1;
      TimeoutStopSec = 10;
    };
  };

  # 文件管理器需要的后台服务
  services.gvfs.enable = true;
  services.udisks2.enable = true;

  xdg.terminal-exec = {
    enable = true;
    settings.default = [ "kitty.desktop" ];
  };

  # fcitx5 / noctalia 等由 XDG autostart 拉起
  xdg.autostart.enable = true;
}
